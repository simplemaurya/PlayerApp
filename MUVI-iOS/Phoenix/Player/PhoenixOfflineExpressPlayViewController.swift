//
//  PhoenixOfflineExpressPlayViewController.swift
//  MUVI-iOS
//
//  Created by Apple on 15/04/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit
import MediaPlayer
import AVFoundation
import AVKit
import MuviPlayer
#if !targetEnvironment(simulator)
import PallyConFPSSDK
#endif

protocol PhoenixOfflineExpressPlayerDelegate:AnyObject{
  func playbackDidEnd(player: AVPlayer)
}

class PhoenixOfflineExpressPlayViewController: UIViewController {
    
    weak var playerDelegate : PhoenixOfflineExpressPlayerDelegate?
    @IBOutlet weak var playerControls: UIView!
    @IBOutlet weak var playerHeight: NSLayoutConstraint!
    @IBOutlet weak var playerView: UIView!
    
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var previousButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var bufferIndicator: UIActivityIndicatorView!
    
    @IBOutlet weak var contentNameLabel: UILabel!

    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var airPlayView: UIView!
    @IBOutlet weak var multiAudioButton: UIButton!
    @IBOutlet weak var subtitleButton: UIButton!
    @IBOutlet weak var fullScreenButton: UIButton!
    
    @IBOutlet weak var playbackSpeedButton: UIButton!
    
    @IBOutlet weak var currentTimeLabel: UILabel!
    
    @IBOutlet weak var slider: UISlider!
    @IBOutlet weak var endTimeLabel: UILabel!
    
    /// MuviStatefulButton instance to represent the rewind button
    @IBOutlet public weak var fastRewindButton: UIButton!
    
    /// MuviStatefulButton instance to represent the forward button
    @IBOutlet public weak var fastForwardButton: UIButton!
    
    /// It is the logo on player page
    public var playerLogo : UIImageView = UIImageView()
    
    /// selected index : pop menu
    var offlinePlaybackSpeedMenuSelectedIndex : NSInteger = 2
    
    /// Menu model array : Its title will be displayed in menu
    var offlinePlayBackSpeedMenuModelArray : [MSPopOverMenuModel] = [MSPopOverMenuModel]()
    
    /// Playback speed value array.
    public var offlinePlayBackSpeedValueArray: [Float] =  [0.5, 0.75, 1, 1.25, 1.5, 1.75, 2]
    
    /// Playback speed menu config
    let offlinePopOverMenuConfig = MSPopOverMenuConfiguration()
    
//    @IBOutlet weak var playerControls: MuviPlayerControls!
    
    var myDetector: AVRouteDetector!
    var airplayPortName: String = ""
    var isAirPlaying = false
    var airplayButton: AVRoutePickerView? = nil
    var airPlayImageView : UIImageView!
    
    var muviPlayerData: MuviPlayerModel!
    var avPlayer: AVPlayer?
    var avPlayerLayer: AVPlayerLayer?
    var appD = UIApplication.shared.delegate as! AppDelegate
    var maximizePlayer = false

    var shouldShowPlayerControls: Bool = false
    var controlShowTime: TimeInterval = 3.0
    var controlShowTimeStart: TimeInterval = 0.0
    var controlShowTimeEnd: TimeInterval = 0.0
    
    var playerState: MuviPlayerState = .pause
    
    /// Store selected index of subtitle list, -1 for Off
    var selectedSubtitleIndex: Int = 0
    
    
    let topPadding = UIApplication.shared.keyWindow?.safeAreaInsets.top ?? 0.0
    let bottomPadding = UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0.0

    var initialPlayerHeight: CGFloat = UIScreen.main.bounds.height
    let scrnProtraitHeightConst: CGFloat = UIScreen.main.bounds.height
    let scrnProtraitWidthConst: CGFloat = UIScreen.main.bounds.width

    var isVertical: Bool = false
    var isFullScreen: Bool = false
    var panGestureDirection : ExpressPlayViewPanGestureDirection = .horizontal
    
    fileprivate var sliderSeekTimeValue : TimeInterval = .nan
    /// Volume with pan
    fileprivate var isVolumeControl : Bool = false
    
    #if !targetEnvironment(simulator)
    // PallyConFPSSDK initalize
    lazy var pallyConFPSSDK: PallyConFPSSDK? = {
        do {
            return try PallyConFPSSDK(siteId: SITE_ID, siteKey: SITE_KEY, fpsLicenseDelegate: self)
        } catch PallyConSDKException.DatabaseProcessError(let message) {
            print("PallyConFPSSDK initilize failed.\n\(message)")
        } catch {
            print("Error: \(error).\nUnkown Error")
        }
        
        return nil
    }()
    #endif
    
    /// Pan gesture to control volume
    lazy var volumeSlider : UISlider = {
        var slider = UISlider()
        let volumeView = MPVolumeView()
        if let view = volumeView.subviews.first as? UISlider {
            slider = view
        }
        return slider
    }()
    
    var pipplayerstopped = Bool()
    var shouldPIPStop = false
    var playerStatus = ""
    static let shared = PhoenixOfflineExpressPlayViewController(nibName: "PhoenixOfflineExpressPlayViewController", bundle: nil)
    var playerVideoPlayed = Bool()
    var playerVideoBack = Bool()
    var playerActive = true
    var callVideoLogTimer: Timer!
    var isComingFromOffline = true
  
    var isLastContent = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        MuviPlayerViewController.shared.pausePlayer()
//        if self.appD.pictureInPictureController != nil {
//            if self.appD.pictureInPictureController.isPictureInPictureActive {
//                self.appD.stopPIP = true
//                self.appD.pictureInPictureController.stopPictureInPicture()
//            }
//        }
        // Do any additional setup after loading the view.
//        playerHeight.constant = 400

        self.view.backgroundColor = .black
        self.playerControls.backgroundColor = .clear
        setUpPlayerControl()
//        fetchDRMLicense()
        // setupPlayer()
        oneTimeNotifications()
        self.playerView.backgroundColor = .black
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapGestureAction))
        tapGesture.numberOfTouchesRequired = 1
        self.playerView.addGestureRecognizer(tapGesture)
        
        let tapGestureOnControls = UITapGestureRecognizer(target: self, action: #selector(tapGestureActionControls))
        tapGestureOnControls.numberOfTouchesRequired = 1
        self.playerControls.addGestureRecognizer(tapGestureOnControls)
        
        let panGestr = UIPanGestureRecognizer(target: self, action: #selector(panGestureHandler(with:)))
        panGestr.minimumNumberOfTouches = 1
        self.playerView.addGestureRecognizer(panGestr)
        
        let panGestrOnControls = UIPanGestureRecognizer(target: self, action: #selector(panGestureHandler(with:)))
        panGestrOnControls.minimumNumberOfTouches = 1
        self.playerControls.addGestureRecognizer(panGestrOnControls)
        
        /**** PLAY BACK SPEED******/
        /// Configuration for play back speed pop menu
        offlinePopOverMenuConfig.selectedTextColor = UIColor.red
        offlinePopOverMenuConfig.selectedCellBackgroundColor = UIColor.white
        offlinePopOverMenuConfig.backgoundTintColor = UIColor.white
        offlinePopOverMenuConfig.borderColor = UIColor.lightGray
        offlinePopOverMenuConfig.menuWidth = 100
        offlinePopOverMenuConfig.menuSeparatorColor = UIColor.lightGray
        offlinePopOverMenuConfig.menuRowHeight = 36
        offlinePopOverMenuConfig.cornerRadius = 6
        offlinePopOverMenuConfig.textColor = UIColor.black
        offlinePopOverMenuConfig.textAlignment = NSTextAlignment.center
                
        self.offlinePlayBackSpeedMenuModelArray = self.offlinePlayBackSpeedValueArray.enumerated().map({
            
            if $1 == 1 {
                /// Initially select the 1x or Normal
//                if self.offlinePlaybackSpeedMenuSelectedIndex == -1 {
//                    self.offlinePlaybackSpeedMenuSelectedIndex = $0
//                }
                return MSPopOverMenuModel(title: LanguageTranslation.shared.getLangString(key: LanguageKey.NORMAL), image: nil, selected: self.offlinePlaybackSpeedMenuSelectedIndex == $0)
            } else {
                return MSPopOverMenuModel(title: String(format: "%gx", $1), image: nil, selected: self.offlinePlaybackSpeedMenuSelectedIndex == $0)
            }
        })
        
        if self.offlinePlaybackSpeedMenuSelectedIndex != -1 {
            if self.offlinePlayBackSpeedMenuModelArray[self.offlinePlaybackSpeedMenuSelectedIndex].title == LanguageTranslation.shared.getLangString(key: LanguageKey.NORMAL) {
                playbackSpeedButton?.setTitle("", for: .normal)
                playbackSpeedButton?.setImage(UIImage(named: "playbackSpeed"), for: .normal)
            } else{
                playbackSpeedButton?.setTitle(self.offlinePlayBackSpeedMenuModelArray[self.offlinePlaybackSpeedMenuSelectedIndex].title, for: .normal)
                playbackSpeedButton?.setImage(nil, for: .normal)
            }
            
        } else {
            self.playbackSpeedButton?.setTitle("", for: .normal)
            self.playbackSpeedButton?.setImage(UIImage(named: "playbackSpeed"), for: .normal)
        }
        
//        if !Utility.isVideoPlayBackSpeedEnabled {
//            self.playbackSpeedButton?.isHidden = true
//        }
//        self.playerHeight.constant = UIScreen.main.bounds.height * 0.35
        airPlayImageView = UIImageView()
         airPlayImageView.autoresizingMask = [.flexibleWidth , .flexibleHeight]
         airPlayImageView.image = UIImage(named: "airplay")
         airPlayImageView.isHidden = true
         playerView.insertSubview(airPlayImageView, at: 0)
         
         self.myDetector = AVRouteDetector()
         self.myDetector.isRouteDetectionEnabled = true
         
         if self.myDetector.multipleRoutesDetected {
             let currentRoute = AVAudioSession.sharedInstance().currentRoute
             for output in currentRoute.outputs {
                 if output.portType == AVAudioSession.Port.airPlay {
                     airplayPortName = output.portName
                     isAirPlaying = true
                     DispatchQueue.main.async {
                         self.airPlayImageView.isHidden = false
                     }
                 }
                 else {
                     DispatchQueue.main.async {
                         self.airPlayImageView.isHidden = true
                     }
                 }
             }
         } else {
             DispatchQueue.main.async {
                 self.airPlayImageView.isHidden = true
             }
         }
        
         airplayButton = AVRoutePickerView()
         airplayButton?.tintColor = .white
         airplayButton?.activeTintColor = .blue
         
         if #available(iOS 13.0, *) {
             airplayButton?.prioritizesVideoDevices = true
         }
         airPlayView?.addSubview(airplayButton!)
         //        airplayContainer?.clipsToBounds = false
         airplayButton?.frame = airPlayView?.bounds ?? CGRect.zero
         airplayButton?.contentMode = .scaleToFill
          
         
         NotificationCenter.default.addObserver(self, selector: #selector(airplayChanged), name: AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance())
        
//        if Utility.isPlayererLogoEnabled{
//            guard let playerImage = UIImage(named: "AppIcon") else {
//                return
//            }
//            self.set(logo: playerImage)
//        }
        
        appD.stopPIP = false
        
        callVideoLogTimer?.invalidate()
        callVideoLogTimer = nil
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateSkipControlsVisibility()
        self.view.backgroundColor = .black
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        subtitleButton.isHidden = ((muviPlayerData.subtitleData?.count ?? 0) <= 1)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("PlayerView Frame: \(self.playerView.frame)")
        self.playerHeight.constant = scrnProtraitWidthConst
        if self.playerState == .play{
//            avPlayer?.play()
            self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
          //  self.playerState = .play
        }else{
            avPlayer?.pause()
       //     self.playerState = .pause
        }
      //  self.fullScreenButtonAction(sender: self.fullScreenButton)
    }
    
    @objc func airplayChanged() {
        isAirPlaying = false
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        for output in currentRoute.outputs {
            if output.portType == AVAudioSession.Port.airPlay {
                //                print("Airplay Device connected with name: \(output.portName)")
                airplayPortName = output.portName
                isAirPlaying = true
                DispatchQueue.main.async {
                    self.airPlayImageView.isHidden = false
                }
            } else {
                DispatchQueue.main.async {
                    self.airPlayImageView.isHidden = true
                }
            }
        }
    }
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        avPlayerLayer?.frame = playerView.layer.bounds
        self.view.layoutIfNeeded()
    }
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var shouldAutorotate: Bool{
        if !isVertical{
            return true
        }
        return false
        
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        if !isVertical{
            if isFullScreen {
                self.playerHeight.constant = scrnProtraitWidthConst
            }
//            else{
//                self.playerHeight.constant = scrnProtraitHeightConst * 0.35
//            }
            print("PlayerView Frame: \(self.playerView.frame)")
            self.view.layoutIfNeeded()
        }
        
    }
    
    func setupPlayer(){
        #if !targetEnvironment(simulator)
        let url = MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(muviPlayerData.videoUrl ?? "")
        let urlAsset = AVURLAsset(url: url)
        
        
        let fpsContent = FPSContent(contentId: muviPlayerData.streamUniqID ?? "", optionalId: "", token: USER_ID, liveKeyRotation: false, contentName: muviPlayerData.parentContentName ?? "", urlAsset: urlAsset, chromcastPlayUrlPath: "", downloadDelegate: nil)
        
        pallyConFPSSDK?.prepare(urlAsset: fpsContent.urlAsset, userId: USER_ID, contentId: fpsContent.contentId, token: fpsContent.token, liveKeyRotation: fpsContent.liveKeyRotation)
        
        FPSPlaybackManager.sharedManager.delegate = self
        FPSPlaybackManager.sharedManager.setFpsContentForPlayback(fpsContent)
        #endif
    }
    
    func setUpAVPlayerPallycon(){
        var currentVideoData = VideoDetailsEntity.fetchData(with: muviPlayerData.streamUniqID ?? "", parentUuid: muviPlayerData.contentParentUuid ?? "")
        if currentVideoData?.playedLength == "nan"{
            currentVideoData?.playedLength = "0.0"
        }
//        if let playedLength = currentVideoData?.playedLength,
//           CMTimeMake(value: Int64(Double(playedLength) ?? 0), timescale: 1) != .zero {
//          let seekTime = CMTimeMake(value: Int64(Double(0.0)), timescale: 1)
//            self.avPlayer?.seek(to: seekTime)
//            self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
//        } else {
//            self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
//        }
        
        let seekTime = CMTimeMake(value: Int64(Double(0.0)), timescale: 1)
        self.avPlayer?.seek(to: seekTime)
        self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
        
        self.playerState = .play
        
        if let currentItem = self.avPlayer?.currentItem{
            currentItem.addObserver(self, forKeyPath: "playbackBufferEmpty", options: .new, context: nil)
            currentItem.addObserver(self, forKeyPath: "playbackLikelyToKeepUp", options: .new, context: nil)
            currentItem.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
            currentItem.addObserver(self, forKeyPath: "status", options: .new, context: nil)
            
            self.avPlayer?.addPeriodicTimeObserver(
                forInterval: CMTime(
                    seconds: 1,
                    preferredTimescale: CMTimeScale(NSEC_PER_SEC)
                ),
                queue: DispatchQueue.main) { [weak self] (time) in
                    guard let self = self else { return }
                    guard let player = self.avPlayer else {return}
                    self.timeDidChange(player: player, item: currentItem, time: time)
                    print("###time avplayer \((player.currentItem?.duration.seconds ?? 0)/60.0)")
                    print("###time time \(time.seconds/60.0)")
                    self.updatePlayerView()
            }
        }
    }
    
    private func updateSkipControlsVisibility() {
        let isSkipEnabled = UserDefaults.standard.bool(forKey: "playerFastForward")
        fastRewindButton.isHidden = !isSkipEnabled
        fastForwardButton.isHidden = !isSkipEnabled
    }

    func setUpPlayerControl(){
        
        contentNameLabel.textColor = UIColor.white
        
        
        contentNameLabel.font = UIFont.systemFont(ofSize: 17)
        
        nextButton.isHidden = true
        previousButton.isHidden = true
        
        //Fast Forward Button
        
        
        updateSkipControlsVisibility()
        fastRewindButton.addTarget(self, action: #selector(fastRewindAction(sender:)), for: .touchUpInside)
        fastForwardButton.addTarget(self, action: #selector(fastForwardAction(sender:)), for: .touchUpInside)
        
        subtitleButton.isHidden = ((muviPlayerData.subtitleData?.count ?? 0) <= 1)
        fullScreenButton.isHidden = true
        multiAudioButton.isHidden = true
        fullScreenButton.addTarget(self, action: #selector(fullScreenButtonAction(sender:)), for: .touchUpInside)
        //Add Player Control Targets
        playPauseButton.addTarget(self, action: #selector(togglePlayPauseAction(sender:)), for: .touchUpInside)
        backButton.addTarget(self, action: #selector(backButtonAction), for: .touchUpInside)
        backButton.setImage(UIImage(named: "Icon_back"), for: .normal)
        multiAudioButton.addTarget(self, action: #selector(multiAudioButtonAction), for: .touchUpInside)
        subtitleButton.addTarget(self, action: #selector(subtitleButtonAction), for: .touchUpInside)
       // playbackSpeedButton.addTarget(self, action: #selector(playBackSpeedButtonAction(_:)), for: .touchUpInside)
        slider.addTarget(self, action: #selector(playheadChanged(with:)), for: [.valueChanged, .touchDragEnter])
        slider.addTarget(self, action: #selector(seekingEnd), for: .touchUpInside)
        slider.addTarget(self, action: #selector(seekingEnd), for: .touchUpOutside)
        slider.addTarget(self, action: #selector(seekingStart), for: .touchDown)
        slider.setThumbImage(makeCircleWith(), for: .normal)
        slider.setThumbImage(makeCircleWith(), for: .highlighted)
        slider.tintColor = UIColor.buttonColor()
    }
    
    fileprivate func makeCircleWith(size: CGSize = CGSize(width: 10, height: 10), backgroundColor: UIColor = UIColor.white) -> UIImage? {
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
    
    @objc func tapGestureAction(){
        self.shouldShowPlayerControls = true
        self.controlShowTimeStart = Date().timeIntervalSince1970
        self.showControls()
        
    }
    
    
    @objc func tapGestureActionControls(){
        self.shouldShowPlayerControls = false
        self.hideControls()
        
    }
    /// Hide the controls
    open func hideControls() {
        UIView.animate(withDuration: 0.3, animations: {
            self.playerControls.alpha = 0
        }) {
            if $0{
                self.playerControls.isHidden = true
            }
            
        }
    }
    
    
    /// Show the controls
    open func showControls() {
        self.playerControls.isHidden = false
        UIView.animate(withDuration: 0.3) {
            self.playerControls.alpha = 1
        }
    }
    
    @objc func updateScreenOrientation(){
        if !isVertical{
            
            switch UIApplication.shared.statusBarOrientation {
            case .landscapeRight:
                print("Landscape Right")
                isFullScreen = true
                self.fullScreenButton.isSelected = true
                break;
            case .unknown:
                print("Unknown")
                break;
            case .portrait:
                print("Portrait")
                isFullScreen = false
                self.fullScreenButton.isSelected = false
                break;
            case .portraitUpsideDown:
                print("Portrait UpsideDown")
                isFullScreen = false
                self.fullScreenButton.isSelected = false
                break;
            case .landscapeLeft:
                print("Landscape Left")
                isFullScreen = true
                self.fullScreenButton.isSelected = true
                break;
            @unknown default:
                print("Default")
                isFullScreen = false
                self.fullScreenButton.isSelected = false
                break;
            }
        }
    }
    
    func oneTimeNotifications(){
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(pausePlayer), name:  Notification.Name(rawValue: "pausePlayer"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(playPausePlayer), name:  Notification.Name(rawValue: "playPausePlayer"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateScreenOrientation), name: UIDevice.orientationDidChangeNotification, object: nil)

        NotificationCenter.default.addObserver(forName: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: nil, queue: OperationQueue.main) { [weak self] (notification) in
            guard let self = self, let player = self.avPlayer else { return }
            
            //                self.handler?.playbackDelegate?.playbackDidEnd(player: self)
            self.playbackDidEnd(player: player)
        }
        NotificationCenter.default.addObserver(forName: NSNotification.Name.AVPlayerItemTimeJumped, object: self, queue: OperationQueue.main) { [weak self] (notification) in
            guard let self = self else { return }
            //                self.handler?.playbackDelegate?.playbackDidJump(player: self)
            print("playback item jumped")
        }
        

    }
    
    
    @objc func pausePlayer(){
        playerActive = false
        if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            playerState = (avPlayer?.isPlaying ?? false) ? .play : .pause
            avPlayer?.pause()
        }
    }
    
    @objc func playPausePlayer(){
        if appD.pipPlayerIsPaused || appD.pipPlayerIsPlay {
            self.bufferIndicator.stopAnimating()
            
            if appD.pipPlayerIsPlay {
                playerState = .play
            }
            else {
                playerState = .pause
            }
        }
        
        if !playerActive {
            if (playerState == .play){
    //            avPlayer.play()
                self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
            }else{
                avPlayer?.pause()
            }
        }
        playerActive = true
    }
    
    func removePlaybackObservers(playerItem: AVPlayerItem?){
        if let currentItem = playerItem {
            currentItem.removeObserver(self, forKeyPath: "playbackBufferEmpty")
            currentItem.removeObserver(self, forKeyPath: "playbackLikelyToKeepUp")
            currentItem.removeObserver(self, forKeyPath: "playbackBufferFull")
            currentItem.removeObserver(self, forKeyPath: "status")
        }
        
        NotificationCenter.default.removeObserver(self, name: Notification.Name(rawValue: "pausePlayer"), object: nil)
        NotificationCenter.default.removeObserver(self, name: Notification.Name(rawValue: "playPausePlayer"), object: nil)
    }
    
    func addPlaybackObservers(playerItem: AVPlayerItem?){
        
        if let currentItem = playerItem {
            currentItem.addObserver(self, forKeyPath: "playbackBufferEmpty", options: .new, context: nil)
            currentItem.addObserver(self, forKeyPath: "playbackLikelyToKeepUp", options: .new, context: nil)
            currentItem.addObserver(self, forKeyPath: "playbackBufferFull", options: .new, context: nil)
            currentItem.addObserver(self, forKeyPath: "status", options: .new, context: nil)
        }
    }
    
    func hideHeadphoneIcon(in view: UIView) {
        for subview in view.subviews {
            if let button = subview as? UIButton {
                print("✅ Headphone icon hidden. \(String(describing: button.accessibilityLabel))")
                if let label = button.accessibilityLabel?.lowercased(),
                   label == "headphone" {
                    // Hide it
                    button.isHidden = true
                    print("✅ Headphone icon hidden.")
                    return
                }
            }
            hideHeadphoneIcon(in: subview)
        }
    }
    
    func playbackItemReady(player: AVPlayer, item: AVPlayerItem?){
        self.hideHeadphoneIcon(in: self.view)
        
        if playerVideoBack {
            return
        }
        playerVideoPlayed = true

        contentNameLabel.text = muviPlayerData?.parentContentName
     
        self.multiAudioButton.isHidden = true
        if !isFullScreen{
//            fullScreenButtonAction(sender: self.fullScreenButton)
//            let playerViewSize = item?.presentationSize ?? .zero
//            if (playerViewSize.height > playerViewSize.width){
//
//                self.playerHeight.constant = UIScreen.main.bounds.height * 0.65
//                self.isVertical = true
//                self.appD.restrictRotation = .portrait
//
//            }else{
//                self.playerHeight.constant = UIScreen.main.bounds.height * 0.35
//                self.isVertical = false
//                self.appD.restrictRotation = .allButUpsideDown
//            }
        }
        
        controlShowTimeStart = Date().timeIntervalSince1970
        
        callVideoLogTimer?.invalidate()
        callVideoLogTimer = nil
        callVideoLogTimer = Timer.scheduledTimer(timeInterval: 60, target: self, selector: #selector(updateVideoLogData), userInfo: nil, repeats: true)
        
        self.hideHeadphoneIcon(in: self.view)
    }
    
    @objc func updateVideoLogData() {
        self.callVideoLog()
    }
    
    func callVideoLog() {
        guard var currentVideoData = VideoDetailsEntity.fetchData(with: muviPlayerData.streamUniqID ?? "", parentUuid: muviPlayerData.contentParentUuid ?? "") else{
            print("Data not found")
            return
        }
        
        currentVideoData.playedLength = "\(avPlayer?.currentTime().seconds ?? 0.0)"
        VideoDetailsEntity.updateData(with: currentVideoData)
    }
    
    func setSeekbarSlider(start startValue: Double, end endValue: Double, at time: Double) {
        slider.minimumValue = Float(startValue).isNaN ? 0 : Float(startValue)
        slider.maximumValue = Float(endValue).isNaN ? 0 : Float(endValue)
        slider.value = Float(time).isNaN ? 0 : Float(time)
    }
    
    func timeDidChange(player: AVPlayer, item: AVPlayerItem?, time: CMTime){
        self.currentTimeLabel.setTime(toTime: time.seconds)
        self.endTimeLabel.setTime(toTime: item?.duration.seconds ?? 0)
        setSeekbarSlider(start: 0, end: item?.duration.seconds ?? 0, at: time.seconds)
    }
    
  func removeEndObserver(player:AVPlayer){
    NotificationCenter.default.removeObserver(self, name: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: self)
    self.dismiss(animated: true){
      player.replaceCurrentItem(with: nil)
      self.avPlayer = nil
    }
  }
  
    func playbackDidEnd(player: AVPlayer){
        self.slider.isHidden = true
        self.currentTimeLabel.isHidden = true
        self.endTimeLabel.isHidden = true
        playerStatus = "complete"

        guard var currentVideoData = VideoDetailsEntity.fetchData(with: muviPlayerData.streamUniqID ?? "", parentUuid: muviPlayerData.contentParentUuid ?? "") else{
            print("Data not found")
            return
        }
        
        if playerStatus == "complete" {
            currentVideoData.playedLength = "0.0"
            VideoDetailsEntity.updateData(with: currentVideoData)
            
            callVideoLogTimer?.invalidate()
            callVideoLogTimer = nil
            maximizePlayer = false
        }
      
      FPSPlaybackManager.sharedManager.delegate = nil
      if UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appD.isAutoPlayEnable{
        if isLastContent{
          self.changeDeviceOrientation()
          self.removeEndObserver(player: player)
        }
        self.playerDelegate?.playbackDidEnd(player: player)
      }else{
        self.changeDeviceOrientation()
        self.removeEndObserver(player: player)
      }
    }
    
    /// Set the Logo on MuviPlayer
    /// - Parameters:
    ///   - logo: Muvi Player Logo
    ///   - postion: Position of Player Logo. Default position is Top-Right. It can be changed to Top-Left, Bottom-Left and Bottom-Right
  /*  open func set(logo: UIImage, postion: MuviPlayerLogoPosition = .topRight){
        self.playerLogo.alpha = 0.5
        self.playerLogo.image = logo
        let logoRatio = logo.size.width / logo.size.height
        let logoWidth = CGFloat(35)
        let logoHeight = logoWidth * (1/logoRatio)
        if self.playerLogo.isDescendant(of: self.playerView){
            self.playerView.bringSubviewToFront(self.playerLogo)
        }else{
            self.playerView.insertSubview(self.playerLogo, belowSubview: playerControls)
//            self.playerView.bringSubviewToFront(self.playerLogo)
        }
        switch postion{
        case .topLeft:
            self.playerLogo.frame = CGRect(x: 8, y: 20, width: logoWidth, height: logoHeight)
            self.playerLogo.autoresizingMask = [.flexibleRightMargin, .flexibleBottomMargin]
        case .topRight:
            self.playerLogo.frame = CGRect(x: self.playerView.frame.width - (logoWidth + 16), y: 20, width: logoWidth, height: logoHeight)
            self.playerLogo.autoresizingMask = [.flexibleLeftMargin, .flexibleBottomMargin]
        case .bottomLeft:
            self.playerLogo.frame = CGRect(x: 8, y: self.playerView.frame.height - (logoHeight + 20), width: logoWidth, height: logoHeight)
            self.playerLogo.autoresizingMask = [.flexibleTopMargin, .flexibleRightMargin]
        case .bottomRight:
            self.playerLogo.frame = CGRect(x: self.playerView.frame.width - (logoWidth + 16), y: self.playerView.frame.height - (20 + logoHeight), width: logoWidth, height: logoHeight)
            self.playerLogo.autoresizingMask = [.flexibleTopMargin, .flexibleLeftMargin]
        @unknown default:
            break
        }
        
    }*/
    
    deinit {
        self.appD.restrictRotation = .portrait
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.AVPlayerItemTimeJumped, object: self)
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: self)
        NotificationCenter.default.removeObserver(self, name: UIDevice.orientationDidChangeNotification, object: nil)

    }
}



// MARK:- Setup actions related to player controls
extension PhoenixOfflineExpressPlayViewController{
    
    @objc func playBackSpeedButtonAction(_ sender: UIButton) {
        
        /// map() is used to create array of MSPopOverMenuModel from menuOptionValueArray.
        /// enumerated() is used to get the index inside map function : ($0, $1) => (index, element)
        self.offlinePlayBackSpeedMenuModelArray = self.offlinePlayBackSpeedValueArray.enumerated().map({
            
            if $1 == 1 {
                
                return MSPopOverMenuModel(title: LanguageTranslation.shared.getLangString(key: LanguageKey.NORMAL), image: nil, selected: self.offlinePlaybackSpeedMenuSelectedIndex == $0)
            } else {
                return MSPopOverMenuModel(title: String(format: "%gx", $1), image: nil, selected: self.offlinePlaybackSpeedMenuSelectedIndex == $0)
            }
        })
        
        /// Show pop over menu for playback speed
        MSPopOverMenu.showForSender(sender: sender, with: self.offlinePlayBackSpeedMenuModelArray, menuImageArray: nil, popOverPosition: .alwaysAboveSender, config: offlinePopOverMenuConfig, done: { (selectedIndex) in
            
            self.offlinePlaybackSpeedMenuSelectedIndex = selectedIndex
            
            if (self.avPlayer?.isPlaying ?? false) {
                self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[selectedIndex]
            }

            if self.offlinePlayBackSpeedMenuModelArray[self.offlinePlaybackSpeedMenuSelectedIndex].title == LanguageTranslation.shared.getLangString(key: LanguageKey.NORMAL) {
                sender.setTitle("", for: .normal)
                sender.setImage(UIImage(named: "playbackSpeed"), for: .normal)
            } else{
                sender.setTitle(self.offlinePlayBackSpeedMenuModelArray[self.offlinePlaybackSpeedMenuSelectedIndex].title, for: .normal)
                sender.setImage(nil, for: .normal)
            }
            
        }) {
            print("Cancell:::")
        }
    }
    
    @objc func backButtonAction(){
      NotificationCenter.default.removeObserver(self, name: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: self)
            if #available(iOS 14.0, *){
                shouldPIPStop = false
                appD.stopPIP = false
                isFullScreen = true
                self.avPlayer?.replaceCurrentItem(with: nil)
                self.avPlayer = nil
                self.currentTimeLabel.isHidden = true
                self.endTimeLabel.isHidden = true
                self.slider.isHidden = true
               
                // togglePictureInPictureMode()
                self.appD.restrictRotation = .portrait
                if #available(iOS 16.0, *) {
                    self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                    
                } else {
                    UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                }
                UIViewController.attemptRotationToDeviceOrientation()

                UIScreen.main.brightness = self.appD.playerBrightness
                self.playerStatus = "half_play"
                dismiss(animated: true)
            }
            else{
                dismiss(animated: true) {
                    UIScreen.main.brightness = self.appD.playerBrightness
                    self.appD.restrictRotation = .portrait
                    self.playerStatus = "half_play"
                }
         //   }
        }
        
        if !playerVideoPlayed {
            playerVideoBack = true
            
            playerStatus = "half_play"
            contentNameLabel.text = ""
            if self.appD.pictureInPictureController != nil {
                self.appD.pictureInPictureController.delegate = nil
            }
            UIScreen.main.brightness = appD.deviceBrightness
        }
    }/*{

        if isFullScreen{
            self.fullScreenButtonAction(sender: self.fullScreenButton)
            return
        }
        else {
            if #available(iOS 14.0, *){
                shouldPIPStop = false
                togglePictureInPictureMode()
                self.appD.playerBrightness = UIScreen.main.brightness
//                dismiss(animated: true)
            }
            else{
//                dismiss(animated: true) { }
            }
        }
        
        guard var currentVideoData = VideoDetailsEntity.fetchData(with: muviPlayerData.streamUniqID ?? "") else{
            print("Data not found")
            return
        }
        if let _ = self.avPlayer{
            currentVideoData.playedLength = "\(abs(self.avPlayer?.currentTime().seconds ?? 0.0))"
            VideoDetailsEntity.updateData(with: currentVideoData)
            self.removePlaybackObservers(playerItem: avPlayer?.currentItem)
            self.avPlayer?.replaceCurrentItem(with: nil)
        }
        if #available(iOS 14.0, *){
            // shouldPIPStop = false
            togglePictureInPictureMode()
            self.appD.playerBrightness = UIScreen.main.brightness
//            dismiss(animated: true)
        }
        // checkContentExpiry()
        self.avPlayer = nil
        FPSPlaybackManager.sharedManager.delegate = nil
        
        UIScreen.main.brightness = appD.deviceBrightness

//        self.dismiss(animated: true){
//            if #available(iOS 16.0, *) {
//                self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
//
//            } else {
//                UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
//            }
//            UIViewController.attemptRotationToDeviceOrientation()
//        }
    }*/
    
    func togglePictureInPictureMode(){
        guard self.appD.pictureInPictureController != nil else {
            return
        }
        //--Anu UIScreen.main.brightness = appD.deviceBrightness
    
        if !isVertical{
            self.appD.restrictRotation = .portrait
            if #available(iOS 16.0, *) {
                self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                
            } else {
                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            }
            UIViewController.attemptRotationToDeviceOrientation()
        }
    
        if self.appD.pictureInPictureController.isPictureInPictureActive {
            self.appD.pictureInPictureController.stopPictureInPicture()
        } else {
            self.appD.pictureInPictureController.startPictureInPicture()
        }
    }
    
    @objc func togglePlayPauseAction(sender: UIButton){
        sender.isSelected = !sender.isSelected
        if sender.isSelected{
//            avPlayer?.play()
            self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
            self.playerState = .play
        }else{
            avPlayer?.pause()
            self.playerState = .pause
        }
    }
    
    func updatePlayerView(){
      self.slider.isHidden = false
      self.currentTimeLabel.isHidden = false
      self.endTimeLabel.isHidden = false
      print("###time updateplayerview \((self.avPlayer?.currentItem?.duration.seconds ?? 0)/60.0)")
        playPauseButton.isSelected = (avPlayer?.isPlaying ?? false)
        controlShowTimeEnd = Date().timeIntervalSince1970
        
        if (controlShowTimeEnd - controlShowTimeStart) <= controlShowTime{
            if playerControls.isHidden && shouldShowPlayerControls{
                showControls()
            }
        }else{
            if !playerControls.isHidden{
                hideControls()
            }
            
        }
        
    }
    
    func checkContentExpiry(){
        if isContentExpired(muviStreamUniqID: muviPlayerData.streamUniqID ?? ""){
            print("Content is expired now. \(muviPlayerData.streamUniqID)")
        }
    }
    
    
    fileprivate func isContentExpired(muviStreamUniqID: String) -> Bool{
        guard var currentData = AccessPeriodEntity.fetchData(with: muviStreamUniqID) else{
            print("Access Period Data not found")
            return true
        }
        
        let currentTimeStamp = MuviDownloadUtility.getSystemTimeStamp(timeStamp: Date().timeIntervalSince1970)
        if currentData.accessExpiryTime == -1{
            return false
        }
        
        if (currentData.createdDate <= currentTimeStamp) && (currentTimeStamp <= currentData.accessExpiryTime){
            
            currentData.createdDate = currentTimeStamp
            AccessPeriodEntity.updateData(with: currentData)
            return false
        }
        return true
    }
    
    
    @IBAction open func seekingStart(sender: Any? = nil) {
        
        self.playerState = (self.avPlayer?.isPlaying ?? false) ? .play : .pause
        
        self.avPlayer?.pause()
        
        
        slider.setThumbImage(makeCircleWith(size: CGSize(width: 20, height: 20), backgroundColor: .white), for: .normal)
        slider.setThumbImage(makeCircleWith(size: CGSize(width: 20, height: 20), backgroundColor: .white), for: .highlighted)
    }
    
    @IBAction open func seekingEnd(sender: Any? = nil) {
        
        if self.playerState == .play {
//            self.avPlayer.play()
            self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]

        }
        slider.setThumbImage(makeCircleWith(), for: .normal)
        slider.setThumbImage(makeCircleWith(), for: .highlighted)
    }
    
    @IBAction open func playheadChanged(with sender: UISlider) {
        self.controlShowTimeStart = Date().timeIntervalSince1970
        let value = Double(sender.value)
        let time = CMTime(seconds: value, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        self.avPlayer?.seek(to: time)
        guard let playe = self.avPlayer else { return }
        self.timeDidChange(player:playe, item: self.avPlayer?.currentItem, time: time)
    }
    
    func animateButtonPress(_ button: UIButton) {
        UIView.animate(withDuration: 0.1, animations: {
            button.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 3, options: .curveEaseInOut, animations: {
                button.transform = CGAffineTransform.identity
            }, completion: nil)
        }
    }
    
    
    @objc func fastRewindAction(sender: UIButton){
        animateButtonPress(sender)
        guard let avPlayer = self.avPlayer, let currentItem = avPlayer.currentItem else {
            return
        }
        
        guard let duration = currentItem.duration.isIndefinite ? nil : currentItem.duration else {
            return
        }
        let playerCurrentTime = CMTimeGetSeconds(avPlayer.currentTime())
        let fastForwardDuration = Double(UserDefaults.standard.string(forKey: "expDurationFastForward") ?? "10") ?? 10.0
        var newTime = playerCurrentTime - fastForwardDuration
        if newTime < 0 {
            newTime = 0
        }
        let time2 = CMTime(seconds: newTime, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        avPlayer.seek(to: time2)
    }
    
    @objc func fastForwardAction(sender: UIButton){
        animateButtonPress(sender)
        guard let avPlayer = self.avPlayer, let currentItem = avPlayer.currentItem else {
            return
        }
        
        guard let duration = currentItem.duration.isIndefinite ? nil : currentItem.duration else {
            return
        }
        let playerCurrentTime = CMTimeGetSeconds(avPlayer.currentTime())
        let totalDuration = CMTimeGetSeconds(duration)
        let fastForwardDuration = Double(UserDefaults.standard.string(forKey: "expDurationFastForward") ?? "10") ?? 10.0
        let newTime = min(playerCurrentTime + fastForwardDuration, totalDuration)
        
        let time2: CMTime = CMTime(seconds: newTime, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        avPlayer.seek(to: time2)
    }
    
    
    /*
     if handler.player.currentItem?.canPlayFastForward ?? false {
         guard let duration  = handler.player.currentItem?.duration else{
             return
         }
         let playerCurrentTime = CMTimeGetSeconds(handler.player.currentTime())
         let totalDuration = CMTimeGetSeconds(duration)
         let newTime = min(playerCurrentTime + handler.playbackSpeedDuration, totalDuration)
         let time2: CMTime = CMTime(seconds: newTime, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
         handler.player.seek(to: time2)
     }
     */
    
    @objc func fullScreenButtonAction(sender: UIButton) {
        print("fullscreenButtonAction:::: \(self.initialPlayerHeight)")

        if isVertical{
            if isFullScreen{
                let playerViewSize = self.avPlayer?.currentItem?.presentationSize ?? .zero
                if (playerViewSize.height > playerViewSize.width){
                    
                    self.isVertical = true
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.65
                    self.appD.restrictRotation = .portrait
                    self.view.backgroundColor = UIColor.ContentBackground()
                    
                }else{
                    self.isVertical = false
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.35
                    self.appD.restrictRotation = .allButUpsideDown
                    self.view.backgroundColor = UIColor.ContentBackground()
                }
                self.playerHeight.constant = initialPlayerHeight
                self.contentNameLabel.superview?.isHidden = false
                isFullScreen = false
            }else{
                isFullScreen = true
                self.playerHeight.constant = UIScreen.main.bounds.height - topPadding - bottomPadding
                self.contentNameLabel.superview?.isHidden = true
            }
        }else{
            if isFullScreen {
                
                let playerViewSize = self.avPlayer?.currentItem?.presentationSize ?? .zero
                if (playerViewSize.height > playerViewSize.width){
                    
                    self.isVertical = true
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.65
                    self.appD.restrictRotation = .portrait
                    
                }else{
                    self.isVertical = false
                    self.initialPlayerHeight = scrnProtraitHeightConst * 0.35
                    self.appD.restrictRotation = .portrait
                }
                
                if #available(iOS 16.0, *) {
                    self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
                    
                } else {
                    UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
                }
                
                self.playerHeight.constant = initialPlayerHeight
                isFullScreen = false
                self.contentNameLabel.superview?.isHidden = false
                
            }else{
                self.appD.restrictRotation = .landscape

                if #available(iOS 16.0, *) {
                    self.requestGeometryUpdate(for: view.window?.windowScene, with: .landscape)
                    self.initialPlayerHeight = scrnProtraitHeightConst > scrnProtraitWidthConst
                                                ? scrnProtraitHeightConst - topPadding - bottomPadding
                                                : scrnProtraitWidthConst
                    self.playerHeight.constant = initialPlayerHeight

                } else {
                    isFullScreen = true
                    UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                }
               
                self.contentNameLabel.superview?.isHidden = true
            }
            UIViewController.attemptRotationToDeviceOrientation()
            sender.isSelected = !sender.isSelected
        }
    }
    
    @IBAction func subtitleButtonAction() {
        guard let player = self.avPlayer, let _ = player.currentItem else{return}
        self.playerState = (self.avPlayer?.isPlaying ?? false) ? MuviPlayerState.play : MuviPlayerState.pause
        let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "subtitles") ?? "Subtitles", message: "", preferredStyle: .actionSheet)
        self.avPlayer?.pause()
        
        let OffSubtitleData = self.muviPlayerData?.subtitleData?.filter({ $0.languageType == "Off"
        })
        
        if OffSubtitleData!.isEmpty {
            var offIndex = SubtitleInfoModel()
            offIndex.languageType = "Off"
            self.muviPlayerData?.subtitleData?.insert(offIndex, at: 0)
        }

        for index in 0 ..< (self.muviPlayerData?.subtitleData?.count)! {
            let alertActionStyle = (self.selectedSubtitleIndex == index) ? UIAlertAction.Style.destructive : UIAlertAction.Style.default
            let alertAction = UIAlertAction(title: self.muviPlayerData?.subtitleData?[index].languageType, style: alertActionStyle) { (alertActions) in
                
                if index == 0 && self.muviPlayerData?.subtitleData?[index].languageType == "Off" {
                    self.removeSubtitles()
                    self.selectedSubtitleIndex = 0
                } else {
                    self.selectedSubtitleIndex = index
                    self.addSubtitles(fileFromLocal: URL(fileURLWithPath: (self.muviPlayerData?.subtitleData?[index].subtitleUrl)!), encoding: .utf8)
                    
                }
                if self.playerState == .play{
                    self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
                }else{
                    self.avPlayer?.pause()
                }
                

            }
            
            alert.addAction(alertAction)
        }
        
        ///alert.popoverPresentationController?.sourceView = self.subtitleButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.subtitleButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
//            self.avPlayer.play()
            self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]

        }))
        //        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: ))
        self.present(alert, animated: true, completion: nil)
    }
    
    @IBAction func multiAudioButtonAction() {
        
        guard let player = self.avPlayer, let item = self.avPlayer?.currentItem else{return}
        let audioTracks = item.offlineAudioTracks
        let alert = UIAlertController(title: "Audio", message: "", preferredStyle: .actionSheet)
        self.playerState = (player.isPlaying) ? .play : .pause
        player.pause()
        //  For selected index, the style is destructive
        for index in 0 ..< audioTracks.count {
            
            let alertActionStyle = (audioTracks[index].isSelected) ? UIAlertAction.Style.destructive : UIAlertAction.Style.default
            
            let alertAction = UIAlertAction(title: audioTracks[index].name, style: alertActionStyle) { (alertActions) in
                
                if self.playerState == .play {
                    self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
                } else {
                    player.pause()
                }
                item.setOfflineMediaTrack(track: audioTracks[index])
            }
            
            alert.addAction(alertAction)
        }
        
        ///alert.popoverPresentationController?.sourceView = self.multiAudioButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.multiAudioButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            if self.playerState == .play {
                self.avPlayer?.rate = self.offlinePlayBackSpeedValueArray[self.offlinePlaybackSpeedMenuSelectedIndex]
            } else {
                player.pause()
            }
        }))
        self.present(alert, animated: true, completion: nil)
        
    }
    
    @objc func panGestureHandler(with sender: UIPanGestureRecognizer) {
        print("panGestureHandler:::::::::::::::::::::::")
        guard let currentView = sender.view else{
            print("View not found")
            return
        }
        var translation = sender.translation(in: currentView)
        
        let location = sender.location(in: currentView)
        let velocity = sender.velocity(in: currentView)
        
        switch sender.state {
        case .began:
            if UIDevice.current.userInterfaceIdiom == .pad {
                translation = CGPoint(x: (velocity.x * 0.1), y: (velocity.y * 0.1))
            }
            let x = abs(translation.x)
            let y = abs(translation.y)
            
            if x < y {
                panGestureDirection = .vertical
                if location.x > currentView.bounds.width / 2 {
                    isVolumeControl = true
                } else {
                    isVolumeControl = false
                }
            } else if x > y {
                panGestureDirection = .horizontal
                self.seekingStart()
            }
            
        case .changed:
            
            switch panGestureDirection {
                
            case .horizontal:
                self.tapGestureAction()
                if avPlayer?.currentTime().seconds == 0 { break }
                sliderSeekTimeValue = panGestureHorizontal(velocity.x)
                playheadChanged(with: self.slider)
            case .vertical:
                panGestureVertical(velocity.y)
            }
            
        case .ended:
            switch panGestureDirection {
            case .horizontal:
                if sliderSeekTimeValue.isNaN { return }
                guard let player = self.avPlayer else {return}
                let cmTim = CMTime(seconds: sliderSeekTimeValue, preferredTimescale: player.currentTime().timescale)
                
                self.avPlayer?.seek(to: cmTim) { xx in
                    self.updatePlayerView()
                }
                self.seekingEnd()
            case .vertical:
                isVolumeControl = false
            }
        default:
            break
        }
    }
    
    
    internal func panGestureVertical(_ velocityY: CGFloat) {
        print("panGestureVertical:::::::::::::::::::::::")
        isVolumeControl ? (volumeSlider.value -= Float(velocityY / 10000)) : (UIScreen.main.brightness -= velocityY / 10000)
    }
    
    internal func panGestureHorizontal(_ velocityX: CGFloat) -> TimeInterval {
        
        
        let value = slider.value
        
        guard let totalDuration = avPlayer?.currentItem?.duration.seconds else{
            return 0
        }
        
        let scaleValue = TimeInterval(velocityX) / 100.0 * (TimeInterval(totalDuration) / 400)
        
        let sliderValue = TimeInterval(value) + scaleValue
        
        slider.setValue(Float(sliderValue), animated: true)
        
        return sliderValue
    }
}

// MARK:- Observe Player with key path & Get Player Tracks
extension PhoenixOfflineExpressPlayViewController{
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        
        switch keyPath ?? "" {
        case "status":
            if let value = change?[.newKey] as? Int, let status = AVPlayerItem.Status(rawValue: value), let item = object as? AVPlayerItem {
                if status == .failed, let error = item.error as NSError?, let underlyingError = error.userInfo[NSUnderlyingErrorKey] as? NSError {
                    
                    print("Error Code: \(underlyingError.code)")
                    print("Error Message: \(underlyingError.localizedDescription)")
                }
                
                if status == .readyToPlay {
                    guard let player = self.avPlayer else { return }
                    self.playbackItemReady(player: player, item: item)
                }
            }
        case "playbackBufferEmpty":
            self.bufferIndicator.startAnimating()
        case "playbackLikelyToKeepUp":
            self.bufferIndicator.stopAnimating()
        case "playbackBufferFull":
            self.bufferIndicator.stopAnimating()
        default:
            break;
        }
    }
    
}

extension PhoenixOfflineExpressPlayViewController: AVPictureInPictureControllerDelegate {
   
    func setupPictureInPicture() {
        do{
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
        }catch{
            print("AudioSessin Playback error occured")
        }
        
        // Ensure PiP is supported by current device.
        if AVPictureInPictureController.isPictureInPictureSupported() {
            
            let avPlayerLayer = playerView.layer.sublayers?.filter{ $0.isKind(of: AVPlayerLayer.self)}.first
            if let playerLayer = avPlayerLayer as? AVPlayerLayer {
                self.appD.pictureInPictureController = AVPictureInPictureController(playerLayer: playerLayer)
                self.appD.pictureInPictureController.delegate = self
            }
        }
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        print(error.localizedDescription)
    }
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        
        // self.removePlaybackObservers(playerItem: avPlayer?.currentItem)
        
        if !appD.pipFromBackground && !maximizePlayer {
            contentNameLabel.text = ""
            self.callVideoLog()
            if self.callVideoLogTimer != nil{
                self.callVideoLogTimer.invalidate()
                self.callVideoLogTimer = nil
            }
            
            self.avPlayer = nil
           // self.appD.pictureInPictureController.delegate = nil
            self.avPlayer?.replaceCurrentItem(with: nil)
        }
        
        appD.pipFromBackground = false
        maximizePlayer = false

    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        appD.prevPlayerContentId = appD.currentPlayerContentId
    }
    
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        
    }
        
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
//        if pipplayerstopped {
//            UIScreen.main.brightness = appD.playerBrightness
//            pipplayerstopped = false
//        }
//        else {
//            MuviPIPVideoPlayer.shared.destroy()
//            UIScreen.main.brightness = appD.deviceBrightness
//        }
    }
        
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {

        if appD.stopPIP {
            shouldPIPStop = true
            appD.stopPIP = false
        }
        if !shouldPIPStop && playerStatus != "complete"{
//            if !((self.appD.topViewController() as? PhoenixOfflineExpressPlayViewController) != nil){
//                print("#pip status => 2")
//                maximizePlayer = true
//                let destination = PhoenixOfflineExpressPlayViewController(nibName: "PhoenixOfflineExpressPlayViewController", bundle: nil)
//                destination.muviPlayerData = self.muviPlayerData
//                destination.maximizePlayer = true
//                destination.modalPresentationStyle = .fullScreen
//                destination.selectedSubtitleIndex = self.selectedSubtitleIndex
//                destination.playerState = (pictureInPictureController.playerLayer.player?.isPlaying ?? true) ? .play : .pause
//                self.appD.restrictRotation = .landscape
//                UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
//                UIViewController.attemptRotationToDeviceOrientation()
//
//                self.appD.topViewController()?.present(self, animated: true){
//                    print("PlayerView Restore: \(self.playerView):::: \(destination.playerView)")
//                }
                
                if !((self.appD.topViewController() as? NonDRMOfflineViewController) != nil){
                    self.maximizePlayer = true
                    self.appD.restrictRotation = .landscape
                    UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                    UIViewController.attemptRotationToDeviceOrientation()
                    self.appD.topViewController()?.present(self, animated: true)
    
                }
                
//            }
            completionHandler(true)
        }else{
            shouldPIPStop = false
            completionHandler(true)
        }

    }
}

extension PhoenixOfflineExpressPlayViewController {
    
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
        
        setupPlayer()
      //  self.playerHeight.constant = scrnProtraitWidthConst
    }
    
}

public struct AVPlayerMediaTrack {
    public var option: AVMediaSelectionOption
    public var group: AVMediaSelectionGroup
    public var name: String
    public var language: String
    public var isSelected: Bool
    
    public func select(for player: AVPlayer) {
        player.currentItem?.select(option, in: group)
    }
}

extension AVPlayerItem{
    
    public var offlineAudioTracks: [AVPlayerMediaTrack] {
        return getTracks(for: .audible)
    }
    
    private func getTracks(for characteristic: AVMediaCharacteristic) -> [AVPlayerMediaTrack] {
        
        guard let group = asset.mediaSelectionGroup(forMediaCharacteristic: characteristic) else {
            return []
        }
        let defaultMedia = self.currentMediaSelection.selectedMediaOption(in: group)
        let options = group.options
        let tracks = options.map { (option) -> AVPlayerMediaTrack in
            let title = option.displayName
            let language = option.extendedLanguageTag ?? "none"
            return AVPlayerMediaTrack(option: option, group: group, name: title, language: language, isSelected: (option.extendedLanguageTag == defaultMedia?.extendedLanguageTag))
        }
        return tracks
    }
    func setOfflineMediaTrack(track: AVPlayerMediaTrack){
        self.select(track.option, in: track.group)
    }
}


extension UILabel{
    func setTime(toTime: TimeInterval){
        var timeFormat: String = "HH:mm:ss"
        if toTime <= 3599{
            timeFormat = "mm:ss"
        }
        let date = Date(timeIntervalSince1970: toTime)
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone.init(secondsFromGMT: 0)
        formatter.dateFormat = timeFormat
        text = formatter.string(from: date)
    }
}
extension UIActivityIndicatorView{
    
    func startAnimating(){
        self.isHidden = false
    }
    
    func stopAnimating(){
        self.isHidden = true
    }
}

enum ExpressPlayViewPanGestureDirection: Int {
    case vertical
    case horizontal
}

#if !targetEnvironment(simulator)
extension PhoenixOfflineExpressPlayViewController: FPSPlaybackDelegate{
  
    
    func playbackManager(_ playbackManager: FPSPlaybackManager, playerReadyToPlay player: AVPlayer) {
        self.avPlayer = player
        guard let currentAVPlayer = self.avPlayer, let currentItem = currentAVPlayer.currentItem else {return}
        self.playbackItemReady(player: currentAVPlayer, item: currentItem)
        self.setUpAVPlayerPallycon()
    }
    
    func playbackManager(_ playbackManager: FPSPlaybackManager, playerCurrentItemDidChange player: AVPlayer) {
        player.usesExternalPlaybackWhileExternalScreenIsActive = true
        
        self.avPlayerLayer = AVPlayerLayer(player: player)
        self.avPlayerLayer?.frame = self.playerView.bounds
        guard let playerLayer = self.avPlayerLayer else {return}
        self.playerView.layer.insertSublayer(playerLayer, below: self.playerControls.layer)
        // setupPictureInPicture()

    }
    
    func playbackManager(_ playbackManager: FPSPlaybackManager, playerFail player: AVPlayer, fpsContent: FPSContent?, error: Error?) {
        
    }
    
}
extension PhoenixOfflineExpressPlayViewController: PallyConFPSLicenseDelegate{
    func fpsLicenseDidSuccessAcquiring(contentId: String) {
        
    }
    
    func fpsLicense(contentId: String, didFailWithError error: Error) {
        
    }
    
}
#endif
