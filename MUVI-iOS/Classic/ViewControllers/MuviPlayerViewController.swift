//
//  MuviPlayerViewController.swift
//  MUVI-iOS
//
//  Created by Apple on 03/03/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit
import MuviPlayer
import MediaPlayer
import Alamofire
import Muvi6APISDK
import AVKit

class MuviPlayerViewController: UIViewController, AVRoutePickerViewDelegate {

    var phoenixDetailsPage: PhoenixDetailsPageViewController?
    
    static let shared = MuviPlayerViewController(nibName: "MuviPlayerViewController", bundle: nil)

    @IBOutlet weak var contentNameLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var storyLabel: ExpandableLabel!


    @IBOutlet weak var scrollViewTopConstraint: NSLayoutConstraint!
    var appD = UIApplication.shared.delegate as! AppDelegate
    var objectC = Controller()
    
    var prevMedia       = MediaQueueModel()
    var nextMedia       = MediaQueueModel()
    var currentMedia    = MediaQueueModel()
    
    var autoPlayView    : AutoPlayView!
    var muviPlayerData  : MuviPlayerModel?
    var autoPlayContent : AutoPlayData?
    
    @IBOutlet weak var playerViewContainerHeight: NSLayoutConstraint!
    @IBOutlet weak var playerViewContainer: UIView!
    var playerView = MuviPlayerView()
    
    /// Stores the selected index of resolution list
    var selectedResolutionIndex: Int = 0
    var currentAudioTrack: MuviPlayerMediaTrack?
    
    /// Store selected index of subtitle list, -1 for Off
    var selectedSubtitleIndex: Int = 0
    
    var initialPlayerHeight: CGFloat = UIScreen.main.bounds.height
    let scrnProtraitHeightConst: CGFloat = UIScreen.main.bounds.height
    let scrnProtraitWidthConst: CGFloat = UIScreen.main.bounds.width
    var isVideoVertical: Bool = false
    var isFullScreen: Bool = false
    var isComingFromPIP = false
    
    // Video log
    var isPlayerSeeking: Bool = false
    var callLogTimer: Timer!
    
    var startTime       = 0.0
    var endTime         = ""
    var contentTypesID  = ""
    var logID           = ""
    var logTempID       = ""
    var restrictStreamID = ""
    
    var isComingFromOffline = false
    var playerState: MuviPlayerState = .play
    var pollingView = PollingCardInfoView()
    var questionArray:[PollInfoModel] = [PollInfoModel]()
    var pollInfoArray: PollInfoModel?
    var pollingType = "3"
    var pollingId = ""
    var optionId = ""
    var pollingExterlinkSelected = false
    var isAuthorized = 0
    var pollingViewWidth : CGFloat = 200
    var pollingViewHeight : CGFloat = 200
    var isCloseTapped = false
    var externalLinkClicked = false
    
    var controler = Muvi6ApiController()
    
    var playFromPIP:Bool!
    var activityIndicator : NVActivityIndicatorView!
    var playerSubView: MuviVideoPlayer?
    var playerSubItem: MuviPlayerItem?
    var fullscreensState = false
    var shouldPIPStop = false
    var playerVideoPlayed = Bool()
    var playerVideoBack = Bool()
    var playerStatus = ""
    var pipplayerstopped = Bool()
    var maximize_Player = false
    var playerActive = true

    /// Gesture control : Player
    fileprivate var isVolumeControl : Bool = false
    
    fileprivate var sliderSeekTimeValue : TimeInterval = .nan
    var code: Int = 0

    open lazy var volumeSlider : UISlider = {
        var slider = UISlider()
        let volumeView = MPVolumeView()
        if let view = volumeView.subviews.first as? UISlider {
            slider = view
        }
        return slider
    }()
    
    func initialPlayerSetup() {
        
        let videoURL = ((muviPlayerData?.licenseUrl != "") ? muviPlayerData?.hls_url : muviPlayerData?.videoUrl)
        let certificateFilePath = Bundle.main.path(forResource: "fairplay", ofType: "cer")!
        
        var finalVideoURL: URL!
        if isComingFromOffline{
            finalVideoURL = MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(videoURL ?? "")//URL(fileURLWithPath: videoURL ?? "")
        }else{
            finalVideoURL = URL.init(string: (videoURL ?? ""))
        }
        
//        finalVideoURL = URL(string: "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")
        
        if let url =  finalVideoURL{
            let item = MuviPlayerItem(url: url)
            item.isEncrypted = (muviPlayerData?.licenseUrl != "")
            item.licenseURL = muviPlayerData?.licenseUrl ?? ""
//            item.certificateURL = URL(fileURLWithPath: certificateFilePath)

//            let playedLength = Double(muviPlayerData?.played_length ?? "0.0") ?? 0.0
            let playedLength = Double(self.muviPlayerData!.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
            
            let seekTime = CMTimeMake(value: Int64(playedLength), timescale: 1)
            print("2#....\(seekTime)")

            if(seekTime == .zero){
                playerView.set(item: item, playerState: playerState)
            }
            else{
                playerView.set(item: item, seekTime: seekTime, playerState: playerState)
            }
        }
        playerView.controls?.playPauseButton?.set(active: true)
        playerView.controls?.pipButton?.isHidden = true
        playerView.controls?.fullscreenButton?.isHidden = false
        playerView.controls?.resolutionButton?.isHidden = (muviPlayerData?.licenseUrl != "" && (muviPlayerData?.videoResolution?.count == 0))
        playerView.controls?.subtitleButton?.isHidden = ((muviPlayerData?.subtitleData?.count) == 0)

        playerView.controls?.multipleAudioButton?.isHidden = true
        
        playerView.controls?.forwardButton?.isHidden = (muviPlayerData?.contentTypesID == "2")
        playerView.controls?.rewindButton?.isHidden = (muviPlayerData?.contentTypesID == "2")
        playerView.controls?.seekbarSlider?.tintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.minimumTrackTintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.maximumTrackTintColor = UIColor.gray
        playerView.controls?.sliderThumbTintColor = UIColor.buttonColor()
//        playerView.controls?.seekbarSlider?.thumbTintColor = UIColor.buttonColor()
//        playerView.controls?.seekbarSlider?.setThumbImage(makeCircleWith(), for: .normal)
//        playerView.controls?.seekbarSlider?.setThumbImage(makeCircleWith(), for: .highlighted)
        
        playerView.playbackDelegate = self
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        MuviPIPVideoPlayer.isVideoProtrait = true
        playerView.frame = self.playerViewContainer.bounds
        playerView.backgroundColor = .black
        playerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        playerViewContainer.addSubview(playerView)
        playerViewContainer.backgroundColor = .black
        self.autoPlayView = AutoPlayView(frame: .zero)
        self.autoPlayView.isHidden = true
        self.autoPlayView.delegate = self
        self.autoPlayView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.view.addSubview(self.autoPlayView)
        
        playerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        playerView.subtitleFontColor = UIColor.white
        playerView.subtitleBackgroundColor = UIColor.subtitleBackgroundColor()
      
        playerView.useMuviPlayerControls = true

        self.initialPlayerSetup()
        
        setupPlayerView()

        /// Accessibility Tags for MuviPlayer SDK Components /////
        playerView.controls?.playPauseButton?.accessibilityIdentifier = "play"
        playerView.controls?.seekbarSlider?.accessibilityIdentifier = "progress_bar"
        playerView.controls?.fullscreenButton?.accessibilityIdentifier = "max_min"
        playerView.controls?.subtitleButton?.accessibilityIdentifier = "subtitle_button"
        playerView.controls?.resolutionButton?.accessibilityIdentifier = "resolution"
        playerView.controls?.airplayButton?.accessibilityIdentifier = "airplay"
        playerView.controls?.currentTimeLabel?.accessibilityIdentifier = "current_time"
        playerView.controls?.totalTimeLabel?.accessibilityIdentifier = "total_time"
        playerView.controls?.backButton?.accessibilityIdentifier = "back"
        playerView.waterMarkLabel.accessibilityIdentifier = "watermark"
        ///////////
        
        contentNameLabel.accessibilityIdentifier = "content_title"
        durationLabel.accessibilityIdentifier = "video_duration"
        
        contentNameLabel.textColor = UIColor.textColor()
        durationLabel.textColor = UIColor.descriptionTextColor()
        storyLabel.textColor = UIColor.descriptionTextColor()
        
        contentNameLabel.font = UIFont.headerlable().withSize(18)
        durationLabel.font = UIFont.normalText().withSize(14)
        storyLabel.font = UIFont.normalText().withSize(14)
        self.view.backgroundColor = UIColor.placeHolderColor()

        pollingView = PollingCardInfoView.instanceFromNib() as! PollingCardInfoView
        pollingView.tableView.delegate = self
        pollingView.tableView.dataSource = self
        pollingView.isHidden = true
        pollingView.tableView.register(UINib(nibName:"VideoCardCell",bundle:nil), forCellReuseIdentifier: "VideoCardCell")
        pollingView.tableView.register(UINib(nibName:"CardExternalLinkCell",bundle:nil), forCellReuseIdentifier: "CardExternalLinkCell")
        pollingView.dissmissButton.addTarget(self, action: #selector(dismisssCardView), for: .touchUpInside)
        pollingView.autoresizingMask = [.flexibleLeftMargin, .flexibleBottomMargin, .flexibleTopMargin]
        
        self.view.addSubview(pollingView)

        setupPictureInPicture()

        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        var activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        
        NotificationCenter.default.addObserver(self, selector: #selector(callPlayer), name: .playerIsReady, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption), name: AVAudioSession.interruptionNotification, object: nil)
        // NotificationCenter.default.addObserver(self, selector: #selector(brightnessDidChange), name: UIScreen.brightnessDidChangeNotification, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(playPausePlayer), name:Notification.Name(rawValue: "playPausePlayer"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pausePlayer), name:Notification.Name(rawValue: "pausePlayer"), object: nil)
        
         NotificationCenter.default.addObserver(self, selector: #selector(airplayConnectionChanged), name:AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance())
        
        // Notification for Airplay status change
        NotificationCenter.default.addObserver(self, selector: #selector(airplayConnectionChanged), name:AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance())
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateScreenOrientation), name: UIDevice.orientationDidChangeNotification, object: nil)

    }
    
    func setupMuviPlayerViewDidLoad() {
        
        AudioPlayerManager.shared.stop()
        self.appD.restrictRotation = .portrait
        playerView.frame = self.playerViewContainer.bounds

        playerView.playbackDelegate = self

        playerView.controls?.playPauseButton?.set(active: true)
        playerView.controls?.pipButton?.isHidden = true
        playerView.controls?.fullscreenButton?.isHidden = false
        playerView.controls?.resolutionButton?.isHidden = (muviPlayerData?.licenseUrl != "" && (muviPlayerData?.videoResolution?.count == 0))
        playerView.controls?.subtitleButton?.isHidden = true //((muviPlayerData?.subtitleData?.count) == 0)

        playerView.controls?.multipleAudioButton?.isHidden = true
        
        playerView.controls?.forwardButton?.isHidden = (muviPlayerData?.contentTypesID == "2")
        playerView.controls?.rewindButton?.isHidden = (muviPlayerData?.contentTypesID == "2")
        playerView.controls?.seekbarSlider?.tintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.minimumTrackTintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.maximumTrackTintColor = UIColor.gray
        playerView.controls?.sliderThumbTintColor = UIColor.buttonColor()
        
        setupPlayerView()
        
        if (playerView.player.currentTime().seconds != 0.0) {
            print("3#....\(playerView.player.currentTime().seconds)")
            self.startTime = playerView.player.currentTime().seconds
            callLogTimer?.invalidate()
            callLogTimer = nil
//            self.callVideoLogs(status: "halfplay")
            callLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
        }
        
        playerView.controls?.pollingCardButton.isHidden = true
        if !self.isComingFromOffline{
            
            if self.muviPlayerData?.hasVideoCard == 1{
                PollingCardInfo.shared.pollingCardData?.removeAll()
                self.cardInfo()
            }
        }
        
        appD.selectedContentDetails = muviPlayerData
        appD.deviceBrightness = UIScreen.main.brightness
    }
    
    func initialSetup(isFromPIP: Bool = false) {
        
        playerViewContainerHeight.constant = scrnProtraitHeightConst * 0.35
        
        if !isFromPIP {
            playerState = .play
            // self.appD.playerState = self.playerState
        }
        
        var videoURL = ((muviPlayerData?.licenseUrl != "") ? muviPlayerData?.hls_url : muviPlayerData?.videoUrl)
        videoURL = videoURL?.trimmingCharacters(in: .whitespacesAndNewlines)
        
        var finalVideoURL: URL!
        
        if isComingFromOffline{
            finalVideoURL = MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(videoURL ?? "")//URL(fileURLWithPath: videoURL ?? "")
        }else{
            finalVideoURL = URL.init(string: (videoURL ?? ""))
        }
        
//        finalVideoURL = URL(string: "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")
        
        if let url =  finalVideoURL{
            let item = MuviPlayerItem(url: url)
            item.isEncrypted = (muviPlayerData?.licenseUrl != "")
            item.licenseURL = muviPlayerData?.licenseUrl ?? ""

            var playedLength = Double(self.muviPlayerData!.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
            
            if self.muviPlayerData?.duration?.toSeconds() == floor(playedLength) {
                playedLength = 0.0
            }
            
            let seekTime = CMTimeMake(value: Int64(playedLength), timescale: 1)
            print("2#....\(seekTime)")

            if UserDefaults.standard.string(forKey: "resume_watch_last_seen_status") == "1"
                && self.playerStatus == "complete"{
                let totalVideoLength = (self.muviPlayerData?.duration)?.secondFromString ?? 0
                let videolengthFromLastTenSec = totalVideoLength - 10
                
                isPlayerSeeking = true
                let seekTime = CMTimeMake(value: Int64(videolengthFromLastTenSec), timescale: 1)
                playerView.set(item: item, seekTime: seekTime, playerState: playerState)
                
            } else if((seekTime == .zero) || UserDefaults.standard.string(forKey: "resume_watch_status") == "0") && !isComingFromPIP {
                DispatchQueue.main.async {
                    self.playerView.set(item: item, playerState: self.playerState)
                }
            }
            else{
                DispatchQueue.main.async {
                    self.isPlayerSeeking = true
                    self.playerView.set(item: item, seekTime: seekTime, playerState: self.playerState)
                }
            }
        }
        shouldPIPStop = false
        if !isFromPIP {
            reInitializePlayerVariables()
        }
        
    }
    
//    @objc func brightnessDidChange() {
//        appD.deviceBrightness = UIScreen.main.brightness
//    }
    
    @objc func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
            let interruptionTypeRawValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
            let interruptionType = AVAudioSession.InterruptionType(rawValue: interruptionTypeRawValue) else {
            return
        }

        switch interruptionType {
        case .began:
            if playerView.isPlaying {
                playerView.pause()
                print("paused>>>>>>")
                self.appD.isPlayerPausedDueToInterruption = true
                
            }
            
        case .ended:
            print("ended>>>>>>>>")
        default:
            print("UNKNOWN")
        }
    }
    
    @objc func callPlayer(notification: Notification) {
        print("player triggered")
        activityIndicator.stopAnimating()
        
        let transition: CATransition = CATransition()
        transition.duration = 0.5
        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        transition.type = CATransitionType.reveal
        transition.subtype = CATransitionSubtype.fromRight
        self.view.window?.layer.add(transition, forKey: nil)
        self.dismiss(animated: false, completion: nil)
    }
    
    override func viewDidLayoutSubviews() {
        playerView.frame = playerViewContainer.bounds
        self.autoPlayView.frame = playerView.bounds
        
        if !isComingFromOffline{
            /*if (isVideoVertical && isFullScreen) {
                
                if isCloseTapped  {
                    pollingView.frame = CGRect(x: self.pollingViewWidth, y: 0, width: (pollingView.bounds.size.width * 0.4) , height: (self.playerViewContainer.frame.height - 80))
                } else {
                    self.pollingView.frame = CGRect(x: self.view.bounds.size.width - (self.pollingViewWidth * 0.4), y: 0, width: (self.pollingViewWidth * 0.4), height: (self.playerViewContainer.frame.height - 80))
                    
                }
                
            } else if (isVideoVertical && !isCloseTapped) {
                self.pollingView.frame = CGRect(x: 0, y: 10, width: 160, height: 200)
            }else if (!isVideoVertical){
                if isCloseTapped  {
                    self.pollingView.frame = CGRect(x: 0, y: 10, width: 160, height: 200)
                } else {
                    self.pollingView.frame = CGRect(x: 0, y: 10, width: 160, height: 200)
                    
                }
            }*/
            
        }
    }
    
    private func makeCircleWith(size: CGSize = CGSize(width: 10, height: 10), backgroundColor: UIColor = UIColor.buttonColor()) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(backgroundColor.cgColor)
        context?.setStrokeColor(UIColor.clear.cgColor)
        let bounds = CGRect(origin: .zero, size: size)
        context?.addEllipse(in: bounds)
        context?.drawPath(using: .fill)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
    
    
    @objc func playPausePlayer(){
        if appD.pipPlayerIsPaused || appD.pipPlayerIsPlay {
            playerView.stopBuffering()
            
            if appD.pipPlayerIsPlay {
                playerState = .play
            }
            else {
                playerState = .pause
            }
        }
        
        if !playerActive {
            if playerState == .play{
                playerView.play()
            }
            else{
                playerView.pause()
            }
        }
        playerActive = true
        
    }
    
    @objc func pausePlayer(){
        playerActive = false
        if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            playerState = playerView.isPlaying ? .play : .pause
            playerView.pause()
        }
    }
    
    
    // airplay connection check
    @objc func airplayConnectionChanged() {
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        for output in currentRoute.outputs {
            print("Output Types\(output.portType)")
            if output.portType == AVAudioSession.Port.airPlay {
                print("Airplay Device connected with name: \(output.portName)")
                self.appD.airplayConnected = true
                DispatchQueue.main.async {
                    self.playerView.controls?.subtitleButton?.isHidden = true
                    self.playerView.removeSubtitles()
                }
                
            } else {
                self.appD.airplayConnected = false
                 
                DispatchQueue.main.async {
                    self.playerView.controls?.subtitleButton?.isHidden = false
                    
                    if let _ = self.muviPlayerData?.subtitleData {
                        if (self.muviPlayerData?.subtitleData!.count)! > 0{
                            if self.selectedSubtitleIndex != 0 {
                                
                                if let subtitleUrlString = self.muviPlayerData?.subtitleData?[self.selectedSubtitleIndex].subtitleUrl,
                                    let subtitleUrl = URL(string: subtitleUrlString) {
                                    self.playerView.addSubtitles(fileFromRemote: subtitleUrl)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    override var prefersHomeIndicatorAutoHidden: Bool {
        return true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        appD.stopPIP = false
        setupMuviPlayerViewDidLoad()
        
        if isComingFromOffline {
            //initialSetup()
        }
         
        if self.playerState == .play {
            playerView.play()
        }
        else if self.playerState == .pause {
            playerView.pause()
        }
        
        if pipplayerstopped {
            UIScreen.main.brightness = self.appD.playerBrightness
        }
        
        if externalLinkClicked{
            externalLinkClicked = false
            if playerState == .play{
                playerView.play()
            }else{
                playerView.pause()
            }
            playerViewContainerHeight.constant = initialPlayerHeight
        }

//        else if playFromPIP != nil {
//            playerView.play()
//        }
        
        playerActive = true
    }
    override func viewDidAppear(_ animated: Bool) {
//        UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
//        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        if let topVC = self.appD.topViewControllerWithRootViewController(self),
           !topVC.isKind(of: MuviPlayerViewController.self) {
            self.playerView.pause()
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var shouldAutorotate: Bool{
        if !isVideoVertical{
            return true
        }
        return false
        
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        print("Video Size: \(size)")
        self.dismisssCardView()
        if !isVideoVertical{
            if UIDevice.current.orientation.isLandscape && isFullScreen {
                self.playerViewContainerHeight.constant = size.height
                
            } else{
                self.playerViewContainerHeight.constant = initialPlayerHeight
                self.view.backgroundColor = UIColor.placeHolderColor()
            }
            print("PlayerView Frame: \(self.playerView.frame)")
            self.view.layoutIfNeeded()
        }
    }

    @objc func updateScreenOrientation(){
        if !isVideoVertical{
            
            switch UIApplication.shared.statusBarOrientation {
            case .landscapeRight:
                print("Landscape Right")
                isFullScreen = true
                break;
            case .unknown:
                print("Unknown")
                break;
            case .portrait:
                print("Portrait")
                isFullScreen = false
                break;
            case .portraitUpsideDown:
                print("Portrait UpsideDown")
                isFullScreen = false
                break;
            case .landscapeLeft:
                print("Landscape Left")
                isFullScreen = true
                break;
            @unknown default:
                print("Default")
                isFullScreen = false
                break;
            }
            
             self.playerView.controls?.fullscreenButton?.set(active: isFullScreen)
        }
    }
    
    func setupPlayerView() {
        playerView.controls?.multipleAudioButton?.isHidden = true
        playerView.controls?.subtitleButton?.isHidden = !((muviPlayerData?.subtitleData?.count ?? 0) > 1 )
        playerView.controls?.resolutionButton?.isHidden = true
        playerView.controls?.multipleAudioButton?.activeImage = UIImage(named: "player_headphone")
        //        playerView.controls?.forwardButton?.isHidden = true
        //        playerView.controls?.rewindButton?.isHidden = true
        
        ///Subtitle
        var subtitleOffExist = false
        muviPlayerData?.subtitleData?.map({ SubtitleInfoModel in
            if SubtitleInfoModel.languageType == "Off" {
                subtitleOffExist = true
            }
        })
        
        if !subtitleOffExist {
            muviPlayerData?.subtitleData?.insert(SubtitleInfoModel(languageCode: "", subtitleUrl: "", languageType: "Off", subtitleName: ""), at: 0)
        }
        
        /// Watermark
        if UserDefaults.standard.string(forKey: "water_mark_status") == "1" {
            self.muviPlayerData?.waterMark = WaterMarkModel(status: appD.muviPlayerWaterMark.waterMark?.status ?? 0, email: appD.muviPlayerWaterMark.waterMark?.email ?? 0, ip: appD.muviPlayerWaterMark.waterMark?.ip ?? 0, date: appD.muviPlayerWaterMark.waterMark?.date ?? 0, phoneNumber: appD.muviPlayerWaterMark.waterMark?.phoneNumber ?? 0)
            
            //self.muviPlayerData?.waterMark = WaterMarkModel(status: 1, email: 1, ip: 1, date: 1)
        }
        
        // Set Watermark
        //self.muviPlayerData?.waterMark = WaterMarkModel(status: 1, email: 1, ip: 1, date: 1)
        if muviPlayerData?.waterMark?.status == 1{
            var waterMarkText = ""
            
            if muviPlayerData?.waterMark?.email == 1{
                waterMarkText += (UserDefaults.standard.string(forKey: "registeredemail") ?? "")
            }
            if muviPlayerData?.waterMark?.ip == 1{
                if waterMarkText == ""{
                    waterMarkText += (UserDefaults.standard.string(forKey: "ip") ?? "")
                }
                else{
                    waterMarkText += "\n" + (UserDefaults.standard.string(forKey: "ip") ?? "")
                }
            }
            if muviPlayerData?.waterMark?.date == 1{
                let currentDate = Date()
                let formatter = DateFormatter()
                formatter.dateFormat = "dd.MM.yyyy"
                let resultDate = formatter.string(from: currentDate)
                if waterMarkText == ""{
                    waterMarkText += resultDate
                }
                else{
                    waterMarkText += "\n" + resultDate
                }
            }
            
            let watermarkData = MuviWaterMark(text: waterMarkText, postion: .dynamic)
            watermarkData.watermarkFont = UIFont.lblNormal().withSize(12)
            watermarkData.watermarkTextColor = .gray
            playerView.setWatermark(watermarkData: watermarkData)
        }
        
        // Handle AutoPlay
        if UserDefaults.standard.bool(forKey: "is_autoplay_enabled") && !isComingFromOffline{
            self.getMediaQueue(stream_uniq_id: (self.muviPlayerData?.streamUniqID ?? ""))
        }else{
            self.playerView.controls?.rewindButton?.isEnabled = false
            self.playerView.controls?.forwardButton?.isEnabled = false
        }
        
        if playerState == .play{
            self.playerView.play()
        }else{
            self.playerView.pause()
        }
    }
    
    func getMediaQueue(stream_uniq_id: String){
        
        self.objectC.getmediaqueueWebService(["authToken": self.appD.authToken,"stream_uniq_id": stream_uniq_id, "lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getmediaqueue") { (succeeded: Bool, msg: String, prevMedia: MediaQueueModel, nextMedia: MediaQueueModel)  -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                if(!succeeded){
                    self.playerView.controls?.rewindButton?.isEnabled = false
                    self.playerView.controls?.forwardButton?.isEnabled = false
                }else{
                
                    if prevMedia.stream_uniq_id != ""{
                        self.prevMedia = prevMedia
                        self.isContentAuthorized(muvi_uniq_id: prevMedia.content_uniq_id, muvi_stream_uniq_id: prevMedia.stream_uniq_id, isPrev: true)
                        self.playerView.controls?.rewindButton?.isEnabled = true
                    }
                    else{
                        self.playerView.controls?.rewindButton?.isEnabled = false
                        self.prevMedia = MediaQueueModel()
                    }
                    
                    if nextMedia.stream_uniq_id != ""{
                        self.nextMedia = nextMedia
                        self.isContentAuthorized(muvi_uniq_id: nextMedia.content_uniq_id, muvi_stream_uniq_id: nextMedia.stream_uniq_id, isPrev: false)
                        self.playerView.controls?.forwardButton?.isEnabled = true
                    }
                    else{
                        self.playerView.controls?.forwardButton?.isEnabled = false
                        self.nextMedia = MediaQueueModel()
                    }
                }
            })
        }
    }
    
    func isContentAuthorized(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        
        let purchaseType = (muviPlayerData?.contentTypesID == "3") ? "episode" : "show"
        
        var user_id = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
        }
        else{
            if let c = UserDefaults.standard.object(forKey: "id"){
                user_id = c as! String
            }
            else{
                return
            }
        }
        //=========

        ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: "") { (output, error) in
            if let output = output {
                self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                if self.isAuthorized == 1{
                    
                    if isPrev{
                        self.prevMedia.isPurchased = true
                        // self.prevMedia.purchaseCode = data.code!
                    }
                    else{
                        self.nextMedia.isPurchased = true
                        // self.nextMedia.purchaseCode = data.code!
                    }
                    self.getVideoDetailsAutoPlay(muvi_uniq_id: muvi_uniq_id, muvi_stream_uniq_id: muvi_stream_uniq_id, isPrev: isPrev)
                }
                
                if isPrev{
                    // self.prevMedia.purchaseMessage = purchaseMessage
                }
                else{
                    // self.nextMedia.purchaseMessage = purchaseMessage
                }
            } else {
                if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                {
                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    
                }else{
                    self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
            }
        }
//        let contentAuthorizationInput = ContentAuthorizationInput(userUuid: user_id, contentUuid: "", languageCode: self.appD.lang, countryCode: "IN", outputString: DataModel.ContentAuthorization)
//        let token = UserDefaults.standard.string(forKey:"jwtToken")!
//        ApiGateway.shared.getIsContentAuthorizedDataTask(contentAuthorizationInput, token: token) { (result ) in
//            DispatchQueue.main.async {
//                switch result {
//                case .success(let output, let response):
//                    print("success :: \(output)")
//
//                    self.isAuthorized = output.data?.isContentAuthorized?.authorized ?? false
//                    if self.isAuthorized == true{
//
//                        if isPrev{
//                            self.prevMedia.isPurchased = true
//                            // self.prevMedia.purchaseCode = data.code!
//                        }
//                        else{
//                            self.nextMedia.isPurchased = true
//                            // self.nextMedia.purchaseCode = data.code!
//                        }
//                        self.getVideoDetailsAutoPlay(muvi_uniq_id: muvi_uniq_id, muvi_stream_uniq_id: muvi_stream_uniq_id, isPrev: isPrev)
//                    }
//
//                    if isPrev{
//                        // self.prevMedia.purchaseMessage = purchaseMessage
//                    }
//                    else{
//                        // self.nextMedia.purchaseMessage = purchaseMessage
//                    }
//
//                //postCompleted(true, "Data Received")
//                case.failure(let error):
//                    print("ContentAuthorized error :::: \(error.errorDescription)")
//                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
//                    {
//                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                    }else{
//                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                    }
//
//                    break
//                }
//            }
//        }
        
//        controler.isContentAuthorized(input: contentAuthorizationInput){ (result ) in
//            DispatchQueue.main.async {
//
//
//            switch result {
//            case .success(let output, let response):
//                print("success :: \(output)")
//
//                self.isAuthorized = output.data?.isContentAuthorized?.authorized ?? false
//                if self.isAuthorized == true{
//
//                        if isPrev{
//                            self.prevMedia.isPurchased = true
//                           // self.prevMedia.purchaseCode = data.code!
//                        }
//                        else{
//                            self.nextMedia.isPurchased = true
//                           // self.nextMedia.purchaseCode = data.code!
//                        }
//                self.getVideoDetailsAutoPlay(muvi_uniq_id: muvi_uniq_id, muvi_stream_uniq_id: muvi_stream_uniq_id, isPrev: isPrev)
//                    }
//
//                if isPrev{
//                   // self.prevMedia.purchaseMessage = purchaseMessage
//                }
//                else{
//                   // self.nextMedia.purchaseMessage = purchaseMessage
//                }
//
//            //postCompleted(true, "Data Received")
//            case.failure(let msg):
//                print("msffff :::: \(msg.errorDescription)")
//                if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
//                {
//                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                }else{
//                    self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                }
//
//
//                break
//            }
//            }
//        }
       /* self.objectC.checkPPVSubscription(["authToken": self.appD.authToken, "user_id": user_id, "movie_id": muvi_uniq_id, "season_id": muviPlayerData!.seasonID, "episode_id": muvi_stream_uniq_id,"purchase_type":purchaseType,"country":UserDefaults.standard.object(forKey: "countryRestrictionValue") as! String], url: appD.appBaseUrl + "isContentAuthorized") { (succeeded: Bool, msg: String,_ data:PPVCheckModel) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
                if(!succeeded){
                    
                    
                }
                else
                {
                    
                    if data.status! == "OK" && (data.code! == 429 || data.code! == 811){
                        if isPrev{
                            self.prevMedia.isPurchased = true
                            self.prevMedia.purchaseCode = data.code!
                        }
                        else{
                            self.nextMedia.isPurchased = true
                            self.nextMedia.purchaseCode = data.code!
                        }
                        self.getVideoDetailsAutoPlay(muvi_uniq_id: muvi_uniq_id, muvi_stream_uniq_id: muvi_stream_uniq_id, isPrev: isPrev)
                    }
                    else{
                        var purchaseMessage = ""
                        switch data.code{
                        case 425, 430:
                            purchaseMessage = UserDefaults.standard.string(forKey:"activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video."
                            break;
                        case 426:
                            purchaseMessage =
                                UserDefaults.standard.string(forKey: "activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video."
                            break;
                        case 427:
                            purchaseMessage = UserDefaults.standard.string(forKey: "content_not_available_in_your_country") ?? "This video is not allowed to play in your country."
                            break;
                        case 428:
                            purchaseMessage = UserDefaults.standard.string(forKey:"crossed_max_limit_of_watching") ?? "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content."
                            break;
                        case 431:
                            purchaseMessage = UserDefaults.standard.string(forKey:"no_content") ?? "No content to display"
                            break;
                        default:
                            purchaseMessage = UserDefaults.standard.string(forKey:"activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video."
                            break;
                        }
                        
                        if isPrev{
                            self.prevMedia.purchaseMessage = purchaseMessage
                        }
                        else{
                            self.nextMedia.purchaseMessage = purchaseMessage
                        }
                    }
                }
            })
        }*/
        
    }
    
    func getVideoDetailsAutoPlay(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        
        let inputParameters =
            [
                "authToken": self.appD.authToken,
                "content_uniq_id": muvi_uniq_id,
                "stream_uniq_id": muvi_stream_uniq_id,
                "internet_speed": UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0",
                "lang_code": (self.appD.lang) ?? "en",
                
                ]
        self.objectC.getVideoDetailsWebService(inputParameters, url: appD.appBaseUrl + "getVideoDetails", postCompleted: { (succeeded, message, data) in
            
            DispatchQueue.main.async(execute: {
                if !succeeded{
                    
                }
                else{
//                    MuviPIPVideoPlayer.shared.destroy()
//                    MuviPIPVideoPlayer.shared.destroy()
                    self.appD.currentSubtitleModel = data.subtitleData!
                    
                    if isPrev {
                        let videoURL = ((data.licenseUrl != "") ? data.hls_url : data.videoUrl)
                        self.prevMedia.videoUrl = videoURL ?? ""
                        //self.prevMedia.resolutions = data.videoResolution ?? [OfflineUrl]()
                        self.prevMedia.licenseUrl = data.licenseUrl ?? ""
                        self.prevMedia.chromeCastUrl = data.chromecastLicenseUrl ?? ""
                        self.prevMedia.muviPlayerData = data
                    }
                    else{
                        let videoURL = ((data.licenseUrl != "") ? data.hls_url : data.videoUrl)
                        self.nextMedia.videoUrl = videoURL ?? ""
                       // self.nextMedia.resolutions = data.videoResolution ?? [OfflineUrl]()
                        self.nextMedia.licenseUrl = data.licenseUrl ?? ""
                        self.nextMedia.chromeCastUrl = data.chromecastLicenseUrl ?? ""
                        self.nextMedia.muviPlayerData = data
                    }

                }
            })
        })
    }
    
    func callVideoLogs(status: String = "half_play", isStreamClosed: String = "0"){
        var playedLength = 0.0
        if status != "start" {
            playedLength = (playerView.player.currentTime().seconds - self.startTime)
        }
        playedLength = abs(playedLength)
        print("1##playedLength ::: \(playedLength) status: \(status)")
        playerStatus = status
        self.startTime = playerView.player.currentTime().seconds
        
        if isComingFromOffline{
            guard var currentVideoData = VideoDetailsEntity.fetchData(with: muviPlayerData?.streamUniqID ?? "", parentUuid: "") else{
                print("Can't find the video data")
                return
            }
            var played_length = "\(playerView.player.currentTime().seconds)"
            if status == "complete"{
           //     played_length = "0.0"
            }
            currentVideoData.playedLength = played_length
            VideoDetailsEntity.updateData(with: currentVideoData)
            return
        }
        var resumeTime: String = "\(playerView.player.currentTime().seconds)"
        
        if status == "complete"{
       //     playedLength = 0.0
            resumeTime = "0"
        }
        
        //==============muviPlayerData?.contentTypesID

        ApiGateway.shared.callMediaLog(contentUuid: muviPlayerData?.contentUniqID ?? "",seasonUUID: muviPlayerData?.seasonID ?? "", playedLength: String(playedLength), contentType: "1", mediaType: "1", resumeTime: resumeTime, watchStatus: status, contentParentUuid: "", isPlaylist: 0, mediaDuration: 0.0, timeStamp: self.appD.timeStamp, customData: MediaLogCustomData())
        if status == "complete"{
            self.appD.timeStamp = ""
        }
    }
    
    @objc func updateVideoLog() {
        self.callVideoLogs(status: "half_play")
    }
    
    
    ///This Methos is called when Play duartion time is over and show a alert message
    @objc func playDurationDismiss(){
        
        playerView.pause()
        var enable_subs = "You have exceeded the total duration limit for playing the content. Please subscribe to watch more"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"enable_subs")
        {
            enable_subs = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: "Alert", message: enable_subs, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            self.cancelAction()
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }

    
    deinit{
        self.appD.restrictRotation = .portrait
        NotificationCenter.default.removeObserver(self, name: UIDevice.orientationDidChangeNotification, object: nil)
    }
}

extension MuviPlayerViewController: MuviPlayerPlaybackDelegate {
   
    func playbackItemReady(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        if playerVideoBack {
            self.playerView.replacePlayer(item: nil, time: nil,resolutionChanged: false)
            return
        }
        let nowDouble = Date().timeIntervalSince1970
        let timeStamp =  Int64(nowDouble*1000)
        self.appD.timeStamp = "\(timeStamp)"
        
        playerVideoPlayed = true
        
        contentNameLabel.text = muviPlayerData?.parentContentName
        durationLabel.text = muviPlayerData?.duration
        storyLabel.text = muviPlayerData?.contentStory
        
        playerView.controls?.pollingCardButton?.isHidden = !(muviPlayerData?.hasVideoCard == 1 && PollingCardInfo.shared.pollingCardData.count > 0)

        
        if !isFullScreen{
            let playerViewSize = item?.presentationSize ?? .zero
            if (playerViewSize.height > playerViewSize.width){
                
                self.isVideoVertical = true
                self.initialPlayerHeight = scrnProtraitHeightConst * 0.65
                self.appD.restrictRotation = .portrait
                
            }else{
                self.isVideoVertical = false
                self.initialPlayerHeight = scrnProtraitHeightConst * 0.35
                self.appD.restrictRotation = .allButUpsideDown
            }
            
            self.playerViewContainerHeight.constant = initialPlayerHeight
        }
        
        
        playerView.controls?.multipleAudioButton?.isHidden = !((item?.audioTracks.count ?? 0) > 1 )
        
        playerView.controls?.resolutionButton?.isHidden = !(((self.muviPlayerData?.videoResolution?.count ?? 0) > 1 ) && (muviPlayerData?.licenseUrl == ""))
        
        playerView.controls?.subtitleButton?.isHidden = !((muviPlayerData?.subtitleData?.count ?? 0) > 1 )
        
        
        if self.currentAudioTrack != nil{
            guard let allTracks = item?.audioTracks else { return }
            for tracks in allTracks{
                if tracks.language == currentAudioTrack?.language{
                    item!.setMediaTrack(track: tracks)
                    return
                }
            }
        }
        
        
        if (player.currentTime().seconds == 0.0) && !isPlayerSeeking {
            callLogTimer?.invalidate()
            callLogTimer = nil
            self.callVideoLogs(status: "start")
    
            callLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
        } else if isComingFromPIP {
            isComingFromPIP = false
            if selectedSubtitleIndex < (self.muviPlayerData?.subtitleData?.count ?? 0) && selectedSubtitleIndex > 0 {
                playerView.addSubtitles(fileFromRemote: URL(string: (self.muviPlayerData?.subtitleData?[selectedSubtitleIndex].subtitleUrl)!)!)
            }
            
            if selectedSubtitleIndex < (self.muviPlayerData?.subtitleData?.count ?? 0) && selectedSubtitleIndex > 0 {
                playerView.addSubtitles(fileFromRemote: URL(string: (self.muviPlayerData?.subtitleData?[selectedSubtitleIndex].subtitleUrl)!)!)
            }
            
//            if !(item?.isEncrypted ?? true){
//                if let url = URL.init(string: (self.muviPlayerData?.videoResolution?[selectedResolutionIndex].url)!) {
//                    let items = MuviPlayerItem(url: url)
//                    items.isEncrypted = false
//                    self.playerView.replacePlayer(item: items)
//                }
//            }
            
            callLogTimer?.invalidate()
            callLogTimer = nil
            self.callVideoLogs(status: "half_play")
            callLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
        }
        else {
            self.startTime = player.currentTime().seconds
            isPlayerSeeking = false
        }
    }

    func backButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        if isFullScreen{
            fullscreenButtonAction(player: player, item: item)
        }
        else {
            if #available(iOS 14.0, *){
                shouldPIPStop = false
                togglePictureInPictureMode()
                UIScreen.main.brightness = self.appD.playerBrightness
                dismiss(animated: true)
            }
            else{
                dismiss(animated: true) {
                    UIScreen.main.brightness = self.appD.playerBrightness
                    self.appD.restrictRotation = .portrait
                    self.callVideoLogs(status: "half_play")
                    self.callLogTimer?.invalidate()
                    self.callLogTimer = nil
                    self.playerView.playbackDelegate = nil
                    let playerState = (player.isPlaying) ? MuviPlayerState.play : MuviPlayerState.pause
                    // self.appD.playerState = self.playerState
                    let playedLength = item?.currentTime().seconds
                    self.muviPlayerData?.played_length = (playedLength == nil) ? "0.0" : String(describing: playedLength)
                    self.playerView.player.replaceCurrentItem(with: nil)

                    if !self.isComingFromOffline{
                        MuviPIPVideoPlayer.shared.create(videoData: self.muviPlayerData!, in: self.view, playerState: playerState, subtitleIndex: self.selectedSubtitleIndex, resolutionIndex: self.selectedResolutionIndex, audioData: self.currentAudioTrack, ppvCode: self.code)
                    }
                }
            }
        }
        
        playerVideoBack = true
        
        guard MuviTemplate.shared.activeTemplate != .Phoenix, phoenixDetailsPage == nil else {
            phoenixDetailsPage?.navigationController?.popViewController(animated: true)
            self.postBackAction(player: player, item: item)
            return
        }
        
        if !playerVideoPlayed {
            
            player.handler.isPlaying = false
            currentAudioTrack = nil
            self.callVideoLogs(status: "half_play", isStreamClosed: "1")
            contentNameLabel.text = ""
            storyLabel.text = ""
            durationLabel.text = ""
            self.callLogTimer?.invalidate()
            self.callLogTimer = nil
            self.playerView.playbackDelegate = nil
            self.appD.pictureInPictureController.delegate = nil
            self.playerView.replacePlayer(item: nil, time: nil,resolutionChanged: false)
            UIScreen.main.brightness = appD.deviceBrightness
        }
        
        self.dismiss(animated: true) {
            self.postBackAction(player: player, item: item)
        }

    }

    func togglePictureInPictureMode(){
        guard self.appD.pictureInPictureController != nil else {
            return
        }
        
        if self.appD.pictureInPictureController.isPictureInPictureActive {
            self.appD.pictureInPictureController.stopPictureInPicture()
        } else {
            self.appD.pictureInPictureController.startPictureInPicture()
        }

        if !isVideoVertical{
            self.appD.restrictRotation = .portrait

            if #available(iOS 16.0, *) {
                self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                
            } else {
                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            }
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }

    func playPipVideo(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.callVideoLogs(status: "half_play")
        self.callLogTimer?.invalidate()
        self.callLogTimer = nil
        self.playerView.playbackDelegate = nil
        let playerState = (player.isPlaying) ? MuviPlayerState.play : MuviPlayerState.pause
        // self.appD.playerState = self.playerState
        let playedLength = item?.currentTime().seconds
        self.muviPlayerData?.played_length = (playedLength == nil) ? "0.0" : String(describing: playedLength)
        self.playerView.player.replaceCurrentItem(with: nil)

        if !self.isComingFromOffline{
            MuviPIPVideoPlayer.shared.create(videoData: self.muviPlayerData!, in: self.view, playerState: playerState, subtitleIndex: self.selectedSubtitleIndex, resolutionIndex: self.selectedResolutionIndex, audioData: self.currentAudioTrack, ppvCode: self.code)
        }
    }

    func postBackAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.callVideoLogs(status: "half_play")
        self.callLogTimer?.invalidate()
        self.callLogTimer = nil
        self.playerView.playbackDelegate = nil
        let playerState = (player.isPlaying) ? MuviPlayerState.play : MuviPlayerState.pause
        let playedLength = item?.currentTime().seconds
        self.muviPlayerData?.played_length = (playedLength == nil) ? "0.0" : String(describing: playedLength)
        
        self.playerView.player.replaceCurrentItem(with: nil)
        if !self.isComingFromOffline{
            MuviPIPVideoPlayer.shared.create(videoData: self.muviPlayerData!, in: self.view, playerState: playerState, subtitleIndex: self.selectedSubtitleIndex, resolutionIndex: self.selectedResolutionIndex, audioData: self.currentAudioTrack, ppvCode: self.code, detailsPage: phoenixDetailsPage)
        }
    }

    func playbackDidEnd(player: MuviVideoPlayer, notification: Notification) {
        print("playbackDidEnd #####")
        self.callVideoLogs(status: "complete")
        callLogTimer?.invalidate()
        self.dismisssCardView()
        self.questionArray.removeAll()
        self.playerView.controls?.pollingCardButton.isHidden = true
        
        if #available(iOS 16.0, *) {
            self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
        } else {
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        }

        
        if self.nextMedia.stream_uniq_id == ""{
            self.dismiss(animated: true) {
                UIScreen.main.brightness = self.appD.deviceBrightness
                self.appD.restrictRotation = .portrait
                self.playerView.player.replaceCurrentItem(with: nil)
                
                if #available(iOS 16.0, *) {
                    self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                } else {
                    UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                }
            }
        }
        else{
            self.muviPlayerData                 = self.nextMedia.muviPlayerData
            self.muviPlayerData?.contentUniqID  = self.nextMedia.content_uniq_id
            self.muviPlayerData?.streamUniqID   = self.nextMedia.stream_uniq_id
            self.muviPlayerData?.hls_url        = self.nextMedia.videoUrl
            self.muviPlayerData?.videoUrl       = self.nextMedia.videoUrl
            self.muviPlayerData?.licenseUrl     = self.nextMedia.licenseUrl
            self.currentMedia                   = self.nextMedia
            muviPlayerData?.parentContentName   = self.nextMedia.content_title
            muviPlayerData?.childContentName    = self.nextMedia.content_title
            muviPlayerData?.duration            = self.nextMedia.duration
            muviPlayerData?.contentStory        = self.nextMedia.description
            
            self.autoPlayContent = AutoPlayData(titleText: self.nextMedia.content_title, backgroundImage: (self.nextMedia.default_poster), labelNextPreviousText: "", seasonText: "", isNext: true)
            self.autoPlayView.reloadData()
            self.autoPlayView.isHidden = false
            self.getMediaQueue(stream_uniq_id: (self.nextMedia.stream_uniq_id))
            
        }
    }
    
//    func playbackDidEnd(player: MuviVideoPlayer) {
//        print("playbackDidEnd #####")
//        self.callVideoLogs(status: "complete")
//        callLogTimer?.invalidate()
//        self.dismisssCardView()
//        self.questionArray.removeAll()
//        self.playerView.controls?.pollingCardButton.isHidden = true
//        if self.nextMedia.stream_uniq_id == ""{
//            self.dismiss(animated: true) {
//                self.playerView.player.replaceCurrentItem(with: nil)
//                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
//            }
//        }
//        else{
//            self.muviPlayerData                 = self.nextMedia.muviPlayerData
//            self.muviPlayerData?.contentUniqID  = self.nextMedia.content_uniq_id
//            self.muviPlayerData?.streamUniqID   = self.nextMedia.stream_uniq_id
//            self.muviPlayerData?.hls_url        = self.nextMedia.videoUrl
//            self.muviPlayerData?.videoUrl       = self.nextMedia.videoUrl
//            self.muviPlayerData?.licenseUrl     = self.nextMedia.licenseUrl
//            self.currentMedia                   = self.nextMedia
//            muviPlayerData?.parentContentName   = self.nextMedia.content_title
//            muviPlayerData?.childContentName    = self.nextMedia.content_title
//            muviPlayerData?.duration            = self.nextMedia.duration
//            muviPlayerData?.contentStory        = self.nextMedia.description
//
//            self.autoPlayContent = AutoPlayData(titleText: self.nextMedia.content_title, backgroundImage: (self.nextMedia.default_poster), labelNextPreviousText: "", seasonText: "", isNext: true)
//            self.autoPlayView.reloadData()
//            self.autoPlayView.isHidden = false
//            self.getMediaQueue(stream_uniq_id: (self.nextMedia.stream_uniq_id))
//
//        }
//    }
    
    func nextButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.dismisssCardView()
        self.questionArray.removeAll()
        self.playerView.controls?.pollingCardButton.isHidden = true
        self.currentMedia = self.nextMedia
//        if self.nextMedia.videoUrl == ""{
//            self.dismiss(animated: true) {
//                self.playerView.player.replaceCurrentItem(with: nil)
//                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
//            }
//        }
//        else{
            self.muviPlayerData = self.nextMedia.muviPlayerData
            self.muviPlayerData?.parentContentName  = self.nextMedia.content_title
            self.muviPlayerData?.childContentName   = self.nextMedia.content_title
            self.muviPlayerData?.duration           = self.nextMedia.duration
            self.muviPlayerData?.contentStory       = self.nextMedia.description
            player.pause()
            self.autoPlayView.isHidden = true
            self.autoPlayAction()
            self.getMediaQueue(stream_uniq_id: (self.nextMedia.stream_uniq_id))
            return
            
//        }
    }
    
    func previousButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.currentMedia = self.prevMedia
        //        if self.prevMedia.videoUrl == ""{
        //            self.dismiss(animated: true) {
        //                self.playerView.player.replaceCurrentItem(with: nil)
        //                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        //            }
        //        }
        //        else{
        self.dismisssCardView()
        self.questionArray.removeAll()
        self.playerView.controls?.pollingCardButton.isHidden = true
        self.muviPlayerData  = self.prevMedia.muviPlayerData
        self.muviPlayerData?.parentContentName  = self.prevMedia.content_title
        self.muviPlayerData?.childContentName   = self.prevMedia.content_title
        self.muviPlayerData?.duration           = self.prevMedia.duration
        self.muviPlayerData?.contentStory       = self.prevMedia.description
        player.pause()
        self.autoPlayAction()
        self.getMediaQueue(stream_uniq_id: (self.prevMedia.stream_uniq_id))
//        }
    }
    
    func resolutionButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        let alert = UIAlertController(title: "Resolution", message: "", preferredStyle: .actionSheet)
        self.playerState = player.handler.isPlaying ? .play : .pause
        // self.appD.playerState = self.playerState
        player.pause()
        for index in 0..<(self.muviPlayerData?.videoResolution?.count)! {
            
            let alertActionStyle = (self.selectedResolutionIndex == index) ? UIAlertAction.Style.default : UIAlertAction.Style.default
            let alertAction = UIAlertAction(title: self.muviPlayerData?.videoResolution?[index].resolution, style: alertActionStyle) { (alertActions) in
                
                self.selectedResolutionIndex = index
                
                if let url = URL.init(string: (self.muviPlayerData?.videoResolution?[index].url)!) {
                    
                    let items = MuviPlayerItem(url: url)
                    items.isEncrypted = false
                    self.playerView.replacePlayer(item: items, time: nil)
                }
                if self.playerState == .play {
                    player.play()
                } else {
                    player.pause()
                }
            }
            alert.addAction(alertAction)
        }
        
        alert.popoverPresentationController?.sourceView = self.playerView.controls?.resolutionButton
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        }))
        
        self.present(alert, animated: true, completion: nil)
    }
    
    func subtitleButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "subtitles") ?? "Subtitles", message: "", preferredStyle: .actionSheet)
        
        self.playerState = player.handler.isPlaying ? .play : .pause
        // self.appD.playerState = self.playerState
        player.pause()
        
        for index in 0 ..< (self.muviPlayerData?.subtitleData?.count)! {
            let alertActionStyle = (self.selectedSubtitleIndex == index) ? UIAlertAction.Style.default : UIAlertAction.Style.default
            let alertAction = UIAlertAction(title: self.muviPlayerData?.subtitleData?[index].languageType, style: alertActionStyle) { (alertActions) in
                if index == 0 {
                    self.playerView.removeSubtitles()
                    self.selectedSubtitleIndex = 0
                } else {
                    self.selectedSubtitleIndex = index
                    if self.isComingFromOffline{
                        if self.muviPlayerData?.subtitleData?[index].subtitleUrl != "" {
                            self.playerView.addSubtitles(fileFromLocal: URL(fileURLWithPath: self.muviPlayerData?.subtitleData?[index].subtitleUrl ?? ""), encoding: .utf8)
                        }
                    }else{
                        let subtitleString = (self.muviPlayerData?.subtitleData?[index].subtitleUrl)!
                        //let subtitleString = "https://d1ea1ipphuw1ti.cloudfront.net/15848/EncodedVideo/subtitle/12308/October.2018.1080p.WEB-DL.H264.AAC2.0.ESub---DTOne-2.vtt?Expires=1595037218&Signature=Br6rz~EbHUYMAY7kVgSpFhRtx8vA3WbH4ttzthaOcUIDp86fdInPR2N7y~e-CD-L7jms71X8NKtj8hWpUVQ16xO6AHe5JxqP5i3h1WEjS~-~7wDKV0N2YsQtUrOqnYW1aotzMJocpW9pS0sngbbpz1dS1~eHTktlRcKfPCWFpINoi-kMdhtqkLNKx0j13exzVL0fy8Zg6R1G3RyG52LEmmCUlio9SwqsHMmPdH5CShfOg~iO-1oiNcKgVVACqW2U0P9k1Zvqv1sjXOnMIZvoH1ctKDVlYsb-5l0XlxaXXw4ej~WMvljMvCLYe-HcSlCIr8affUn7~Zc66cVFDObHnw__&Key-Pair-Id=APKAJYIDWFG3D6CNOYVA"
                        self.playerView.addSubtitles(fileFromRemote: URL(string: subtitleString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!)!)
                        
                    }
                }
                
                if self.playerState == .play {
                    player.play()
                } else {
                    player.pause()
                }
                
            }
            
            alert.addAction(alertAction)
        }
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            alert.popoverPresentationController?.sourceView = self.playerView.controls?.subtitleButton
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        }))
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: ))
        self.present(alert, animated: true, completion: nil)
    }

    func fullscreenButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        print("fullscreenButtonAction:::: \(self.initialPlayerHeight)")
        
        
        if isVideoVertical{
            if isFullScreen{
                let playerViewSize = item?.presentationSize ?? .zero
                if (playerViewSize.height > playerViewSize.width){
                    
                    self.isVideoVertical = true
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.65
                    self.appD.restrictRotation = .portrait
                    self.view.backgroundColor = UIColor.placeHolderColor()
                    
                }else{
                    self.isVideoVertical = false
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.35
                    self.appD.restrictRotation = .allButUpsideDown
                    self.view.backgroundColor = UIColor.placeHolderColor()
                }
                self.playerViewContainerHeight.constant = initialPlayerHeight
                isFullScreen = false
            }else{
                isFullScreen = true
                self.playerViewContainerHeight.constant = UIScreen.main.bounds.height
            }
        }else{
            if UIScreen.main.bounds.width > UIScreen.main.bounds.height{
                
                let playerViewSize = item?.presentationSize ?? .zero
                if (playerViewSize.height > playerViewSize.width){
                    
                    self.isVideoVertical = true
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.65
                    self.appD.restrictRotation = .portrait
                    
                }else{
                    self.isVideoVertical = false
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.35
                    self.appD.restrictRotation = .portrait
                }
                
                if #available(iOS 16.0, *) {
                    self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                    
                } else {
                    UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
                }
                
                self.playerViewContainerHeight.constant = initialPlayerHeight
                isFullScreen = false
                
            }else{
                self.appD.restrictRotation = .landscape
                self.initialPlayerHeight = scrnProtraitHeightConst > scrnProtraitWidthConst
                                            ? scrnProtraitHeightConst
                                            : scrnProtraitWidthConst
                self.playerViewContainerHeight.constant = initialPlayerHeight

                isFullScreen = true
                fullscreensState = true
                
                if #available(iOS 16.0, *) {
                    self.requestGeometryUpdate(for: view.window?.windowScene, with: .landscape)

                } else {
                    UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                }
               
            }
            UIViewController.attemptRotationToDeviceOrientation()
            self.playerView.controls?.fullscreenButton?.set(active: isFullScreen)
        }
    }
    
    func seekingDidStart(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.callVideoLogs(status: "half_play")
        callLogTimer?.invalidate()
        callLogTimer = nil
        print("1##seekingDidStart :::::")
        isPlayerSeeking = true
    }
    
    func seekingDidEnd(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        callLogTimer?.invalidate()
        callLogTimer = nil
        callLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
        print("1##seekingDidEnd :::::\(player.currentTime().seconds)")
    }
    
    func multiAudioButton(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        
        let audioTracks = item?.audioTracks
        let alert = UIAlertController(title: "Audio", message: "", preferredStyle: .actionSheet)
        
        player.pause()
        //  For selected index, the style is destructive
        for index in 0 ..< (audioTracks?.count ?? 0)! {
            
            let alertActionStyle = (audioTracks?[index].isSelected ?? false) ? UIAlertAction.Style.default : UIAlertAction.Style.default
            
            let alertAction = UIAlertAction(title: audioTracks?[index].name, style: alertActionStyle) { (alertActions) in
                
                player.play()
                item?.setMediaTrack(track: audioTracks![index])
                self.currentAudioTrack = audioTracks![index]
            }
            
            alert.addAction(alertAction)
        }
        
        alert.popoverPresentationController?.sourceView = self.playerView.controls?.multipleAudioButton
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            player.play()
        }))
        self.present(alert, animated: true, completion: nil)
        
    }
    func pollingCardButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        pollingView.survayTitle.text = UserDefaults.standard.string(forKey: "survey_title") ?? "Survey"
        self.pollingView.alpha = 1.0
        var pollingCardFinalFrame = CGRect.zero
        var pollingCardInitialFrame = CGRect.zero
        
        if isFullScreen{
            pollingCardInitialFrame = CGRect(x: UIScreen.main.bounds.width , y: 0, width: UIScreen.main.bounds.width * 0.4, height: UIScreen.main.bounds.height)
            
            pollingCardFinalFrame = CGRect(x: UIScreen.main.bounds.width * 0.6 , y: 0, width: UIScreen.main.bounds.width * 0.4, height: UIScreen.main.bounds.height)
            
            pollingView.frame = pollingCardInitialFrame
            self.pollingView.bringSubviewToFront(self.playerView)
            self.pollingView.isHidden = false
            UIView.animate(withDuration: 0.5, animations: {
                self.pollingView.frame = pollingCardFinalFrame
                self.pollingView.bringSubviewToFront(self.playerView)
                
            })
        }else{
            let pollingCardHeight = (isVideoVertical) ? (UIScreen.main.bounds.height * 0.35) : (UIScreen.main.bounds.height * 0.65)
            pollingCardInitialFrame = CGRect(x: 0, y: -pollingCardHeight, width: UIScreen.main.bounds.width, height: pollingCardHeight)
            
            pollingCardFinalFrame = CGRect(x: 0 , y: playerViewContainerHeight.constant, width: UIScreen.main.bounds.width, height: pollingCardHeight)
            
            pollingView.frame = pollingCardInitialFrame
            self.pollingView.isHidden = false
            self.pollingView.sendSubviewToBack(self.playerViewContainer)
            UIView.animate(withDuration: 0.5, animations: {
                self.pollingView.frame = pollingCardFinalFrame
                self.pollingView.bringSubviewToFront(self.playerView)
                
            })
            
        }
        
        pollingView.tableView.reloadData()
        
    }
}

extension UIAlertController {
    override open var shouldAutorotate: Bool {
        return false
    }
}

extension MuviPlayerViewController: AutoPlayDelegate{
    
    func reloadData() -> AutoPlayData {
        return self.autoPlayContent ?? AutoPlayData()
    }
    
    func autoPlayAction() {
        
       PollingCardInfo.shared.pollingCardData?.removeAll()
       self.cardInfo()
        
        guard URL(string: self.muviPlayerData?.videoUrl ?? "") != nil else{
            if self.currentMedia.isPurchased{
                if self.currentMedia.muviPlayerData?.thirdparty_url != ""{
                    let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", message: "Unable to play due to third party content", preferredStyle: .alert)
                    
                    let defaultAction = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default, handler: { action in
                        
                        self.dismiss(animated: true) {
                            
                            self.appD.restrictRotation = .portrait
                            
                            self.playerView.player.replaceCurrentItem(with: nil)
                            if #available(iOS 16.0, *) {
                                self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                                
                            } else {
                                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                            }
                        }
                    })
                    
                    alert.addAction(defaultAction)
                    self.present(alert, animated: true, completion: nil)
                }
                else{
                    let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", message: "This video cannot be played.", preferredStyle: .alert)
                    
                    let defaultAction = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default, handler: { action in
                        self.dismiss(animated: true) {
                            
                            self.appD.restrictRotation = .portrait
                            
                            self.playerView.player.replaceCurrentItem(with: nil)
                            if #available(iOS 16.0, *) {
                                self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                                
                            } else {
                                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                            }
                        }
                    })
                    
                    alert.addAction(defaultAction)
                   self.present(alert, animated: true)
                }
                
            }
            else{
                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", message: self.currentMedia.purchaseMessage, preferredStyle: .alert)
                
                let defaultAction = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default, handler: { action in
                    self.dismiss(animated: true) {
                        
                        self.appD.restrictRotation = .portrait
                        
                        self.playerView.player.replaceCurrentItem(with: nil)
                        if #available(iOS 16.0, *) {
                            self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                            
                        } else {
                            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                        }
                    }
                })
                
                alert.addAction(defaultAction)
                present(alert, animated: true)
            }
            return
        }
        
        self.autoPlayView.isHidden = true
        let videoURLToPlay = ((muviPlayerData?.licenseUrl) != "") ? muviPlayerData?.hls_url : muviPlayerData?.videoUrl
        guard let videoURL = URL(string: videoURLToPlay ?? "") else {
            print("URL: \(self.muviPlayerData?.videoUrl ?? "")")
            return
        }
        let certificateFilePath = Bundle.main.path(forResource: "fairplay", ofType: "cer")!
        let item = MuviPlayerItem(url: videoURL)
        item.isEncrypted = (muviPlayerData?.licenseUrl != "")
        item.licenseURL = muviPlayerData?.licenseUrl ?? ""
//        item.certificateURL = URL(fileURLWithPath: certificateFilePath)
        let playedLength = Double(self.muviPlayerData!.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
        
        let seekTime = CMTimeMake(value: Int64(playedLength), timescale: 1)
        playerView.replacePlayer(item: item, time: seekTime)
        
        
        playerView.controls?.resolutionButton?.isHidden = (muviPlayerData?.licenseUrl != "")
        playerView.controls?.subtitleButton?.isHidden = (muviPlayerData?.subtitleData?.count == 1)
        playerView.removeSubtitles()
        selectedSubtitleIndex = 0
        contentNameLabel.text = muviPlayerData?.parentContentName
        durationLabel.text = muviPlayerData?.duration
        storyLabel.text = muviPlayerData?.contentStory
        playerView.controls?.showBuffering()
        
        self.code = self.currentMedia.purchaseCode
       
    }
    
    func previousAction() {
    }
    
    func nextAction() {
    }
    
    func cancelAction() {
        
        
        if !isVideoVertical{
            if #available(iOS 16.0, *) {
                self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                
            } else {
                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            }
            UIViewController.attemptRotationToDeviceOrientation()
        }
        
        self.dismiss(animated: true) {
            
            self.appD.restrictRotation = .portrait
            
            self.callVideoLogs(status: "half_play")
            self.callLogTimer?.invalidate()
            self.callLogTimer = nil
            self.playerView.playbackDelegate = nil
            
            self.playerView.player.replaceCurrentItem(with: nil)
            
        }
    }

}

extension AVPlayer{
    
    var isPlaying: Bool{
        return self.rate > 0.0
    }
}


//MARK: - Polling Card Feature

extension MuviPlayerViewController: UITableViewDelegate, UITableViewDataSource{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return questionArray.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if questionArray[section].poll_type == "1"{
            return questionArray[section].answers.count
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       
        if questionArray[indexPath.section].poll_type == "1"{
            let cell = tableView.dequeueReusableCell(withIdentifier: "VideoCardCell", for: indexPath) as! VideoCardCell
            
            cell.responceName.text = questionArray[indexPath.section].answers[indexPath.row].option
            cell.answerButton.accessibilityValue = String(indexPath.section)
            cell.answerButton.tag = indexPath.row

            if self.questionArray[indexPath.section].selectedAnswer.option_id == self.questionArray[indexPath.section].answers[indexPath.row].option_id{
                cell.answerButton.isSelected = true
            }else{
                cell.answerButton.isSelected = false
            }
            
            if (indexPath.row == (self.questionArray[indexPath.section].answers.count - 1)){
                cell.bottomView.isHidden = false
            }
            else{
                cell.bottomView.isHidden = true
            }
            
            return cell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "CardExternalLinkCell", for: indexPath) as! CardExternalLinkCell
            cell.externallinkName.text =  questionArray[indexPath.section].titTle
            if (self.questionArray[indexPath.section].imageUrl.contains("/no-image.")) || (self.questionArray[indexPath.section].imageUrl.contains("/No-Image"))
            {
                
                cell.externallinkImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.externallinkImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.externallinkImage.contentMode = .scaleAspectFit
                    cell.externallinkImage.clipsToBounds = true
                    cell.externallinkImage.backgroundColor = UIColor.gray
                    
                    
                })
                
                
            }else{
                
                cell.externallinkImage.kf.setImage(with: URL(string:questionArray[indexPath.section].imageUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.externallinkImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.externallinkImage.contentMode = .scaleAspectFit
                    cell.externallinkImage.clipsToBounds = true
                    cell.externallinkImage.layer.cornerRadius = self.appD.cornerRadius
                    cell.externallinkImage.contentMode = .scaleAspectFit
                    
                    
                })
            }
            return cell
        }
        
       
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if  questionArray[indexPath.section].poll_type == "1"{
            self.pollingType = "1"
            // let currentSection = Int(sender.accessibilityValue ?? "0") ?? 0
            self.pollingId = questionArray[indexPath.section].poll_id
            self.questionArray[indexPath.section].selectedAnswer.option_id = self.questionArray[indexPath.section].answers[indexPath.row].option_id
            self.optionId =  questionArray[indexPath.section].selectedAnswer.option_id
            self.pollingView.tableView.reloadData()
            self.SaveCardInfo()
        }else if questionArray[indexPath.section].poll_type == "2"{
            self.playerState = playerView.isPlaying ? .play : .pause
            // self.appD.playerState = self.playerState
            playerView.pause()
            pollingExterlinkSelected = true
            if pollingView.isHidden == false{
                pollingView.isHidden = true
            }
            externalLinkClicked = true
            let mainViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
            
            mainViewController.permalink = self.questionArray[indexPath.section].Link
            mainViewController.tileName = self.questionArray[indexPath.section].titTle
            
            mainViewController.linkType = "2"
            let navBar = UINavigationController(rootViewController: mainViewController)
            navBar.modalPresentationStyle = .fullScreen
            self.appD.topViewController()?.present(navBar, animated: false, completion: nil)
            
        }else{
            self.pollingType = "3"
        }
        
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return questionArray[section].question
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if questionArray[indexPath.section].poll_type == "1"{
            if(indexPath.row == (self.questionArray[indexPath.section].answers.count - 1)){
                return 40
            }
            else{
                return 30
            }
        }
        return 120
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if questionArray[section].poll_type == "1"{
            
            let headerLabel = EdgeInsetLabel()
            headerLabel.textInsets = UIEdgeInsets(top: 2, left: 8, bottom: 2, right: 2)
            headerLabel.backgroundColor = UIColor.init(hex: "#525151", alpha: 1.0)
            headerLabel.numberOfLines = 0
            headerLabel.lineBreakMode = .byWordWrapping
            headerLabel.text = questionArray[section].question
            
            headerLabel.textColor = UIColor.textColor()
            
            return headerLabel
        }
        return UIView(frame: .zero)
        
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if questionArray[section].poll_type == "1"{
            return 50
        }
        if questionArray[section].poll_type == "2"{
            return 3
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        if questionArray[section].poll_type == "1"{
            
            let headerLabel = UIView()
            headerLabel.frame = CGRect(x: 0, y: 0, width: tableView.frame.width, height: 1)
            headerLabel.backgroundColor = .clear
            return headerLabel
        }
        return UIView(frame: .zero)
    }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if questionArray[section].poll_type == "1"{
            
            return 3
        }
        return 0
    }
    
    func SaveCardInfo()
    {
        self.objectC.SaveCardInfoApi(["authToken": (self.appD.authToken),"stream_unique_id": self.muviPlayerData?.streamUniqID ?? "" ,"poll_type": self.pollingType,"poll_id": self.pollingId,"option_id" : self.optionId,"user_id": UserDefaults.standard.string(forKey: "id") ?? "","lang_code": (self.appD.lang) ?? "en"], url: (self.appD.appBaseUrl) + "saveVideoPoll") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(succeeded)
                {
                    self.pollingView.tableView.reloadData()
                }
               
            })
        }
    }
    
    @objc func dismisssCardView()
    {
        var pollingCardInitialFrame = CGRect.zero
        
        if isFullScreen{
            
            pollingCardInitialFrame = CGRect(x: UIScreen.main.bounds.width , y: 0, width: UIScreen.main.bounds.width * 0.4, height: UIScreen.main.bounds.height)
            
            UIView.animate(withDuration: 0.5, animations: {
                self.pollingView.frame = pollingCardInitialFrame
                
            }) { x in
                self.pollingView.isHidden = true
                self.isCloseTapped = false
            }
            
        }else{
             self.pollingView.sendSubviewToBack(self.view)
            let pollingCardHeight = (isVideoVertical) ? (UIScreen.main.bounds.height * 0.35) : (UIScreen.main.bounds.height * 0.65)
            pollingCardInitialFrame = CGRect(x: 0, y: -pollingCardHeight, width: UIScreen.main.bounds.width, height: pollingCardHeight)
            
            UIView.animate(withDuration: 0.5, animations: {
                self.pollingView.frame = pollingCardInitialFrame
                
            }) { x in
                self.pollingView.isHidden = true
                self.isCloseTapped = false
            }
        }
        
    }


    func cardInfo(){
        self.objectC.cardInfoApi(["authToken": (self.appD.authToken),"stream_unique_id": self.muviPlayerData?.streamUniqID ?? "" ,"user_id": UserDefaults.standard.string(forKey: "id") ?? "","lang_code": (self.appD.lang) ?? "en"], url: (self.appD.appBaseUrl) + "getVideoCards") {
            (succeeded: Bool, msg: String,_ data : [PollInfoModel]) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    
                }
                else
                {
                    // self.questionArray = data
                    PollingCardInfo.shared.pollingCardData = data
                    self.questionArray = PollingCardInfo.shared.getValue()
                }
                
            })
        }
    }

}

//--Anu
extension Notification.Name {
    static let playerIsReady = Notification.Name("playerisready")
}

extension MuviPlayerViewController {
    func initializePlayer(isFromPIP: Bool = false) {
        if appD.pictureInPictureController != nil {
           
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        
        if !isFromPIP {
            playerState = .play
            // self.appD.playerState = self.playerState
        }
        
        var videoURL = ((muviPlayerData?.licenseUrl != "") ? muviPlayerData?.hls_url : muviPlayerData?.videoUrl)
        
        videoURL = videoURL?.trimmingCharacters(in: .whitespacesAndNewlines)
        var finalVideoURL: URL!
        if isComingFromOffline{
            finalVideoURL = MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(videoURL ?? "")//URL(fileURLWithPath: videoURL ?? "")
        }else{
            finalVideoURL = URL.init(string: (videoURL ?? ""))
        }
        
        if let url =  finalVideoURL{
            let item = MuviPlayerItem(url: url)
            item.isEncrypted = (muviPlayerData?.licenseUrl != "")
            item.licenseURL = muviPlayerData?.licenseUrl ?? ""
//            item.certificateURL = URL(fileURLWithPath: certificateFilePath)

//            let playedLength = Double(muviPlayerData?.played_length ?? "0.0") ?? 0.0
            var playedLength = Double(self.muviPlayerData!.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
            if isComingFromOffline{
                if let videoData = VideoDetailsEntity.fetchData(with: muviPlayerData?.streamUniqID ?? "", parentUuid: ""){
                    playedLength = Double((videoData.playedLength) ?? "0.0".replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
                }
            }
            
            if isComingFromOffline,
                let streamUniqID = muviPlayerData?.streamUniqID,
               let currentContent = VideoDetailsEntity.fetchData(with: streamUniqID, parentUuid: "") {
                playedLength = currentContent.playedLength?.ns.doubleValue ?? 0.0
            }
            if (self.muviPlayerData?.duration?.toSeconds() ?? 0.0) <= Double(playedLength) {
                playedLength = 0.0
            }
            
            let seekTime = CMTimeMake(value: Int64(playedLength), timescale: 1)
            print("2#....\(seekTime)")

            if(seekTime == .zero){
                self.playerView.set(item: item, playerState: self.playerState)
//                if isComingFromOffline {
//                    self.playerView.set(item: item, seekTime: seekTime)
//                } else {
//                    self.playerView.replacePlayer(item: item, playerState: self.playerState, time: nil)
//                }

            }
            else{
                self.playerView.set(item: item, seekTime: seekTime, playerState: self.playerState)
//                if isComingFromOffline {
//                    self.playerView.set(item: item, seekTime: seekTime)
//                } else {
//                    self.playerView.replacePlayer(item: item, playerState: self.playerState, time: seekTime)
//                }
            }
            self.playerVideoBack = false

        }
        setupPlayerView()
        setupPictureInPicture()
        playerViewContainerHeight.constant = scrnProtraitHeightConst * 0.35

        if !isFromPIP {
            reInitializePlayerVariables()
        }
        
    }
    
    fileprivate func reInitializePlayerVariables(){
        
        
        if UserDefaults.standard.bool(forKey: "always_play_best"){
            selectedResolutionIndex = 0
        }else{
            selectedResolutionIndex = self.muviPlayerData?.videoResolution?.firstIndex(where: {
                 $0.resolution == self.muviPlayerData?.defaultVideoResolution ?? "BEST"
            }) ?? 0
            
        }
        currentAudioTrack = nil
        selectedSubtitleIndex = 0
        isVideoVertical = false
        isFullScreen = false
        storyLabel.text = ""
        durationLabel.text = ""
        playerState = .play
        // self.appD.playerState = self.playerState
        playerView.removeSubtitles()
        self.logID           = ""
        self.logTempID       = ""
        self.restrictStreamID = ""
        
    }
    
}


extension MuviPlayerViewController: AVPictureInPictureControllerDelegate {
   
    func setupPictureInPicture() {
        do{
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
        }catch{
            print("AudioSessin Playback error occured")
        }
        
        // Ensure PiP is supported by current device.
        if AVPictureInPictureController.isPictureInPictureSupported() {
            // Create a new controller, passing the reference to the AVPlayerLayer.
            self.appD.pictureInPictureController = AVPictureInPictureController(playerLayer: playerView.renderingView.playerLayer)
            self.appD.pictureInPictureController.delegate = self
        }
    }
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("---------stopPIP", appD.stopPIP)

        //if appD.prevPlayerContentId != appD.currentPlayerContentId || appD.stopPIP {
        if !appD.pipFromBackground && !maximize_Player {
            contentNameLabel.text = ""
            storyLabel.text = ""
            durationLabel.text = ""
            self.callVideoLogs(status: "half_play", isStreamClosed: "1") // self.callVideoLogs(status: "halfplay")
            self.callLogTimer?.invalidate()
            self.callLogTimer = nil
            self.playerView.playbackDelegate = nil
            self.appD.pictureInPictureController.delegate = nil
            self.playerView.replacePlayer(item: nil, time: nil,resolutionChanged: false)
        }
        
        appD.pipFromBackground = false
        maximize_Player = false
    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        appD.prevPlayerContentId = appD.currentPlayerContentId
    }
    
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        callLogTimer?.invalidate()
        callLogTimer = nil
        callLogTimer = Timer.scheduledTimer(timeInterval: self.appD.videoLogTime, target: self, selector: #selector(updateVideoLog), userInfo: nil, repeats: true)
    }
        
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        if pipplayerstopped {
            UIScreen.main.brightness = appD.playerBrightness
            pipplayerstopped = false
        }
        else {
            MuviPIPVideoPlayer.shared.destroy()
            UIScreen.main.brightness = appD.deviceBrightness
        }
    }
        
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        
//
//        print(appD.stopPIP, shouldPIPStop)
//        if appD.stopPIP {
//            shouldPIPStop = true
//            appD.stopPIP = false
//        }
//
//        if !shouldPIPStop && playerStatus != "complete"{
//            pipplayerstopped = true
//            let destination = MuviPlayerViewController.shared
//            destination.muviPlayerData = self.muviPlayerData
//            destination.code = self.code
//            //destination.isTrailer = self.isTrailer
//            destination.modalPresentationStyle = .fullScreen
//            destination.selectedSubtitleIndex = self.selectedSubtitleIndex
//            destination.selectedResolutionIndex = self.selectedResolutionIndex
//            destination.currentAudioTrack = self.currentAudioTrack
//            //destination.videoPlayListQueue = self.videoPlayListQueue
//            //destination.comingFromVideoPlaylist = self.comingFromVideoPlaylist
//            //destination.currentIndex = self.currentIndex
//            destination.playerState = (pictureInPictureController.playerLayer.player?.isPlaying ?? true) ? .play : .pause
//            self.appD.topViewController()?.present(self, animated: true){
//
//            }
//            //pipRestoreButtonTapped = true
//            completionHandler(true)
//        }else{
//            callLogTimer?.invalidate()
//            self.callVideoLogs(isStreamClosed: "1")
//            shouldPIPStop = false
//            completionHandler(true)
//        }
        
        if appD.stopPIP {
            shouldPIPStop = true
            appD.stopPIP = false
        }
        if !shouldPIPStop && playerStatus != "complete"{
            if !((self.appD.topViewController() as? MuviPlayerViewController) != nil){
                print("#pip status => 2")
                maximize_Player = true
                let destination = MuviPlayerViewController.shared
                destination.muviPlayerData = self.muviPlayerData
                destination.code = self.code
                destination.modalPresentationStyle = .fullScreen
                destination.selectedSubtitleIndex = self.selectedSubtitleIndex
                destination.selectedResolutionIndex = self.selectedResolutionIndex
                destination.currentAudioTrack = self.currentAudioTrack
                destination.playerState = (pictureInPictureController.playerLayer.player?.isPlaying ?? true) ? .play : .pause
                if MuviTemplate.shared.activeTemplate == .Phoenix{
                    self.appD.topViewController()?.navigationController?.pushViewController(self, animated: true)
                }else{
                    self.appD.topViewController()?.present(self, animated: true){
                        print("PlayerView Restore: \(self.playerView):::: \(destination.playerView)")
                    }
                }
                
            }
            completionHandler(true)
        }else{
            callLogTimer?.invalidate()
            self.callVideoLogs(isStreamClosed: "1")
            reInitializePlayerVariables()
            shouldPIPStop = false
            completionHandler(true)
        }

    }
}
