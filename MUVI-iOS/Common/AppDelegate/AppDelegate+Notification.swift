//
//  AppDelegate+Notification.swift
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
import Muvi6APISDK
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseCrashlytics
import FirebaseCore

//MARK: - Notification
extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("fcmToken", fcmToken)
        let fcmTokenStr:String = fcmToken ?? ""
        PushNotification.shared.fcmToken = fcmTokenStr
        let dataDict: [String: String] = ["token": fcmToken ?? ""]
        NotificationCenter.default.post(name: Notification.Name("FCMToken"), object: nil, userInfo: dataDict)
        
        if !fcmTokenStr.isEmpty {
            if PushNotification.shared.getDeviceUniqueID() {
                let splashViewModel = SplashScreenViewModel()
                splashViewModel.saveDeviceDetails { succeeded in }
            }
        }
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) {}
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        completionHandler(.newData)
    }
    
    // Receive notification when app in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print(notification.request.content.userInfo)
        UserDefaults.standard.setValue(false, forKey: "notification_fromReg")
        PushNotification.shared.parsePushNotification(userInfo: notification.request.content.userInfo)
        completionHandler([.alert, .badge, .sound])
    }
    
    // Receive notification when app in background. Receive notification data when tap notification
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        
        print(response.notification.request.content.userInfo)
        
        //Set red tag in bell icon when app comes to foreground
        UserDefaults.standard.setValue(1, forKey: "notification_count")
        
        guard !self.airplayConnected else {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if let notificationData = PushNotification.shared.parsePushNotification(userInfo: response.notification.request.content.userInfo, updateNotificationStatus: true)
        {
            if UserDefaults.standard.value(forKey: "appLaunch") == nil {
                self.tappedNotificationData = notificationData
                completionHandler()
                return
            }
            
            self.tappedNotificationData.contentUuid = ""
            self.tappedNotificationData.playlistUuid = ""
            
            let currentTemplate = MuviTemplate.shared.activeTemplate
            
            // If no network, navigate to offline vc
            if Reachability.isConnectedToNetwork() == false && notificationData.contentUuid.isEmpty {
                if UIApplication.topViewController()?.restorationIdentifier == "PhoenixMyDownloadViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "RaidenMyDownloadViewController" {
                    NotificationCenter.default.post(name: Notification.Name(rawValue: "notifyinoffline"), object: nil)
                    completionHandler()
                    return
                }
            }
          
          let AgeAsInt:Int = Int(notificationData.maturityRating)
          if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.value(forKey: UDKey.MULTIPLE_PROFILE) as? String == "1" && AgeAsInt > 0 {
              if self.userMaturityAge != 0 && self.userMaturityAge < AgeAsInt {
                  UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_LOAD_THIS_CONTENT), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
              }
          }
          
            switch currentTemplate {
                
            case .Phoenix:
                
                if !notificationData.customUrl.isEmpty{
                  let internalLink = Utility.shared.applink + "/s/"
                  if notificationData.customUrl.contains(internalLink){
                        self.fetchLongURL(shortURL:URL(string: notificationData.customUrl)!) { status, longurl in
                            if status {
                                if let long_url = longurl {
                                    if let host = long_url.host, let query = long_url.query {
                                        if host == Utility.shared.applink {
                                            Deeplink.shared.fromDeeplink = false
                                            Deeplink.shared.query = query
                                            let appLaunch = UserDefaults.standard.value(forKey: "appLaunch") as? Bool
                                            if appLaunch != true {
                                                UserDefaults.standard.setValue(true, forKey: "deeplink")
                                                return true
                                            }
                                            print("Deeplink Called Here ----- > ")
                                            Deeplink.shared.handleDeeplink(query)
                                            return true
                                        }
                                    }
                                }
                            }
                            else{
                                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            }
                            
                            return true
                        }
                    }
                    else if let url = URL(string: notificationData.customUrl), UIApplication.shared.canOpenURL(url) {
  
                        if fromBackground{
                            UserDefaults.standard.set(notificationData.customUrl, forKey: "notification_url")
                        }else{
                            PushNotification.shared.getNotificationDeeplink(notificationData, template: .Phoenix)
                        }
                        completionHandler()
                        return
                    }else{
                        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                }
                
                //Navigate to details screen if deeplink exist
                if !notificationData.contentUuid.isEmpty || (notificationData.isPlaylist == 1 && !notificationData.playlistUuid.isEmpty ) {
                    PushNotification.shared.getNotificationDeeplink(notificationData, template: .Phoenix)
                    completionHandler()
                    return
                }
                
                //Navigate to home screen if deeplink not exist
                if UIApplication.topViewController()?.restorationIdentifier == "PhoenixHomeViewController" {
                    completionHandler()
                    return
                }
                
                PushNotification.shared.stopVideoPlayer(template: .Phoenix)
                self.navigateToHome(storyboard: Storyboard.PHOENIX_MAIN, rootstoryboard: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER)
                break
                
            case .Raiden:
                
                if !notificationData.customUrl.isEmpty{
                   let internalLink = Utility.shared.applink + "/s/"
                   if notificationData.customUrl.contains(internalLink){
                        self.fetchLongURL(shortURL:URL(string: notificationData.customUrl)!) { status, longurl in
                            if status {
                                if let long_url = longurl {
                                    if let host = long_url.host, let query = long_url.query {
                                        if host == Utility.shared.applink {
                                            Deeplink.shared.fromDeeplink = false
                                            print("Deeplink Called Here ----- > ")
                                            Deeplink.shared.query = query
                                            let appLaunch = UserDefaults.standard.value(forKey: "appLaunch") as? Bool
                                            if appLaunch != true {
                                                UserDefaults.standard.setValue(true, forKey: "deeplink")
                                                return true
                                            }
                                            Deeplink.shared.handleDeeplink(query)
                                            return true
                                        }
                                    }
                                }
                            }
                            else{
                                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            }
                            
                            return true
                        }
                    }
                    else if let url = URL(string: notificationData.customUrl), UIApplication.shared.canOpenURL(url) {
                        if fromBackground{
                            UserDefaults.standard.set(notificationData.customUrl, forKey: "notification_url")
                        }else{
                            PushNotification.shared.getNotificationDeeplink(notificationData, template: .Phoenix)
                        }
                        completionHandler()
                        return
                    }else{
                        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                }
                
                //Navigate to details screen if deeplink exist
                if !notificationData.contentUuid.isEmpty || (notificationData.isPlaylist == 1 && !notificationData.playlistUuid.isEmpty) {
                    PushNotification.shared.getNotificationDeeplink(notificationData, template: .Raiden)
                    completionHandler()
                    return
                }
                
                //Navigate to home screen if deeplink not exist
                if UIApplication.topViewController()?.restorationIdentifier == "RaidenHomeViewController" {
                    completionHandler()
                    return
                }
                
                PushNotification.shared.stopVideoPlayer(template: .Raiden)
                self.navigateToHome(storyboard: StoryboardRaiden.RAIDEN_MAIN, rootstoryboard: StoryboardRaiden.RAIDEN_MAIN_TABBAR)
                break
                
            default:
                break
            }
        }
        completionHandler()
    }
    
    // Navigate to home screen when user tap push notification
    func navigateToHome(storyboard: String, rootstoryboard: String) {
        DispatchQueue.main.async {
            if let therootController = UIApplication.shared.keyWindow?.rootViewController {
                // If rootViewcontroller is navigationController then pop to root if any controllers has been pushed, dismiss if any controllers has been presented.
            }
            
            self.notificationDidTap = true
            UIApplication.shared.keyWindow?.rootViewController = nil
            let rootStoryBoard = UIStoryboard(name: storyboard, bundle: nil)
            let rootVC = rootStoryBoard.instantiateViewController(withIdentifier: rootstoryboard)
            rootVC.view.layoutIfNeeded()
            UIApplication.shared.keyWindow?.rootViewController = rootVC
            UIApplication.shared.keyWindow?.makeKeyAndVisible()
        }
    }
}

extension AppDelegate {
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {}
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
}
