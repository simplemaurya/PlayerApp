//
//  PhoenixAudioAdLoader.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 17/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK
import GoogleInteractiveMediaAds

/*
 let adTagUrl = [
     "https://x3.instreamatic.com/v5/vast/777",
     "https://pubads.g.doubleclick.net/gampad/ads?iu=/21775744923/external/nonlinear_ad_samples&sz=480x70&cust_params=sample_ct%3Dnonlinear&ciu_szs=300x250%2C728x90&gdfp_req=1&output=vast&unviewed_position_start=1&env=vp&impl=s&correlator=",
     "https://cdnzone.nuevodevel.com/pub/5.0/e-n-1/nonlinear_sample_02.xml",
     "https://cdnzone.nuevodevel.com/pub/5.0/e-n-1/nonlinear_sample_01.xml"
 ]
 */
    
extension PhoenixAudioMiniViewController {
    func requestAds(_ trackUrl: String?, _ ad: MediaAdRoll?) {
        guard ad?.adTag.isEmpty == false else {
            return
        }
        
        print("$$$ Audio Ad - adTagUrl ", ad?.adTag ?? "")
        
        self.currentTrackPlaying = trackUrl
        self.setAudioAdPlayer() //Setup audio ad player
        self.updateAdUIElements() //Update audio ad player UI
        self.adManagerData = ad
        
        let adDisplayContainer = IMAAdDisplayContainer(adContainer: self.adsViewController.view, viewController: self.adsViewController, companionSlots: nil)
        let request = IMAAdsRequest(adTagUrl: ad?.adTag ?? "",
                                    adDisplayContainer: adDisplayContainer,
                                    avPlayerVideoDisplay: IMAAVPlayerVideoDisplay(avPlayer: adsPlayer),
                                    pictureInPictureProxy: self.appd.pictureInPictureProxy,
                                    userContext: ad)
        
        let adsIMASettings = IMASettings()
        adsIMASettings.enableBackgroundPlayback = true
        adsLoader = IMAAdsLoader(settings: adsIMASettings)
        adsLoader?.delegate = self
        adsLoader?.requestAds(with: request)
    }
}

extension PhoenixAudioMiniViewController: IMAAdsLoaderDelegate {
    func adsLoader(_ loader: IMAAdsLoader, adsLoadedWith adsLoadedData: IMAAdsLoadedData) {
        adLoadedData = adsLoadedData
        adsManager = adsLoadedData.adsManager
        adsManager?.delegate = self
        adsManager?.initialize(with: nil)
    }
    
    func adsLoader(_ loader: IMAAdsLoader, failedWith adErrorData: IMAAdLoadingErrorData) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        self.appd.window?.makeToast(message: adErrorData.adError.message ?? LanguageTranslation.shared.getLangString(key: LanguageKey.AD_REQUEST_ERROR), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        self.audioAdCompleted(self.currentAdInfo)
    }
}

extension PhoenixAudioMiniViewController: IMAAdsManagerDelegate {
    // Play each ad once it has been loaded
    func adsManager(_ adsManager: IMAAdsManager, didReceive event: IMAAdEvent) {
        if AudioAd.shared.closePlayer {
            self.adsManager?.destroy()
            self.adsManager = nil
            return
        }
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        
        if let adinfo = adLoadedData.userContext {
            self.currentAdInfo = adinfo as! MediaAdRoll
        }
        
        switch event.type {
        case IMAAdEventType.LOADED:
            AudioPlayerManager.shared.pause()
            self.showAdPlayer()
        
        case IMAAdEventType.ALL_ADS_COMPLETED:
            let adInfo = adLoadedData.userContext as? MediaAdRoll
            if let adRolltime = adInfo?.rollTime,  AudioAd.shared.midRoll?[adRolltime]?.count ?? 0 > 0, adInfo?.rolltype == 2 {
                //If multiple midroll ad with same roll time present
                self.playMidRoll(adRolltime)
                return
            }
            
            AudioAd.shared.isAudioAdPlaying = false
            self.hideAdplayer()
            self.hideAdUIElements(adInfo?.rolltype ?? 0)
            self.playAudioAfterAdEnds(adinfo: adLoadedData.userContext as? MediaAdRoll, currenttracktime: self.currentAudioTrackTime)
        
        case IMAAdEventType.AD_BREAK_FETCH_ERROR:
            self.appd.window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.AD_FETCH_ERROR), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            break
            
        default:
            break
        }
    }
    
    // Fall back to playing content
    func adsManager(_ adsManager: IMAAdsManager, didReceive error: IMAAdError) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        self.appd.window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.AD_ERROR), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        self.audioAdCompleted(self.currentAdInfo)
    }
 
    // Pause the content for the SDK to play ads.
    func adsManagerDidRequestContentPause(_ adsManager: IMAAdsManager) {}

    // Resume the content since the SDK is done playing ads (at least for now).
    func adsManagerDidRequestContentResume(_ adsManager: IMAAdsManager) {}
    
    func adsManagerAdPlaybackReady(_ adsManager: IMAAdsManager) {}
    
    func adsManager(_ adsManager: IMAAdsManager, adDidProgressToTime mediaTime: TimeInterval, totalTime: TimeInterval) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_slider"), object: self, userInfo: ["mediaTime":mediaTime, "totalTime":totalTime])
    }
}

func stringFromTimeInterval(_ timeinterval: TimeInterval) -> NSString {
    var ti = NSInteger(timeinterval)
    var ms = ti * 1000
    var seconds = ti % 60
    var minutes = (ti / 60) % 60
    var hours = (ti / 3600)
    return NSString(format: "%0.2d:%0.2d",minutes,seconds) //NSString(format: "%0.2d:%0.2d:%0.2d",hours,minutes,seconds,ms)
}




extension PhoenixAudioMiniViewController {
    public func showHidePollButton() {
        let isLoggedIn = UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        let isPollEnabled = UserDefaults.standard.string(forKey: UDKey.IS_POLL_ENABLED) == "1"
        let hasPollData = self.pollsViewModel.newPollData.count > 0
        
        DispatchQueue.main.async {
            print("Has Poll Data ::::::::::: \(hasPollData)")
            if hasPollData {
                self.pollButton?.isHidden = !(isLoggedIn && isPollEnabled)
            } else {
                self.checkPolls(contentUUID: self.pollsViewModel.contentUuid, categoryArray: self.pollsViewModel.category) { success in
                    if success {
                        self.pollButton?.isHidden = !(isLoggedIn && isPollEnabled)
                    } else {
                        self.pollButton?.isHidden = true
                    }
                }
            }
        }
    }
}
