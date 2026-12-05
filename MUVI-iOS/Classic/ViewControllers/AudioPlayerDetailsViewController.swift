//
//  AudioDetailsViewController.swift
//  AudioMagicPlayer
//
//  Created by Muvi on 11/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit
import MediaPlayer
import Alamofire
import Muvi6APISDK
/////
//=======

class AudioPlayerDetailsViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate,ActionBarNavControllerDelegate {
    
    @IBOutlet weak var backImage: UIImageView!
    @IBOutlet weak var audioImage: UIImageView!
    @IBOutlet weak var gradientOverlay: UIImageView!
    
    //@IBOutlet weak var miniviewConstraintstobottom: NSLayoutConstraint!
    var mainPage:String = ""
    var contentListArray:[FeaturedContent] = [FeaturedContent]()
    var APICalledModelObject = Controller()
    var content_uniq_id:String = ""
    var stream_uniq_id:String = ""
    var Episodepermalink:String = ""
    var songName:String = ""
    var imges:String = ""
    var episodeDetailsArray:[EpisodeDetailsModel] = [EpisodeDetailsModel]()
    var UrlArray:String = ""
    var activityIndicator:NVActivityIndicatorView!
    var navController:ActionBarNavController!
    //add by durga
    // download Button
    var downloadButton:ACPDownloadView!
    // Constraint for cast
    var castConstant:NSLayoutConstraint!
    // checking downloading status
    var isDownloading = 0
    // wheather download started or not
    var startedDownloading = false
    // Actual url
    var actualUrl:URL!
    // Update time
    var updateTimer:Timer!
    // Timer check
    var checkTimer:Timer!
    // name of the file
    var fileName:String!
    // my data
    var myData:NSMutableData = NSMutableData()
    // alert view controller
    let alertControllerViewTag: Int = 500
    // title array
    var titles:[DataCellData] = [DataCellData]()
    // current progress
    var downloadProgress:Float!
    // response checker
    let requestIdentifier = "Download Response"
    // movie name
    var movieName = ""
    // play trailer string
    var playTraier:String!
    // is playing from download file check
    var isPlayingFromDownloadedFiles = false
    // check for offline
    var isComingFromOffline = false
    // Variable used for getting count value
    var count = 0
    // Variable used for getting serial number value
    var series_number:String! = "1"
    var user_id:String = ""
    var ac = ""
    var content_types_id = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    // login id check
    var isLogID: Bool = false
    var currentConnectivityType : ConnectivityType?
    var alertUtility = AlertUtility()
    var isAuthorized = 0
    @IBOutlet weak var progressView: UICircularSlider!
    
    @IBOutlet weak var headerMiniImage: UIImageView!
    @IBOutlet weak var headerbackgroundImage: UIImageView!
    @IBOutlet weak var gifImage: UIImageView!
    @IBOutlet weak var miniViewTouchableView: UIView!
    @IBOutlet weak var controlView: UIView!
    @IBOutlet weak var nextFunc: UIButton!
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var previousButton: UIButton!
    @IBOutlet weak var slider: UISlider!
    @IBOutlet weak var sliderEndTime: UILabel!
    @IBOutlet weak var sliderStartTime: UILabel!
    @IBOutlet weak var detailsPageUrl: UILabel!
    @IBOutlet weak var detailsPageTitlw: UILabel!
    
    /// playback speed button
    @IBOutlet weak var playBackSpeedButton: UIButton!
    @IBOutlet weak var miniViewEndTimeLabel: UILabel! 
    @IBOutlet weak var playBackSpeedStackView: UIStackView!
    
    @IBOutlet weak var Audiogenre: UILabel!
    @IBOutlet weak var tableView: UITableView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var permalink:String = ""
    var subView = UIView()
    var sessionId:String = ""
    var name:String = ""
    var posterUrl:String = ""
    var bannerUrl: String = ""
    var story:String = ""
    var genre:String = ""
    var muviUrl:String = ""
    var menuShow = false
    var poster:String = ""
    var videoDurations:String = ""
    var movieUrls:String = ""
    var movie_stream_uniq_id:String = ""
    var muvi_uniq_id:String = ""
    var video_type:String = ""
    var purchase_type = ""
    var listsModelArray:[listsModel] = [listsModel]()
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    // Properties for audioLog
    var startTime = 0.0
    var endTime = 0.0
    var seekTime = 0.0
    var played_length:String = "0.0"
    var playerStatus:String = ""
    var resume_time:String = "0.0"
    var restrict_stream_id:String = "0"
    var is_active_stream_closed: Int = 0
    var is_streaming_restriction:Int = 0
    var log_id:String = "0"
    var content_type = ""
    var log_temp_id = ""
    var isClickDismis = false
    var isMiniView = true
    var seeking = false
    let apiQueue = OperationQueue()

    var controler = Muvi6ApiController()
    var prevAodContentUuid = ""
    var aodAutoPlay = Bool()
    var playerWatchStatus = ""
    var isUserSubscribed = false
    var structureUuid:String?
    var Isparent = ""
    var isPurchasedWhilePlaying = false
    var playContentFromDidSelect = false
    
    var customData = MediaLogCustomData()
    var isPlaylist: Int = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        edgesForExtendedLayout = []
        self.gifImage.tintColor = UIColor.buttonColor()
        AudioPlayerManager.shared.delegate = self
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor.indicatorColor())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        if  UIDevice.current.deviceType == .iPhoneX ||
            UIDevice.current.deviceType == .iPhoneXS ||
            UIDevice.current.deviceType == .iPhoneXSMax ||
            UIDevice.current.deviceType == .iPhoneXR {
            self.subView.frame = CGRect(x: 0, y: UIScreen.main.bounds.size.height + 150, width: UIScreen.main.bounds.size.width, height: 60)//70   145
        }
        else{
            self.subView.frame = CGRect(x: 0, y: UIScreen.main.bounds.size.height + 120 , width: UIScreen.main.bounds.size.width, height: 60)//113
        }
        self.view.addSubview(self.subView)

          navigationController?.navigationBar.backgroundColor = UIColor.clear
       
        if let con = UserDefaults.standard.string(forKey: "audioBannerUrl")
        {
//            if !con.starts(with: "http"){
            if con == "" {
                self.headerbackgroundImage.image = UIImage(named: "default-aod-img")
                self.headerbackgroundImage.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
            }else{
                self.headerbackgroundImage.kf.setImage(with: URL(string: con), placeholder: nil, options: nil, progressBlock: nil, completionHandler: nil)
            }
            
            // self.headerMiniImage.kf.setImage(with: URL(string: con), placeholder: nil, options: nil, progressBlock: nil, completionHandler: nil)
        }
        else
        {
            self.headerbackgroundImage.kf.setImage(with: URL(string: self.bannerUrl), placeholder: nil, options: nil, progressBlock: nil, completionHandler: nil)
           // self.headerMiniImage.kf.setImage(with: URL(string: self.posterUrl), placeholder: nil, options: nil, progressBlock: nil, completionHandler: nil)
        }
        self.headerbackgroundImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
        self.headerbackgroundImage.contentMode = UIView.ContentMode.scaleAspectFill
        
        do {
            try
                 AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
            
        }
        catch {
            debugPrint("Error: \(error)")

        }
       // self.headerMiniImage.layer.cornerRadius = self.headerMiniImage.frame.height / 2
        //self.headerMiniImage.clipsToBounds = true
        
        // Do any additional setup after loading the view.
        self.view.backgroundColor = UIColor.appbackgroundColor()//ContentBackground()
        
        //player return here
        self.initPlaybackTimeViews()
        self.updateButtonStates()
        
        // Listen to the player state updates. This state is updated if the play, pause or queue state changed.
        AudioPlayerManager.shared.addPlayStateChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
            self?.updateButtonStates()
            
            if self?.playerWatchStatus == "complete" {
//                self?.appd.aod_resumeTime = 0.0
            }
            
            let aodResumeTime = self?.appd.aod_resumeTime ?? 0.0
            let cc:Int32  = 600
            
            if aodResumeTime > 0.0 {
                let cmt:CMTime = CMTime(seconds: aodResumeTime, preferredTimescale: cc)
                AudioPlayerManager.shared.seek(toTime: cmt)
            }
            
            self?.updateSongInformation(with: track)
        })
        // Listen to the playback time changed. Thirs event occurs every `AudioPlayerManager.PlayingTimeRefreshRate` seconds.
        AudioPlayerManager.shared.addPlaybackTimeChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in

            self?.updatePlaybackTime(track)
        })
        
        //enable playPause button here
        self.playPauseButton.isEnabled = true
      
        
        //uibarbuttonItem
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"close"), style: .plain, target: self, action: #selector(self.dismissView))
        bakButton.tintColor = UIColor.navBarItemColorChange()
      
        let optionMenu:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"option"), style: .plain, target: self, action: #selector(self.optionMenuFunc))
        
        let clearQueueBtn = UIButton(type: .system)
        clearQueueBtn.frame = CGRect(x: 0, y: 0, width: 80, height: 32)
        clearQueueBtn.setTitle(UserDefaults.standard.string(forKey: "clear_queue") ?? "Clear Queue", for: .normal)
        clearQueueBtn.tintColor = .textColor()
        clearQueueBtn.backgroundColor = .buttonColor()
        clearQueueBtn.titleLabel?.font = UIFont.lblNormal()
        clearQueueBtn.contentEdgeInsets = UIEdgeInsets(top: 0, left: 3.0, bottom: 0, right: 3.0)
        clearQueueBtn.layer.cornerRadius = 5.0
        clearQueueBtn.layer.masksToBounds = true
        clearQueueBtn.addTarget(self, action: #selector(self.clearQueueAction), for: .touchUpInside)
        
        let clearQueueBarBtn = UIBarButtonItem(customView: clearQueueBtn)
        
        self.navigationItem.rightBarButtonItem = clearQueueBarBtn
        
        //Touchable MiniView
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.miniViewTouchableView.addGestureRecognizer(tap)
        
        let tappMainAudioPage:UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissprogressView))
        tappMainAudioPage.delegate = self
        self.view.addGestureRecognizer(tappMainAudioPage)
       
  
        self.navigationItem.leftBarButtonItems = [bakButton]

        if let tblView = self.tableView
        {
            self.tableView.register(UINib(nibName:"AudioTableViewCell",bundle:nil), forCellReuseIdentifier: "AudioTableViewCell")
            self.tableView.register(UINib(nibName:"ListingPageTableViewCell",bundle:nil), forCellReuseIdentifier: "ListingPageTableViewCell")
            
            self.tableView.delegate = self
            self.tableView.dataSource = self
            slider?.setThumbImage(makeCircleWith(), for: .normal)
            slider?.setThumbImage(makeCircleWith(), for: .highlighted)
            self.tableView.reloadData()
            //episode multipart API called here
            if UserDefaults.standard.string(forKey: "Episodepermalink") != ""
            {
                self.selectedIndexPath = Int(UserDefaults.standard.string(forKey: "indexValue")!)!
           
            }
            else if self.appd.myPlayListvalueChecked == "true" || self.appd.myPlayListvalueChecked == "show"
            {
            
            }
        }

        self.nextFunc.setFATitleColor(color: UIColor.textColor())
        self.nextFunc.setFAIcon(icon: .FAstepforward,iconSize: 20.0, forState: .normal)
        self.previousButton.setFATitleColor(color: UIColor.textColor())
        self.previousButton.setFAIcon(icon: .FAstepbackward,iconSize: 20.0, forState: .normal)
     
        self.progressView.isContinuous = true
        self.progressView.minimumTrackTintColor = UIColor.navBarColor()
        self.progressView.maximumTrackTintColor = UIColor.gray
        self.progressView.thumbTintColor = UIColor.clear
        
        self.progressView.addTarget(self, action: #selector(self.progressViewTouchFunc), for: .touchUpInside)
        
       
        
        //activity hide and show 
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
       

        
        //slidet time font color here
        self.sliderStartTime.textColor = UIColor.textColor()
        self.sliderEndTime.textColor = UIColor.textColor()
        
        //set Actionbar In navigationbar controller
        self.navController = (self.navigationController as? ActionBarNavController)
        //self.navController.actionBarDelegate = self
        
        //TapGesture for HideNavigationBar
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.tappedGesture))
        tapGesture.delegate = self
        tapGesture.numberOfTapsRequired = 1
        tapGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapGesture)
        self.isPlay = self.appd.isPlaying
        
        NotificationCenter.default.addObserver(self, selector: #selector(AudioPlayerDetailsViewController.AVPlayerItemDidPlayToEndTime), name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
        // due to seeking problem we have added touchDown action
        self.slider.addTarget(self, action: #selector(sliderTouchDown(sender:)), for: .touchDown)
        self.slider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)

        if let _ = self.tableView {
            self.backImage?.isHidden = true
            //            self.view.backgroundColor = UIColor.appbackgroundColor()
            self.playPauseButton.backgroundColor = UIColor.clear
            self.playPauseButton.tintColor = UIColor.textColor()
            
        }
        else{
            self.playPauseButton.backgroundColor = UIColor.navBarColor()
            self.playPauseButton.tintColor = UIColor.textColor()
        }
       // }
        NotificationCenter.default.addObserver(self, selector: #selector(self.callAudioLogWhilePlayStarts), name: NSNotification.Name(rawValue: "AudioPlayingFromBegining"), object: nil)
        
        /// Miniview end time label
        self.playBackSpeedButton?.isHidden = true
        self.miniViewEndTimeLabel?.isHidden = false
        
        if self.nibName == "AudioMiniView" {
            self.sliderStartTime.isHidden = true
        } else {
            self.sliderStartTime.isHidden = false
        }
        self.gifImage.isHidden = true

        self.playBackSpeedButton?.tintColor = .buttonColor()
        self.playBackSpeedButton?.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        self.miniViewEndTimeLabel?.textColor = UIColor.textColor()
        
        let tintableImage = UIImage(named: "overlay_grad")?.withRenderingMode(.alwaysTemplate)
        self.gradientOverlay.image = tintableImage
       
        self.gradientOverlay.tintColor = .appbackgroundColor()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption), name: AVAudioSession.interruptionNotification, object: nil)
    }

    @objc func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
            let interruptionTypeRawValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
            let interruptionType = AVAudioSession.InterruptionType(rawValue: interruptionTypeRawValue) else {
            return
        }

        switch interruptionType {
        case .began:
            self.appd.timerObj?.invalidate()
            self.appd.isPlaying = false
            self.isPlay = false
            self.playPauseButton.setFATitleColor(color: UIColor.buttonColor())
            self.playPauseButton.setImage(UIImage(named: "playcircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
            self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            self.playPauseButton.setFAIcon(icon: .FAPlaycircle, iconSize : 40.0, forState: .normal)
            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.appd.aod_resumeTime = self.endTime
            self.callAudioLogs(watchStatus: "half_play", false)
            AudioPlayerManager.shared.pause()
            
        case .ended:
            self.appd.isPlaying = true
            self.isPlay = true
            self.playPauseButton.setFATitleColor(color: UIColor.buttonColor())
            self.playPauseButton.setImage(UIImage(named: "playcircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
            self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            AudioPlayerManager.shared.play()
            
        default:
            print("----- UNKNOWN")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
    }
    @objc open func callAudioLogWhilePlayStarts(){
        //       if Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)) == 0.0   {
        //            self.log_id = "0"
        //            print("video log calling: start")
        //            self.callAudioLogs("start", false)
        //       }
        //       self.appd.timerObj?.invalidate()
        //       self.appd.timerObj = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
        print("called here deleagte")
        AudioPlayerManager.shared.delegate = self
    }
    
    @objc func clearQueueAction() {
        self.appd.timerObj?.invalidate()
        isClickDismis = true
        self.startTime = self.appd.strtTime
        self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
        let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
        if Float((AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()) ?? 0) >= totalaudioDurationInseconds {
            self.is_active_stream_closed = 1
            self.callAudioLogs(watchStatus: "complete", false)
        }
        else{
            self.is_active_stream_closed = 1
            self.callAudioLogs(watchStatus: "half_play", false)
        }
        if UserDefaults.standard.string(forKey: "Episodepermalink") != ""
        {
            self.episodeDetailsArray.removeAll()
            
        }
        else if self.appd.myPlayListvalueChecked == "true"
        {
            self.appd.myPlayListName.removeAll()
            
        }
        else if self.appd.myPlayListvalueChecked == "show"
        {
            self.appd.listsModelArray.removeAll()
            
        }
        
        self.appd.currentQueue.removeAll()
        self.appd.videoUrl.removeAll()
        
        self.appd.currentList.removeAll()
        self.appd.currentListTitles.removeAll()
        self.episodeDetailsArray.removeAll()
        self.appd.myPlayListName.removeAll()
        self.appd.listsModelArray.removeAll()
        
        self.appd.selectedIndex = 0
        AudioPlayerManager.shared.stop()
        AudioPlayerManager.shared.stop(clearQueue: true)
        self.playPauseButton.isEnabled = false
        self.nextFunc.isEnabled = false
        self.previousButton.isEnabled = false
        self.nextFunc.alpha = 0.6
        self.previousButton.alpha = 0.6
        self.appd.playRestartedAfterClearQueue = true
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        //appd.selectedAudioIndex = -1
        self.dismiss(animated: false, completion: nil)
    }
    
    func actionBarDropDownChosenItem(_ chosenItem: String!) {
        
        self.navController.hideDropDownMenu()
        
        if chosenItem == UserDefaults.standard.string(forKey: "clear_queue")
        {
            
            self.appd.timerObj?.invalidate()
            isClickDismis = true
            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
            if Float((AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds())!) >= totalaudioDurationInseconds {
                self.is_active_stream_closed = 1
                self.callAudioLogs(watchStatus: "complete", false)
            }
            else{
                self.is_active_stream_closed = 1
                self.callAudioLogs(watchStatus: "half_play", false)
            }
            if UserDefaults.standard.string(forKey: "Episodepermalink") != ""
            {
                self.episodeDetailsArray.removeAll()
            
            }
            else if self.appd.myPlayListvalueChecked == "true"
            {
                self.appd.myPlayListName.removeAll()
            
            }
            else if self.appd.myPlayListvalueChecked == "show"
            {
                self.appd.listsModelArray.removeAll()
          
            }
            
            self.appd.currentQueue.removeAll()
            self.appd.videoUrl.removeAll()
         
            self.appd.currentList.removeAll()
            self.appd.currentListTitles.removeAll()
            self.episodeDetailsArray.removeAll()
            self.appd.myPlayListName.removeAll()
            self.appd.listsModelArray.removeAll()
      
            self.appd.selectedIndex = 0
            AudioPlayerManager.shared.stop()
            AudioPlayerManager.shared.stop(clearQueue: true)
            self.playPauseButton.isEnabled = false
            self.nextFunc.isEnabled = false
            self.previousButton.isEnabled = false
            self.nextFunc.alpha = 0.6
            self.previousButton.alpha = 0.6
            self.appd.playRestartedAfterClearQueue = true
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
            self.dismiss(animated: false, completion: nil)
        }
    }
    
    //MARK:- This method called when player ends
    @objc func AVPlayerItemDidPlayToEndTime(){
        self.appd.isSelectFromQueue = false
        print("video log calling: Complete")
        self.appd.timerObj?.invalidate()
        self.endTime = Float64(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)
        self.callAudioLogs(watchStatus: "complete", false)
        playerWatchStatus = "complete"
        
        if self.appd.currentQueue.count > 1 && self.appd.currentIndex < self.appd.currentQueue.count - 1{
            self.appd.currentIndex += 1
            self.aodAutoPlay = true
            self.updateTracks()
        } else {
            self.stopAndHideAudioPlayer()
        }
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
    }
    

    func randomString(length: Int) -> String {
        
        let letters : NSString = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let len = UInt32(letters.length)
        
        var randomString = ""
        
        for _ in 0 ..< length {
            let rand = arc4random_uniform(len)
            var nextChar = letters.character(at: Int(rand))
            randomString += NSString(characters: &nextChar, length: 1) as String
        }
        
        return randomString
    }

    // This method we called when seeking began
    @objc func sliderTouchDown(sender: UISlider) {
        // api call
        print("seeking began:: \(String(describing: self.appd.timerObj))")
        self.appd.timerObj?.invalidate()
        self.startTime = self.appd.strtTime
        self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
        let callAudio = BlockOperation{
            self.callAudioLogs(watchStatus: "half_play", false)
        }
        apiQueue.addOperation(callAudio)
    }
    
   @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                break;
            case .moved:
                break;
            case .stationary:
                break;
            case .ended:
                guard let _newProgress = self.progressView?.value else {
                    return
                }
                //AudioPlayerManager.shared.seek(toProgress: _newProgress)
            default:
                break
            }
        }
    }
    @objc func dismissprogressView()
    {
        self.navController.hideDropDownMenu()
    }
    
   @objc func optionMenuFunc()
    {

        if self.menuShow == false
        {
            UserDefaults.standard.set("yes", forKey: "player")
            UserDefaults.standard.synchronize()
            
            var optionMenus: [String] = [String]()
            optionMenus.append(UserDefaults.standard.string(forKey: "clear_queue") ?? "Clear Queue")
            self.navController.setMenuList(optionMenus)
            self.navController.showDropDownMenu()
            self.navController.actionBarDelegate = self
            self.menuShow = true
        }
        else
        {
            self.navController.hideDropDownMenu()
            self.menuShow = false
        }

    }
    

     func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.menuShow == true{
            return true
        }
        return false
    }
    
    @objc func tappedGesture()
    {
        self.navController.hideDropDownMenu()
        self.menuShow = false
    }
    
    //called when no AudioUrl found for content
   @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
      
    }
    
    @objc func hideMiniView()
    {
        
        AudioPlayerManager.shared.stop()
    }
    
    @objc func dismissKeyboard()
    {
        let def = UserDefaults.standard
        
        def.setValue(self.appd.posterUrl, forKey: "posterUrl")
        def.setValue(self.appd.audioBannerUrl, forKey: "audioBannerUrl")
        def.setValue(self.appd.nameAudioPlaerPage, forKey: "name")
        if self.genre == "null"
        {
            def.setValue("", forKey: "genre")
        }else{
            def.setValue(self.genre, forKey: "genre")
        }
        def.setValue("true", forKey: "comingNow")
        def.set(self.Episodepermalink, forKey: "Episodepermalink")
        def.set(self.selectedIndexPath, forKey: "indexValue")
        
        def.synchronize()
        
        let initialViewCotroller = AudioPlayerDetailsViewController(nibName: "AudioDetailsWithTableView", bundle: nil)
        
        initialViewCotroller.miniViewComeing = "no"
        
        
//        let transition = CATransition()
//        transition.duration = 0.3
//        transition.type = CATransitionType.push
//
//        transition.subtype = CATransitionSubtype.fromTop
//        view.window!.layer.add(transition, forKey: kCATransition)
//        view.window!.layer.backgroundColor = UIColor.appbackgroundColor().cgColor
        
        let navBAr = ActionBarNavController(rootViewController: initialViewCotroller)
//        let navBAr = UINavigationController(rootViewController: initialViewCotroller)
        navBAr.modalPresentationStyle = .fullScreen
        self.present(navBAr, animated: true, completion: nil)
        
//        let navBAr = ActionBarNavController(rootViewController: initialViewCotroller)
//        navBAr.modalPresentationStyle = .custom
//        let transition = TransitionDelegate()
//        navBAr.transitioningDelegate = transition
//        present(navBAr, animated: true)

    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if(touch.view!.isDescendant(of: self.playPauseButton))
        {
            return false
        }
        if self.miniViewComeing == "no"{
             if (touch.view!.isDescendant(of: self.tableView))
            {
                return false
            }
        }
        else{
            return true
        }
        return true
    }
    
    @objc func searchFunc()
    {
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        let destination = SearchViewController(nibName: "SearchViewController", bundle: nil)
        
        if let con = UserDefaults.standard.string(forKey: "posterUrl")
        {
            destination.posterUrl = con
        }
        
        if let con = UserDefaults.standard.string(forKey: "name")
        {
            destination.name = con
        }
        
        if let con = UserDefaults.standard.string(forKey: "genre")
        {
            destination.genre = con
        }
        self.navigationController?.pushViewController(destination, animated: true)
//        let navBAr = ActionBarNavController(rootViewController: destination)
//         navBAr.modalPresentationStyle = .fullScreen
//        self.present(navBAr, animated: false, completion: nil)
        
    }
    
    var miniViewComeing:String = ""
    
    @objc func dismissView()
    {
        if !AudioPlayerManager.shared.isPlaying(){

            isClickDismis = true
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
            if AudioPlayerManager.shared.currentTrack != nil{
                if Float((AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds())!) >= totalaudioDurationInseconds {
                    self.is_active_stream_closed = 1
                    self.callAudioLogs(watchStatus: "complete", false)
                }
                else{
                    self.is_active_stream_closed = 1
                    self.callAudioLogs(watchStatus: "half_play", false)
                }
            }
            do {
                try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                // Where self.session is AVAudioSession. You should do it with do-catch to good error catching.
                MPNowPlayingInfoCenter.default().nowPlayingInfo = [:]

            } catch {
                debugPrint("Error: \(error)")
            }

            // MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        }
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        
        self.dismiss(animated: true, completion: nil)
        
    }
    deinit {
        // Stop listening to the callbacks
        AudioPlayerManager.shared.removePlayStateChangeCallback(self)
        AudioPlayerManager.shared.removePlaybackTimeChangeCallback(self)
    }
    
    func initPlaybackTimeViews() {
        self.slider.value = 0.0
        self.slider.maximumValue = 1.0
        self.sliderStartTime.text = "0:00"
        self.sliderEndTime.text = "0:00"
        
        self.slider.maximumTrackTintColor = UIColor.gray
        self.slider.minimumTrackTintColor = UIColor.textColor()
        self.slider.tintColor = UIColor.textColor()
       
    }
    
    func updateButtonStates() {
       
        self.previousButton.isEnabled = AudioPlayerManager.shared.canRewind()
        self.navigationController?.navigationBar.tintColor = UIColor.white
       
        if self.appd.currentQueue.count > 0 && self.appd.currentQueue.count > self.appd.currentIndex  {
            self.title = self.appd.currentQueue[self.appd.currentIndex].name
            
        }
       // self.title = self.appd.currentQueue[self.appd.currentIndex].name
        if self.miniViewComeing == "no"
        {
            
            self.playPauseButton.setFATitleColor(color: UIColor.textColor())
            if AudioPlayerManager.shared.isPlaying() {
                self.playPauseButton.setImage(UIImage(named: "pausecircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
                self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
               // self.playPauseButton.setFAIcon(icon: .FAPauseCirle, iconSize: 40.0, forState: .normal)
            }else{
                self.playPauseButton.setImage(UIImage(named: "playcircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
                self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
               // self.playPauseButton.setFAIcon(icon: .FAPlaycircle, iconSize: 40.0, forState: .normal)
            }
            
            //self.slider.setThumbImage(UIImage(named:"slider"), for: .normal)
            
            
        }else{
            
            
            self.playPauseButton.setFATitleColor(color: UIColor.textColor())
            if AudioPlayerManager.shared.isPlaying() {
                self.playPauseButton.setImage(UIImage(named: "pausecircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
                self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
               // self.playPauseButton.setFAIcon(icon: .FAPauseCirle, iconSize: 40.0, forState: .normal)
            }else{
                self.playPauseButton.setImage(UIImage(named: "playcircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
                self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
               // self.playPauseButton.setFAIcon(icon: .FAPlaycircle, iconSize: 40.0, forState: .normal)
            }
            self.slider.setThumbImage(UIImage(), for: .normal)
        }
        
        if self.appd.currentQueue.count > 1
        {
            
            if self.appd.currentIndex == self.appd.currentQueue.count - 1
            {
                self.nextFunc.isEnabled = false
                self.nextFunc.alpha = 0.6
            }
            else
            {
                self.nextFunc.isEnabled = true
                self.nextFunc.alpha = 1.0
                self.nextFunc.setFATitleColor(color: UIColor.textColor())
                self.nextFunc.setFAIcon(icon: .FAstepforward, iconSize: 20.0, forState: .normal)
            }
            if self.appd.currentIndex == 0
            {
                self.previousButton.isEnabled = false
                self.previousButton.alpha = 0.6
            }
            else
            {
                self.previousButton.isEnabled = true
                self.previousButton.alpha = 1.0
            }
            
        }
            
        else{
            self.nextFunc.isEnabled = false
            self.previousButton.isEnabled = false
            self.nextFunc.alpha = 0.6
            self.previousButton.alpha = 0.6
        }
        
    }
    

    var notPlaying: Bool = false
    func updateSongInformation(with track: AudioTrack?) {
        
        if self.appd.currentIndex >= self.appd.currentQueue.count
        {
            return
        }
        
        self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
        self.detailsPageTitlw?.text = self.appd.currentQueue[self.appd.currentIndex].name
       // self.Audiogenre.text = self.appd.genre
        self.appd.posterUrl = self.appd.currentQueue[self.appd.currentIndex].posterUrl
        var posterURL = URL(string: self.appd.currentQueue[self.appd.currentIndex].bannerUrl)
        if !self.appd.currentQueue[self.appd.currentIndex].posterUrl.starts(with: "http"){
            posterURL = URL(fileURLWithPath: self.appd.currentQueue[self.appd.currentIndex].bannerUrl)
        }
        if (self.appd.currentQueue[self.appd.currentIndex].bannerUrl) == ""{
            self.headerbackgroundImage.image = UIImage(named: "default-aod-img")
            self.headerbackgroundImage.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
        }else{
        self.headerbackgroundImage.kf.setImage(with: posterURL, placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
            self.headerbackgroundImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.headerbackgroundImage.contentMode = UIView.ContentMode.scaleAspectFill
        }
        }
        //        self.headerMiniImage.kf.setImage(with: URL(string: self.appd.currentQueue[self.appd.currentIndex].posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
        //
        //        }
        print("CQ Count: \(self.appd.currentQueue.count), Current Index: \(self.appd.currentIndex), Current Text: \(self.appd.currentQueue[self.appd.currentIndex].name)")
        
        // self.artistLabel?.text = "\((track?.nowPlayingInfo?[MPMediaItemPropertyArtist] as? String) ?? "-")"
        
        print("infofofo:- \(String(describing: track?.nowPlayingInfo?[MPMediaItemPropertyTitle]))")
        print("Url: \(String(describing: track?.playerItem))")
        
        self.updatePlaybackTime(track)
        
        self.nextFunc.isEnabled = ((self.appd.currentIndex == self.appd.currentQueue.count - 1) ? false: true)
        
        self.previousButton.isEnabled = ((self.appd.currentIndex == 0) ? false: true)
        
        if AudioPlayerManager.shared.isPlaying()
        {
            self.appd.isPlaying =  true
            if self.appd.isRestarted{
                self.appd.isRestarted = false
            }
            if self.appd.playRestartedAfterClearQueue{
                self.appd.playRestartedAfterClearQueue = false
            }
            
            if self.appd.isSelectFromQueue || self.appd.playAllPlayList{
                
                if track != nil
                {
                    
                    self.appd.isSelectFromQueue = false
                    self.appd.playAllPlayList = false
                    
                }
            }
            
            
        }
//        if AudioPlayerManager.shared.isPlaying() == false{
//
//            if self.nextFunc.isSelected || self.previousButton.isSelected
//            {
//                self.nextFunc.isSelected = false
//                self.previousButton.isSelected = false
//            }
//            else
//            {
//
//                if self.appd.currentIndex < self.appd.currentQueue.count - 1
//                {
//
//                    if self.appd.isSelectFromQueue || self.appd.playAllPlayList{
//
//                        return
//                    }
//
//                    if !self.appd.isPlaying
//                    {
//                        return
//                    }
//                    if !self.isPlay
//                    {
//                        return
//                    }
//                    if track != nil
//                    {
//                        if self.appd.isRestarted{
//                            AudioPlayerManager.shared.play()
//                            return
//                        }
//                        if self.appd.playRestartedAfterClearQueue{
//                            AudioPlayerManager.shared.play()
//                            return
//                        }
//                        self.appd.currentIndex += 1
//                        print("index: \(self.appd.currentIndex)")
//                        let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
//                        self.appd.content_uniq_id = currentTrack.uniq_id
//                        self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
//
//                        self.appd.isPlaying = false
//                        AudioPlayerManager.shared.stop()
//
//                        self.isContentAuthorized()
//                    }
//
//
//                }
//
//
//            }
//
//        }
        
    }

    func updateTracks(){
        if self.appd.currentIndex <= self.appd.currentQueue.count - 1{
            if (self.appd.isSelectFromQueue || self.appd.playAllPlayList) && !playContentFromDidSelect{
                return
            }

            let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
            self.appd.content_uniq_id = currentTrack.uniq_id
            self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
            self.appd.isPlaying = false
            AudioPlayerManager.shared.stop()
            
            if self.appd.adminPlaylistPlayall{
                self.getVideoDetails()
            }
            else{
                self.isContentAuthorized(isFromUpdateTracks: true)
            }
        }
    }
    
    func updatePlaybackTime(_ track: AudioTrack?) {
        self.sliderStartTime.text = track?.displayablePlaybackTimeString() ?? "0:00"
        //        self.sliderEndTime.text = track?.displayableDurationString() ?? "0:00"
        self.sliderEndTime.text = (UserDefaults.standard.integer(forKey: "is_playbackspeed_enabled") == 1) ? (track?.displayableTimeLeftString() ?? "0:00") : (track?.displayableDurationString() ?? "0:00")
      
        self.miniViewEndTimeLabel?.text = track?.displayableTimeLeftString() ?? "0:00"
        
        self.slider.value = track?.currentProgress() ?? 0
        self.progressView.value = track?.currentProgress() ?? 0
        if self.tableView != nil {
            slider?.setThumbImage(makeCircleWith(), for: .normal)
            slider?.setThumbImage(makeCircleWith(), for: .highlighted)
            
        }
       
        let infoCenter = MPNowPlayingInfoCenter.default()
        infoCenter.nowPlayingInfo?[MPNowPlayingInfoPropertyPlaybackRate] = 0.0
        infoCenter.nowPlayingInfo?[MPNowPlayingInfoPropertyElapsedPlaybackTime] = track?.currentTimeInSeconds()
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    //func here
    var isPlay:Bool = false
    @IBAction func playPauseFunc(_ sender: Any) {
        if AudioPlayerManager.shared.isPlaying() {
            self.appd.timerObj?.invalidate()
            self.appd.isPlaying = false
            self.isPlay = false
            self.playPauseButton.setFATitleColor(color: UIColor.buttonColor())
            self.playPauseButton.setImage(UIImage(named: "playcircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
            self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            self.playPauseButton.setFAIcon(icon: .FAPlaycircle, iconSize : 40.0, forState: .normal)
            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.appd.aod_resumeTime = self.endTime
            print("video log calling: pause")
            self.callAudioLogs(watchStatus: "half_play", false)

            AudioPlayerManager.shared.pause()
        }
        else {
            print("------- self.appd.aod_resumeTime", self.appd.aod_resumeTime)
            self.appd.isPlaying = true
            self.isPlay = true
            self.playPauseButton.setFATitleColor(color: UIColor.buttonColor())
            self.playPauseButton.setImage(UIImage(named: "playcircle")?.withRenderingMode(.alwaysTemplate), for: .normal)
            self.playPauseButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            // self.playPauseButton.setFAIcon(icon: .FAPlaycircle,iconSize : 40.0, forState: .normal)
            print("video log calling: play")
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)

            AudioPlayerManager.shared.play()
        }
      
        //AudioPlayerManager.shared.togglePlayPause()
    }
    
    @IBAction func nextFunc(_ sender: Any) {
        self.nextTrack()
    }
    
    @IBAction func preFunc(_ sender: Any) {
        self.previousTrack()
    }
    
    public func nextTrack() {
        if self.appd.currentIndex < self.appd.currentQueue.count - 1
        {
            self.appd.currentIndex += 1
            //self.selectedIndexPath += 1
            self.nextFunc?.isSelected = true
            self.nextFunc?.setFATitleColor(color: UIColor.textColor())
            self.nextFunc?.setFAIcon(icon: .FAstepforward, forState: .normal)
            self.aodAutoPlay = true
            self.updateTracks()
        }
    }
    
    public func previousTrack() {
        if (self.appd.currentIndex >= 1)
        {
            self.appd.currentIndex -= 1
            // self.selectedIndexPath -= 1
            self.nextFunc?.isSelected = true
            self.aodAutoPlay = true
            self.updateTracks()
        }
    }
    
    @objc func progressViewTouchFunc()
    {

    }
    
    @IBAction func sliderFunc(_ sender: Any) {
        
        guard let _newProgress = self.slider?.value else {
            return
        }
        
        AudioPlayerManager.shared.seek(toProgress: _newProgress)
    }
    
    @IBAction func hideDetailsPageFunc(_ sender: Any) {
        
        self.dismiss(animated: false, completion: nil)
        
    }
    override func viewWillAppear(_ animated: Bool) {
        AudioPlayerManager.shared.delegate = self
        self.navigationController?.navigationBar.tintColor = UIColor.white
        self.navigationController?.navigationBar.isTranslucent = true
         navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        self.detailsPageTitlw.textColor = UIColor.textColor()
        self.Audiogenre.textColor = UIColor.textColor()
        
        self.sliderStartTime.text = AudioPlayerManager.shared.currentTrack?.displayablePlaybackTimeString() ?? "0:00"

        self.sliderEndTime.text = AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0:00"

        self.slider.value = AudioPlayerManager.shared.currentTrack?.currentProgress() ?? 0
//        self.timeLabel?.text = AudioPlayerManager.shared.currentTrack?.displayableTimeLeftString()
//        self.timeLabel?.font = UIFont.defaultFont().withSize(12)
//        self.timeLabel?.textColor = UIColor.TextColor().withAlphaComponent(0.5)
        self.detailsPageTitlw.text = self.appd.nameAudioPlaerPage//self.name
       // self.Audiogenre.text = self.genre
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.miniViewTouchableView.addGestureRecognizer(tap)
        self.miniViewTouchableView.backgroundColor = UIColor.appbackgroundColor()
        self.title = self.appd.nameAudioPlaerPage
        print("gggg:- \(self.genre)")
        
        if isPurchasedWhilePlaying {
            print(self.appd.isSelectFromQueue, self.appd.playAllPlayList)
            //self.isContentAuthorized(isFromUpdateTracks: true)
            isPurchasedWhilePlaying = false
            playContentFromDidSelect = true
            updateTracks()
        }
    }
    
    //tableView outler and func sritten here
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
         return self.appd.currentQueue.count

    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
       
        let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell
            cell.selectionStyle = .none
        cell.downloadCompleteButton.isHidden = true
        cell.songName.font = UIFont.lblNormal().withSize(15)
    
        if self.appd.currentQueue[indexPath.row].posterUrl == "" {
            cell.images.backgroundColor = UIColor.gray
            cell.images.contentMode = .scaleAspectFill
//        cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
//                cell.images.backgroundColor = UIColor.gray
//                cell.images.contentMode = .scaleAspectFill
//            })
            
        } else {
//            if self.appd.currentQueue[indexPath.row].posterUrl.contains("/var/mobile/Containers/Data/Application"){
//
//                cell.images.image = UIImage(contentsOfFile: self.appd.currentQueue[indexPath.row].posterUrl)
//                cell.images.backgroundColor = UIColor.gray
//                cell.images.contentMode = .scaleAspectFill
//
//            } else {
//                cell.images.kf.setImage(with: URL(string: self.appd.currentQueue[indexPath.row].posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
//                    if let error = error {
//
//                        print("Error: \(error)")
//                        cell.images.backgroundColor = UIColor.gray
//
//                    }
//                    else if image != nil {
//                        cell.images.backgroundColor = UIColor.clear
//                        cell.images.contentMode = .scaleAspectFill
//                    }
//                })
//            }
            if self.appd.currentQueue[indexPath.row].posterUrl == "" {
                
                cell.images.image = UIImage(contentsOfFile: self.appd.currentQueue[indexPath.row].posterUrl)
                cell.images.backgroundColor = UIColor.gray
                cell.images.contentMode = .scaleAspectFill
                
            } else {
                cell.images.kf.setImage(with: URL(string: self.appd.currentQueue[indexPath.row].posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        cell.images.backgroundColor = UIColor.gray
                        
                    }
                    else if image != nil {
                        cell.images.backgroundColor = UIColor.clear
                        cell.images.contentMode = .scaleAspectFill
                    }
                })
            }
        }
        
        cell.songName.text = self.appd.currentQueue[indexPath.row].name
        //cell.songName.text = self.appd.currentQueue[self.appd.currentIndex].name
       //cell.ganre.text = self.appd.currentQueue[indexPath.row].cast
      //  cell.songName.textColor = UIColor.buttonColor()
        if  indexPath.row == self.appd.currentIndex {
            cell.songName.textColor = UIColor.buttonColor()
            cell.ganre.textColor = UIColor.buttonColor()
        }else{
            cell.songName.textColor = UIColor.textColor()
            cell.ganre.textColor = UIColor.textColor()
        }
        cell.optionButton.isHidden = true
        cell.bottomView.isHidden = false
        cell.images.clipsToBounds = true
        //if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            
            cell.downloadButton.isHidden = true
//        }
//        else{
//
//            if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1" {
//                 cell.downloadButton.isHidden = true
//
//                }
//        }
        return cell
    }
    
    var selectedIndexPath:Int = 0
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.aodAutoPlay = false
        
        if appd.aodPlaying {
            appd.aodNextContentSelected = true
        }
        
        if self.appd.isComingFromOffline && !self.isInternetAvailable{
            return
        }
        self.selectedIndexPath = indexPath.row
        
        self.appd.currentIndex = indexPath.row
        self.appd.isSelectFromQueue = true
        self.appd.playAll = false
      
         self.appd.selectedIndex = indexPath.row
        self.appd.content_uniq_id =  self.appd.currentQueue[indexPath.row].uniq_id
        self.appd.stream_uniq_id =  self.appd.currentQueue[indexPath.row].movieStreamUniqID
        self.appd.nameAudioPlaerPage = self.appd.currentQueue[indexPath.row].name
        self.content_types_id = self.appd.currentQueue[indexPath.row].content_types_id

        print("Content uniq id, Stream_uniq_id: \((self.appd.content_uniq_id, self.appd.stream_uniq_id))")
        
        self.tableView.reloadData()
        
        AudioPlayerManager.shared.stop(clearQueue: true)
        if self.isInternetAvailable{
            playContentFromDidSelect = true
            updateTracks()
            //self.isContentAuthorized(isFromUpdateTracks: true)
        }else {
            self.activityIndicator.stopAnimating()
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func isContentAuthorized(isFromUpdateTracks: Bool = false) {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.activityIndicator.startAnimating()
            
            self.user_id = UserDefaults.standard.string(forKey: "id") ?? ""
            self.muvi_uniq_id = self.appd.currentQueue[self.appd.currentIndex].movieStreamID
           
            if self.appd.multipartUUIDDict.count == 3 {
                self.appd.multipartUUIDDict[2] = self.muvi_uniq_id
                Isparent = "1"
            }
            else if self.appd.multipartUUIDDict.count == 2 {
                self.appd.multipartUUIDDict[1] = self.muvi_uniq_id
                Isparent = "1"
            }
            
            ApiGateway.shared.isContentAuthorized(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", contentUuid: self.appd.currentQueue[self.appd.currentIndex].movieStreamID, languageCode: "en", countryCode: "IN") { output, error in
                DispatchQueue.main.async {
                   
                    if let output = output {
                        self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                       
                        //Already purchased the content
                        if self.isAuthorized == 1{
                            self.playContentFromDidSelect = false
                            self.getVideoDetails()
                        }
                        
                        //Content is not purchased
                        else if self.isAuthorized == 0 || self.isAuthorized == 2{
                            let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                            
                            if monetizationMethods?.count ?? 0 > 0 {
                                let monetizationCode:[String] = monetizationMethods?.map({ return $0.monetizationCode
                                }) as! [String]
                                
                                for code in monetizationCode {
                                    if code == "subscription" {
                                        self.isUserSubscribed = false
                                        if isFromUpdateTracks == true {
                                            self.isPurchasedWhilePlaying = true
                                        }
                                        
                                        UserDefaults.standard.set("false", forKey: "subscribed")
                                        self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.", code: 0)
                                        
                                        return
                                    }
                                    
                                    else if code == "ppv" {
                                        self.isUserSubscribed = true
                                        UserDefaults.standard.set("true", forKey: "subscribed")
                                        if isFromUpdateTracks == true {
                                            self.isPurchasedWhilePlaying = true
                                        }
                                        self.callppvListApi()
                                        
                                        return
                                    }
                                }
                            }
                            
                            //self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                            //completion?(self.appd.currentQueue[self.appd.currentIndex].movieStreamID)
                        }
                        
                    } else if let error = error {
                            self.activityIndicator.stopAnimating()
                            if let con = UserDefaults.standard.string(forKey: "error_data_fetching"){
                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            } else {
                                self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            }
                    }
                }
            }
        }
        
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
            self.activityIndicator.stopAnimating()
        }
    }
    
    func callppvListApi(){

        var countryCode = "IN"
        
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
       
        var ppvPlanListInput : PpvPlanListInput!
       
        if self.Isparent == "0" || self.Isparent == ""{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.appd.multipartUUIDDict[0] ?? "", contentType: 2, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {

                        self.activityIndicator.stopAnimating()
                        self.appd.unsubscribedPPVPlans.removeAll()
                        self.appd.subscribedPPVPlans.removeAll()
                        let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                  
                        if self.Isparent == "0" || self.Isparent == "" {
                            for ppvPlan in ppvPlanList{
                                let unsubscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 0}
                                let subscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 1}
                                var subscribedPlanArr = [PPVPlanListModel]()
                                var unSubscribedPlanArr = [PPVPlanListModel]()
                                
                                if unsubscribePpvPlans!.count > 0{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if subscribePpvPlans!.count > 0{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                    
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subscribedPlanArr.count > 0{
                                    self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                            }
                        }
                    
                        if self.Isparent == "1"{
                            let levelDict = self.getLevelStructure(structureUuid: self.appd.selectedStructureUUID)
                            
                            //--Anu
                            var levelType = [Int:String]()
                            if levelDict.count == 2 {
                                levelType[0] = "_show"
                                levelType[1] = "_episode"
                            }
                            else if levelDict.count == 3 {
                                levelType[0] = "_show"
                                levelType[1] = "_season"
                                levelType[2] = "_episode"
                            }
                            for ppvPlan in ppvPlanList{
                                let parentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 0}
                                let parentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 1}
                                let subParentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 0}
                                let subParentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 1}
                                let childUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 0}
                                let childSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 1}
                               
                                var subscribedPlanArr = [PPVPlanListModel]()
                                var unSubscribedPlanArr = [PPVPlanListModel]()
                                
                                if parentUnsubPpvPlans!.count > 0 && levelDict[0] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[0] ?? "_show") + "_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[0] ?? "_show") + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[0] ?? "_show") + "_sub"
                                    
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[0] ?? "_show") + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_sub"
                                   
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_unsub"
                                  
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_sub"
                                   
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subscribedPlanArr.count > 0{
                                    self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                            }
                        }
                            
                       self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                } else if let error = error {
                        self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
//    {
//
//        if self.content_types_id == "5"{
//            self.purchase_type = "show"
//        }else{
//            self.purchase_type = "episode"
//        }
//        self.activityIndicator.startAnimating()
//
//        ApiGateway.shared.isContentAuthorized(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", contentUuid: self.appd.currentQueue[self.appd.currentIndex].movieStreamID) { (output, error) in
//            self.activityIndicator.stopAnimating()
//            if let output = output {
//                self.isAuthorized = output.data?.isContentAuthorized?.authorized ?? 0
//                if self.isAuthorized == 1{
//                    self.getVideoDetails()
//                }else{
//                    self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code: 0)
//                }
//            } else {
//                if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
//                {
//                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                }else{
//                    self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                }
//            }
//        }
//    }
    
    func getPurchaseDetails(title:String, desc:String,code:Int){
        
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
       
    }
    
    //=====
    
    // checking monetization details
    func GetMonetizationDetails(title:String, desc:String,code:Int){
        self.activityIndicator.startAnimating()
        
        _ = UserDefaults.standard
        
        var is_a_guestuser = ""
        var user_id = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            is_a_guestuser = "1"
        }
        else{
            if let c = UserDefaults.standard.object(forKey: "id"){
                user_id = c as! String
                is_a_guestuser = "0"
            }
            else{
                return
            }
        }
        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            self.activityIndicator.stopAnimating()
            if output != nil {
                self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
            } else {
                self.showPurchaseAlert(code: code)
            }
        }
        
    }
    //////////
    func getMonetizationDetails(desc: String, code:Int){
        self.activityIndicator.startAnimating()
        
        let id = UserDefaults.standard.string(forKey: "id")!
        
        let parameters: Parameters = ["authToken": self.appd.authToken, "movie_id":self.appd.content_uniq_id, "stream_id":self.appd.stream_uniq_id, "user_id":id, "purchase_type":"show"]
        
        
        Alamofire.request(self.appd.appBaseUrl + "GetMonetizationDetails", method: .get, parameters: parameters)
            
            .responseJSON { response in
                debugPrint(response)
                print(response.result.value as Any)
                
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    print("BBMarlin\(dictionary)")
                    if dictionary["code"] as? Int == 200{
                        self.activityIndicator.stopAnimating()
                        print("Status code:200")
                        
                        let myResolutions = dictionary["monetization_plans"] as! NSDictionary
                        let ppvValue = myResolutions["ppv"] as? Int ?? 0
                        let subscription = myResolutions["subscription_bundles"] as? Int ?? 0
                        
                        
                        if ppvValue == 1{
                            
                            if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
                            {
                                
                                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message: con, preferredStyle: .alert)
                                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler: { action in
                                    switch action.style{
                                    case .default:
                                        if self.appd.currentIndex > 0{
                                        self.appd.currentIndex = self.appd.currentIndex - 1
                                           // self.initPlaybackTimeViews()
                                            self.updateButtonStates()
                                      
                                        }
                                        
                                    case .cancel:
                                        print("cancel")
                                        
                                    case .destructive:
                                        print("destructive")
                                        
                                        
                                    @unknown default:
                                        fatalError()
                                    }}))
                                self.present(alert, animated: true, completion: nil)
                            }
                            else
                            {
                                
                               
                                self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to listen audio.")
                            }
                            
                            
                        }
                            
                            
                        else  if subscription == 1{
                            
                            self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert" , desc: desc, code: code)
                        }
                            
                        else{
                            
                            self.showPurchaseAlert(code: code)
                            
                        }
                    }
                    else{
                        self.showPurchaseAlert(code: code)
                        
                    }
                    
                    
                }
                
        }
        
    }
    
    /// This function is used to get the Plan List for a particular studio.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the description for Alert.
    ///   - code: It is used to set the code.
    func getPurchaseDetailsSubscription(title: String,desc: String,code:Int){
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
        }
        
        ApiGateway.shared.getSubScriptionPlans() { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.appd.subscriptionPlans.removeAll()
                
                let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                    PlanListModel(planList: $0)
                })
                self.appd.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())

                // Get all subscription plans
                let externalIds = output.subscriptionPlans?.subscriptionPlansList?.flatMap({ return
                    $0.externalPlanId
                })

                if externalIds != nil {
                    SubscriptionService.shared.externalIds = externalIds ?? []
                }
                else {
                    SubscriptionService.shared.externalIds = []
                }
                
                self.callppvListApi()
                
            } else {
                self.showPurchaseAlert(code: error?.errorCode ?? 0)
            }
        }
    }
    
    // For sending to payment page
    /// This function is used to redirecting to In-App Purchase
    ///
    /// - Parameters:
    ///   - code: code which is comming from the "isContentAuthorisation API" , used for showing the alert accordingly.
    func sendTopaymentPage(title:String, desc:String){
        
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        var purchaseButtonTitle = "Purchase"
        if let con =  UserDefaults.standard.string(forKey: "purchase"){
            purchaseButtonTitle = con
        }
        var btnok:String = "Ok"
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            btnok = con
        }
        // Create the alert controller
        let alertController = UIAlertController(title: title,
                                                message: desc,
                                                preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: purchaseButtonTitle ,
                                                style: .default,
                                                handler: {(alert: UIAlertAction!) in
                                                    NSLog("OK Pressed")
                                                    
                let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                self.appd.muvi_id =  self.content_uniq_id
                self.appd.stream_unique_id = self.movie_stream_uniq_id
                self.appd.season_id = "1"
            
                destination.isMultipartContent = (self.Isparent == "0") ? false : true
                destination.contentName = self.name
                destination.singlePartUUID = self.muvi_uniq_id
                
                let navBar = UINavigationController(rootViewController: destination)
                navBar.modalPresentationStyle = .fullScreen
                self.present(navBar, animated: false)
        }))
        
        let cancelAction = UIAlertAction(title: btnok, style:.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    /// This function is used to show the Alert
    ///
    /// - Parameters:
    ///   - code: code which is comming from the "isContentAuthorisation API" , used for showing the alert accordingly.
    func showPurchaseAlert(code: Int){
        
        
        if(code == 425 || code == 426 || code == 430){
            
            if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
            {
                
                 alertUtility.showAlertDefault(vc: self, message: con)
                
            }
            else
            {
                
                 alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
            }
        }
        
        
        if(code == 427){
            
            if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
               alertUtility.showAlertDefault(vc: self, message: con)
            }
            else
            {
               
                alertUtility.showAlertDefault(vc: self, message: "This video is not allowed to play in your country.")
            }
            
            
        }
        
        if(code == 428){
            
            if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching"){
                alertUtility.showAlertDefault(vc: self, message: con)
            }
            else
            {
               
                alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.")
            }
            
        }
        if(code == 431){
            
            if let con = UserDefaults.standard.string(forKey: "already_purchase_this_content"){
               alertUtility.showAlertDefault(vc: self, message: con)
            }
            else
            {
               
                alertUtility.showAlertDefault(vc: self, message: "Sorry, you have already purchased this content earlier.")
                
            }
            
        }
        
    }
    
    ////////////
    
    func getVideoDetails(){
        
       self.activityIndicator.startAnimating()
        
        ApiGateway.shared.getVideoMediaDetails(self.appd.currentQueue[self.appd.currentIndex].movieStreamID ?? "") { (output, error) in
            self.activityIndicator.stopAnimating()
            
            if let output = output {
                MuviPIPVideoPlayer.shared.destroy()
                AudioPlayerManager.shared.pause()
                //Close video player before audio player plays
                if self.appd.pictureInPictureController != nil {
                    if self.appd.pictureInPictureController.isPictureInPictureActive {
                        self.appd.stopPIP = true
                        self.appd.pictureInPictureController.stopPictureInPicture()
                    }
                }
                
                if self.appd.currentQueue.count > 0{
                    self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
                    // self.Audiogenre.text = self.appd.currentQueue[self.appd.currentIndex].cast
                    self.appd.posterUrl = self.appd.currentQueue[self.appd.currentIndex].bannerUrl
                    self.title = self.appd.currentQueue[self.appd.currentIndex].name
                }
                
                //if self.tableView != nil{
                    self.tableView?.reloadData()
                    AudioPlayerManager.shared.addPlaybackTimeChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
                        self?.updatePlaybackTime(track)
                    })
                    AudioPlayerManager.shared.play(urlString: output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")
                    
                    if self.aodAutoPlay {
                        self.appd.aod_resumeTime = 0.0
                        let cc:Int32  = 600
                        let cmt:CMTime = CMTime(seconds: 0, preferredTimescale: cc)
                        AudioPlayerManager.shared.seek(toTime: cmt)
                        self.aodAutoPlay = false
                    }
                //}
            }
            else {
                self.view.makeToast(message: error?.errorDescription ?? "", backgroundColor: nil, messageColor: UIColor.red)
            }
        }
        
    }
    
    // MARK: - Audio Logs
    open func callAudioLogs(watchStatus: String = "half_play", _ seeking:Bool){
        var resumsse:Float64 = 0
        resumsse = Float64(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)
        
        if self.appd.seeking == true && resumsse == 0.0{
            self.appd.seeking = false
            return
        }
        
        if self.appd.currentQueue.count <= 0{
            
        }
        else{
            if self.appd.currentQueue.count > self.appd.currentIndex {
                let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
                self.appd.content_uniq_id = currentTrack.uniq_id
                self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
            }
        }
        
        let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
        self.played_length = seeking == true || totalaudioDurationInseconds == Float(self.played_length) ? "0.0" : String(self.endTime - self.startTime)
        
        if self.played_length != "0.0" && watchStatus == "start" || watchStatus == "start"{
            self.played_length = "0.0"
            if (AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()) != nil{
                self.endTime = Float64(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)
                self.startTime = self.endTime
                self.appd.strtTime = self.endTime
            }
        }
        
        if Double(self.played_length)! < 0.0{
            self.played_length = "0.0"
        }
        if isClickDismis {
            
        }
        else if seeking == true  {
            self.startTime  = self.seekTime
            self.appd.strtTime = self.seekTime
        }
        else if startTime == 0.0 {
            self.played_length = "0.0"
        }
        else if watchStatus == "half_play" || watchStatus == "complete" || seeking == false{
            self.startTime = self.endTime
            self.appd.strtTime = self.endTime
        }
        
        let id:String = UserDefaults.standard.string(forKey: "id") ?? ""
        
        if UserDefaults.standard.string(forKey: "isStream") == "0"{
            self.is_streaming_restriction = 0
            self.is_active_stream_closed = 0
        }else{
            self.is_streaming_restriction = 1
        }
        
        print("watch status:", watchStatus, resumsse)
        if watchStatus == "complete" {
            resumsse = 0.0
           // self.played_length = "0.0"
        }
        
        //Selected next aod content
        if appd.aodNextContentSelected{
            prevAodContentUuid = self.appd.content_uniq_id
            ApiGateway.shared.callMediaLog(contentUuid: self.appd.content_uniq_id, seasonUUID: "", playedLength: self.played_length, contentType: "1", mediaType: "2", resumeTime: "\(resumsse)", watchStatus: watchStatus, contentParentUuid: "", isPlaylist: self.isPlaylist, mediaDuration: 0.0, timeStamp: self.appd.timeStamp, customData: self.customData)

            appd.aodNextContentSelected = false
        }

        else if !appd.aodNextContentSelected && prevAodContentUuid != self.appd.content_uniq_id{
            ApiGateway.shared.callMediaLog(contentUuid: self.appd.content_uniq_id, seasonUUID: "", playedLength: self.played_length, contentType: "1", mediaType: "2", resumeTime: "\(resumsse)", watchStatus: watchStatus, contentParentUuid: "", isPlaylist: self.isPlaylist, mediaDuration: 0.0, timeStamp: self.appd.timeStamp, customData: self.customData)
        }
        
        if watchStatus == "complete"{
            self.appd.timeStamp = ""
            self.played_length = "0.0"
        }
    }
    
    @objc open func timerFunctions(sender: Timer)
    {
        
        print("video log calling: half_play ::: \(sender)")
        print("video log calling: current time: \(Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)))")
        self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
        self.callAudioLogs(watchStatus: "half_play", false)
    }
    
    var currentUrlString = ""
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return 100
        }
        return 80
    }


    
    func episodeDetails()
    {
        if Reachability.isConnectedToNetwork() == true{
            
            self.episodeDetailsAPI(["authToken":self.appd.authToken,"permalink":UserDefaults.standard.string(forKey: "Episodepermalink")!], url: self.appd.appBaseUrl + "episodeDetails")
            {
                (success:Bool, msg:String) ->() in
                
                DispatchQueue.main.async {
                    
                    
                    if (!success)
                    {
                        if let con = UserDefaults.standard.string(forKey: "required_data_not_found")
                        {
                            self.alertUtility.showAlertDefault(vc: self, message: con)
                            
                        }else{
                           
                            self.alertUtility.showAlertDefault(vc: self, message: msg)
                        }
                        
                    }else
                    {
                        self.tableView.reloadData()
                    }
                }
            }
        }
        else
        {
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                 alertUtility.showAlertDefault(vc: self, message: con)
                
            }else{
               
                 alertUtility.showAlertDefault(vc: self, message: "No internet connection.Please try again.")
            }
        }
    }
    
    func episodeDetailsAPI(_ pa:Dictionary<String,String>,url:String, postCompleted:@escaping (_ success:Bool, _ msg:String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
       
        request.setValue(pa["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(pa["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(self.appd.country, forHTTPHeaderField: "country")
        let task = session.dataTask(with: request, completionHandler: {data, responds, error -> Void in
         
            var json:NSDictionary!
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
            }catch
            {
                //error
            }
            
            let code = json["code"] as! Int
            
            if code == 200
            {
              
                self.content_uniq_id = json["muvi_uniq_id"] as! String
                
                let episode:NSArray = json["episode"] as! NSArray
                
                for index:Int in 0 ..< episode.count
                {
                    let dict:NSDictionary = episode[index] as! NSDictionary
                    
                    var movie_stream_uniq_id:String = ""
                    var episode_title:String = ""
                    var series_number:String = ""
                    var episode_date:String = ""
                    var episode_story:String = ""
                    var poster_url:String = ""
                    var video_duration:String = ""
                    var movie_stream_id: String = ""
                    
                    if let con = dict["movie_stream_uniq_id"] as? String
                    {
                        movie_stream_uniq_id = con
                    }else
                    {
                        movie_stream_uniq_id = ""
                    }
                    if let con = dict["id"] as? String
                    {
                        movie_stream_id = con
                    }
                    else
                    {
                        movie_stream_id = ""
                    }
                    if let con = dict["episode_title"] as? String
                    {
                        episode_title = con
                    }else
                    {
                        episode_title = ""
                    }
                    if let con = dict["series_number"] as? String
                    {
                        series_number = con
                    }else
                    {
                        series_number = ""
                    }
                    if let con = dict["episode_date"] as? String
                    {
                        episode_date = con
                    }else
                    {
                        episode_date = ""
                    }
                    if let con = dict["episode_story"] as? String
                    {
                        episode_story = con
                    }else
                    {
                        episode_story = ""
                    }
                    if let con = dict["poster_url"] as? String
                    {
                        poster_url = con
                    }else
                    {
                        poster_url = ""
                    }
                    if let con = dict["video_duration"] as? String
                    {
                        video_duration = con
                    }else
                    {
                        video_duration = ""
                    }
                    
                    let episodeDetailsArray:EpisodeDetailsModel = EpisodeDetailsModel(movie_stream_uniq_id: movie_stream_uniq_id, episode_title: episode_title, series_number: series_number, episode_date: episode_date, episode_story: episode_story, poster_url: poster_url,video_duration:video_duration, movie_stream_id: movie_stream_id)
                    
                    self.episodeDetailsArray.append(episodeDetailsArray)
                    
                }
                
                postCompleted(true, json["msg"] as! String)
            }
            else
            {
                postCompleted(false, json["status"] as! String)
            }
            
        })
        task.resume()
    }

    
    func getContentList()
    {
        
        
        print("called getConetntList")
        
        self.calledGetContentLIst(["authToken":self.appd.authToken,"permalink":self.Episodepermalink], url: self.appd.appBaseUrl + "getContentList")
        {
            (Success:Bool, msg:String) -> () in
            
            
            
            if (!Success)
            {
                self.alertUtility.showAlertDefault(vc: self, message: msg)
                
            }
            else
            {
                DispatchQueue.main.async {
                    
                    self.tableView.reloadData()
                }
            }
        }
    }
    func calledGetContentLIst(_ params:Dictionary<String, String>, url:String, postCompleted:@escaping (_ Success:Bool, _ msg:String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(self.appd.country, forHTTPHeaderField: "country")
        let task = session.dataTask(with: request, completionHandler:{ Data, respond, errno -> Void in
            
            var json:NSDictionary!
            
            do {
                
                json = try JSONSerialization.jsonObject(with: Data!, options: .mutableLeaves) as? NSDictionary
                
            }catch
            {
                //nserror
            }
            let code = json["status"] as! Int
            if code != 200
            {
                postCompleted(false, json["msg"] as! String)
            }
            else{
                
                let movieList:NSArray = json["movieList"] as! NSArray
                
                for index:Int in 0 ..< movieList.count
                {
                    let dict:NSDictionary = movieList[index] as! NSDictionary
                    
                    var movie_stream_uniq_id:String = ""
                    var muvi_uniq_id:String = ""
                    var permalink:String = ""
                    var name:String = ""
                    var poster_url:String = ""
                    var genre:String = ""
                    
                    if let con = dict["movie_stream_uniq_id"] as? String
                    {
                        movie_stream_uniq_id = con
                    }
                    else
                    {
                        movie_stream_uniq_id = ""
                    }
                    
                    if let con = dict["muvi_uniq_id"] as? String
                    {
                        muvi_uniq_id = con
                    }else
                    {
                        muvi_uniq_id = ""
                    }
                    
                    if let con = dict["permalink"] as? String
                    {
                        permalink = con
                    }else
                    {
                        permalink = ""
                    }

                    if let con = dict["name"] as? String
                    {
                        name = con
                    }else
                    {
                        name = ""
                    }
                    
                    if let con = dict["poster_url"] as? String
                    {
                        poster_url = con
                    }else
                    {
                        poster_url = ""
                    }

                    if let directo = dict["genre"] as? String
                    {
                        genre = directo
                        var genSt = genre.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
                        genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
                        genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
                        genre = genSt
                        
                    }
                    else
                    {
                        genre = ""
                    }
                    
                    let contentList:FeaturedContent = FeaturedContent(movie_stream_uniq_id: movie_stream_uniq_id, muvi_uniq_id: muvi_uniq_id, permalink: permalink, name: name, poster_url: poster_url, url: "", genre: genre, content_types_id: "",banner:"", movie_stream_id: "", is_episode: "",is_favorite:0)
                    
                    self.contentListArray.append(contentList)
                    
                }
                postCompleted(true, json["msg"] as! String)
            }
        })
        task.resume()
    }
    
    func AudioUserPlayListDetailFunc()
    {
        self.activityIndicator.startAnimating()
        
        self.APICalledModelObject.AudioUserPlayListDetail(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id")!,"list_id":self.appd.list_id], url: self.appd.appBaseUrl + "AudioUserPlayListDetail")
        {
            (success:Bool, msg:String,data:[listsModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //errror
                }else
                {
                    self.listsModelArray = data
                    self.tableView.reloadData()
                }
            }
        }
    }
}
// seekbar slider
    private func makeCircleWith(size: CGSize = CGSize(width: 10, height: 10), backgroundColor: UIColor = UIColor.textColor()) -> UIImage? {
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

extension AudioPlayerDetailsViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.menuShow = false
            self.activityIndicator.startAnimating()
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
}

extension AudioPlayerDetailsViewController: AudioPlayerManagerDelegate {
    func audioAdPlayback(currentTrack: String?, rollType: Int?) {}
    
    func audioPlayerManager(playerState: AudioPlayerManagerState) {
        switch playerState{
        case .start:
            let nowDouble = Date().timeIntervalSince1970
            let timeStamp =  Int64(nowDouble*1000)
            self.appd.timeStamp = "\(timeStamp)"
            if Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)) == 0.0   {
                 self.log_id = "0"
                 print("video log calling: start")
                self.callAudioLogs(watchStatus: "start", false)
                 self.appd.timerObj?.invalidate()
                 self.appd.timerObj = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            }
            
            
        default:
            print("Default")
        }
    }
    
    func aodStopPlayer() {
        self.appd.aod_resumeTime = 0.0
        let cc:Int32  = 600
        let cmt:CMTime = CMTime(seconds: 0, preferredTimescale: cc)
        AudioPlayerManager.shared.seek(toTime: cmt)
    }
    
    func audioPlayerMananager(manager:AudioPlayerManager, seekTime: CMTime) {
        print("seekTime ::::: \(seekTime.seconds)")
        self.seekTime = seekTime.seconds
        
        if self.appd.resumePlay {
            self.appd.seeking = true
            self.appd.resumePlay = false
            self.startTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.callAudioLogs(watchStatus: "half_play", false)
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            
        }else{
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            print("seeking end ::: \(String(describing: AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()))")
            self.played_length = "0.0"
            let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
            
            if Float((AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()) ?? 0.0) >= totalaudioDurationInseconds {
                let callAudioLog = BlockOperation{
                    self.callAudioLogs(watchStatus: "complete", true)
                }
                apiQueue.addOperation(callAudioLog)
            }
            else{
                self.callAudioLogs(watchStatus: "half_play", true)
            }
        }
        

    }
    
    func stopAndHideAudioPlayer() {
        
        if UserDefaults.standard.string(forKey: "MiniView") == "no"{
            dismissView()
        }
        
        self.appd.timerObj?.invalidate()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)

    }
    
    func stopPlay(){
        
        self.stopAndHideAudioPlayer()
        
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
            
           
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
}

extension String {
    func secondsFromString(string: String) -> Float {
        let components = string.components(separatedBy: ":")
        
        var hours = 0
        var minutes = 0
        var seconds = 0
        
        if components.count == 3 {
            hours = Int(components[0]) ?? 0
            minutes = Int(components[1]) ?? 0
            seconds = Int(components[2]) ?? 0
        } else if components.count == 2 {
            minutes = Int(components[0]) ?? 0
            seconds = Int(components[1]) ?? 0
        }
        
        let totalSeconds = (hours * 60 * 60) + (minutes * 60) + seconds
        return Float(totalSeconds)
    }

}

extension Double {
    func truncate(places : Int)-> Double {
        return Double(floor(pow(10.0, Double(places)) * self)/pow(10.0, Double(places)))
    }
}
