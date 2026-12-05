//
//  PhoenixPlayerViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 11/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import MuviPlayer
import MediaPlayer
import Alamofire
import Muvi6APISDK
import AVKit
import GoogleInteractiveMediaAds
import AVFoundation
import QuickLook
import SwiftUI

enum StreamingType: String {
    case live_content = "LIVE"
    case vod_content = "VOD"
}

protocol PlayerDelegate: AnyObject{
    func fullscreenButtonTapped(isFullScreen:Bool,isVideoVertical:Bool,item:MuviPlayerItem?)
    func playbackDidEnd()
    func backButtonTabbed()
    func previoutButtonTapped(media: MediaQueueModel)
    func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool)
    func adPlayCompleted()
    func pauseAd()
    func airPlayConnectionChanged(status: Bool)
    func airPlayConnected(status: Bool)
    func pollsButtonTapped(status: Bool)
//    func playerInterrupted()
}

extension PlayerDelegate {
    // Making the below protocol functions optional
    func adPlayCompleted() {}
    func pauseAd() {}
}


extension PlayerDelegate {
    func airPlayConnectionChanged(status: Bool){}
    func airPlayConnected(status: Bool){}
    func pollsButtonTapped(status: Bool){}
}

class PhoenixPlayerViewController: UIViewController, UINavigationControllerDelegate {

    
    @IBOutlet weak var playerViewContainerHeight: NSLayoutConstraint!
    @IBOutlet weak var playerViewContainer: UIView!
    
    @IBOutlet weak var playerViewContainerWidth: NSLayoutConstraint!
    weak var playerDelagte : PlayerDelegate?
    var multipartPIPViewController: UIViewController?
    private let airPlayRoutePickerCoordinator = AirPlayRoutePickerCoordinator()
    private weak var lastCompletedPlayerItem: MuviPlayerItem?
    private var shouldStartNextEpisodeWhenReady = false
    var phoenixDetailsPage: PhoenixDetailsPageViewController?
    var phoenixMultiPartDetailsPage: PhoenixMultipartDetailsViewController?
    var phoenixVideoPlaylistPage: PhoenixVideoPlaylistViewController?
    var videoPlaylistDetailsPage: VideoUserPlaylistDetailsViewController?
    var epgChannelDetailsPage: EPGDetailsPageViewController?
    
    static let shared = PhoenixPlayerViewController(nibName: "PhoenixPlayerViewController", bundle: nil)
    var appD = UIApplication.shared.delegate as! AppDelegate
    var objectC = Controller()
    
    var prevMedia       = MediaQueueModel()
    var nextMedia       = MediaQueueModel()
    var currentMedia    = MediaQueueModel()
    
    var autoPlayView    : AutoPlayView!
    var contentName:String = ""
    var muviPlayerData  : MuviPlayerModel?{
        didSet{
            self.setWaterMark()
        }
    }
    var autoPlayContent : AutoPlayData?
    
    
    var playerView = MuviPlayerView()
    private var airPlayPlaybackObservation: NSKeyValueObservation?
    private weak var airPlayObservedPlayer: AVPlayer?
    private var hasAirPlayRoute = false
    private weak var airPlayRecoveryItem: AVPlayerItem?
    private var airPlayRecoveryWork: DispatchWorkItem?
    private var airPlayRecoveryGeneration = 0
    private var airPlayRecoveryDeadline: TimeInterval = 0
    private var airPlayRecoveryAttempts = 0
    
    /// Stores the selected index of resolution list
    var selectedResolutionIndex: Int = 0
    var currentAudioTrack: MuviPlayerMediaTrack?
    
    /// Store selected index of subtitle list, -1 for Off
    var selectedSubtitleIndex: Int = 0
    var selectedAudioIndex: Int = 0
    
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
    
    //Resolutions
    var muviPlayerResolution: [VideoVariant] = [VideoVariant]()
    var selectedVideoResolutionIndex : Int = 0
    var isPlayerResolutionsAvailable : Bool = false
    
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
    var isComingFromWatchHistory = false
    var isAutoPlay = false
    var isTrailer = false
    var isChannel = false
    var logoImage: UIImage?
    var playlistUuid = ""
    var timeStamp = ""
    
    //MARK: Live Stream Content
    var liveStream: String?
    var enablePlaybackSpeedStatus = true
    var isLiveContent: Bool = false
    
    var customData = MediaLogCustomData()
    var isPlaylist: Int = 0
    
    /// Gesture control : Player
    fileprivate var isVolumeControl : Bool = false
    
    fileprivate var sliderSeekTimeValue : TimeInterval = .nan
    var code: Int = 0

    private var liveButton = UIButton(type: .custom)
    var onChatTap: (() -> Void)?
    fileprivate var isLiveChatEnabled : Bool = false
    
    private let liveImageGearSpacing: CGFloat = 5
   // var airPlayImageView = UIImageView()
    var airPlayImageView = MuviAirPlayView()
    
    var pollButton = UIButton()
    let pollsViewModel = PollsViewModel.shared
    var isPollShowing: Bool = false
    
    //Ad
    var preRollAd: MediaAdRoll?
    var postRollAd: MediaAdRoll?
    var midRollAd: [Int: [MediaAdRoll]]?
    
    var currentMidRollAd = [MediaAdRoll]()
    
    var adsLoader: IMAAdsLoader?
    var adsManager: IMAAdsManager?
    var adsManagerInPip: IMAAdsManager?
    var adsViewController = UIViewController()
    var adsPlayerLayer = AVPlayerLayer()
    var adsPlayer = AVPlayer()
    
    var isAdPlaying = false
    var isPreRollPlaying = false
    var isPostRollPlaying = false
    var isMidRollPlaying = false
    
    var contentPlayedLength: Double = 0.0
    var contentItem: MuviPlayerItem?
    var fromvc = String()
    var headerCell = PhoenixDetailsPageHeaderCell()
    var muviPlayerView = UIView()
   
    var midRollCurrentTime = 0
    private var skipButtonSeekPending = false
    private var adControlsVisibilityObservation: NSKeyValueObservation?
    var seekStartTime = Double()
    var seekEndTime = Double()
    var playerSeekingStop = false
    var playerSeekingStarted = false
    var forwardseek = false
    var backwardseek = false
    var recentLeftAdRollTime = [Int : [MediaAdRoll]]()
    
    var viewAbovePlayer = UIView()
    var pausePlayerInBackgrd = false
    
    //Media log
    var videoTotalDuration = 0.0
    var contentCreatedBy: String?
    var userType: String?
    var playingInNormalPlayer = false
    var showPlayerControllers = false
    var autoplayPlayerControllers = false
    var isThanthiOneLiveTv = false
    
    //Playback Speed
    var currentSelectedPlaybackSpeedIndex: Int = 2
    var currentPlayBackSpeed : Float = 1
    
    var isVideoAddon = false
    
    var subtitleTracks = AVMediaSelectionGroup()
    var audioTracks = AVMediaSelectionGroup()
    var subtitleLanguageCode = "en"
    var currentSubtitleGroup: AVMediaSelectionGroup?
    
    var streamRestrictionTimer: Timer?
    var mediaLogTime: TimeInterval = 30
    var streamRestrictionTime: TimeInterval = 60
    
    open lazy var volumeSlider : UISlider = {
        var slider = UISlider()
        let volumeView = MPVolumeView()
        if let view = volumeView.subviews.first as? UISlider {
            slider = view
        }
        return slider
    }()
    
    // Called only after the next episode's authorization/media request succeeds.
    func prepareNextEpisodePlayback() {
        pausePlayerInBackgrd = false
        shouldStartNextEpisodeWhenReady = true
        playerState = .play
    }

    func initialPlayerSetup(isAutoplay: Bool = false, playPostRollAd: Bool = true, isPlaylist: Bool = false, playPreRollAd: Bool = true, isLiveChannel: Bool = false) {
        skipButtonSeekPending = false
        seekStartTime = 0
        seekEndTime = 0

        let videoURL = ((muviPlayerData?.licenseUrl != "") ? muviPlayerData?.hls_url : muviPlayerData?.videoUrl)
        let certificateFilePath = Bundle.main.path(forResource: "fairplay", ofType: "cer")!
        self.isChannel = isLiveChannel
        var finalVideoURL: URL!
        if isComingFromOffline{
            finalVideoURL = MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(videoURL ?? "")//URL(fileURLWithPath: videoURL ?? "")
        }else{
            finalVideoURL = URL.init(string: (videoURL ?? ""))
        }
        //finalVideoURL = URL(string: "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")
        
        if let url =  finalVideoURL{
            let item = MuviPlayerItem(url: url)
            self.reinitailaizeSubtitle(item: item)
            ///item.duration.seconds
            item.isEncrypted = (muviPlayerData?.licenseUrl != "")
            item.licenseURL = muviPlayerData?.licenseUrl ?? ""
            //item.certificateURL = URL(fileURLWithPath: certificateFilePath)
            //let playedLength = Double(muviPlayerData?.played_length ?? "0.0") ?? 0.0
            
            //Resoultions - Multiple
            self.getAvailableResolutions(from: url) {  resolutions in
                self.muviPlayerResolution = resolutions
                self.isPlayerResolutionsAvailable = self.muviPlayerResolution.count > 1 ? true : false
                if #available(iOS 14.0, *) {
                    self.playerView.player.currentItem?.startsOnFirstEligibleVariant = true
                } else {
                    // Fallback on earlier versions
                }
                self.playerView.player.currentItem?.preferredMaximumResolution = CGSize.zero
                self.selectedResolutionIndex = 0
                self.selectedVideoResolutionIndex = 0
                self.playerView.player.currentItem?.preferredForwardBufferDuration = TimeInterval(8)
                self.setResolutionTitleDataOnPopup()
            }
            
            var playedLength : Double = 0.0
            if isAutoplay {
                playedLength = 0.0
            } else {
                playedLength = Double(self.muviPlayerData!.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
            }
            
            self.videoTotalDuration = item.asset.duration.seconds
            
            if self.showPlayerControllers {
                self.showPlayerControllers = false
                self.autoplayPlayerControllers = true
            }
            
            //MARK: Get Vast Tag Details
            if self.isVastTagAdExist(seekTime: item.asset.duration.seconds) && !self.isTrailer && !self.isVideoAddon {
                self.getVastTagAd(muviPlayerData!.ad!, item.asset.duration.seconds) { preRoll, midRoll, postRoll in
                    self.preRollAd = preRoll
                    self.midRollAd = midRoll
                    self.postRollAd = postRoll
                    
                    if isAutoplay && !playPostRollAd {
                        self.hidePlayerControls(false)
                        self.playerView.hideMuviPlayerControls = false
                        self.postRollAd = nil
                    }
                    
                    if isAutoplay && !playPreRollAd {
                        self.hidePlayerControls(false)
                        self.playerView.hideMuviPlayerControls = false
                        self.preRollAd = nil
                    }
                    
                    if self.preRollAd == nil {
                        self.setPlayerItem(playedLength, item)
                    }
                    else {
                        self.playerView.player.volume = 0
                        self.playerView.player.pause()
                        self.viewAbovePlayer.frame = self.playerView.bounds
                        self.viewAbovePlayer.backgroundColor = .black
                        self.playerView.bufferingLoader.color = .gray
                        self.viewAbovePlayer.addSubview(playerView.bufferingLoader)
                        self.playerView.addSubview(self.viewAbovePlayer)
                        self.setPlayerItem(playedLength, item)
                        self.contentPlayedLength = playedLength
                        self.contentItem = item
                        self.hidePlayerControls(true)
                        self.playerView.controls?.showBuffering()
                        self.isPreRollPlaying = true
                        
                        //Play preroll ad
                        let adContext = VideoAds.AdUserContext(adType: "preroll", rollTime: self.preRollAd?.rollTime ?? 0)
                        self.requestVastTagAd(adtag: self.preRollAd?.adTag ?? "", adcontext: adContext)
                    }
                }
            }
            else {
                self.setPlayerItem(playedLength, item)
            }
        }
        
        playerView.controls?.playPauseButton?.activeImage = UIImage(named: "phoenix_pause")
        playerView.controls?.playPauseButton?.inactiveImage = UIImage(named: "phoenix_play")
        playerView.controls?.fullscreenButton?.activeImage = UIImage(named: "fullscreen_close")
        playerView.controls?.fullscreenButton?.inactiveImage = UIImage(named: "fullscreen1")
        
        //Fast Forward
        playerView.controls?.fastForwardButton.isHidden = !self.appD.isExpFastForward
        playerView.controls?.fastRewindButton.isHidden = !self.appD.isExpFastForward
        playerView.controls?.fastForwardButton.setImage(UIImage(named: "fastForward"), for: .normal)
        playerView.controls?.fastRewindButton.setImage(UIImage(named: "fastBackward"), for: .normal)
        if let fastForwardDuration = UserDefaults.standard.string(forKey: "expDurationFastForward") {
            playerView.playbackSpeedDuration = Double(fastForwardDuration) ?? 10
        } else {
            playerView.playbackSpeedDuration = 10
        }
        self.updateFastForwardButtonConstraints(isFullView: isFullScreen)
        
    
        if isAutoplay {
            isAutoPlay = true
            playerView.controls?.playPauseButton?.set(active: false)
        } else {
            playerView.controls?.playPauseButton?.set(active: true)
        }
        
        playerView.controls?.pipButton?.isHidden = true
        playerView.controls?.fullscreenButton?.isHidden = isTrailer || isVideoAddon ? true : false
        playerView.controls?.resolutionButton?.isHidden = true // (muviPlayerData?.licenseUrl != "" && (muviPlayerData?.videoResolution?.count == 0))
        playerView.controls?.subtitleButton?.isHidden = true // ((muviPlayerData?.subtitleData?.count) == 0)
        playerView.controls?.backButton?.isHidden = isTrailer || isFullScreen || isVideoAddon ? false : true
        playerView.controls?.backButton?.setImage(UIImage(named: "Icon_back"), for: .normal)
        
        playerView.enablePlaybackSpeed = true
        playerView.defaultPlayBackSpeed = 1
        playerView.resetPlayBackSpeed()
        self.currentPlayBackSpeed = 1
        self.currentSelectedPlaybackSpeedIndex = 2
        self.setPlaybackSpeedTitleDataOnPopup()
        playerView.controls?.multipleAudioButton?.isHidden = true
      
        /*
         playerView.controls?.forwardButton?.isHidden = isTrailer || isVideoAddon ? true : false
         playerView.controls?.rewindButton?.isHidden = isTrailer || isVideoAddon ? true : false
         */
        playerView.controls?.seekbarSlider?.tintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.minimumTrackTintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.maximumTrackTintColor = UIColor.gray
        playerView.controls?.sliderThumbTintColor = UIColor.buttonColor()
        //playerView.controls?.seekbarSlider?.thumbTintColor = UIColor.buttonColor()
        //playerView.controls?.seekbarSlider?.setThumbImage(makeCircleWith(), for: .normal)
        //playerView.controls?.seekbarSlider?.setThumbImage(makeCircleWith(), for: .highlighted)
        
        
        
        // Assuming playerView is your instance of MuviPlayerView
        if let settingsPopup = playerView.settingsPopup {
            settingsPopup.setInnerViewBackgroundColor = UIColor.appbackgroundColor()
            settingsPopup.settingCloseButton.setImage(UIImage(named: "IconClose")?.withRenderingMode(.alwaysTemplate), for: .normal)
            settingsPopup.settingCloseButtonTintColor = UIColor.textColor()
            settingsPopup.settingLabelColor = UIColor.textColor()
            settingsPopup.settingLabelFont = UIFont.lblHeader().withSize(16)
            settingsPopup.setSettingViewBackgroundColor = UIColor.appbackgroundColor()
            settingsPopup.setSettingViewBorderColor = UIColor.gray.withAlphaComponent(0.3)
            
            //Resolution Label
            settingsPopup.resolutionLabelFont = UIFont.lblNormal().withSize(14)
            settingsPopup.resolutionLabelColor = UIColor.textColor()
            settingsPopup.resolutionImageView.image = UIImage(named: "resolutionicon")
            settingsPopup.resolutionImageTintColor = UIColor.textColor()
            
            //Subtitle Label and Data
            settingsPopup.subtitleLabelFont = UIFont.lblNormal().withSize(14)
            settingsPopup.subtitleLabelColor = UIColor.textColor()
            settingsPopup.subtitleImageView.image = UIImage(named: "playerSubtitleNew")
            settingsPopup.subtitleImageTintColor = UIColor.textColor()
            
            //Audio Label and Data
            settingsPopup.audioLabelFont = UIFont.lblNormal().withSize(14)
            settingsPopup.audioLabelColor = UIColor.textColor()
            settingsPopup.audioImageView.image = UIImage(named: "player_headphone")
            settingsPopup.audioImageTintColor = UIColor.textColor()
            
            //Player Speed Label and Data
            settingsPopup.playbackspeedLabelFont = UIFont.lblNormal().withSize(14)
            settingsPopup.playbackspeedLabelColor = UIColor.textColor()
            settingsPopup.playbackspeedImageView.image = UIImage(named: "playerSpeedNew")
            settingsPopup.playbackspeedImageTintColor = UIColor.textColor()
            settingsPopup.backgroundColor = UIColor.black.withAlphaComponent(0.5)
            settingsPopup.setMainViewBackgroundColor = UIColor.black.withAlphaComponent(0.5)
            settingsPopup.subtitleView.isHidden = true
            settingsPopup.playbackspeedView.isHidden = !self.appD.isExpPlaybackSpeedEnable
            self.playerView.removeSubtitles()
        }
        
        //Hide the Old Player Controls
        playerView.controls?.subtitleButton?.isHidden = true
        playerView.controls?.multipleAudioButton?.isHidden = true
        playerView.controls?.resolutionButton?.isHidden = true
        playerView.controls?.playBackSpeedButton.isHidden = true
        
        playerView.playbackDelegate = self
        playerView.removeSubtitles()
        setupPlayerView(isPlaylist: isPlaylist)
        var muviArr = [MuviSubtitleData]()
        if self.muviPlayerData?.subtitleData?.count ?? 0 > 0{
            for index in 0..<(self.muviPlayerData?.subtitleData?.count)!{
                muviArr.append(MuviSubtitleData(languageCode: (self.muviPlayerData?.subtitleData?[index].languageCode) ?? "", subtitleUrl: (self.muviPlayerData?.subtitleData?[index].subtitleUrl) ?? "", languageType: (self.muviPlayerData?.subtitleData?[index].languageType) ?? "", subtitleName: (self.muviPlayerData?.subtitleData?[index].subtitleName) ?? ""))
                
            }
            playerView.setSubtitle(muvisubtitleData: muviArr)
        }
        
        if let subtitleOnAsDefaultValue = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_REMEMBER_PREFERENCES),
           subtitleOnAsDefaultValue == "1",
            let preferredSubtitle = self.muviPlayerData?.preferredSubtitle, preferredSubtitle.langCode != nil, let requireRegistration = UserDefaults.standard.string(forKey: "require_registration"), requireRegistration == "1" {
            
            if let index = self.muviPlayerData?.subtitleData?.firstIndex(where: { $0.languageCode == preferredSubtitle.langCode }) {
                self.selectedSubtitleIndex = index
              if let muviSubtitleData = self.playerView.muviSubtitleData as [MuviSubtitleData]?,
                 self.selectedSubtitleIndex < muviSubtitleData.count,
                 let selectedSubTitleData = muviSubtitleData[index] as MuviSubtitleData?,
                 let subtitleString = selectedSubTitleData.subtitleUrl,
                 let encodedSubtitleString = subtitleString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                 let subtitleUrl = URL(string: encodedSubtitleString) {
                  self.playerView.addSubtitles(fileFromRemote: subtitleUrl)
              }
            }
            
        } else if let subtitleOnAsDefaultValue = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_NODE),
                  subtitleOnAsDefaultValue == "1" {
            
            if let index = self.muviPlayerData?.subtitleData?.firstIndex(where: { $0.languageCode == "en" }) {
                self.selectedSubtitleIndex = index
            } else {
                self.selectedSubtitleIndex = 1
                
            }

          if let muviSubtitleData = self.playerView.muviSubtitleData as [MuviSubtitleData]?,
             self.selectedSubtitleIndex < muviSubtitleData.count,
             let selectedSubTitleData = muviSubtitleData[self.selectedSubtitleIndex] as MuviSubtitleData?,
             let subtitleString = selectedSubTitleData.subtitleUrl,
             let encodedSubtitleString = subtitleString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
             let subtitleUrl = URL(string: encodedSubtitleString) {
            self.playerView.addSubtitles(fileFromRemote: subtitleUrl)
          }

        } else {
            self.selectedSubtitleIndex = 0
        }
        self.setSubTitleDataOnPopup()
        
        if isAutoplay {
            self.playerState = .pause
            self.playerView.player.pause()
        }
        
        
        //MARK: Live Streaming Content
        ///content type id == 4
        
        if self.muviPlayerData?.isLiveFeed == 1 {
            self.playerView.usepanGestureDirection = .vertical
            
            self.isLiveContent = true
            if isThanthiOneLiveTv {
                self.liveButton.isHidden = true
            } else {
                self.liveButton.isHidden = false
            }
            self.enablePlaybackSpeedStatus = false
            playerView.enablePlaybackSpeed = false
            
            playerView.controls?.liveImageView.isHidden = true
            playerView.controls?.playBackSpeedButton?.isHidden = true
            playerView.controls?.currentTimeLabel?.isHidden = true
            playerView.controls?.seekbarSlider?.isHidden = true
            playerView.controls?.totalTimeLabel?.isHidden = true
            playerView.controls?.pollingCardButton?.isHidden = true
           //playerView.controls?.subtitleButton?.isHidden = true
            playerView.controls?.multipleAudioButton?.isHidden = true
            playerView.controls?.resolutionButton?.isHidden = true
            playerView.controls?.airplayContainer?.isHidden = true
            playerView.controls?.forwardButton?.isHidden = true
            playerView.controls?.rewindButton?.isHidden = true
            playerView.controls?.gearButton?.isHidden = true
            self.showHideSkipButtonsButton(isLive: true)
        } else {
            self.playerView.usepanGestureDirection = .both
            self.isLiveContent = false
            self.liveButton.isHidden = true
            self.enablePlaybackSpeedStatus = true
            playerView.enablePlaybackSpeed = true
            playerView.controls?.liveImageView.isHidden = true
            playerView.controls?.playBackSpeedButton?.isHidden = true
            playerView.controls?.currentTimeLabel?.isHidden = false
            playerView.controls?.seekbarSlider?.isHidden = false
            playerView.controls?.totalTimeLabel?.isHidden = false
            playerView.controls?.pollingCardButton?.isHidden = true
            //playerView.controls?.subtitleButton?.isHidden = true
            playerView.controls?.multipleAudioButton?.isHidden = true
            playerView.controls?.resolutionButton?.isHidden = true
            playerView.controls?.airplayContainer?.isHidden = false
            
            //Hide Player Next and Prev Buttons
            playerView.controls?.forwardButton?.isHidden = true
            playerView.controls?.rewindButton?.isHidden = true
            self.showHideSkipButtonsButton(isLive: false)
            
            /*
             playerView.controls?.forwardButton?.isHidden = isTrailer || isVideoAddon ? true : false
             playerView.controls?.rewindButton?.isHidden = isTrailer || isVideoAddon ? true : false
             playerView.controls?.forwardButton?.isHidden = (fromvc == "singlepartvc") ? true : false
             playerView.controls?.rewindButton?.isHidden = (fromvc == "singlepartvc") ? true : false
             playerView.controls?.forwardButton?.isHidden = (fromvc == "channelVc") ? true : false
             playerView.controls?.rewindButton?.isHidden = (fromvc == "channelVc") ? true : false
             */
            
            if self.isChannel {
                playerView.controls?.gearButton?.isHidden = true
            } else {
                print("$$$ ### isLiveContent", isLiveContent)
                playerView.controls?.gearButton?.isHidden = isLiveContent
            }
            
        }
    
        refreshPictureInPictureControls()

        //Hide Airplay Button if the Chromecast is Connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected && self.muviPlayerData?.isLiveFeed != 1{
            self.playerView.controls?.airplayContainer?.isHidden = false
            self.playerView.controls?.airplayButton?.isHidden = false
        } else {
            self.playerView.controls?.airplayContainer?.isHidden = true
            self.playerView.controls?.airplayButton?.isHidden = true
        }
        
        playerView.pause()
        playerView.player.pause()
        
        //Hide the Old Player Controls
        playerView.controls?.subtitleButton?.isHidden = true
        playerView.controls?.multipleAudioButton?.isHidden = true
        playerView.controls?.resolutionButton?.isHidden = true
        playerView.controls?.playBackSpeedButton.isHidden = true
        
        
        //Polls
        self.pollButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.POLLS), for: .normal)
        if isTrailer == true || isVideoAddon{
            self.pollButton.isHidden = true
            self.updateFastForwardButtonConstraints(isFullView: true)
        } else {
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                //Polls Check
                if UserDefaults.standard.value(forKey: UDKey.IS_POLL_ENABLED) != nil {
                    if UserDefaults.standard.value(forKey: UDKey.IS_POLL_ENABLED) as? String == "1" {
                        self.pollButton.isHidden = true
                        self.checkPolls(contentUUID: self.pollsViewModel.contentUuid, categoryArray: self.pollsViewModel.category)
                    } else {
                        self.pollButton.isHidden = true
                    }
                } else {
                    self.pollButton.isHidden = true
                }
            } else {
                self.pollButton.isHidden = true
            }
        }
        
        //MARK: - AIR Play
        if self.appD.airplayConnected == true {
            self.hideButtonsForAirplay()
            //self.playerView.controls?.subtitleButton?.isHidden = true
            self.playerView.removeSubtitles()
        } else {
            self.showButtonsForAirPlay()
            self.executeCodeForAirPlayNotConnected()
        }
        
        if #available(iOS 13.0, *) {
            AVAudioSession.sharedInstance().prepareRouteSelectionForPlayback(completionHandler: { (shouldStartPlayback, routeSelection) in
                if shouldStartPlayback {
                    switch routeSelection {
                    case .local:
                        print("Play locally")
                        do {
                            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
                        } catch {
                            print("Error setting audio session category and mode: \(error)")
                        }
                        
                    case .external:
                        print("Play externally")
                        do {
                            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
                        } catch {
                            print("Error setting audio session category and mode: \(error)")
                        }
                    case .none:
                        fallthrough
                    @unknown default:
                        print("Cancelling playback")
                    }
                } else {
                    print("Cancelling playback")
                }
            })
        } else {
            // Fallback on earlier versions
        }
    }
    
    public func showHideSkipButtonsButton(isLive: Bool = false) {
        if isLive {
            self.playerView.controls?.fastRewindButton.isHidden = true
            self.playerView.controls?.fastForwardButton.isHidden = true
            return
        }
       
        // Skip
        self.playerView.controls?.fastRewindButton.isHidden = !self.appD.isExpFastForward
        self.playerView.controls?.fastForwardButton.isHidden = !self.appD.isExpFastForward
    }
    
    //MARK: - Set Poll Button
    func setPollButton(){
        //Poll View
        pollButton = UIButton(frame: CGRect(x: 0, y: 0, width: 80, height: 30))
        pollButton.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        pollButton.layer.cornerRadius = 15 // As height is 30, half of it is 15
        pollButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.POLLS), for: .normal)
        pollButton.setImage(UIImage(named: "pollPlayerIcon"), for: .normal)
        pollButton.tintColor = .white
        pollButton.titleLabel?.font = UIFont.lblNormal().withSize(12)
        pollButton.setTitleColor(.white, for: .normal)
        
        let spacing: CGFloat = 10
       
        //Add spacing between the title and image
        pollButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 5, bottom: 0, right: 5)
        pollButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: spacing, bottom: 0, right: 0)
        
        //Action -
        pollButton.addTarget(self, action: #selector(self.pollsButtonAction(_:)), for: .touchUpInside)
    
        
        //Add this in the Player View
        playerView.addSubview(self.pollButton)
        
        //Hide Poll Button Initially
        self.pollButton.isHidden = true
        
        //Set the constraints
        self.updatePollButtonConstraints(isFullView: false)
    }
    
    func updatePollButtonConstraints(isFullView: Bool){
        self.pollButton.deactivateAllConstraints()
        self.playerView.setNeedsLayout()
        self.playerView.layoutIfNeeded()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        self.pollButton.updateConstraints()
       
        
        // Disable autoresizing mask translation into constraints
        pollButton.translatesAutoresizingMaskIntoConstraints = false
        
        print("Full Screen ::: \(isFullView)")
        
        //Set the constraints
        NSLayoutConstraint.activate([
            pollButton.heightAnchor.constraint(equalToConstant: 30),
            pollButton.widthAnchor.constraint(equalToConstant: 70),
            pollButton.bottomAnchor.constraint(equalTo: self.playerView.bottomAnchor, constant: isFullView ? -80 : -50),
            pollButton.trailingAnchor.constraint(equalTo: self.playerView.trailingAnchor, constant: isFullView ? -30 : -15)
        ])
        self.playerView.setNeedsLayout()
        self.playerView.layoutIfNeeded()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
    }
    
    //MARK: - Check POLL Available or Not
    public func checkPolls(contentUUID: String, categoryArray: [String]){
        self.pollsViewModel.getAllPollsData(contentId: contentUUID, categoryArray: categoryArray) { success in
            DispatchQueue.main.async {
                guard !self.isAdPlaying else {
                    self.pollButton.isHidden = true
                    return
                }
                if success == true {
                    if self.appD.airplayConnected == true {
                        self.pollButton.isHidden = true
                    } else {
                      if UserDefaults.standard.string(forKey: "require_registration") == "1" && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                        self.pollButton.isHidden = false
                      }
                    }
                } else {
                    self.pollButton.isHidden = true
                }
            }
        }
    }
   
    public func showHidePollButton() {
        if isTrailer || isVideoAddon || isAdPlaying {
            self.pollButton.isHidden = true
            return
        }
        
        // Polls
        let isLoggedIn = UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        let isPollEnabled = UserDefaults.standard.string(forKey: UDKey.IS_POLL_ENABLED) == "1"
        let hasPollData = self.pollsViewModel.newPollData.count > 0
        let requireRegistration = UserDefaults.standard.string(forKey: "require_registration") == "1"
        self.pollButton.isHidden = !(isLoggedIn && isPollEnabled && hasPollData && requireRegistration)
    }
    
    func updateFastForwardButtonConstraints(isFullView: Bool){
        self.playerView.controls?.fastForwardGapConstratint.constant = isFullView ? 120 : 60
        self.playerView.controls?.fastRewindButtonConstratint.constant = isFullView ? 120 : 60
        
        if self.muviPlayerData?.isLiveFeed == 1 {
            if UIDevice.current.hasNotch {
                if  UIDevice.current.deviceType == .iPhoneX ||
                        UIDevice.current.deviceType == .iPhoneXS ||
                        UIDevice.current.deviceType == .iPhoneXSMax ||
                        UIDevice.current.deviceType == .iPhoneXR {
                    self.playerView.controls?.gearStackViewTailing.constant = isFullView ? 18 : 60
                }
                else {
                    self.playerView.controls?.gearStackViewTailing.constant = isFullView ? 10 : 60
                }
            }
            else {
                self.playerView.controls?.gearStackViewTailing.constant = isFullView ? 60 : 60
            }
        }else{
          self.playerView.controls?.gearStackViewTailing.constant = 6
        }
        
        /*Simulator
        if self.muviPlayerData?.isLiveFeed == 1 {
            if UIDevice.current.hasNotch {
                if isSimulatedDeviceOneOf([.iPhoneX, .iPhoneXR]) {
                    print("This is a simulator of iPhone X, XR, 13, or 14")
                
                    self.playerView.controls?.gearStackViewTailing.constant = isFullView ? 15 : 60
                }
                else {
                    self.playerView.controls?.gearStackViewTailing.constant = isFullView ? 10 : 60
                }
            }
            else {
                self.playerView.controls?.gearStackViewTailing.constant = isFullView ? 60 : 60
            }
        }
        */
        
        self.playerView.setNeedsLayout()
        self.playerView.layoutIfNeeded()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
    }
    
    func hideButtonsForAirplay(){
        self.airPlayImageView.isHidden = false
        playerView.controls?.playBackSpeedButton?.isHidden = true
        playerView.controls?.currentTimeLabel?.isHidden = true
        playerView.controls?.seekbarSlider?.isHidden = true
        playerView.controls?.totalTimeLabel?.isHidden = true
        playerView.controls?.pollingCardButton?.isHidden = true
        //playerView.controls?.subtitleButton?.isHidden = true
        playerView.controls?.playPauseButton?.isHidden = true
        playerView.controls?.multipleAudioButton?.isHidden = true
        playerView.controls?.resolutionButton?.isHidden = true
        
        /*
         playerView.controls?.forwardButton?.isHidden = isTrailer || isVideoAddon ? true : false
         playerView.controls?.rewindButton?.isHidden = isTrailer || isVideoAddon ? true : false
         playerView.controls?.forwardButton?.isHidden = (fromvc == "singlepartvc") ? true : false
         playerView.controls?.rewindButton?.isHidden = (fromvc == "singlepartvc") ? true : false
         playerView.controls?.forwardButton?.isHidden = (fromvc == "channelVc") ? true : false
         playerView.controls?.rewindButton?.isHidden = (fromvc == "channelVc") ? true : false
         */
        playerView.playerLogo.isHidden = true
        playerView.controls?.gearButton?.isHidden = true
        self.pollButton.isHidden = true
        if !isFullScreen {
            playerView.controls?.fullscreenButton?.isHidden = true
        }
    }
    
    func showButtonsForAirPlay(){
        self.airPlayImageView.isHidden = true
        if self.muviPlayerData?.isLiveFeed != 1 {
            playerView.controls?.currentTimeLabel?.isHidden = false
            playerView.controls?.seekbarSlider?.isHidden = false
            playerView.controls?.totalTimeLabel?.isHidden = false
            playerView.controls?.playBackSpeedButton?.isHidden = true
        }
        else{
            playerView.controls?.currentTimeLabel?.isHidden = true
            playerView.controls?.seekbarSlider?.isHidden = true
            playerView.controls?.totalTimeLabel?.isHidden = true
            playerView.controls?.playBackSpeedButton?.isHidden = true            
        }
        playerView.controls?.pollingCardButton?.isHidden = true

        if let subTitleDataCount = muviPlayerData?.subtitleData?.count, subTitleDataCount > 0 {
            playerView.settingsPopup?.subtitleView.isHidden = false
            playerView.settingsPopup?.setInnerViewHeightConstraint = self.appD.isExpPlaybackSpeedEnable ? 250 : 180
        } else {
            playerView.settingsPopup?.subtitleView.isHidden = true
            playerView.settingsPopup?.setInnerViewHeightConstraint = self.appD.isExpPlaybackSpeedEnable ? 200 : 140
        }
        
        //playerView.controls?.subtitleButton?.isHidden = !((muviPlayerData?.subtitleData?.count ?? 0) > 0 )
        playerView.controls?.playPauseButton?.isHidden = false
        playerView.subtitleLabel?.isHidden = false
        playerView.controls?.multipleAudioButton?.isHidden = true
        playerView.controls?.resolutionButton?.isHidden = true
        
        /*
         playerView.controls?.forwardButton?.isHidden = isTrailer || isVideoAddon ? true : false
         playerView.controls?.rewindButton?.isHidden = isTrailer || isVideoAddon ? true : false
         playerView.controls?.forwardButton?.isHidden = (fromvc == "singlepartvc") || (fromvc == "channelVc") ? true : false
         playerView.controls?.rewindButton?.isHidden = (fromvc == "singlepartvc") || (fromvc == "channelVc") ? true : false
         */
        
        playerView.playerLogo.isHidden = false
        if isChannel {
            playerView.controls?.gearButton?.isHidden = true
        } else {
            print("$$$ ### isLiveContent 0", isLiveContent)
            playerView.controls?.gearButton?.isHidden = isLiveContent
        }
        if isTrailer || isComingFromOffline || isVideoAddon {
            self.pollButton.isHidden = true
            playerView.controls?.fullscreenButton?.isHidden = true
        } else {
            self.showHidePollButton()
            playerView.controls?.fullscreenButton?.isHidden = false
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(skipButtonTimeDidJump(_:)), name: AVPlayerItem.timeJumpedNotification, object: nil)
       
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
        playerView.useMuviPlayerControls = true

      //  self.initialPlayerSetup()
        
        setupPlayerView()

        /// Accessibility Tags for MuviPlayer SDK Components /////
        playerView.controls?.playPauseButton?.accessibilityIdentifier = "play"
        playerView.controls?.seekbarSlider?.accessibilityIdentifier = "progress_bar"
        playerView.controls?.fullscreenButton?.accessibilityIdentifier = "max_min"
        playerView.controls?.subtitleButton?.accessibilityIdentifier = "subtitle_button"
        playerView.controls?.resolutionButton?.accessibilityIdentifier = "resolution"
        playerView.controls?.airplayButton?.accessibilityIdentifier = "airplay"
        playerView.controls?.airplayButton?.delegate = airPlayRoutePickerCoordinator
        playerView.controls?.currentTimeLabel?.accessibilityIdentifier = "current_time"
        playerView.controls?.totalTimeLabel?.accessibilityIdentifier = "total_time"
        playerView.controls?.backButton?.accessibilityIdentifier = "back"
        playerView.waterMarkLabel.accessibilityIdentifier = "watermark"
        ///////////
        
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

      //  setupPictureInPicture()

        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        var activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        
        NotificationCenter.default.addObserver(self, selector: #selector(callPlayer), name: .playerIsReady, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption), name: AVAudioSession.interruptionNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(brightnessDidChange), name: UIScreen.brightnessDidChangeNotification, object: nil)

        NotificationCenter.default.addObserver(self, selector: #selector(playPausePlayer), name:Notification.Name(rawValue: "playPausePlayer"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pausePlayer), name:Notification.Name(rawValue: "pausePlayer"), object: nil)
        
    
        //Notification for Airplay status change
        NotificationCenter.default.addObserver(self, selector: #selector(airplayConnectionChanged), name:AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance())
        
     //   NotificationCenter.default.addObserver(self, selector: #selector(self.playerRotated), name: Notification.Name(rawValue: "playerRotated"), object: nil)
        
        //MARK: - AIR Play Icon
        self.airPlayImageView.translatesAutoresizingMaskIntoConstraints = false
        self.airPlayImageView.backgroundColor = UIColor.black
        playerView.airPlayImageView.addSubview(self.airPlayImageView)
    
        //Set up constraints
        NSLayoutConstraint.activate([
            self.airPlayImageView.topAnchor.constraint(equalTo: playerView.airPlayImageView.topAnchor),
            self.airPlayImageView.leadingAnchor.constraint(equalTo: playerView.airPlayImageView.leadingAnchor),
            self.airPlayImageView.bottomAnchor.constraint(equalTo: playerView.airPlayImageView.bottomAnchor),
            self.airPlayImageView.trailingAnchor.constraint(equalTo: playerView.airPlayImageView.trailingAnchor)
        ])
        
        addLiveButton(named: "live")
        
        //Poll View Setup
        self.setPollButton()
        
        //Subtitle settings
        self.loadSubtitleSettings()
    }
    
    func setupLive(isLiveChat: Bool, isLandscape: Bool = false) {
        isLiveChatEnabled = isLiveChat
        if isLiveChat && isLandscape {
            addLiveButton(named: "liveChat")
        } else {
            addLiveButton(named: "live")
        }
        self.liveButton.isHidden = muviPlayerData?.isLiveFeed != 1
    }

    private func addLiveButton(named imageName: String) {

        liveButton.removeFromSuperview()

        liveButton = UIButton(type: .custom)
        let isLiveChatButton = imageName == "liveChat"
        let buttonWidth: CGFloat = isLiveChatButton ? 60 : 50
        let buttonHeight: CGFloat = isLiveChatButton ? 40 : 25

        liveButton.setImage(UIImage(named: imageName), for: .normal)
        liveButton.semanticContentAttribute = .forceRightToLeft
        liveButton.imageView?.contentMode = .scaleAspectFit
        liveButton.backgroundColor = .clear
        liveButton.translatesAutoresizingMaskIntoConstraints = false
        liveButton.isUserInteractionEnabled = isLiveChatButton
        
        // Click Action
        if isLiveChatButton {
            liveButton.addTarget(self, action: #selector(liveChatButtonTapped), for: .touchUpInside)
        }

        playerView.addSubview(liveButton)

        NSLayoutConstraint.activate([
            liveButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            liveButton.widthAnchor.constraint(equalToConstant: buttonWidth),
            liveButton.topAnchor.constraint(equalTo: playerView.topAnchor, constant: isFullScreen ? !isLiveChatEnabled ? 10 : 2 : 10)
        ])

        if let gearButton = playerView.controls?.gearButton {
            if muviPlayerData?.isLiveFeed == 1 {
                gearButton.trailingAnchor.constraint(
                    equalTo: liveButton.leadingAnchor,
                    constant: liveImageGearSpacing
                ).isActive = true

            } else {
                gearButton.trailingAnchor.constraint(
                    equalTo: playerView.controls?.airplayButton?.leadingAnchor ?? liveButton.leadingAnchor,
                    constant: liveImageGearSpacing
                ).isActive = true
            }

            liveButton.trailingAnchor.constraint(
                equalTo: playerView.trailingAnchor,
                constant: -10
            ).isActive = true

        } else {

            liveButton.trailingAnchor.constraint(
                equalTo: playerView.trailingAnchor,
                constant: -10
            ).isActive = true
        }
    }

    @objc private func liveChatButtonTapped() {
        guard isFullScreen else { return }
        if !SocketManager.shared.isConnected {
            SocketManager.shared.configure()
            SocketManager.shared.connect()
        }
        onChatTap?()
    }
    
    func setupMuviPlayerViewDidLoad() {
        
        AudioPlayerManager.shared.stop()
        self.appD.restrictRotation = .portrait
        playerView.frame = self.playerViewContainer.bounds

        playerView.playbackDelegate = self
        
        playerView.controls?.playPauseButton?.set(active: true)
        playerView.controls?.pipButton?.isHidden = true
        playerView.controls?.fullscreenButton?.isHidden = false
        playerView.controls?.resolutionButton?.isHidden = true // (muviPlayerData?.licenseUrl != "" && (muviPlayerData?.videoResolution?.count == 0))
        //playerView.controls?.subtitleButton?.isHidden = true //((muviPlayerData?.subtitleData?.count) == 0)

        playerView.controls?.airplayContainer?.isHidden = false
    
      
        
        playerView.controls?.multipleAudioButton?.isHidden = true
        
        /*
         playerView.controls?.forwardButton?.isHidden = false
         playerView.controls?.rewindButton?.isHidden = false
         */
        playerView.controls?.seekbarSlider?.tintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.minimumTrackTintColor = UIColor.buttonColor()
        playerView.controls?.seekbarSlider?.maximumTrackTintColor = UIColor.gray
        playerView.controls?.sliderThumbTintColor = UIColor.buttonColor()
        playerView.controls?.subtitleButton?.isHidden = true
        playerView.controls?.playBackSpeedButton.isHidden = true
        setupPlayerView()
        
        if (playerView.player.currentTime().seconds != 0.0 && !playerView.player.currentTime().seconds.isNaN) {
            self.startTime = playerView.player.currentTime().seconds
            self.stopPlayerTimer(initial: true)
            self.startPlayerTimer()
            self.callVideoLogs(status: "half_play")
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
    
    fileprivate func setUpButtonStates() {
//        if self.videoPlayListQueue.count > 1
//        {
//            if self.currentIndex == self.videoPlayListQueue.count - 1 {
//                self.playerView.controls?.forwardButton?.isEnabled = false
//            } else {
//                self.playerView.controls?.forwardButton?.isEnabled = true
//            }
//            if self.currentIndex == 0 {
//                self.playerView.controls?.rewindButton?.isEnabled = false
//            } else {
//                self.playerView.controls?.rewindButton?.isEnabled = true
//            }
//        }
//        else{
            self.playerView.controls?.forwardButton?.isEnabled = false
            self.playerView.controls?.rewindButton?.isEnabled = false
//        }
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
            
            
            //Resoultions - Multiple
            self.getAvailableResolutions(from: url) {  resolutions in
                self.muviPlayerResolution = resolutions
                self.isPlayerResolutionsAvailable = self.muviPlayerResolution.count > 1 ? true : false
                if #available(iOS 14.0, *) {
                    self.playerView.player.currentItem?.startsOnFirstEligibleVariant = true
                } else {
                    // Fallback on earlier versions
                }
                self.playerView.player.currentItem?.preferredMaximumResolution = CGSize.zero
                self.selectedResolutionIndex = 0
                self.selectedVideoResolutionIndex = 0
                self.playerView.player.currentItem?.preferredForwardBufferDuration = TimeInterval(5)
                self.setResolutionTitleDataOnPopup()
            }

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
    
    @objc func brightnessDidChange() {
        appD.deviceBrightness = UIScreen.main.brightness
    }
    
    @objc func handleInterruption(notification: Notification) {
        logAirPlayState("interruption info=\(notification.userInfo ?? [:])")
        guard let userInfo = notification.userInfo,
            let interruptionTypeRawValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
            let interruptionType = AVAudioSession.InterruptionType(rawValue: interruptionTypeRawValue) else {
            return
        }

        switch interruptionType {
        case .began:
            if playerView.isPlaying {
                playerView.pause()
                self.appD.isPlayerPausedDueToInterruption = true
            }
            // The receiver may send another interruption after local playback first resumes.
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.airPlayRecoveryDeadline > 0 else { return }
                self.scheduleAirPlayRecovery()
            }
            
        case .ended:
            self.appD.isPlayerPausedDueToInterruption = false
            let options = AVAudioSession.InterruptionOptions(rawValue: userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            if options.contains(.shouldResume), self.airPlayRecoveryItem != nil,
               !AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: { $0.portType == .airPlay }) {
                self.executeCodeForAirPlayNotConnected()
            }
//            self.playerDelagte?.playerInterrupted()
            print("player interrupted by call, ended>>>>>>>>>")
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
        print("viewDidLayoutSubviews")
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
    
    
    
    @objc private func handlePausePiPPlayer() {
        if self.playerState == .play {
            playerView.pause()
        }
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
            if playerState == .play && !isTrailer{
                playerView.play()
            }
            else {
                playerView.pause()
            }
        }
        playerActive = true
        
    }
    
    func stopPlaybackForContentNavigation() {
        if playerView.player.currentItem != nil {
            callVideoLogs(status: "half_play", isStreamClosed: "1")
            triggerStreamRestrictionAPI(isSessionEnded: 1)
        }
        stopPlayerTimer()
        playerActive = false
        playerState = .pause
        playingInNormalPlayer = false
        playerView.pause()
        removeAdData()
        shouldPIPStop = true
        maximize_Player = false
        appD.pipFromBackground = false
        playerView.player.replaceCurrentItem(with: nil)
        playerView.removeSubtitles()
        isComingFromPIP = false
        reinitializePIPValues()
        if let controller = appD.pictureInPictureController, controller.isPictureInPictureActive {
            appD.stopPIP = true
            controller.stopPictureInPicture()
        }
        appD.isPlayerPlaying = false
        appD.currentVideoPlayingId = ""
    }

    @objc func pausePlayer(){
        playerActive = false
        if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            playerState = playerView.isPlaying ? .play : .pause
            playerView.pause()
        }
    }
    
    
    // airplay connection check
    @objc func airplayConnectionChanged(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.logAirPlayState("routeChanged reason=\(notification.userInfo?[AVAudioSessionRouteChangeReasonKey] ?? "unknown")")
            let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
            if let output = outputs.first(where: { $0.portType == .airPlay }) {
                self.airPlayImageView.airPlayDeviceName = output.portName
                self.executeCodeForAirPlayConnected(output)
            } else {
                let previousRoute = notification.userInfo?[AVAudioSessionRouteChangePreviousRouteKey] as? AVAudioSessionRouteDescription
                let wasAirPlay = self.hasAirPlayRoute || previousRoute?.outputs.contains(where: { $0.portType == .airPlay }) == true
                if wasAirPlay {
                    self.executeCodeForAirPlayNotConnected()
                }
            }
        }
    }

    private func cancelAirPlayRecovery() {
        airPlayRecoveryWork?.cancel()
        airPlayRecoveryWork = nil
        airPlayRecoveryGeneration += 1
        airPlayRecoveryItem = nil
        airPlayRecoveryDeadline = 0
        airPlayRecoveryAttempts = 0
    }

    private func scheduleAirPlayRecovery() {
        guard let player = playerView.player, let item = airPlayRecoveryItem,
              player.currentItem === item, playerState == .play,
              !player.isExternalPlaybackActive,
              !AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: { $0.portType == .airPlay }) else {
            return
        }
        let now = ProcessInfo.processInfo.systemUptime
        if airPlayRecoveryDeadline == 0 {
            airPlayRecoveryDeadline = now + 5
        }
        guard now < airPlayRecoveryDeadline, airPlayRecoveryAttempts < 4 else {
            logAirPlayState("recoveryLimitReached")
            cancelAirPlayRecovery()
            return
        }
        airPlayRecoveryWork?.cancel()
        airPlayRecoveryGeneration += 1
        let generation = airPlayRecoveryGeneration
        let work = DispatchWorkItem { [weak self, weak player, weak item] in
            guard let self = self, let player = player, let item = item,
                  self.airPlayRecoveryGeneration == generation,
                  self.playerView.player === player, player.currentItem === item,
                  self.playerState == .play, self.playerView.window != nil,
                  !player.isExternalPlaybackActive,
                  !AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: { $0.portType == .airPlay }) else { return }
            self.airPlayRecoveryAttempts += 1
            // Audio-session activation can block; keep it off the UI thread.
            DispatchQueue.global(qos: .userInitiated).async { [weak self, weak player, weak item] in
                var activationError: Error?
                do {
                    try AVAudioSession.sharedInstance().setActive(true)
                } catch {
                    activationError = error
                }
                let error = activationError
                DispatchQueue.main.async { [weak self, weak player, weak item] in
                    guard let self = self, let player = player, let item = item,
                          self.airPlayRecoveryGeneration == generation,
                          self.playerView.player === player, player.currentItem === item,
                          self.playerState == .play, self.playerView.window != nil,
                          !player.isExternalPlaybackActive,
                          !AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: { $0.portType == .airPlay }) else { return }
                    if let error = error {
                        self.logAirPlayState("audioSessionActivationFailed error=\(error)")
                        self.scheduleAirPlayRecovery()
                        return
                    }
                    self.appD.isPlayerPausedDueToInterruption = false
                    self.playerView.play()
                    player.play()
                    self.logAirPlayState("localResumeRequested attempt=\(self.airPlayRecoveryAttempts)")
                    // Keep the item until the handoff is quiet, so a late interruption
                    // can retry recovery instead of leaving playback paused again.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                        guard let self = self, self.airPlayRecoveryGeneration == generation else { return }
                        self.logAirPlayState("recoverySettled")
                        self.cancelAirPlayRecovery()
                    }
                }
            }
        }
        airPlayRecoveryWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: work)
    }

    private func logAirPlayState(_ event: String) {
        #if DEBUG
        let player = playerView.player
        let route = AVAudioSession.sharedInstance().currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ",")
        print("[AirPlay][\(type(of: self))] \(event) state=\(playerState) rate=\(player?.rate ?? -1) external=\(player?.isExternalPlaybackActive ?? false) interrupted=\(appD.isPlayerPausedDueToInterruption) item=\(player?.currentItem != nil) route=\(route)")
        #endif
    }

    private func observeAirPlayPlayback(on player: MuviVideoPlayer) {
        guard airPlayObservedPlayer !== player else { return }
        airPlayPlaybackObservation?.invalidate()
        airPlayObservedPlayer = player
        airPlayPlaybackObservation = player.observe(\.isExternalPlaybackActive, options: [.old, .new]) { [weak self] player, change in
            guard change.oldValue == true, change.newValue == false else { return }
            let item = player.currentItem
            DispatchQueue.main.async { [weak self, weak player] in
                self?.logAirPlayState("externalPlaybackEnded")
                guard let self = self, let player = player,
                      self.playerView.player === player,
                      let item = item, player.currentItem === item,
                      !player.isExternalPlaybackActive,
                      !AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: { $0.portType == .airPlay }) else {
                    return
                }
                // The receiver can end external playback after the audio-route callback.
                self.executeCodeForAirPlayNotConnected()
            }
        }
    }

    func executeCodeForAirPlayConnected(_ output: AVAudioSessionPortDescription) {
        cancelAirPlayRecovery()
        hasAirPlayRoute = true
        airPlayRecoveryItem = playerView.player?.currentItem
        print("Airplay Device connected with name: \(output.portName)")
        self.appD.airplayConnected = true
        self.appD.isAirPlayConnected = false
        self.playerDelagte?.airPlayConnected(status: true)
        DispatchQueue.main.async {
            if self.appD.airplayConnected == true {
                self.airPlayImageView.isHidden = false
            } else {
                self.airPlayImageView.isHidden = true
            }
            self.hideButtonsForAirplay()
            //self.playerView.controls?.subtitleButton?.isHidden = true
            self.playerView.removeSubtitles()
            if (self.playerState == .play) {
                self.playerView.play()
            } else {
                self.playerView.pause()
            }
        }
    }
    
    func executeCodeForAirPlayNotConnected() {
        logAirPlayState("disconnect")
        hasAirPlayRoute = false
        self.appD.airplayConnected = false
        self.appD.isAirPlayConnected = false
        self.playerDelagte?.airPlayConnected(status: false)
        DispatchQueue.main.async {
            //MARK: - AIR Play
            if self.appD.airplayConnected == true {
                self.airPlayImageView.isHidden = false
            } else {
                self.airPlayImageView.isHidden = true
            }
            self.showButtonsForAirPlay()
            //self.playerView.controls?.subtitleButton?.isHidden = false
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
            self.setSubTitleDataOnPopup()
            self.logAirPlayState("localResumeCheck")
            let isReturningFromAirPlay = self.airPlayRecoveryItem != nil
                && self.airPlayRecoveryItem === self.playerView.player?.currentItem
            if isReturningFromAirPlay {
                self.scheduleAirPlayRecovery()
            } else if self.playerState == .play && !self.appD.isPlayerPausedDueToInterruption {
                // Wait for AVPlayer to return to local playback before resuming.
                if let player = self.playerView.player,
                   player.currentItem != nil, !player.isExternalPlaybackActive,
                   !AVAudioSession.sharedInstance().currentRoute.outputs.contains(where: { $0.portType == .airPlay }) {
                    self.playerView.play()
                    // The SDK's cached isPlaying state can still reflect the AirPlay session.
                    player.play()
                    self.logAirPlayState("localResumeRequested")
                }
            } else {
                self.playerView.pause()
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
        if isTrailer == true || isVideoAddon {
            self.playerView.controls?.fullscreenButton?.isHidden = true
            playerViewContainerHeight.constant = scrnProtraitWidthConst
            self.pollButton.isHidden = true
        }
        playerActive = true
        
        //MARK: - AIR Play
        if self.appD.airplayConnected == true {
            self.hideButtonsForAirplay()
            //self.playerView.controls?.subtitleButton?.isHidden = true
            self.playerView.removeSubtitles()
        } else {
            self.showButtonsForAirPlay()
            self.executeCodeForAirPlayNotConnected()
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        if self.isComingFromOffline{
            self.isFullScreen = true
            self.playerView.controls?.fullscreenButton?.isHidden = true
            self.playerViewContainerHeight.constant = scrnProtraitWidthConst
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.isFullScreen = false
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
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
        if logoImage != nil{
            self.playerView.set(logo: self.logoImage!,isfullscreen: self.isFullScreen)
        }
        self.dismisssCardView()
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
    
    func setupPlayerView(isPlaylist: Bool = false) {
        playerView.controls?.multipleAudioButton?.isHidden = true
        playerView.controls?.subtitleButton?.isHidden = true
        playerView.controls?.resolutionButton?.isHidden = true
        playerView.controls?.multipleAudioButton?.activeImage = UIImage(named: "player_headphone")
        playerView.controls?.backButton?.isHidden = isTrailer || isVideoAddon ? false : true
        //        playerView.controls?.forwardButton?.isHidden = true
        //        playerView.controls?.rewindButton?.isHidden = true
        
        ///Subtitle
        var subtitleOffExist = false
        muviPlayerData?.subtitleData?.map({ SubtitleInfoModel in
            if SubtitleInfoModel.languageType == "Off" {
                subtitleOffExist = true
            }
        })
        
        if !subtitleOffExist && muviPlayerData?.subtitleData?.count ?? 0 > 0 {
            muviPlayerData?.subtitleData?.insert(SubtitleInfoModel(languageCode: "", subtitleUrl: "", languageType: "Off", subtitleName: ""), at: 0)
        }
        
        if self.appD.showPlayerLogo{
            let url = URL(string: self.appD.playerLogoUrl)
            if let imageUrl = url{
                URLSession.shared.dataTask(with: imageUrl) { (data, response, error) in
                      guard let imageData = data else { return }

                      DispatchQueue.main.async {
                          guard let playerImage = UIImage(data: imageData) else {
                              return
                          }
                          self.logoImage = playerImage
                          self.playerView.set(logo: playerImage,postion: .topLeft,alpha: 0.5,isfullscreen: self.isTrailer || self.isVideoAddon ? true : self.isFullScreen)
                      }
                    }.resume()
       
            }
        }
        playerView.controls?.setTitle(value: self.contentName, isHidde: !self.isFullScreen)
        playerView.controls?.backButton?.isHidden = !self.isFullScreen
//        if isComingFromOffline{
//            playerView.controls?.backButton?.isHidden = false
//        } else if self.isTrailer == true {
//          playerView.controls?.backButton?.isHidden = false
//          self.playerView.controls?.setTitle(value: self.contentName, isHidde: false)
//        } else{
//            playerView.controls?.backButton?.isHidden = true
//        }
        
        // Handle AutoPlay
        if  !isComingFromOffline && !isTrailer && !isVideoAddon{
          if isPlaylist {
              print("Playlist UUID :::: \(self.muviPlayerData?.streamUniqID ?? "") \(self.playlistUuid)")
              self.getMediaQueue(stream_uniq_id: (self.muviPlayerData?.streamUniqID ?? ""), playlistUuid: self.playlistUuid)
          }
          else {
              self.getMediaQueue(stream_uniq_id: (self.muviPlayerData?.streamUniqID ?? ""))
          }
        } else{
            self.playerView.controls?.rewindButton?.isEnabled = false
            self.playerView.controls?.forwardButton?.isEnabled = false
        }
        
        if playerState == .play{
            self.playerView.play()
        }else{
            self.playerView.pause()
        }
        
        //MARK: - AIR Play
        if self.appD.airplayConnected == true {
            self.hideButtonsForAirplay()
            //self.playerView.controls?.subtitleButton?.isHidden = true
            self.playerView.removeSubtitles()
        } else {
            self.showButtonsForAirPlay()
            self.executeCodeForAirPlayNotConnected()
        }
    }
    
    func setWaterMark(){
        /// Watermark
        if UserDefaults.standard.string(forKey: "water_mark_status") == "1" {
            self.muviPlayerData?.waterMark = WaterMarkModel(status: appD.muviPlayerWaterMark.waterMark?.status ?? 0, email: appD.muviPlayerWaterMark.waterMark?.email ?? 0, ip: appD.muviPlayerWaterMark.waterMark?.ip ?? 0, date: appD.muviPlayerWaterMark.waterMark?.date ?? 0, phoneNumber: appD.muviPlayerWaterMark.waterMark?.phoneNumber ?? 0,opacity: appD.muviPlayerWaterMark.waterMark?.opacity ?? 0, behaviour: appD.muviPlayerWaterMark.waterMark?.behaviour ?? 0, position: appD.muviPlayerWaterMark.waterMark?.position ?? .dynamic,time: appD.muviPlayerWaterMark.waterMark?.time ?? 0 , timeConstant: appD.muviPlayerWaterMark.waterMark?.timeConstant ?? 0 )
        }
        if muviPlayerData?.waterMark?.status == 1{
            var waterMarkText = ""
            
            //MARK: CMS driven login & registration
            if UserDefaults.standard.string(forKey: "require_registration") == "1" {
                if muviPlayerData?.waterMark?.email == 1{
                    let email = UserDefaults.standard.string(forKey: "registeredemail") ?? ""
                    let truncatedEmail = email.count > 30 ? String(email.prefix(30)) + "..." : email
                    waterMarkText += truncatedEmail
                }
            }
            if muviPlayerData?.waterMark?.phoneNumber == 1 && UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO) != ""{
                if waterMarkText == ""{
                    waterMarkText += UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO)
                }
                else{
                    waterMarkText += "\n" + UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO)
                }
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
            var watermarkData = MuviWaterMark(text: waterMarkText, postion:.dynamic )
            if muviPlayerData?.waterMark?.behaviour == 2{
                 watermarkData = MuviWaterMark(text: waterMarkText, postion:muviPlayerData?.waterMark?.position ?? .dynamic )
            }
            watermarkData.watermarkFont = UIFont.lblNormal().withSize(12)
            watermarkData.watermarkTextColor = .white.withAlphaComponent(CGFloat(Double(muviPlayerData?.waterMark?.opacity ?? 0)/100.00))
           watermarkData.watermarkPositionChangeDuration = Double((muviPlayerData?.waterMark?.time ?? 0)*(muviPlayerData?.waterMark?.timeConstant ?? 0))
            playerView.setWatermark(watermarkData: watermarkData)
        }
    }
    
    func getMediaQueue(stream_uniq_id: String, playlistUuid: String = "", isEndUserPlaylist: Int = 0){
        
        print("media queue content:==: \(stream_uniq_id)")

        ApiGateway.shared.getMediaQueue(stream_uniq_id, playlistUuid: playlistUuid, isEnduserPlaylist: isEndUserPlaylist) { (success, message, output, error) in

            guard let outputData = output?.data, let mediaQueue = outputData.getMediaQueue else {
                return
            }
            let prevMedia = mediaQueue.previousContent
            let nextMedia = mediaQueue.nextContent
            self.nextMedia = MediaQueueModel()
            self.prevMedia = MediaQueueModel()

            var nextCategoriesUuids: String = ""
            var prevCategoriesUuids: String = ""
            if let nextContentcategories = mediaQueue.nextContent?.categories {
                let categoryUUIDs = nextContentcategories.compactMap { $0.categoryUuid }
                nextCategoriesUuids = categoryUUIDs.joined(separator: ",")
            }
            
            if let prevContentCategories = mediaQueue.previousContent?.categories {
                let categoryUUIDs = prevContentCategories.compactMap { $0.categoryUuid }
                prevCategoriesUuids = categoryUUIDs.joined(separator: ",")
            }
            
            print("Next Media Categories: \(nextCategoriesUuids)")
            print("Prev Media Categories: \(prevCategoriesUuids)")
            
            
            let prevMediaQueue = MediaQueueModel(content_title: prevMedia?.contentName ?? "", content_uniq_id: prevMedia?.contentUuid ?? "", isPurchased: true, purchaseMessage: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED),isFreeContent: prevMedia?.isFreeContent ?? false, categories: prevCategoriesUuids)
            let nextMediaQueue = MediaQueueModel(content_title: nextMedia?.contentName ?? "", content_uniq_id: nextMedia?.contentUuid ?? "", isPurchased: true, purchaseMessage: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED),isFreeContent: nextMedia?.isFreeContent ?? false, categories: nextCategoriesUuids)
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                guard success else {
                    self.playerView.controls?.rewindButton?.isEnabled = false
                    self.playerView.controls?.forwardButton?.isEnabled = false
                    return
                }

                if let prevMedia = prevMedia, prevMedia.contentUuid != ""{
                    self.prevMedia = prevMediaQueue
                    self.isContentAuthorized(muvi_uniq_id: prevMediaQueue.content_uniq_id, muvi_stream_uniq_id: prevMediaQueue.stream_uniq_id, isPrev: true)
                    self.playerView.controls?.rewindButton?.isEnabled = true
                    print("prev content:==: \(self.prevMedia.content_title) \(self.prevMedia.content_uniq_id)")
                }
                else{
                    self.playerView.controls?.rewindButton?.isEnabled = false
                    self.prevMedia = MediaQueueModel()
                    print("prev content:==: \(self.prevMedia.content_title) \(self.prevMedia.content_uniq_id)")
                }
                
                if let nextMedia = nextMedia, nextMedia.contentUuid != ""{
                    self.nextMedia = nextMediaQueue
                    self.isContentAuthorized(muvi_uniq_id: nextMediaQueue.content_uniq_id, muvi_stream_uniq_id: nextMediaQueue.stream_uniq_id, isPrev: false)
                    self.playerView.controls?.forwardButton?.isEnabled = true
                    print("next content:==: \(self.nextMedia.content_title) \(self.nextMedia.content_uniq_id)")
                }
                else{
                    self.playerView.controls?.forwardButton?.isEnabled = false
                    self.nextMedia = MediaQueueModel()
                    print("next content:==: \(self.nextMedia.content_title) \(self.nextMedia.content_uniq_id)")
                }
            })
        }
    }
    
    func isContentAuthorized(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        
        let purchaseType = (muviPlayerData?.contentTypesID == "3") ? "\(LanguageTranslation.shared.getLangString(key: LanguageKey.EPISODES).lowercased())" : "\(LanguageTranslation.shared.getLangString(key: LanguageKey.SHOW).lowercased())"
        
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

        ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: muvi_uniq_id) { (output, error) in
            if let output = output {
                self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                if self.isAuthorized == 1{
                    
                    if isPrev{
                        self.prevMedia.isPurchased = true
                        self.prevMedia.purchaseCode = output.code!
                    }
                    else{
                        self.nextMedia.isPurchased = true
                        self.nextMedia.purchaseCode = output.code!
                    }
                    // self.getVideoDetailsAutoPlay(muvi_uniq_id: muvi_uniq_id, muvi_stream_uniq_id: muvi_stream_uniq_id, isPrev: isPrev)
                    
                } else {
                    
                    if isPrev {
                        self.prevMedia.isPurchased = false
                        self.prevMedia.purchaseMessage = LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED)
                        
                    } else {
                        self.nextMedia.isPurchased = false
                        self.nextMedia.purchaseMessage = LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED)
                    }
                    
                }
                
                if isPrev{
                    // self.prevMedia.purchaseMessage = purchaseMessage
                }
                else{
                    // self.nextMedia.purchaseMessage = purchaseMessage
                }
            } else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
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
    
    ///This Methos is called when Play duartion time is over and show a alert message
    @objc func playDurationDismiss(){
        playerView.pause()
        
        var enable_subs = LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_HAVE_EXCEEDED_THE_TOTAL_DURATION_LIMIT_FOR_PLAYING_THE_CONTENT)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: enable_subs, preferredStyle: .alert)
        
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

extension PhoenixPlayerViewController: MuviPlayerPlaybackDelegate {
    private func beginSkipButtonSeek(player: MuviVideoPlayer, forward: Bool) {
        guard !isAdPlaying, !isTrailer, !isVideoAddon, !isComingFromOffline,
              muviPlayerData?.isLiveFeed != 1 else { return }
        let previousTime = seekEndTime
        seekingDidStart(player: player, item: player.currentItem as? MuviPlayerItem)
        if previousTime.isFinite {
            seekStartTime = forward ? min(seekStartTime, previousTime) : max(seekStartTime, previousTime)
        }
        skipButtonSeekPending = true
    }

    @objc private func skipButtonTimeDidJump(_ notification: Notification) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.skipButtonTimeDidJump(notification) }
            return
        }
        guard skipButtonSeekPending, !isAdPlaying,
              let item = notification.object as? AVPlayerItem,
              item === playerView.player.currentItem else { return }
        skipButtonSeekPending = false
        seekingDidEnd(player: playerView.player, item: item as? MuviPlayerItem)
        timeDidChange(player: playerView.player, to: playerView.player.currentTime())
    }

    func fastForwardAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        beginSkipButtonSeek(player: player, forward: true)
    }

    func fastRewindAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        beginSkipButtonSeek(player: player, forward: false)
    }


    func gearButtonAction(item: MuviPlayer.MuviPlayerItem?, player: MuviPlayer.MuviVideoPlayer) {
        
    }
    
    

    

    
    @objc func pollsButtonAction(_ sender: UIButton) {
        if self.isPollShowing == true {
            return
        }
        
        self.playerDelagte?.pollsButtonTapped(status: true)
    }
    
    func playbackItemReady(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        logAirPlayState("itemReady")
        observeAirPlayPlayback(on: player)
        refreshPictureInPictureControls()
        self.playingInNormalPlayer = true
        let nowDouble = Date().timeIntervalSince1970
        let timeStamp =  Int64(nowDouble*1000)
        self.appD.timeStamp = "\(timeStamp)"
        self.timeStamp = self.appD.timeStamp
        if (pausePlayerInBackgrd || isPreRollPlaying) && !self.isTrailer && !self.isVideoAddon{
            playerView.pause()
            playerState = .pause
            playerView.player.pause()
            return
        }
        self.playerView.player.currentItem?.preferredForwardBufferDuration = TimeInterval(8)
      

        if isAutoPlay { //If the content plays again from begining, update playerstatus = "start"
            playerView.stopBuffering()
            isAutoPlay = false
       //     playerView.pause()
            playerStatus = "start"
            if shouldStartNextEpisodeWhenReady {
                shouldStartNextEpisodeWhenReady = false
                playerState = .play
                playerView.play()
            }
        }
        else {
            shouldStartNextEpisodeWhenReady = false
            playerView.play()
        }

        if playerVideoBack {
            return
        }
      
        playerVideoPlayed = true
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
                self.appD.restrictRotation = .portrait //.allButUpsideDown
            }

            self.playerViewContainerHeight.constant = initialPlayerHeight
        }

        playerView.settingsPopup?.resolutionView.isHidden = self.isPlayerResolutionsAvailable ? false : true
        if self.isTrailer == true || self.isVideoAddon{
            self.playerView.player.currentItem?.preferredMaximumResolution = CGSize.zero
            if #available(iOS 14.0, *) {
                self.playerView.player.currentItem?.startsOnFirstEligibleVariant = true
            } else {
                // Fallback on earlier versions
            }
            if self.isTrailer {
                self.updateSettingsUI(subtitlecount: self.muviPlayerData?.subtitleData?.count ?? 0, isLive: self.muviPlayerData?.isLiveFeed ?? 0, resolutionCount: 0)
                if let videoURL = (player.currentItem?.asset as? AVURLAsset)?.url {
                    self.updatePlayerUI(videourl: videoURL, player: player)
                }
            } else {
                self.playerView.removeSubtitles()
                self.playerView.settingsPopup?.subtitleView.isHidden = true
                playerView.settingsPopup?.setInnerViewHeightConstraint = 120
            }
            self.playerView.settingsPopup?.resolutionView.isHidden = true
            self.playerView.settingsPopup?.audioView.isHidden = true
            if self.appD.isExpPlaybackSpeedEnable {
                self.playerView.controls?.gearButton?.isHidden = true
            } else {
                self.playerView.controls?.gearButton?.isHidden = false
            }
        } else {
            self.playerView.controls?.gearButton?.isHidden = isLiveContent
            
            if !self.isComingFromOffline {
                //MARK: Update player UI
                if let urlAsset = player.currentItem?.asset as? AVURLAsset {
                    let videoURL = urlAsset.url
                    self.updatePlayerUI(videourl: videoURL, player: player)
                }
            }
        }
        
        if self.muviPlayerData?.isLiveFeed == 1 {
            playerView.controls?.airplayContainer?.isHidden = true
        } else {
            playerView.controls?.airplayContainer?.isHidden = false
        }
        
        //For Airplay
        if self.appD.airplayConnected == true {
            playerView.subtitleLabel?.isHidden = true
            playerView.controls?.gearButton?.isHidden = true
            self.pollButton.isHidden = true
        } else {
            if self.isChannel {
                playerView.controls?.gearButton?.isHidden = true
            } else {
                //playerView.controls?.gearButton?.isHidden = isLiveContent
            }
            
            let hasAPISubtitles = (muviPlayerData?.subtitleData?.count ?? 0) > 0
            let hasEmbeddedSubtitles = self.subtitleTracks.options.count > 0
            playerView.subtitleLabel?.isHidden = !(hasAPISubtitles || hasEmbeddedSubtitles)
            
            self.showHidePollButton()
        }
        self.showGearIconForTrailer()
        if self.currentAudioTrack != nil{
            guard let allTracks = item?.audioTracks else { return }
            for tracks in allTracks{
                if tracks.language == currentAudioTrack?.language{
                    item!.setMediaTrack(track: tracks)
                    return
                }
            }
        }
        if isComingFromPIP {
            isComingFromPIP = false
            if selectedSubtitleIndex < (self.muviPlayerData?.subtitleData?.count ?? 0) && selectedSubtitleIndex > 0 {
                playerView.addSubtitles(fileFromRemote: URL(string: (self.muviPlayerData?.subtitleData?[selectedSubtitleIndex].subtitleUrl)!)!)
            }
            
            if selectedSubtitleIndex < (self.muviPlayerData?.subtitleData?.count ?? 0) && selectedSubtitleIndex > 0 {
                playerView.addSubtitles(fileFromRemote: URL(string: (self.muviPlayerData?.subtitleData?[selectedSubtitleIndex].subtitleUrl)!)!)
            }
            self.setSubTitleDataOnPopup()
        }
        if (Int(player.currentTime().seconds) == Int( 0.0)) && !isPlayerSeeking {
            self.stopPlayerTimer()
            
            if self.appD.targetName != Target.IROKOtv{
                self.callVideoLogs(status: "start")
            }
            
            self.startPlayerTimer()
          
        } else {
            self.startTime = player.currentTime().seconds
            isPlayerSeeking = false
            self.stopPlayerTimer()
            self.startPlayerTimer()
            
            if self.appD.targetName == Target.IROKOtv && (Int(player.currentTime().seconds) < Int( 30.0)) && !isPlayerSeeking{
                return
            }
            self.callVideoLogs(status: playerStatus)
           
        }
        
        /// Stream restriction
        self.triggerStreamRestrictionAPI(isSessionEnded: 0)
        
        if self.muviPlayerData?.isLiveFeed == 1 {
            
            let hasResolution = (self.muviPlayerData?.videoResolution?.count ?? 0) > 0
            let hasSubtitles = (self.muviPlayerData?.subtitleData?.count ?? 0) > 0
            let hasAudioTracks = self.audioTracks.options.count > 0
            let shouldHide = !(hasResolution || hasSubtitles || hasAudioTracks)
            
            DispatchQueue.main.async {
                self.playerView.controls?.gearButton?.isHidden = true //shouldHide
            }
        }
    }
    
    //For showing the Gear Icon in Trailer
    func showGearIconForTrailer() {
        guard self.isTrailer || self.isVideoAddon else { return }
        let hasTrailerSubtitles = self.isTrailer && (
            self.muviPlayerData?.subtitleData?.contains(where: { $0.languageType != "Off" && !($0.subtitleUrl ?? "").isEmpty }) == true
            || self.subtitleTracks.options.count > 0
        )
        playerView.controls?.gearButton?.isHidden = !((self.appD.isExpPlaybackSpeedEnable || hasTrailerSubtitles) && !self.appD.airplayConnected && self.muviPlayerData?.isLiveFeed != 1)
    }


    func backButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        if self.appD.airplayConnected == true {
            self.playerDelagte?.airPlayConnectionChanged(status: true)
            return
        }
        
        if isComingFromOffline{
            if #available(iOS 14.0, *){
                shouldPIPStop = false
                togglePictureInPictureMode()
                self.appD.playerBrightness = UIScreen.main.brightness
                dismiss(animated: true)
            }
        }
      if isTrailer{
          shouldPIPStop = true //false
          self.playerView.player.replaceCurrentItem(with: nil)
          self.appD.playerBrightness = UIScreen.main.brightness
          self.playerView.removeSubtitles()
       
      }
        
        //Update subtitle position
        if self.isFullScreen {
            //self.playerView.removeSubtitles()
            self.playerView.addSubtitleLabel(_isfullscreen: false)
            
            // Wait for Chromecast icon to appear, then remove it
            DispatchQueue.main.async {
                self.removeAllAVRoutePickerViews()
            }
        }
        
        self.isFullScreen = false
        self.playerView.controls?.backButton?.isHidden = !self.isFullScreen
        self.playerView.controls?.setTitle(value: self.contentName, isHidde: !self.isFullScreen)
        self.playerView.controls?.fullscreenButton?.set(active: false)
        if logoImage != nil{
            self.playerView.set(logo: self.logoImage!,isfullscreen: false)
        }
        //Poll Update
        self.updatePollButtonConstraints(isFullView: self.isFullScreen)
        self.updateFastForwardButtonConstraints(isFullView: self.isFullScreen)
        self.playerDelagte?.backButtonTabbed()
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
        self.stopPlayerTimer()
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
        self.stopPlayerTimer()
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
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.playbackDidEnd(player: player, notification: notification)
            }
            return
        }
        guard let completedItem = notification.object as? MuviPlayerItem,
              completedItem === player.currentItem,
              completedItem !== lastCompletedPlayerItem else { return }
        lastCompletedPlayerItem = completedItem
        airPlayRoutePickerCoordinator.dismissRoutes(in: playerView.controls) { [weak self] in
            guard let self = self, player.currentItem === completedItem else { return }
            self.finishContentPlayback()
        }
    }

    private func finishContentPlayback() {
        isPlayerSeeking = false
        let canAdvance = fromvc != "singlepartvc" && fromvc != "channelVc" && !isTrailer
            && !nextMedia.content_uniq_id.isEmpty && !isVideoAddon
            && (UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true)
            && appD.isAutoPlayEnable
        if !canAdvance && postRollAd == nil {
            reinitializePIPValues()
        }

        print("playbackDidEnd #####")
        self.appD.timeStamp = self.timeStamp
        self.callVideoLogs(status: "complete")
        self.triggerStreamRestrictionAPI(isSessionEnded: 1)
        self.stopPlayerTimer()
        self.dismisssCardView()
        self.questionArray.removeAll()
        self.playerView.controls?.pollingCardButton.isHidden = true



        self.playerDelagte?.airPlayConnectionChanged(status: false)
        self.playerView.hideSettingsView()
        if self.postRollAd == nil {
            self.removeAdData()
            var isNextButtonHide: Bool = (fromvc == "singlepartvc") || (fromvc == "channelVc") || isTrailer || isVideoAddon
            // playerView.controls?.forwardButton?.isHidden == false,
            if isNextButtonHide == false, self.nextMedia.content_uniq_id != "" && !self.isVideoAddon {
                if UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appD.isAutoPlayEnable{
                    isAutoPlay = true
                    self.playerDelagte?.nextButtonTapped(media: self.nextMedia, isAutoplay: true )

                    if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || !appD.loginRequiredFreeContent{
                        self.hidePlayerControls(false)
                    }
                }
                else{
                    self.playerDelagte?.playbackDidEnd()
                }
                return
            }else{
                self.playerDelagte?.playbackDidEnd()
            }
        }

        if #available(iOS 16.0, *) {
            self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
        } else {
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        }

        //MARK: Start PostRoll Ad
        if self.postRollAd != nil {
            self.playerView.player.replaceCurrentItem(with: nil)
            self.hidePlayerControls(true)
            self.playerView.controls?.showBuffering()
            self.isPostRollPlaying = true
            let adContext = VideoAds.AdUserContext(adType: "postroll", rollTime: self.postRollAd?.rollTime ?? 0)
            self.requestVastTagAd(adtag: self.postRollAd?.adTag ?? "", adcontext: adContext)
        }
        else {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_cast"), object: self, userInfo: nil)
            self.playingInNormalPlayer = false
            self.playerDelagte?.playbackDidEnd()
        }
        if self.appD.airplayConnected == true {
            self.hideButtonsForAirplay()
            self.playerView.player.replaceCurrentItem(with: nil)
        } else {
            self.showButtonsForAirPlay()
        }
    }

    func nextButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
    //    self.callVideoLogs(isStreamClosed: "half_play")
        self.removeAdData()
        self.playerDelagte?.nextButtonTapped(media: self.nextMedia, isAutoplay: false)
        if playerStatus == "complete"{
            playerStatus = "start"
        }else{
            playerStatus = "half_play"
        }
        print("tap next content:==: \(self.nextMedia.content_title) \(self.nextMedia.content_uniq_id)")
    }
    
    func previousButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
     //   self.callVideoLogs(isStreamClosed: "half_play")
        self.removeAdData()
        self.playerDelagte?.previoutButtonTapped(media: self.prevMedia)
        print("tap prev content:==: \(self.prevMedia.content_title) \(self.prevMedia.content_uniq_id)")
    }
    
    //MARK: - Playback Speed
    func playbackSpeedButton(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        let alert = UIAlertController(title: "Playback Speed", message: "", preferredStyle: .actionSheet)
        // Customize title font and color
        let attributedTitle = NSAttributedString(string: "Playback Speed", attributes: [
            NSAttributedString.Key.font: UIFont.lblBold().withSize(16),
            NSAttributedString.Key.foregroundColor: UIColor.black
        ])
        alert.setValue(attributedTitle, forKey: "attributedTitle")
        self.playerState = player.handler.isPlaying ? .play : .pause
        //player.pause()
        for (index, speed) in self.playerView.playBackSpeedValueArray.enumerated() {
            let title = speed == 1 ? "Normal" : String(format: "%gx", speed)
            let isSelected = (speed == self.currentPlayBackSpeed)
            let action = UIAlertAction(title: title, style: .default) { _ in
                self.playerView.setPlaybackSpeed(speed: speed, atIndex: index);
                self.currentPlayBackSpeed = speed
                self.currentSelectedPlaybackSpeedIndex = index
                self.setPlaybackSpeedTitleDataOnPopup()
                player.rate = speed
                if self.playerState == .play {
                    player.play()
                } else {
                    player.pause()
                }
            }
            // Set a different text color for the selected playback speed
            if isSelected {
                action.setValue(UIColor.red, forKey: "titleTextColor")
            }
            alert.addAction(action)
        }
        ///alert.popoverPresentationController?.sourceView = self.playerView.controls?.subtitleButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.playerView.controls?.subtitleButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        }))
        self.present(alert, animated: true, completion: nil)
    }
   
    //Set the Current Subtitle Text on PopUp
    func setPlaybackSpeedTitleDataOnPopup(){
        if self.playerView.playBackSpeedValueArray.count > 0 {
            let currentPlaybackSpeedValue = self.playerView.playBackSpeedValueArray[self.currentSelectedPlaybackSpeedIndex]
            var currentPlaybackSpeedText: String = "Normal"
            if currentPlaybackSpeedValue == 1.0 {
                currentPlaybackSpeedText = "Normal"
            } else {
                currentPlaybackSpeedText = String(format: "%gx", currentPlaybackSpeedValue)
            }
            
            self.playerView.settingsPopup?.setPlaybackSpeedTitleLabel = currentPlaybackSpeedText
        }
    }
    
    

    func fullscreenButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        print("fullscreenButtonAction:::: \(self.initialPlayerHeight)")
        self.isFullScreen = !isFullScreen
        
        //Update subtitle position
        //self.playerView.removeSubtitles()
        self.playerView.addSubtitleLabel(_isfullscreen: self.isFullScreen)
        
        self.playerView.controls?.fullscreenButton?.set(active: isFullScreen)
        self.playerDelagte?.fullscreenButtonTapped(isFullScreen:isFullScreen,isVideoVertical: self.isVideoVertical,item: item)
        self.playerView.controls?.backButton?.isHidden = !self.isFullScreen
        self.playerView.controls?.setTitle(value: self.contentName, isHidde: !self.isFullScreen)
        
        if self.appD.airplayConnected == true && !isFullScreen {
            self.playerView.controls?.fullscreenButton?.isHidden = true
        }
        
        //Set the Player Bottom Constraint as per the Device
        if UIDevice().userInterfaceIdiom == .phone {
            self.playerView.controls?.playerControlBottomConstraint.constant = 5
            
        } else {
            if isFullScreen {
                self.playerView.controls?.playerControlBottomConstraint.constant = 30
            } else {
                self.playerView.controls?.playerControlBottomConstraint.constant = 5
            }
        }
        self.playerView.layoutIfNeeded()
        
        if logoImage != nil{
            self.playerView.set(logo: self.logoImage!,isfullscreen: self.isFullScreen)
        }
        
        //Poll Update
        self.updatePollButtonConstraints(isFullView: self.isFullScreen)
        self.updateFastForwardButtonConstraints(isFullView: self.isFullScreen)
        
        // Wait for Chromecast icon to appear, then remove it
        DispatchQueue.main.async {
            self.removeAllAVRoutePickerViews()
        }
        
        return
    }
    
    func seekingDidStart(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        if self.muviPlayerData?.isLiveFeed == 1 {
            return
        }
        if self.appD.targetName != Target.IROKOtv {
            self.callVideoLogs(status: "half_play")
        }
        self.stopPlayerTimer()
        print("1##seekingDidStart :::::")
        isPlayerSeeking = true
        self.playerSeekingStarted = true
        self.seekStartTime = player.currentTime().seconds
    }
    
    func seekingDidEnd(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        self.stopPlayerTimer()
        self.startPlayerTimer()
        self.playerSeekingStop = true
        self.playerSeekingStarted = false
        if self.isPlaylist == 1 {
            self.isPlayerSeeking = false
        }
        self.seekEndTime = player.currentTime().seconds
        self.startTime = player.currentTime().seconds
    }
    
    func multiAudioButton(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        
        let audioTracks = item?.audioTracks
        let alert = UIAlertController(title: "Audio", message: "", preferredStyle: .actionSheet)
        
        player.pause()
        //  For selected index, the style is destructive
        for index in 0 ..< (audioTracks?.count ?? 0)! {
            
            let alertActionStyle = (audioTracks?[index].isSelected ?? false) ? UIAlertAction.Style.destructive : UIAlertAction.Style.default
            
            let alertAction = UIAlertAction(title: audioTracks?[index].name, style: alertActionStyle) { (alertActions) in
                
                player.play()
                item?.setMediaTrack(track: audioTracks![index])
                self.currentAudioTrack = audioTracks![index]
            }
            
            alert.addAction(alertAction)
        }
        
        ///alert.popoverPresentationController?.sourceView = self.playerView.controls?.multipleAudioButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.playerView.controls?.multipleAudioButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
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

extension PhoenixPlayerViewController: AutoPlayDelegate{
    
    func reloadData() -> AutoPlayData {
        return self.autoPlayContent ?? AutoPlayData()
    }
    
    func autoPlayAction() {
        
       PollingCardInfo.shared.pollingCardData?.removeAll()
       self.cardInfo()
        
        guard URL(string: self.muviPlayerData?.videoUrl ?? "") != nil else{
            if self.currentMedia.isPurchased{
                if self.currentMedia.muviPlayerData?.isLiveFeed != 1 {
                    let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.UNABLE_TO_PLAY_DUE_TO_THIRD_PARTY_CONTENT), preferredStyle: .alert)
                    
                    let defaultAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: { action in
                        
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
                    let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.UNABLE_TO_PLAY_DUE_TO_THIRD_PARTY_CONTENT), preferredStyle: .alert)
                    
                    let defaultAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: { action in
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
                let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: self.currentMedia.purchaseMessage, preferredStyle: .alert)
                
                let defaultAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: { action in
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
        
        /*
         playerView.controls?.resolutionButton?.isHidden = (muviPlayerData?.licenseUrl != "")
         playerView.controls?.subtitleButton?.isHidden = (muviPlayerData?.subtitleData?.count == 1)
         */
        if let subTitleDataCount = muviPlayerData?.subtitleData?.count {
            if subTitleDataCount == 1 {
                playerView.settingsPopup?.subtitleView.isHidden = true
                playerView.settingsPopup?.setInnerViewHeightConstraint = self.appD.isExpPlaybackSpeedEnable ? 160 : 140
            } else {
                playerView.settingsPopup?.subtitleView.isHidden = false
                playerView.settingsPopup?.setInnerViewHeightConstraint = self.appD.isExpPlaybackSpeedEnable ? 250 : 180
            }
        }
        
        playerView.settingsPopup?.subtitleView.isHidden = (muviPlayerData?.subtitleData?.count == 1)
        playerView.removeSubtitles()
        selectedSubtitleIndex = 0
        self.setSubTitleDataOnPopup()
        playerView.controls?.showBuffering()
        print("Subtitle Count ::: \((muviPlayerData?.subtitleData?.count))")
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
            self.stopPlayerTimer()
            self.playerView.playbackDelegate = nil
            
            self.playerView.player.replaceCurrentItem(with: nil)
            
        }
    }

}


//MARK: - Polling Card Feature

extension PhoenixPlayerViewController: UITableViewDelegate, UITableViewDataSource{
    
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

////--Anu
//extension Notification.Name {
//    static let playerIsReady = Notification.Name("playerisready")
//}

extension PhoenixPlayerViewController {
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
        
        let videoURL = ((muviPlayerData?.licenseUrl != "") ? muviPlayerData?.hls_url : muviPlayerData?.videoUrl)
        
        var finalVideoURL: URL!
        if isComingFromOffline{
            finalVideoURL = MuviDownloadUtility.homeDirectoryURL.appendingPathComponent(videoURL ?? "")//URL(fileURLWithPath: videoURL ?? "")
        }else{
            finalVideoURL = URL.init(string: (videoURL ?? ""))
        }
        
        if let url =  finalVideoURL{
            let item = MuviPlayerItem(url: url)
            //item.isEncrypted = (muviPlayerData?.licenseUrl != "")
            item.licenseURL = muviPlayerData?.licenseUrl ?? ""
//            item.certificateURL = URL(fileURLWithPath: certificateFilePath)

//            let playedLength = Double(muviPlayerData?.played_length ?? "0.0") ?? 0.0
            var playedLength = Double(self.muviPlayerData!.played_length.replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
            if isComingFromOffline{
                if let videoData = VideoDetailsEntity.fetchData(with: muviPlayerData?.streamUniqID ?? "", parentUuid: muviPlayerData?.contentParentUuid ?? ""){
                    playedLength = Double((videoData.playedLength) ?? "0.0".replacingOccurrences(of: "[^\\.\\d+]", with: "", options: [.regularExpression])) ?? 0.0
                }
            }
            
            if isComingFromOffline,
                let streamUniqID = muviPlayerData?.streamUniqID,
               let currentContent = VideoDetailsEntity.fetchData(with: streamUniqID, parentUuid: muviPlayerData?.contentParentUuid ?? "") {
                playedLength = currentContent.playedLength?.ns.doubleValue ?? 0.0
            }
            if (self.muviPlayerData?.duration?.toSeconds() ?? 0.0) <= Double(playedLength) {
                playedLength = 0.0
            }
            
            print("$$$ medialog req dd0", self.muviPlayerData?.duration?.toSeconds())
            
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
        if self.appD.targetName != "Sigma" {
            if self.appD.isExpPictureInPicture {
                setupPictureInPicture()
            } else {
                if self.appD.pictureInPictureController != nil {
                    self.appD.pictureInPictureController = nil
                }
            }
        }
        playerViewContainerHeight.constant = scrnProtraitWidthConst

        if !isFromPIP {
            reInitializePlayerVariables()
            playerView.enablePlaybackSpeed = enablePlaybackSpeedStatus
            playerView.defaultPlayBackSpeed = 1
            playerView.resetPlayBackSpeed()
            self.currentPlayBackSpeed = 1
            self.currentSelectedPlaybackSpeedIndex = 2
            self.setPlaybackSpeedTitleDataOnPopup()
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
        self.setSubTitleDataOnPopup()
        isVideoVertical = false
        isFullScreen = self.isComingFromOffline ? true : false
        playerState = .play
        // self.appD.playerState = self.playerState
        playerView.removeSubtitles()
        self.logID           = ""
        self.logTempID       = ""
        self.restrictStreamID = ""
        
    }
    
    func reinitializePIPValues(){
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromMultiAODAddon = false
        self.appD.comingFromSingleAODAddon = false
    }
    
}


extension PhoenixPlayerViewController: AVPictureInPictureControllerDelegate {
    
    private var hasRestorablePlayerItem: Bool {
        guard let item = playerView.player.currentItem as? MuviPlayerItem else { return false }
        return item !== lastCompletedPlayerItem && item.status != .failed
    }

    private func refreshPictureInPictureControls() {
        guard let controller = appD.pictureInPictureController,
              controller.playerLayer === playerView.renderingView.playerLayer else { return }
        let restrictSeeking = muviPlayerData?.isLiveFeed == 1 || isAdPlaying
            || isPreRollPlaying || isMidRollPlaying || isPostRollPlaying
        if #available(iOS 14.0, *) {
            controller.requiresLinearPlayback = restrictSeeking
        } else {
            controller.setValue(restrictSeeking, forKey: "requiresLinearPlayback")
        }
        controller.setValue(restrictSeeking, forKey: "controlsStyle")
    }

    func setupPictureInPicture() {
        // The controller belongs to this layer, not to an individual episode.
        // Replacing it during autoplay closes the active PiP window.
        if let controller = appD.pictureInPictureController,
           controller.playerLayer === playerView.renderingView.playerLayer {
            refreshPictureInPictureControls()
            return
        }
        print("---------setupPIP")
        do{
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try AVAudioSession.sharedInstance().setActive(true)
        }catch{
            print("AudioSessin Playback error occured")
        }
        
        // Ensure PiP is supported by current device.
        if AVPictureInPictureController.isPictureInPictureSupported() {
            // Create a new controller, passing the reference to the AVPlayerLayer.
            ///self.appD.pictureInPictureController = AVPictureInPictureController(playerLayer: playerView.renderingView.playerLayer)
            ///self.appD.pictureInPictureController.delegate = self
            
            //Support PiP for Vast Tag Ads
            self.appD.pictureInPictureProxy = IMAPictureInPictureProxy(avPictureInPictureControllerDelegate: self)
            self.appD.pictureInPictureController = AVPictureInPictureController(playerLayer: playerView.renderingView.playerLayer)
            self.appD.pictureInPictureController.delegate = self.appD.pictureInPictureProxy
            refreshPictureInPictureControls()
        }
    }
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        if !maximize_Player || (!hasRestorablePlayerItem && !isAdPlaying) {
            self.playingInNormalPlayer = false
            self.appD.isPipActive = false
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_cast"), object: self, userInfo: nil)
        }
        
        if !maximize_Player || (!hasRestorablePlayerItem && !isAdPlaying) {
            self.triggerStreamRestrictionAPI(isSessionEnded: 1)
            self.stopPlayerTimer()
        }
        
        if !appD.pipFromBackground && !maximize_Player {
            multipartPIPViewController = nil
            self.callVideoLogs(status: "half_play", isStreamClosed: "1")
            self.playerView.playbackDelegate = nil
            self.appD.isPlayerPlaying = false
            self.removeAdData()
            self.playerView.replacePlayer(item: nil, time: nil,resolutionChanged: false)
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"nowPlayingDetails"), object: self, userInfo: ["data" : true])
            self.reinitializePIPValues()
        }
        
        isPlayerSeeking = false
        appD.pipFromBackground = false
        maximize_Player = false
        
        if self.isAdPlaying && self.isPostRollPlaying && maximize_Player {
            self.removeAdData()
        }
    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        appD.prevPlayerContentId = appD.currentPlayerContentId
        print("---------pictureInPictureControllerDidStartPictureInPicture")
        self.appD.isPipActive = true
        if self.isAdPlaying && !self.isPreRollPlaying {
            self.setAdPlayer(pip: true)
        }
    }
    
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("---------pictureInPictureControllerWillStartPictureInPicture")
    }
        
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        multipartPIPViewController = nil
        print("---------failedToStartPictureInPictureWithError", error)
        print(error)
    }
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        self.isComingFromPIP = false
    }
        
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        print("---------restoreUserInterfaceForPictureInPictureStopWithCompletionHandler")
      
        if appD.stopPIP {
            shouldPIPStop = true
            appD.stopPIP = false
        }
        self.isComingFromPIP = true
        maximize_Player = true
        
        if Deeplink.shared.stopPip {
            Deeplink.shared.stopPip = false
            self.callVideoLogs(isStreamClosed: "1")
            reInitializePlayerVariables()
            shouldPIPStop = false
            completionHandler(true)
            return
        }
        
        if (!shouldPIPStop && hasRestorablePlayerItem) || self.isAdPlaying || (playerStatus == "complete" && self.postRollAd != nil) {
            guard let viewcontroller = appD.topViewController() else{
                completionHandler(false)
                return
            }
                
            //Update play state
            if playerView.player.isPlaying {
                playerView.isPlaying = true
            }
            else {
                playerView.isPlaying = false
            }
            
            // Autoplay can change the route flags while PiP is active. Restore the
            // retained multipart page first so its loaded queue remains authoritative.
            if let details = multipartPIPViewController,
               restoreMultipartDetailsFromPIP(details, from: viewcontroller) {
                completionHandler(true)
                return
            }

            if (self.appD.topViewController() as? PhoenixLoginViewController) != nil{
                self.tabBarController?.dismiss(animated: true, completion: nil)
            }
            if appD.comingFromSingleDetails || appD.comingFromSingleVODAddon{
              if MuviTemplate.shared.activeTemplate == .Phoenix {
                goToPhoenixSinglePartVOD(viewcontroller: viewcontroller)
              } else if MuviTemplate.shared.activeTemplate == .Raiden {
                goToRaidenSinglePartVOD(viewcontroller: viewcontroller)
              }
            }else if appD.comingFromMultiDetails || appD.comingFromMultiVODAddon{
              if MuviTemplate.shared.activeTemplate == .Phoenix {
                goToPhoenixMultipartVOD(viewcontroller: viewcontroller)
              } else if MuviTemplate.shared.activeTemplate == .Raiden {
                goToRaidenMultipartVOD(viewcontroller: viewcontroller)
              }
            }else if appD.comingFromSingleAODAddon{
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                  goToPhoenixSinglePartAOD(viewcontroller: viewcontroller)
                } else if MuviTemplate.shared.activeTemplate == .Raiden {
                  goToRaidenSinglePartAOD(viewcontroller: viewcontroller)
                }
              }
            else if appD.comingFromMultiAODAddon{
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                  goToPhoenixMultipartAOD(viewcontroller: viewcontroller)
                } else if MuviTemplate.shared.activeTemplate == .Raiden {
                  goToRaidenMultipartAOD(viewcontroller: viewcontroller)
                }
              }
            else if appD.comingFromSingleDOCAddon{
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    goToPhoenixSinglePartDOC(viewcontroller: viewcontroller)
                }
              }
            else if appD.comingFromMultiDOCAddon {
              if MuviTemplate.shared.activeTemplate == .Phoenix {
                  goToPhoenixMultipartDOC(viewcontroller: viewcontroller)
              }
            } else if appD.comingEndUserFromVideoPlaylist {
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    self.goEndUserVideoPlaylist(viewcontroller: viewcontroller)
                } else {
                    self.goEndUserRaidenVideoPlaylist(viewcontroller: viewcontroller)
                }
            }else if appD.comingFromVideoPlaylistDetails {
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    self.goToPhoenixVideoPlaylist(viewcontroller: viewcontroller)
                } else {
                    self.goToRaidenVideoPlaylist(viewcontroller: viewcontroller)
                }
            } else if appD.comingFromEpgDetails {
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    goToPhoenixEPGDetailsPageVC(viewcontroller: viewcontroller)
                } else {
                    goToRaidenEPGDetailsPageVC(viewcontroller: viewcontroller)
                }
            } else if appD.comingFromDownloads{
                if !((self.appD.topViewController() as? PhoenixPlayerViewController) != nil) {
                    self.appD.restrictRotation = .landscape
                    UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                    UIViewController.attemptRotationToDeviceOrientation()
                    self.appD.topViewController()?.present(self, animated: true)
                }
            }
            completionHandler(true)
        }else{
            self.stopPlayerTimer()
            self.callVideoLogs(isStreamClosed: "1")
            reInitializePlayerVariables()
            shouldPIPStop = false
            completionHandler(true)
        }

    }

  //MARK: - Go To Phoenix Single Part
  func goToPhoenixSinglePartVOD(viewcontroller: UIViewController){
    let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
    let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
    viewController.permalink = self.appD.permalink
    viewController.name = self.appD.name
    viewController.poster = self.appD.poster
    viewController.isPlaying = self.appD.comingFromSingleVODAddon ? false : true
    viewController.contentType = self.appD.contentType
    viewController.hidesBottomBarWhenPushed = true

    if (viewcontroller as? PhoenixDetailsPageViewController != nil){
        var viewControllers = navigationController?.viewControllers
        viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
        navigationController?.setViewControllers(viewControllers!, animated: false)
    }

    self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
  }

  //MARK: - Go To Raiden Single Part VOD
  func goToRaidenSinglePartVOD(viewcontroller: UIViewController){
    let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
    let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
    viewController.permalink = self.appD.permalink
    viewController.name = self.appD.name
    viewController.poster = self.appD.poster
    viewController.isPlaying = self.appD.comingFromSingleVODAddon ? false : true
    viewController.contentType = self.appD.contentType
    viewController.hidesBottomBarWhenPushed = true
    if (viewcontroller as? RaidenSinglePartVideoViewController != nil){
        var viewControllers = navigationController?.viewControllers
        viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
        navigationController?.setViewControllers(viewControllers!, animated: false)
    }
    self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
  }

    // Keep the loaded episode/season state and autoplay delegate while the page is offscreen in PiP.
    private func restoreMultipartDetailsFromPIP(_ details: UIViewController, from viewController: UIViewController) -> Bool {
        guard let navigationController = viewController.navigationController else { return false }
        playerDelagte = details as? PlayerDelegate
        if navigationController.viewControllers.contains(where: { $0 === details }) {
            navigationController.popToViewController(details, animated: false)
        } else {
            navigationController.pushViewController(details, animated: false)
        }
        multipartPIPViewController = nil
        return true
    }

  //MARK: - Go to Phoenix Multipart
  func goToPhoenixMultipartVOD(viewcontroller: UIViewController){
    let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
    let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
    viewController.permalink = self.appD.permalink
    viewController.contentName =  self.appD.name
    viewController.structureUuid = self.appD.structureUuid
    viewController.contentParentUuid = self.appD.contentParentUuid
    viewController.rootParentUuid = self.appD.rootParentUuid
    viewController.mainParentUuid = self.appD.parentid
    viewController.path = self.appD.path
    viewController.isPlaying = self.appD.comingFromMultiVODAddon ? false : true
    viewController.hidesBottomBarWhenPushed = true
    if (viewcontroller as? PhoenixMultipartDetailsViewController != nil){
        var viewControllers = navigationController?.viewControllers

        viewControllers?.removeLast(1) //here 2 views to pop index numbers of views

        navigationController?.setViewControllers(viewControllers!, animated: false)
    }
    self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
  }

  //MARK: - Go to Raiden Multipart
  func goToRaidenMultipartVOD(viewcontroller: UIViewController){
    let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
    let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
    viewController.permalink = self.appD.permalink
    viewController.contentName =  self.appD.name
    viewController.structureUuid = self.appD.structureUuid
    viewController.contentParentUuid = self.appD.contentParentUuid
    viewController.rootParentUuid = self.appD.rootParentUuid
    viewController.mainParentUuid = self.appD.parentid
    viewController.path = self.appD.path
    viewController.isPlaying = self.appD.comingFromMultiVODAddon ? false : true
    viewController.hidesBottomBarWhenPushed = true
    if (viewcontroller as? RaidenMultipartVideoViewController != nil){
        var viewControllers = navigationController?.viewControllers

        viewControllers?.removeLast(1) //here 2 views to pop index numbers of views

        navigationController?.setViewControllers(viewControllers!, animated: false)
    }
    self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
  }

    //MARK: - Go To Phoenix Single Part AOD
  func goToPhoenixSinglePartAOD(viewcontroller: UIViewController){
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
      viewController.permalink = self.appD.permalink
      viewController.name = self.appD.name
      viewController.poster = self.appD.poster
      viewController.isPlaying = self.appD.comingFromSingleAODAddon ? false : true
      viewController.hidesBottomBarWhenPushed = true

      if (viewcontroller as? PhoenixAudioDetailsPageViewController != nil){
          var viewControllers = navigationController?.viewControllers
          viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
          navigationController?.setViewControllers(viewControllers!, animated: false)
      }

      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }

    //MARK: - Go To Raiden Single Part AOD
    func goToRaidenSinglePartAOD(viewcontroller: UIViewController){
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
      viewController.permalink = self.appD.permalink
      viewController.name = self.appD.name
      viewController.poster = self.appD.poster
      viewController.isPlaying = self.appD.comingFromSingleAODAddon ? false : true
      viewController.hidesBottomBarWhenPushed = true
      if (viewcontroller as? RaidenSinglepartAudioViewController != nil){
          var viewControllers = navigationController?.viewControllers
          viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
          navigationController?.setViewControllers(viewControllers!, animated: false)
      }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }

    //MARK: - Go to Phoenix Multipart AOD
    func goToPhoenixMultipartAOD(viewcontroller: UIViewController){
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
      viewController.permalink = self.appD.permalink
      viewController.contentName =  self.appD.name
      viewController.structureUuid = self.appD.structureUuid
      viewController.contentParentUuid = self.appD.contentParentUuid
      viewController.rootParentUuid = self.appD.rootParentUuid
    //  viewController.mainParentUuid = self.appD.parentid
      viewController.path = self.appD.path
      viewController.isPlaying = self.appD.comingFromMultiAODAddon ? false : true
      viewController.hidesBottomBarWhenPushed = true
      if (viewcontroller as? PhoenixMultipartAudioDetailsViewController != nil){
          var viewControllers = navigationController?.viewControllers

          viewControllers?.removeLast(1) //here 2 views to pop index numbers of views

          navigationController?.setViewControllers(viewControllers!, animated: false)
      }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }

    //MARK: - Go to Raiden Multipart AOD
    func goToRaidenMultipartAOD(viewcontroller: UIViewController){
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
      viewController.permalink = self.appD.permalink
      viewController.contentName =  self.appD.name
      viewController.structureUuid = self.appD.structureUuid
      viewController.contentParentUuid = self.appD.contentParentUuid
      viewController.rootParentUuid = self.appD.rootParentUuid
      viewController.mainParentUuid = self.appD.parentid
      viewController.path = self.appD.path
      viewController.isPlaying = self.appD.comingFromMultiAODAddon ? false : true
      viewController.hidesBottomBarWhenPushed = true
      if (viewcontroller as? RaidenMultipartAudioViewController != nil){
          var viewControllers = navigationController?.viewControllers

          viewControllers?.removeLast(1) //here 2 views to pop index numbers of views

          navigationController?.setViewControllers(viewControllers!, animated: false)
      }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
    
    //MARK: - Go To Phoenix Single Part DOC
    func goToPhoenixSinglePartDOC(viewcontroller: UIViewController){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixDocumentDetailsViewController
      viewController.permalink = self.appD.permalink
      viewController.name = self.appD.name
      viewController.poster = self.appD.poster
      viewController.isPlaying = self.appD.comingFromSingleAODAddon ? false : true
      viewController.hidesBottomBarWhenPushed = true
      if (viewcontroller as? PhoenixDocumentDetailsViewController != nil){
          var viewControllers = navigationController?.viewControllers
          viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
          navigationController?.setViewControllers(viewControllers!, animated: false)
      }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }

    //MARK: - Go to Phoenix Multipart DOC
    func goToPhoenixMultipartDOC(viewcontroller: UIViewController){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartDocumentDetailsViewController
      viewController.permalink = self.appD.permalink
      viewController.contentName =  self.appD.name
      viewController.structureUuid = self.appD.structureUuid
      viewController.contentParentUuid = self.appD.contentParentUuid
      viewController.rootParentUuid = self.appD.rootParentUuid
    //  viewController.mainParentUuid = self.appD.parentid
      viewController.path = self.appD.path

      viewController.hidesBottomBarWhenPushed = true
      if (viewcontroller as? PhoenixMultipartDocumentDetailsViewController != nil){
          var viewControllers = navigationController?.viewControllers

          viewControllers?.removeLast(1) //here 2 views to pop index numbers of views

          navigationController?.setViewControllers(viewControllers!, animated: false)
      }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
    
  //MARK: - Go To Phoenix Video Playlist
  func goToPhoenixVideoPlaylist(viewcontroller: UIViewController){
    let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
    let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_VIDEO_PLAYLIST_VC) as! PhoenixVideoPlaylistViewController
    viewController.permalink = self.appD.permalink
    viewController.contentName =  self.appD.name
    viewController.isPlaying = true
    viewController.hidesBottomBarWhenPushed = true
      if self.navigationController != nil{
          let nc = self.navigationController
          print("beforepip\(nc!.viewControllers)")
          let exists = nc!.containsViewController(ofKind: PhoenixVideoPlaylistViewController.self)

          nc!.removeAnyViewControllers(ofKind: PhoenixVideoPlaylistViewController.self)
          let existsViewall = nc!.containsViewController(ofKind: PhoenixEpisodeViewAllViewController.self)

          nc!.removeAnyViewControllers(ofKind: PhoenixEpisodeViewAllViewController.self)
          print("beforepip22\(nc!.viewControllers)")
      }
    self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
  }
    
    //MARK: - Go To Phoenix Video Playlist
    func goEndUserVideoPlaylist(viewcontroller: UIViewController){
      let viewController = PlayListStoryboardManager.instantiateViewController(.VideoUserPlaylistDetailsViewController, from: .Playlist) as! VideoUserPlaylistDetailsViewController
      viewController.permalink = self.appD.permalink
      viewController.contentName =  self.appD.name
      viewController.isPlaying = true
      viewController.hidesBottomBarWhenPushed = true
        if self.navigationController != nil{
            let nc = self.navigationController
            let exists = nc!.containsViewController(ofKind: VideoUserPlaylistDetailsViewController.self)

            nc!.removeAnyViewControllers(ofKind: VideoUserPlaylistDetailsViewController.self)
            let existsViewall = nc!.containsViewController(ofKind: PhoenixEpisodeViewAllViewController.self)

            nc!.removeAnyViewControllers(ofKind: PhoenixEpisodeViewAllViewController.self)
            print("beforepip22\(nc!.viewControllers)")
        }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
    func goEndUserRaidenVideoPlaylist(viewcontroller: UIViewController){
      let viewController = PlayListStoryboardManager.instantiateViewController(.RaidenVideoUserPlaylistViewController, from: .Playlist) as! RaidenVideoUserPlaylistViewController
      viewController.permalink = self.appD.permalink
      viewController.contentName =  self.appD.name
      viewController.isPlaying = true
      viewController.hidesBottomBarWhenPushed = true
        if self.navigationController != nil{
            let nc = self.navigationController
            let exists = nc!.containsViewController(ofKind: RaidenVideoUserPlaylistViewController.self)

            nc!.removeAnyViewControllers(ofKind: RaidenVideoUserPlaylistViewController.self)
            let existsViewall = nc!.containsViewController(ofKind: PhoenixEpisodeViewAllViewController.self)

            nc!.removeAnyViewControllers(ofKind: RaidenVideoPlaylistViewController.self)
            print("beforepip22\(nc!.viewControllers)")
        }
      self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }

  //MARK: - Go To Raiden Video Playlist View Controller
  func goToRaidenVideoPlaylist(viewcontroller: UIViewController){
    let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
    let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIDEOPLAYLIST_VC) as! RaidenVideoPlaylistViewController
    viewController.permalink = self.appD.permalink
    viewController.contentName =  self.appD.name
    viewController.isPlaying = true
    viewController.hidesBottomBarWhenPushed = true
      if self.navigationController != nil{
          let nc = self.navigationController
          print("beforepip\(nc!.viewControllers)")
          let exists = nc!.containsViewController(ofKind: RaidenVideoPlaylistViewController.self)

          nc!.removeAnyViewControllers(ofKind: RaidenVideoPlaylistViewController.self)
          let existsViewall = nc!.containsViewController(ofKind: RaidenEpisodeViewAllViewController.self)

          nc!.removeAnyViewControllers(ofKind: RaidenEpisodeViewAllViewController.self)
          print("beforepip22\(nc!.viewControllers)")
      }
    self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
  }
    
    //EPG
    func goToPhoenixEPGDetailsPageVC(viewcontroller: UIViewController){
        let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsPageViewController, from: .EPG) as! EPGDetailsPageViewController
        viewController.permalink = self.appD.permalink
        viewController.contentName = self.appD.name
        viewController.poster = self.appD.poster
        if let data = self.appD.channelDetails {
            viewController.channelDetails = data
        }
        
        viewController.isPlaying = true
        viewController.hidesBottomBarWhenPushed = true

        if (viewcontroller as?  EPGDetailsPageViewController != nil){
            var viewControllers = navigationController?.viewControllers
            viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
            navigationController?.setViewControllers(viewControllers!, animated: false)
        }

        self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
    
    func goToRaidenEPGDetailsPageVC(viewcontroller: UIViewController){
        let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
        viewController.permalink = self.appD.permalink
        viewController.contentName = self.appD.name
        viewController.poster = self.appD.poster
        viewController.isPlaying = true
        if let data = self.appD.channelDetails {
            viewController.channelDetails = data
        }
        viewController.hidesBottomBarWhenPushed = true

        if (viewcontroller as? EPGDetailsRaidenViewController != nil){
            var viewControllers = navigationController?.viewControllers
            viewControllers?.removeLast(1) //here 2 views to pop index numbers of views
            navigationController?.setViewControllers(viewControllers!, animated: false)
        }

        self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
}

extension UINavigationController
{
    /// Given the kind of a (UIViewController subclass),
    /// removes any matching instances from self's
    /// viewControllers array.
    
    func removeAnyViewControllers(ofKind kind: AnyClass)
    {
        self.viewControllers = self.viewControllers.filter { !$0.isKind(of: kind)}
    }
    
    /// Given the kind of a (UIViewController subclass),
    /// returns true if self's viewControllers array contains at
    /// least one matching instance.
    
    func containsViewController(ofKind kind: AnyClass) -> Bool
    {
        return self.viewControllers.contains(where: { $0.isKind(of: kind) })
    }
}

extension PhoenixPlayerViewController {
    func setPlayerItem(_ playedLength: Double = 0.0 , _ item: MuviPlayerItem) {
        let seekTime = CMTimeMake(value: Int64(playedLength), timescale: 1)
        if(seekTime == .zero) || self.appD.startOverVOD{
            self.appD.startOverVOD = false
            playerView.set(item: item, playerState: playerState)
        }
        else{
            playerView.set(item: item, seekTime: seekTime, playerState: playerState)
        }
    }
    
    func hidePlayerControls(_ isHidden: Bool) {
        let shouldHide = isHidden || isAdPlaying
        self.playerView.hideMuviPlayerControls = shouldHide
        self.playerView.controls?.isHidden = shouldHide
        self.playerView.waterMarkLabel.isHidden = shouldHide
        self.playerView.playerLogo.isHidden = shouldHide
        self.playerView.subtitleLabel?.isHidden = shouldHide
        self.playerView.isUserInteractionEnabled = !shouldHide
        if shouldHide {
            self.pollButton.isHidden = true
        }
        if adControlsVisibilityObservation == nil, let controls = self.playerView.controls {
            adControlsVisibilityObservation = controls.observe(\.isHidden, options: [.new]) { [weak self] controls, _ in
                guard self?.isAdPlaying == true, !controls.isHidden else { return }
                controls.isHidden = true
            }
        }
        if !shouldHide {
            self.playerView.controls?.sliderSetVisible(status: 1)
        }
        if self.appD.airplayConnected {
            self.hideButtonsForAirplay()
        }
    }
    
    func playbackDidBegin(player: MuviVideoPlayer) {
        if isVideoAddon {
            playerState = .play
        }
        lastCompletedPlayerItem = nil
        if playerStatus == "complete" { playerStatus = "start" }
        shouldPIPStop = false
        refreshPictureInPictureControls()
    }

    func playbackDidBegin(player: MuviVideoPlayer, seekTime: CMTime) {
        if isVideoAddon {
            playerState = .play
        }
        lastCompletedPlayerItem = nil
        if playerStatus == "complete" { playerStatus = "start" }
        shouldPIPStop = false
        refreshPictureInPictureControls()
    }

    func playbackReady(player: MuviVideoPlayer) {
        print("playbackReady")
        self.playerView.controls?.behaviour.show()
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 5.0) {
            self.hidePlayerControls(false)
        }
    }
    
    func playbackDidPause(player: MuviVideoPlayer) {
        logAirPlayState("playbackDidPause")
        // For autoplay, show player controllers when video completes
        if self.autoplayPlayerControllers {
            self.playerView.controls?.behaviour.show()
        }
    }
    
    func resetEndTime(toTime: Double) -> String {
        var timeFormat: String = "HH:mm:ss"
        if toTime <= 3599{
            timeFormat = "mm:ss"
        }
        let date = Date(timeIntervalSince1970: toTime)
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone.init(secondsFromGMT: 0)
        formatter.dateFormat = timeFormat
        let endTime = formatter.string(from: date)
        return endTime
    }
}

extension CGSize {
    init?(resolutionString: String) {
        let components = resolutionString.split(separator: "x")
        guard components.count == 2,
              let width = Double(components[0]),
              let height = Double(components[1]) else {
            return nil
        }
        self.init(width: width, height: height)
    }
}

extension PhoenixPlayerViewController: AVAssetResourceLoaderDelegate {}

//MARK: - Player Timer
extension PhoenixPlayerViewController {
   
    func startPlayerTimer() {
        self.callLogTimer = Timer.scheduledTimer(timeInterval: self.mediaLogTime,
                                                 target: self,
                                                 selector: #selector(self.updateVideoLog),
                                                 userInfo: nil,
                                                 repeats: true)
        
        self.streamRestrictionTimer = Timer.scheduledTimer(timeInterval: self.streamRestrictionTime,
                                                           target: self,
                                                           selector: #selector(self.streamRestrictionTimerTrigger),
                                                           userInfo: nil,
                                                           repeats: true)
    }
    
    func stopPlayerTimer(initial: Bool = false) {
        /// Stop media log timer
        self.callLogTimer?.invalidate()
        self.callLogTimer = nil
        
        /// Stop stream restriction timer
        self.streamRestrictionTimer?.invalidate()
        self.streamRestrictionTimer = nil
    }
}

//MARK: - Media log - Analytics
extension PhoenixPlayerViewController {
    
    @objc func updateVideoLog() {
        if self.appD.targetName != Target.IROKOtv{
            self.callVideoLogs(status: "half_play")
        }
    }
    
    func callVideoLogs(status: String = "half_play", isStreamClosed: String = "0"){
        /// Do not trigger analytics api if content is not playing
        if status == "half_play" && playerView.isPlaying == false {
            return
        }
        
        var playedLength = 0.0
        
        if status != "start" {
            playedLength = (playerView.player.currentTime().seconds - self.startTime)
        }
        
        playedLength = abs(playedLength)
        playerStatus = status
        self.startTime = playerView.player.currentTime().seconds
        
        if isComingFromOffline{
            guard var currentVideoData = VideoDetailsEntity.fetchData(with: muviPlayerData?.streamUniqID ?? "", parentUuid: muviPlayerData?.contentParentUuid ?? "") else{
                return
            }
            
            var played_length = "\(playerView.player.currentTime().seconds)"
            
            if status == "complete"{
                isPlayerSeeking = false
            }
            
            currentVideoData.playedLength = played_length
            VideoDetailsEntity.updateData(with: currentVideoData)
            
            return
        }
        
        var resumeTime: String = "\(playerView.player.currentTime().seconds)"
        
        if status == "complete"{
            resumeTime = "0"
        }
        
        guard let contentUuid = muviPlayerData?.contentUniqID,contentUuid != "" else { return }
        
        /// If played content is live, set total duration to 0.0
        self.videoTotalDuration = (self.videoTotalDuration.isNaN || self.videoTotalDuration < 0.0) ? 0.0 : self.videoTotalDuration
        
        /// For live content self.muviPlayerData?.thirdparty_url is 1
        if (Double(resumeTime) ?? 0.0 <= self.videoTotalDuration) || self.muviPlayerData?.isLiveFeed == 1 || self.isChannel {
            customData.userName = (customData.userEmail.isEmpty == true) ? "" : customData.userName
            
            if status == "complete"{
                print(String(playedLength))
            }
            
            ApiGateway.shared.callMediaLog(contentUuid: contentUuid, seasonUUID: muviPlayerData?.seasonID ?? "", playedLength: String(playedLength), contentType:"1", mediaType: "\(muviPlayerData?.contentAssetType ?? 1)", resumeTime: resumeTime, watchStatus: status, contentParentUuid: muviPlayerData?.rootParentUuid ?? "", isPlaylist: self.isPlaylist, isDrm: muviPlayerData?.isDrm ?? 0, mediaDuration: self.videoTotalDuration, timeStamp: self.appD.timeStamp, maturityRating: self.muviPlayerData?.maturityRating ?? 0, customData: self.customData)
            
            if status == "complete"{
                self.appD.timeStamp = ""
            }
        }
    }
}

//MARK: - Stream Restriction
extension PhoenixPlayerViewController {
    
    @objc func streamRestrictionTimerTrigger() {
        self.triggerStreamRestrictionAPI()
    }
    
    func triggerStreamRestrictionAPI(isSessionEnded: Int = 0) {
        if let contentUuid = muviPlayerData?.contentUniqID,contentUuid != "" {
            self.setStreamRestriction(contentUuid: contentUuid, contentType: muviPlayerData?.contentAssetType ?? 0, isSessionEnded: isSessionEnded, mediaType: muviPlayerData?.contentAssetType ?? 0)
        }
    }
    
    func setStreamRestriction(contentUuid: String, contentType: Int, isSessionEnded: Int, mediaType: Int) {
        ApiGateway.shared.streamRestriction(contentUuid: contentUuid, contentType: contentType, isSessionEnded: isSessionEnded, mediaType: mediaType) { output, error in
            
            if let error = error {}
            else if let output = output {}
        }
    }
    
    @MainActor
    func isVideoPlayable(_ url: URL, isDRM: Bool = false) async -> Bool {
        // DRM streams can't become readyToPlay without a key session, so only check the URL is valid
        if isDRM {
            let urlString = url.absoluteString
            let isValid = !urlString.isEmpty && urlString.lowercased().contains(".m3u8")
            return isValid
        }
        
        let playerItem = AVPlayerItem(url: url)
        let validationPlayer = AVPlayer(playerItem: playerItem)

        validationPlayer.pause()

        return await withCheckedContinuation { continuation in
            var observer: NSKeyValueObservation?
            var timeoutWorkItem: DispatchWorkItem?
            var isCompleted = false

            func complete(_ result: Bool) {
                guard !isCompleted else { return }
                isCompleted = true

                timeoutWorkItem?.cancel()
                observer?.invalidate()
                observer = nil

                continuation.resume(returning: result)
            }

            let timeout = DispatchWorkItem {
                print("Video validation timed out")
                complete(false)
            }

            timeoutWorkItem = timeout

            observer = playerItem.observe(
                \.status,
                options: [.initial, .new]
            ) { item, _ in
                DispatchQueue.main.async {
                    switch item.status {
                    case .readyToPlay:
                        complete(true)

                    case .failed:
                        print("Video failed:", item.error?.localizedDescription ?? "Unknown")
                        complete(false)

                    default:
                        break
                    }
                }
            }

            DispatchQueue.main.asyncAfter(
                deadline: .now() + 5,
                execute: timeout
            )
        }
    }
}
