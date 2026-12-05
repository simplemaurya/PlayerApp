//
//  PhoenixAudioMiniViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 29/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import MediaPlayer
import Alamofire
import Muvi6APISDK
import GoogleInteractiveMediaAds

protocol PhoenixAudioPlayerDelegate: AnyObject {
    func audioMiniClosed(playerStatus: Bool)
    func isAudioPlaying(status: Bool)
    func getCurrentAudioDetails(audioUuid: String, indexPath : Int)
    func isAudioAdsPlaying(status: Bool)
    func playNextOffline()
    func audioPlaybackEnd(status: Bool)
}
extension PhoenixAudioPlayerDelegate {
    func isAudioAdsPlaying(status: Bool){}
    func playNextOffline(){}
    func audioPlaybackEnd(status: Bool){}
}

protocol AudioMenuListActionDelegate: AnyObject {
    func isAddToListButtonTapped(status: Bool, contentUuid: String)
}

class PhoenixAudioMiniViewController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var audioMiniView: UIView!
    @IBOutlet weak var playerSlider: UISlider!
    @IBOutlet var audioMainPlayerView: UIView!
    @IBOutlet weak var closeButtonView: UIView!
    
    //Buttons
    @IBOutlet weak var addToFavBtn: UIButton!
    @IBOutlet weak var playPauseBtn: UIButton!
    
    //Label
    @IBOutlet weak var audioContentSingerName: UILabel!
    @IBOutlet weak var audioContentName: UILabel!
    @IBOutlet weak var playerHeaderImage: UIImageView!
    @IBOutlet weak var playerDismissButton: UIButton!


  @IBOutlet weak var liveButton: UIButton!
  @IBOutlet weak var mainLiveButton: UIButton!
  
  @IBOutlet weak var sliderLiveButton: UIButton!
  //MARK: - Expanded Player
    //Top Header
    @IBOutlet weak var topPlayerView: UIView!
    @IBOutlet var carasoulView: AudioCarousel!
    @IBOutlet weak var audioSingerNameLabel: UILabel!
    @IBOutlet weak var audioNameLabel: UILabel!
    @IBOutlet weak var audioDetailsStackView: UIStackView!
    

    //Player Controls
    @IBOutlet weak var playerControlView: UIView!
    @IBOutlet weak var playerMainSlider: UISlider!
    @IBOutlet weak var playerEndTime: UILabel!
    @IBOutlet weak var playerStartTime: UILabel!
    
    
    //Player Button Control
    @IBOutlet weak var btnPlayPause: UIButton!
    @IBOutlet weak var btnSuffel: UIButton!
    @IBOutlet weak var btnBackward: UIButton!
    @IBOutlet weak var btnRepeat: UIButton!
    @IBOutlet weak var btnForward: UIButton!
    @IBOutlet weak var backButtonMainPlayer: UIButton!
    @IBOutlet weak var menuButttonMainPlayer: UIButton!
    
    //Audio Ad Mini Player
    @IBOutlet weak var adSlider: UISlider!
    
    //Audio Ad Player
    @IBOutlet weak var adImage: UIImageView!
    @IBOutlet weak var mainAdSlider: UISlider!
    @IBOutlet var loaderView: NVActivityIndicatorView!
    
    //Polls Button
    @IBOutlet weak var pollButton: UIButton!
    
    //MARK: - Variables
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
    //var navController:ActionBarNavController!
    
    // download Button
    var downloadButton:ACPDownloadView!
    // Constraint for cast
    var castConstant:NSLayoutConstraint!
    // checking downloading status
    var isDownloading = 0
    
    var totalPlaylength = 0.0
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
    var isOffline:Int!
    // download status check
    var download_status:Int!
    // login id check
    var isLogID: Bool = false
    var currentConnectivityType : ConnectivityType?
    var isAuthorized = 0
    weak var phoenixAudioPlayerDelegate: PhoenixAudioPlayerDelegate?
    weak var audioMenuDelegate : AudioMenuListActionDelegate?
    //var selectedIndexPath : Int = 0
    
    var alertUtility = AlertUtility()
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
    var seasonUUID:String = ""
    
    // To store all types of child (subparent and end level child)
    var allTypesAudioChildList = [ContentList]()
    var allPlayList:[playlistModel] = [playlistModel]()
    var audioUrls: [String] = [String]()//This variable is used for storing the audio urls while choosing play all function
    
    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var controler = Muvi6ApiController()
    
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
    private var audioSliderSeekGeneration = 0
    private var audioSliderSeekTrack: AudioTrack?
    let apiQueue = OperationQueue()
    
    //Banner Array
    var posterArray = [String]()
    var posterImageIndex:Int!
    var isButtonClicked: Bool = false
    
    @IBOutlet weak var backButtonPlayer: UIButton!
    var tabBarControllerRef:UITabBarController?
    
    var tabBarControllerMainPlayer: UITabBarController?
    
    //Multipart View Model
    let multipartViewModel = MultipartViewModel()
    var audioCurrentIndex = 0
    
    public static let shared = PhoenixAudioMiniViewController(nibName: "PhoenixExpandedAudioPlayer", bundle: nil)
    public static let sharedVc = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
    
    var closeAction: ((Bool)-> ())?

    var prevAodContentUuid = ""
    var customData = MediaLogCustomData()
    var isPlaylist: Int = 0
    var contentParentUuid = ""
    var rootParentUuid: String?
    var aodDuration = 0.0
    var maturityRatingMinAge = 0
    
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""

    //MARK: Audio Ad
    var adsLoader: IMAAdsLoader?
    var adsManager: IMAAdsManager?
    var adLoadedData: IMAAdsLoadedData!
    var adManagerData: MediaAdRoll?
    var currentTrackPlaying: String?
    var audioCompleted = false
    var isAudioPlayerSeekStart = false
    var isAudioPlayerSeekEnd = false
    var sliderSeekStartTime:Int = 0
    var sliderSeekEndTime:Int = 0
    var currentAudioTrackTime:Double = 0.0
    let adsViewController = UIViewController()
    var adsPlayerLayer = AVPlayerLayer()
    var adsPlayer = AVPlayer()
    var currentAdPlayer = String()
    var currentAdInfo = MediaAdRoll()
    
    //MARK: Repeat and Shuffle
    var currentRepeatMode: RepeatAudio = .off
    var currentShuffleMode: ShuffleAudio = .off
    
    //MARK: Share
    var fromDeeplink: Bool?
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var isPollShowing: Bool = false
    var isPollViewShowing: Bool = false
    
    //MARK: Audio bitrate
    var audioBitrates: [Int] = []
    var selectedBitrate = -1
    var currentURL: String?
    var currentbitrateURL: String = ""
    var isAudioChannelPlaying = false
  
    private var timeControlObserver: NSKeyValueObservation?
   
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateAdSlider(_:)), name: NSNotification.Name(rawValue: "update_ad_slider"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideAudioAdUIElements(_:)), name: NSNotification.Name(rawValue: "hide_ad_uielements"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateAudioAdUIElements(_:)), name: NSNotification.Name(rawValue: "update_ad_uielements"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.playAudioAd(_:)), name: NSNotification.Name(rawValue: "play_audio_ad"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideAudioAdPlayer(_:)), name: NSNotification.Name(rawValue: "hide_audio_ad_player"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.audioAdEnded(_:)), name: NSNotification.Name(rawValue: "audio_ad_ended"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateAdPlayerState(_:)), name: NSNotification.Name(rawValue: "update_ad_player"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateAdLoader(_:)), name: NSNotification.Name(rawValue: "ad_loader"), object: nil)
        
        self.audioBitrates.removeAll()
        self.selectedBitrate = -1
        
        self.getAudioAdInfo { preroll, midroll, postroll in
            if preroll != nil && !AudioAd.shared.isAudioAdPlaying {
                DispatchQueue.main.async {
                    AudioPlayerManager.shared.play(urlString: AudioAd.shared.currentAudioURL ?? "")
                    AudioPlayerManager.shared.pause()
                    AudioPlayerManager.shared.player?.volume = 0 
                }
                self.playPauseBtn.tintColor = UIColor.textColor()
                self.playPauseBtn.isEnabled = true
                self.playPauseBtn.isUserInteractionEnabled = true
                self.playPauseBtn?.setImage(UIImage(named: "IconPause"), for: .normal)
                self.playPauseBtn?.accessibilityIdentifier = "IconPause"
                self.btnPlayPause?.setImage(UIImage(named: "PauseCircle"), for: .normal)
                self.btnPlayPause?.accessibilityIdentifier = "PauseCircle"
                AudioAd.shared.playerState = .play
                AudioAd.shared.isAudioAdPlaying = true
                AudioAd.shared.currentAdPlayer = "PhoenixAudioMiniViewController"
                self.requestAds(nil, preroll)
            }
            self.initialSetUp()
        }
    }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    return appd.statusBarStyle
  }


  func changeStatusBarStyle(){
    switch appd.themeType {
    case 0: appd.statusBarStyle = .lightContent
    case 1: appd.statusBarStyle = .default
        default: break
    }
    setNeedsStatusBarAppearanceUpdate()
  }
    
    func updateMiniPlayerCredits(_ credits: String?) {
        guard let label = audioContentSingerName else { return }
        label.text = credits
        label.isHidden = credits?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
    }

    //MARK: - Initial Setup for the View
    private func initialSetUp(){
        //Push Notification
        if self.appd.notificationDidTap && AudioPlayerManager.shared.isPlaying() {
            self.audioContentName?.text = self.appd.homeAodData?.contentName
            if self.appd.homeAodData?.castDetails?.count ?? 0 > 0 {
                var allCastName = ""
                for i in 0...(self.appd.homeAodData?.castDetails?.count ?? 0)-1 {
                    let type = self.appd.homeAodData?.castDetails?[i].castTypeDetails?.castTypeName
                    if type == "Singer" {
                        let currentCastName = self.appd.homeAodData?.castDetails?[i].castName ?? ""
                        allCastName.append(currentCastName)
                        allCastName.append(", ")
                    }
                }
                
                if allCastName.length > 0 {
                    allCastName.removeLast()
                    allCastName.removeLast()
                }
                
                self.updateMiniPlayerCredits(allCastName)
            }
        }
        else if self.appd.notificationDidTap && AudioAd.shared.isAudioAdPlaying {
            self.updateAdUIElements()
        }
        
        self.view.backgroundColor = .clear
        AudioPlayerManager.shared.delegate = self
        MuviPIPVideoPlayer.shared.destroy()
      //Close video player before audio player plays
      if self.appd.pictureInPictureController != nil {
        if self.appd.pictureInPictureController.isPictureInPictureActive {
          self.appd.stopPIP = true
          self.appd.pictureInPictureController.stopPictureInPicture()
        }
      }
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.clear
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.clear
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.clear
        }
        
        //No Internert View
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.view.backgroundColor = UIColor.clear
        self.setupAudioImageView()
        //AV Audi Session
        do {
            try
                 AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
        }
        catch {
            // report for an error
        }
        
        if self.appd.currentQueue.count > 0, self.appd.currentIndex < self.appd.currentQueue.count {
            self.phoenixAudioPlayerDelegate?.getCurrentAudioDetails(audioUuid: self.appd.currentQueue[self.appd.currentIndex].permalink, indexPath: 0)
        }
        
        //If Audio or ad is playing, equalizer should show
        if AudioPlayerManager.shared.isPlaying() || AudioAd.shared.isAudioAdPlaying {
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
            self.appd.isAudioPlaying = true
        } else {
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
            self.appd.isAudioPlaying = false
        }
        
        
        //player return here
        if self.nibName == "PhoenixAudioMiniViewController" {
            self.currentAdPlayer = "PhoenixAudioMiniViewController"
            self.setupAudioButtonStates()
            self.setupAudioMiniView()
        } else if self.nibName == "PhoenixExpandedAudioPlayer" {
            self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
//            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.setNavigationBarHidden(true, animated: true)
            self.setupExpandedPlayer()
            
            //Polls UI
            self.setUpAudioPolls()
        }
        
        self.initialSliderValues()
        // Listen to the player state updates. This state is updated if the play, pause or queue state changed.
        AudioPlayerManager.shared.addPlayStateChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
            self?.setupAudioButtonStates()
            self?.updateSongInformation(with: track)
            
            guard let self = self else { return }
            let queue = self.appd.currentQueue
            let currentIndex = self.appd.currentIndex
            
            guard !queue.isEmpty else { return }
            if queue.count == 1 {
                let item = queue[0]
                self.fetchCategorySubPolls(CategoryUUIDs: item.categoryUUIDs, contentUUID: item.permalink)
            } else if currentIndex >= 0 && currentIndex < queue.count {
                let item = queue[currentIndex]
                self.fetchCategorySubPolls(CategoryUUIDs: item.categoryUUIDs, contentUUID: item.permalink)
            } else {
                print("⚠️ Invalid currentIndex: \(currentIndex) for queue count: \(queue.count)")
            }
        })
        
        // Listen to the playback time changed. Thirs event occurs every `AudioPlayerManager.PlayingTimeRefreshRate` seconds.
        AudioPlayerManager.shared.addPlaybackTimeChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
            if let bitrate = self?.getCurrentBitrate() { }
            self?.updatePlaybackTime(track)
        })
        
        //enable playPause button here
    
            NotificationCenter.default.addObserver(self, selector: #selector(self.AVPlayerItemDidPlayToEndTime), name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
       
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.callAudioLogWhilePlayStarts), name: NSNotification.Name(rawValue: "AudioPlayingFromBegining"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNextAudioDetails(_:)), name: NSNotification.Name(rawValue: "audioauthorization"), object: nil)
                
        AudioPlayerManager.shared.currentPlayerState = (AudioPlayerManager.shared.isPlaying() ? .inPlayingState : .inPauseState)
        if AudioPlayerManager.shared.currentPlayerState == .inPauseState{
            AudioPlayerManager.shared.pause()
            if self.appd.ambienceSoundIsPlaying{
                self.appd.ambiencePlayer1.pause()
            }
        }
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self, !self.appd.currentQueue.isEmpty else { return }
            self.setupAudioButtonStates()
            self.updateSongInformation(with: AudioPlayerManager.shared.currentTrack)
        }
    }
    
    //MARK: - ViewWillDisappear
    override func viewWillDisappear(_ animated: Bool) {
        if let slider = playerMainSlider {
            cancelAudioSliderSeek(slider)
        }
        if self.appd.aodDeeplink {
            self.appd.aodDeeplink = false
            return
        }
        self.appd.isMiniPlayerRunning = false
        if self.nibName == "PhoenixExpandedAudioPlayer" {
            self.appd.expandViewShowing = false
//            self.tabBarController?.tabBar.isHidden = false
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.setNavigationBarHidden(false, animated: true)
            //NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
            setupPlayerButtonControl()
          
            if MuviTemplate.shared.activeTemplate == .Phoenix || targetName == "Chilling"{
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                if let isTimerOn = UserDefaults.standard.value(forKey: "SleepTimerActive") as? Bool {
                    if isTimerOn && (self.appd.sleepTimerTime == 0 && self.appd.sleepTimer?.isValid ?? false == false) {
                        tabBarController.audioStickyPlayer.isHidden = true
                        UserDefaults.standard.set(false, forKey: "SleepTimerActive")
                    } else {
                        tabBarController.audioStickyPlayer.isHidden = false
                    }
                } else {
                    tabBarController.audioStickyPlayer.isHidden = false
                }
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
              guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                  return
              }
              if let isTimerOn = UserDefaults.standard.value(forKey: "SleepTimerActive") as? Bool {
                  if isTimerOn && (self.appd.sleepTimerTime == 0 && self.appd.sleepTimer?.isValid ?? false == false) {
                      tabBarController.audioStickyPlayer.isHidden = true
                      UserDefaults.standard.set(false, forKey: "SleepTimerActive")
                  } else {
                      tabBarController.audioStickyPlayer.isHidden = false
                  }
              } else {
                  tabBarController.audioStickyPlayer.isHidden = false
              }
          }
            
            //Pllo CTA
            
            
            //If Audio or ad is playing, equalizer should show
            if (AudioPlayerManager.shared.isPlaying() || AudioAd.shared.isAudioAdPlaying) && AudioAd.shared.playerState == .play {
                self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
                self.appd.isAudioPlaying = true
            } else {
                self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
                self.appd.isAudioPlaying = false
            }
            
            //Hide Poll View
            self.hidePollView()
        }
        print("Called Here ::::: ")
        //Update equalizer based on ad state
        if !AudioAd.shared.isAudioAdPlaying {
            self.hideAdUIElements()
        }
        
        /*
         if AudioAd.shared.playerState == "IconPlay" {
             
         }
         else if AudioAd.shared.playerState == "IconPause" {
             
         }
         */
    }
    
    
    //MARK: - ViewDidAppear
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        if self.nibName == "PhoenixExpandedAudioPlayer" {
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.setNavigationBarHidden(true, animated: true)
            
            //Set the Poll Inner View
            setPollInnerView()
        }
    }
    
    //MARK: - ViewWillAppear
    override func viewWillAppear(_ animated: Bool) {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        ProgressIndicator.shared.hide()
        self.appd.isMiniPlayerRunning = true
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        AudioPlayerManager.shared.delegate = self
        changeStatusBarStyle()
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        if self.appd.currentQueue.count > 0 {
            if self.appd.currentQueue.count == 1 {
                self.phoenixAudioPlayerDelegate?.getCurrentAudioDetails(audioUuid: self.appd.currentQueue[0].permalink, indexPath: 0)
            }
            else if self.appd.currentQueue[self.appd.currentIndex] != nil {
                self.phoenixAudioPlayerDelegate?.getCurrentAudioDetails(audioUuid: self.appd.currentQueue[self.appd.currentIndex].permalink, indexPath: 0)
            }
        }
        if self.nibName == "PhoenixAudioMiniViewController" {
            self.currentAdPlayer = "PhoenixAudioMiniViewController"
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.setNavigationBarHidden(true, animated: true)
            
            // MARK: Live/OnDemand Audio
            self.updateMiniAudioPlayer()
            
          if self.appd.currentQueue.count > 0 {
              print("Current Queue::: \(self.appd.currentIndex)")
              if self.appd.currentQueue.count == 1 {
                  self.audioContentName.text = self.appd.currentQueue[0].name
                  self.updateMiniPlayerCredits(self.appd.currentQueue[0].cast)
              }
            else if self.appd.currentQueue[self.appd.currentIndex] != nil {
                self.audioContentName.text = self.appd.currentQueue[self.appd.currentIndex].name
                self.updateMiniPlayerCredits(self.appd.currentQueue[self.appd.currentIndex].cast)
            }
              
              if AudioAd.shared.isAudioAdPlaying {
                  self.audioContentName.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADVERTISEMENT)
                  self.updateMiniPlayerCredits("")
              }
          }
        } else if self.nibName == "PhoenixExpandedAudioPlayer" {
            self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
            
//            self.tabBarController?.tabBar.isHidden = true
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.setNavigationBarHidden(true, animated: true)
            if MuviTemplate.shared.activeTemplate == .Phoenix {
              guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
              tabBarController.tabBarController?.tabBar.isHidden = true
              tabBarController.audioStickyPlayer.isHidden = true
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
                guard let tabBarController = self.tabBarController as? RaidenTabbarViewController     else{
                  return
                }
                tabBarController.tabBarController?.tabBar.isHidden = true
                tabBarController.audioStickyPlayer.isHidden = true
            }
            
            // MARK: Live/OnDemand Audio
            self.updateAudioMainPlayerUI()
            
            // MARK: Audio Bitrate
            self.getAvailableBitrates() { bitrate, currenturl in
                self.currentbitrateURL = currenturl
                self.audioBitrates.removeAll()
                self.audioBitrates = bitrate
                self.selectedBitrate = (bitrate.count > 0) ? bitrate.first ?? -1 : -1
            }
            
            self.playerStartTime.text = AudioPlayerManager.shared.currentTrack?.displayablePlaybackTimeString() ?? "0:00"
            self.playerEndTime.text = AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0:00"
            
            //MARK: Audio ad is loading
            if AudioAd.shared.isAudioAdPlaying && AudioAd.shared.currentAdStartTime != nil && AudioAd.shared.currentAdEndTime != nil {
                self.playerStartTime.text = AudioAd.shared.currentAdStartTime
                self.playerEndTime.text = AudioAd.shared.currentAdEndTime
                self.pollButton?.isHidden = true
            }
            
            if self.appd.currentQueue.count > 0 {
                if self.appd.currentQueue.count == 1 {
                    self.audioNameLabel.text = self.appd.currentQueue[0].name
                    self.audioSingerNameLabel.text = self.appd.currentQueue[0].cast
                
                    //Check Polls
                    self.checkAudioPolls(contentUUID: self.appd.currentQueue[0].movieStreamID, CategoryUUIDs: self.appd.currentQueue[0].categoryUUIDs)
                }
                else if self.appd.currentQueue[self.appd.currentIndex] != nil {
                    self.audioNameLabel.text = self.appd.currentQueue[self.appd.currentIndex].name
                    self.audioSingerNameLabel.text = self.appd.currentQueue[self.appd.currentIndex].cast
                    
                    //Check Polls
                    self.checkAudioPolls(contentUUID: self.appd.currentQueue[self.appd.currentIndex].movieStreamID, CategoryUUIDs: self.appd.currentQueue[self.appd.currentIndex].categoryUUIDs)
                }
            }
           
            NotificationCenter.default.addObserver(self, selector: #selector(self.updateAdBtnState(_:)), name: NSNotification.Name(rawValue: "update_ad_btn_state"), object: nil)
            
            self.setUpCarasoulView()
            self.setupPlayerButtonControl()
            self.setUpRepeatShuffleBtn()
            
            //Sleep Timer Key - ()
            if (self.appd.sleepTimerTime == 0 && self.appd.sleepTimer?.isValid ?? false == false) {
                UserDefaults.standard.set(false, forKey: "SleepTimerActive")
            }
        }
        
        //If Audio or ad is playing, equalizer should show
        if AudioPlayerManager.shared.isPlaying() || AudioAd.shared.isAudioAdPlaying {
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
            self.appd.isAudioPlaying = true
        } else {
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
            self.appd.isAudioPlaying = false
        }
        NotificationCenter.default.addObserver(self, selector: #selector(PhoenixAudioMiniViewController.setupPlayerButtonControl), name: NSNotification.Name(rawValue: "updateButtonStates"), object: nil)
    
      if self.appd.currentQueue.count > 0 {
          if self.appd.currentQueue.count == 1 {
              self.phoenixAudioPlayerDelegate?.getCurrentAudioDetails(audioUuid: self.appd.currentQueue[0].permalink, indexPath: 0)
              
              self.fetchCategorySubPolls(CategoryUUIDs: self.appd.currentQueue[0].categoryUUIDs, contentUUID: self.appd.currentQueue[0].permalink)
          }
          else {
              self.phoenixAudioPlayerDelegate?.getCurrentAudioDetails(audioUuid: self.appd.currentQueue[self.appd.currentIndex].permalink, indexPath: 0)
              
              self.fetchCategorySubPolls(CategoryUUIDs: self.appd.currentQueue[self.appd.currentIndex].categoryUUIDs, contentUUID: self.appd.currentQueue[self.appd.currentIndex].permalink)
          }
      }
    }
    
    //MARK: - Setup Audio Mini View
    func setupAudioMiniView(){
        //Setup Audio Mini Ad View
        //self.setAdMiniView()
        
        self.appd.isMiniPlayerRunning = true
        self.audioMiniView.backgroundColor = UIColor.appbackgroundColor().lighter() //placeHolderColor()
        self.audioContentName.textColor = UIColor.textColor()
        self.audioContentSingerName.textColor = UIColor.descriptionTextColor()
        self.audioContentName.font = UIFont.lblNormal().withSize(14)
        self.audioContentSingerName.font = UIFont.lblNormal().withSize(13)
        self.addToFavBtn.tintColor = UIColor.textColor()
        self.addToFavBtn.isHidden = true
        self.playPauseBtn.tintColor = UIColor.textColor()
        self.playerSlider.isContinuous = true
        self.playerSlider.minimumTrackTintColor = UIColor.buttonColor()
        self.playerSlider.maximumTrackTintColor = UIColor.descriptionTextColor()
        self.playerSlider.thumbTintColor = UIColor.clear
        self.playerDismissButton.tintColor = UIColor.textColor()
        self.playPauseBtn.isEnabled = true
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.miniViewTap))
        self.audioMiniView.addGestureRecognizer(tap)
        let tapClose: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.closeButtonAction(_:)))
        self.closeButtonView.addGestureRecognizer(tapClose)
        
        self.updateMiniAudioPlayer()
    }
    
    
    //MARK: - Setup Expanded Player
    func setupExpandedPlayer(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        
        self.backButtonMainPlayer.tintColor = UIColor.textColor()
        self.menuButttonMainPlayer.tintColor = UIColor.textColor()
        
        if self.appd.isSleepTimerEnable || self.appd.endUserPlayListEnable || self.appd.shareContentEnable {
           self.menuButttonMainPlayer.isHidden = false
        }
        
        // MARK: Live/OnDemand Audio
        self.updateAudioMainPlayerUI()
        
        self.setBackgroundColor()

        self.audioSingerNameLabel.font = UIFont.lblNormal().withSize(13)
        self.audioSingerNameLabel.textAlignment = .center
        self.audioSingerNameLabel.textColor = UIColor.descriptionTextColor()
        
        self.audioNameLabel.font = UIFont.lblBold().withSize(20)
        self.audioNameLabel.textAlignment = .center
        self.audioNameLabel.textColor = UIColor.textColor()
        
        self.playerStartTime.textColor = UIColor.textColor()
        self.playerEndTime.textColor = UIColor.textColor()
       
        self.setupPlayerButtonControl()
        self.setUpRepeatShuffleBtn()
        self.setUpCarasoulView()
       
        if AudioAd.shared.isAudioAdPlaying {
            self.setAudioAdPlayer()
            self.updateAdUIElements()
        }
    }
    
    
    
    //MARK: - Player Control Button
    @objc func setupPlayerButtonControl(){
        self.btnRepeat.tintColor = UIColor.textColor()
        self.btnSuffel.tintColor = UIColor.textColor()
        self.btnForward.tintColor = UIColor.textColor()
        self.btnBackward.tintColor = UIColor.textColor()
        self.btnPlayPause.layer.cornerRadius = 35
        self.btnPlayPause.backgroundColor = UIColor.clear
        self.btnPlayPause.tintColor = UIColor.textColor()
        self.btnPlayPause.layer.masksToBounds = true
        if AudioPlayerManager.shared.isPlaying() {
            self.btnPlayPause.setImage(UIImage(named: "PauseCircle"), for: .normal)
            self.btnPlayPause.accessibilityIdentifier = "PauseCircle"
        } else {
            self.btnPlayPause.setImage(UIImage(named: "PlayCircle"), for: .normal)
            self.btnPlayPause.accessibilityIdentifier = "PlayCircle"
        }
      if self.appd.isAudioChannelPlaying{
          self.menuButttonMainPlayer.isHidden = true
        }
        else if self.appd.isAudioAddonPlaying{
            self.menuButttonMainPlayer.isHidden = !self.appd.isSleepTimerEnable
        }else{
            self.menuButttonMainPlayer.isHidden = !(self.appd.isSleepTimerEnable || self.appd.endUserPlayListEnable || self.appd.shareContentEnable) 
        }
        self.btnForward.isEnabled = AudioPlayerManager.shared.canRewind()
        self.btnForward.setImage(UIImage(named: "IconForward"), for: .normal)
        self.btnBackward.setImage(UIImage(named: "IconBackward"), for: .normal)
        if self.appd.currentQueue.count > 1 {
            if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
                self.btnForward.isEnabled = false
                self.btnForward.alpha = 0.6
            } else {
                self.btnForward.isEnabled = true
                self.btnForward.alpha = 1.0
            }
            if self.appd.currentIndex == 0 {
                self.btnBackward.isEnabled = false
                self.btnBackward.alpha = 0.6
            } else {
                self.btnBackward.isEnabled = true
                self.btnBackward.alpha = 1.0
            }
            
            self.currentShuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
            self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
         
            if self.currentShuffleMode == .on || self.currentRepeatMode == .all {
                self.btnForward.isEnabled = true
                self.btnForward.alpha = 1.0
                self.btnBackward.isEnabled = true
                self.btnBackward.alpha = 1.0
            }
                
        } 
        else {
            self.btnForward.isEnabled = false
            self.btnBackward.isEnabled = false
            self.btnForward.alpha = 0.6
            self.btnBackward.alpha = 0.6
        }
        
        if AudioAd.shared.isAudioAdPlaying {
            self.btnForward.isEnabled = false
            self.btnBackward.isEnabled = false
            if AudioAd.shared.playerState == .pause {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_btn_state"), object: self, userInfo: ["playerstate":"IconPlay"])
            }
            else if AudioAd.shared.playerState == .play {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_btn_state"), object: self, userInfo: ["playerstate":"IconPause"])
            }
        }
    }
    
   
    
    //MARK: - Carasoul View
    func setUpCarasoulView(){
        self.carasoulView.delegate = self
        //MARK: - TODO Set Default Image for Carasaoul view
        self.posterArray.removeAll()
        for i in 0..<self.appd.currentQueue.count{
            if self.appd.currentQueue[i].posterUrl.isEmpty || self.appd.currentQueue[i].posterUrl == nil {
                self.posterArray.append("defaultimg")
            }
            else {
                self.posterArray.append(self.appd.currentQueue[i].posterUrl)
            }
        }
        self.carasoulView.backgroundColor = UIColor.clear
        self.carasoulView.setCarouselLayout(displayStyle: 1, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.gray, describedTitleColor: nil, layerColor: nil)
        self.carasoulView.setCarouselData(paths: self.posterArray, describedTitle: [""], isAutoScroll: false, timer: nil, defaultImage: "")
        self.carasoulView.setCarouselOpaque(layer: true, describedTitle: false, pageIndicator: true)
        self.carasoulView.isHidden = false
        if self.appd.currentQueue.count > 1 {
            self.carasoulView.scrollTotheIndexNo = self.appd.currentIndex
            //self.carasoulView.autoScrollToNextImageView()
        }
        
        //Hide carasoul view if ad is playing
        self.carasoulView.isHidden = AudioAd.shared.isAudioAdPlaying ? true : false
    }
    
    @objc open func callAudioLogWhilePlayStarts(){
        AudioPlayerManager.shared.delegate = self
    }
    
    //MARK: - Tap on the Mini View - Show Expanded Audio Player
    @objc func miniViewTap(){
        guard Audio.shared.miniPlayerIsLoading != true else {
            return
        }
        AudioAd.shared.currentAdPlayer = "PhoenixExpandedAudioPlayer"
        
        if self.playPauseBtn?.accessibilityIdentifier == "IconPause" {
            AudioAd.shared.playerState = .play
        }
        else if self.playPauseBtn?.accessibilityIdentifier == "IconPlay" {
            AudioAd.shared.playerState = .pause
        }


        let playerVc = PhoenixAudioMiniViewController.shared
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        self.isPollViewShowing = false
        
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            guard let tabBarController = self.tabBarControllerRef as? PhoenixTabbarViewController else{
                return
            }
        
            tabBarController.audioStickyPlayer.isHidden = true
            if let selectedViewController = self.tabBarControllerRef?.selectedViewController as? UINavigationController {
                playerVc.hidesBottomBarWhenPushed = true
                playerVc.isComingFromOffline = self.appd.isComingFromOffline
                playerVc.isPlaylist = self.isPlaylist
                playerVc.seasonUUID = self.seasonUUID
                playerVc.rootParentUuid = self.rootParentUuid
                AudioAd.shared.currentTrackInfo?.duration = AudioPlayerManager.shared.currentTrack?.displayableDurationString()
                self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
                selectedViewController.pushViewController(playerVc, animated: true)
            }
            self.appd.expandViewShowing = true
        } else if MuviTemplate.shared.activeTemplate == .Raiden {
            guard let tabBarController = self.tabBarControllerRef as? RaidenTabbarViewController else{
                return
            }
            
            tabBarController.audioStickyPlayer.isHidden = true
            if self.appd.targetName == Target.Chilling{
                
                if let selectedViewController = self.tabBarControllerRef?.selectedViewController as? UINavigationController {
                    // Check if the `playerVc` is already in the navigation stack
                    if !selectedViewController.viewControllers.contains(playerVc) {
                        playerVc.hidesBottomBarWhenPushed = true
                        playerVc.isComingFromOffline = self.appd.isComingFromOffline
                        playerVc.seasonUUID = self.seasonUUID
                        playerVc.rootParentUuid = self.rootParentUuid
                        AudioAd.shared.currentTrackInfo?.duration = AudioPlayerManager.shared.currentTrack?.displayableDurationString()
                        self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
                        selectedViewController.pushViewController(playerVc, animated: true)
                    }else{
//                        self.navigationController?.popViewController(animated: true)
                    }
                }
  
            }else{
                
                if let selectedViewController = self.tabBarControllerRef?.selectedViewController as? UINavigationController {
                    playerVc.hidesBottomBarWhenPushed = true
                    playerVc.isComingFromOffline = self.appd.isComingFromOffline
                    playerVc.seasonUUID = self.seasonUUID
                    playerVc.rootParentUuid = self.rootParentUuid
                    AudioAd.shared.currentTrackInfo?.duration = AudioPlayerManager.shared.currentTrack?.displayableDurationString()
                    self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
                    selectedViewController.pushViewController(playerVc, animated: true)
                }
                
                
            }
            self.appd.expandViewShowing = true
        }
    }
    
    
    //MARK: - Player Back Action
    @objc func playerBackAction() {
        DispatchQueue.main.async {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    
    @IBAction func mainPlayerBackAction(_ sender: Any) {
        DispatchQueue.main.async {
            if self.isPollViewShowing == true {
                self.hidePollView()
                return
            }
            AudioAd.shared.currentAdPlayer = "PhoenixAudioMiniViewController"
            self.appd.expandViewShowing = false
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func mainPlayerMenuAction(_ sender: Any) {
        DispatchQueue.main.async {
            
            guard self.appd.currentQueue.count > 0 else {
                return
            }
            
            //Hide Poll View If it Opens
            if self.isPollViewShowing {
                self.hidePollView()
            }
            
            var audioName = ""
            var audioPoster = ""
            var videoDuration = ""
            var contentId = ""
            if self.appd.currentQueue[self.appd.currentIndex] != nil {
                audioName = self.appd.currentQueue[self.appd.currentIndex].name
                audioPoster = self.appd.currentQueue[self.appd.currentIndex].posterUrl
                videoDuration = "00:\(AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "00:00")"
                contentId = self.appd.currentQueue[self.appd.currentIndex].permalink
            }
            let vc = PlayListStoryboardManager.instantiateViewController(.AudioPlayerMenuSheetViewController, from: .Playlist) as! AudioPlayerMenuSheetViewController
            vc.contentName = audioName
            vc.contentDuration = videoDuration
            vc.posterImageUrl = audioPoster
            vc.contentUuid = contentId
            vc.contentType = 2
            vc.delegate = self
            vc.isComingFromDetailsPage = false
            vc.isLive = self.appd.currentQueue[self.appd.currentIndex].isLive
            vc.bitrates = self.audioBitrates
            vc.selectedBitrate = self.selectedBitrate
            
            if Audio.shared.url == self.currentbitrateURL {
                vc.bitrates = self.audioBitrates
                vc.selectedBitrate = self.selectedBitrate
            } else {
                vc.bitrates = []
                vc.selectedBitrate = -1
            }
            
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true)
        }
    }
  
    //MARK: - Mini Audio Poster View
    func setupAudioImageView(){
        if self.nibName == "PhoenixAudioMiniViewController" {
            self.currentAdPlayer = "PhoenixAudioMiniViewController"
            
            if AudioAd.shared.isAudioAdPlaying {
                return
            }
            
            if posterUrl.hasSuffix("/"){
                self.posterUrl = ""
            }
            print("addd - setupAudioImageView")
            
            if self.posterUrl == "" || self.posterUrl == nil {
                self.playerHeaderImage.image = UIImage(named: "default-aod-img")
                self.playerHeaderImage.backgroundColor = .clear
                self.playerHeaderImage.contentMode = UIView.ContentMode.scaleAspectFill
                self.playerHeaderImage.layer.cornerRadius = 10
                self.playerHeaderImage.layer.masksToBounds = true
            } else {
                self.playerHeaderImage.kf.setImage(with: URL(string: self.posterUrl ), placeholder: nil, options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
                    self.playerHeaderImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.playerHeaderImage.backgroundColor = UIColor.clear
                    self.playerHeaderImage.contentMode = UIView.ContentMode.scaleAspectFill
                    self.playerHeaderImage.layer.cornerRadius = 10
                    self.playerHeaderImage.layer.masksToBounds = true
                }
            }
        }
    }
    
    //MARK: - Setup Audio Control Mini Buttons
    func setupAudioButtonStates(){
        if self.nibName == "PhoenixAudioMiniViewController" {
            self.currentAdPlayer = "PhoenixAudioMiniViewController"
            self.playPauseBtn.tintColor = UIColor.textColor()
            if self.appd.currentQueue.count > 0 && self.appd.currentQueue.count > self.appd.currentIndex {
                self.title = self.appd.currentQueue[self.appd.currentIndex].name
            }
            
            if !AudioAd.shared.isAudioAdPlaying {
                if AudioPlayerManager.shared.isPlaying() {
                    self.playPauseBtn.setImage(UIImage(named: "IconPause"), for: .normal)
                    self.playPauseBtn.tintColor = UIColor.textColor()
                    self.playPauseBtn.accessibilityIdentifier = "IconPause"
                    AudioAd.shared.playerState = .play
                } else {
                    if !self.loopAudio() {
                        self.playPauseBtn.setImage(UIImage(named: "IconPlay"), for: .normal)
                        self.playPauseBtn.tintColor = UIColor.textColor()
                        self.playPauseBtn.accessibilityIdentifier = "IconPlay"
                        AudioAd.shared.playerState = .pause
                    }
                }
            }
            
            //If Audio or ad is playing, equalizer should show
            if AudioPlayerManager.shared.isPlaying() || AudioAd.shared.isAudioAdPlaying {
                self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
                self.appd.isAudioPlaying = true
            } else {
                self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
                self.appd.isAudioPlaying = false
            }
        }
    }
    
    //MARK: - Update Slider Value Initially
    func initialSliderValues(){
        DispatchQueue.main.async {
            if self.nibName == "PhoenixAudioMiniViewController" {
                self.currentAdPlayer = "PhoenixAudioMiniViewController"
                self.playerSlider.value = 0.0
                self.playerSlider.maximumValue = 1.0
                self.playerSlider.maximumTrackTintColor = UIColor.descriptionTextColor()
                self.playerSlider.minimumTrackTintColor = UIColor.buttonColor()
                self.playerSlider.tintColor = UIColor.textColor()
                
                // MARK: Live/OnDemand Audio
                self.updateMiniAudioPlayer()
                
            } else if self.nibName == "PhoenixExpandedAudioPlayer" {
                self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
                self.playerControlView.backgroundColor = UIColor.clear
                self.playerMainSlider.tintColor = UIColor.textColor()
                self.playerStartTime.text = "00:00"
                self.playerStartTime.font = UIFont.lblNormal().withSize(12)
                self.playerStartTime.textColor = UIColor.textColor()
                
                self.playerEndTime.font = UIFont.lblNormal().withSize(12)
                self.playerEndTime.textColor = UIColor.textColor()
                self.playerEndTime.text = "00:00"
                
                self.playerMainSlider.value = 0.0
                self.playerMainSlider.maximumValue = 1.0
                self.playerMainSlider.isContinuous = true
                self.playerMainSlider.maximumTrackTintColor = UIColor.gray
                self.playerMainSlider.minimumTrackTintColor = UIColor.buttonColor()
                self.playerMainSlider.tintColor = UIColor.textColor()
                self.playerMainSlider.addTarget(self, action: #selector(self.audioSliderTouchDown(_:)), for: .touchDown)
                self.playerMainSlider.addTarget(self, action: #selector(self.audioSliderTouchUp(_:)), for: [.touchUpInside, .touchUpOutside])
                self.playerMainSlider.addTarget(self, action: #selector(self.cancelAudioSliderSeek(_:)), for: .touchCancel)
                
                // MARK: Live/OnDemand Audio
                self.updateAudioMainPlayerUI()
            }
        }
    }
    
    func clearThumbImage(size: CGSize = CGSize(width: 20, height: 20)) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return image
    }
    
    
    //MARK: - Audio Slider Scrubbing
    @objc func audioSliderTouchDown(_ slider: UISlider) {
        guard !AudioAd.shared.isAudioAdPlaying,
              let track = AudioPlayerManager.shared.currentTrack,
              let duration = track.durationInSeconds(), duration.isFinite, duration > 0 else { return }
        audioSliderSeekGeneration += 1
        audioSliderSeekTrack = track
        seeking = true
        AudioAd.shared.isSliderSeeking = true
        isAudioPlayerSeekStart = true
        isAudioPlayerSeekEnd = false
        sliderSeekStartTime = Int(track.currentTimeInSeconds())
    }

    @objc func audioSliderTouchUp(_ slider: UISlider) {
        guard seeking else { return }
        guard !AudioAd.shared.isAudioAdPlaying,
              let track = audioSliderSeekTrack,
              AudioPlayerManager.shared.currentTrack === track,
              let duration = track.durationInSeconds(), duration.isFinite, duration > 0 else {
            cancelAudioSliderSeek(slider)
            return
        }
        let generation = audioSliderSeekGeneration
        let progress = min(max(slider.value, 0), 1)
        sliderSeekEndTime = Int(progress * duration)
        // Hold playback-driven UI updates until the single committed seek finishes.
        AudioPlayerManager.shared.seek(toProgress: progress) { [weak self] finished in
            guard let self = self, self.audioSliderSeekGeneration == generation else { return }
            self.seeking = false
            self.audioSliderSeekTrack = nil
            AudioAd.shared.isSliderSeeking = false
            let sameTrack = AudioPlayerManager.shared.currentTrack === track
            self.isAudioPlayerSeekEnd = finished && sameTrack
            if !finished || !sameTrack {
                self.isAudioPlayerSeekStart = false
            }
            self.updatePlaybackTime(AudioPlayerManager.shared.currentTrack)
        }
    }

    @objc func cancelAudioSliderSeek(_ slider: UISlider) {
        guard seeking else { return }
        audioSliderSeekGeneration += 1
        audioSliderSeekTrack = nil
        seeking = false
        AudioAd.shared.isSliderSeeking = false
        isAudioPlayerSeekStart = false
        isAudioPlayerSeekEnd = false
        updatePlaybackTime(AudioPlayerManager.shared.currentTrack)
    }

    //MARK: - Update Song Information
    var notPlaying: Bool = false
    func updateSongInformation(with track: AudioTrack?){
        if AudioAd.shared.isAudioAdPlaying {
            return
        }
        
        AudioAd.shared.currentTrackInfo?.duration = track?.displayableDurationString() ?? "0:00"
        
        if self.nibName == "PhoenixAudioMiniViewController" {
            self.currentAdPlayer = "PhoenixAudioMiniViewController"
            
            print("self.appD.isAudioAddonPlaying", self.appd.isAudioAddonPlaying)
            
            if self.appd.isAudioAddonPlaying && self.appd.currentQueue.count == 1 {
                self.audioContentName?.text = self.appd.currentQueue[0].name
            }
            
            if self.appd.currentIndex >= self.appd.currentQueue.count {
                return
            }
            
            self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
            self.audioContentName?.text = self.appd.currentQueue[self.appd.currentIndex].name
            self.updateMiniPlayerCredits(self.appd.currentQueue[self.appd.currentIndex].cast)
            self.appd.posterUrl = self.appd.currentQueue[self.appd.currentIndex].posterUrl
            var posterURL = URL(string: self.appd.currentQueue[self.appd.currentIndex].posterUrl)
            if !self.appd.currentQueue[self.appd.currentIndex].posterUrl.starts(with: "http"){
                posterURL = URL(fileURLWithPath: self.appd.currentQueue[self.appd.currentIndex].posterUrl)
            }
            if self.appd.currentQueue[self.appd.currentIndex].posterUrl.hasSuffix("/"){
                self.appd.currentQueue[self.appd.currentIndex].posterUrl = ""
            }
            
            if !AudioAd.shared.isAudioAdPlaying {
                if (self.appd.currentQueue[self.appd.currentIndex].posterUrl) == ""{
                    self.playerHeaderImage.image = UIImage(named: "default-aod-img")
                    self.playerHeaderImage.backgroundColor = UIColor.textColor()
                    self.playerHeaderImage.layer.cornerRadius = 10
                    self.playerHeaderImage.layer.masksToBounds = true
                } else {
                    self.playerHeaderImage.kf.setImage(with: posterURL, placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
                        self.playerHeaderImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.playerHeaderImage.contentMode = UIView.ContentMode.scaleAspectFill
                        self.playerHeaderImage.backgroundColor = UIColor.textColor()
                        self.playerHeaderImage.layer.cornerRadius = 10
                        self.playerHeaderImage.layer.masksToBounds = true
                    }
                }
            }
        } else if self.nibName == "PhoenixExpandedAudioPlayer" {
            self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
            
            if self.appd.currentIndex >= self.appd.currentQueue.count
            {
                return
            }
            self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
            self.audioNameLabel?.text = self.appd.currentQueue[self.appd.currentIndex].name
            self.audioSingerNameLabel.text = self.appd.currentQueue[self.appd.currentIndex].cast

            self.playerStartTime.text = track?.displayablePlaybackTimeString() ?? "0:00"
            self.playerEndTime.text = track?.displayableDurationString() ?? "0:00"
            self.appd.posterUrl = self.appd.currentQueue[self.appd.currentIndex].posterUrl
            
            self.currentShuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
            self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
            
            //If repeatall or shuffle is enabled, then loop all audio for multi-part
            if self.appd.currentQueue.count > 1 && (self.currentShuffleMode == .on || self.currentRepeatMode == .all) {
                self.btnForward.isEnabled = true
                self.btnForward.alpha = 1.0
                self.btnBackward.isEnabled = true
                self.btnBackward.alpha = 1.0
            }
            else {
                self.btnForward.isEnabled = ((self.appd.currentIndex == self.appd.currentQueue.count - 1) ? false: true)
                self.btnForward.alpha = ((self.appd.currentIndex == self.appd.currentQueue.count - 1) ? 0.6 : 1.0)
                self.btnBackward.isEnabled = ((self.appd.currentIndex == 0) ? false: true)
                self.btnBackward.alpha = ((self.appd.currentIndex == 0) ? 0.6 : 1.0)
            }
            
        }
        self.updatePlaybackTime(track)
        if AudioPlayerManager.shared.isPlaying() {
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
    }
    
    //MARK: - Update Audio Track
    func updateTracks(){
        if self.appd.currentIndex <= self.appd.currentQueue.count - 1 {
            print("Audio Update Track Called :::: ")
            if self.appd.isSelectFromQueue || self.appd.playAllPlayList {
                return
            }
            let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
            self.appd.content_uniq_id = currentTrack.uniq_id
            self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
            self.appd.currentAudioPlayingId = currentTrack.movieStreamUniqID ?? ""
            
            // Audio live
            self.updateRepeatShuffleForLive()
            
            //Check Polls
            self.checkAudioPolls(contentUUID: currentTrack.movieStreamUniqID, CategoryUUIDs: currentTrack.categoryUUIDs)
            
            self.hidePollView()
            self.appd.isPlaying = false
            AudioPlayerManager.shared.stop()
            if self.appd.ambienceSoundIsPlaying{
                self.appd.ambiencePlayer1.stop()
            }
            PhoenixAudioMiniViewController.shared.phoenixAudioPlayerDelegate?.getCurrentAudioDetails(audioUuid: currentTrack.movieStreamUniqID, indexPath: self.appd.currentIndex)
            
            //Track Updated
            NotificationCenter.default.post(
                name: NSNotification.Name(rawValue: "currentTrackDidUpdate"),
                object: nil,
                userInfo: [
                    "audioUuid": currentTrack.movieStreamUniqID,
                    "index": self.appd.currentIndex
                ]
            )
            
          if self.appd.isComingFromOffline{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"updateNextTrack"), object: self, userInfo: nil)
          }else{
            self.getVideoDetails()
          }
          }
            //TODO: -  implement child addon
            /*self.getRelatedContent(contentUuid: currentTrack.movieStreamUniqID) {
                 self.getAddOns(contentUuid: currentTrack.movieStreamUniqID) {
                     self.getVideoDetails()
                 }
             }
             */
    }
    
    //MARK: - Update the Play Back Timer
    func updatePlaybackTime(_ track: AudioTrack?) {
        if self.currentAdPlayer == "PhoenixExpandedAudioPlayer" {
            if !AudioAd.shared.isAudioAdPlaying {
                self.playerEndTime?.text = track?.displayableDurationString() ?? "0:00"
            }
        }
        
        let currentTrackTime: Int = Int(track?.currentTimeInSeconds() ?? 0)
       
        //MARK: Slider is seeking
        if AudioAd.shared.isSliderSeeking == false {
            if self.isAudioPlayerSeekStart && self.isAudioPlayerSeekEnd {
                self.isAudioPlayerSeekStart = false
                self.isAudioPlayerSeekEnd = false
    
                //MARK: Get nearest left ad to play
                if AudioAd.shared.midRoll != nil && AudioAd.shared.midRoll?.count ?? 0 > 0 {
                    self.currentAudioTrackTime = Double(currentTrackTime)
                    self.getNearestLeftAd(seekstarttime: sliderSeekStartTime, seekendtime: sliderSeekEndTime, currenttracktime: currentTrackTime)
                }
            }
            else {
                //MARK: Play midroll audio ad
                if AudioAd.shared.midRoll != nil && AudioAd.shared.midRoll?[currentTrackTime]?.count ?? 0 > 0 && !AudioAd.shared.isAudioAdPlaying {
                    self.currentAudioTrackTime = Double(currentTrackTime)
                    AudioAd.shared.isAudioAdPlaying = true
                    self.playMidRoll(currentTrackTime)
                }
            }
        }
        
        if self.nibName == "PhoenixAudioMiniViewController" {
            self.currentAdPlayer = "PhoenixAudioMiniViewController"
            
            if !AudioAd.shared.isAudioAdPlaying {
                if AudioPlayerManager.shared.isPlaying() {
                    self.playPauseBtn.setImage(UIImage(named: "IconPause"), for: .normal)
                    self.playPauseBtn.tintColor = UIColor.textColor()
                    self.playPauseBtn.accessibilityIdentifier = "IconPause"
                    AudioAd.shared.playerState = .play
                } else {
                    if self.loopAudio() {
                        return
                    }
                    
                    self.playPauseBtn.setImage(UIImage(named: "IconPlay"), for: .normal)
                    self.playPauseBtn.tintColor = UIColor.textColor()
                    self.playPauseBtn.accessibilityIdentifier = "IconPlay"
                    AudioAd.shared.playerState = .pause
                }
            }
            
            // MARK: Live/OnDemand Audio
            self.updateMiniAudioPlayer()
            
        } else if self.nibName == "PhoenixExpandedAudioPlayer" {
            self.currentAdPlayer = "PhoenixExpandedAudioPlayer"
            
            if !seeking && !self.playerMainSlider.isTracking && !AudioAd.shared.isSliderSeeking {
                self.playerMainSlider.value = track?.currentProgress() ?? 0
            }
            
            // MARK: Live/OnDemand Audio
            self.updateAudioMainPlayerUI()
            
            if !AudioAd.shared.isAudioAdPlaying {
                if AudioPlayerManager.shared.isPlaying() {
                    self.btnPlayPause?.setImage(UIImage(named: "PauseCircle"), for: .normal)
                    self.btnPlayPause?.accessibilityIdentifier = "PauseCircle"
                    AudioAd.shared.playerState = .play
                } else {
                    if self.loopAudio() {
                        return
                    }
                    
                    self.btnPlayPause?.setImage(UIImage(named: "PlayCircle"), for: .normal)
                    self.btnPlayPause?.accessibilityIdentifier = "PlayCircle"
                    AudioAd.shared.playerState = .pause
                    self.playPauseBtn?.setImage(UIImage(named: "IconPlay"), for: .normal)
                    self.playPauseBtn?.accessibilityIdentifier = "IconPlay"
                }
                
                if !seeking && !self.playerMainSlider.isTracking && !AudioAd.shared.isSliderSeeking {
                    self.playerStartTime.text = track?.displayablePlaybackTimeString() ?? "0:00"
                }
            }
        }
        let infoCenter = MPNowPlayingInfoCenter.default()
        infoCenter.nowPlayingInfo?[MPNowPlayingInfoPropertyPlaybackRate] = 0.0
        infoCenter.nowPlayingInfo?[MPNowPlayingInfoPropertyElapsedPlaybackTime] = track?.currentTimeInSeconds()
    }
    
    
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    //MARK: - Play Pause Button Action For Mini Audio
    var isPlay:Bool = false
    @IBAction func playPauseAction(_ sender: Any) {
        //Audio ad
        guard !self.updateAdPlayerBtnState(AudioAd.shared.currentAdPlayer ?? "") else {
            return
        }
        
        if AudioPlayerManager.shared.isPlaying() {
            self.appd.timerObj?.invalidate()
            self.appd.isPlaying = false
            self.isPlay = false
            self.playPauseBtn.setImage(UIImage(named: "IconPlay"), for: .normal)
            self.playPauseBtn.accessibilityIdentifier = "IconPlay"
            AudioAd.shared.playerState = .pause
            self.playPauseBtn.tintColor = UIColor.textColor()
            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.callAudioLogs(watchStatus: "half_play", false)
            self.appd.isAudioPlaying = false
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniPlayStatus"), object: self, userInfo: ["data" : false])
            //self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
            AudioPlayerManager.shared.pause()
            if self.appd.ambienceSoundIsPlaying{
                self.appd.ambiencePlayer1.pause()
            }
            self.appd.isChillingAudioPlayingBefore = false
        } else {
            self.appd.isAudioPlaying = true
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniPlayStatus"), object: self, userInfo: ["data" : true])
            //self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
            self.appd.isPlaying = true
            self.isPlay = true
            self.playPauseBtn.setImage(UIImage(named: "IconPause"), for: .normal)
            self.playPauseBtn.accessibilityIdentifier = "IconPause"
            AudioAd.shared.playerState = .play
            self.playPauseBtn.tintColor = UIColor.textColor()
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            AudioPlayerManager.shared.play()
            if self.appd.isChiilingAmbienceChangedWhenPaused{
                if self.appd.defaultAmbienceSelectedFileurl != ""{
                    self.appd.ambiencePlayer1.playForChillingAmbience(urlString: self.appd.defaultAmbienceSelectedFileurl)
                
                    if defaults.float(forKey: "ambience_volume_value") != nil{
                        self.appd.ambiencePlayer1.player?.volume = defaults.float(forKey: "ambience_volume_value")
                    }
                    
                    self.appd.ambienceSoundIsPlaying = true
                }
            }else{
                if self.appd.ambienceSoundIsPlaying{
                    self.appd.ambiencePlayer1.play()
                }
            }
            self.appd.isChiilingAmbienceChangedWhenPaused = false
            self.appd.isChillingAudioPlayingBefore = true
        }
    }
    
    
    //MARK: - Slider Function For Mini Audio
    @IBAction func AudioSliderAction(_ sender: Any) {
        guard let _newProgress = self.playerSlider?.value else {
            return
        }
        AudioPlayerManager.shared.seek(toProgress: _newProgress)
    }
    
    
    
    
    //MARK: - Expanded Player Play Pause and Slider
    @IBAction func mainPlayerSliderAction(_ sender: Any) {
        guard let slider = sender as? UISlider, !AudioAd.shared.isAudioAdPlaying,
              let duration = AudioPlayerManager.shared.currentTrack?.durationInSeconds(),
              duration.isFinite, duration > 0 else { return }
        self.playerStartTime.text = AudioTrack.displayableString(from: TimeInterval(slider.value * duration))
        // Accessibility adjustments have no touch-down/up events.
        if !slider.isTracking && !seeking {
            audioSliderTouchDown(slider)
            audioSliderTouchUp(slider)
        }
    }
    
    //MARK: - Expanded Player Play Pause Action
    @IBAction func mainPlayerPlayPauseAction(_ sender: Any) {
        //Audio ad
        guard !self.updateAdPlayerBtnState(AudioAd.shared.currentAdPlayer ?? "") else {
            return
        }
        
        if AudioPlayerManager.shared.isPlaying() {
            self.appd.timerObj?.invalidate()
            self.appd.isPlaying = false
            self.isPlay = false
            self.btnPlayPause.layer.cornerRadius = 35
          self.btnPlayPause.backgroundColor = UIColor.clear
            self.btnPlayPause.tintColor = UIColor.textColor()
            self.btnPlayPause.layer.masksToBounds = true
            self.btnPlayPause.setImage(UIImage(named: "PlayCircle"), for: .normal)
            self.btnPlayPause.accessibilityIdentifier = "PlayCircle"
            AudioAd.shared.playerState = .pause
            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.callAudioLogs(watchStatus: "half_play", false)
            self.appd.isAudioPlaying = false
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
            AudioPlayerManager.shared.pause()
            if self.appd.ambienceSoundIsPlaying{
                self.appd.ambiencePlayer1.pause()
            }
            
        }  else {
            self.appd.isAudioPlaying = true
            self.appd.isPlaying = true
            self.isPlay = true
            self.btnPlayPause.layer.cornerRadius = 35
          self.btnPlayPause.backgroundColor = UIColor.clear
            self.btnPlayPause.tintColor = UIColor.textColor()
            self.btnPlayPause.layer.masksToBounds = true
            self.btnPlayPause.setImage(UIImage(named: "PauseCircle"), for: .normal)
            self.btnPlayPause.accessibilityIdentifier = "PauseCircle"
            AudioAd.shared.playerState = .play
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            self.callAudioLogs(watchStatus: "half_play", false)
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
            AudioPlayerManager.shared.play()
            if self.appd.ambienceSoundIsPlaying{
                self.appd.ambiencePlayer1.play()
            }
        }
    }
    
    //MARK: - This method called when player Ends - Player End Func
    @objc func AVPlayerItemDidPlayToEndTime(){
        guard !self.isAdAVPlayerEnd() else {
            return
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.audioAdEnded(_:)), name: NSNotification.Name(rawValue: "audio_ad_ended"), object: nil)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        
        //For expanded audio mini view, if carasoulview is not nil, call next track
        if self.appd.expandViewShowing {
            guard carasoulView != nil else {
                return
            }
        }
        if !self.appd.isAudioPlaying {
            return
        }
    
        if Audio.shared.itemSelected == true{
          return
        }
      
        self.appd.isSelectFromQueue = false
        self.appd.timerObj?.invalidate()
        self.endTime = Float64(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)
        self.callAudioLogs(watchStatus: "complete", false)
        self.triggerStreamRestrictionAPI(isSessionEnded: 1)
        //Close Poll View when the Audio End
        self.hidePollView()
        self.phoenixAudioPlayerDelegate?.audioPlaybackEnd(status: true)
        NotificationCenter.default.post(
            name: .audioPlaybackEnd,
            object: self,
            userInfo: ["status": true]
        )
        
        self.currentShuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
        self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
     
        if self.currentShuffleMode == .on {
            if self.currentRepeatMode == .all || (Audio.shared.nextShuffleSet.count != Audio.shared.shuffleLoop.count) {
                self.shuffleTrack()
            }
        }
        else {
            if currentRepeatMode == .off {
                self.repeatOffTrack()
            }
            else  if currentRepeatMode == .all {
                self.repeatAllTrack()
            }
            else if currentRepeatMode == .one {
                self.repeatOneTrack()
            }
        }
      self.appd.playbackStarted = false
    }
    
    @objc open func getNextAudioDetails(_ notification : Notification) {
        if appd.isContentAuthComplete {
            appd.isContentAuthComplete = false
            if let data = notification.userInfo as? [String: String] {
              //  self.getContentAuthorizationStatus(contentUUID: data["contentUUID"] ?? "", autoPlayType: data["autoPlayType"] ?? "")
            }
        }
    }
    
    //MARK: - Close Button Action Mini
    @IBAction func closeButtonAction(_ sender: Any) {
        //MARK: Audio Ad
        self.appd.expandViewShowing = false
        AudioAd.shared.preRoll = nil
        AudioAd.shared.midRoll = nil
        AudioAd.shared.postRoll = nil
        self.appd.isAudioPostRollPlaying = false
        AudioAd.shared.currentTrackInfo = nil
        AudioAd.shared.isSliderSeeking = false
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        
        self.appd.isMiniPlayerRunning = false
        self.aodDuration = Double(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0.0)
        self.closeAction?(true)
        NotificationCenter.default.post(Notification(name: Notification.Name(rawValue: "updateDeletePopupFrame")))

            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
            if Float((AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()) ?? 0.0) >= totalaudioDurationInseconds {
                self.is_active_stream_closed = 1
                self.callAudioLogs(watchStatus: "complete", false)
            } else {
                self.is_active_stream_closed = 1
                self.callAudioLogs(watchStatus: "half_play", false)
            }
            if UserDefaults.standard.string(forKey: "Episodepermalink") != "" {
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
            let def = UserDefaults.standard
            def.removeObject(forKey: "showMini")
            def.synchronize()
            self.appd.isRepeatAll = false
            self.appd.isRepeatone = false
            self.appd.isSuffle = false
            self.appd.currentQueue.removeAll()
            self.appd.videoUrl.removeAll()
            self.appd.currentList.removeAll()
            self.appd.currentListTitles.removeAll()
            self.episodeDetailsArray.removeAll()
            self.appd.myPlayListName.removeAll()
            self.appd.listsModelArray.removeAll()
            self.appd.timerObj?.invalidate()
            isClickDismis = true
            self.startTime = self.appd.strtTime
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.appd.selectedIndex = 0
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniClose"), object: self, userInfo: ["data" : true])
            AudioPlayerManager.shared.stop()
            if self.appd.ambienceSoundIsPlaying{
            self.appd.ambiencePlayer1.pause()
            self.appd.ambiencePlayer1.stop()
                self.appd.ambienceSoundIsPlaying = false
            }else{
                self.appd.ambiencePlayer1.pause()
                self.appd.ambiencePlayer1.stop()
            }
            AudioPlayerManager.shared.stop(clearQueue: true)
            self.triggerStreamRestrictionAPI(isSessionEnded: 1)
            self.playPauseBtn?.isEnabled = false
            self.appd.playRestartedAfterClearQueue = true
            self.appd.isAudioPlaying = false
            self.appd.currentAudioPlayingId = ""
            self.appd.isAudioAddonPlaying = false
            self.appd.currentIndex = 0
            phoenixAudioPlayerDelegate?.audioMiniClosed(playerStatus: true)
            self.view.removeFromSuperview()
            if MuviTemplate.shared.activeTemplate == .Phoenix {
              guard let tabBarController = self.tabBarControllerRef as? PhoenixTabbarViewController else{
                  return
              }
              tabBarController.audioStickyPlayer.isHidden = true
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
              guard let tabBarController = self.tabBarControllerRef as? RaidenTabbarViewController else{
                  return
              }
              tabBarController.audioStickyPlayer.isHidden = true
            }
    }
    
    private func playerClosedActions(){
        //MARK: Audio Ad
        AudioAd.shared.preRoll = nil
        AudioAd.shared.midRoll = nil
        AudioAd.shared.postRoll = nil
        self.appd.isAudioPostRollPlaying = false
        AudioAd.shared.currentTrackInfo = nil
        AudioAd.shared.isSliderSeeking = false
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        
        self.appd.isMiniPlayerRunning = false
        self.aodDuration = Double(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0.0)
        self.closeAction?(true)
        NotificationCenter.default.post(Notification(name: Notification.Name(rawValue: "updateDeletePopupFrame")))
        
        self.startTime = self.appd.strtTime
        self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
        let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
        if Float((AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()) ?? 0.0) >= totalaudioDurationInseconds {
            self.is_active_stream_closed = 1
            self.callAudioLogs(watchStatus: "complete", false)
            print("Full Complete")
        } else {
            self.is_active_stream_closed = 1
            self.callAudioLogs(watchStatus: "half_play", false)
            print("Half Play")
        }
        if UserDefaults.standard.string(forKey: "Episodepermalink") != "" {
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
        let def = UserDefaults.standard
        def.removeObject(forKey: "showMini")
        def.synchronize()
        self.appd.isRepeatAll = false
        self.appd.isRepeatone = false
        self.appd.isSuffle = false
        self.appd.currentQueue.removeAll()
        self.appd.videoUrl.removeAll()
        self.appd.currentList.removeAll()
        self.appd.currentListTitles.removeAll()
        self.episodeDetailsArray.removeAll()
        self.appd.myPlayListName.removeAll()
        self.appd.listsModelArray.removeAll()
        self.appd.timerObj?.invalidate()
        isClickDismis = true
        self.startTime = self.appd.strtTime
        self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
        self.appd.selectedIndex = 0
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniClose"), object: self, userInfo: ["data" : true])
        AudioPlayerManager.shared.stop()
        if self.appd.ambienceSoundIsPlaying{
            self.appd.ambiencePlayer1.pause()
            self.appd.ambiencePlayer1.stop()
            self.appd.ambienceSoundIsPlaying = false
        }else{
            self.appd.ambiencePlayer1.pause()
            self.appd.ambiencePlayer1.stop()
        }
        AudioPlayerManager.shared.stop(clearQueue: true)
        self.appd.playRestartedAfterClearQueue = true
        self.appd.isAudioPlaying = false
        self.appd.currentAudioPlayingId = ""
        self.appd.currentIndex = 0
    }
    
    
    
    //MARK: - Method to Return a Random String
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
    
  func setCarasoulView(autoPlayType: String){
    self.appd.currentIndex = self.audioCurrentIndex

    if autoPlayType == "left" || autoPlayType == "prev"{
        if self.carasoulView != nil {
            self.carasoulView.autoScrollToBeforeImageView()
            self.carasoulView.scrollTotheIndexNo = self.appd.currentIndex
        }
    }

    if autoPlayType == "right" || autoPlayType == "next" {
        if self.carasoulView != nil {
            self.carasoulView.autoScrollToNextImageView()
            self.carasoulView.scrollTotheIndexNo = self.appd.currentIndex
        }
    }

    self.updateTracks()
   }
  
    //Check content is authorized
    func getContentAuthorizationStatus(content:QueueModel,contentUUID: String, autoPlayType: String) {
        self.showLoader()
        
        if !content.isFreeContent && (defaults.string(forKey: "Keylogin") == nil) && (defaults.string(forKey: "UserIdForGuest") == nil) && UserDefaults.standard.string(forKey: "require_registration") == "1"{
            self.hideLoader()
            self.appd.isContentAuthComplete = true
            self.appd.window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_LOGIN_TO_PLAY_THE_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        isContentAuthorized(contentUUID: contentUUID) { status in
            self.appd.isContentAuthComplete = true

            if status == "true" || UserDefaults.standard.string(forKey: "require_registration") != "1" {
                self.setCarasoulView(autoPlayType: autoPlayType)
                return
            }

            else if status == "false" {
                self.hideLoader()
                
                if autoPlayType == "right" || autoPlayType == "next" {
                    if Audio.shared.shuffleLoop.count > 1 {
                        if let index = Audio.shared.shuffleLoop.firstIndex(of: self.audioCurrentIndex) {
                            Audio.shared.shuffleLoop.remove(at: index)
                        }
                    }
                    
                    self.appd.window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_PLAY_THE_NEXT_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                else if autoPlayType == "left" || autoPlayType == "prev" {
                    if Audio.shared.shuffleLoop.count > 1 {
                        if let index = Audio.shared.shuffleLoop.firstIndex(of: self.audioCurrentIndex) {
                            Audio.shared.shuffleLoop.remove(at: index)
                        }
                    }
                    
                    self.appd.window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_PLAY_THE_PREVIOUS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }

                return
            }

            else if status == "error_data_fetching" {
                self.hideLoader()
                self.appd.window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())

                return
            }
        }
    }
  
    //MARK: - Is Content Authorized
    func isContentAuthorized(contentUUID: String, completionHandler: @escaping (String) -> Void) {

        ApiGateway.shared.isContentAuthorized(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", contentUuid: contentUUID) { (output, error) in

            if let output = output {
                self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0

                if self.isAuthorized == 1 {
                    completionHandler("true")
                    return
                }
                else {
                    completionHandler("false")
                    return
                }
            }
            else {
                completionHandler("error_data_fetching")
                return
            }
        }
    }

    //MARK: - Get Video Details
    func getVideoDetails() {
        ApiGateway.shared.getVideoMediaDetails(self.appd.currentQueue[self.appd.currentIndex].movieStreamID) { (output, error) in
            if let output = output {
                self.hideLoader()
                
                if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                
                MuviPIPVideoPlayer.shared.destroy()
                //Close video player before audio player plays
                if self.appd.pictureInPictureController != nil {
                    if self.appd.pictureInPictureController.isPictureInPictureActive {
                        self.appd.stopPIP = true
                        self.appd.pictureInPictureController.stopPictureInPicture()
                    }
                }
                AudioPlayerManager.shared.pause()
                if self.appd.ambienceSoundIsPlaying{
                    self.appd.ambiencePlayer1.pause()
                }
                print("self.appD.videoUrl")
                print(self.appd.videoUrl.count)
                print(self.appd.videoUrl)
                if self.appd.currentQueue.count > 0{
                    self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
                    self.appd.audioCastName = self.appd.currentQueue[self.appd.currentIndex].cast
                    self.appd.posterUrl = self.appd.currentQueue[self.appd.currentIndex].bannerUrl
                    self.title = self.appd.currentQueue[self.appd.currentIndex].name
                }
                AudioPlayerManager.shared.addPlaybackTimeChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
                    self?.updatePlaybackTime(track)
                })
                
                
                //If audio ad exist, fetch ad data else play the audio content
                if output.data?.mediaDetails?.ad != nil && output.data?.mediaDetails?.ad?.adServerCode != nil {
                    self.getNextTrackAdData(adinfo: output.data?.mediaDetails?.ad, audioinfo: output.data?.mediaDetails?.audioDetails)
                }
                else {
                    let audioModel = output.data?.mediaDetails.map({ return
                        AudioPlayerModel(mediadetails: $0)
                    })
                    
                    //Audio live
                    let audioURL: String = audioModel?.getAudioURL() ?? ""
                    self.currentURL = audioURL
                    Audio.shared.url = audioURL
                    AudioPlayerManager.shared.play(urlString: audioURL)
                    
                    self.getAvailableBitrates() { bitrate, currenturl in
                        self.currentbitrateURL = currenturl
                        self.audioBitrates.removeAll()
                        self.audioBitrates = bitrate
                        self.selectedBitrate = (bitrate.count > 0) ? bitrate.first ?? -1 : -1
                    }
                    
                    if output.data?.mediaDetails?.audioDetails?.resumeTime ?? 0.0 > 0 && UserDefaults.standard.string(forKey: "Keylogin") != nil{
                        let time = CMTimeMake(value: Int64((output.data?.mediaDetails?.audioDetails?.resumeTime!)!), timescale: 1)
                        self.appd.resumePlay = true
                        AudioPlayerManager.shared.seek(toTime: time)
                    }
                }
                
                let audioInfo:[String:String] = [
                    "audioUuid": self.appd.currentQueue[self.appd.currentIndex].movieStreamID,
                    "index": "\(self.appd.currentIndex)"]
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "update_equalizer"), object: self, userInfo: audioInfo)

                let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                if targetName != "Sapphire" {
//                    AudioPlayerManager.shared.play(urlString: output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")
                
                    if self.appd.defaultAmbienceSelectedFileurl != ""{
                        self.appd.ambiencePlayer1.playForChillingAmbience(urlString: self.appd.defaultAmbienceSelectedFileurl)
                    
                        if defaults.float(forKey: "ambience_volume_value") != nil{
                            self.appd.ambiencePlayer1.player?.volume = defaults.float(forKey: "ambience_volume_value")
                        }
                        
                        self.appd.ambienceSoundIsPlaying = true
                    }
                }
            } else {
                if self.nibName == "PhoenixExpandedAudioPlayer" {
                    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_AUDIO_DETAILS_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    if self.currentShuffleMode == .on {
                        self.shuffleTrack()
                    } else{
                        self.nextTrack()
                    }
                }
            }
        }
    }
    
    //MARK: Get related content
    func getRelatedContent(contentUuid: String, completionHandler: @escaping () -> Void){
        if Reachability.isConnectedToNetwork() == true {
            let contentPerPage = (UIDevice.current.userInterfaceIdiom == .pad) ? 10 : 5
           
            ApiGateway.shared.getRelatedContentList(contentUuid, page: 1, perPage: contentPerPage) { (output, page, error) in
                if let output = output {
                    self.appd.relatedContentCount = output.relatedContentList?.pageInfo?.totalCount ?? 0
                    self.appd.relatedContent = output.relatedContentList?.relatedContentList ?? [RelatedContentList]()
                }
                
                completionHandler()
                return
            }
        }
    }
    
    func getAddOns(contentUuid: String, completionHandler: @escaping () -> Void) {
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getAddOnDetails(contentUuid) { (output, error) in
                if let output = output{
                    self.appd.addOnArray = output.addons?.addons?.filter{$0.mediaType != 0} ?? [AddOnList]()
                }
                
                completionHandler()
                return
            }
        }
    }
    
    //MARK: - Audio Logs
    open func callAudioLogs(watchStatus: String = "half_play", _ seeking:Bool) {
      guard self.appd.playbackStarted else {
          print("playbackstopped")
          return
        }
        //Do not trigger analytics api if content is not playing
        if watchStatus == "half_play" && AudioPlayerManager.shared.isPlaying() == false && AudioAd.shared.isAudioAdPlaying == false {
            return
        }
      if watchStatus == "start"{
        timeControlObserver?.invalidate()   // Optional but recommended
        timeControlObserver = nil
      }
        var resumsse:Float64 = 0
        resumsse = Float64(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)
        
        if self.appd.startOverAOD && resumsse > 0 {
            self.appd.startOverAOD = false
        }
        
        if self.appd.seeking == true && resumsse == 0.0{
            self.appd.seeking = false
            return
        }
        
        if self.appd.currentQueue.count <= 0{
        }else{
            if self.appd.currentQueue.count > self.appd.currentIndex {
                let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
                self.appd.content_uniq_id = currentTrack.uniq_id
                self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
            }
        }
        
        let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
        let calculatedPlayedLength = self.endTime - self.startTime
        self.played_length = "\(calculatedPlayedLength)"
        
        if self.played_length != "0.0" && watchStatus == "start" {
            self.totalPlaylength = 0.0
            self.played_length = "0.0"
            
            if (AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds()) != nil{
                self.endTime = Float64(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)
                self.startTime = self.endTime
                self.appd.strtTime = self.endTime
            }
            if self.appd.expandViewShowing{
                self.playerEndTime.text = AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0:00"
            }
        }
        
        if Double(self.played_length)! < 0.0{
            self.played_length = "0.0"
        }
        
        if isClickDismis {}
        else if seeking == true  {
            self.startTime  = self.seekTime
            self.appd.strtTime = self.seekTime
        }
        else if watchStatus == "complete" && startTime == 0.0 {
            self.played_length = "0.0"
        }
        else if watchStatus == "half_play" || watchStatus == "complete" || seeking == false{
            self.startTime = self.endTime
            self.appd.strtTime = self.endTime
        }
        
        let id:String = UserDefaults.standard.string(forKey: "id") ?? ""
        if UserDefaults.standard.string(forKey: "isStream") == "0" {
            self.is_streaming_restriction = 0
            self.is_active_stream_closed = 0
        } else {
            self.is_streaming_restriction = 1
        }
        
        if watchStatus == "complete" {
            totalPlaylength = Double(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0.0) - totalPlaylength
            self.played_length = String(totalPlaylength)
            self.totalPlaylength = 0.0
            resumsse = 0.0
        } else{
            if seeking {
             //   let seekPlayedLength = self.startTime - self.appd.mediaTotalPlayedLength
                let seekPlayedLength = Double(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0.0) - self.startTime
                self.played_length = String(seekPlayedLength)
             //   self.totalPlaylength = (Double(played_length) ?? 0.0) + self.appd.mediaTotalPlayedLength
              //  self.appd.mediaPlayedLength = Double(played_length) ?? 0.0
                self.appd.mediaTotalPlayedLength = totalPlaylength
            } else {
                totalPlaylength = (Double(played_length) ?? 0.0) + totalPlaylength
             //   self.appd.mediaPlayedLength = Double(played_length) ?? 0.0
                self.appd.mediaTotalPlayedLength = totalPlaylength
            }
        }
        
        self.customData =  self.appd.mediaCustomData
        self.aodDuration = Double(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0.0)
        
        var aodWatchStatus = watchStatus
        var aodPlayedLength = self.played_length
        var aodIndex = 0
        
        /********************************* Audio Live***************************/
        if self.appd.currentQueue.count > self.appd.currentIndex {
            aodIndex = self.appd.currentIndex
        }
        
        let currentTrack = self.appd.currentQueue[safe: aodIndex]
        if currentTrack?.isLive == 1 {
            if aodWatchStatus != "start" {
                aodWatchStatus = "half_play"
            }
            
            let playedValue = Double(self.played_length) ?? 0.0
            aodPlayedLength = String(Int(abs(playedValue)))
        }

        if resumsse <= self.aodDuration || currentTrack?.isLive == 1 {
            if appd.aodNextContentSelected{
                prevAodContentUuid = self.appd.content_uniq_id
                ApiGateway.shared.callMediaLog(contentUuid: self.appd.content_uniq_id, seasonUUID: seasonUUID, playedLength: aodPlayedLength, contentType: "1", mediaType: "2", resumeTime: "\(resumsse)", watchStatus: aodWatchStatus, contentParentUuid: self.rootParentUuid ?? "", isPlaylist: self.isPlaylist, mediaDuration: self.aodDuration, timeStamp: self.appd.timeStamp,maturityRating: maturityRatingMinAge, customData: self.customData)
                
                appd.aodNextContentSelected = false
            }
            
            else if !appd.aodNextContentSelected && prevAodContentUuid != self.appd.content_uniq_id{
                ApiGateway.shared.callMediaLog(contentUuid: self.appd.content_uniq_id, seasonUUID: seasonUUID, playedLength: aodPlayedLength, contentType: "1", mediaType: "2", resumeTime: "\(resumsse)", watchStatus: aodWatchStatus, contentParentUuid: self.rootParentUuid ?? "", isPlaylist: self.isPlaylist, mediaDuration: self.aodDuration, timeStamp: self.appd.timeStamp,maturityRating: maturityRatingMinAge, customData: self.customData)
            }
            else if !self.appd.content_uniq_id.isEmpty {
                ApiGateway.shared.callMediaLog(contentUuid: self.appd.content_uniq_id, seasonUUID: seasonUUID, playedLength: aodPlayedLength, contentType: "1", mediaType: "2", resumeTime: "\(resumsse)", watchStatus: aodWatchStatus, contentParentUuid: self.rootParentUuid ?? "", isPlaylist: self.isPlaylist, mediaDuration: self.aodDuration, timeStamp: self.appd.timeStamp,maturityRating: maturityRatingMinAge, customData: self.customData)
            }
        }
        
        if aodWatchStatus == "complete"{
            self.appd.timeStamp = ""
            self.totalPlaylength = 0.0
        }
    }
    
    
    //MARK: - Timer Function
    @objc open func timerFunctions(sender: Timer) {
        self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.callAudioLogs(watchStatus: "half_play", false)
    }
    
    //Seekbar Slider
    func makeCircleWith(size: CGSize = CGSize(width: 24, height: 24), backgroundColor: UIColor = UIColor.textColor()) -> UIImage? {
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
    
    
    //Setup Download Buttons
    //MARK: - Setup Download Button
    func setupDownloadButton(btnDownload:MuviDownloadButton){
        btnDownload.progressColor = UIColor.buttonColor()
        btnDownload.outlineColor = UIColor.buttonColor()
        btnDownload.progressTextColor = UIColor.buttonColor()
        btnDownload.downloadImageColor = UIColor.descriptionTextColor()
        btnDownload.progress = 0.0
        btnDownload.downloadImage = UIImage(named: "download_icon")
        btnDownload.downloadingImage = UIImage(named: "download_icon")
        btnDownload.downloadCompleteImage = UIImage(named: "download_icon")
        btnDownload.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
    }
    
}
//MARK: - Audio Player Manager Delegate
extension PhoenixAudioMiniViewController : AudioPlayerManagerDelegate {
    func audioAdPlayback(currentTrack: String?, rollType: Int?) {}

    func audioPlayerManager(playerState: AudioPlayerManagerState) {
        switch playerState {
        case .start:
            print("Player Start Here....")
            let nowDouble = Date().timeIntervalSince1970
            let timeStamp =  Int64(nowDouble*1000)
            self.appd.timeStamp = "\(timeStamp)"
            if Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0)) == 0.0 {
                self.log_id = "0"
                self.aodDuration = Double(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0.0)
                self.triggerStreamRestrictionAPI(isSessionEnded: 0)
                self.streamRestrictionTimerTrigger()
                self.checkRunningStatus()
            }
            break
        case .complete:
          Audio.shared.itemSelected = false
            break
        default:
            print("Default")
        }
    }
    
  func checkRunningStatus(){
    // Observe before starting playback
    timeControlObserver = AudioPlayerManager.shared.player?.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
      
      switch player.timeControlStatus {
      case .playing:
        print("Playback started")
        self?.appd.playbackStarted = true
        self?.callAudioLogs(watchStatus: "start", false)
        self?.appd.timerObj?.invalidate()
        self?.appd.timerObj = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self?.timerFunctions(sender:)), userInfo: nil, repeats: true)
        
      case .waitingToPlayAtSpecifiedRate:
        print("Buffering")
        
      case .paused:
        print("Paused")
        
      @unknown default:
        break
      }
    }
  }
  
    func audioPlayerMananager(manager: AudioPlayerManager, seekTime: CMTime) {
        self.seekTime = seekTime.seconds
        if self.appd.resumePlay {
            self.appd.seeking = true
            self.appd.resumePlay = false
            let nowDouble = Date().timeIntervalSince1970
            let timeStamp =  Int64(nowDouble*1000)
            self.appd.timeStamp = "\(timeStamp)"
            self.startTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.endTime = Float64(Float(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0.0))
            self.callAudioLogs(watchStatus: "half_play", false)
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
        } else {
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            let totalaudioDurationInseconds = String().secondsFromString(string: AudioPlayerManager.shared.currentTrack?.displayableDurationString() ?? "0.0")
            if self.appd.startOverAOD {
                self.played_length = ""
                self.appd.timeStamp = ""
                self.totalPlaylength = 0.0
                self.startTime = 0.0
                self.seekTime = 0.0
                self.appd.startOverAOD = false
                let callAudioLog = BlockOperation{
                    self.callAudioLogs(watchStatus: "start", false)
                }
                apiQueue.addOperation(callAudioLog)
            } else {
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
    }
    
    func stopPlay(){
        self.appd.timerObj?.invalidate()
        var enable_subs = LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_HAVE_EXCEEDED_THE_TOTAL_DURATION_LIMIT_FOR_PLAYING_THE_CONTENT)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: enable_subs, preferredStyle: .alert)
        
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

//MARK: - No Internet View
extension PhoenixAudioMiniViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
}

extension PhoenixAudioMiniViewController : AudioCarouselDelegate {
    func repeatSameTrack() {
        self.repeatOneTrack(isnexttrack: true)
    }
    
    func downloadImages(_ url: String, _ index: Int) {
        let imageView = UIImageView()
        imageView.kf.setImage(with: URL(string: url)!, placeholder: UIImage(), options: [.transition(.fade(1))], progressBlock: nil, completionHandler: { (downloadImage, error, cacheType, url) in
            self.carasoulView.images[index] = downloadImage ?? UIImage()
        })
    }
    func callBackFirstDisplayView(_ imageView: UIImageView, _ url: [String], _ index: Int) {
        if index <= url.count - 1 {
            if url[index] == "defaultimg" {
                imageView.image = UIImage(named: "default-aod-img")
            }
            else {
                if self.appd.isComingFromOffline{
//                  imageView.kf.setImage(with: URL(string: url[index])!, placeholder: UIImage(), options: [.transition(.fade(1))], progressBlock: nil, completionHandler: { (downloadImage, error, cacheType, url) in
//                      self.carasoulView.images[index] = downloadImage ?? UIImage()
//                  })
                    let imageURL = URL(fileURLWithPath: url[index])
                    imageView.image = UIImage(contentsOfFile: imageURL.path)
                }else{
                    imageView.kf.setImage(with: URL(string: url[index]))
                }
            }
        }
    }
    func moveToRight(_ scrollType: String) {
        if scrollType == "left" {
            if self.appd.currentIndex <= self.appd.currentQueue.count - 1 {
                if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
                    audioCurrentIndex = 0
                } else {
                    audioCurrentIndex = self.appd.currentIndex + 1
                }
                
                let repeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
                let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
                
                //If shuffle is on, get random index when carasoul scroll
                if shuffleMode == .on {
                    audioCurrentIndex = getShuffledIndex(false, true)
                }
              if self.appd.isComingFromOffline{
                self.setCarasoulView(autoPlayType: "right")
                return
              }
                if appd.isContentAuthComplete {
                    appd.isContentAuthComplete = false
                    getContentAuthorizationStatus(content:self.appd.currentQueue[self.audioCurrentIndex],contentUUID: self.appd.currentQueue[audioCurrentIndex].movieStreamID, autoPlayType: "right")
                }
            }
        }
        
        else if scrollType == "right" {
            if self.appd.currentIndex >= 1 || self.appd.currentIndex == 0 {
                if self.appd.currentIndex == 0 {
                    audioCurrentIndex = self.appd.currentQueue.count - 1
                } else{
                    audioCurrentIndex = self.appd.currentIndex - 1
                }
                
                let repeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
                let shuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
                
                //If shuffle is on, get random index when carasoul scroll
                if shuffleMode == .on {
                    audioCurrentIndex = getShuffledIndex(true, false)
                }
              if self.appd.isComingFromOffline{
                self.setCarasoulView(autoPlayType: "left")
                return
              }
                if appd.isContentAuthComplete {
                    appd.isContentAuthComplete = false
                    getContentAuthorizationStatus(content:self.appd.currentQueue[self.audioCurrentIndex],contentUUID: self.appd.currentQueue[audioCurrentIndex].movieStreamID, autoPlayType: "left")
                }
            }
        }
        
        /*
        if scrollType == "right" {
            if self.appd.currentIndex <= self.appd.currentQueue.count - 1 {
                if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
                    self.appd.currentIndex = 0
                } else {
                    self.appd.currentIndex += 1
                }
                self.updateTracks()
            }
        } else if scrollType == "left" {
            if (self.appd.currentIndex >= 1 || self.appd.currentIndex == 0) {
                if self.appd.currentIndex == 0 {
                    self.appd.currentIndex = self.appd.currentQueue.count - 1
                } else{
                    self.appd.currentIndex -= 1
                }
                self.updateTracks()
            }
        }
        */
    }
    
    func didSelectCarouselView(_ view: AudioCarousel, _ index: Int) {}
}

extension Int {
    static func random(in range: ClosedRange<Int>, excluding x: Int) -> Int {
        if range.contains(x) {
            let r = Int.random(in: Range(uncheckedBounds: (range.lowerBound, range.upperBound)))
            return r == x ? range.upperBound : r
        } else {
            return Int.random(in: range)
        }
    }
}

extension PhoenixAudioMiniViewController{
    @objc func closeAudioPlayer (){
        if self.appd.sleepTimerTime == 0 && self.appd.sleepTimer?.isValid ?? false == true{
            AudioPlayerManager.shared.stop()
            self.appd.sleepTimer?.invalidate()
            self.appd.currentAudioPlayingId = ""
            
            //Close Player Instance
            DispatchQueue.main.async {
                if self.isPollViewShowing == true {
                    self.hidePollView()
                }
            }
            
            self.closePlayerInstance()
            print("Player Closed here ::::: Fisrt Method Called")
        }
        else{
            self.appd.sleepTimerTime =  self.appd.sleepTimerTime-1
        }
    }
    
    private func popTopViewController() {
        if self.appd.expandViewShowing {
            DispatchQueue.main.async {
                self.appd.expandViewShowing = false
                self.appd.topViewController()?.navigationController?.popViewController(animated: true)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now()+0.2){
            print("Player Closed here ::::: Fisrt Method Called")
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                guard let tabBarController = self.appd.topViewController()?.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
                guard let tabBarController = self.appd.topViewController()?.tabBarController as? RaidenTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
            }
            UserDefaults.standard.removeObject(forKey: "TimerValue")
            self.phoenixAudioPlayerDelegate?.audioMiniClosed(playerStatus: true)
        }
    }
    
    func closePlayerInstance(){
        if let presentedVC = self.presentedViewController {
            DispatchQueue.main.async {
                presentedVC.dismiss(animated: true) {
                    self.popTopViewController()
                }
            }
        } else {
            self.popTopViewController()
        }
    }
}

//Playlist Delegate
extension PhoenixAudioMiniViewController :  AudioMenuSelectionAction {
    func selectedMenu(menuType: Int, contentUuid: String) {
        
        // Sleep Timer
        if menuType == 1 {
            DispatchQueue.main.async {
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.AUDIO_SLEEP, bundle: nil)
                let viewController : AudioSleepCustomTimerViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.AUDIO_SLEEP_TIMER_CUSTOM_VIEW_CONTROLLER) as! AudioSleepCustomTimerViewController
                viewController.hidesBottomBarWhenPushed = true
                viewController.modalPresentationStyle = .overFullScreen
                viewController.selectedType = 1
                viewController.closeMiniPlayer = {
                    self.playerClosedActions()
                    self.closePlayerInstance()
                }

                self.present(viewController, animated: true)
            }
        }
        
        // Add to Playlist
        else if menuType == 2 {
            guard Reachability.isConnectedToNetwork() else {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_MSG), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            DispatchQueue.main.async {
                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                    self.gotoLoginPage()
                    return
                }
                
                let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
                vc.contentUuid = contentUuid
                vc.isComingFromPlayerVc = true
                vc.selectedPlaylistType = 2
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
        
        // Ambience
        else if menuType == 3 && self.appd.targetName == Target.Chilling{
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
            viewController.ambienceMenuFrom = .detailPage
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
            
        }
        
        // Share
        else if menuType == 4 {
            guard Reachability.isConnectedToNetwork() else {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_MSG), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            self.shareContent()
        }
        
        // Audio Quality
        else if menuType == 5 {
            DispatchQueue.main.async {
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.AUDIO_SLEEP, bundle: nil)
                let viewController : AudioSleepCustomTimerViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.AUDIO_SLEEP_TIMER_CUSTOM_VIEW_CONTROLLER) as! AudioSleepCustomTimerViewController
                viewController.hidesBottomBarWhenPushed = true
                viewController.modalPresentationStyle = .overFullScreen
                viewController.selectedType = 2
                viewController.delegate = self
                viewController.audioBitrates = self.audioBitrates
                viewController.selectedBitrate = self.selectedBitrate
                viewController.closeMiniPlayer = {
                    self.playerClosedActions()
                    self.closePlayerInstance()
                }

                self.present(viewController, animated: true)
            }
            
            return
        }
    }
}

extension PhoenixAudioMiniViewController {
    
    func showLoader() {
        self.btnPlayPause?.isHidden = true
        self.loaderView?.isHidden = false
        self.loaderView?.color = UIColor.textColor()
        self.loaderView?.type = .circleStrokeSpin
        self.loaderView?.startAnimating()
    }
    
    func hideLoader() {
        self.btnPlayPause?.isHidden = false
        self.loaderView?.isHidden = true
    }
}

//MARK: - Next & Previous
extension PhoenixAudioMiniViewController {
    
    //Next button action
    @IBAction func btnNextAction(_ sender: Any) {
        if self.currentShuffleMode == .on {
            self.shuffleTrack(isPrev: false, isNext: true)
        }
        else if self.currentRepeatMode == .one {
            self.repeatOneTrack(isnexttrack: true)
        }
        else{
            self.nextTrack()
        }
    }
    
    //Previous button action
    @IBAction func btnPreviousAction(_ sender: Any) {
        if self.currentShuffleMode == .on {
            self.shuffleTrack(isPrev: true, isNext: false)
        }
        else if self.currentRepeatMode == .one {
            self.repeatOneTrack(isnexttrack: true)
        }
        else {
            self.previousTrack()
        }
    }
    
    //Play next track
    public func nextTrack() {
        if self.appd.currentIndex < self.appd.currentQueue.count - 1 {
            
            let nextTrackIndex = self.appd.currentIndex + 1
            self.audioCurrentIndex = nextTrackIndex
            if nextTrackIndex <= self.appd.currentQueue.count - 1 {
               
              let nextTrackUUID = self.appd.currentQueue[nextTrackIndex].movieStreamID
              if self.appd.isComingFromOffline{
                self.setCarasoulView(autoPlayType: "right")
                return
              }
                if appd.isContentAuthComplete {
                    appd.isContentAuthComplete = false
                    self.audioCurrentIndex = self.appd.currentIndex + 1
                    
                    //Check Next Track is Authorized to play
                    self.getContentAuthorizationStatus(content:self.appd.currentQueue[self.audioCurrentIndex],contentUUID: nextTrackUUID, autoPlayType: "next")
                }
            }
            
            if self.carasoulView != nil  {
                self.isButtonClicked = true
            }
            
            self.btnForward?.isSelected = true
        }
        else if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
            if self.currentRepeatMode == .all {
                self.repeatAllTrack(isNext: true)
            }
        }
    }
    
    //Play previous track
    public func previousTrack(){
        if (self.appd.currentIndex >= 1) {
            let prevTrackIndex = self.appd.currentIndex - 1
            self.audioCurrentIndex = prevTrackIndex
            let prevTrackUUID = self.appd.currentQueue[prevTrackIndex].movieStreamID
          if self.appd.isComingFromOffline{
            self.setCarasoulView(autoPlayType: "left")
            return
          }
            if appd.isContentAuthComplete {
                appd.isContentAuthComplete = false
                self.audioCurrentIndex = self.appd.currentIndex - 1
                self.getContentAuthorizationStatus(content:self.appd.currentQueue[self.audioCurrentIndex],contentUUID: prevTrackUUID, autoPlayType: "prev")
            }
        
            self.btnForward?.isSelected = true
        } 
        else {
            self.appd.currentIndex = self.appd.currentQueue.count - 1
            
            if self.carasoulView != nil {
                self.carasoulView.scrollTotheIndexNo = self.appd.currentIndex
                self.carasoulView.autoScrollToBeforeImageView()
            }
            
            self.btnForward?.isSelected = true
            self.btnBackward?.isEnabled = false
            self.updateTracks()
        }
    }
}

//MARK: - Repeat & Shuffle
extension PhoenixAudioMiniViewController {
    
    //Setup repeat and shuffle button
    func setUpRepeatShuffleBtn(){
        Audio.shared.nextShuffleSet = getShuffledArray()
        
        //Single-part: No shuffle, only repeat feature
        if self.appd.currentQueue.count == 1 {
            self.btnSuffel?.isHidden = true
            self.btnRepeat?.isHidden = false
            self.btnRepeat?.isEnabled = true
            
            // MARK: Audio Live
            //For audio live, repeat is disabled
            if self.appd.currentQueue[0].isLive == 1 {
                self.btnRepeat?.isEnabled = false
                self.btnRepeat?.tintColor = UIColor.textColor()
            }
            else {
                self.shuffleOff()
                self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
                
                if self.currentRepeatMode == .off {
                    self.repeatOff()
                }
                else if self.currentRepeatMode == .all {
                    self.repeatAll()
                }
                else if self.currentRepeatMode == .one {
                    self.repeatOne()
                }
            }
        }
        
        //Multi-part: Shuffle and repeat feature available
        else {
            self.btnSuffel?.isHidden = false
            self.btnSuffel?.isEnabled = true
            self.btnRepeat?.isHidden = false
            self.btnRepeat?.isEnabled = true
            
            // MARK: Audio Live
            //For audio live, repeat and shuffle are disabled
            if self.appd.currentQueue[self.appd.currentIndex].isLive == 1 {
                self.btnRepeat?.isEnabled = false
                self.btnSuffel?.isEnabled = false
                self.btnRepeat?.tintColor = UIColor.textColor()
                self.btnSuffel?.tintColor = UIColor.textColor()
            }
            else {
                
                self.currentShuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
                self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
                
                if self.currentShuffleMode == .on && self.currentRepeatMode == .off {
                    self.shuffleOn()
                    self.repeatOff()
                }
                else if self.currentShuffleMode == .on && self.currentRepeatMode == .all {
                    self.shuffleOn()
                    self.repeatAll()
                }
                else if self.currentShuffleMode == .off && self.currentRepeatMode == .all {
                    self.shuffleOff()
                    self.repeatAll()
                }
                else if self.currentShuffleMode == .off && self.currentRepeatMode == .one {
                    self.shuffleOff()
                    self.repeatOne()
                }
                else {
                    self.shuffleOff()
                    self.repeatOff()
                }
            }
        }
        
        //If ad is playing hide repeat and shuffle btn
        if AudioAd.shared.isAudioAdPlaying {
            if self.appd.currentQueue.count == 1 {
                self.btnRepeat?.isEnabled = false
            }
            else if self.appd.currentQueue.count > 1 {
                self.btnSuffel?.isEnabled = false
                self.btnRepeat?.isEnabled = false
            }
        }
    }
    
    //Repeat button action
    @IBAction func btnRepeatAction(_ sender: Any) {
        Audio.shared.repeatone = false
        self.toggleRepeat(self.currentRepeatMode)
    }
    
    //Shuffle button action
    @IBAction func btnSuffelAction(_ sender: Any) {
        Audio.shared.repeatone = false
        self.toggleShuffle(self.currentShuffleMode)
    }
}

//MARK: - Share
extension PhoenixAudioMiniViewController {
    func shareContent() {
        DispatchQueue.main.async {
//            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
//                self.gotoLoginPage()
//                return
//            }
            
            if self.appd.audioContentData.count > 0 {
                ProgressIndicator.shared.show()
                
                let audioContentData = self.appd.audioContentData.filter({$0.contentUuid ==  self.appd.content_uniq_id})
                if audioContentData.count > 0 {
                    var selectedcontentuuid = ""
                    var selectedparentuuid = ""
                    var selectedseasonuuid = ""
                    var selectedstructureuuid = ""
                    var selectedisparent = 0
                    var contentlevel = "0"
                    
                    let childContentData = audioContentData[0]
                    
                    //Single part content
                    if childContentData.contentLevel == 0 && childContentData.isParent == 0 {
                        selectedcontentuuid = childContentData.contentUuid ?? ""
                        selectedparentuuid = childContentData.contentUuid ?? ""
                        selectedseasonuuid = ""
                        selectedstructureuuid = ""
                        selectedisparent = childContentData.isParent ?? 0
                        contentlevel = "0"
                    }
                    
                    //2-level child content
                    else if childContentData.contentLevel == 1 && childContentData.isParent == 0 {
                        selectedcontentuuid = childContentData.contentUuid ?? ""
                        selectedparentuuid = childContentData.rootParentUuid ?? ""
                        selectedseasonuuid = childContentData.rootParentUuid ?? ""
                        selectedstructureuuid = childContentData.structureUuid ?? ""
                        selectedisparent = childContentData.isParent ?? 0
                        contentlevel = "1"
                    }
                    
                    //3-level child content
                    else if childContentData.contentLevel == 2 && childContentData.isParent == 0 {
                        selectedcontentuuid = childContentData.contentUuid ?? ""
                        selectedparentuuid = childContentData.rootParentUuid ?? ""
                        selectedseasonuuid = childContentData.contentParentUuid ?? ""
                        selectedstructureuuid = childContentData.structureUuid ?? ""
                        selectedisparent = childContentData.isParent ?? 0
                        contentlevel = "2"
                    }
                    
                  if selectedcontentuuid != selectedparentuuid{
                    let deeplinkData = Deeplink(contentUuid: selectedcontentuuid,
                                                rootParentUuid: selectedparentuuid,
                                                seasonUuid: selectedseasonuuid,
                                                structureUuid: selectedstructureuuid,
                                                isParent: "\(selectedisparent)",
                                                contentLevel: contentlevel,
                                                contentAssetType: "2",
                                                isPlaylist: self.isPlaylist == 1 ? "1" : "0",
                                                contentCreatedBy: self.customData.contentCreatedBy,
                                                maturityRating: "\(childContentData.maturityRating ?? 0)",
                                                userType: childContentData.userType,
                                                contentName: childContentData.contentName,
                                                contentPoster: childContentData.posters?.mobileApps?[0].fileUrl ?? "")
                    deeplinkData.shareContent(from: self)
                  }else{
                    let deeplinkData = Deeplink(contentUuid: selectedcontentuuid,
                                                rootParentUuid: selectedparentuuid,
                                                seasonUuid: selectedseasonuuid,
                                                structureUuid: selectedstructureuuid,
                                                isParent: "\(selectedisparent)",
                                                contentLevel: contentlevel,
                                                contentAssetType: "2",
                                                isPlaylist: "0",
                                                contentCreatedBy: self.customData.contentCreatedBy,
                                                maturityRating: "\(childContentData.maturityRating ?? 0)",
                                                userType: childContentData.userType,
                                                contentName: childContentData.contentName,
                                                contentPoster: childContentData.posters?.mobileApps?[0].fileUrl ?? "")
                    deeplinkData.shareContent(from: self)
                  }
                    return
                }
            }
            
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
    }
    
    func gotoLoginPage() {
        let currentTemplate = MuviTemplate.shared.activeTemplate
        switch currentTemplate {
            
        case .Phoenix:
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
            let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
            viewController.mainTabbar = self.tabBarController
            viewController.modalPresentationStyle = .overFullScreen
            self.present(viewController, animated: false, completion: nil)
            return
            
        case .Raiden:
            let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
            let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
            viewController.mainTabbar = self.tabBarController
            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false, completion: nil)
            return
            
        default:
            break
        }
    }
}


extension PhoenixAudioMiniViewController: PollViewDelegate {
    func setUpAudioPolls(){
        self.pollButton?.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        self.pollButton?.layer.cornerRadius = 15
        self.pollButton?.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.POLLS), for: .normal)
        self.pollButton?.setImage(UIImage(named: "pollPlayerIcon"), for: .normal)
        self.pollButton?.tintColor = .white
        self.pollButton?.titleLabel?.font = UIFont.lblNormal().withSize(12)
        self.pollButton?.setTitleColor(.white, for: .normal)
        
        self.pollButton?.isHidden = true
    }
    
    func setPollInnerView(){
        // Remove existing poll view if present
        pollInnerView?.removeFromSuperview()

        // Initialize PollView
        pollInnerView = PollView(frame: .zero)
        pollInnerView.delegate = self
        pollInnerView.isFullScreen = false
        pollInnerView.isHidden = true
        pollInnerView.translatesAutoresizingMaskIntoConstraints = false
        pollInnerView.tag = 9999

        self.view.addSubview(pollInnerView)

        // Calculate navigation bar + status bar height
        let statusBarHeight: CGFloat
        if #available(iOS 13.0, *) {
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
            statusBarHeight = windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        } else {
            statusBarHeight = UIApplication.shared.statusBarFrame.height
        }

        let navigationBarHeight: CGFloat = navigationController?.navigationBar.frame.height ?? 44.0
        let totalTopHeight = statusBarHeight + navigationBarHeight
        let screenHeight = UIScreen.main.bounds.height
        let desiredHeight = (UIScreen.main.bounds.width * 9 / 16) + totalTopHeight
        self.potratitPollScreenHeight = screenHeight - desiredHeight

        self.updatePollViewConstratints(parentView: self.view)
    }
    
    
    // MARK: - Update the Constraint
    func updatePollViewConstratints(parentView: UIView) {
        guard let pollInnerView = pollInnerView else { return }
        
        pollInnerView.layoutMargins = .zero
        pollInnerView.deactivateAllConstraints()
        
        parentView.setNeedsLayout()
        parentView.layoutIfNeeded()
        
        pollInnerView.updateConstraints()
        
        //Make all Constraint Zero
        pollInnerView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            pollInnerView.leadingAnchor.constraint(equalTo: parentView.leadingAnchor),
            pollInnerView.trailingAnchor.constraint(equalTo: parentView.trailingAnchor),
            pollInnerView.heightAnchor.constraint(equalToConstant: self.potratitPollScreenHeight),
            pollInnerView.bottomAnchor.constraint(equalTo: parentView.bottomAnchor)
        ])

        pollInnerView.updateConstraintsBottomSheet(isFullScreen: false)

        parentView.setNeedsLayout()
        parentView.layoutIfNeeded()
    }
    
    
    func showPollView() {
        guard let pollInnerView = self.pollInnerView else { return }

        // Prepare for display
        pollInnerView.isHidden = false
        pollInnerView.isUserInteractionEnabled = true
        pollInnerView.mainView.isUserInteractionEnabled = true
        self.view.bringSubviewToFront(pollInnerView)

        // Animate fade-in
        UIView.animate(withDuration: 0.3) {
            pollInnerView.alpha = 1
        }

        // Update content
        self.isPollViewShowing = true
        self.isPollShowing = true
        pollInnerView.selectedPollsQuestionIndex = 0
        pollInnerView.attemptedQuestions = 1
        pollInnerView.loadPollData()
        pollInnerView.updatePollViewText()
        pollInnerView.pollTableView.reloadData()
    }
    
    func hidePollSheetView(){
        if self.pollInnerView != nil {
            UIView.animate(withDuration: 0.3, animations: {
                self.pollInnerView.alpha = 0
            }) { _ in
                self.pollInnerView.isHidden = true
                self.isPollViewShowing = false
                
                self.pollsViewModel.newPollData.removeAll { $0.isResultUpdated == true }
                
                DispatchQueue.main.async {
                    self.pollInnerView.pollTableView.reloadData()
                }
            }
        }
    }
    
    
    func hidePollView(){
        if self.pollInnerView != nil {
            UIView.animate(withDuration: 0.3, animations: {
                self.pollInnerView.alpha = 0
            }) { _ in
                self.pollInnerView.isHidden = true
                self.isPollViewShowing = false
                
                self.pollsViewModel.newPollData.removeAll { $0.isResultUpdated == true }
                
                //Hide Poll CTA
                if self.pollsViewModel.newPollData.count > 0 {
                    self.isPollShowing = true
                    self.pollButton?.isHidden = false
                } else {
                    self.isPollShowing = false
                    self.pollButton?.isHidden = true
                }
                
                DispatchQueue.main.async {
                    self.pollInnerView.pollTableView.reloadData()
                }
            }
        }
    }
    
    func closePollView(isAllPollSubmitted: Bool) {
        self.hidePollView()
        if isAllPollSubmitted {
            self.isPollShowing = false
            self.pollButton?.isHidden = true
        } else {
            self.isPollShowing = true
            self.pollButton?.isHidden = false
        }
    }
    
    @IBAction func pollButtonAction(_ sender: Any) {
        if self.isPollViewShowing {
            return
        }
        self.showPollView()
    }
    
    func checkAudioPolls(contentUUID: String, CategoryUUIDs: [String]) {
        // Clear previous poll data
        self.pollsViewModel.newPollData.removeAll()
        print("Polls for the Song :::: Content UUID ::::\(contentUUID) and Categories UUIDs :::: \(CategoryUUIDs)")

        // Reset poll UI
        self.isPollShowing = false
        self.pollButton?.isHidden = true
    
        
        
        //Return for Offline
        if self.isComingFromOffline {
            return
        }
        
        if AudioAd.shared.isAudioAdPlaying {
            return
        }

        // Setup poll metadata
        self.pollsViewModel.category = CategoryUUIDs
        self.pollsViewModel.contentUuid = contentUUID
        
        //Categories
        var currentContent = ContentList()
        currentContent.contentUuid = contentUUID
        
        //Assign the Categories
        let categoriesArray = CategoryUUIDs.map { uuid -> categoriesData in
            var category = categoriesData()
            category.categoryUuid = uuid
            category.categoryName = ""
            return category
        }
        currentContent.categories = categoriesArray
        
        self.pollsViewModel.currentContentList = currentContent
        
        
        print("Audio Player Category UUID :::: \(String(describing: CategoryUUIDs))")
        
        // Check poll availability
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            if let isPollEnabled = UserDefaults.standard.value(forKey: UDKey.IS_POLL_ENABLED) as? String, isPollEnabled == "1" {
                self.checkPolls(contentUUID: contentUUID, categoryArray: self.pollsViewModel.category) { [weak self] success in
                    guard let self = self else { return }
                    DispatchQueue.main.async {
                        if success {
                            if AudioAd.shared.isAudioAdPlaying {
                                self.isPollShowing = false
                                self.pollButton?.isHidden = true
                            } else {
                                self.isPollShowing = true
                                self.pollButton?.isHidden = false
                            }
                        } else {
                            self.isPollShowing = false
                            self.pollButton?.isHidden = true
                        }
                    }
                }
            } else {
                self.isPollShowing = false
                self.pollButton?.isHidden = true
            }
        }
    }

    
    //MARK: - Check POLL Available or Not
    public func checkPolls(contentUUID: String, categoryArray: [String], completion: @escaping (Bool) -> Void){
        self.pollsViewModel.getAllPollsData(contentId: contentUUID, categoryArray: categoryArray) { success in
            DispatchQueue.main.async {
                if success == true {
                   completion(true)
                } else {
                    completion(false)
                }
            }
        }
    }
    
    func fetchCategorySubPolls(CategoryUUIDs: [String], contentUUID: String){
        // Setup poll metadata
        self.pollsViewModel.category = CategoryUUIDs
        self.pollsViewModel.contentUuid = contentUUID
        
        //Categories
        var currentContent = ContentList()
        currentContent.contentUuid = contentUUID
        
        //Assign the Categories
        let categoriesArray = CategoryUUIDs.map { uuid -> categoriesData in
            var category = categoriesData()
            category.categoryUuid = uuid
            category.categoryName = ""
            return category
        }
        currentContent.categories = categoriesArray
        
        self.pollsViewModel.currentContentList = currentContent
        
        print("Audio Player Category UUID :::: \(String(describing: CategoryUUIDs))")
    }
}

//MARK: - Stream Restriction
extension PhoenixAudioMiniViewController {
    
    @objc func streamRestrictionTimerTrigger() {
        self.triggerStreamRestrictionAPI()
    }
    
    func triggerStreamRestrictionAPI(isSessionEnded: Int = 0) {
        self.setStreamRestriction(contentUuid: self.appd.content_uniq_id, contentType: 2, isSessionEnded: isSessionEnded, mediaType: 2)
    }
    
    func setStreamRestriction(contentUuid: String, contentType: Int, isSessionEnded: Int, mediaType: Int) {
        ApiGateway.shared.streamRestriction(contentUuid: contentUuid, contentType: contentType, isSessionEnded: isSessionEnded, mediaType: mediaType) { output, error in
           
            if let error = error {}
            else if let output = output {}
        }
    }
}
