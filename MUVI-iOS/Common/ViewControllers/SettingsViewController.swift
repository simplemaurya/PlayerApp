//
//  SettingsViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class SettingsViewController: UIViewController {

    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    var alertUtility = AlertUtility()
    var window: UIWindow?
    var settingMenu = [SettingsMenuModel]()
    var appD = UIApplication.shared.delegate as! AppDelegate
    var objectC = Controller()
    var activityIndicator :NVActivityIndicatorView!
    var sessionId = ""
    var isLoginClicked: Bool = false
    var termsMenuName : String = ""
    var controler = Muvi6ApiController()
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    @IBOutlet weak var subView: UIView!
    
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
        self.view.addSubview(activityIndicator)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.setNavigationBarMenu(viewController: .defaultVewController, titleText: UserDefaults.standard.string(forKey: "settings") ?? "Settings")
        self.navigationItem.accessibilityLabel = "page_title_settings"
        self.tableView.dataSource = self
        self.tableView.delegate = self
        self.tableView.register(UINib(nibName: "SettingMenuCell", bundle: nil), forCellReuseIdentifier: "SettingMenuCell")
        self.window = UIWindow(frame: UIScreen.main.bounds)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        if self.isLoginClicked && UserDefaults.standard.string(forKey: "id") != nil{
            self.isLoginClicked = false
            UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
            UserDefaults.standard.removeObject(forKey: "sectionId")
            UserDefaults.standard.removeObject(forKey: "sectionList")
            UserDefaults.standard.removeObject(forKey: "totalContent")
            Storage.clear(.caches)
            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
            let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
            let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
            let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
            //slideMenuController.automaticallyAdjustsScrollViewInsets = true
            self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
            self.window?.rootViewController = slideMenuController
            self.window?.makeKeyAndVisible()
        }
        self.settingMenu.removeAll()
        self.setSettingMenu()
        
        if AudioPlayerManager.shared.isPlaying() {
            self.subView.isHidden = false
            self.audioMiniheight.constant = 60
            //self.heightconst.constant = 62
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appD.genre
            
            let def = UserDefaults.standard
            def.setValue("no", forKey: "comingNow")
            
            def.synchronize()
            
            addChild(initialViewcontroller)
            
            initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            self.subView.addSubview(initialViewcontroller.view)
            
            NSLayoutConstraint.activate([
                initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
                initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
                initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
                initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
            ])
            
            initialViewcontroller.didMove(toParent: self)
            
        }else{
            self.subView.isHidden = true
            self.audioMiniheight.constant = 0
            //self.heightconst.constant = 0
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        
    }
    
    /// This method is used to set setting menu.
    func setSettingMenu(){
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "1"{
            let myplansMenu = SettingsMenuModel(menuName: "My Plans", menuPermalink: "myplans", menuHintText: "", isEnable: true, cellId: "", mainMenuId: "myplans", menuHintId: "Manage Plans Settings")
            
            
            let paymentHistorymenu = SettingsMenuModel(menuName: "Purchase History", menuPermalink: "paymentHistory", menuHintText: "", isEnable: true, cellId: "", mainMenuId: "paymentHistory", menuHintId: "Manage PaymentHistory Settings")
            
            let myDownloadsmenu = SettingsMenuModel(menuName: "My Downloads", menuPermalink: "downloads", menuHintText: "", isEnable: true, cellId: "", mainMenuId: "downloads", menuHintId: "")
            if UserDefaults.standard.string(forKey: "id") != nil{
                self.settingMenu.append(myplansMenu)
                self.settingMenu.append(paymentHistorymenu)
                self.settingMenu.append(myDownloadsmenu)
            }

        }
        let streamMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "stream") ?? "Stream", menuPermalink: "stream", menuHintText: UserDefaults.standard.string(forKey: "manage_stream_settings") ?? "Manage Streaming Settings", isEnable: true, cellId: "stream_settings", mainMenuId: "stream", menuHintId: "manage_stream_settings")
        self.settingMenu.append(streamMenu)
        
       
        
//        if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1"{
//            let downloadMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "download") ?? "Download", menuPermalink: "download", menuHintText: UserDefaults.standard.string(forKey: "manage_download_settings") ?? "Manage Download Settings", isEnable: UserDefaults.standard.string(forKey: "id") != nil, cellId: "download_settings", mainMenuId: "download", menuHintId: "manage_download_settings")
//            self.settingMenu.append(downloadMenu)
//        }
//
//
//        let notificationStatus = UserDefaults.standard.string(forKey: "is_notification_enabled") ?? "0"
//        if UserDefaults.standard.string(forKey: "NotificationSettingChanged") == nil{
//            UserDefaults.standard.set(true, forKey: "notificationStaus")
//        }
//        let notificationHint = (UserDefaults.standard.bool(forKey: "notificationStaus") ? UserDefaults.standard.string(forKey: "app_on") ?? "On" : UserDefaults.standard.string(forKey: "off") ?? "Off")
//        let notificationMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "notification_title") ?? "Notification (s)", menuPermalink: "notification", menuHintText: notificationHint, isEnable: true, cellId: "notification_settings", mainMenuId: "notification", menuHintId: "notification_status", switchId: "notifications_toggle")
//        if notificationStatus == "1"{
//            self.settingMenu.append(notificationMenu)
//        }
        
//        if UserDefaults.standard.string(forKey: "isLoginAvail") == "1"{
//            let deviceRestrict = UserDefaults.standard.string(forKey: "deviceRestrict")
//            if deviceRestrict == "1"{
//                let manageDeviceMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "manage_device") ?? "Manage Devices", menuPermalink: "manage_device", menuHintText: UserDefaults.standard.string(forKey: "see_all_registered_devices") ?? "See all registered devices", isEnable: UserDefaults.standard.string(forKey: "id") != nil, cellId: "manage_devices_settings", mainMenuId: "manage_devices", menuHintId: "registered_devices")
//                self.settingMenu.append(manageDeviceMenu)
//            }
//        }
        
        
//        if UserDefaults.standard.string(forKey: "isLoginAvail") == "1"{
//            let watchHistoryStatus = UserDefaults.standard.string(forKey: "watch_status") ?? "0"
//            if watchHistoryStatus == "1"{
//                let clearWatchHistoryMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "clear_watch_history") ?? "Clear Watch History", menuPermalink: "clear_watch_history", menuHintText: "", isEnable: UserDefaults.standard.string(forKey: "id") != nil, cellId: "clear_watch_history", mainMenuId: "clear_watch_history", menuHintId: "clear_watch_history")
//                self.settingMenu.append(clearWatchHistoryMenu)
//            }
//        }
//
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "1"{
//            let myplansMenu = SettingsMenuModel(menuName: "My Plans", menuPermalink: "myplans", menuHintText: "Manage Plans Settings", isEnable: true, cellId: "", mainMenuId: "myplans", menuHintId: "Manage Plans Settings")
//
//
//            let paymentHistorymenu = SettingsMenuModel(menuName: "Purchase History", menuPermalink: "paymentHistory", menuHintText: "Manage Purchase History Settings", isEnable: true, cellId: "", mainMenuId: "paymentHistory", menuHintId: "Manage PaymentHistory Settings")
            
            
            let profileMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "profile") ?? "Profile", menuPermalink: "profile", menuHintText: UserDefaults.standard.string(forKey: "btn_edit") ?? "Edit", isEnable: UserDefaults.standard.string(forKey: "id") != nil, cellId: "profile_edit_settings", mainMenuId: "profile", menuHintId: "edit")
            if UserDefaults.standard.string(forKey: "id") != nil{
                //self.settingMenu.append(myplansMenu)
                //self.settingMenu.append(paymentHistorymenu)
                self.settingMenu.append(profileMenu)
                
            }
        }
        
        var loginMenuText = ""
        if UserDefaults.standard.string(forKey: "is_registration_enabled") == "1"{
            loginMenuText = "\(UserDefaults.standard.string(forKey: "btn_login") ?? "Login") / \(UserDefaults.standard.string(forKey: "btn_register") ?? "Register")"
            
        }
        else{
            loginMenuText = "\(UserDefaults.standard.string(forKey: "btn_login") ?? "Login")"
        }
        
        let loginMenu = SettingsMenuModel(menuName: loginMenuText, menuPermalink: "login", menuHintText: "")
        
        let logoutMenu = SettingsMenuModel(menuName: "\(UserDefaults.standard.string(forKey: "logged_out") ?? "Log Out")", menuPermalink: "logout", menuHintText: "\(UserDefaults.standard.string(forKey: "logged_in_as") ?? "Logged in as") \(UserDefaults.standard.string(forKey: "display_name") ?? "")", cellId: "login", mainMenuId: "logged_in_as", menuHintId: "login_diff_acc") //log_in_with_a_different_account
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "1"{
            UserDefaults.standard.string(forKey: "id") != nil ? self.settingMenu.append(logoutMenu) : self.settingMenu.append(loginMenu)
        }
        
        let findIndex = self.appD.langCodeList.firstIndex(of: UserDefaults.standard.string(forKey: "LangChoose") ?? "en") ?? -1
        let selectedLanguageName = (self.appD.langNameList.count > findIndex && findIndex >= 0) ? self.appD.langNameList[findIndex] : "English"
//        let languageMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "language_popup_language") ?? "Language", menuPermalink: "language", menuHintText: selectedLanguageName, cellId: "language_settings", mainMenuId: "language", menuHintId: "selected_language")
//        self.settingMenu.append(languageMenu)
        
        if self.appD.settingPage_permalink.contains("about-us") {
            let aboutMenu = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "about_us") ?? "About Us", menuPermalink: "about-us", menuHintText: "", isEnable: true, cellId: "about_settings", mainMenuId: "about_us", menuHintId: "")
            self.settingMenu.append(aboutMenu)
        }
        if self.appD.settingPage_permalink.contains("terms-privacy-policy") {
            let index = self.appD.settingPage_permalink.firstIndex(of: "terms-privacy-policy") ?? 0
            self.termsMenuName = self.appD.settingPage[index].replacingOccurrences(of: "&amp;", with: "&")
            
            let termsMenu = SettingsMenuModel(menuName: termsMenuName, menuPermalink: "terms-privacy-policy", menuHintText: "", isEnable: true, cellId: "terms_settings", mainMenuId: "terms-privacy-policy", menuHintId: "")
            self.settingMenu.append(termsMenu)
        }
        
        self.tableView.reloadData()
    }
    
    @objc func notificationOnOff(_ sender: UISwitch){
        UserDefaults.standard.setValue("true", forKey: "NotificationSettingChanged")
        UserDefaults.standard.setValue(sender.isOn, forKey: "notificationStaus")
        UserDefaults.standard.synchronize()
        self.settingMenu[sender.tag].menuHintText = sender.isOn ? UserDefaults.standard.string(forKey: "app_on") ?? "On" : UserDefaults.standard.string(forKey: "off") ?? "Off"
        self.tableView.reloadRows(at: [IndexPath(row: sender.tag, section: 0)], with: .none)
    }
    
    func clearWatchHistoryAction(){
        let alert = UserDefaults.standard.string(forKey: "alert") ?? "Alert!"
        let clear_watchHistory_warning = UserDefaults.standard.string(forKey: "clear_watchHistory_warning") ?? "Are you sure you want to clear watch history?"
        let btncancel = UserDefaults.standard.string(forKey: "no") ?? "No"
        let yesText = UserDefaults.standard.string(forKey: "yes") ?? "Yes"
        
        let actionSheetController: UIAlertController = UIAlertController(title: alert, message: clear_watchHistory_warning, preferredStyle: .alert)
        
        let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
            
        }
        actionSheetController.addAction(cancelAction)
        let nextAction: UIAlertAction = UIAlertAction(title: yesText, style: .default) { action -> Void in
            self.activityIndicator.startAnimating()
            //=========
            ApiGateway.shared.clearWatchHistory { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.activityIndicator.stopAnimating()
                    } else if let error = error {
                        self.activityIndicator.stopAnimating()
                    }
                }
            }
            //==========
//            self.objectC.clearWatchHistoryWebService(params: ["authToken": (self.appD.authToken), "user_id": user_id], url: (self.appD.appBaseUrl + "clearWatchHistory")) {
//                (succeeded: Bool, msg: String) -> () in
//                DispatchQueue.main.async(execute: { () -> Void in
//
//                    self.activityIndicator.stopAnimating()
//                    if(!succeeded)
//                    {
//                    }
//                    else
//                    {
//                        self.view.makeToast(message: msg, duration: 4.0, backgroundColor: nil, messageColor: UIColor.red)
//                        //                        let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: msg, preferredStyle: .alert)
//                        //
//                        //                        alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler: nil))
//
//                        //                        self.present(alert, animated: true)
//
//                    }
//
//                })
//            }
            
        }
        actionSheetController.addAction(nextAction)
        self.present(actionSheetController, animated: true, completion: nil)
    }
    
    func logoutAction()
    {
        /// Setting default store token as jst token
      //  UserDefaults.standard.set(Utility.shared.storeToken, forKey: "jwtToken")
        activityIndicator.startAnimating()
        AudioPlayerManager.shared.stop(clearQueue: true)
        self.appD.currentQueue.removeAll()
        AudioPlayerManager.shared.stop()
        AudioPlayerManager.shared.pause()
//        CurrentDownloadEntity.deleteAll()
//        ContentDetailsEntity.deleteAll()
        CacheData.deleteAll()
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        
        if AudioPlayerManager.shared.isPlaying(){
            AudioPlayerManager.shared.stop()
            AudioPlayerManager.shared.pause()
        }
        
        AudioPlayerManager.shared.stop(clearQueue: true)
        AudioPlayerManager.shared.stop()
        AudioPlayerManager.shared.pause()
        MuviPIPVideoPlayer.shared.destroy()
        
        self.appD.currentQueue.removeAll()
        
        UIApplication.shared.endReceivingRemoteControlEvents()
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        
        UserDefaults.standard.removeObject(forKey: "Keylogin")
        UserDefaults.standard.removeObject(forKey: "id")
        UserDefaults.standard.removeObject(forKey: "registeredemail")
        UserDefaults.standard.removeObject(forKey: "subscribed")
        UserDefaults.standard.removeObject(forKey: "loginDate")
        UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
        UserDefaults.standard.removeObject(forKey: "jwtToken")
        UserDefaults.standard.removeObject(forKey: "refreshToken")
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        self.appD.subscriptionPlans.removeAll()
        self.appD.subscribedPPVPlans.removeAll()
        self.appD.unsubscribedPPVPlans.removeAll()
        UserDefaults.standard.synchronize()
       
        DispatchQueue.main.asyncAfter(deadline: .now()) {
            self.activityIndicator.stopAnimating()
            self.callforAcessToken()
            
        }
    }
    // MARK: - Logout
    func callforAcessToken(){
        activityIndicator.startAnimating()
        ApiGateway.shared.getTokenDetails() { output, response, error in
            self.activityIndicator.stopAnimating()
            if error == nil {
                self.getLevelConfig()
                self.gotoHomePage()
                if let con = UserDefaults.standard.string(forKey: "logout_success")
                {
                    UIApplication.shared.keyWindow?.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }else{
                    UIApplication.shared.keyWindow?.makeToast(message: "Logout Success", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                let defaults = UserDefaults.standard
                let login_history_id = defaults.string(forKey: "login_history_id")
                self.tableView.isUserInteractionEnabled = false
                AudioPlayerManager.shared.stop(clearQueue: true)
                self.appD.currentQueue.removeAll()
                AudioPlayerManager.shared.stop()
                AudioPlayerManager.shared.pause()
                MuviPIPVideoPlayer.shared.destroy()
            }
        }
        
      
    }
    
    func gotoHomePage(){
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.window?.rootViewController = slideMenuController
        self.window?.makeKeyAndVisible()
    }
    func logOut(){
        let alert = UserDefaults.standard.string(forKey: "alert") ?? "Alert"
        let sign_out_warning = UserDefaults.standard.string(forKey: "sign_out_warning") ?? "Are you sure you want to sign out ?"
        let btncancel:String = UserDefaults.standard.string(forKey: "no") ?? "No"
        let logout:String = UserDefaults.standard.string(forKey: "yes") ?? "Yes"
        let stop_casting_alert = UserDefaults.standard.string(forKey: "stop_casting_alert") // ?? "Please stop casting before log out from app."
        
        if self.appD.isReadyToCast && self.appD.playedInChromecast == true || self.appD.isReadyToCast {
            self.alertUtility.showAlertDefault(vc: self, message: stop_casting_alert ?? "")
        }
        else {
            let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
            let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
                
            }
            actionSheetController.addAction(cancelAction)
            
            let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
                var isInternetAvailable = false
                isInternetAvailable = Reachability.isConnectedToNetwork()

                if isInternetAvailable == true {
                    self.logoutAction()
                }
            }
            
            actionSheetController.addAction(nextAction)
            self.present(actionSheetController, animated: true, completion: nil)
        }
        
        return
    }
    
}

// MARK: - Setting Table DataSource and Delegate Method
extension SettingsViewController: UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingMenu.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: SettingMenuCell = tableView.dequeueReusableCell(withIdentifier: "SettingMenuCell", for: indexPath) as! SettingMenuCell
        
        cell.accessibilityIdentifier = self.settingMenu[indexPath.row].cellId
        cell.settingMenuTitle.accessibilityIdentifier = self.settingMenu[indexPath.row].mainMenuId
        cell.settingMenuHintText.accessibilityIdentifier = self.settingMenu[indexPath.row].menuHintId
        cell.notificationSwitch.accessibilityIdentifier = self.settingMenu[indexPath.row].switchId
        
        print("")
        
        cell.settingMenuTitle.text = self.settingMenu[indexPath.row].menuName
        cell.settingMenuHintText.text = self.settingMenu[indexPath.row].menuHintText
        cell.settingMenuHintText.isHidden = (cell.settingMenuHintText.text == "")
        cell.notificationSwitch.isHidden = (self.settingMenu[indexPath.row].menuPermalink == "notification") ? false : true
        cell.notificationSwitch.tag = indexPath.row
        cell.notificationSwitch.isOn = UserDefaults.standard.bool(forKey: "notificationStaus")
        cell.notificationSwitch.addTarget(self, action: #selector(self.notificationOnOff), for: .primaryActionTriggered)
        cell.notificationSwitch.transform = CGAffineTransform(scaleX: 0.75, y: 0.75)
        
        if self.settingMenu[indexPath.row].isEnable{
            cell.isUserInteractionEnabled = true
            cell.settingMenuTitle.textColor = UIColor.textColor()
            cell.settingMenuHintText.textColor = UIColor.hintcolor()//UIColor.offMenuColor()
        }
        else{
            cell.isUserInteractionEnabled = false
            cell.settingMenuTitle.textColor = UIColor.offMenuColor()
            cell.settingMenuHintText.textColor = UIColor.offMenuColor()
        }
        return cell
        
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch self.settingMenu[indexPath.row].menuPermalink
        {
        case "stream":
            let destination = StreamingSettingsViewController(nibName: "SteamingSettingsViewController", bundle: nil)
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
            break;
        //========
        case "myplans":
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "MyPlanViewController") as! MyPlanViewController
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            self.present(navigationController, animated: false, completion: nil)
            self.navigationController?.pushViewController(destination, animated: true)
            break;
            
        case "paymentHistory":
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "PurchaseHistoryViewController") as! PurchaseHistoryViewController
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            self.present(navigationController, animated: false, completion: nil)
            self.navigationController?.pushViewController(destination, animated: true)
            break;
            
        case "downloads":
            print("downloads")
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let mainViewController = storyboard.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
            let navBar = ActionBarNavController(rootViewController: mainViewController)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
        //=======
        case "download":
            let destination = DownloadSettingsViewController(nibName: "DownloadSettingsViewController", bundle: nil)
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
            break;
        case "manage_device":
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DeviceManagementTableViewController") as! DeviceManagementTableViewController
            let navigationController = ActionBarNavController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            break;
        case "clear_watch_history":
            self.clearWatchHistoryAction()
            break;
        case "profile":
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "ProfileViewController") as! ProfileViewController
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            self.present(navigationController, animated: false, completion: nil)
            self.navigationController?.pushViewController(destination, animated: true)
            break;
        case "login":
            self.appD.menuShow = false
            self.isLoginClicked = true
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            destination.mainPageComing = "mainPage"
            let navigationController = UINavigationController(rootViewController: destination)
            self.appD.pageComingFromSetting = true
            self.appD.fromSettingToRegister = true
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            break;
        case "logout":
            self.logOut()
            break;
        case "language":
            //            if self.appD.langNameList.count > 1{
            let destination = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LanguageViewController") as! LanguageViewController
            let navigationController = UINavigationController(rootViewController: destination)
             navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
        //            }
        case "about-us":
            
            let destination = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
            destination.permalink = "about-us"
            destination.tileName = UserDefaults.standard.string(forKey: "about_us") ?? "About Us"
            let navigationController = UINavigationController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            
        case "terms-privacy-policy":
            
            let destination = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
            destination.permalink = "terms-privacy-policy"
            destination.tileName = self.termsMenuName
            let navigationController = UINavigationController(rootViewController: destination)
             navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            
            break;
        default:
            break;
        }
    }
}
