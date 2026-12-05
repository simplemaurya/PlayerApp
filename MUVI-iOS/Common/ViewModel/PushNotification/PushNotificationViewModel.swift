//
//  PushNotificationViewModel.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 23/11/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import UIKit

class NotificationViewModel {
    
    var notificationlist: (([NotificationListOutput], String?, Bool, Bool)-> ())?
    var notificationStatus: ((String, Bool)-> ())?
    
    var notificationCount = 0
    
    //MARK: To save device data such as device uuid, fcm token, app token and user id
    func saveDeviceDetails(postCompleted : @escaping (_ succeeded: Bool) -> ()) {
        let appToken = UserDefaults.standard.string(forKey: "app_token") ?? ""
        let deviceUUID: String = UserDefaults.standard.value(forKey: "DeviceUUID") as? String ?? ""
        let fcmToken: String = UserDefaults.standard.value(forKey: "FCMToken") as? String ?? ""
        let userUuid = UserDefaults.standard.string(forKey: "id") ?? ""
        
        ApiGateway.shared.saveDeviceDetails(appToken: appToken, deviceUUID: deviceUUID, fcmToken: fcmToken, userUuid: userUuid) { status, error in
            postCompleted(true)
        }
    }
    
    //MARK: To get all notification list
    func getAllNotificationList(page: Int = 1, perPage: Int = 18, isrefreshing: Bool = false) {
        ApiGateway.shared.getAllNotificationList(page: page, perPage: perPage) { output, message, status in
            if status == true, let notificationOutput = output, let data = notificationOutput.data {
                let notificationList:[NotificationListOutput] = data
                self.notificationCount = notificationOutput.totalRecords ?? 0
                self.notificationlist?(notificationList, message, status, isrefreshing)
                return
            }
            
            self.notificationlist?([], message, status, false)
            return
        }
    }
    
    //MARK: Get all unread notification count
    func getUnreadNotificationCount(completionHandler : @escaping (_ count: Int) -> ()) {
        ApiGateway.shared.getAllNotificationList(page: 1, perPage: 1) { output, message, status in
            if status == true, let notificationOutput = output, notificationOutput.totalUnreads ?? 0 > 0  {
                completionHandler(notificationOutput.totalUnreads ?? 0)
                return
            }
            
            completionHandler(0)
            return
        }
    }
    
    //MARK: Update notification read/unread status
    func updateNotificationStatus(pushnotificationuuid: String, status: Int, readall: Bool, notificationTapped: Bool = false) {
        ApiGateway.shared.getNotificationStatus(pushnotificationuuid: pushnotificationuuid, status: status, readall: readall) { message, status in
            // Get notification unread count when tapped notification from panel
            if notificationTapped {
                self.getUnreadNotificationCount { unread_count in
                    DispatchQueue.main.async {
                        PushNotification.shared.unreadCount = unread_count
                        UserDefaults.standard.set(true, forKey: "notification_unread_count")
                        
                        // If top vc is home screen, then update notification icon tag using notification handler
                        if UIApplication.topViewController()?.restorationIdentifier == "PhoenixHomeViewController" ||
                           UIApplication.topViewController()?.restorationIdentifier == "RaidenHomeViewController" {
                            NotificationCenter.default.post(name:Notification.Name(rawValue: "update_notification_icon"), object: nil)
                        }
                    }
                }
            }
            else {
                PushNotification.shared.unreadCount = 0
                self.notificationStatus?(message, status)
            }
        }
    }
}
