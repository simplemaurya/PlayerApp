//
//  PhoenixAdPlayerViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 06/10/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import MuviPlayer
import GoogleInteractiveMediaAds

//MARK: - Vast Tag Ads
//Roll type (1->pre, 2->mid, 4->post)
//Roll duration type (1->in percent, 2->in seconds)
//Ad is skippable or not(0->No, 1->Yes)

protocol AdsPlayerDelegate {
    func isVastTagAdExist(seekTime: Double) -> Bool
    func getVastTagAd(_ ad: AdDetailsInfo, _ duration: Double, completion: ((_ preRoll: MediaAdRoll?, _ midRoll: [Int: [MediaAdRoll]]?, _ postRoll: MediaAdRoll?) -> Void))
    func requestVastTagAd(adtag: String, adcontext: VideoAds.AdUserContext)
    func createAdDisplayContainer() -> IMAAdDisplayContainer
    func setAdPlayer(pip: Bool, headerCell: PhoenixDetailsPageHeaderCell, muviPlayerView: UIView)
    func startAdsPlayer()
    func adCompleted()
    func destroyAdsPlayer()
    func removeAdData()
    func updatePipControls(_ adPlaying: Bool)
}

extension PhoenixPlayerViewController: AdsPlayerDelegate {
    
    func isVastTagAdExist(seekTime: Double) -> Bool {
        if muviPlayerData?.ad != nil && muviPlayerData?.ad?.adServerCode == "VastTag" && (muviPlayerData?.adPreRoll != nil || muviPlayerData?.adMidRoll != nil || muviPlayerData?.adPostRoll != nil) {
            
            return true
        }
        
        return false
    }
    
    func getVastTagAd(_ ad: AdDetailsInfo, _ duration: Double, completion: (_ preRoll: MediaAdRoll?, _ midRoll: [Int: [MediaAdRoll]]?, _ postRoll: MediaAdRoll?) -> Void) {
        let mediaDuration = Double(self.muviPlayerData?.duration?.toSeconds() ?? 0)
        let adDuration = duration.isFinite && duration > 0 ? duration : mediaDuration
        VideoAds.shared.getAds(ad, adDuration) { preroll, midroll, postroll in
            completion(preroll, midroll, postroll)
        }
    }
    
    //Request for ad loader and ad manager
    func requestVastTagAd(adtag: String, adcontext: VideoAds.AdUserContext) {
        self.isAdPlaying = true
        self.hidePlayerControls(true)
        self.showActivityIndicator()
        
        let adsIMASettings = IMASettings()
        adsIMASettings.enableBackgroundPlayback = true
        let userContext = adcontext
        var adAVPlayer = AVPlayer()
        
        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            adAVPlayer = self.adsPlayer
        }
        else {
            adAVPlayer = self.playerView.player
        }
            
        let request = IMAAdsRequest(adTagUrl: adtag,
                                    adDisplayContainer: self.createAdDisplayContainer(),
                                    avPlayerVideoDisplay: IMAAVPlayerVideoDisplay(avPlayer: adAVPlayer),
                                    pictureInPictureProxy: self.appD.pictureInPictureProxy,
                                    userContext: userContext)
        
        self.adsLoader = IMAAdsLoader(settings: adsIMASettings)
        self.adsLoader?.delegate = self
        self.adsLoader?.requestAds(with: request)
    }
    
    //Create container view to play ad
    func createAdDisplayContainer() -> IMAAdDisplayContainer {
        self.adsViewController.view.removeFromSuperview()
        self.adsViewController.removeFromParent()
        
        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            self.adsViewController.view.backgroundColor = .clear
            self.adsPlayerLayer = AVPlayerLayer(player: self.adsPlayer)
            self.adsPlayerLayer.frame = self.adsViewController.view.frame
            self.adsViewController.view.layer.addSublayer(self.adsPlayerLayer)
            
            self.adsViewController.view.frame = UIApplication.shared.windows.first!.bounds
            UIApplication.shared.windows.first?.addSubview((self.adsViewController.view)!)
            UIApplication.shared.windows.first?.bringSubviewToFront(self.adsViewController.view)
        }
        else {
            if self.fromvc == "singlepartvc" {
                headerCell = phoenixDetailsPage?.tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as! PhoenixDetailsPageHeaderCell
            } else if self.fromvc == "multipartvc" {
                if let cell = phoenixMultiPartDetailsPage?.multipartTableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? PhoenixDetailsPageHeaderCell {
                    headerCell = cell
                }
            } else if self.fromvc == "playlistvc" {
                if let cell = phoenixVideoPlaylistPage?.videoPlaylistTableview.cellForRow(at: IndexPath(row: 0, section: 0)) as? PhoenixDetailsPageHeaderCell {
                    headerCell = cell
                }
            } else if self.fromvc == "enduserplaylist" {
                if let view = videoPlaylistDetailsPage?.muviPlayerView {
                    muviPlayerView = view
                }
            } else if self.fromvc == "channelVc" {
                if let view = epgChannelDetailsPage?.playerContainerView {
                    muviPlayerView = view
                }
            }
            
            if self.fromvc == "enduserplaylist" {
                self.adsViewController.view.frame = muviPlayerView.bounds
                muviPlayerView.addSubview(self.adsViewController.view)
                muviPlayerView.bringSubviewToFront(self.adsViewController.view)
            }  else if self.fromvc == "channelVc" {
                self.adsViewController.view.frame = muviPlayerView.bounds
                muviPlayerView.addSubview(self.adsViewController.view)
                muviPlayerView.bringSubviewToFront(self.adsViewController.view)
            } else {
                self.adsViewController.view.frame = headerCell.bounds
                headerCell.addSubview(self.adsViewController.view)
                headerCell.bringSubviewToFront(self.adsViewController.view)
            }
            
            self.adsViewController.view.backgroundColor = .clear
            self.adsPlayerLayer = AVPlayerLayer(player: self.adsPlayer)
            self.adsPlayerLayer.frame = self.adsViewController.view.frame
            self.adsViewController.view.layer.addSublayer(self.adsPlayerLayer)
        }

        return IMAAdDisplayContainer(adContainer: self.adsViewController.view,
                                     viewController: self.adsViewController,
                                     companionSlots: nil)
    }
    
    //Set ad player
    func setAdPlayer(pip: Bool = false, headerCell: PhoenixDetailsPageHeaderCell = PhoenixDetailsPageHeaderCell(), muviPlayerView: UIView = UIView()) {
        self.adsViewController.view.removeFromSuperview()
        self.adsViewController.removeFromParent()
        
        if pip {
            UIApplication.shared.windows.first?.addSubview((self.adsViewController.view)!)
            self.adsViewController.view.frame = UIApplication.shared.windows.first!.bounds
        }
        else {
            
            if self.fromvc == "enduserplaylist" {
                self.adsViewController.view.frame = muviPlayerView.bounds
                muviPlayerView.addSubview(self.playerView)
                muviPlayerView.addSubview(self.adsViewController.view)
                muviPlayerView.bringSubviewToFront(self.adsViewController.view)
            } else if self.fromvc == "channelVc" {
                self.adsViewController.view.frame = muviPlayerView.bounds
                muviPlayerView.addSubview(self.playerView)
                muviPlayerView.addSubview(self.adsViewController.view)
                muviPlayerView.bringSubviewToFront(self.adsViewController.view)
            } else {
                self.adsViewController.view.frame = headerCell.bounds
                headerCell.addSubview(self.playerView)
                headerCell.addSubview(self.adsViewController.view)
                headerCell.bringSubviewToFront(self.adsViewController.view)
            }
        }
        
        self.adsViewController.view.backgroundColor = .clear
        self.adsPlayerLayer = AVPlayerLayer(player: self.adsPlayer)
        self.adsPlayerLayer.frame = self.adsViewController.view.frame
        self.adsViewController.view.layer.addSublayer(self.adsPlayerLayer)
    }
    
    //Start ad
    func startAdsPlayer() {
        self.playerView.player.pause()
        self.playerView.player.volume = 1
        self.playerView.resetPlayBackSpeed()
        self.pollButton.isHidden = true
        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            self.adsManagerInPip?.start()
        }
        else {
            self.adsManager?.start()
        }
    }
    
    //Ad end
    func adCompleted() {
        self.playerView.setPlaybackSpeed(speed: self.currentPlayBackSpeed, atIndex: self.currentSelectedPlaybackSpeedIndex)
        self.playerView.player.rate = self.currentPlayBackSpeed
        
        if self.isMidRollPlaying && self.isMidRollExist() {
            //Play midroll ad with same roll time
            self.playMidRollAd(midRoll: self.currentMidRollAd)
        }
        else {
            self.isAdPlaying = false
            self.updatePipControls(self.isAdPlaying)
            self.destroyAdsPlayer()
            if (self.playerView.player.currentItem != nil){
                if (Int(self.playerView.player.currentTime().seconds) == Int( 0.0)) && !isPlayerSeeking {
                    callLogTimer?.invalidate()
                    callLogTimer = nil
                    self.callVideoLogs(status: "start")
                    callLogTimer = Timer.scheduledTimer(timeInterval: 30, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
                }else {
                    self.startTime = self.playerView.player.currentTime().seconds
                    isPlayerSeeking = false
                    callLogTimer?.invalidate()
                    callLogTimer = nil
                    self.callVideoLogs(status: playerStatus)
                    callLogTimer = Timer.scheduledTimer(timeInterval: 30, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
                }
            }
        }
    }
    
    //Remove ad instance and property
    func destroyAdsPlayer() {
        self.isAdPlaying = false
        self.hidePlayerControls(false)
        self.viewAbovePlayer.removeFromSuperview()
        
        self.adsViewController.view.removeFromSuperview()
        self.adsViewController.removeFromParent()
        self.adsPlayer.replaceCurrentItem(with: nil)
        
        //Show Poll View If Present
        self.showHidePollButton()
        
        if self.adsLoader != nil {
            self.adsLoader?.contentComplete()
            self.adsLoader = nil
        }
        
        if self.adsManager != nil {
            self.adsManager?.destroy()
        }
        
        if self.adsManagerInPip != nil {
            self.adsManagerInPip?.destroy()
        }
        
        //For Preroll Ad
        if self.isPreRollPlaying && !self.appD.isTrailerPlaying {
            self.preRollAd = nil
            self.isPreRollPlaying = false
            self.playerView.player.volume = 1
        }
        
        //For Postroll Ad
        if self.isPostRollPlaying {
            self.isPostRollPlaying = false
            self.playerView.isHidden = false
            self.seekStartTime = 0
            self.seekEndTime = 0

            if self.nextMedia.isPurchased {
                //self.removeAdData()
            }
            
            self.postRollAd = nil
            if fromvc == "multipartvc" || fromvc == "playlistvc" || fromvc == "enduserplaylist" || fromvc == "channelVc" {
                if playerView.controls?.forwardButton?.isHidden == false, self.nextMedia.content_uniq_id != "" {
                    if UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appD.isAutoPlayEnable{
                        self.playerDelagte?.nextButtonTapped(media: self.nextMedia, isAutoplay: true )
                        return
                    }
                    else {
                        self.playerView.player.pause()
                        self.playerView.player.replaceCurrentItem(with: nil)
                        self.playerDelagte?.playbackDidEnd()
                        return
                    }
                    self.hidePlayerControls(false)
                    return
                }
                 
            }
                self.playerView.player.pause()
                self.playerView.player.replaceCurrentItem(with: nil)
                self.playerDelagte?.playbackDidEnd()
        }
        
        //For MidRoll Ad
        if self.isMidRollPlaying {
            self.isMidRollPlaying = false
        }
    }
    
    func removeAdData() {
        // Disconnect the old session before destruction can deliver SDK callbacks.
        self.adsLoader?.delegate = nil
        self.adsManager?.delegate = nil
        self.adsManagerInPip?.delegate = nil
        if self.isPreRollPlaying {
            self.playerView.player.volume = 1
        }
        self.preRollAd = nil
        self.midRollAd = nil
        self.postRollAd = nil
        self.isAdPlaying = false
        self.isPreRollPlaying = false
        self.isPostRollPlaying = false
        self.isMidRollPlaying = false
        self.midRollCurrentTime = 0
        self.destroyAdsPlayer()
        
        self.adsManager = nil
        self.adsManagerInPip = nil
    }
    
    func updatePipControls(_ adPlaying: Bool = false) {
        if self.appD.pictureInPictureController != nil {
            if #available(iOS 14.0, *) {
                self.appD.pictureInPictureController.requiresLinearPlayback = adPlaying ///Hide the seekbar
            } else {
                // Fallback on earlier versions
            }
            self.appD.pictureInPictureController.setValue(adPlaying, forKey: "controlsStyle")///Hide the play/pause controls
        }
    }
}

//MARK: - IMAAdsLoaderDelegate
extension PhoenixPlayerViewController: IMAAdsLoaderDelegate {
    func adsLoader(_ loader: IMAAdsLoader, adsLoadedWith adsLoadedData: IMAAdsLoadedData) {
        guard self.isAdPlaying, loader === self.adsLoader else { return }
        let adsRenderingSettings = IMAAdsRenderingSettings()
        adsRenderingSettings.linkOpenerPresentingController = self
        adsRenderingSettings.disableUi = true
        adsRenderingSettings.uiElements = [0] //1: DISPLAY COUNTDOWN & 0: AD_ATTRIBUTION
        adsRenderingSettings.linkOpenerPresentingController?.navigationController?.delegate = self
        adsRenderingSettings.linkOpenerDelegate = self
        if #available(iOS 13.0, *) {
            adsRenderingSettings.linkOpenerPresentingController?.isModalInPresentation = false
        }
    
        // Initialize the ads manager.
        let adContext: VideoAds.AdUserContext = adsLoadedData.userContext as! VideoAds.AdUserContext
    
        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            self.adsManagerInPip = adsLoadedData.adsManager
            self.adsManagerInPip?.delegate = self
            self.adsManagerInPip?.initialize(with: adsRenderingSettings)
        }
        else {
            self.adsManager = adsLoadedData.adsManager
            self.adsManager?.delegate = self
            self.adsManager?.initialize(with: adsRenderingSettings)
        }
    }
    
    func adsLoader(_ loader: IMAAdsLoader, failedWith adErrorData: IMAAdLoadingErrorData) {
        guard loader === self.adsLoader else { return }
        self.destroyAdsPlayer()
        self.hideActivityIndicator()
        if !self.pausePlayerInBackgrd { self.playerView.play() }
    }
}

//MARK: - IMAAdsManagerDelegate
extension PhoenixPlayerViewController: IMAAdsManagerDelegate {
    func adsManager(_ adsManager: IMAAdsManager, didReceive event: IMAAdEvent) {
        guard adsManager === self.adsManager || adsManager === self.adsManagerInPip else { return }
        switch event.type {
        case IMAAdEventType.LOADED:
            self.startAdsPlayer()
            break
            
        case IMAAdEventType.ALL_ADS_COMPLETED:
            self.adCompleted()
            break
        
        case IMAAdEventType.STARTED:
            self.hideActivityIndicator()
            self.viewAbovePlayer.removeFromSuperview()
            self.isAdPlaying = true
            self.updatePipControls(self.isAdPlaying)
            self.hidePlayerControls(true)
            self.playerView.controls?.hideBuffering()
            break
            
        case IMAAdEventType.COMPLETE:
            break
            
        case IMAAdEventType.PAUSE:
            break
            
        case IMAAdEventType.RESUME:
            break
            
        case IMAAdEventType.AD_BREAK_FETCH_ERROR:
            self.hideActivityIndicator()
            break
            
        default: break
        }
    }
    
    func adsManager(_ adsManager: IMAAdsManager, didReceive error: IMAAdError) {
        guard adsManager === self.adsManager || adsManager === self.adsManagerInPip else { return }
        self.destroyAdsPlayer()
        self.hideActivityIndicator()
        if !self.pausePlayerInBackgrd { self.playerView.play() }
    }
    
    // Pause the content for the SDK to play ads.
    func adsManagerDidRequestContentPause(_ adsManager: IMAAdsManager) {}
    
    // Resume the content since the SDK is done playing ads (at least for now).
    func adsManagerDidRequestContentResume(_ adsManager: IMAAdsManager) {
        guard adsManager === self.adsManager || adsManager === self.adsManagerInPip else { return }
        self.adsLoader?.contentComplete()
        self.playerView.player?.rate = 1.0 //self.playBackSpeedBeforeAd
        self.playerView.isPlaying = true
        self.playerView.controls?.playPauseButton?.set(active: true)
    }
}

//MARK: - IMALinkOpenerDelegate
extension PhoenixPlayerViewController: IMALinkOpenerDelegate{
    func linkOpenerDidOpen(inAppLink linkOpener: NSObject) {
        externalLinkClicked = true
    }
    func linkOpenerWillOpen(inAppLink linkOpener: NSObject) {

    }
    func linkOpenerWillClose(inAppLink linkOpener: NSObject) {

    }
    func linkOpenerDidClose(inAppLink linkOpener: NSObject) {
        adsManager?.resume()
    }
    func linkOpenerWillOpenExternalApplication(_ linkOpener: NSObject) {

    }
}

//MARK: - Mid Roll Ad Logic
extension PhoenixPlayerViewController {
    func timeDidChange(player: MuviVideoPlayer, to time: CMTime) {
        guard time.seconds.isFinite else { return }
        if self.isAdPlaying {
            self.hidePlayerControls(true)
            return
        }
        if self.autoplayPlayerControllers {
            self.autoplayPlayerControllers = false
            let currentItemEndTime = self.resetEndTime(toTime: player.currentItem?.asset.duration.seconds ?? 0.0)
            
            DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.5) {
                self.playerView.controls?.totalTimeLabel?.text = currentItemEndTime
            }
        }
        
        let currentTime:Int = Int(time.seconds.rounded())
        
        //MARK: Play MidRoll on Forward/Backward Seek in PIP Mode
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                let timeDiff = time.seconds.rounded() - self.seekEndTime.rounded()
                if !self.forwardseek && !self.backwardseek {
                    if timeDiff >= 14 || timeDiff < 0 {
                        self.playerSeekingStop = true
                    }
                }
            }
        }
        
        self.seekEndTime = time.seconds
        
        //MARK: Play MidRoll on Forward/Backward Seek
        if self.midRollAd?.count ?? 0 > 0 && self.playerSeekingStop {
            self.playerSeekingStop = false

            if self.seekStartTime < self.seekEndTime {
                //Forward Seek
                let recentAd = self.forwardSeek(startTime: self.seekStartTime, endTime: self.seekEndTime)

                if !recentAd.isEmpty {
                    if recentAd.count > 0 {
                        self.midRollCurrentTime = Array(recentAd.keys)[0]
                        self.currentMidRollAd.removeAll()
                        self.currentMidRollAd = recentAd[Int(self.midRollCurrentTime)] ?? []
                        self.playMidRollAd(midRoll: self.currentMidRollAd)
                    }
                }
            }
            else if self.seekStartTime > self.seekEndTime {
                //Backward Seek
                self.backwardSeek(startTime: self.seekStartTime, endTime: self.seekEndTime)
                self.midRollCurrentTime = currentTime
            }
            else if self.seekStartTime == self.seekEndTime {
                //forward/backward nil
            }
        }

        //MARK: Play MidRoll if seek not happens
        else if !self.isAdPlaying && self.midRollAd != nil && self.midRollCurrentTime < currentTime && !self.playerSeekingStarted {///no ad playing currently
            let getMidRollAd = self.midRollAd?.filter({$0.key == currentTime})
            
            if getMidRollAd?.count ?? 0 > 0 {
                self.midRollCurrentTime = currentTime
                self.currentMidRollAd.removeAll()
                self.currentMidRollAd = getMidRollAd?[currentTime] ?? []
                self.playMidRollAd(midRoll: self.currentMidRollAd)
            }
        }
    }
    
    
    func forwardSeek(startTime: Double = 0.0, endTime: Double = 0.0) -> [Int : [MediaAdRoll]] {
        self.recentLeftAdRollTime.removeAll()
        guard startTime.isFinite, endTime.isFinite, endTime > startTime else { return [:] }
        let midRollTimeList = self.midRollAd?.filter { Double($0.key) > startTime && Double($0.key) <= endTime }.keys.sorted()

        if !(midRollTimeList?.isEmpty ?? false) {
            //play recent left ad
            let recentleftAd = self.midRollAd?.filter({$0.key == midRollTimeList?.last})
            self.forwardseek = true
            self.backwardseek = false
            self.recentLeftAdRollTime.removeAll()
            self.recentLeftAdRollTime = recentleftAd ?? [:]
        }

        return recentLeftAdRollTime
    }

    func backwardSeek(startTime: Double = 0.0, endTime: Double = 0.0) {
        self.backwardseek = true
        self.forwardseek = false
        self.recentLeftAdRollTime.removeAll()
    }

    
    func playMidRollAd(midRoll: [MediaAdRoll]) {
        guard !midRoll.isEmpty else { return }
        self.hidePlayerControls(true)
        self.playerView.controls?.showBuffering()
        self.isMidRollPlaying = true
        self.playerView.pause()
        
        let rolltime = midRoll[0].rollTime
        let adContext = VideoAds.AdUserContext(adType: "midroll", rollTime: rolltime)
        self.requestVastTagAd(adtag: midRoll[0].adTag, adcontext: adContext)
        self.currentMidRollAd.remove(at: 0)
        
        self.midRollAd?.removeValue(forKey: rolltime)?.first
    }
    
    func isMidRollExist() -> Bool {
        guard self.currentMidRollAd.count > 0 else {
            return false
        }

        self.viewAbovePlayer.frame = self.playerView.bounds
        self.viewAbovePlayer.backgroundColor = .black
        self.playerView.bufferingLoader.color = .gray
        self.viewAbovePlayer.addSubview(playerView.bufferingLoader)
        self.playerView.addSubview(self.viewAbovePlayer)
      
        return true
    }
    
    func showActivityIndicator() {
        if fromvc == "singlepartvc" {
            self.phoenixDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = false
            self.phoenixDetailsPage?.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }
        else if fromvc == "multipartvc" {
            self.phoenixMultiPartDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = false
            self.phoenixMultiPartDetailsPage?.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }
        else if fromvc == "playlistvc" {
            self.phoenixVideoPlaylistPage?.navigationItem.leftBarButtonItem?.isEnabled = false
            self.phoenixVideoPlaylistPage?.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }
        else if fromvc == "enduserplaylist" {
            self.videoPlaylistDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = false
            self.videoPlaylistDetailsPage?.view.addSubview(ProgressIndicator.shared.activityIndicator)
        } else if fromvc == "channelVc" {
            self.epgChannelDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = false
            self.epgChannelDetailsPage?.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }

        
        self.epgChannelDetailsPage?.navigationItem.removeBarButtonGlass()
        ProgressIndicator.shared.show()
    }
    
    func hideActivityIndicator() {
        if fromvc == "singlepartvc" {
            self.phoenixDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = true
        }
        else if fromvc == "multipartvc" {
            self.phoenixMultiPartDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = true
        }
        else if fromvc == "playlistvc" {
            self.phoenixVideoPlaylistPage?.navigationItem.leftBarButtonItem?.isEnabled = true
        }
        else if fromvc == "enduserplaylist" {
            self.videoPlaylistDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = true
        } else if fromvc == "channelVc" {
            self.epgChannelDetailsPage?.navigationItem.leftBarButtonItem?.isEnabled = true
        }
        
        self.epgChannelDetailsPage?.navigationItem.removeBarButtonGlass()
        ProgressIndicator.shared.hide()
    }
}

/*
 //Ads Delegate
 extension PhoenixDetailsPageViewController: AdsDelegate {
     func adsPlayPause() {
         print("####Ads: pp isPlaying", self.playerViewController.adsManager?.adPlaybackInfo.isPlaying)
         if ((self.playerViewController.adsManager?.adPlaybackInfo.isPlaying) != nil) {
             self.playerViewController.adsManager?.pause()
             VideoAds.shared.isPlaying = false
         } else {
             self.playerViewController.adsManager?.resume()
             VideoAds.shared.isPlaying = true
         }
     }
 
     func adsMuteUnmute() {
         //0 (muted) to 1 (loudest)
         if self.playerViewController.adsManager?.volume == 1.0 {
             self.playerViewController.adsManager?.volume = 0.0
             VideoAds.shared.isMute = true
         } else {
             self.playerViewController.adsManager?.volume = 1.0
             VideoAds.shared.isMute = false
         }
     }
 }
*/

// MARK: - Raiden video ads
extension RaidenPlayerViewController: AdsPlayerDelegate {

    func isVastTagAdExist(seekTime: Double) -> Bool {
        if muviPlayerData?.ad != nil && muviPlayerData?.ad?.adServerCode == "VastTag" && (muviPlayerData?.adPreRoll != nil || muviPlayerData?.adMidRoll != nil || muviPlayerData?.adPostRoll != nil) {

            return true
        }

        return false
    }

    func getVastTagAd(_ ad: AdDetailsInfo, _ duration: Double, completion: (_ preRoll: MediaAdRoll?, _ midRoll: [Int: [MediaAdRoll]]?, _ postRoll: MediaAdRoll?) -> Void) {
        let mediaDuration = Double(self.muviPlayerData?.duration?.toSeconds() ?? 0)
        let adDuration = duration.isFinite && duration > 0 ? duration : mediaDuration
        VideoAds.shared.getAds(ad, adDuration) { preroll, midroll, postroll in
            completion(preroll, midroll, postroll)
        }
    }

    //Request for ad loader and ad manager
    func requestVastTagAd(adtag: String, adcontext: VideoAds.AdUserContext) {
        self.isAdPlaying = true
        self.hidePlayerControls(true)
        self.showActivityIndicator()

        let adsIMASettings = IMASettings()
        adsIMASettings.enableBackgroundPlayback = true
        let userContext = adcontext
        var adAVPlayer = AVPlayer()

        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            adAVPlayer = self.adsPlayer
        }
        else {
            adAVPlayer = self.playerView.player
        }

        let request = IMAAdsRequest(adTagUrl: adtag,
                                    adDisplayContainer: self.createAdDisplayContainer(),
                                    avPlayerVideoDisplay: IMAAVPlayerVideoDisplay(avPlayer: adAVPlayer),
                                    pictureInPictureProxy: self.appD.pictureInPictureProxy,
                                    userContext: userContext)

        self.adsLoader = IMAAdsLoader(settings: adsIMASettings)
        self.adsLoader?.delegate = self
        self.adsLoader?.requestAds(with: request)
    }

    //Create container view to play ad
    func createAdDisplayContainer() -> IMAAdDisplayContainer {
        self.adsViewController.view.removeFromSuperview()
        self.adsViewController.removeFromParent()
        let container: UIView
        if self.appD.pictureInPictureController?.isPictureInPictureActive == true {
            container = self.playerView.window ?? self.view.window ?? self.view
            self.adsPlayerLayer = AVPlayerLayer(player: self.adsPlayer)
            self.adsPlayerLayer.frame = container.bounds
            self.adsViewController.view.layer.addSublayer(self.adsPlayerLayer)
        } else {
            container = self.playerView.superview ?? self.playerViewContainer
        }
        self.adsViewController.view.frame = container.bounds
        self.adsViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.adsViewController.view.backgroundColor = .clear
        container.addSubview(self.adsViewController.view)
        container.bringSubviewToFront(self.adsViewController.view)
        return IMAAdDisplayContainer(adContainer: self.adsViewController.view, viewController: self.adsViewController, companionSlots: nil)
    }

    //Set ad player
    func setAdPlayer(pip: Bool = false, headerCell: PhoenixDetailsPageHeaderCell = PhoenixDetailsPageHeaderCell(), muviPlayerView: UIView = UIView()) {
        _ = createAdDisplayContainer()
    }

    //Start ad
    func startAdsPlayer() {
        self.playerView.player.pause()
        self.playerView.player.volume = 1
        self.playerView.resetPlayBackSpeed()
        self.pollButton.isHidden = true
        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            self.adsManagerInPip?.start()
        }
        else {
            self.adsManager?.start()
        }
    }

    //Ad end
    func adCompleted() {
        self.playerView.setPlaybackSpeed(speed: self.currentPlayBackSpeed, atIndex: self.currentSelectedPlaybackSpeedIndex)
        self.playerView.player.rate = self.currentPlayBackSpeed

        if self.isMidRollPlaying && self.isMidRollExist() {
            //Play midroll ad with same roll time
            self.playMidRollAd(midRoll: self.currentMidRollAd)
        }
        else {
            self.isAdPlaying = false
            self.updatePipControls(self.isAdPlaying)
            self.destroyAdsPlayer()
            if (self.playerView.player.currentItem != nil){
                if (Int(self.playerView.player.currentTime().seconds) == Int( 0.0)) && !isPlayerSeeking {
                    callLogTimer?.invalidate()
                    callLogTimer = nil
                    self.callVideoLogs(status: "start")
                    callLogTimer = Timer.scheduledTimer(timeInterval: 30, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
                }else {
                    self.startTime = self.playerView.player.currentTime().seconds
                    isPlayerSeeking = false
                    callLogTimer?.invalidate()
                    callLogTimer = nil
                    self.callVideoLogs(status: playerStatus)
                    callLogTimer = Timer.scheduledTimer(timeInterval: 30, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
                }
            }
        }
    }

    //Remove ad instance and property
    func destroyAdsPlayer() {
        self.isAdPlaying = false
        self.hidePlayerControls(false)
        self.viewAbovePlayer.removeFromSuperview()

        self.adsViewController.view.removeFromSuperview()
        self.adsViewController.removeFromParent()
        self.adsPlayer.replaceCurrentItem(with: nil)

        //Show Poll View If Present
        self.showHidePollButton()

        if self.adsLoader != nil {
            self.adsLoader?.contentComplete()
            self.adsLoader = nil
        }

        if self.adsManager != nil {
            self.adsManager?.destroy()
        }

        if self.adsManagerInPip != nil {
            self.adsManagerInPip?.destroy()
        }

        //For Preroll Ad
        if self.isPreRollPlaying && !self.appD.isTrailerPlaying {
            self.preRollAd = nil
            self.isPreRollPlaying = false
            self.playerView.player.volume = 1
        }

        //For Postroll Ad
        if self.isPostRollPlaying {
            self.isPostRollPlaying = false
            self.playerView.isHidden = false
            self.seekStartTime = 0
            self.seekEndTime = 0

            if self.nextMedia.isPurchased {
                //self.removeAdData()
            }

            self.postRollAd = nil
            if fromvc == "multipartvc" || fromvc == "playlistvc" || fromvc == "enduserplaylist" || fromvc == "channelVc" {
                if playerView.controls?.forwardButton?.isHidden == false, self.nextMedia.content_uniq_id != "" {
                    if UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appD.isAutoPlayEnable{
                        self.playerDelagte?.nextButtonTapped(media: self.nextMedia, isAutoplay: true )
                        return
                    }
                    else {
                        self.playerView.player.pause()
                        self.playerView.player.replaceCurrentItem(with: nil)
                        self.playerDelagte?.playbackDidEnd()
                        return
                    }
                    self.hidePlayerControls(false)
                    return
                }

            }
                self.playerView.player.pause()
                self.playerView.player.replaceCurrentItem(with: nil)
                self.playerDelagte?.playbackDidEnd()
        }

        //For MidRoll Ad
        if self.isMidRollPlaying {
            self.isMidRollPlaying = false
        }
    }

    func removeAdData() {
        // Disconnect the old session before destruction can deliver SDK callbacks.
        self.adsLoader?.delegate = nil
        self.adsManager?.delegate = nil
        self.adsManagerInPip?.delegate = nil
        if self.isPreRollPlaying {
            self.playerView.player.volume = 1
        }
        self.preRollAd = nil
        self.midRollAd = nil
        self.postRollAd = nil
        self.isAdPlaying = false
        self.isPreRollPlaying = false
        self.isPostRollPlaying = false
        self.isMidRollPlaying = false
        self.midRollCurrentTime = 0
        self.destroyAdsPlayer()

        self.adsManager = nil
        self.adsManagerInPip = nil
    }

    func updatePipControls(_ adPlaying: Bool = false) {
        if self.appD.pictureInPictureController != nil {
            if #available(iOS 14.0, *) {
                self.appD.pictureInPictureController.requiresLinearPlayback = adPlaying ///Hide the seekbar
            } else {
                // Fallback on earlier versions
            }
            self.appD.pictureInPictureController.setValue(adPlaying, forKey: "controlsStyle")///Hide the play/pause controls
        }
    }
}

//MARK: - IMAAdsLoaderDelegate
extension RaidenPlayerViewController: IMAAdsLoaderDelegate {
    func adsLoader(_ loader: IMAAdsLoader, adsLoadedWith adsLoadedData: IMAAdsLoadedData) {
        guard self.isAdPlaying, loader === self.adsLoader else { return }
        let adsRenderingSettings = IMAAdsRenderingSettings()
        adsRenderingSettings.linkOpenerPresentingController = self
        adsRenderingSettings.disableUi = true
        adsRenderingSettings.uiElements = [0] //1: DISPLAY COUNTDOWN & 0: AD_ATTRIBUTION
        adsRenderingSettings.linkOpenerPresentingController?.navigationController?.delegate = self
        adsRenderingSettings.linkOpenerDelegate = self
        if #available(iOS 13.0, *) {
            adsRenderingSettings.linkOpenerPresentingController?.isModalInPresentation = false
        }

        // Initialize the ads manager.
        let adContext: VideoAds.AdUserContext = adsLoadedData.userContext as! VideoAds.AdUserContext

        if self.appD.pictureInPictureController != nil, self.appD.pictureInPictureController.isPictureInPictureActive {
            self.adsManagerInPip = adsLoadedData.adsManager
            self.adsManagerInPip?.delegate = self
            self.adsManagerInPip?.initialize(with: adsRenderingSettings)
        }
        else {
            self.adsManager = adsLoadedData.adsManager
            self.adsManager?.delegate = self
            self.adsManager?.initialize(with: adsRenderingSettings)
        }
    }

    func adsLoader(_ loader: IMAAdsLoader, failedWith adErrorData: IMAAdLoadingErrorData) {
        guard loader === self.adsLoader else { return }
        self.destroyAdsPlayer()
        self.hideActivityIndicator()
        if !self.pausePlayerInBackgrd { self.playerView.play() }
    }
}

//MARK: - IMAAdsManagerDelegate
extension RaidenPlayerViewController: IMAAdsManagerDelegate {
    func adsManager(_ adsManager: IMAAdsManager, didReceive event: IMAAdEvent) {
        guard adsManager === self.adsManager || adsManager === self.adsManagerInPip else { return }
        switch event.type {
        case IMAAdEventType.LOADED:
            self.startAdsPlayer()
            break

        case IMAAdEventType.ALL_ADS_COMPLETED:
            self.adCompleted()
            break

        case IMAAdEventType.STARTED:
            self.hideActivityIndicator()
            self.viewAbovePlayer.removeFromSuperview()
            self.isAdPlaying = true
            self.updatePipControls(self.isAdPlaying)
            self.hidePlayerControls(true)
            self.playerView.controls?.hideBuffering()
            break

        case IMAAdEventType.COMPLETE:
            break

        case IMAAdEventType.PAUSE:
            break

        case IMAAdEventType.RESUME:
            break

        case IMAAdEventType.AD_BREAK_FETCH_ERROR:
            self.hideActivityIndicator()
            break

        default: break
        }
    }

    func adsManager(_ adsManager: IMAAdsManager, didReceive error: IMAAdError) {
        guard adsManager === self.adsManager || adsManager === self.adsManagerInPip else { return }
        self.destroyAdsPlayer()
        self.hideActivityIndicator()
        if !self.pausePlayerInBackgrd { self.playerView.play() }
    }

    // Pause the content for the SDK to play ads.
    func adsManagerDidRequestContentPause(_ adsManager: IMAAdsManager) {}

    // Resume the content since the SDK is done playing ads (at least for now).
    func adsManagerDidRequestContentResume(_ adsManager: IMAAdsManager) {
        guard adsManager === self.adsManager || adsManager === self.adsManagerInPip else { return }
        self.adsLoader?.contentComplete()
        self.playerView.player?.rate = 1.0 //self.playBackSpeedBeforeAd
        self.playerView.isPlaying = true
        self.playerView.controls?.playPauseButton?.set(active: true)
    }
}

//MARK: - IMALinkOpenerDelegate
extension RaidenPlayerViewController: IMALinkOpenerDelegate{
    func linkOpenerDidOpen(inAppLink linkOpener: NSObject) {
        externalLinkClicked = true
    }
    func linkOpenerWillOpen(inAppLink linkOpener: NSObject) {

    }
    func linkOpenerWillClose(inAppLink linkOpener: NSObject) {

    }
    func linkOpenerDidClose(inAppLink linkOpener: NSObject) {
        adsManager?.resume()
    }
    func linkOpenerWillOpenExternalApplication(_ linkOpener: NSObject) {

    }
}

//MARK: - Mid Roll Ad Logic
extension RaidenPlayerViewController {
    func timeDidChange(player: MuviVideoPlayer, to time: CMTime) {
        guard time.seconds.isFinite else { return }
        if self.isAdPlaying {
            self.hidePlayerControls(true)
            return
        }
        let currentTime:Int = Int(time.seconds.rounded())

        //MARK: Play MidRoll on Forward/Backward Seek in PIP Mode
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                let timeDiff = time.seconds.rounded() - self.seekEndTime.rounded()
                if !self.forwardseek && !self.backwardseek {
                    if timeDiff >= 14 || timeDiff < 0 {
                        self.playerSeekingStop = true
                    }
                }
            }
        }

        self.seekEndTime = time.seconds

        //MARK: Play MidRoll on Forward/Backward Seek
        if self.midRollAd?.count ?? 0 > 0 && self.playerSeekingStop {
            self.playerSeekingStop = false

            if self.seekStartTime < self.seekEndTime {
                //Forward Seek
                let recentAd = self.forwardSeek(startTime: self.seekStartTime, endTime: self.seekEndTime)

                if !recentAd.isEmpty {
                    if recentAd.count > 0 {
                        self.midRollCurrentTime = Array(recentAd.keys)[0]
                        self.currentMidRollAd.removeAll()
                        self.currentMidRollAd = recentAd[Int(self.midRollCurrentTime)] ?? []
                        self.playMidRollAd(midRoll: self.currentMidRollAd)
                    }
                }
            }
            else if self.seekStartTime > self.seekEndTime {
                //Backward Seek
                self.backwardSeek(startTime: self.seekStartTime, endTime: self.seekEndTime)
                self.midRollCurrentTime = currentTime
            }
            else if self.seekStartTime == self.seekEndTime {
                //forward/backward nil
            }
        }

        //MARK: Play MidRoll if seek not happens
        else if !self.isAdPlaying && self.midRollAd != nil && self.midRollCurrentTime < currentTime && !self.playerSeekingStarted {///no ad playing currently
            let getMidRollAd = self.midRollAd?.filter({$0.key == currentTime})

            if getMidRollAd?.count ?? 0 > 0 {
                self.midRollCurrentTime = currentTime
                self.currentMidRollAd.removeAll()
                self.currentMidRollAd = getMidRollAd?[currentTime] ?? []
                self.playMidRollAd(midRoll: self.currentMidRollAd)
            }
        }
    }


    func forwardSeek(startTime: Double = 0.0, endTime: Double = 0.0) -> [Int : [MediaAdRoll]] {
        self.recentLeftAdRollTime.removeAll()
        guard startTime.isFinite, endTime.isFinite, endTime > startTime else { return [:] }
        let midRollTimeList = self.midRollAd?.filter { Double($0.key) > startTime && Double($0.key) <= endTime }.keys.sorted()

        if !(midRollTimeList?.isEmpty ?? false) {
            //play recent left ad
            let recentleftAd = self.midRollAd?.filter({$0.key == midRollTimeList?.last})
            self.forwardseek = true
            self.backwardseek = false
            self.recentLeftAdRollTime.removeAll()
            self.recentLeftAdRollTime = recentleftAd ?? [:]
        }

        return recentLeftAdRollTime
    }

    func backwardSeek(startTime: Double = 0.0, endTime: Double = 0.0) {
        self.backwardseek = true
        self.forwardseek = false
        self.recentLeftAdRollTime.removeAll()
    }


    func playMidRollAd(midRoll: [MediaAdRoll]) {
        guard !midRoll.isEmpty else { return }
        self.hidePlayerControls(true)
        self.playerView.controls?.showBuffering()
        self.isMidRollPlaying = true
        self.playerView.pause()

        let rolltime = midRoll[0].rollTime
        let adContext = VideoAds.AdUserContext(adType: "midroll", rollTime: rolltime)
        self.requestVastTagAd(adtag: midRoll[0].adTag, adcontext: adContext)
        self.currentMidRollAd.remove(at: 0)

        self.midRollAd?.removeValue(forKey: rolltime)?.first
    }

    func isMidRollExist() -> Bool {
        guard self.currentMidRollAd.count > 0 else {
            return false
        }

        self.viewAbovePlayer.frame = self.playerView.bounds
        self.viewAbovePlayer.backgroundColor = .black
        self.playerView.bufferingLoader.color = .gray
        self.viewAbovePlayer.addSubview(playerView.bufferingLoader)
        self.playerView.addSubview(self.viewAbovePlayer)

        return true
    }

    func showActivityIndicator() {
        self.playerView.controls?.showBuffering()
    }

    func hideActivityIndicator() {
        self.playerView.controls?.hideBuffering()
    }
}

/*
 //Ads Delegate
 extension PhoenixDetailsPageViewController: AdsDelegate {
     func adsPlayPause() {
         print("####Ads: pp isPlaying", self.playerViewController.adsManager?.adPlaybackInfo.isPlaying)
         if ((self.playerViewController.adsManager?.adPlaybackInfo.isPlaying) != nil) {
             self.playerViewController.adsManager?.pause()
             VideoAds.shared.isPlaying = false
         } else {
             self.playerViewController.adsManager?.resume()
             VideoAds.shared.isPlaying = true
         }
     }

     func adsMuteUnmute() {
         //0 (muted) to 1 (loudest)
         if self.playerViewController.adsManager?.volume == 1.0 {
             self.playerViewController.adsManager?.volume = 0.0
             VideoAds.shared.isMute = true
         } else {
             self.playerViewController.adsManager?.volume = 1.0
             VideoAds.shared.isMute = false
         }
     }
 }
*/
