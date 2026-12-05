//
//  RaidenPushNotification.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 08/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import UIKit

//MARK: Push Notification
extension RaidenHomeViewController {
   
    @objc func notificationTapped(){
        let navigationData = Navigation.Model()
        
        if let viewController = Navigation.shared.raidenNotificationVC(for: navigationData) as RaidenNotificationViewController? {
            self.navigationController?.pushViewController(viewController, animated: true)
        }
    }
    
    @objc func deliveredNotification() {
        DispatchQueue.main.async {
            // If coming to home after registration, then hide red tag
            if let notification_fromReg = UserDefaults.standard.value(forKey: "notification_fromReg") as? Bool, notification_fromReg == true {
                self.notificationButton.isBadgeExist = false
                self.notificationButton.removeBadge(withBadgeTag: 919)
            }
            else {
                // If pending notification is present, show badge on bell icon
                if PushNotification.shared.pendingNotification == 0 || PushNotification.shared.pendingNotification == nil {
                    self.notificationButton.removeBadge(withBadgeTag: 919)
                    self.notificationButton.isBadgeExist = false
                }
                else if !self.notificationButton.isBadgeExist {
                    self.notificationButton.isBadgeExist = true
                    if #available(iOS 27.0, *) {
                        self.notificationButton.addBadge(withBadgeTag: 919, textColor: UIColor.textColor(), badgeNo: "", fontName: UIFont.lblBold().withSize(10), badgeSize: CGSize(width: 10, height: 10), indentTop: 6, indentRight: 8)
                    } else {
                        self.notificationButton.addBadge(withBadgeTag: 919, textColor: UIColor.textColor(), badgeNo: "", fontName: UIFont.lblBold().withSize(10), badgeSize: CGSize(width: 10, height: 10), indentTop: 0, indentRight: 0)
                    }
                }
            }
        }
    }
    
    @objc func updateNotificationIcon() {
        DispatchQueue.main.async {
            self.setRightBarBtnItems()
        }
    }
    
    // If firebase push notification and user notification enabled, then only show notification icon
    func setNotificationButton() {
        self.notificationButton.isHidden = false
        self.notificationButton.isBadgeExist = true
        
        if #available(iOS 27.0, *) {
            self.notificationButton.addBadge(withBadgeTag: 919, textColor: UIColor.textColor(), badgeNo: "", fontName: UIFont.lblBold().withSize(10), badgeSize: CGSize(width: 10, height: 10), indentTop: 6, indentRight: 8)
        } else {
            self.notificationButton.addBadge(withBadgeTag: 919, textColor: UIColor.textColor(), badgeNo: "", fontName: UIFont.lblBold().withSize(10), badgeSize: CGSize(width: 10, height: 10), indentTop: 0, indentRight: 0)
        }
        
        self.notificationButton.tintColor = UIColor.textColor()
        self.notificationButton.backgroundColor = .clear
        self.notificationButton.setImage(UIImage(named: "notification_off"), for: .normal)
        self.notificationButton.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        self.notificationButton.addTarget(self, action: #selector(self.notificationTapped), for: UIControl.Event.touchUpInside)
        
        // If pending notification is present, show badge on bell icon
        if PushNotification.shared.pendingNotification == 0 || PushNotification.shared.pendingNotification == nil {
            self.notificationButton.removeBadge(withBadgeTag: 919)
            self.notificationButton.isBadgeExist = false
        }
    }
    
    func setAodMiniForNotification() {
        if self.appD.notificationDidTap && (AudioPlayerManager.shared.isPlaying() || AudioAd.shared.isAudioAdPlaying) {
            let viewcontroller =  PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
            self.appD.isComingFromOffline = false
            self.appD.isAudioAddonPlaying = false
            viewcontroller.posterUrl = self.appD.homeAodData?.posters?.mobileApps?[0].fileUrl ?? ""
            viewcontroller.name = self.appD.homeAodData?.contentName ?? ""
            viewcontroller.rootParentUuid = self.appD.homeAodData?.rootParentUuid
            viewcontroller.audioContentName?.text = self.appD.homeAodData?.contentName ?? ""
            
            //Custom data for media log
            viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
            viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
            viewcontroller.customData.contentName = self.appD.homeAodData?.contentName ?? ""
            viewcontroller.customData.contentCreatedBy =  self.appD.homeAodData?.contentCreatedBy ?? ""
            viewcontroller.customData.userType = self.appD.homeAodData?.userType ?? ""
            
            self.appD.mediaCustomData = viewcontroller.customData
            
            //MARK: Repeat & shuffle
            Audio.shared.nextShuffleSet.removeAll()
            Audio.shared.shuffleLoop.removeAll()
            
            let def = UserDefaults.standard
            def.setValue("Yes", forKey: "showMini")
            def.synchronize()
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                return
            }
            viewcontroller.tabBarControllerRef = tabBarController
            viewcontroller.phoenixAudioPlayerDelegate = self
           
            tabBarController.audioStickyPlayer.isHidden = false
            tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
            viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
            ])
            viewcontroller.didMove(toParent: self)
        }
        else {
            self.appD.notificationDidTap = false
        }
    }
}

//MARK:  Set Right Barbuttom items
extension RaidenHomeViewController {
    
    func setRightBarBtnItems() {
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            
            // Set bell icon red tag based on notification unread count from api
            if let notificationUnread = UserDefaults.standard.value(forKey: "notification_unread_count") as? Bool, notificationUnread == true {
                UserDefaults.standard.removeObject(forKey: "notification_unread_count")
                PushNotification.shared.pendingNotification = PushNotification.shared.unreadCount
                
                if PushNotification.shared.unreadCount == 0 {
                    self.notificationButton.removeBadge(withBadgeTag: 919)
                    self.notificationButton.isBadgeExist = false
                }
                else if PushNotification.shared.unreadCount ?? 0 > 0 && !self.notificationButton.isBadgeExist {
                    self.notificationButton.isBadgeExist = true
                    
                    if #available(iOS 27.0, *) {
                        self.notificationButton.addBadge(withBadgeTag: 919, textColor: UIColor.textColor(), badgeNo: "", fontName: UIFont.lblBold().withSize(10), badgeSize: CGSize(width: 10, height: 10), indentTop: 6, indentRight: 8)
                    } else {
                        self.notificationButton.addBadge(withBadgeTag: 919, textColor: UIColor.textColor(), badgeNo: "", fontName: UIFont.lblBold().withSize(10), badgeSize: CGSize(width: 10, height: 10), indentTop: 0, indentRight: 0)
                    }
                }
                
                PushNotification.shared.unreadCount = 0
            }
            
            // If pending notification is present, show badge on bell icon
            else if (PushNotification.shared.pendingNotification == 0 || PushNotification.shared.pendingNotification == nil) && PushNotification.shared.unreadCount == 0 {
                self.notificationButton.removeBadge(withBadgeTag: 919)
                self.notificationButton.isBadgeExist = false
            }
        }
        else {
            self.notificationButton.removeBadge(withBadgeTag: 919)
            self.notificationButton.isBadgeExist = false
        }
        
        /// Create a spacer
        let space = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: self, action: nil)
        space.width = 15
        
        let notificationButtonItem = UIBarButtonItem(customView: self.notificationButton)
        let googleCastButtonItem = UIBarButtonItem(customView: self.googleCastButton)
        
        self.navigationItem.rightBarButtonItems?.removeAll()
        
        if self.appD.airplayConnected == true {
            self.googleCastButton.isHidden = true
        }
        
        // Show notification bell icon if usre has logged in
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            if self.googleCastButton.isHidden {
                self.navigationItem.rightBarButtonItems = [notificationButtonItem]
            }
            else {
                self.navigationItem.rightBarButtonItems = [googleCastButtonItem, space, notificationButtonItem]
            }
        }
        else {
            if !self.googleCastButton.isHidden {
                self.navigationItem.rightBarButtonItems = [googleCastButtonItem]
            }
        }
        
        self.navigationItem.removeBarButtonGlass()
    }
}

