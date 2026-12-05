//
//  OptionMenu.swift
//  Vishwam.tv
//
//  Created by MUVI on 11/12/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import MZDownloadManager
class OptionMenu
    
{
    var menuShow = false
    var objectC = Controller()
    let appD = UIApplication.shared.delegate as! AppDelegate
    var menuContent : [String] = [String]()
    
    var prfle = "Profile"
    var lang = "Language"
    //var downld = "My Downloads"
    //var fev = "My Favourite"
    var lgn = "Login"
    var lgout = "Logout"
    var notify = "Notification"
    var reg = "Register"
    var purchse_histy = "Purchase History"
    var my_plan = "My Plans"
    var alertUtility = AlertUtility()
    var sessionId = ""
    ///Store Key Value
    let valueOfPurchaseHistory = UserDefaults.standard.string(forKey: "purchase_history_status")
    let valueOfMyPlans = UserDefaults.standard.string(forKey: "my_plan_status")
    let valueOfnotification = UserDefaults.standard.string(forKey: "is_notification_enabled")
    
    lazy var downloadManager: MZDownloadManager = {
        [unowned self] in
        
        var sessionIdentifer: String = ""
        if self.appD.currentDownloadContent == ""{
            
        }
        else{
            if let c = UserDefaults.standard.string(forKey: self.appD.currentDownloadContent){
                sessionIdentifer = c
                self.sessionId = c
            }
        }
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        var completion = appDelegate.backgroundSessionCompletionHandler
        
        let downloadmanager = MZDownloadManager(session: sessionIdentifer, delegate: self, completion: completion)
        return downloadmanager
        }()
    
    
    func rightMenu(controller: ActionBarNavController,menuShow: Bool){
        
        var menu = menuShow
        
        // controller.setMenuList([].append(x)!)
        //handling menu with if let by dipya
        //profile
        
        if let con = UserDefaults.standard.string(forKey: "profile"){
            prfle = con
        }
        
        //language
        
        if let con = UserDefaults.standard.string(forKey: "language_popup_language"){
            lang = con
        }
        
        //login
        
        if let con = UserDefaults.standard.string(forKey: "login"){
            lgn = con
        }
        
        //logout
        
        if let con = UserDefaults.standard.string(forKey: "logout"){
            lgout = con
        }
        
        // notify
        
        /*if let con = UserDefaults.standard.string(forKey: "notify"){
         //notify = con
         }
         else
         {
         
         
         }*/
        let con = UserDefaults.standard.integer(forKey: "countt")
        let defaults = UserDefaults.standard
        
        if con == 0{
            self.notify = "Notification"
            // defaults.setValue(self.notify, forKey: "notify")
            
            
            self.notify = defaults.string(forKey: "notification_title") ?? "Notification"
            
            defaults.synchronize()
        }else{
            self.notify = "Notification (\(con))"
            //defaults.setValue(self.notify, forKey: "notify")
            
            self.notify = defaults.string(forKey: "notification_title") ?? "Notification (\(con))"
            self.notify += "(\(con))"
            defaults.synchronize()
            
        }
        print("Notifications123: \(notify)")
        
        //register
        
        if let con = UserDefaults.standard.string(forKey: "btn_register"){
            reg = con
        }
        
        //purchase history
        
        if let con = UserDefaults.standard.string(forKey: "purchase_history"){
            purchse_histy = con
        }
        
        
        
        //  controller.showDropDownMenu()
        //santanu
        
        
        
        
        
        if menu == false {
            /////////////////////////////santanu, june 21, 2018
            if let con = UserDefaults.standard.string(forKey: "Keylogin")
            {
                if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                    
                    
                        if valueOfnotification == "1" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "1"{
                            controller.setMenuList([prfle,notify,purchse_histy,my_plan,lgout])
                        }
                        else if valueOfnotification == "0" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "1" {
                            controller.setMenuList([prfle,purchse_histy,my_plan,lgout])
                        }
                        else if valueOfnotification == "1" && valueOfPurchaseHistory == "0" && valueOfMyPlans == "1"{
                            controller.setMenuList([prfle,notify,my_plan,lgout])
                        }
                        else if valueOfnotification == "1" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "0"{
                            controller.setMenuList([prfle,notify,purchse_histy,lgout])
                        }
                        else if valueOfnotification == "0" && valueOfPurchaseHistory == "0" && valueOfMyPlans == "1"{
                            controller.setMenuList([prfle,my_plan,lgout])
                        }
                        else if valueOfnotification == "1" && valueOfPurchaseHistory == "0" && valueOfMyPlans == "0"{
                            controller.setMenuList([prfle,notify,lgout])
                        }
                        else if valueOfnotification == "0" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "0"{
                            controller.setMenuList([prfle,purchse_histy,lgout])
                        }
                            
                        else {
                            controller.setMenuList([prfle,lgout])
                        }
                        
                        //                        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        //                            controller.setMenuList([prfle,notify,lgout])
                        //                        }
                        //                        if UserDefaults.standard.string(forKey: "purchase_history") == "1"{
                        //                              controller.setMenuList([prfle,purchse_histy,my_plan,lgout])
                        //
                        //                        }else{
                        //                           // controller.setMenuList([lgn,reg])
                        //                             controller.setMenuList([prfle,lgout])
                        //                        }
                        
                   
                    
                }
                else{
                   
                        if valueOfnotification == "1" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "1"{
                            controller.setMenuList([prfle,lang,notify,purchse_histy,my_plan,lgout])
                        }
                        else if valueOfnotification == "0" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "1" {
                            controller.setMenuList([prfle,lang,purchse_histy,my_plan,lgout])
                        }
                        else if valueOfnotification == "1" && valueOfPurchaseHistory == "0" && valueOfMyPlans == "1"{
                            controller.setMenuList([prfle,lang,notify,my_plan,lgout])
                        }
                        else if valueOfnotification == "1" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "0"{
                            controller.setMenuList([prfle,lang,notify,purchse_histy,lgout])
                        }
                        else if valueOfnotification == "0" && valueOfPurchaseHistory == "0" && valueOfMyPlans == "1"{
                            controller.setMenuList([prfle,lang,my_plan,lgout])
                        }
                        else if valueOfnotification == "1" && valueOfPurchaseHistory == "0" && valueOfMyPlans == "0"{
                            controller.setMenuList([prfle,lang,notify,lgout])
                        }
                        else if valueOfnotification == "0" && valueOfPurchaseHistory == "1" && valueOfMyPlans == "0"{
                            controller.setMenuList([prfle,lang,purchse_histy,lgout])
                        }
                            
                        else {
                            controller.setMenuList([prfle,lgout])
                        }
                  
                }
            }
            else{
                
                if UserDefaults.standard.string(forKey: "isLoginAvail") == "1" {
                    
                    if UserDefaults.standard.string(forKey: "is_registration_enabled") == "1" {
                        
                        if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                           
                            
                                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                        controller.setMenuList([lgn,reg,notify])
                                    }else{
                                        controller.setMenuList([lgn,reg])
                                    }
                            
                        }
                        else{
                           
                                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                        controller.setMenuList([lgn,reg,lang,notify])
                                    }else{
                                        controller.setMenuList([lgn,reg,lang])
                                    }
                            
                            
                        }
                    }
                    else{
                        
                        if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                           
                                    controller.setMenuList([lgn,notify])
                            
                            
                        }
                        else{
                           
                                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                        controller.setMenuList([lgn,lang,notify])
                                    }else{
                                        controller.setMenuList([lgn,lang])
                                    }
                            
                            
                        }
                    }
                }
                else{
                    
                    if UserDefaults.standard.string(forKey: "is_registration_enabled") == "1" {
                        if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                controller.setMenuList([lgn,reg,notify])
                            }else{
                                controller.setMenuList([lgn,reg])
                            }
                        }
                        else {
                            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                controller.setMenuList([lgn,reg,lang,notify])
                            }else{
                                controller.setMenuList([lgn,reg])
                            }
                        }
                    }
                    else{
                        if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                controller.setMenuList([lgn,notify])
                            }else{
                                controller.setMenuList([lgn])
                            }
                        }
                        else {
                            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                controller.setMenuList([lgn,lang,notify])
                            }else{
                                controller.setMenuList([lgn,lang])
                            }
                        }
                    }
                }
                
                
            }
          
            controller.showDropDownMenu()
            menu = true
        }
        else{
            controller.hideDropDownMenu()
            menu = false
            
        }
        // controller.showDropDownMenu()
    }
    
    
    
    
    
    func menuAction(chosenItem: String, vc: UIViewController, controller: ActionBarNavController, showMenu: Bool){
        
        self.menuShow = showMenu
        print("clicked here menu options:\(chosenItem)")
        
    
        if chosenItem == lgn{
            self.menuShow = false
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            destination.mainPageComing = "mainPage"
            let navigationController = UINavigationController(rootViewController: destination)
            vc.present(navigationController, animated: false, completion: nil)
            
        }
        
        if chosenItem == reg{
            self.menuShow = false
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
           
           
                let destination = storyboard.instantiateViewController(withIdentifier: "SignUpViewController") as! SignUpViewController
                
                destination.mainPageComing = "mainPage"
                
                //navigationController?.pushViewController(destination, animated: true)
                let navigationController = UINavigationController(rootViewController: destination)
                vc.present(navigationController, animated: false, completion: nil)
           
        }
        if chosenItem == notify{
            self.menuShow = false
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "Notificationn") as! Notificationn
            //navigationController?.pushViewController(destination, animated: true)
            //vc.presentViewController(destination, animated: true, completion: nil)
            let navigationController = UINavigationController(rootViewController: destination)
            vc.present(navigationController, animated: false, completion: nil)
        }
        
        if chosenItem == lang{
            self.menuShow = false
            print("language_popup_language")
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "LanguageViewController") as! LanguageViewController
            //navigationController?.pushViewController(destination, animated: false)
            //            let navigationController = ActionBarNavController(rootViewController: destination)
            vc.present(destination, animated: false, completion: nil)
            //let navigationController = UINavigationController(rootViewController: destination)
            //present(destination, animated: false, completion: nil)
            
        }
        //profile,purchase_history,logout
        if chosenItem == prfle{
            self.menuShow = false
            
           
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "ProfileViewController") as! ProfileViewController
                
                let navigationController = ActionBarNavController(rootViewController: destination)
                vc.present(navigationController, animated: false, completion: nil)            }
            
       
        if chosenItem == purchse_histy{
            self.menuShow = false
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "PurchaseHistoryViewController") as! PurchaseHistoryViewController
            //navigationController?.pushViewController(destination, animated: true)
            //self.presentViewController(destination, animated: true, completion: nil)
            //let navigationController = UINavigationController(rootViewController: destination)
            let navigationController = ActionBarNavController(rootViewController: destination)
            vc.present(navigationController, animated: false, completion: nil)
            
        }
        
        if chosenItem == "My Plans"{
            self.menuShow = false
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "MyPlanViewController") as! MyPlanViewController
            
            let navigationController = ActionBarNavController(rootViewController: destination)
            vc.present(navigationController, animated: false, completion: nil)
            
        }
    
        
        if chosenItem == lgout{
            self.menuShow = false
            
            
            print("logout success")
            var alert:String = ""
            var sign_out_warning:String = ""
            if let con = UserDefaults.standard.string(forKey: "sign_out_warning")
            {
                sign_out_warning = con
            }else
            {
                sign_out_warning = "Are you sure you want to sign out ?"
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }else
            {
                alert = "Alert"
            }
            var btncancel:String = ""
            if let con = UserDefaults.standard.string(forKey: "no")
            {
                btncancel = con
            }else
            {
                btncancel = "No"
            }
            var logout:String = ""
            if let con = UserDefaults.standard.string(forKey: "yes")
            {
                logout = con
            }else
            {
                logout = "Yes"
            }
            let stop_casting_alert = UserDefaults.standard.string(forKey: "stop_casting_alert") ?? "" // ?? "Please stop casting before log out from app."
            
            if self.appD.isReadyToCast && self.appD.playedInChromecast == false{

                self.alertUtility.showAlertDefault(vc: vc, message: stop_casting_alert)
                
                
            }
                
            else{
                let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
                
                //Create and add the Cancel action
                let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
                    //Do some stuff
                }
                actionSheetController.addAction(cancelAction)
                //Create and an option action
                let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
                    
                    
                    //logout(vc: vc,controller: controller)
                    if Reachability.isConnectedToNetwork() == true {
                        
                        
                        
                        if self.appD.currentDownloadContent == ""{
                            self.logout(vc: vc, controller: controller)
                        }
                        else{
                            
                            print("Count of Download optionmenu:- \(self.downloadManager.downloadingArray.count)")
                            var arry = self.downloadManager.downloadingArray
                            for index:Int in 0  ..< arry.count {
                                let model = arry[index]
                                print("HereOPtionMenu\(model.fileName)")
                                self.downloadManager.cancelTaskAtIndex(index)
                            }
                            self.appD.currentDownloadContent == ""
                            
                            self.logout(vc: vc, controller: controller)
                        }
                        
                        
                    }
                    else{
                        
                        if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
                        {
                            self.alertUtility.showAlertDefault(vc: vc, message: con)
                        }else{
                            
                            self.alertUtility.showAlertDefault(vc: vc, message: "No Internet Connection.")
                        }
                        
                    }
                }
                
                actionSheetController.addAction(nextAction)
                //Add a text field
                
                // var viewCon:UIViewController = self
                
                controller.hideDropDownMenu()
                
                vc.present(actionSheetController, animated: true, completion: nil)
            }
            
            
            return
        }
        controller.hideDropDownMenu()
    }
    
    
    
    
    
    
    
    func logout(vc: UIViewController,controller: ActionBarNavController)
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        print("login_history:\(login_history_id)")
        
        self.objectC.callLogOut(["authToken": self.appD.authToken,"login_history_id":login_history_id!], url: self.appD.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else{
                    Storage.clear(.caches)
                    self.appD.logout_value = true
                    UserDefaults.standard.removeObject(forKey: "Keylogin")
                    UserDefaults.standard.removeObject(forKey: "id")
                    UserDefaults.standard.removeObject(forKey: "registeredemail")
                    UserDefaults.standard.removeObject(forKey: "subscribed")
                    UserDefaults.standard.removeObject(forKey: "loginDate")
                    UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
                    
                    UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
                    UserDefaults.standard.removeObject(forKey: "sectionId")
                    UserDefaults.standard.removeObject(forKey: "sectionList")
                    UserDefaults.standard.removeObject(forKey: "totalContent")
                    
                    UserDefaults.standard.synchronize()
                    NSLog("Removed Key")
                    
                    if let con = UserDefaults.standard.string(forKey: "logout_success")
                    {
                        vc.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        
                    }else{
                        
                        vc.view.makeToast(message: "Logout Success.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                   
                    
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "notificationIdForLogoutAll"), object: nil)
                    
                }
                
            })
        }
        
    }
}
extension OptionMenu: MZDownloadManagerDelegate {
    func downloadRequestDidUpdateProgress(_ downloadModel: MZDownloadModel, index: Int) {
        
        print("Progress: \(downloadModel.progress)")
        
    }
    
    func downloadRequestDidPopulatedInterruptedTasks(_ downloadModel: [MZDownloadModel]) {
        
    }
    
}


