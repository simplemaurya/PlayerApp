//
//  PhoenixProfileViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Foundation
import LocalAuthentication

class PhoenixProfileViewController: UIViewController {
    @IBOutlet weak var tableview: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?

    @IBOutlet var profileHeaderView: PhoenixProfileHeaderView!
    @IBOutlet var tableviewBottomConstarint: NSLayoutConstraint!
    @IBOutlet var multiProfileHeaderView:PhoenixMultiProfileHeaderView!
    
    let multipleProfileViewModel = MultipleProfileViewModel()
    let appD = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var menuArray:[Dictionary<String,String>] = [Dictionary<String,String>]()
    let profileViewModel = ProfileViewModel()
    var alertUtility = AlertUtility()
    var profileImageUrl = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setCallBacks()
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
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stickyPlayerTableSpacing == nil {
            stickyPlayerTableSpacing = StickyAudioPlayerTableSpacing(tableView: tableview, tabBarController: tabBarController)
        }
        stickyPlayerTableSpacing?.updateInsets()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        ProgressIndicator.shared.hide()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        setUpHeaderView(isLogout: UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "")
        configureNavbar()
        //Call Plan API
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.string(forKey: "id") != nil{
            self.profileViewModel.getMyPlanDetails()
        }
        
        self.profileViewModel.getUserDetails()
        self.profileViewModel.getPolicyRules()
        //        DispatchQueue.main.async {
        //            self.tableview.reloadData()
        //        }
        //
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        self.updateAudioMiniViewForProfile()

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
        switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
       /// self.tabBarController?.tabBar.isTranslucent = false
    }
    
    /*
     override func viewWillDisappear(_ animated: Bool) {
     super.viewWillDisappear(animated)
     }
     */
    
    // Mark:- Initial functions
    func setupAccountMenu(){
        let bundleName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        menuArray.removeAll()
        
        let purchaseMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION_BUNDLES),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_YOUR_SUBSCRIPTION),
            "menuID":UDKey.SUBSCRIPTION_BUNDLES]
        
        let purchaseHistoryMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE_HISTORY),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_ALL_TRANSACTIONS_FOR_ALL_YOUR_PURCHASES),
            "menuID":UDKey.PURCHASE_HISTORY]
        
        let favouriteMenu = [
            "title": (bundleName == "Starrrt App") ? LanguageTranslation.shared.getLangString(key: LanguageKey.MY_FAVOURITES) : LanguageTranslation.shared.getLangString(key: LanguageKey.MY_FAVOURITES),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_FAVOURITE),
            "menuID":UDKey.MY_FAVOURITE]
        
        let playlistMenu = [
            "title": (bundleName == "Starrrt App") ? LanguageTranslation.shared.getLangString(key: LanguageKey.MY_PLAYLIST) : LanguageTranslation.shared.getLangString(key: LanguageKey.MY_PLAYLIST),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_PLAYLIST),
            "menuID":UDKey.MY_PLAYLIST]
        
        let libraryMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.MY_LIBRARY),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_LIBRARY),
            "menuID":UDKey.MY_LIBRARY]
        
        let watchHistoryMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.WATCH_HISTORY),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.CHECK_YOUR_WATCH_HISTORY_HERE),
            "menuID":UDKey.WATCH_HISTORY]
        
        let updateProfileMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.MY_ACCOUNT),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_YOUR_PERSONAL_INFORMATION),
            "menuID":UDKey.MY_ACCOUNT]
        
        let myDownloadMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.MY_DOWNLOAD),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.CHECK_ALL_YOUR_DOWNLOAD_FILES),
            "menuID":UDKey.MY_DOWNLOAD]
        
        let biometricLoginMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.BIOMETRICS),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.BIOMETRIC_LOGIN_SUBTEXT),
            "menuID":UDKey.BIOMETRICS]
        
        let logoutMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.LOGOUT),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.LOGOUT_FORM_THIS_DEVICE),
            "menuID":UDKey.LOGOUT]
        
        let deleteMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_ACCOUNT),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_ACCOUNT_SUBTEXT),
            "menuID":UDKey.DELETE_ACCOUNT]
        
        let myUplodsMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.MY_UPLOADS),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.MY_UPLOADS_DESCRIPTION),
            "menuID":UDKey.MY_UPLOADS]
        
        let settingsMenu = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.SETTING_PREFRENCE),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.SETTING_SUBTEXT),
            "menuID":UDKey.SETTING_MENU]
        
        let activateTV = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_TV),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_TV_SUBTEXT),
            "menuID":UDKey.ACTIVATE_TV]
        
        let referAFriend = [
            "title":LanguageTranslation.shared.getLangString(key: LanguageKey.REFER_A_FRIEND),
            "description":LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE_YOUR_REFERRAL_CODE),
            "menuID":UDKey.REFER_A_FRIEND]
        
        if bundleName != "MyHiLight.Tv" && bundleName != "MecaTVNetwork" && bundleName != "Starrrt App" && bundleName != "ThanthiOne" && bundleName != "Samuh Bhutan" && bundleName != "Red Eye Valley" && bundleName != "Muvi Onyx" && bundleName != "Tribe Digital TV" && bundleName != Target.StripeTV && bundleName != Target.Vicaflix{
            menuArray.append(purchaseMenu)
            menuArray.append(purchaseHistoryMenu)
        }
        if UDConstant.getBoolFromDefaults(key: UDKey.IS_PPV_ENABLED) {
            menuArray.append(libraryMenu)
        }
        
        menuArray.append(activateTV)
        
        if appD.favouriteContentEnabled == true {
            menuArray.append(favouriteMenu)
        }
        
        if (UDConstant.getStringFromDefaults(key: UDKey.REFERRAL_PROGRAM) == "1"){
            menuArray.append(referAFriend)
        }
        
        //Playlist Enable or Not
        if UserDefaults.standard.value(forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED) != nil {
            if UserDefaults.standard.value(forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED) as? String == "1" {
                menuArray.append(playlistMenu)
            }
        }
        
        if self.appD.isAutoPlayEnable  || UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            self.menuArray.append(settingsMenu)
        }
        
        //MARK: Minis
        if UserDefaults.standard.value(forKey: "mini_status") != nil {
            if UserDefaults.standard.value(forKey: "mini_status") as? String == "1" {
                menuArray.append(myUplodsMenu)
            }
        }
        
        if appD.watchHistoryEnabled == 1 {
            menuArray.append(watchHistoryMenu)
        }
        menuArray.append(updateProfileMenu)
        if bundleName != "Red Eye Valley" && bundleName != "Sigma"{
            if self.appD.isOfflineDownloadEnabled{
                menuArray.append(myDownloadMenu)
            }
        }
        
     //   let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
     //   if targetName == "ThanthiOne" {
       
     //   }
      
       setupStaticMenu()
        
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            let authContext = LAContext()
            let check = authContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
            if authContext.biometryType == .faceID{
                self.menuArray.append(biometricLoginMenu)
            }
            menuArray.append(logoutMenu)
            menuArray.append(deleteMenu)
        }
        
        
    }
    
    func setupStaticMenu(){
      
      var arrMenu: [String] = []
      for i in VDHomePageData.shared.menuModelArray {
          if let menuTitle = i.menuTitle {
              arrMenu.append(menuTitle)
          }
      }

      let termsAndCondition = [
      "title":arrMenu[0],
      "description":LanguageTranslation.shared.getLangString(key: LanguageKey.TERMS_CONDITIONS_SUBTEXT),
      "menuID":"static"]

      let CONTACT_US = [
          "title":arrMenu[1],
          "description":LanguageTranslation.shared.getLangString(key: LanguageKey.CONTACT_US_SUBTEXT),
          "menuID":UDKey.CONTACT_US]
      
    
      let LanguageChange = [
              "title":arrMenu[2],
              "description":LanguageTranslation.shared.getLangString(key: LanguageKey.LANGUAGE_CHANGE_SUBTEXT),
              "menuID":UDKey.LANGUAGE_CHANGE]
      
     
      menuArray.append(termsAndCondition)
      menuArray.append(CONTACT_US)
      menuArray.append(LanguageChange)
    }
  
    func initialSetup(){
        
        self.setBackgroundColor()
        
        self.tableview.backgroundColor = .clear
        self.tableview.separatorColor = UIColor.placeHolderColor()
        self.tableview.tableFooterView = UIView()
        if #available(iOS 15.0, *) {
            tableview.sectionHeaderTopPadding = 0
        }
        if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            self.tableview.tableHeaderView = multiProfileHeaderView
            self.tableview.tableHeaderView?.frame.size = CGSize(width: self.view.frame.width, height: CGFloat(130))
        }else if UserDefaultsManager.shared.requireRegistration == "1"{
            self.tableview.tableHeaderView = profileHeaderView
            self.tableview.tableHeaderView?.frame.size = CGSize(width: self.view.frame.width, height: CGFloat(130))
        }else{
          self.tableview.tableHeaderView = UIView()
          self.tableview.tableHeaderView?.frame.size = CGSize.zero
        }
        
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        ///self.tabBarController?.tabBar.backgroundColor = UIColor.tabBarColor()
        
        //Call Plan API
        //   self.profileViewModel.getMyPlanDetails()
    }
    
    func setUpMultiProfileHeaderView(){
        print(self.multipleProfileViewModel.profileList.count)
    }
    
    func configureNavbar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        
        
        let leftButton = UIButton(type: .custom)
        leftButton.contentHorizontalAlignment = .left
        leftButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        leftButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.SETTINGS), for: .normal)
        leftButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        leftButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: leftButton)
        self.navigationItem.leftBarButtonItems = [ titleLableButtonItem]
        if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            let rightButton = UIButton(type: .custom)
            rightButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_PROFILES), for: .normal)
            rightButton.titleLabel?.font =  UIFont.lblBold().withSize(15)
            rightButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
            rightButton.setImage(UIImage(named: "edit_icon"), for: .normal)
            rightButton.tintColor = UIColor.textColor()
            rightButton.addTarget(self, action: #selector(clickOnMultiProfile), for: .touchUpInside)
            rightButton.contentHorizontalAlignment = .left
            rightButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
            let titleLableButtonItem = UIBarButtonItem(customView: rightButton)
            self.navigationItem.rightBarButtonItems = [ titleLableButtonItem]
        }
        else {
            self.navigationItem.rightBarButtonItems = nil
        }
        
        self.navigationItem.removeBarButtonGlass()
    }
    
    
    @objc func clickOnMultiProfile(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : MultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        viewController.isEditModeEnabled = true
        viewController.comingFromSettingsPage = true
        viewController.hidesBottomBarWhenPushed = true
        self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
    
    
    
    
    func setUpHeaderView(isLogout:Bool){
      let requireRegistration = UserDefaultsManager.shared.requireRegistration == "1"
    
      if requireRegistration {
        setupAccountMenu()
      }else{
        menuArray.removeAll()
        setupStaticMenu()
      }
      
        if requireRegistration && isLogout{
            self.tableview.tableHeaderView = profileHeaderView
            self.tableview.tableHeaderView?.frame.size = CGSize(width: self.view.frame.width, height: CGFloat(130))
        }
 
        let name = isLogout ? LanguageTranslation.shared.getLangString(key: LanguageKey.SIGN_IN).uppercased() : UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
        profileHeaderView.lblName.setLabelDefaultProperty(text:name,font: UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
        
        profileHeaderView.lblEmail.setLabelDefaultProperty(text:UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        profileHeaderView.lblEmail.isHidden = isLogout
        
        profileHeaderView.lblMobile.setLabelDefaultProperty(text:UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        profileHeaderView.lblMobile.isHidden = isLogout
        
        profileHeaderView.btnLogin.setButtonDefaultProperty(title: "", backgroundColor:UIColor.clear)
        profileHeaderView.btnLogin.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        profileHeaderView.btnLogin.isHidden = !isLogout
        
        profileHeaderView.lblSignIn.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CLICK_HERE_TO_LOGIN_YOUR_PROFILE),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left, backgroundColor: UIColor.clear)
        profileHeaderView.lblSignIn.numberOfLines = 2
        profileHeaderView.lblSignIn.isHidden = !isLogout
        
        if self.profileImageUrl != "" && !profileImageUrl.contains("/no-image.") && !isLogout{
            self.profileHeaderView.imgProfile.kf.setImage(with: URL(string: profileImageUrl), placeholder: nil, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
            self.profileHeaderView.imgProfile.contentMode = .scaleAspectFill
        }else{
            profileHeaderView.imgProfile.backgroundColor = UIColor.placeHolderColor()
            profileHeaderView.imgProfile.image = UIImage(named: "avatarProfile")
            profileHeaderView.imgProfile.tintColor = UIColor.textColor()
            self.profileHeaderView.imgProfile.contentMode = .center
        }
        
        hideFieldsAccordingAuthSetting(isLogout:isLogout)
        
        if self.appD.targetName == Target.Sigma{
            profileHeaderView.lblMobile.isHidden = isLogout
        }
        
    }
    
    func hideFieldsAccordingAuthSetting(isLogout:Bool){
        switch UDConstant.getStringFromDefaults(key: UDKey.AUTH_SETTING_TYPE){
        case "1":
            profileHeaderView.lblEmail.isHidden = isLogout
            profileHeaderView.lblMobile.isHidden = true
        case "12":
            profileHeaderView.lblEmail.isHidden = isLogout
            profileHeaderView.lblMobile.isHidden = true
        case "3":
            profileHeaderView.lblEmail.isHidden = true
            profileHeaderView.lblMobile.isHidden = isLogout
        case "34":
            profileHeaderView.lblEmail.isHidden = true
            profileHeaderView.lblMobile.isHidden = isLogout
        case "35":
            profileHeaderView.lblEmail.isHidden = true
            profileHeaderView.lblMobile.isHidden = isLogout
        default: break
        }
    }
    
    // MARK:- Set Callback Function
    
    func setCallBacks(){
        profileViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        profileViewModel.showAlertWithMessage = { message, dismis in
            
            if dismis{
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message)
            }else{
                self.alertUtility.showAlertDefault(vc: self, message: message)
            }
        }
        
        profileViewModel.goToHomePage = { success in
            self.tabBarController?.selectedIndex = 0
        }
        profileViewModel.logoutSuccess = { success in
            self.setUpHeaderView(isLogout: success)
            self.appD.resetHomeTableView = true
            DispatchQueue.main.async {
                self.tableview.reloadData()
            }
        }
        
        profileViewModel.reloadTableView = { success in
            if success {
                DispatchQueue.main.async {
                    self.setUpHeaderView(isLogout: UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "")
                    self.tableview.reloadData()
                }
            }
        }
        
        profileViewModel.setProfileImage = {profileImageUrl in
            let placeholder = UIImage(named: "avatarProfile")
            
            if profileImageUrl.contains("/no-image."){
                self.profileHeaderView.imgProfile.kf.setImage(with: placeholder as? Resource, placeholder: placeholder, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
                self.profileHeaderView.imgProfile.contentMode = .center
            }else{
                self.profileImageUrl = profileImageUrl
                self.profileHeaderView.imgProfile.kf.setImage(with: URL(string: profileImageUrl), placeholder: nil, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
                self.profileHeaderView.imgProfile.contentMode = .scaleAspectFill
            }
        }
        
        profileViewModel.hideAudioStickyPlayerView = { success in
            if success {
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else {
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
            }
        }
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
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
    //MARK: Navigate to Login page.
    @objc func gotoLoginPage(){
        //self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    func gotoEditProfilePage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : PhoenixEditProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EDIT_PROFILE_VIEW_CONTROLLER) as! PhoenixEditProfileViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        viewController.profileImageUrl = self.profileImageUrl
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    
    //MARK: - Go to Subscription Page
    func goToSubscriptionPage(){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    //MARK: - Go to My Uploads Page
    func goToMyUploadsPage(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: nil)
            let myuploadVc = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MY_UPLOADS_VIEW_CONTROLLER) as! MyUploadsViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            myuploadVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(myuploadVc, animated: true)
        }
    }
    
    //MARK: - Go To Settings & Prefrence Page
    func goToSettingsAndPrefrencePage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : PhoenixSettingsAndPrefrenceViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_SETTING_PREFRENCE_VIEW_CONTROLLER) as! PhoenixSettingsAndPrefrenceViewController
        viewController.hidesBottomBarWhenPushed = true
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    //MARK: - Go To Ativate TV Page
    func goToActivateTVPage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : ActivateTVViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.ACTIVATE_TV_VIEW_CONTROLLER) as! ActivateTVViewController
        viewController.hidesBottomBarWhenPushed = true
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    @objc func gotoDeleteAccountPage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_DELETE_ACCOUNT, bundle: nil)
        let viewController : PhoenixDeleteAccountViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DELETE_ACCOUNT_VIEW_CONTROLLER) as! PhoenixDeleteAccountViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    //MARK: Button Action
    @IBAction func loginButtonAction(_ sender: Any) {
        self.gotoLoginPage()
    }
    
    //MARK: - GO To My Plan Page
    func goToMyPlanVC(){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYPLANVIEW_CONTROLLER) as! PhoenixMyPlanViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    //MARK: - Go to Purchase History Page
    func goToPurchaseHistoryPage(){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let purchaseVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_PURCHASE_HISTORY_VIEW_CONTROLLER) as! PhoenixPurchaseHistoryViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        purchaseVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(purchaseVc, animated: true)
    }
    
    
    @IBAction func profileHeaderButtonAction(_ sender: Any) {
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
            self.gotoLoginPage()
        } else {
            return
        }
    }
}

extension PhoenixProfileViewController: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menuArray.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {

        let showPlan = UserDefaults.standard.string(forKey: "currentPlanStatus") == "1"
        let isFreePlan = UserDefaults.standard.string(forKey: "currentIsFreePlan") == "1"
        let currentNextBillingDate = UserDefaults.standard.string(forKey: "currentNextBillingDate")
        let hidePlanDetails = isFreePlan && !showPlan

        return (self.isPlanDetailsCell(indexPath.row)
                && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
                && (currentNextBillingDate != nil && currentNextBillingDate?.isEmpty == false)
                && !hidePlanDetails) ? 75 : 75
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        return configProfileTableViewCell(tableView, cellForRowAt: indexPath)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        //Hide cast mini view
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.castView.isHidden = true
        }
        
        switch menuArray[indexPath.row]["menuID"] {
        case UDKey.SUBSCRIPTION_BUNDLES:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                if UDConstant.getBoolFromDefaults(key: UDKey.IS_SUBSCRIPTION_ENABLED) {
                    self.goToMyPlanVC()
                } else {
                    UIApplication.shared.keyWindow?.makeToast(message: "Subscription not enabled in store", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
            }else{
                self.gotoLoginPage()
            }
            
        case UDKey.PURCHASE_HISTORY:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToPurchaseHistoryPage()
            }else{
                self.gotoLoginPage()
            }
            
        case UDKey.MY_FAVOURITE:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToMyFavourite()
            }else{
                self.gotoLoginPage()
            }
            
        case UDKey.REFER_A_FRIEND:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToReferAFriend()
            }else{
                self.gotoLoginPage()
            }
            
        case UDKey.MY_PLAYLIST:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToMyPlaylist()
            } else {
                self.gotoLoginPage()
            }
            
        case UDKey.MY_LIBRARY:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToMyLibrary()
            }else{
                self.gotoLoginPage()
            }
            
        case UDKey.WATCH_HISTORY:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToWatchHistory()
            }else{
                self.gotoLoginPage()
            }
            
        case UDKey.MY_ACCOUNT:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                gotoEditProfilePage()
            }else{
                self.gotoLoginPage()
            }
        case UDKey.MY_DOWNLOAD:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToDownload()
            }else{
                self.gotoLoginPage()
            }
        case UDKey.MY_UPLOADS:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToMyUploadsPage()
            }else{
                self.gotoLoginPage()
            }
            
        case "static":
            guard let staticUrl = VDHomePageData.shared.menuModelArray[0].url,
                  let url = URL(string: (staticUrl.contains("http") ? staticUrl : "http://\(staticUrl)")) else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                  return
            }
          
            UIApplication.shared.open(url, options: [:]) { success in }
            
        case UDKey.CONTACT_US:
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MENU, bundle: nil)
            let viewController : PhoenixContactUSViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTACT_US_VIEW_CONTROLLER) as! PhoenixContactUSViewController
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
            
        case UDKey.LANGUAGE_CHANGE:
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MENU, bundle: nil)
            let viewController : PhoenixLanguageViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LANGUAGE_VIEW_CONTROLLER) as! PhoenixLanguageViewController
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
            self.closeLeft()
            
        case UDKey.LOGOUT:
            //MARK: Logout is not possible if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_STOP_CASTING_BEFORE_SIGNING_OUT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            profileViewModel.logOut()
            
        case UDKey.DELETE_ACCOUNT:
            //MARK: Delete account is not possible if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_STOP_CASTING_BEFORE_DELETE_ACCOUNT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            self.gotoDeleteAccountPage()
            
        case UDKey.SETTING_MENU :
            self.goToSettingsAndPrefrencePage()
            print("")
            
        case UDKey.ACTIVATE_TV :
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                self.goToActivateTVPage()
            }else{
                self.gotoLoginPage()
            }
            
        default:
            break
        }
    }
    
    func configProfileTableViewCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixProfileTableviewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_PROFILE_TABLEVIEW_CELL, for: indexPath) as! PhoenixProfileTableviewCell
        
        cell.lblPlan.isHidden = !(indexPath.row == 0) || (UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "")
        cell.lblPlan.layer.cornerRadius = cell.lblPlan.frame.height/2
        
        let showPlan = UserDefaults.standard.string(forKey: "currentPlanStatus") == "1"
        let isFreePlan = UserDefaults.standard.string(forKey: "currentIsFreePlan") == "1"

        // Hide plan name header
        let hidePlanDetails = true

        if let planName = UserDefaults.standard.string(forKey: "currentActivePlan") {
            cell.lblPlan.isHidden = false
            cell.lblPlan.text = planName.uppercased()
            cell.lblPlan.backgroundColor = .buttonColor()
            cell.lblPlan.isHidden = hidePlanDetails
        } else {
            cell.lblPlan.isHidden = true
            cell.lblPlan.text = ""
            cell.lblPlan.backgroundColor = .clear
        }
        
        if let planBilling = UserDefaults.standard.string(forKey: "currentNextBillingDate"), !planBilling.isEmpty {
            cell.lblBillingDate.isHidden = false
            cell.lblBillingDate.text = planBilling
            cell.billingStackView.isHidden = false
            cell.lblBillingDate.isHidden = hidePlanDetails
            cell.billingStackView.isHidden = hidePlanDetails
        } else {
            cell.lblBillingDate.isHidden = true
            cell.lblBillingDate.text = ""
            cell.billingStackView.isHidden = true
        }
        
        let isSubscriptionCell = self.isPlanDetailsCell(indexPath.row) && !hidePlanDetails
        cell.lblBilling.isHidden = !isSubscriptionCell || (UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "")
        cell.lblBillingDate.isHidden = !isSubscriptionCell || (UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "")
        cell.lblPlan.isHidden = !isSubscriptionCell || (UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "")
        cell.lblBillingDate.isHidden = true
        cell.billingStackView.isHidden = true
        
        cell.menuTitle = menuArray[indexPath.row]["title"]
        cell.menuDescription = menuArray[indexPath.row]["description"]
        return cell
    }
    
    func isPlanDetailsCell(_ index: Int) -> Bool {
        let cellIndex = menuArray.firstIndex(where: { $0["menuID"] == UDKey.SUBSCRIPTION_BUNDLES })
        if cellIndex == index { return true }
        return false
    }
    
    
    //MARK: - Go To My Library
    func goToMyLibrary(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let myLibraryVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYLIBRARY_VIEW_CONTROLLER) as! PhoenixMyLibraryViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            myLibraryVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(myLibraryVc, animated: true)
        }
    }
    
    //MARKL: - Go To My Playlist
    func goToMyPlaylist(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PLAYLIST, bundle: nil)
            let myPlaylistVc = storyboard.instantiateViewController(withIdentifier: Storyboard.MY_PLAYLIST_VIEWCONTROLLER) as! MyPlaylistListViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            myPlaylistVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(myPlaylistVc, animated: true)
        }
    }
    
    //MARK: - Go To My Favourite
    func goToMyFavourite(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let myFavouriteVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYFAVOURITE_VIEW_CONTROLLER) as! PhoenixMyFavouritesViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            myFavouriteVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(myFavouriteVc, animated: true)
        }
    }
    
    //MARK: - Go To Refer A Friend
    func goToReferAFriend(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let referFriendVc = storyboard.instantiateViewController(withIdentifier: Storyboard.REFER_FRIEND_VIEW_CONTROLLER) as! ReferFriendViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            referFriendVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(referFriendVc, animated: true)
        }
    }
    
    //MARK: - Go To Watch History
    func goToWatchHistory(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let watchHistoryVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_WATCHHISTORY_VIEW_CONTROLLER) as! PhoenixWatchHistoryViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            watchHistoryVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(watchHistoryVc, animated: true)
        }
    }
    
    //MARK: - Go To Download Page
    func goToDownload(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let downloadVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_VIEWCONTROLLER) as! PhoenixMyDownloadViewController
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            // tabBarController.audioStickyPlayer.isHidden = true
            downloadVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(downloadVc, animated: true)
        }
    }
}


extension  PhoenixProfileViewController {
    @objc private func floatyButtonTapped() {
        
        guard (UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil) else {
            self.appD.fromMiniTabbar = true
            self.gotoLoginPage()
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
}
