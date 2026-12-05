//
//  NotificationSettings.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 24/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import UserNotifications

class NotificationSettings: NSObject, UNUserNotificationCenterDelegate{
    static let shared = NotificationSettings()
    let appD = UIApplication.shared.delegate as! AppDelegate

    let currentNotification = UNUserNotificationCenter.current()
    var status = false
    
    func checkStatus( handler : @escaping ((Bool) -> Void )){
        currentNotification.getNotificationSettings{ (settings) in
            if settings.authorizationStatus == .notDetermined {
                self.status = false
            } else if settings.authorizationStatus == .denied {
                self.status = false
            } else if settings.authorizationStatus == .authorized {
                self.status = true
            }
            handler(self.status)
        }
        
    }
    
    func turnOnGlobalNotificationSettings(){
        if #available(iOS 16.0, *) {
            UIApplication.shared.open(URL(string: UIApplication.openNotificationSettingsURLString)!)
        } else {
            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
        }
    }
}

