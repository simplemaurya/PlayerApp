//
//  PhoenixMenuViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixMenuViewController: UIViewController {
    
    @IBOutlet weak var tableview: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    private var floatyButton: UIButton!
    private var floatyButtonBottomConstraint: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        changeStatusBarStyle()
        self.setupFloatyButton(action: #selector(floatyButtonTapped))
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleAudioMiniCloseNotification(_:)),
                                               name: Notification.Name("audioMiniClose"),
                                               object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("audioMiniClose"), object: nil)
    }
    
    @objc private func handleAudioMiniCloseNotification(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let data = userInfo["data"] as? Bool {
            if data {
                self.adjustFloatyPositionVC()
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stickyPlayerTableSpacing == nil {
            stickyPlayerTableSpacing = StickyAudioPlayerTableSpacing(tableView: tableview, tabBarController: tabBarController)
        }
        stickyPlayerTableSpacing?.updateInsets()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.updateAudioMiniViewForProfile()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        
        //Update text based on language selection
        for (index, menu) in VDHomePageData.shared.menuModelArray.enumerated() {
            if(menu.menuType == UDKey.CONTACT_US) {
                VDHomePageData.shared.menuModelArray[index].menuTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.CONTACT_US)
            }
            else if(menu.menuType == UDKey.LANGUAGE_CHANGE) {
                VDHomePageData.shared.menuModelArray[index].menuTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.LANGUAGE_CHANGE)
            }
            else if(menu.menuType == UDKey.EXIT_APP) {
                VDHomePageData.shared.menuModelArray[index].menuTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.EXIT_APP)
            }
        }
        print("VDHomePageData.shared.menuModelArray", VDHomePageData.shared.menuModelArray)
        self.tableview.reloadData()
        
        self.adjustFloatyPositionVC()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "ThanthiOne" || targetName == "Starrrt App" {
            self.hideFloatyButton()
        } else {
            if UserDefaults.standard.value(forKey: "mini_status") == nil {
                self.hideFloatyButton()
            } else if UserDefaults.standard.value(forKey: "mini_status") != nil {
                if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                    self.hideFloatyButton()
                }
            } else {
                self.showFloatyButton()
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }
    
    func changeStatusBarStyle(){
        switch appd.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    func initialSetup(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.setBackgroundColor()
        
        // Remove the LANGUAGE_CHANGE item if the language list count is 0 or 1
        if LanguageTranslation.shared.languageList.count <= 1 {
            VDHomePageData.shared.menuModelArray.removeAll { $0.menuType == UDKey.LANGUAGE_CHANGE }
        }
        
        self.tableview.backgroundColor = .clear
        self.tableview.separatorColor = UIColor.placeHolderColor()
        self.tableview.tableFooterView = UIView()
        if #available(iOS 15.0, *) {
            tableview.sectionHeaderTopPadding = 0
        }
        
        self.tableview.tableHeaderView?.frame.size = CGSize(width: self.view.frame.width, height: CGFloat(135))
    }
    
    /// Exit App Button action for Onyx Target
    func exitButtonClicked(){
        print("logout success")
        var alert:String = ""
        var sign_out_warning:String = LanguageTranslation.shared.getLangString(key: LanguageKey.ARE_YOU_SURE_YOU_WANT_TO_EXIT_APP)
        
        alert = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
        var btncancel:String = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL)
        var logout:String = LanguageTranslation.shared.getLangString(key: LanguageKey.EXIT_APP)
        
        let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
        
        //Create and add the Cancel action
        let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
        }
        actionSheetController.addAction(cancelAction)
        //Create and an option action
        let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
            
            AudioPlayerManager.shared.stop(clearQueue: true)
            self.appd.currentQueue.removeAll()
            AudioPlayerManager.shared.stop()
            AudioPlayerManager.shared.pause()
            CurrentDownloadEntity.deleteAll()
            ContentDetailsEntity.deleteAll()
            CacheData.deleteAll()
            AudioPlayerManager.shared.stop(clearQueue: true)
            
            UserDefaults.standard.removeObject(forKey: "refreshToken")
            UserDefaults.standard.removeObject(forKey: "jwtToken")
            UserDefaults.standard.removeObject(forKey: "Keylogin")
            UserDefaults.standard.removeObject(forKey: "id")
            UserDefaults.standard.removeObject(forKey: "registeredemail")
            UserDefaults.standard.removeObject(forKey: "subscribed")
            UserDefaults.standard.removeObject(forKey: "loginDate")
            UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
            UserDefaults.standard.removeObject(forKey: "AuthToken_onyx")
            UserDefaults.standard.removeObject(forKey: "getAuthToken_onyx")
            UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
            MuviPIPVideoPlayer.shared.destroy()
            //Close video player before audio player plays
            if self.appd.pictureInPictureController != nil {
                if self.appd.pictureInPictureController.isPictureInPictureActive {
                    self.appd.stopPIP = true
                    self.appd.pictureInPictureController.stopPictureInPicture()
                }
            }
            UIApplication.shared.endReceivingRemoteControlEvents()
            self.appd.subscriptionPlans.removeAll()
            self.appd.subscribedPPVPlans.removeAll()
            self.appd.unsubscribedPPVPlans.removeAll()
            UserDefaults.standard.synchronize()
            
            exit(0)
        }
        
        actionSheetController.addAction(nextAction)
        self.present(actionSheetController, animated: true, completion: nil)
        
    }
    
}
extension PhoenixMenuViewController: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return VDHomePageData.shared.menuModelArray.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 65
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        return configProfileTableViewCell(tableView, cellForRowAt: indexPath)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
                
        switch VDHomePageData.shared.menuModelArray[indexPath.row].menuType {
        case "static", UDKey.TERMS_AND_CONDITIONS, UDKey.PRIVACY_POLICY:
            
            
            guard var staticUrl = VDHomePageData.shared.menuModelArray[indexPath.row].url,
                    let url = URL(string: (staticUrl.contains("http") ? staticUrl : "http://\(staticUrl)")) else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            UIApplication.shared.open(url)
            
            ///Code commented because we are sending the url outside from the app.
            /*
             let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MENU, bundle: nil)
             let viewController : PhoenixStaticWebViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_STATIC_WEB_VIEW_CONTROLLER) as! PhoenixStaticWebViewController
             viewController.permalink = VDHomePageData.shared.menuModelArray[indexPath.row].url!
             viewController.tileName = VDHomePageData.shared.menuModelArray[indexPath.row].menuTitle ?? ""
             viewController.modalPresentationStyle = .fullScreen
             self.navigationController?.pushViewController(viewController, animated: true)
             */
        case UDKey.CONTACT_US:
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MENU, bundle: nil)
            let viewController : PhoenixContactUSViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTACT_US_VIEW_CONTROLLER) as! PhoenixContactUSViewController
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            self.navigationController?.pushViewController(viewController, animated: true)
            
        case UDKey.LANGUAGE_CHANGE:
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MENU, bundle: nil)
            let viewController : PhoenixLanguageViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LANGUAGE_VIEW_CONTROLLER) as! PhoenixLanguageViewController
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            self.navigationController?.pushViewController(viewController, animated: true)
        case UDKey.EXIT_APP:
            self.exitButtonClicked()
        default:
            print("default")
        }
        
        self.closeLeft()
    }
    
    func configProfileTableViewCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixMenuTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_MENU_TABLEVIEW_CELL, for: indexPath) as! PhoenixMenuTableViewCell
        
        cell.lblTitile.text = VDHomePageData.shared.menuModelArray[indexPath.row].menuTitle
        return cell
    }
    
    //MARK: - Go To Login Page Here
    func gotoLoginPage(){
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appd.isAudioPlaying = false
        self.appd.currentAudioPlayingId = ""
        
        if self.appd.pictureInPictureController != nil {
            if self.appd.pictureInPictureController.isPictureInPictureActive {
                self.appd.stopPIP = true
                self.appd.pipFromBackground = false
                self.appd.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
}


extension  PhoenixMenuViewController {
    @objc private func floatyButtonTapped() {
        
        guard (UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil) else {
            self.appd.fromMiniTabbar = true
            self.gotoLoginPage()
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
}
