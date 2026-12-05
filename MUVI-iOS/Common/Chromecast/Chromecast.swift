//
//  Chromecast.swift
//  Sapphire
//
//  Created by Anshuman Das on 08/11/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK
import MuviPlayer

class Chromecast: NSObject {
    static let shared: Chromecast = Chromecast()
    override init() {}
    
    var kReceiverAppID = Utility.shared.castReceiverID
    let appd = UIApplication.shared.delegate as! AppDelegate
    var sessionManager: GCKSessionManager!
    var miniMediaControlsViewController: GCKUIMiniMediaControlsViewController!
    var googleCastButton = GCKUICastButton()
    var currentVC: UIViewController!
    var mediaView: UIView!
    var videoPoster: String?
    var videoInfo: MuviPlayerModel?
    var chromecastTimer: Timer!
    var response: ((Bool) -> ())?
    var isTrailer: Bool?
    var isPlaylist: Bool?
    
    func setCastSession(vc: UIViewController) {
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        sessionManager.add(self)
        
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState != .playing &&
            GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState != .paused &&
            GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState != .buffering {
            
            self.setUpCastView(vc)
        }
    }
    
    //MARK: Setup cast view
    private func setUpCastView(_ vc: UIViewController) {
        // Set cast session
        
        let castContext = GCKCastContext.sharedInstance()
        self.miniMediaControlsViewController = castContext.createMiniMediaControlsViewController()
        self.miniMediaControlsViewController?.delegate = self
        
        // Customize UI
        let castStyle = GCKUIStyle.sharedInstance()
        castStyle.castViews.mediaControl.backgroundColor = UIColor.appbackgroundColor().lighter() ?? UIColor.white
        castStyle.castViews.mediaControl.headingTextColor = UIColor.textColor()
        castStyle.castViews.mediaControl.headingTextFont = UIFont.lblBold()
        castStyle.castViews.mediaControl.bodyTextColor = UIColor.textColor().withAlphaComponent(0.8)
        castStyle.castViews.mediaControl.bodyTextFont = UIFont.lblNormal()
        castStyle.castViews.mediaControl.sliderProgressColor = UIColor.buttonColor()
        castStyle.castViews.mediaControl.iconTintColor = UIColor.textColor()
        castStyle.castViews.mediaControl.buttonTextColor = UIColor.buttonColor()
        castStyle.castViews.mediaControl.sliderTooltipBackgroundColor = UIColor.buttonColor()
       
        if #available(iOS 13.0, *) {
            castStyle.castViews.mediaControl.playImage.withTintColor(UIColor.textColor(), renderingMode: .alwaysTemplate)
            castStyle.castViews.mediaControl.pauseImage.withTintColor(UIColor.textColor(), renderingMode: .alwaysTemplate)
            castStyle.castViews.mediaControl.subtitlesTrackImage.withTintColor(UIColor.textColor(), renderingMode: .alwaysTemplate)
            castStyle.castViews.mediaControl.volumeImage.withTintColor(UIColor.textColor(), renderingMode: .alwaysTemplate)
        } else {
            // Fallback on earlier versions
        }
        
        castStyle.castViews.deviceControl.backgroundColor = UIColor.appbackgroundColor().lighter() ?? UIColor.white
        castStyle.castViews.deviceControl.headingTextColor = UIColor.textColor()
        castStyle.castViews.deviceControl.headingTextFont = UIFont.lblBold()
        castStyle.castViews.deviceControl.bodyTextColor = UIColor.textColor().withAlphaComponent(0.8)
        castStyle.castViews.deviceControl.bodyTextFont = UIFont.lblNormal()
        castStyle.castViews.deviceControl.iconTintColor = UIColor.textColor()
        castStyle.castViews.deviceControl.buttonTextColor = UIColor.buttonColor()
        castStyle.castViews.deviceControl.sliderProgressColor = UIColor.buttonColor()
        
        castStyle.castViews.instructions.backgroundColor = UIColor.appbackgroundColor().lighter() ?? UIColor.white
        castStyle.castViews.instructions.headingTextColor = UIColor.textColor()
        castStyle.castViews.instructions.headingTextFont = UIFont.lblBold()
        castStyle.castViews.instructions.bodyTextColor = UIColor.textColor().withAlphaComponent(0.8)
        castStyle.castViews.instructions.bodyTextFont = UIFont.lblNormal()
        castStyle.castViews.instructions.iconTintColor = UIColor.textColor()
        castStyle.castViews.instructions.buttonTextColor = UIColor.buttonColor()
        castStyle.castViews.instructions.sliderProgressColor = UIColor.buttonColor()
        
        castStyle.apply()
        
        if var topController: UIViewController = UIApplication.shared.keyWindow?.rootViewController {
            while (topController.presentedViewController != nil) {
                topController = topController.presentedViewController!
            }
        }
        
        self.currentVC = vc
        
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            guard let tabBarController = currentVC.tabBarController as? PhoenixTabbarViewController else {
                return
            }
            
            self.updateCastMiniView(isHidden: true)
            
            if let viewController = self.miniMediaControlsViewController {
                viewController.view.frame = tabBarController.castView.bounds
                tabBarController.castView.addSubview(viewController.view)
            }
        }
        else if MuviTemplate.shared.activeTemplate == .Raiden {
            guard let tabBarController = currentVC.tabBarController as? RaidenTabbarViewController else {
                return
            }
            
            self.updateCastMiniView(isHidden: true)
            
            if let viewController = self.miniMediaControlsViewController {
                viewController.view.frame = tabBarController.castView.bounds
                tabBarController.castView.addSubview(viewController.view)
            }
        }
    }

    //MARK: Hide or show cast view
    private func updateCastMiniView(isHidden: Bool = true) {
        if let presentedVC = UIApplication.shared.keyWindow?.rootViewController?.presentedViewController {
            if #available(iOS 14.0, *) {
                let currentVisibleVC = presentedVC.children.first?.childViewControllerForPointerLock
                
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    guard let tabBarController = currentVisibleVC?.tabBarController as? PhoenixTabbarViewController else {
                        return
                    }
                    
                    tabBarController.castView.isHidden = isHidden
                }
                else if MuviTemplate.shared.activeTemplate == .Raiden {
                    guard let tabBarController = currentVisibleVC?.tabBarController as? RaidenTabbarViewController else {
                        return
                    }
                    
                    tabBarController.castView.isHidden = isHidden
                }
            } else {
                // Fallback on earlier versions
            }
        }
    }

    //MARK: Cast Media
    func castMedia() {
        var customDataObject:NSMutableDictionary? = NSMutableDictionary()
        
        if self.videoInfo?.isDrm == 1 {
            customDataObject = self.castDRMVideo(videoData: self.videoInfo, posterData: self.videoPoster) ?? nil
        }
        else {
            customDataObject = self.castNonDRMVideo(videoData: self.videoInfo, posterData: self.videoPoster) ?? nil
        }
        
        let videoUrl = customDataObject?.value(forKey: "video_url") as? String ?? ""
        let contentType = customDataObject?.value(forKey: "content_type") as? String ?? ""
        let metaData = self.setMetaData(customData: customDataObject)
        let subtitleData = self.setSubtitles(subtitleData: self.videoInfo?.subtitleData)
        
        let mediaData = GCKMediaInformationBuilder()
        mediaData.contentID = videoUrl
        mediaData.streamType = GCKMediaStreamType.buffered
        mediaData.contentType = contentType
        mediaData.metadata = metaData
        mediaData.mediaTracks = subtitleData
        mediaData.textTrackStyle = nil
        mediaData.customData = customDataObject
      
        ///let resumeTime = customDataObject?.value(forKey: "resume_time") as? String ?? ""
        ///let cc:Int32  = 600
        ///let cmt:CMTime = CMTime(seconds: Double(resumeTime) ?? 0.0, preferredTimescale: cc)
        ///if let request =  sessionManager.currentSession?.remoteMediaClient?.loadMedia(mediaInformation, autoplay: true, playPosition: CMTimeGetSeconds(cmt)){}
        
        let mediaInformation = mediaData.build()
        if let request =  sessionManager.currentSession?.remoteMediaClient?.loadMedia(mediaInformation){
            request.delegate = self
        }
    }
    
    //MARK: Set non-DRM media data
    private func castNonDRMVideo(videoData: MuviPlayerModel?, posterData: String?) -> NSMutableDictionary? {
        guard self.videoInfo?.hls_url != nil else {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return nil
        }
        
        let jsonObject:NSMutableDictionary = NSMutableDictionary()
        jsonObject.setValue(self.videoInfo?.hls_url, forKey: "video_url")
        jsonObject.setValue("video/mp4", forKey: "content_type")
        jsonObject.setValue(self.videoInfo?.title ?? "", forKey: "title")
        jsonObject.setValue(self.videoInfo?.description ?? "", forKey: "description")
        jsonObject.setValue(self.videoInfo?.played_length, forKey: "resume_time")
        let castPoster = posterData ?? "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
        jsonObject.setValue(castPoster, forKey: "poster")
        
        return jsonObject
    }
    
    //MARK: Set DRM media data
    private func castDRMVideo(videoData: MuviPlayerModel?, posterData: String?) -> NSMutableDictionary?  {
        guard self.videoInfo?.videoUrl != nil else {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return nil
        }
      
        let jsonObject:NSMutableDictionary = NSMutableDictionary()
        jsonObject.setValue(self.videoInfo?.videoUrl, forKey: "video_url")
        jsonObject.setValue(self.videoInfo?.chromecastLicenseUrl, forKey: "licenseUrl")
        jsonObject.setValue(self.videoInfo?.played_length, forKey: "resume_time")
        jsonObject.setValue("0", forKey: "is_log")
        jsonObject.setValue("mped_dash", forKey: "video_type")
        jsonObject.setValue("application/dash+xml", forKey: "content_type")
        jsonObject.setValue(self.videoInfo?.title ?? "", forKey: "title")
        jsonObject.setValue(self.videoInfo?.description ?? "", forKey: "description")
        let castPoster = posterData ?? "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
        jsonObject.setValue(castPoster, forKey: "poster")
        
        return jsonObject
    }
    
    //MARK: Set metadata
    private func setMetaData(customData: NSMutableDictionary?) -> GCKMediaMetadata {
        let title = customData?.value(forKey: "title") as? String ?? ""
        let description = customData?.value(forKey: "description") as? String ?? ""
        let poster = customData?.value(forKey: "poster") as? String ?? ""
        
        let metaData = GCKMediaMetadata()
        metaData.setString(title, forKey: kGCKMetadataKeyTitle)
        metaData.setString(description, forKey: kGCKMetadataKeySubtitle)
        metaData.addImage(GCKImage(url: URL(string: poster)!, width: 70, height: 70))
        
        return metaData
    }
    
    //MARK: Set subtitles
    private func setSubtitles(subtitleData: [SubtitleInfoModel]?) -> [GCKMediaTrack] {
        var subtitlesArray = [GCKMediaTrack]()
        
        if subtitleData?.count ?? 0 > 0 {
            var subtitleIndex = 0
            for index in 0...(subtitleData?.count ?? 0) - 1 {
                if self.isTrailer == true {
                    subtitleIndex = index + 1
                } else {
                    subtitleIndex = index
                }
                
                let subtitlesTrack = GCKMediaTrack(identifier: subtitleIndex,
                                                   contentIdentifier: subtitleData?[index].subtitleUrl,
                                                   contentType: "text/vtt",
                                                   type: GCKMediaTrackType.text,
                                                   textSubtype: GCKMediaTextTrackSubtype.captions,
                                                   name: subtitleData?[index].languageType,
                                                   languageCode: subtitleData?[index].languageCode,
                                                   customData: nil)!
                subtitlesArray.append(subtitlesTrack)
            }
            
            return subtitlesArray
        }
        
        return []
    }
    
    //MARK: Stop chromecast
    func stopChromecast() {
        if self.chromecastTimer != nil {
            self.chromecastTimer.invalidate()
        }
        
        self.updateCastMiniView(isHidden: true)
        
        if self.miniMediaControlsViewController != nil{
            self.miniMediaControlsViewController.removeFromParent()
        }
        
        sessionManager.remove(self)
        sessionManager.endSession()
        sessionManager.endSessionAndStopCasting(true)
        sessionManager = nil
        
        self.response?(true)
    }
}

//MARK: - GCKRequestDelegate
extension Chromecast: GCKRequestDelegate {
    func request(_ request: GCKRequest, didFailWithError error: GCKError) {
        if self.chromecastTimer != nil {
            self.chromecastTimer.invalidate()
            self.chromecastTimer = nil
        }
    
        self.updateCastMiniView(isHidden: true)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "failed_cast"), object: self, userInfo: nil)
    }
    
    func requestDidComplete(_ request: GCKRequest) {
        self.updateCastMiniView(isHidden: false)
        
        if self.chromecastTimer != nil {
            self.chromecastTimer.invalidate()
            self.chromecastTimer = nil
        }
       
        self.chromecastTimer = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(self.update), userInfo: nil, repeats: true)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "CastMediaLoded"), object: nil)
    }
    
    @objc func update(){
        if sessionManager != nil {
            if sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState.rawValue == nil ||
                sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.idleReason == GCKMediaPlayerIdleReason.finished {
                self.updateCastMiniView(isHidden: true)
                
                if self.chromecastTimer != nil {
                    self.chromecastTimer.invalidate()
                    self.chromecastTimer = nil
                }
                
                if self.isPlaylist == true {
                    self.isPlaylist = false
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"now_playing"), object: self, userInfo: nil)
                }
            }
        }
    }
}

//MARK: - GCKUIMiniMediaControlsViewControllerDelegate
extension Chromecast: GCKUIMiniMediaControlsViewControllerDelegate {
    func miniMediaControlsViewController(_ miniMediaControlsViewController: GCKUIMiniMediaControlsViewController, shouldAppear: Bool) {
    }
}

//MARK: - GCKSessionManagerListener
extension Chromecast: GCKSessionManagerListener {
    func sessionManager(_ sessionManager: GCKSessionManager, willStart session: GCKSession) {
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_WAIT_TILL_CHROME_CAST_IS_GETTING_CONNECTED), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CHROMECAST_CONNECTED), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, willEnd session: GCKSession) {
        if self.isPlaylist == true {
            self.isPlaylist = false
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"now_playing"), object: self, userInfo: nil)
        }
        self.stopChromecast()
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, willStart session: GCKCastSession) {}
    
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKSession) {}
    
    func sessionManager(_ sessionManager: GCKSessionManager, willEnd session: GCKCastSession) {}
    
    func sessionManager(_: GCKSessionManager, didEnd _: GCKSession, withError error: Error?) {}

    func sessionManager(_: GCKSessionManager, didFailToStartSessionWithError error: Error?) {}

    func sessionManager(_: GCKSessionManager, didFailToResumeSession _: GCKSession, withError _: Error?) {}
      
    func remoteMediaClient(_: GCKRemoteMediaClient, didUpdate mediaStatus: GCKMediaStatus?) {}
    
    func sessionManager(_ sessionManager: GCKSessionManager, didSuspend session: GCKSession, with reason: GCKConnectionSuspendReason) {}
    
    func sessionManager(_ sessionManager: GCKSessionManager, didSuspend session: GCKCastSession, with reason: GCKConnectionSuspendReason) {}
    
    func sessionManager(_ sessionManager: GCKSessionManager, session: GCKSession, didUpdate device: GCKDevice) {}
}
