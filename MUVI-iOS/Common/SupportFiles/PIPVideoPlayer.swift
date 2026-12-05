//
//  MuviPIPVideoPlayer.swift
//  MUVI-iOS
//
//  Created by Apple on 19/11/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import MuviPlayer
import Alamofire
import Muvi6APISDK


class MuviPIPVideoPlayer: NSObject {
    
    var phoenixDetailsPage: PhoenixDetailsPageViewController?

    var appD = UIApplication.shared.delegate as! AppDelegate
    // For Call Video Log
    var pipLogTimer: Timer!
    
    var startTime       = 0.0
    var endTime         = ""
    var contentTypesID  = ""
    var logID           = ""
    var logTempID       = ""
    var restrictStreamID = ""
    
    private var videoView: UIView!
    private var timer: Timer!
    private var topViewTimer: Timer!

    private var playerView = MuviPlayerView()
    static var shared = MuviPIPVideoPlayer()

    
    static var isVideoProtrait: Bool = true
    var muviPlayerItem: MuviPlayerItem!
    
    private var videoData: MuviPlayerModel?
    private var subtitleIndex: Int!
    private var resolutionIndex: Int!
    private var currentAudio: MuviPlayerMediaTrack?
    private var ppvCode: Int!
    
    var controler = Muvi6ApiController()

    /// This variable will return the frame for PIP
    private var fullFrame: CGRect? {
        
        guard let keyWindow = UIApplication.shared.keyWindow else {
            return nil
        }
        
        var pipWidth = UIDevice.current.userInterfaceIdiom == .pad ? keyWindow.frame.width / 3.25 : (keyWindow.frame.height / 1.75)
        var fullFrame = CGRect.zero
        if UIScreen.main.bounds.width < UIScreen.main.bounds.height{
            pipWidth = (keyWindow.frame.width / 1.75)
            let pipHeight = pipWidth * 9 / 16
            fullFrame = CGRect(x: keyWindow.frame.width -  pipWidth - 8.0, y: keyWindow.frame.height - pipHeight - 8.0, width: pipWidth, height: pipHeight)
        }else{
            let pipHeight = pipWidth * 9 / 16
            fullFrame = CGRect(x: keyWindow.frame.height -  pipWidth - 8.0, y: keyWindow.frame.width - pipHeight - 8.0, width: pipWidth, height: pipHeight)
        }
        
        
        return fullFrame
    }
    
    
    func create(videoData: MuviPlayerModel, in view: UIView, playerState: MuviPlayerState = .play, subtitleIndex: Int = -1, resolutionIndex: Int = 0, audioData: MuviPlayerMediaTrack?, ppvCode: Int = 0, detailsPage: PhoenixDetailsPageViewController? = nil){
        
        if detailsPage != nil {
            self.phoenixDetailsPage = detailsPage
        }
        setupVideoView()
        
        self.videoData = videoData
        let videoURL = (videoData.licenseUrl != "") ? videoData.hls_url : videoData.videoUrl
        let certificateFilePath = Bundle.main.path(forResource: "fairplay", ofType: "cer")!
        self.subtitleIndex = subtitleIndex
        self.resolutionIndex = resolutionIndex
        self.currentAudio = audioData
        self.ppvCode = ppvCode

        if let url = URL.init(string: (videoURL ?? "")) {
            let item = MuviPlayerItem(url: url)
            item.isEncrypted = (videoData.licenseUrl != "")
            item.licenseURL = videoData.licenseUrl ?? ""
            let playedLength = Double(videoData.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression]))!
            let seekTime = CMTimeMake(value: Int64(playedLength), timescale: 1)

            if(seekTime == .zero){
                playerView.set(item: item, playerState: playerState)
            }else{
                playerView.set(item: item, seekTime: seekTime, playerState: playerState)
            }

            muviPlayerItem = item
            
            if playerState == .play{
                playerView.play()
            }else{
                playerView.pause()
            }
        }

        playerView.useMuviPIPPlayerControls = true
        playerView.controls?.playPauseButton?.set(active: (playerState == .play))
        playerView.controls?.forwardButton?.isHidden = true
        playerView.controls?.rewindButton?.isHidden = true
        playerView.playbackDelegate = self

        let recognizer = UIPanGestureRecognizer(target: self, action: #selector(handleDrag(_:)))
        recognizer.maximumNumberOfTouches = 1
        self.videoView.addGestureRecognizer(recognizer)

        if self.videoView.isHidden {
            self.showVideoView()
        }
        
    }
    
    /// This method is used to close the PIP View
    func destroy(){
        // Stop playback before the close animation. This is especially
        // important during logout, when protected content must end immediately.
        playerView.pause()
        playerView.replacePlayer(item: nil, time: nil)
        hideVideoView()
    }
    
    private func showVideoView(completion: ((Bool) -> Void)? = nil) {
        guard let fullFrame = self.fullFrame else {
            return
        }
//        self.appD.isPIPEnabled = true
        self.videoView.isHidden = false
        self.videoView.frame = CGRect(x: 10, y: 10, width: 10, height: 10)
        
        
       // UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
            self.videoView.layer.zPosition = 0.5
        
            self.videoView.bringSubviewToFront(UIApplication.shared.keyWindow!)
            self.videoView.isHidden = false
            self.videoView.layer.borderColor = UIColor.hintcolor().cgColor
            self.videoView.frame = fullFrame
            self.playerView.frame = self.videoView.bounds
       // }, completion: completion)
    }
    
    /// This method will set up the video view for PIP
    private func setupVideoView() {
        guard let keyWindow = UIApplication.shared.keyWindow else {
            return
        }
        
        let videoView = UIView()
        videoView.backgroundColor = .black
        videoView.layer.borderColor = UIColor.textColor().cgColor
        videoView.layer.borderWidth = 1.0
        videoView.layer.cornerRadius = 0.0
        videoView.layer.shadowColor = UIColor.textColor().cgColor
        videoView.layer.shadowOpacity = 0
        videoView.layer.shadowOffset = .zero
        videoView.layer.shadowRadius = 0
        videoView.layer.zPosition = 0.5
        videoView.isHidden = true
        self.videoView = videoView
        self.videoView.addSubview(self.playerView)
        keyWindow.addSubview(self.videoView)
        
        self.topViewTimer = Timer.scheduledTimer(timeInterval: 0.0, target: self, selector: #selector(self.bringtoTopView), userInfo: nil, repeats: true)
    }
    
    @objc func maximizePlayer(){
        self.hideVideoView()
    }
    
    
    @objc func bringtoTopView(){
        if !self.videoView.isDescendant(of: (topMostController()!.view)){
            topMostController()!.view.addSubview(self.videoView)
        }
        else{
            UIApplication.shared.keyWindow?.bringSubviewToFront(self.videoView)
        }
        
        self.videoView.isHidden = false
    }
    
    func topMostController() -> UIViewController? {
        guard let window = UIApplication.shared.keyWindow, let rootViewController = window.rootViewController else {
            return nil
        }
        
        var topController = rootViewController
        
        while let newTopController = topController.presentedViewController {
            topController = newTopController
        }
        
        return topController
    }
    
    private func hideVideoView() {
    
        self.topViewTimer?.invalidate()
        self.timer?.invalidate()
        pipLogTimer?.invalidate()
        pipLogTimer = nil
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
            DispatchQueue.main.async {
                self.videoView?.frame = CGRect(x: 0, y: 0, width: 0, height: 0)
            }
            
        }, completion: { (_) in
            self.topViewTimer = nil
            self.timer = nil
            self.pipLogTimer = nil
//            self.videoView = nil
            self.videoView?.isHidden = true
            if self.videoView != nil{
            self.playerView.replacePlayer(item: nil, time: nil)
            
            self.playerView.controls?.playPauseButton?.alpha = 0
            self.playerView.controls?.forwardButton?.alpha = 0
            self.playerView.controls?.rewindButton?.alpha = 0
            self.playerView.controls?.fullscreenButtonPIP?.alpha = 0
            self.playerView.controls?.backButton?.alpha = 0
            }
            self.videoView?.removeFromSuperview()
        })
    }
    
    @objc func handleDrag(_ sender: UIPanGestureRecognizer) {
        
        let screenBounds = UIScreen.main.bounds
        
        let translation = sender.translation(in: videoView)
        videoView.center = CGPoint(x: videoView.center.x + translation.x, y: videoView.center.y + translation.y)
        sender.setTranslation(CGPoint(x: 0, y: 0), in: videoView)
        
        if sender.state == .ended {
            var finalPoint = CGPoint(x: 0, y: 0)
            
            finalPoint.x = max(8 + videoView.frame.size.width, min(videoView.frame.maxX, screenBounds.size.width - 8.0))
            finalPoint.y = max(66 + videoView.frame.size.height ,min(videoView.frame.maxY, screenBounds.size.height - 8.0))
            
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                self.videoView.frame.origin = CGPoint(x: finalPoint.x - self.videoView.frame.size.width, y: finalPoint.y - self.videoView.frame.size.height)
            })
        }
    }
    
    func callPIPVideoLogs(status: String = "half_play", isStreamClosed: String = "0") {
        
        var playedLength = 0.0
        if status != "start" {
            playedLength = (self.playerView.player.currentTime().seconds - self.startTime)
        }
        playedLength = abs(playedLength)
        print("1##playedLength ::: PIP \(playedLength) status: \(status)")
        self.startTime = playerView.player.currentTime().seconds
        
        var resumeTime: String = "\(playerView.player.currentTime().seconds)"
        if status == "complete"{
         //   playedLength = 0.0
            resumeTime = "0"
        }
        //==============
        ApiGateway.shared.callMediaLog(contentUuid: videoData?.contentUniqID ?? "", seasonUUID: videoData?.seasonID ?? "", playedLength: String(playedLength), contentType: "1", mediaType: "1", resumeTime: resumeTime, watchStatus: status, contentParentUuid: "", isPlaylist: 0, mediaDuration: 0.0, timeStamp: self.appD.timeStamp, customData: MediaLogCustomData())
        if status == "complete"{
            self.appD.timeStamp = ""
        }
    }
    
    @objc func updatePIPVideoLog() {
        self.callPIPVideoLogs(status: "half_play")
    }
}



extension MuviPIPVideoPlayer: UIGestureRecognizerDelegate{
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}

public enum MuviPIPPlayerState{
    case play, pause
}

extension MuviPIPVideoPlayer: MuviPlayerPlaybackDelegate {
    func gearButtonAction(item: MuviPlayer.MuviPlayerItem?, player: MuviPlayer.MuviVideoPlayer) {
        
    }
    
    func muviplayerAuthentication(code: Int, message: String) {
        
    }
    
    func playbackItemReady(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        let nowDouble = Date().timeIntervalSince1970
        let timeStamp =  Int64(nowDouble*1000)
        self.appD.timeStamp = "\(timeStamp)"
        if player.currentTime().seconds == 0.0 {
            print("playbackItemReady start")
            self.pipLogTimer?.invalidate()
            self.pipLogTimer = nil
            self.callPIPVideoLogs(status: "start")
            self.callPIPVideoLogs(status: "start")
            self.pipLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updatePIPVideoLog), userInfo: nil, repeats: true)
        } else {
            print("playbackItemReady half_play \(player.currentTime().seconds)")

            self.startTime = player.currentTime().seconds
            
//            self.startTime = playerView.player.currentTime().seconds
            self.callPIPVideoLogs(status: "half_play")
            
            pipLogTimer?.invalidate()
            pipLogTimer = nil
            pipLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updatePIPVideoLog), userInfo: nil, repeats: true)
        }
        
        if self.currentAudio != nil{
            currentAudio?.isSelected = true
            guard let allTracks = item?.audioTracks else { return }
            for tracks in allTracks{
                if tracks.language == currentAudio?.language{
                    item?.setMediaTrack(track: tracks)
                }
            }
        }
    }
    
    func backButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.callPIPVideoLogs(status: "half_play", isStreamClosed: "1")
//        pipLogTimer.invalidate()
        
        player.replaceCurrentItem(with: nil)
        hideVideoView()
    }
    
    func playbackDidEnd(player: MuviVideoPlayer, notification: Notification) {
        self.callPIPVideoLogs(status: "complete")
//        pipLogTimer.invalidate()
        
        player.replaceCurrentItem(with: nil)
        hideVideoView()
    }

    func fullscreenPIPAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        
        let playedLength = item?.currentTime().seconds
        self.videoData?.played_length = String(describing: playedLength)
        player.replaceCurrentItem(with: nil)
        hideVideoView()
        
        if MuviTemplate.shared.activeTemplate == .Phoenix{
            let playerViewController = PhoenixPlayerViewController.shared
            playerViewController.muviPlayerData = self.videoData
            playerViewController.playerState = (player.isPlaying) ? .play : .pause
            playerViewController.isComingFromPIP = true
            playerViewController.selectedSubtitleIndex = self.subtitleIndex
            playerViewController.selectedResolutionIndex = self.resolutionIndex
            playerViewController.currentAudioTrack = self.currentAudio
            playerViewController.modalPresentationStyle = .fullScreen
            DispatchQueue.main.async {
                guard MuviTemplate.shared.activeTemplate != .Phoenix, self.phoenixDetailsPage == nil else {
                    self.phoenixDetailsPage?.playerViewController = playerViewController
                    if let tabBarVC: PhoenixTabbarViewController = self.topMostController() as? PhoenixTabbarViewController,
                       let homeNavController = tabBarVC.viewControllers?[0] as? UINavigationController,
                       let homeVC = homeNavController.viewControllers.first as? PhoenixHomeViewController {
                        homeVC.gotoDetailsPage(destination: self.phoenixDetailsPage!)
                    }
                    return
                }
            }
        }else{
            let playerViewController = MuviPlayerViewController.shared
            playerViewController.muviPlayerData = self.videoData
            playerViewController.playerState = (player.isPlaying) ? .play : .pause
            playerViewController.isComingFromPIP = true
            playerViewController.selectedSubtitleIndex = self.subtitleIndex
            playerViewController.selectedResolutionIndex = self.resolutionIndex
            playerViewController.currentAudioTrack = self.currentAudio
            playerViewController.modalPresentationStyle = .fullScreen
            self.topMostController()?.present(playerViewController, animated: true) {
                playerViewController.initializePlayer()
            }
        }
    }
}
