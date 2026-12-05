//
//  AppDelegate+Extension.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Foundation
import UserNotifications
import Firebase
import FirebaseMessaging
import FBSDKCoreKit
import FBSDKLoginKit
import StoreKit
import CoreData
import Muvi6APISDK
import MediaPlayer
import AVKit
import MuviPlayer
import GoogleInteractiveMediaAds
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseCrashlytics
import FirebaseCore
import GoogleSignIn

extension AppDelegate {
    
    func airplayConnectionChanged() {
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        for output in currentRoute.outputs {
            print("Output Types\(output.portType)")
            if output.portType == AVAudioSession.Port.airPlay {
                print("Airplay Device connected with name: \(output.portName)")
                self.airplayConnected = true
                self.isAirPlayConnected = true
            } else {
                self.airplayConnected = false
                self.isAirPlayConnected = false
            }
        }
    }
    
    func setupNavigationBarColor(_ navColor: UIColor = UIColor.navBarColor()) {
        if #available(iOS 15.0, *) {
            let imageRenderer = UIGraphicsImageRenderer(size:.init(width:100, height:100))
            let backgroundImage = imageRenderer.image { imageView in
                navColor.setFill()
                imageView.fill(.init(x: 0, y: 0, width: 100, height: 100))
            }
            UINavigationBar.appearance().setBackgroundImage(backgroundImage, for: .default)
            
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = navColor
            appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.textColor(),
                                              NSAttributedString.Key.font: UIFont.navBarFont()]
            UINavigationBar.appearance().standardAppearance = appearance;
            UINavigationBar.appearance().scrollEdgeAppearance = UINavigationBar.appearance().standardAppearance
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).standardAppearance = appearance
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).scrollEdgeAppearance = UINavigationBar.appearance().standardAppearance
        } else {
            UINavigationBar.appearance().barTintColor = navColor
            UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.white]
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).barTintColor = navColor
            
        }
    }
    
    func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playback)
            try audioSession.setActive(true, options: [])
        } catch {}
    }
    
    func logUser() {
        Crashlytics.crashlytics().setCustomValue("Email", forKey: "muvi@muvi.com")
        Crashlytics.crashlytics().setCustomValue("Name", forKey: "Muvi")
        Crashlytics.crashlytics().setCustomValue("Identifire", forKey: "12345")
        
    }
    
    func showAlert() {
        let objAlert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD_SUCCEEDED), preferredStyle: UIAlertController.Style.alert)
        objAlert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default, handler: nil))
        UIApplication.shared.keyWindow?.rootViewController?.present(objAlert, animated: true, completion: nil)
    }
    
    func switchToDataTab(){
        let op3 = BlockOperation {
            self.language()
        }
        apiQueue.addOperation(op3)
    }
    
    func topViewController() -> UIViewController? {

        guard let window = self.window,
              let rootViewController = window.rootViewController else {
            return nil
        }

        return self.topViewControllerWithRootViewController(rootViewController)
    }
    
    func topViewControllerWithRootViewController(_ rootViewController: UIViewController?) -> UIViewController? {
        if rootViewController == nil {
            return nil
        }
        
        if rootViewController!.isKind(of: UITabBarController.self) {
            let tabBarController: UITabBarController = (rootViewController as? UITabBarController)!
            return self.topViewControllerWithRootViewController(tabBarController.selectedViewController)
        }
        else {
            if rootViewController!.isKind(of: UINavigationController.self) {
                let navigationController: UINavigationController = (rootViewController as? UINavigationController)!
                return self.topViewControllerWithRootViewController(navigationController.visibleViewController)
            }
            else {
                if (rootViewController!.presentedViewController != nil) {
                    let presentedViewController: UIViewController = rootViewController!.presentedViewController!
                    return self.topViewControllerWithRootViewController(presentedViewController)
                }
                else {
                    return rootViewController
                }
            }
        }
    }
    
//    func goToPhoenixApp(){
//        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
//        if targetName == "Muvi Onyx"{
//            goToMuviOnyxTarget()
//        } else {
//            UserDefaults.standard.set(true, forKey: "isGetStarted")
//            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
//            let viewController : PhoenixSplashScreenViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_SPLASH_SCREENVIEW_CONTROLLER) as! PhoenixSplashScreenViewController
//            window = UIWindow(frame: UIScreen.main.bounds)
//            window?.backgroundColor = UIColor.black
//            window?.rootViewController = viewController
//            window?.makeKeyAndVisible()
//        }
//    }
    
    func goToPhoenixApp() {
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""

        if targetName == "Muvi Onyx" {
            goToMuviOnyxTarget()
        }
        else {
            UserDefaults.standard.set(true, forKey: "isGetStarted")

            let storyboard = UIStoryboard(
                name: Storyboard.PHOENIX_MAIN,
                bundle: nil
            )

            let viewController =
                storyboard.instantiateViewController(
                    withIdentifier: Storyboard.PHOENIX_SPLASH_SCREENVIEW_CONTROLLER
                ) as! PhoenixSplashScreenViewController

            print("Splash VC:", viewController)
            print("Splash view:", viewController.view)

            window?.backgroundColor = .black
            window?.rootViewController = viewController
            window?.makeKeyAndVisible()

            print("AppDelegate window:", window as Any)
            print("Root:", window?.rootViewController as Any)
        }
    }
    
    func goToMuviOnyxTarget(){
        AudioPlayerManager.shared.stop(clearQueue: true)
        self.currentQueue.removeAll()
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
        UserDefaults.standard.removeObject(forKey: "showMini")
        
        MuviPIPVideoPlayer.shared.destroy()
        UIApplication.shared.endReceivingRemoteControlEvents()
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [:]
        
        self.subscriptionPlans.removeAll()
        self.subscribedPPVPlans.removeAll()
        self.unsubscribedPPVPlans.removeAll()
        
        UserDefaults.standard.synchronize()
        
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc : AdminnSignupViewController = storyboard.instantiateViewController(withIdentifier: "AdminnSignupViewController") as! AdminnSignupViewController
        vc.isConnected = true
        let navigationController = UINavigationController(rootViewController: vc)
        
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.backgroundColor = UIColor.black
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
    
    func beginBackgroundUpdateTask() -> UIBackgroundTaskIdentifier {
        return UIApplication.shared.beginBackgroundTask(expirationHandler: {})
    }
    
    func endBackgroundUpdateTask(taskID: UIBackgroundTaskIdentifier) {
        UIApplication.shared.endBackgroundTask(taskID)
    }
    
    func language(){
        print("coming here for lang")
        self.objectC?.getLanguageList(params: ["authToken": self.authToken], url: self.appBaseUrl + "getLanguageList") {
            (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    let vc : IntentnetViewControllert = storyboard.instantiateViewController(withIdentifier: "IntentnetViewControllert") as! IntentnetViewControllert
                    //vc.isConnected = true
                    vc.labelText = self.labelText
                    vc.retryButtonTitle = self.retryButtonTitle
                    let navigationController = UINavigationController(rootViewController: vc)
                    
                    self.window = UIWindow(frame: UIScreen.main.bounds)
                    self.window?.backgroundColor = UIColor.black
                    self.window?.rootViewController = navigationController
                    self.window?.makeKeyAndVisible()
                    
                }
                else
                {
                    print("Language coming")
                    
                    if let c = UserDefaults.standard.string(forKey: "LangChoose")
                    {
                        self.lang = c
                        print("Default Language:-\(c)")
                    }
                    //self.checkForlogin()
                    
                    // self.getSectionList()
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    print(targetName)
                    
                    let op6 = BlockOperation {
                        self.getnoofunreadNotification()
                    }
                    self.apiQueue.addOperation(op6)
                    
                    self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
                }
                
                
            })
        }
    }
    @objc func checkFcmToken(){
        if let token = Messaging.messaging().fcmToken {
            self.token = token
        }
        
        if self.isTokenSend == false{
            self.timer?.invalidate()
            self.isTokenSend = true
            self.registerFcmDevice()
        }
        
    }
    func getnoofunreadNotification(){
        let deviceID = getUniqueDeviceIdentifierAsString()//UIDevice.current.identifierForVendor?.uuidString
        self.noticount(["authToken": self.authToken,"device_id": deviceID], url: self.appBaseUrl + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                
            })
        }
    }
    ////GetNoOfUnreadNotification
    func noticount(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(self.authToken, forHTTPHeaderField: "authToken")
        
        let deviceID = getUniqueDeviceIdentifierAsString()//UIDevice.current.identifierForVendor?.uuidString
        print("Uniqu Device Id:- \(deviceID)")
        
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else{
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                return
            }
            
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                
                
                if let parseJSON = json {
                    
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["status"] as? String {
                        if success == "Success"{
                            let defaults = UserDefaults.standard
                            //self.count = parseJSON["count"] as? Int
                            defaults.set(parseJSON["count"] as? String ?? "", forKey: "countt") //Int
                            
                        }else{
                            postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.DATA_RECEIVED))
                        }
                        
                        postCompleted(true, LanguageTranslation.shared.getLangString(key: LanguageKey.DATA_RECEIVED))
                        
                    }
                    return
                }
                else {
                    postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                }
            }
            catch {
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
            }
        })
        
        task.resume()
    }
    @objc func registerFcmDevice() {
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        if let token = Messaging.messaging().fcmToken {
            self.token = token
        }
        
        self.sendFcmToken(params: ["authToken": self.authToken,"device_id": deviceID,"device_type":"2","fcm_token":self.token], url: self.appBaseUrl + "RegisterMyDevice") { (succeeded: Bool, msg: String) -> () in
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                
                if(!succeeded){
                    
                    print("error in seding")
                }
                else
                {
                    print("sucessfully sent")
                }
            })
        }
    }
    func sendFcmToken( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        var _: NSError?
        if let token = Messaging.messaging().fcmToken {
            self.token = token
        }
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        request.setValue(self.authToken, forHTTPHeaderField: "authToken")
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.setValue("2", forHTTPHeaderField: "device_type")
        request.setValue(self.token, forHTTPHeaderField: "fcm_token")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                return
            }
            var _: NSError?
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    postCompleted(true, LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_SOMETHING_WENT_WRONG))
                }
            }
            catch {
                // report error
            }
        })
        
        task.resume()
        
    }
   
    
    func getSectionList(){
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.User_id = UserDefaults.standard.string(forKey: "id")
        }else{
            self.User_id = ""
        }
        self.window = UIWindow(frame: UIScreen.main.bounds)
        
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        //mainViewController.mainArray = self.mainArray
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.window?.rootViewController = slideMenuController
        self.window?.makeKeyAndVisible()
    }
    func getMenuList() {
        self.objectC?.getmenulist(["authToken": self.authToken,"lang_code": self.lang], url: self.appBaseUrl + "getAppMenu") {
            (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                if(!succeeded){
                    
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    let vc : IntentnetViewControllert = storyboard.instantiateViewController(withIdentifier: "IntentnetViewControllert") as! IntentnetViewControllert
                    //vc.isConnected = true
                    vc.labelText = self.labelText
                    vc.retryButtonTitle = self.retryButtonTitle
                    let navigationController = UINavigationController(rootViewController: vc)
                    
                    self.window = UIWindow(frame: UIScreen.main.bounds)
                    self.window?.backgroundColor = UIColor.black
                    self.window?.rootViewController = navigationController
                    self.window?.makeKeyAndVisible()
                    
                }
                else
                {
                    print("LangPost success")
                    print("menu is coming according to language")
                    
                    self.window = UIWindow(frame: UIScreen.main.bounds)
                    
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    // start from here now
                    
                    let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                    //mainViewController.mainArray = self.mainArray
                    let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                    
                    let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                    
                    // leftViewController. = nvc
                    
                    let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                    //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                    self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                    self.window?.rootViewController = slideMenuController
                    self.window?.makeKeyAndVisible()
                    
                }
            })
        }
        
    }
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        var strApplicationUUID = ""
        if let c = SAMKeychain.password(forService: appName, account: "incoding")
        {
            strApplicationUUID = c
            return strApplicationUUID
            
        }
        else{
            strApplicationUUID = (UIDevice.current.identifierForVendor?.uuidString)!
            SAMKeychain.setPassword(strApplicationUUID, forService: appName, account: "incoding")
        }
        return strApplicationUUID
    }
    func checkForlogin() {
        
        self.isRegistrationEnabled(params: ["authToken": self.authToken], url: self.appBaseUrl + "isRegistrationEnabled") {
            (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
            })
        }
    }
    
    
    //=====
    
    // MARK: - Refresh Token related Work
    func refreshAuthorisationToken() {
        ApiGateway.shared.refreshToken() { _, _ in }
    }
    
    func logoutWhenTokenExpired() {
        UserDefaults.standard.removeObject(forKey: "Keylogin")
        UserDefaults.standard.removeObject(forKey: "id")
        UserDefaults.standard.removeObject(forKey: "registeredemail")
        UserDefaults.standard.removeObject(forKey: "subscribed")
        UserDefaults.standard.removeObject(forKey: "loginDate")
        UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
        
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        self.subscriptionPlans.removeAll()
        self.subscribedPPVPlans.removeAll()
        self.unsubscribedPPVPlans.removeAll()
        
        UserDefaults.standard.synchronize()
        NSLog("Removed Key")
        //                        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        //                        UserDefaults.standard.removeObject(forKey: "sectionId")
        //                        UserDefaults.standard.removeObject(forKey: "sectionList")
        //                        UserDefaults.standard.removeObject(forKey: "totalContent")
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
        
        //        if let con = UserDefaults.standard.string(forKey: "logout_success")
        //        {
        //            UIApplication.shared.keyWindow?.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        //
        //        }else{
        //
        //            UIApplication.shared.keyWindow?.makeToast(message: "Logout Success", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        //        }
        
        //        let defaults = UserDefaults.standard
        //        let login_history_id = defaults.string(forKey: "login_history_id")
        
    }
    
    /// isRegistrationEnabled : registrartion enable or disable check
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: _succeeded and _msg
    
    func isRegistrationEnabledOffline(data: Data) -> (Bool, String) {
        do {
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            if let parseJSON = json {
                // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                if let success = parseJSON["code"] as? Int {
                    print("Succes: \(success)")
                    
                    let defaults = UserDefaults.standard
                    
                    //ENABLE OR DISABLE API DATA CACHING
                    defaults.set(true, forKey: "APIDataCaching")
                    defaults.set(60 * 60000, forKey: "APIDataCachingExpireTime")
                    
                    if success == 455{
                        //postCompleted(false, "Authentication Failure")
                        
                        //rating enable from CMS
                        defaults.set(parseJSON["isRating"] as? Int, forKey: "isRatingEnable")
                        
                        // is_login_required_for_freecontent from CMS
                        defaults.set(parseJSON["is_login_required_for_freecontent"] as? Int ?? 0, forKey: "is_login_required_for_freecontent")
                        
                        //favourite enable from CMS
                        // defaults.set(parseJSON["has_favourite"] as? String, forKey: "isFavEnable")
                        
                        
                        //chromecast enable from CMS
                        defaults.set(parseJSON["chromecast"] as? Int, forKey: "isChromecastEnable")
                        
                        
                        //offline enable from CMS
                        //  defaults.set(parseJSON["is_offline"] as? Int, forKey: "isOfflineEnable")
                        
                        
                        print("LoginNOTAvail")
                        let login_avail = parseJSON["is_login"] as? Int ?? 0
                        let lib = parseJSON["isMylibrary"] as? Int
                        
                        let deviceRestrict = parseJSON["isRestrictDevice"] as? Int
                        let streamRestrict = parseJSON["is_streaming_restriction"] as? Int ?? 1
                        let watch_history = parseJSON["watch_history"] as? Int
                        let resume_watch_status = parseJSON["resume_watch_status"] as? Int
                        let resume_watch_last_seen_status = parseJSON["resume_watch_last_seen_status"] as? Int ?? 1
                        let is_autoplay_enabled = parseJSON["is_autoplay_enabled"] as? Int
                        let playout = parseJSON["playout"] as? Int
                        let favourite = parseJSON["has_favourite"] as? Int
                        let isOfflineEnable = parseJSON["is_offline"] as? Int
                        
                        let fb_dic = parseJSON["facebook"] as? NSDictionary
                        let google_dic = parseJSON["google"] as? NSDictionary
                        
                        let fb_status = fb_dic!["status"] as? Int
                        let google_status = google_dic!["status"] as? Int
                        let isChromecastEnable = parseJSON["chromecast"] as? Int
                        let chromecast_splash_image_url = parseJSON["chromecast_splash_image_url"] as? String
                        //is_login_required_for_freecontent
                        let is_login_required_for_freecontent = parseJSON["is_login_required_for_freecontent"] as? Int ?? 0
                        
                        // is_notifiactionEnabled
                        let is_notification_enabled = parseJSON["is_notification_enabled"] as? Int ?? 0
                        if is_notification_enabled == 1{
                            defaults.set("1", forKey: "is_notification_enabled")
                        }
                        else{
                            defaults.set("0", forKey: "is_notification_enabled")
                        }
                        if let con = parseJSON["isPlayList"] as? Int
                        {
                            defaults.setValue(con, forKey: "isPlayList")
                        }else
                        {
                            defaults.setValue("0", forKey: "isPlayList")
                        }
                        
                        if let con = parseJSON["isQueue"] as? Int
                        {
                            defaults.setValue(con, forKey: "isQueue")
                        }else
                        {
                            defaults.setValue("0", forKey: "isQueue")
                        }
                        
                        //is_registration_enabled
                        let is_registration_enabled = parseJSON["is_registration_enabled"] as? Int ?? 0
                        
                        
                        
                        if is_registration_enabled == 1{
                            defaults.set("1", forKey: "is_registration_enabled")
                        }
                        else{
                            defaults.set("1", forKey: "is_registration_enabled")
                        }
                        
                        //is_ugc_enabled
                        let is_ugc_enabled = parseJSON["is_ugc_enabled"] as? Int
                        
                        self.posterWidth = parseJSON["vertical_poster_width"] as? Int ?? 0
                        self.posterHeight = parseJSON["vertical_poster_height"] as? Int ?? 0
                        self.bannerWidth = parseJSON["banner_width"] as? Int ?? 0
                        self.bannerHeight = parseJSON["banner_height"] as? Int ?? 0
                        
                        if is_ugc_enabled == 1 {
                            defaults.set("1", forKey: "is_ugc_enabled")
                        }
                        else{
                            defaults.set("0", forKey: "is_ugc_enabled")
                        }
                        
                        if isChromecastEnable == 1{
                            defaults.set(chromecast_splash_image_url, forKey: "chromecast_splash_image_url")
                        }
                        else{
                            defaults.set("", forKey: "chromecast_splash_image_url")
                        }
                        
                        if login_avail == 1{
                            defaults.set("1", forKey: "isLoginAvail")
                        }
                        else{
                            defaults.set("1", forKey: "isLoginAvail")
                        }
                        if isOfflineEnable == 1{
                            defaults.set("1", forKey: "isOfflineEnable")
                        }
                        else{
                            defaults.set("0", forKey: "isOfflineEnable")
                        }
                        if favourite == 1{
                            defaults.set("1", forKey: "isFavEnable")
                        }
                        else{
                            defaults.set("0", forKey: "isFavEnable")
                        }
                        if deviceRestrict == 1{
                            defaults.set("1", forKey: "deviceRestrict")
                        }
                        else{
                            defaults.set("0", forKey: "deviceRestrict")
                        }
                        
                        if lib == 1{
                            defaults.set("1", forKey: "isMyLib")
                        } else{
                            defaults.set("0", forKey: "isMyLib")
                        }
                        if streamRestrict == 1{
                            defaults.set("1", forKey: "isStream")
                        } else{
                            defaults.set("0", forKey: "isStream")
                        }
                        
                        if watch_history == 1{
                            defaults.set("1", forKey: "watch_status")
                        } else{
                            defaults.set("0", forKey: "watch_status")
                        }
                        if resume_watch_status == 1{
                            defaults.set("1", forKey: "resume_watch_status")
                        } else{
                            defaults.set("0", forKey: "resume_watch_status")
                        }
                        if resume_watch_last_seen_status == 1{
                            defaults.set("1", forKey: "resume_watch_last_seen_status")
                        } else{
                            defaults.set("0", forKey: "resume_watch_last_seen_status")
                        }
                        if is_autoplay_enabled == 1{
                            defaults.set(true, forKey: "is_autoplay_enabled")
                        } else{
                            defaults.set(false, forKey: "is_autoplay_enabled")
                        }
                        self.isAutoPlayEnable = UserDefaults.standard.bool(forKey: "is_autoplay_enabled")
                        if playout == 1{
                            defaults.set("1", forKey: "playout")
                        } else{
                            defaults.set("0", forKey: "playout")
                        }
                        if fb_status == 1{
                            defaults.set("1", forKey: "fb_status")
                        } else{
                            defaults.set("0", forKey: "fb_status")
                        }
                        if google_status == 1{
                            defaults.set("1", forKey: "google_status")
                        } else{
                            defaults.set("0", forKey: "google_status")
                        }
                        if is_login_required_for_freecontent == 1{
                            defaults.set("1", forKey: "is_login_required_for_freecontent")
                        } else{
                            defaults.set("0", forKey: "is_login_required_for_freecontent")
                        }
                    }
                    
                    else if success == 200
                    {
                        
                        let defaults = UserDefaults.standard
                        
                        defaults.set(parseJSON["signup_step"] as? Int, forKey: "isSignupAvail")
                        
                        //rating enable from CMS
                        defaults.set(parseJSON["isRating"] as? Int, forKey: "isRatingEnable")
                        
                        //favourite enable from CMS
                        // defaults.set(parseJSON["has_favourite"] as? String, forKey: "isFavEnable")
                        
                        // is_login_required_for_freecontent from CMS
                        defaults.set(parseJSON["is_login_required_for_freecontent"] as? Int ?? 0, forKey: "is_login_required_for_freecontent")
                        
                        //chromecast enable from CMS
                        defaults.set(parseJSON["chromecast"] as? Int, forKey: "isChromecastEnable")
                        
                        
                        //offline enable from CMS
                        defaults.set(parseJSON["is_offline"] as? Int, forKey: "isOfflineEnable")
                        
                        
                        let streamRestrict = parseJSON["is_streaming_restriction"] as? Int
                        
                        print("LoginAvail:\(String(describing: defaults.string(forKey: "isChromecastEnable")))")
                        let is_login_required_for_freecontent = parseJSON["is_login_required_for_freecontent"] as? Int ?? 0
                        let login_avail = parseJSON["is_login"] as? Int ?? 0
                        let lib = parseJSON["isMylibrary"] as? Int
                        let deviceRestrict = parseJSON["isRestrictDevice"] as? Int
                        
                        let watch_history = parseJSON["watch_history"] as? Int
                        let resume_watch_status = parseJSON["resume_watch_status"] as? Int
                        let resume_watch_last_seen_status = parseJSON["resume_watch_last_seen_status"] as? Int
                        let is_autoplay_enabled = parseJSON["is_autoplay_enabled"] as? Int
                        let playout = parseJSON["playout"] as? Int
                        let favourite = parseJSON["has_favourite"] as? Int
                        let isOfflineEnable = parseJSON["is_offline"] as? Int
                        
                        let fb_dic = parseJSON["facebook"] as? NSDictionary ?? NSDictionary()
                        let google_dic = parseJSON["google"] as? NSDictionary ?? NSDictionary()
                        
                        let fb_status = fb_dic["status"] as? Int
                        let google_status = google_dic["status"] as? Int
                        let isChromecastEnable = parseJSON["chromecast"] as? Int
                        // is_notifiactionEnabled
                        let is_notification_enabled = parseJSON["is_notification_enabled"] as? Int
                        if is_notification_enabled == 1{
                            defaults.set("1", forKey: "is_notification_enabled")
                        }
                        else{
                            defaults.set("0", forKey: "is_notification_enabled")
                        }
                        if let con = parseJSON["isPlayList"] as? Int
                        {
                            defaults.setValue(con, forKey: "isPlayList")
                        }else
                        {
                            defaults.setValue("0", forKey: "isPlayList")
                        }
                        
                        if let con = parseJSON["isQueue"] as? Int
                        {
                            defaults.setValue(con, forKey: "isQueue")
                        }else
                        {
                            defaults.setValue("0", forKey: "isQueue")
                        }
                        
                        //is_registration_enabled
                        let is_registration_enabled = parseJSON["is_registration_enabled"] as? Int ?? 0
                        
                        if is_registration_enabled == 1{
                            defaults.set("1", forKey: "is_registration_enabled")
                        }
                        else{
                            defaults.set("1", forKey: "is_registration_enabled")
                        }
                        
                        //is_ugc_enabled
                        let is_ugc_enabled = parseJSON["is_ugc_enabled"] as? Int
                        
                        self.posterWidth = parseJSON["vertical_poster_width"] as? Int ?? 0
                        self.posterHeight = parseJSON["vertical_poster_height"] as? Int ?? 0
                        self.bannerWidth = parseJSON["banner_width"] as? Int ?? 0
                        self.bannerHeight = parseJSON["banner_height"] as? Int ?? 0
                        
                        if is_ugc_enabled == 1 {
                            defaults.set("1", forKey: "is_ugc_enabled")
                        }
                        else{
                            defaults.set("0", forKey: "is_ugc_enabled")
                        }
                        
                        
                        let chromecast_splash_image_url = parseJSON["chromecast_splash_image_url"] as? String
                        
                        if isChromecastEnable == 1{
                            defaults.set(chromecast_splash_image_url, forKey: "chromecast_splash_image_url")
                        }
                        else{
                            defaults.set("", forKey: "chromecast_splash_image_url")
                        }
                        if login_avail == 1{
                            defaults.set("1", forKey: "isLoginAvail")
                        }
                        else{
                            defaults.set("1", forKey: "isLoginAvail")
                        }
                        
                        if isOfflineEnable == 1{
                            defaults.set("1", forKey: "isOfflineEnable")
                        }
                        else{
                            defaults.set("0", forKey: "isOfflineEnable")
                        }
                        
                        if favourite == 1{
                            defaults.set("1", forKey: "isFavEnable")
                        }
                        else{
                            defaults.set("0", forKey: "isFavEnable")
                        }
                        if deviceRestrict == 1{
                            defaults.set("1", forKey: "deviceRestrict")
                        }
                        else{
                            defaults.set("0", forKey: "deviceRestrict")
                        }
                        
                        if lib == 1{
                            defaults.set("1", forKey: "isMyLib")
                        } else{
                            defaults.set("0", forKey: "isMyLib")
                        }
                        
                        if streamRestrict == 1{
                            defaults.set("1", forKey: "isStream")
                        } else{
                            defaults.set("0", forKey: "isStream")
                        }
                        if watch_history == 1{
                            defaults.set("1", forKey: "watch_status")
                        } else{
                            defaults.set("0", forKey: "watch_status")
                        }
                        if resume_watch_status == 1{
                            defaults.set("1", forKey: "resume_watch_status")
                        } else{
                            defaults.set("0", forKey: "resume_watch_status")
                        }
                        if resume_watch_last_seen_status == 1{
                            defaults.set("1", forKey: "resume_watch_last_seen_status")
                        } else{
                            defaults.set("0", forKey: "resume_watch_last_seen_status")
                        }
                        if is_autoplay_enabled == 1{
                            defaults.set(true, forKey: "is_autoplay_enabled")
                        } else{
                            defaults.set(false, forKey: "is_autoplay_enabled")
                        }
                        self.isAutoPlayEnable = UserDefaults.standard.bool(forKey: "is_autoplay_enabled")
                        if playout == 1{
                            defaults.set("1", forKey: "playout")
                        } else{
                            defaults.set("0", forKey: "playout")
                        }
                        if fb_status == 1{
                            defaults.set("1", forKey: "fb_status")
                        } else{
                            defaults.set("0", forKey: "fb_status")
                        }
                        if google_status == 1{
                            defaults.set("1", forKey: "google_status")
                        } else{
                            defaults.set("0", forKey: "google_status")
                        }
                        if is_login_required_for_freecontent == 1{
                            defaults.set("1", forKey: "is_login_required_for_freecontent")
                        } else{
                            defaults.set("0", forKey: "is_login_required_for_freecontent")
                        }
                        
                        return (true, LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_CHECK_YOUR_EMAIL_FOR_PASSWORD_RESET))
                    }
                    else{
                        return(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                    }
                    
                }
                return (false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
            }
            else {
                
                return (false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
            }
        }
        catch {
            return (false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
        }
    }
    
    
    func isRegistrationEnabled( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        //var request = URLRequest(url:myUrl!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            let dataArray = self.isRegistrationEnabledOffline(data: data)
            if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                Storage.addObject(data, to: .caches, as: "isRegistrationEnabled.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
            }
            postCompleted(dataArray.0, dataArray.1)
            
        })
        
        task.resume()
    }
    
    func makeThumbnailFromText(_ text: String) -> UIImage {
        // some variables that control the size of the image we create, what font to use, etc.
        
        struct LineOfText {
            var string: String
            var size: CGSize
        }
        
        let imageSize = CGSize(width: 80, height: 80)
        let fontSize: CGFloat = 13.0
        let fontName = "OpenSans"
        let font = UIFont(name: fontName, size: fontSize)!
        let lineSpacing = fontSize * 1.2
        
        // set up the context and the font
        
        UIGraphicsBeginImageContextWithOptions(imageSize, false, 0)
        let attributes = [NSAttributedString.Key.font: font]
        
        // some variables we use for figuring out the words in the string and how to arrange them on lines of text
        
        let words = text.components(separatedBy: " ")
        var lines = [LineOfText]()
        var lineThusFar: LineOfText?
        
        // let's figure out the lines by examining the size of the rendered text and seeing whether it fits or not and
        // figure out where we should break our lines (as well as using that to figure out how to center the text)
        
        for word in words {
            let currentLine = lineThusFar?.string == nil ? word : "\(lineThusFar!.string) \(word)"
            let size = currentLine.size(withAttributes: attributes)
            if size.width > imageSize.width && lineThusFar != nil {
                lines.append(lineThusFar!)
                lineThusFar = LineOfText(string: word, size: word.size(withAttributes: attributes))
            } else {
                lineThusFar = LineOfText(string: currentLine, size: size)
            }
        }
        if lineThusFar != nil { lines.append(lineThusFar!) }
        
        // now write the lines of text we figured out above
        
        let totalSize = CGFloat(lines.count - 1) * lineSpacing + fontSize
        let topMargin = (imageSize.height - totalSize) / 2.0
        
        for (index, line) in lines.enumerated() {
            let x = (imageSize.width - line.size.width) / 2.0
            let y = topMargin + CGFloat(index) * lineSpacing
            line.string.draw(at: CGPoint(x: x, y: y), withAttributes: attributes)
        }
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
    }
}


// [START ios_10_message_handling]

//extension AppDelegate {
//    
//    func gotoDownload(){
//        
//        if MuviTemplate.shared.activeTemplate == .Raiden {
//            
//            guard self.topViewController()?.isKind(of: RaidenMyDownloadViewController.self) == false else { return }
//            guard self.topViewController()?.isKind(of: RaidenDownloadsChildViewController.self) == false else {
//                self.topViewController()?.navigationController?.popViewController(animated: false)
//                return
//            }
//            self.gotoRaidenDownloads()
//            
//        } else {
//            
//            guard self.topViewController()?.isKind(of: PhoenixMyDownloadViewController.self) == false else { return }
//            guard self.topViewController()?.isKind(of: PhoenixDownloadsChildViewController.self) == false else {
//                self.topViewController()?.navigationController?.popViewController(animated: false)
//                return
//            }
//            self.gotoPhoenixDownloads()
//        }
//        
//    }
//    
//    @objc func closeAudioPlayer(){
//        if sleepTimerTime != 0{
//            guard  let savedTimer = UserDefaults.standard.value(forKey: "TimerValue") as? [String:Any]else {
//                return
//            }
//            self.sleepTimerTime = savedTimer["time"] as? Int ?? 0
//        }
//        else{
//            sleepTimerTime = sleepTimerTime-1
//            if sleepTimerTime == 0{
//                AudioPlayerManager.shared.stop()
//                self.sleepTimer?.invalidate()
//            }
//            else{
//                print("Sleep Time left :- \(sleepTimerTime)")
//            }
//        }
//    }
//    
//    func gotoPhoenixDownloads() {
//        
//        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
//        let downloadVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_VIEWCONTROLLER) as! PhoenixMyDownloadViewController
//        
//        downloadVc.isNoInternet = true
//        
//        downloadVc.internetRestored = { _ in
//            downloadVc.dismiss(animated: false)
//            self.goToPhoenixApp()
//        }
//        downloadVc.hidesBottomBarWhenPushed = true
//        let navC = UINavigationController(rootViewController: downloadVc)
//        navC.modalPresentationStyle = .fullScreen
//        self.topViewController()?.present(navC, animated: false)
//    }
//    
//    func gotoRaidenDownloads() {
//        
//        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_PROFILE, bundle: nil)
//        let downloadVc = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MYDOWNLOAD_VC) as! RaidenMyDownloadViewController
//        
//        downloadVc.isNoInternet = true
//        
//        downloadVc.internetRestored = { _ in
//            downloadVc.dismiss(animated: false)
//            self.goToPhoenixApp()
//        }
//        downloadVc.hidesBottomBarWhenPushed = true
//        let navC = UINavigationController(rootViewController: downloadVc)
//        navC.modalPresentationStyle = .fullScreen
//        self.topViewController()?.present(navC, animated: false)
//    }
//    
//}






