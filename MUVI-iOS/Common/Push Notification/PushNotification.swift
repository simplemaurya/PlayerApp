//
//  PushNotification.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 21/11/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Firebase
import Muvi6APISDK

protocol NotificationDelegate: AnyObject {
    func adsPlayPause()
    func adsMuteUnmute()
}

class PushNotification {
    static let shared: PushNotification = PushNotification()
    private init(){}
    
    weak var notificationDelegate: NotificationDelegate?
    let appd = UIApplication.shared.delegate as! AppDelegate
    var deviceUUID: String?
    var fcmToken = String()
    var messageID: String?
    var pendingNotification: Int?
    var unreadCount: Int?
    var fromNotification: Bool = false
    var viewController = UIViewController()
    let pollsViewModel = PollsViewModel.shared

    //MARK: Get device id
    func getDeviceUniqueID() -> Bool {
        if let fcmtoken = UserDefaults.standard.value(forKey: "FCMToken") as? String, self.fcmToken == fcmtoken {
           return false
        }
        
        UserDefaults.standard.setValue(self.fcmToken, forKey: "FCMToken")

        let timestamp = NSDate().timeIntervalSince1970
        let timestampDouble = timestamp.rounded(.towardZero)
        _ = String(format: "%.0f", timestampDouble)
            
        if let uuid = UIDevice.current.identifierForVendor?.uuidString {
            self.deviceUUID = uuid ///+ timestampStr
            UserDefaults.standard.setValue(self.deviceUUID, forKey: "DeviceUUID")
        }
        
        return true
    }
    
    //MARK: Update fcm token
    func updateFcmToken() {
        Messaging.messaging().deleteToken { err in
            if let err = err {
                print(err)
            }
            else {
                Messaging.messaging().token { token, err in
                    if let token = token {
                    }
                }
            }
        }
    }
    
    //MARK: Parse push notification information
    func parsePushNotification(userInfo: [AnyHashable : Any], updateNotificationStatus: Bool = false) -> NotificationModel? {
        let notificationData = NotificationModel()
        notificationData.contentUuid = userInfo[AnyHashable("content_uuid")] as? String ?? ""
        notificationData.structureUuid = userInfo[AnyHashable("structure_uuid")] as? String ?? ""
        let contentAssetType = userInfo[AnyHashable("content_asset_type")] as? String ?? "0"
        notificationData.contentAssestType = Int(contentAssetType) ?? 0
        let isPlaylist = userInfo[AnyHashable("is_playlist")] as? String ?? "0"
        notificationData.isPlaylist = Int(isPlaylist) ?? 0
        let playlistUuid = userInfo[AnyHashable("playlist_uuid")] as? String ?? ""
        notificationData.playlistUuid = playlistUuid
        notificationData.customUrl = userInfo[AnyHashable("custom_url")] as? String ?? ""
        notificationData.isParent = Int(userInfo[AnyHashable("is_parent")] as? String ?? "0") ?? 0
        notificationData.contentLevel = Int(userInfo[AnyHashable("content_level")] as? String ?? "0") ?? 0
        notificationData.contentParentUuid = userInfo[AnyHashable("content_parent_uuid")] as? String ?? ""
        notificationData.rootParentUuid = userInfo[AnyHashable("root_parent_uuid")] as? String ?? ""
        notificationData.maturityRating = Int(userInfo[AnyHashable("maturity_rating")] as? String ?? "0") ?? 0
        
        // If push notification uuid available, update notification unread status
        if let pushNotificationUuid = userInfo[AnyHashable("push_notification_uuid")] as? String, updateNotificationStatus == true {
            notificationData.pushNotificationUuid = pushNotificationUuid
           
            DispatchQueue.main.async {
                let notificationViewModel = NotificationViewModel()
                notificationViewModel.updateNotificationStatus(pushnotificationuuid: notificationData.pushNotificationUuid, status: 1, readall: false, notificationTapped: true)
            }
        }
        
        DispatchQueue.main.async {
            PushNotification.shared.pendingNotification = 1
            NotificationCenter.default.post(name:Notification.Name(rawValue: "delivered_notification"), object: nil)
        }
        
        return notificationData
    }
    
    //MARK: Video is playing in normal player and notification tapped from notification panel, stop video player
    func stopVideoPlayer(template: TemplateName) {
        if appd.pictureInPictureController.isPictureInPictureActive == false && UIApplication.shared.applicationState.rawValue == 1 {
            NonDRMOfflineViewController.shared.pausePlayer()
            PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
            appd.pictureInPictureController.stopPictureInPicture()
            
            if template == .Phoenix {
                let playerViewController = PhoenixPlayerViewController.shared
                playerViewController.playerView.player.pause()
            }
            else if template == .Raiden {
                let playerViewController = RaidenPlayerViewController.shared
                playerViewController.playerView.player.pause()
            }
        }
    }
    
    //MARK: Navigate to details screen if deeplink exist
    func getNotificationDeeplink(_ notificationData: NotificationModel, template: TemplateName) {
        appd.notificationReceived = true
        self.stopVideoPlayer(template: template)
            
        let dataDict: [String: NotificationModel] = ["notification": notificationData]
        NotificationCenter.default.post(name: Notification.Name("FCM_Content_Info"), object: nil, userInfo: dataDict)
    }
    
    //MARK: Get all delivered notifications that are not opened
    func getAllDeliveredNotification() {
        if let notification_fromlogin = UserDefaults.standard.value(forKey: "notification_fromlogin") as? Bool, notification_fromlogin == true {
            return
        }
        
        UNUserNotificationCenter.current().getDeliveredNotifications { notifications in
            var totalNotification = 0
             
            for notification in notifications {
                let content = notification.request.content.userInfo
                let notificationData = PushNotification.shared.parsePushNotification(userInfo: content)
                //if notificationData.isPlaylist != 1 && !notificationData.contentUuid.isEmpty{
                totalNotification = totalNotification + 1
                PushNotification.shared.pendingNotification = totalNotification
            }
        }
    }
    
    //MARK: Remove notifications
    func removeNotification() {
        //Get all delivered notifications that are not opened
        UNUserNotificationCenter.current().getDeliveredNotifications { notifications in
            for notification in notifications {
                let content = notification.request.content.userInfo
                let notificationData = PushNotification.shared.parsePushNotification(userInfo: content)
                UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [notification.request.identifier])
            }
        }
        
        PushNotification.shared.pendingNotification = 0
    }
}

extension PushNotification: PhoenixAudioPlayerDelegate {
    
    func playAudioChild(contentdata: ContentList?, audiodata: AudioPlayerModel?, audioaddata: AudioAdInfo?, mediadetails: MediaDetails?) {
        self.appd.homeAodData = contentdata ?? nil
        
        let viewcontroller =  PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
        ///viewcontroller.posterUrl = self.homePageViewModel.endChildPoster
        ///viewcontroller.name = self.homePageViewModel.endChildName
        viewcontroller.rootParentUuid = contentdata?.rootParentUuid
        viewcontroller.maturityRatingMinAge = audiodata?.maturityRating ?? 0
        
        //Analytics
        viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
        viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
        ///viewcontroller.customData.contentName = self.homePageViewModel.endChildName
        viewcontroller.customData.contentCreatedBy = contentdata?.contentCreatedBy ?? ""
        viewcontroller.customData.userType = contentdata?.userType ?? ""
        self.appd.mediaCustomData = viewcontroller.customData
        
        //Audio ad
        viewcontroller.setAudioAdInfo(preroll: audioaddata?.preRoll, midroll: audioaddata?.midRoll, postroll: audioaddata?.postRoll)
        viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
        AudioAd.shared.isAudioAdPlaying = false
        AudioAd.shared.currentTrackInfo = nil
        AudioAd.shared.isSliderSeeking = false
        AudioAd.shared.currentAudioURL = audiodata?.audioUrl
        AudioAd.shared.currentAudioResumeTime = audiodata?.resumeTime ?? 0.0
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        self.appd.isAudioPostRollPlaying = false
        
        //Repeat & shuffle
        Audio.shared.nextShuffleSet.removeAll()
        Audio.shared.shuffleLoop.removeAll()
        
        self.appd.currentQueue.removeAll()
        let combinedCategories: [String] = contentdata?.categories?.compactMap { $0.categoryUuid } ?? []
        let sharedSong = QueueModel(name: contentdata?.contentName ?? "", permalink: contentdata?.contentPermalink ?? "", movieStreamID: contentdata?.contentUuid ?? "", movieStreamUniqID: contentdata?.contentUuid ?? "", uniq_id: contentdata?.contentUuid ?? "", posterUrl: mediadetails?.posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: mediadetails?.posters?.mobileApps?[0].fileUrl ?? "", content_types_id: "2", cast: audiodata?.castName ?? "", (contentdata?.isFreeContent ?? false ? 1 : 0), categoryUUIDs: combinedCategories, isLive: 0)
        self.appd.currentQueue.append(sharedSong)
        
        self.appd.isComingFromOffline = false
        
        //Check Polls
        if let contentList = contentdata {
            self.fetchCategorySubPolls(contentData: contentList)
        }
        
        let def = UserDefaults.standard
        def.setValue("Yes", forKey: "showMini")
        def.synchronize()
        
        ProgressIndicator.shared.hide()
        
        let currentTemplate = MuviTemplate.shared.activeTemplate
        switch currentTemplate {
        case .Phoenix:
            guard let tabBarController = UIApplication.topViewController()?.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            
            viewcontroller.tabBarControllerRef = tabBarController
            viewcontroller.phoenixAudioPlayerDelegate = self
            
            if tabBarController.audioStickyPlayer.isHidden == false {
                if !tabBarController.audioStickyPlayer.subviews.contains(viewcontroller.view) {
                    tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                    viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                        viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                        viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                        viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                    ])
                    viewcontroller.didMove(toParent: self.viewController)
                }
            } else {
                if AudioAd.shared.currentAdPlayer == "PhoenixExpandedAudioPlayer" {
                    tabBarController.audioStickyPlayer.isHidden = true
                }
                else {
                    tabBarController.audioStickyPlayer.isHidden = false
                }
                
                tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                    viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                    viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                    viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                ])
                viewcontroller.didMove(toParent: self.viewController)
            }
            break
            
        case .Raiden:
            guard let tabBarController = UIApplication.topViewController()?.tabBarController as? RaidenTabbarViewController else{
                return
            }
            
            viewcontroller.tabBarControllerRef = tabBarController
            viewcontroller.phoenixAudioPlayerDelegate = self
            
            if tabBarController.audioStickyPlayer.isHidden == false {
                if !tabBarController.audioStickyPlayer.subviews.contains(viewcontroller.view) {
                    tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                    viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                        viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                        viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                        viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                    ])
                    viewcontroller.didMove(toParent: self.viewController)
                }
            } else {
                if AudioAd.shared.currentAdPlayer == "PhoenixExpandedAudioPlayer" {
                    tabBarController.audioStickyPlayer.isHidden = true
                }
                else {
                    tabBarController.audioStickyPlayer.isHidden = false
                }
                
                tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                    viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                    viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                    viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                ])
                viewcontroller.didMove(toParent: self.viewController)
            }
            break
        case .Classic:
            break
        case .Revo:
            break
        }
    }
    
    func audioMiniClosed(playerStatus: Bool) {}
    
    func isAudioPlaying(status: Bool) {}
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {}
}

extension UIViewController {
    //MARK: Notification tap action
    @objc func getNotificationInfo(notification: Notification) {
        let appD = UIApplication.shared.delegate as! AppDelegate
       
        if !appD.notificationReceived {
            ProgressIndicator.shared.hide()
            return
        }
        
        appD.notificationReceived = false
            
        if let data = notification.userInfo as? [String: NotificationModel]{
            if let notificationData = data["notification"] {
                if !notificationData.contentUuid.isEmpty || !notificationData.customUrl.isEmpty || (notificationData.isPlaylist == 1 && !notificationData.playlistUuid.isEmpty) {
                    navigateFromNotification(notificationData)
                    return
                }
            }
        }
       
        ProgressIndicator.shared.hide()
    }
    
    //MARK: Navigate from notification
    func navigateFromNotification(_ notificationData: NotificationModel) {
        if !notificationData.customUrl.isEmpty{
            let internalLink = Utility.shared.applink + "/s/"
            if notificationData.customUrl.contains(internalLink){
                let appD = UIApplication.shared.delegate as! AppDelegate
                appD.fetchLongURL(shortURL:URL(string: notificationData.customUrl)!) { status, longurl in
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
            else
            if let url = URL(string: notificationData.customUrl), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:]) { success in
                    if success {
                        print("URL opened successfully")
                    } else {
                        print("Failed to open URL")
                    }
                }
                UserDefaults.standard.removeObject(forKey: "notification_url")
            }else{
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.INVALID_URL), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        ///VOD
        if notificationData.contentAssestType == 1 && notificationData.structureUuid.isEmpty && notificationData.isPlaylist != 1 {
            self.navigateToDetailsVC(.VOD_SINGLE, contentUuid: notificationData.contentUuid )
        }
        else if notificationData.contentAssestType == 1 && !notificationData.structureUuid.isEmpty && notificationData.isPlaylist != 1 {
            self.navigateToDetailsVC(.VOD_MULTI, contentUuid: notificationData.contentUuid, contentParentUuid: notificationData.contentParentUuid, rootParentUuid: notificationData.rootParentUuid, isParent: notificationData.isParent, contentLevel: notificationData.contentLevel, notificationData.structureUuid)
        }
        else if notificationData.contentAssestType == 1 && notificationData.isPlaylist == 1 && !notificationData.playlistUuid.isEmpty {
            self.navigateToDetailsVC(.VOD_PLAYLIST, contentUuid: notificationData.playlistUuid, isPlaylist: 1)
        }
        ///AOD
        else if notificationData.contentAssestType == 2 && notificationData.structureUuid.isEmpty && notificationData.isPlaylist != 1 {
            self.navigateToDetailsVC(.AOD_SINGLE, contentUuid: notificationData.contentUuid)
        }
        else if notificationData.contentAssestType == 2 && !notificationData.structureUuid.isEmpty && notificationData.isPlaylist != 1 {
            let allowedLevel = getContentLevel(structureUuid: notificationData.structureUuid)
            if notificationData.isParent == 0 && notificationData.contentParentUuid != "",notificationData.contentUuid != notificationData.contentParentUuid,
               Navigation.shared.isEndLevelChildToPlay(isParentRoot: notificationData.contentParentUuid == notificationData.rootParentUuid,
                                                       with: allowedLevel){
                self.navigateToDetailsVC(.AOD_CHILD, contentUuid: notificationData.contentUuid, contentParentUuid: notificationData.contentParentUuid, rootParentUuid: notificationData.rootParentUuid, isParent: notificationData.isParent, contentLevel: notificationData.contentLevel, notificationData.structureUuid)
                
            }else{
                self.navigateToDetailsVC(.AOD_MULTI, contentUuid: notificationData.contentUuid, contentParentUuid: notificationData.contentParentUuid, rootParentUuid: notificationData.rootParentUuid, isParent: notificationData.isParent, contentLevel: notificationData.contentLevel, notificationData.structureUuid)
            }
        }
        else if notificationData.contentAssestType == 2 && notificationData.isPlaylist == 1 && !notificationData.playlistUuid.isEmpty {
            self.navigateToDetailsVC(.AOD_PLAYLIST, contentUuid: notificationData.playlistUuid, isPlaylist: 1)
        }
        ///Document
        if notificationData.contentAssestType == 6 && notificationData.structureUuid.isEmpty && notificationData.isPlaylist != 1 {
            self.navigateToDetailsVC(.DOC_SINGLE, contentUuid: notificationData.contentUuid )
        }
        else if notificationData.contentAssestType == 6 && !notificationData.structureUuid.isEmpty && notificationData.isPlaylist != 1 {
            self.navigateToDetailsVC(.DOC_MULTI, contentUuid: notificationData.contentUuid, contentParentUuid: notificationData.contentParentUuid, rootParentUuid: notificationData.rootParentUuid, isParent: notificationData.isParent, contentLevel: notificationData.contentLevel, notificationData.structureUuid)
        }
        else if notificationData.contentAssestType == 6 && notificationData.isPlaylist == 1 && !notificationData.playlistUuid.isEmpty {
            self.navigateToDetailsVC(.DOC_PLAYLIST, contentUuid: notificationData.playlistUuid, isPlaylist: 1)
        }
        ///Meeting
        if notificationData.contentAssestType == 8 {
            self.navigateToDetailsVC(.VOD_SINGLE, contentUuid: notificationData.contentUuid, contentAssetType: 8)
        }
    }
    
    func navigateToDetailsVC(_ type: ScreenType, contentUuid: String, contentParentUuid: String = "", rootParentUuid: String = "", isParent: Int = 0, contentLevel: Int = 0, maturityRating: Int = 0, isPlaylist: Int = 0, _ structureUuid: String = "", contentAssetType: Int = 0) {
        
        let appD = UIApplication.shared.delegate as! AppDelegate
        if type == .AOD_CHILD {
  
            var contentData = ContentList()
            contentData.contentUuid = contentUuid
            contentData.rootParentUuid = rootParentUuid
            contentData.contentParentUuid = contentParentUuid
            contentData.contentAssetType = 2
            contentData.contentLevel = contentLevel
            
            var parentUuid = ""
            
            if contentLevel == 1 {
                parentUuid = rootParentUuid
            }
            else if contentLevel == 2 {
                parentUuid = contentParentUuid
            }
            
            DispatchQueue.main.async {
                showOverlay()
                Deeplink.shared.stopPip = true
                Deeplink.shared.page = 1
                Deeplink.shared.perPageCount = 0
                Deeplink.shared.childContent.removeAll()
                Deeplink.shared.getChildData(contentData: contentData, parentUuid: parentUuid, contentLevel: contentLevel)
                
                return
            }
        }
        
        var navigationData = Navigation.Model()
        navigationData.contentUuid = contentUuid
        navigationData.structureUuid = structureUuid
        navigationData.isPlaylist = isPlaylist
        navigationData.allowedLevel = getContentLevel(structureUuid: navigationData.structureUuid ?? "")
        navigationData.contentTypeId = contentAssetType
        
        var isSeason = false
        
        if navigationData.allowedLevel == 2 {
            navigationData.contentParentUuid = ""
            navigationData.rootParentUuid = rootParentUuid
            isSeason = false
            
        }
        else if navigationData.allowedLevel == 3 {
            navigationData.contentParentUuid = contentParentUuid
            navigationData.rootParentUuid = rootParentUuid
            isSeason = true
        }
        
        ProgressIndicator.shared.hide()
        
        let currentTemplate = MuviTemplate.shared.activeTemplate
        switch currentTemplate {
            
        case .Phoenix:
            self.navigateToPhoenixDetailsScreens(type, isSeason, navigationData: navigationData)
            break
            
        case .Raiden:
            self.navigateToRaidenDetailsScreen(type, isSeason, navigationData: navigationData)
            break
        default:
            break
        }
    }
    
    //MARK: Navigate to phoenix corresponding detail screens
    func navigateToPhoenixDetailsScreens(_ type: ScreenType, _ isSeason: Bool = false, navigationData: Navigation.Model) {
        DispatchQueue.main.async {
            
            //If audio is playing in mini or main player and notifictaion tapped
            let appD = UIApplication.shared.delegate as! AppDelegate
            if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
                if (UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" || tabBarController.audioStickyPlayer.isHidden == false) {
                    if UserDefaults.standard.value(forKey: "notification_tapped") != nil {
                        appD.isAudioNotificationTapped = false
                    } else {
                        appD.isAudioNotificationTapped = true
                    }
                }
                if UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" {
                    AudioAd.shared.currentAdPlayer = "PhoenixAudioMiniViewController"
                    appD.expandViewShowing = false
                    UIApplication.topViewController()?.navigationController?.popViewController(animated: false)
                }
            }
            
            if  UIApplication.topViewController()?.restorationIdentifier == "PhoenixDetailsPageViewController" || UIApplication.topViewController()?.restorationIdentifier == "PhoenixMultipartDetailsViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "PhoenixAudioDetailsPageViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "PhoenixMultipartAudioDetailsViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "PhoenixVideoPlaylistViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "VideoUserPlaylistDetailsViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "RaidenVideoUserPlaylistViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "PhoenixAudioPlayListViewController" {
                UIApplication.topViewController()?.navigationController?.popViewController(animated: false)
            }
            
            //Close the Poll
            self.closePollView()
            
            switch type {
                
            case .VOD_SINGLE:
                if let viewController = Navigation.shared.singlePartVideoDetailsVC(for: navigationData) as PhoenixDetailsPageViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .VOD_MULTI:
                if let viewController = Navigation.shared.multiPartVideoDetailsVC(for: navigationData) as PhoenixMultipartDetailsViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .AOD_SINGLE:
                if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .AOD_MULTI:
                if let viewController = Navigation.shared.multiPartAudioDetailsVC(for: navigationData) as PhoenixMultipartAudioDetailsViewController? {
                    viewController.isSeason = isSeason
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                
            case .VOD_PLAYLIST:
                if let viewController = Navigation.shared.videoPlaylistVC(for: navigationData) as PhoenixVideoPlaylistViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                
            case .AOD_PLAYLIST:
                if let viewController = Navigation.shared.audioPlaylistVC(for: navigationData) as PhoenixAudioPlayListViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                
                break
              
            case .DOC_SINGLE:
              if let viewController = Navigation.shared.documentDetailsVC(for: navigationData) as PhoenixDocumentDetailsViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .DOC_MULTI:
              if let viewController = Navigation.shared.multipartDocumentDetailsVC(for: navigationData) as PhoenixMultipartDocumentDetailsViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
              
            case .DOC_PLAYLIST:
              if let viewController = Navigation.shared.documentPlaylistVC(for: navigationData) as PhoenixDocumentPlayListViewContoller? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
              
            default:
                break
            }
            
        }
    }
    
    //MARK: Navigate to raiden corresponding detail screens
    func navigateToRaidenDetailsScreen(_ type: ScreenType, _ isSeason: Bool = false, navigationData: Navigation.Model) {
        
        DispatchQueue.main.async {
            //If audio is playing in mini or main player and notifictaion tapped
            let appD = UIApplication.shared.delegate as! AppDelegate
            if (UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" || UIApplication.topViewController()?.nibName == "PhoenixAudioMiniViewController") {
                if UserDefaults.standard.value(forKey: "notification_tapped") != nil {
                    appD.isAudioNotificationTapped = false
                } else {
                    appD.isAudioNotificationTapped = true
                }
            }
            if UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" {
                AudioAd.shared.currentAdPlayer = "PhoenixAudioMiniViewController"
                appD.expandViewShowing = false
                UIApplication.topViewController()?.navigationController?.popViewController(animated: false)
            }
            
            if  UIApplication.topViewController()?.restorationIdentifier == "RaidenSinglePartVideoViewController" || UIApplication.topViewController()?.restorationIdentifier == "RaidenMultipartVideoViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "RaidenSinglepartAudioViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "RaidenMultipartAudioViewController" || UIApplication.topViewController()?.restorationIdentifier == "RaidenVideoPlaylistViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "RaidenAudioPlaylistViewController" {
                UIApplication.topViewController()?.navigationController?.popViewController(animated: false)
            }
            
            //Close the Poll
            self.closePollView()
            
            switch type {
                
            case .VOD_SINGLE:
                if let viewController = Navigation.shared.raidenSinglePartVodVC(for: navigationData) as RaidenSinglePartVideoViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .VOD_MULTI:
                if let viewController = Navigation.shared.raidenMultiPartVodVC(for: navigationData) as RaidenMultipartVideoViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .AOD_SINGLE:
                if let viewController = Navigation.shared.raidenSinglePartAodVC(for: navigationData) as RaidenSinglepartAudioViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .AOD_MULTI:
                if let viewController = Navigation.shared.raidenMultiPartAodVC(for: navigationData) as RaidenMultipartAudioViewController? {
                    viewController.isSeason = isSeason
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
                
            case .VOD_PLAYLIST:
                if let viewController = Navigation.shared.raidenVideoPlaylistVC(for: navigationData) as RaidenVideoPlaylistViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                
            case .AOD_PLAYLIST:
                if let viewController = Navigation.shared.raidenAudioPlaylistVC(for: navigationData) as RaidenAudioPlaylistViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
             
            case .DOC_SINGLE:
              if let viewController = Navigation.shared.raidenSinglePartDocDetailsVC(for: navigationData) as RaidenSinglePartDocumentViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            case .DOC_MULTI:
              if let viewController = Navigation.shared.raidenMultipartDocDetailsVC(for: navigationData) as RaidenMultiPartDocumentViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
              
            case .DOC_PLAYLIST:
              if let viewController = Navigation.shared.raidenDocumentPlaylistVC(for: navigationData) as RaidenDocumentPlaylistViewController? {
                    UIApplication.topViewController()?.navigationController?.pushViewController(viewController, animated: true)
                }
                break
                
            default:
                break
            }
        }
        
    }
  
  func stopCurrentPlayerForDeeplink(){
      let appD = UIApplication.shared.delegate as! AppDelegate
      PhoenixPlayerViewController.shared.pausePlayer()
      AudioPlayerManager.shared.pause()
      NonDRMOfflineViewController.shared.pausePlayer()
      PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
      guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
          return
      }
      tabBarController.audioStickyPlayer.isHidden = true
      appD.isAudioPlaying = false
      appD.currentAudioPlayingId = ""
      
      if appD.pictureInPictureController != nil {
          if appD.pictureInPictureController.isPictureInPictureActive {
             appD.stopPIP = true
             appD.pipFromBackground = false
             appD.pictureInPictureController.stopPictureInPicture()
          }
      }
  }
  
    //MARK: Navigate to Phoenix Login page.
    @objc func openPhoenixLoginPage(){
      self.stopCurrentPlayerForDeeplink()
      let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
      let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
      viewController.mainTabbar = self.tabBarController
      viewController.modalPresentationStyle = .fullScreen
      UIApplication.topViewController()?.navigationController?.present(viewController, animated: false, completion: nil)
    }
  
    //MARK: Navigate to Raiden Login page.
    @objc func openRaidenLoginPage(){
      self.stopCurrentPlayerForDeeplink()
      let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
      let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
      viewController.mainTabbar = self.tabBarController
      viewController.modalPresentationStyle = .fullScreen
      UIApplication.topViewController()?.navigationController?.present(viewController, animated: false, completion: nil)
    }
    
    func closePollView() {
        DispatchQueue.main.async {
            if #available(iOS 13.0, *) {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }),
                   let pollView = keyWindow.viewWithTag(9999) {
                    pollView.removeFromSuperview()
                }
            } else {
                if let keyWindow = UIApplication.shared.keyWindow,
                   let pollView = keyWindow.viewWithTag(9999) {
                    pollView.removeFromSuperview()
                }
            }
        }
    }
}


extension PushNotification {
    func fetchCategorySubPolls(contentData: ContentList){
        //Polls Check
        self.pollsViewModel.newPollData.removeAll()
        print("Sub Categories::: \(String(describing: contentData.contentSubCategoryUuid))")
        print("Categories::: \(String(describing: contentData.contentCategoryUuid))")
        
        var combinedCategories: [String] = []
        if let categories = contentData.categories {
            combinedCategories = categories.compactMap { $0.categoryUuid }
            print("Categories Array::: \(combinedCategories)")
        }
        
        self.pollsViewModel.category = combinedCategories
        self.pollsViewModel.contentUuid = contentData.contentUuid ?? ""
        self.pollsViewModel.currentContentList = contentData
    }
}
