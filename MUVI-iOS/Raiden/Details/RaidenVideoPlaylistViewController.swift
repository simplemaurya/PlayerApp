//
//  RaidenVideoPlaylistViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 21/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK
import MuviPlayer
import AVKit

class RaidenVideoPlaylistViewController: UIViewController {
    
    @IBOutlet weak var playerMainContainerView: UIView!
    @IBOutlet weak var contentPoster: UIImageView!
    @IBOutlet weak var contentOverlay: UIImageView!
    @IBOutlet weak var headerPlayPauseButton: UIButton!
    @IBOutlet weak var tableview: UITableView!
    
    
    //VARIABLES
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var headerHeight = CGFloat(0.0)
    var shimmer: RaidenMultipartVideoShimmer!
    var levelConfigHeading: LevelConfigData?
    var alertUtility = AlertUtility()
    var permalink: String?
    var structureUuid: String?
    var contentDesc = ""
    var contentName = ""
    var videoDurations:String?
    let appD = UIApplication.shared.delegate as! AppDelegate
    var langChoose:String!
    var offset = 1
    var series_number:String! = ""
    var muvi_uniq_id:String = ""
    var poster = ""
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    
    //Video Details Variables
    var playerViewController = RaidenPlayerViewController.shared
    var hidePlayButton = false
    var hideDownloadButton = true
    var selectedIndex = -1
    
    var videoData:MuviPlayerModel?
    
    var isResume:Bool = false
    
    var isDownloadClicked = false
    var isFullScreen:Bool = false
    var isPlaying = false
    //PPV Details Variables
    var PPVData: PPVCheckModel?
    //Is Parent
    var isParent = false
    var path = ""
    let multipartViewModel = MultipartViewModel()
    var headerCell : PhoenixDetailsPageHeaderCell?
    //Button Sheet
    
    var seasonHeaderName : String = ""
    var seasonButtonTitle : String = ""
    var episodeName: String = ""
    var isLoadedFirst = false
    var selectedCellIndex : Int?
    var rootParentUuid = ""
    
    var episodeContentList : ParentContentList? {
        didSet {
            self.tableview.reloadData()
            self.setupPlaypauseButton()
        }
    }
    
    //Set the Child Data
    var selectedChildData : ContentList? {
        didSet {
            self.updateCategoriesArray()
        }
    }
    
    var currentVideoContentUuid: String? {
        didSet {
            self.tableview.reloadData()
        }
    }
    var currentVideoName : String?
    var isEpisodeViewAll : Bool = false
    var isPaymentShow: Bool = false
    
    var googleCastButton = GCKUICastButton()
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var categoriesArray: [String] = [String]()
    var hideStartOver = false
    
    var hasResumed: Bool = false
    var showPlayButton: Bool = false
    var isResumeCalled: Bool = false
    var adminPlaylistData = AdminPlayListContentList()
    
    //Live Chat
    private var chatInnerView: ChatView!
    var portraitConstraints: [NSLayoutConstraint] = []
    var landscapeConstraints: [NSLayoutConstraint] = []
    private let dimView = UIView()
    private let bottomSheet = UIView()
    private var isChatEnabled = false
    private var hasCalledChatAvailabilityAPI = false
    private var playerContainerOriginalConstraints: [NSLayoutConstraint] = []
    private var playerContainerFullscreenConstraints: [NSLayoutConstraint] = []

    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.changeStatusBarStyle()
        self.setUpNavigationBarMenu()
        self.setUpTableView()
        self.setUpCallBack()
        self.setupPlayerView()
        self.setUpPollView()
        self.setUpChatView()
        playerViewController.playerDelagte = self
        playerViewController.onChatTap = { [weak self] in
            print("Live button tapped")
            self?.showChatView()
        }
        self.isResumeCalled = false
        self.setChromeCast()
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateCastButton), name:Notification.Name(rawValue: "update_cast"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.castMediaLoaded), name:Notification.Name(rawValue: "CastMediaLoded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateNowPlayingStatus), name:Notification.Name(rawValue: "now_playing"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.failedCastingMedia), name:Notification.Name(rawValue: "failed_cast"), object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.embedMuviPlayer(self.playerMainContainerView)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        disableIQKeyboardManager()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        self.appD.allowRotate = false
        self.isEpisodeViewAll = false
        
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            if self.multipartViewModel.isDownloadClicked {
                DispatchQueue.main.async {
                    self.appD.loginPlay = false
                    self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.currentDownloadContent.movieUniqueId ?? "", true, downloadContent: self.multipartViewModel.currentDownloadContent, isPlaylist: true, fromPaymentVC: true)
                }
            }
            else {
                if self.appD.bulkDownload && self.episodeContentList?.childContent?.count ?? 0 > 0 {
                    // TODO:
                }
                else {
                    self.multipartViewModel.actionAfterPayment()
                }
            }
        }
        else if self.isDownloadClicked{
            DispatchQueue.main.async {
                self.appD.loginPlay = false
                self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.currentDownloadContent.movieUniqueId ?? "", true, downloadContent: self.multipartViewModel.currentDownloadContent, isPlaylist: true)
            }
        }
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        self.currentVideoContentUuid = self.appD.currentVideoContentUuid
        if self.playerViewController.isComingFromPIP {
            self.updateChatAvailability(for: currentVideoContentUuid ?? appD.currentVideoContentUuid)
        }

        if self.appD.airplayConnected == true && self.isPaymentShow == true  {
            self.isPlaying = false
            self.playerViewController.isComingFromPIP = false
            self.playerViewController.playerView.isHidden = true
            self.hidePlayButton = false
            self.currentVideoContentUuid = ""
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        enableIQKeyboardManager()
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableview.cellForRow(at: indexPath) as? RaidenSeasonTableViewCell {
            cell.fromVodPlaylist = false
        }
        
        if self.appD.airplayConnected == true {
            self.isPlaying = true
            return
        }
        self.appD.isPlayerPlaying = self.playerViewController.playerView.isPlaying
        if self.isPlaying {
            self.playerViewController.playerView.isHidden = false
            if self.appD.targetName == "Sigma" {
                self.stopCurrentPlayer()
                self.appD.playerBrightness = UIScreen.main.brightness
            } else {
                if self.appD.isExpPictureInPicture {
                    self.updatePIPData()
                } else {
                    self.stopVideoPlayer()
                }
            }
        }
        self.playerViewController.playerView.isHidden = true
        self.isPlaying = false
    }
    
    //MARK: - Table View Setup
    func setUpTableView(){
        self.setBackgroundColor()
        self.tableview.delegate = self
        self.tableview.dataSource = self
        self.tableview.tableFooterView = UIView()
        self.tableview.backgroundColor = UIColor.clear
        self.tableview.separatorStyle = .none
        if #available(iOS 15.0, *) {
            self.tableview.sectionHeaderTopPadding = 0
        }
        
        //Content Info Table View Cell
        self.tableview.register(UINib(nibName: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL)
        
        //Season Details Table View Cell
        self.tableview.register(UINib(nibName: StoryboardRaiden.RAIDEN_SEASON_LIST_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_SEASON_LIST_TV_CELL)
        
        //Related Table View Cell
        self.tableview.register(UINib(nibName: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL)
        self.tableview.register(ChatOverlayCell.self, forCellReuseIdentifier: ChatOverlayCell.identifier)
    }
    
    //MARK: - Setup Player View and Header Section
    func setupPlayerView(){
        self.playerMainContainerView.backgroundColor = UIColor.clear
        self.showHeaderPoster()
        self.contentOverlay.tintColor = UIColor.appbackgroundColor()
        self.contentOverlay.isHidden = false
        self.headerPlayPauseButton.backgroundColor = UIColor.buttonColor().withAlphaComponent(0.6)
        self.headerPlayPauseButton.layer.cornerRadius = self.headerPlayPauseButton.frame.height / 2
        self.headerPlayPauseButton.layer.masksToBounds = true
        self.headerPlayPauseButton.setImage(UIImage(named: "raidenPlayVector"), for: .normal)
        self.setupPlaypauseButton()
        self.headerPlayPauseButton.tintColor = UIColor.appbackgroundColor()
        self.headerPlayPauseButton.addTarget(self, action: #selector(headerPlayPauseTapped), for: .touchUpInside)
        self.embedMuviPlayer(self.playerMainContainerView)
    }
    
    //MARK: - Setup the Play Pause Button
    func setupPlaypauseButton(){
        if let data = self.episodeContentList?.childContent  {
            if data.count > 0 && showPlayButton {
                self.headerPlayPauseButton.isHidden = false
            } else {
                self.headerPlayPauseButton.isHidden = true
            }
        } else {
            self.headerPlayPauseButton.isHidden = true
        }
    }
    
    //MARK: - Show Poster and Banner
    func showHeaderPoster(){
        if self.poster != "" {
            self.contentPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                self.contentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            })
        } else {
            self.contentPoster.image =  UIImage(named: "no_image")
        }
        self.contentPoster.contentMode = .scaleAspectFill
    }
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ mainPlayerView: UIView ) {
        playerViewController.didMove(toParent: self)
        mainPlayerView.addSubview(playerViewController.playerView)
        self.addChild(self.playerViewController)
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || self.isPlaying ? false : true
        playerViewController.playerView.frame = mainPlayerView.bounds
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.contentName, isHidde: !isFullScreen)
    }
    
    //MARK: - Stop The Current Player ( Audio or Video )
    func stopCurrentPlayer(){
        RaidenPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        playerViewController.isComingFromPIP = false
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                playerViewController.maximize_Player = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
    //MARK: - On Click Starts Here
    @objc func headerPlayPauseTapped(){
        goView(isAutoPlay: false)
    }

    private func goView(isAutoPlay: Bool = false) {
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
        }
        
        if Reachability.isConnectedToNetwork() == true {
            if !(self.appD.pictureInPictureController.delegate is RaidenPlayerViewController){
                if self.appD.isExpPictureInPicture {
                    playerViewController.setupPictureInPicture()
                } else {
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController = nil
                    }
                }
            }
            self.stopCurrentPlayer()
            self.appD.currentPlayingPlaylist = self.permalink ?? ""
            AudioPlayerManager.shared.pause()
            ContentSupport.shared.closeAudioPlayer()
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            if episodeContentList?.childContent?.count ?? 0 > 0 {
                for i in 0...episodeContentList!.childContent!.count-1 {
                    if episodeContentList?.childContent?[i].contentUuid == self.selectedChildData?.contentUuid {
                        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: i, isPlayList: 1)
                    }
                }
            }
            playerViewController.pausePlayerInBackgrd = false
            self.showPlayButton = false
            self.multipartViewModel.playEndLevelChild(
                content: self.selectedChildData ?? ContentList(),
                isAutoPlay: isAutoPlay
            )
            self.muvi_uniq_id = self.selectedChildData?.contentUuid ?? ""
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
            self.tableview.isScrollEnabled = false
            self.tableview.isUserInteractionEnabled = false
            ProgressIndicator.shared.hide()
        }
    }
    
    //MARK: - Setup Navigation Bar Menu
    func setUpNavigationBarMenu() {
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        self.navigationItem.leftBarButtonItem = backButton
        self.navigationItem.removeBarButtonGlass()
    }
    
    //MARK: - Update the PIP
    func updatePIPData(){
        if #available(iOS 14.0, *){
            playerViewController.shouldPIPStop = false
            self.appD.pictureInPictureController.startPictureInPicture()
            self.appD.playerBrightness = UIScreen.main.brightness
        }
        self.appD.comingFromVideoPlaylistDetails = true
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromDownloads = false
        self.appD.comingFromEpgDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromSingleAODAddon = false
        self.appD.comingFromMultiAODAddon = false
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromMultiDOCAddon = false

        
        self.appD.permalink = self.permalink ?? ""
        self.appD.name = self.contentName
        self.appD.structureUuid = self.structureUuid ?? ""
        self.appD.rootParentUuid = self.rootParentUuid
        self.appD.path = self.path
    }
    
    func stopVideoPlayer(){
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        self.playerViewController.isComingFromPIP = false
        self.appD.currentVideoPlayingId = ""
        self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
        self.appD.playerBrightness = UIScreen.main.brightness
        self.playerViewController.playerView.removeSubtitles()
    }
    
    //MARK: - Back Action
    @objc func backAction(){
        //Close the Poll If Open First
        if self.playerViewController.isPollShowing == true {
            self.hidePollView()
            return
        }
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        playerViewController.pausePlayerInBackgrd = true
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - Override the Status Bar
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }
    
    //MARK: - Change Status Bar Style
    func changeStatusBarStyle(){
        switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    func showAirPlayAlert() {
        self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE))
    }
    
    //MARK: - Initail Setup for the ViewController
    private func initialSetup(){
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        //self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.multipartViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
        UserDefaults.standard.set(true, forKey: "isSerialNumber")
        if Storage.fileExists("episodeDetails\(permalink ?? "")\(self.series_number ?? "")\(String(self.offset) )\(self.langChoose ?? "").json", in: .caches) {
            self.offset = UserDefaults.standard.integer(forKey: "episodeDetails\(permalink ?? "")\(self.appD.lang )")
        }
        //Shimmer
        shimmer = RaidenMultipartVideoShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)
        self.multipartViewModel.contentType = 1
        
        self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "", isResumeCalled: self.isResumeCalled) { succeeded in
            if succeeded {
                self.isResumeCalled = true
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }
        }
        
        //Add Observer For The Default
        NotificationCenter.default.addObserver(self, selector: #selector(self.nowPlayingVideoDetails(_:)), name: NSNotification.Name(rawValue: "nowPlayingDetails"), object: nil)
    }
    
    
    @objc func nowPlayingVideoDetails(_ no:NSNotification) {
        if let data = no.userInfo as? [String: Bool]{
            let check = data["data"] ?? false
            if check {
                self.currentVideoContentUuid = ""
                self.appD.currentVideoContentUuid = ""
            }
        }
    }
    
    
    //MARK: - Setup Call Backs
    private func setUpCallBack(){
        //Hide Table View
        multipartViewModel.hideTableView = { success in
            if success {
                self.tableview.isHidden = true
            }
        }
        
        //Set Playlist Data
        self.multipartViewModel.setPlayListParentContent = { data in
            self.episodeContentList = ParentContentList(childContent: data)
            self.multipartViewModel.allTypesAudioChildList = self.episodeContentList?.childContent ?? [ContentList]()
            self.multipartViewModel.episodeContentList = self.episodeContentList
            if data.count > 0 {
                self.selectedChildData = data.first(where: {
                    $0.contentUuid == self.currentVideoContentUuid
                }) ?? data.first
                self.muvi_uniq_id = self.selectedChildData?.contentUuid ?? ""
            }
        }
        
        //Set Playlist Details
        self.multipartViewModel.setPlayListDetails = { data in
            if data.count > 0 {
                self.isParent = true
                self.contentDesc = data[0].contentDesc ?? ""
                self.poster = data[0].banners?.mobileApps?[0].fileUrl ?? ""
                self.contentName = data[0].contentName ?? ""
                self.adminPlaylistData = data[0]
            }
        }
        
        //Show Hide Shimmer
        multipartViewModel.showHideShimmerEffect = { success in
            if success {
                self.shimmer.startShimmeringEffect()
            } else {
                self.shimmer.stopShimmeringEffect()
            }
        }
        
        self.multipartViewModel.setResumeDetails = { success in
            self.hasResumed = success
            self.showPlayButton = !success
            self.setupPlaypauseButton()
            DispatchQueue.main.async {
                self.tableview.reloadData()
            }
        }
        
        //SHOW NO DATA ALERT
        multipartViewModel.showNoDataAlert = { success, message in
            if !success {
                self.playerMainContainerView.isHidden = true
                self.tableview.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message, isPushed: true)
            }
        }
        
        //SHOW INVALID ALERT
        multipartViewModel.showInvalidContentAlert = { success in
            if success {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
            }
        }
        
        
        //Go To PLayer
        multipartViewModel.gotoPlayerViewController = { success, data, code in
            if success {
                if data.videoUrl != ""{
                    self.isPlaying = true
                    self.isPaymentShow = false
                    self.currentVideoContentUuid = self.muvi_uniq_id
                    self.appD.currentVideoContentUuid = self.muvi_uniq_id
                    self.updateChatAvailability(for: self.selectedChildData?.contentUuid ?? self.muvi_uniq_id)
                    self.playerViewController.playerView.isHidden = false
                    self.playerViewController.muviPlayerData = data
                    self.playerViewController.contentName = self.contentName
                    self.playerViewController.code = code
                    self.playerViewController.playerState = .play
                    self.playerViewController.muviPlayerData?.contentParentUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.muviPlayerData?.rootParentUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.isPlaylist = 1
                    self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.isTrailer = false
                    self.playerViewController.isVideoAddon = false
                    self.playerViewController.initialPlayerSetup(
                        isAutoplay: self.multipartViewModel.isAutoPlay,
                        isPlaylist: true
                    )
                    self.playerViewController.playerState = .play
                    self.playerViewController.playerView.play()
                    self.tableview.reloadData()
                } else{
                }
            }
        }
        
        //Video Player
        multipartViewModel.playerViewControllerForVideo = { data in
            if data.videoUrl != ""{
                self.isPlaying = true
                self.isPaymentShow = false
                self.currentVideoContentUuid = self.muvi_uniq_id
                self.appD.currentVideoContentUuid = self.muvi_uniq_id
                self.updateChatAvailability(for: self.selectedChildData?.contentUuid ?? self.muvi_uniq_id)
                self.hidePlayButton = true
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = self.contentName
                self.playerViewController.playerState = .play
                self.playerViewController.isTrailer = false
                self.playerViewController.isVideoAddon = false
                self.playerViewController.muviPlayerData?.contentParentUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.muviPlayerData?.rootParentUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.isPlaylist = 1
                self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                
                //Custom Data for Media Log
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = data.childContentName ?? ""
                self.playerViewController.customData.contentCreatedBy = data.contentCreatedBy ?? ""
                self.playerViewController.customData.userType = data.userType ?? ""
                
                //Polls Check
                print("Categories UUID Found:::: \(self.categoriesArray)")
                print("Content UUID::: \(data.contentUniqID ?? "")")
                self.hidePollView()
                self.pollsViewModel.newPollData.removeAll()
                self.playerViewController.isPollShowing = false
                if self.categoriesArray.count > 0 {
                    self.pollsViewModel.category = self.categoriesArray
                    self.pollsViewModel.contentUuid = data.contentUniqID ?? ""
                } else {
                    self.pollsViewModel.category = [String]()
                }
                
                self.playerViewController.initialPlayerSetup(
                    isAutoplay: self.multipartViewModel.isAutoPlay,
                    isPlaylist: true
                )
                self.playerViewController.playerState = .play
                self.playerViewController.playerView.play()
                self.tableview.reloadData()
            }
            else{
            }
        }
        
        //Show Alert Utility
        multipartViewModel.showAlertUtility = { msg in
            self.alertUtility.showAlertDefault(vc: self, message: msg)
        }
        
        
        //Show Alert
        multipartViewModel.showAlert = { alert in
            self.present(alert, animated: false, completion: nil)
        }
        
        
        //go To LoginPage
        multipartViewModel.goToLoginPage = { success in
            if success {
                self.gotoLoginPage()
            }
        }
        
        //send To Payment View Controller
        multipartViewModel.sendToPaymentViewController = { data, bulkdownload in
            self.goToPaymentVc(data: data)
        }
        
        //show Payment Alert Action
        multipartViewModel.showPaymentAlertAction = { alert in
            // If next content is not monetized and air play is connected, replace current player item to nil to avoid video playback
            if self.appD.airplayConnected {
                self.isPaymentShow = true
                self.playbackDidEnd()
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            }
            self.present(alert, animated: true, completion: nil)
        }
        
        //Reload Table View
        multipartViewModel.reloadTableView = { success in
            self.tableview.reloadData()
        }
        
        //Show Audio Mini View Call Back
        multipartViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioad in
            if success {
                //Push Notification
                self.appD.homeAodData = audiodata ?? nil
                
                if self.isPlaying{
                    self.playbackDidEnd()
                }
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = false
                viewcontroller.posterUrl = self.multipartViewModel.endLevelChildPoster
                viewcontroller.name = self.multipartViewModel.endLevelChildName
                viewcontroller.rootParentUuid = self.multipartViewModel.playlistUuid//audiodata?.rootParentUuid
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = self.multipartViewModel.endLevelChildName
                viewcontroller.customData.contentCreatedBy = audiodata?.contentCreatedBy ?? ""
                viewcontroller.customData.userType = audiodata?.userType ?? ""
                
                //MARK: Repeat & shuffle
                Audio.shared.nextShuffleSet.removeAll()
                Audio.shared.shuffleLoop.removeAll()
                
                self.appD.mediaCustomData = viewcontroller.customData
                
                let def = UserDefaults.standard
                def.setValue("Yes", forKey: "showMini")
                def.synchronize()
                guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                    return
                }
                viewcontroller.tabBarControllerRef = tabBarController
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
                        viewcontroller.didMove(toParent: self)
                    }
                } else {
                    tabBarController.audioStickyPlayer.isHidden = false
                    tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                    viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                        viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                        viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                        viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                    ])
                    viewcontroller.didMove(toParent: self)
                }
            }
        }
        
        //Show Progress Indicator
        multipartViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        //Show Toast Messages
        multipartViewModel.showToastMessage = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        //Show Internet View
        multipartViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = false
                }
                self.tableview.isScrollEnabled = false
                self.tableview.isUserInteractionEnabled = false
                ProgressIndicator.shared.hide()
            }
        }
        
        multipartViewModel.chromecastResponse = { success in
            self.googleCastButton.isHidden = true
        }
        
        Chromecast.shared.response = { sessionend in
            self.setChromeCast()
        }
        
        multipartViewModel.reloadSelectedCell = { contentUuid in
            self.currentVideoContentUuid = contentUuid
            self.appD.currentVideoContentUuid = contentUuid
            self.tableview.reloadData()
        }
        
        multipartViewModel.updateDownloadUI = { contentUuid, success in
            if success {
                for case let tableCell as RaidenSeasonTableViewCell in self.tableview.visibleCells {
                    guard let collectionView = tableCell.episodeCollectionView else { continue }
                    
                    for case let episodeCell as RaidenEpisodeListCollectionViewCell in collectionView.visibleCells {
                        if episodeCell.childContentDetails?.contentUuid == contentUuid {
                            episodeCell.downloadButton.status = .intermediate
                            
                            // Optional: force layout refresh
                            episodeCell.downloadButton.setNeedsLayout()
                            episodeCell.downloadButton.layoutIfNeeded()
                            return
                        }
                    }
                    
                    // 🔁 If not visible, reload the item to force update
                    if let index = tableCell.ParentContentList?.childContent?.firstIndex(where: { $0.contentUuid == contentUuid }) {
                        let indexPath = IndexPath(item: index, section: 0)
                        collectionView.reloadItems(at: [indexPath])
                    }
                }
            }
        }
    }
    
    //MARK: - Go to Login
    func gotoLoginPage(){
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
        let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    
    //MARK: - Go to Payment VC
    func goToPaymentVc(data: String){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.page = data
        paymentVc.isMultipartContent = true
        
        if multipartViewModel.contentLevel == 2 {
            self.appD.selectedContentUUID = multipartViewModel.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.contentParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
        }
        else if multipartViewModel.contentLevel == 1 {
            self.appD.selectedContentUUID = multipartViewModel.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
        } else if multipartViewModel.contentLevel == 0 {
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
            self.appD.selectedContentUUID = multipartViewModel.selectedContentUuid
        }
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    
    //MARK: - Player Finished End Play
    func playbackDidEnd() {
        
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        
        self.isPlaying = false
        self.playerViewController.isComingFromPIP = false
        self.playerViewController.playerView.isHidden = true
        self.hidePollView()
        self.hidePlayButton = false
        self.currentVideoContentUuid = ""
        self.appD.currentVideoContentUuid = ""
        self.showPlayButton = !hasResumed
        self.setupPlaypauseButton()
        if isFullScreen{
            isFullScreen = false
            playerViewController.updatePollButtonConstraints(isFullView: false)
            playerViewController.updateFastForwardButtonConstraints(isFullView: false)
            fullScreenClosedSetup()
        }
        self.tableview.reloadData()
        
        if let data = self.episodeContentList?.childContent {
            if self.appD.airplayConnected == true  && (data.count - 1) == self.selectedIndex {
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
        }
        
        if self.appD.airplayConnected == true {
            self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
    }
    
    //MARK: - Player Full Screen Close
    func fullScreenClosedSetup(){
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.updatePlayerContainerView()
        self.tableview.reloadData()
        self.updatePollViewConstratints(isLandscape: false)
        self.updateChatViewConstraints(isLandscape: false)
    }
    
    //MARK: - Player Full Screen Set
    func fullScreenStartSetup(){
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        self.appD.restrictRotation = .landscape
        self.view.backgroundColor = UIColor.appbackgroundColor()
        UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.updatePlayerContainerView()
        self.tableview.reloadData()
        self.updatePollViewConstratints(isLandscape: true)
        self.updateChatViewConstraints(isLandscape: true)
    }
    
    func updatePlayerContainerView(){
        updatePlayerContainerConstraints()
        resizePlayer()
    }
    
    private func updatePlayerContainerConstraints() {
        if playerContainerOriginalConstraints.isEmpty {
            playerContainerOriginalConstraints = view.constraints.filter {
                ($0.firstItem as? UIView) === playerMainContainerView ||
                ($0.secondItem as? UIView) === playerMainContainerView
            } + playerMainContainerView.constraints.filter {
                let firstView = $0.firstItem as? UIView
                let secondView = $0.secondItem as? UIView
                return firstView === playerMainContainerView && (secondView == nil || secondView === playerMainContainerView)
            }
        }
        
        
        if isFullScreen {
            NSLayoutConstraint.deactivate(playerContainerOriginalConstraints)
            
            if playerContainerFullscreenConstraints.isEmpty {
                playerMainContainerView.translatesAutoresizingMaskIntoConstraints = false
                playerContainerFullscreenConstraints = [
                    playerMainContainerView.topAnchor.constraint(equalTo: view.topAnchor),
                    playerMainContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                    playerMainContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                    playerMainContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
                ]
            }
            
            NSLayoutConstraint.activate(playerContainerFullscreenConstraints)
            view.bringSubviewToFront(playerMainContainerView)
            view.bringSubviewToFront(chatInnerView)
        } else {
            NSLayoutConstraint.deactivate(playerContainerFullscreenConstraints)
            NSLayoutConstraint.activate(playerContainerOriginalConstraints)
        }
        
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }
}

extension RaidenVideoPlaylistViewController : UITableViewDelegate, UITableViewDataSource {
    private var shouldShowInlineChat: Bool {
        return selectedChildData?.videoDetails?.isLiveFeed == true && isChatEnabled
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return shouldShowInlineChat ? 2 : 1
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            if indexPath.row == 1 {
                return configureChatCell(tableView, cellForRowAt: indexPath)
            }
            return configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
        }
        else if indexPath.section == 1 {
            return configSeasonTableCell(tableView, cellForRowAt: indexPath)
        }
        else if indexPath.section == 2 {
            return configRelatedContentCell(tableView, cellForRowAt: indexPath)
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerButton = UIButton()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        headerView.addSubview(headerButton)
        headerView.addSubview(headerLabel)
        headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 6, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 6, leftConstant: 8, bottomConstant: 6, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        if UIDevice.current.userInterfaceIdiom == .pad{
            headerLabel.font = UIFont.lblHeader().withSize(20)
        }else{
            headerLabel.font = UIFont.lblHeader().withSize(14)
        }
        headerButton.accessibilityLabel = self.permalink
        headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
        headerButton.clipsToBounds = true
        headerButton.backgroundColor = UIColor.clear
        headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 16, bottom: 5, right: 4)
        //View All Button Icon Image
        let viewAllOriginalImg = UIImage(named: "Icon_viewall")
        let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
        headerButton.setImage(viewAllTintedImage , for: .normal)
        headerButton.tintColor = UIColor.textColor()
        headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        headerButton.imageView?.contentMode = .scaleAspectFill
        if section == 1 {
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS)
            if let totalCount = self.episodeContentList?.childContent?.count {
                if totalCount > 5 {
                    headerButton.isHidden = false
                } else {
                    headerButton.isHidden = true
                }
            }
            headerButton.addTarget(self, action: #selector(secHeaderButtonTappedForVideos(sender:)), for: .touchUpInside)
        } else if section == 2 {
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            if self.multipartViewModel.relatedcontent_total_count > self.multipartViewModel.relatedcontent_array_Vod.count {
                headerButton.isHidden = false
            } else {
                headerButton.isHidden = true
            }
            headerButton.addTarget(self, action: #selector(secHeaderButtonTappedForRelated(sender:)), for: .touchUpInside)
        }
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 1 && self.episodeContentList?.childContent?.count ?? 0 > 0) || (section == 2 && self.multipartViewModel.relatedcontent_array_Vod.count > 0) {
            return 44.0
        } else {
            return CGFloat.leastNormalMagnitude
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return UITableView.automaticDimension
        } else if indexPath.section == 1 {
            if let data = self.episodeContentList?.childContent {
                if data.count > 0 {
                    if let imageUrl = self.episodeContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl, imageUrl != "" {
                        if let cellSize = CellSize.shared.cellSizeEpisodeVideo {
                            let height : CGFloat = cellSize.height
                            return height + 60
                        } else {
                            let cellSize = MuviTemplate.shared.activeTemplate == .Raiden
                            ? CellSize.shared.getLandscapeCellSize()
                            : CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.episodeContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? "")
                            let height : CGFloat = cellSize.height
                            return height + 60
                        }
                    } else {
                        let cellSize = CellSize.shared.getLandscapeCellSize()
                        let height : CGFloat = cellSize.height
                        return height + 60
                    }
                }
            } else {
                return CGFloat.leastNormalMagnitude
            }
        } else if indexPath.section == 2 {
            if self.multipartViewModel.relatedcontent_array_Vod.count == 0 {
                return 0
            } else {
                if self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
                    let cellSize = CellSize.shared.getLandscapeCellSize()
                    let height : CGFloat = cellSize.height
                    return height + 15
                } else {
                    if let cellSize = CellSize.shared.cellSizeRelatedContent{
                        let height : CGFloat = cellSize.height
                        return height + 15
                    }else{
                        let cellSize = MuviTemplate.shared.activeTemplate == .Raiden
                        ? CellSize.shared.getLandscapeCellSize()
                        : CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
                        let height : CGFloat = cellSize.height
                        return height + 15
                    }
                }
            }
        }
        return CGFloat.leastNormalMagnitude
    }
    
    
    //MARK: - Config Deatils Page
    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenDetailsPageInfoTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, for: indexPath) as! RaidenDetailsPageInfoTableViewCell
        if UIDevice.current.userInterfaceIdiom == .pad {
            cell.contentName.font = UIFont.lblBold().withSize(20)
        }
        cell.contentName.text = self.contentName
        cell.contentDesc.text = self.contentDesc
        cell.contentDuration.text = ContentSupport.shared.convertTimeDuration(self.videoDurations)
        cell.downloadBtn.isHidden = true
        cell.plusBtn.isHidden = true
        cell.favBtn.isHidden = true
        if cell.contentDesc.text == "" {
            cell.contentDescView.isHidden = true
            cell.contentDescBottomConstraint.constant = 0.0
        } else {
            cell.contentDescView.isHidden = false
            cell.contentDescBottomConstraint.constant = 25.0
        }
        // Share
        cell.shareBtn.isHidden = false
        cell.shareBtn.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
        
        cell.watchTrailerBtn.isHidden = true
        cell.watchTrailerView.isHidden = true
        cell.maturityRatingBTN.isHidden = true
        
        if cell.favBtn.isHidden, cell.plusBtn.isHidden, cell.shareBtn.isHidden, cell.downloadBtn.isHidden , cell.watchTrailerBtn.isHidden {
            cell.mainButtonStackView.isHidden = true
        }
        
        //Start Over
        cell.stackStartOver.isHidden = false
        if hasResumed {
            cell.stackStartOver.isHidden = false
        } else {
            cell.stackStartOver.isHidden = true
        }
        
        if playerViewController.playerView.isHidden == false {
            cell.stackStartOver.isHidden = true
        }
        
        cell.btnResume.addTarget(self, action: #selector(self.resumeCallBack(_:)), for: .touchUpInside)
        cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack(_:)), for: .touchUpInside)
        
        return cell
    }
    //MARK: - Season Table Cell
    func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenSeasonTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_SEASON_LIST_TV_CELL, for: indexPath) as! RaidenSeasonTableViewCell
        cell.collectionViewTopConstraint.constant = 0
        cell.setNeedsLayout()
        cell.ParentContentList = self.episodeContentList
        cell.episodeDelegate = self
        cell.playlistID = self.permalink ?? ""
        cell.currentPlayingVideoUuid = self.currentVideoContentUuid ?? ""
        cell.fromVodPlaylist = true
        cell.downloadDelegate = self
        cell.tableIndexPath = indexPath
        
        return cell
    }
    
    //MARK: - Realated Content
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenRelatedContentTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, for: indexPath) as! RaidenRelatedContentTableViewCell
        cell.relatedContentDelegate = self
        cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
        return cell
    }
}

extension RaidenVideoPlaylistViewController: PlayerDelegate , RelatedContentDelegate , PhoenixMultiPartContentDelegate, PhoenixEpisodeViewAllDelegate {
    func goToMultipartDetailsPage(indexValue: Int) {
        self.isParent = false
        self.appD.currentPlayingPlaylist =  self.permalink ?? ""
        if self.hasResumed {
            self.hasResumed = false
        }
        self.episodeName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        self.currentVideoName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        selectedIndex = indexValue
        selectedChildData = self.episodeContentList?.childContent?[indexValue]
        self.multipartViewModel.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
        isLoadedFirst = true
        self.selectedCellIndex = indexValue
        self.selectedChildData = self.episodeContentList?.childContent?[indexValue]
        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: selectedIndex, isPlayList: 1)
        self.muvi_uniq_id = self.episodeContentList?.childContent?[indexValue].contentUuid ?? ""
        self.currentVideoContentUuid = ""
        self.appD.currentVideoContentUuid = ""
        self.goView()
        self.tableview.reloadData()
    }
    
    @objc func secHeaderButtonTappedForVideos(sender: UIButton){
        
        //      if self.appD.airplayConnected == true {
        //          self.showAirPlayAlert()
        //          return
        //      }
        
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: nil)
        let viewController : RaidenEpisodeViewAllViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_EPISODE_VIEWALL_VC) as! RaidenEpisodeViewAllViewController
        viewController.episodeContentList = self.episodeContentList
        if let data = self.episodeContentList?.childContent {
            viewController.dataAarray.append(contentsOf: data)
        }
        self.isEpisodeViewAll = true
        viewController.playlistId = self.permalink ?? ""
        viewController.isPlayListVc = 1
        viewController.currentVideoContentUuid = self.currentVideoContentUuid ?? ""
        viewController.adminPlaylistData = self.adminPlaylistData
        viewController.episodeViewAllDelegate = self
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    @objc func secHeaderButtonTappedForRelated(sender: UIButton){
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_HOME, bundle: nil)
            let contentListingVC = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIEWALL_VC) as! RaidenViewAllViewController
            contentListingVC.permalink = sender.accessibilityLabel
            contentListingVC.call = "2"
            contentListingVC.titleName = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            contentListingVC.modalPresentationStyle = .fullScreen
            self.navigationController?.pushViewController(contentListingVC, animated: true)
        }
    }
    
    //Go to View All Episode Page or View all Playlist Contents
    func goToViewAllEpisodePage(episodeContentList: Muvi6APISDK.ParentContentList) {
        //      if self.appD.airplayConnected == true {
        //          self.showAirPlayAlert()
        //          return
        //      }
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixEpisodeViewAllViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EPISODE_VIEWALL_VIEWCONTROLLER) as! PhoenixEpisodeViewAllViewController
        viewController.episodeContentList = episodeContentList
        if let data = episodeContentList.childContent {
            viewController.dataAarray.append(contentsOf: data)
        }
        self.isEpisodeViewAll = true
        viewController.isPlayListVc = 1
        viewController.currentVideoContentUuid = self.currentVideoContentUuid ?? ""
        viewController.episodeViewAllDelegate = self
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    //Child Click Action
    func childClickAction(indexValue: Int, isAutoPlay: Bool = false) {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if hasResumed {
            self.hasResumed = false
        }
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
        }
        self.isParent = false
        multipartViewModel.contentUuid = ""
        self.appD.currentPlayingPlaylist =  self.permalink ?? ""
        self.currentVideoName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.playerViewController.playerView.player.pause()
        }
        self.playerViewController.playerView.player.pause()
        playerViewController.isComingFromPIP = false
        selectedIndex = indexValue
        selectedChildData = self.episodeContentList?.childContent?[indexValue]
        
        self.muvi_uniq_id = self.episodeContentList?.childContent?[indexValue].contentUuid ?? ""
        self.multipartViewModel.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
        self.seasonHeaderName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        isLoadedFirst = true
        isChatEnabled = false
        self.multipartViewModel.seasonName = self.seasonButtonTitle
        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: selectedIndex, isPlayList: 1)
        self.goView(isAutoPlay: isAutoPlay)
        self.tableview.reloadData()
    }
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        if self.appD.topViewController() != destination{
            // Stop before disappearing so this navigation cannot hand playback to PiP.
            self.playerViewController.stopPlaybackForContentNavigation()
            self.stopVideoPlayer()
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
    
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        self.multipartViewModel.playEndLevelChild(content: content)
    }
    
    func fullscreenButtonTapped(isFullScreen: Bool, isVideoVertical: Bool, item: MuviPlayer.MuviPlayerItem?) {
        self.isFullScreen = isFullScreen
        if isFullScreen {
            UIView.animate(withDuration:0.2, animations: {
                self.fullScreenStartSetup()
            })
        }
        else {
            UIView.animate(withDuration:0.2, animations: {
                self.fullScreenClosedSetup()
            })
        }
    }
    
    func backButtonTabbed() {
        self.isFullScreen = false
        self.fullScreenClosedSetup()
    }
    
    func previoutButtonTapped(media: MediaQueueModel) {
        if let foundIndex = self.episodeContentList?.childContent?.firstIndex(where: { $0.contentUuid == media.content_uniq_id }) {
            guard media.isPurchased else {
                self.playerViewController.playerView.player.pause()
                self.view.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            self.childClickAction(indexValue: foundIndex, isAutoPlay: true)
        }
    }
    
    func airPlayConnected(status: Bool) {
        //Hide Cast Button if the Airplay is Connected
        if status == true || self.isPlaying == true {
            self.googleCastButton.isHidden = true
            return
        } else {
            self.setCastBtn()
        }
    }
    
    //Polls
    func pollsButtonTapped(status: Bool) {
        if status == true {
            self.showPollView()
        }
    }
    
    func airPlayConnectionChanged(status: Bool) {
        if status == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
    
    
    func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool) {
        if let foundIndex = self.episodeContentList?.childContent?.firstIndex(where: { $0.contentUuid == media.content_uniq_id }) {
            guard media.isPurchased else {
                self.view.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                if isAutoplay {
                    self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: media.isPurchased, isPlaylist: true, playPreRollAd: media.isPurchased)
                }
                self.playerViewController.playerView.player.pause()
                return
            }
            self.childClickAction(indexValue: foundIndex, isAutoPlay: isAutoplay)
        }
        if (self.episodeContentList?.childContent?.count ?? 0)-1 == self.selectedIndex && appD.airplayConnected{
            self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            self.playbackDidEnd()
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
}

//MARK: - Chromecast
extension RaidenVideoPlaylistViewController {
    func setChromeCast() {
        if self.appD.pictureInPictureController != nil {
            // Hide cast button if video is playing and cast not connected
            if self.appD.isPipActive && GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                return
            }
        }
        
        self.setCastBtn()
    }
    
    func setCastBtn() {
        
        //Hide Cast Button if the Airplay is Connected
        if self.appD.airplayConnected == true {
            self.googleCastButton.isHidden = true
            return
        } else {
            self.googleCastButton.isHidden = false
        }
        
        
        // Set chromecast session
        self.googleCastButton = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
        self.googleCastButton.tintColor = UIColor.textColor()
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: self.googleCastButton)
        self.navigationItem.removeBarButtonGlass()
        Chromecast.shared.setCastSession(vc: self)
    }
    
    @objc func updateCastButton(_ notification : Notification) {
        self.setCastBtn()
    }
    
    @objc func castMediaLoaded(_ notification : Notification) {
        ProgressIndicator.shared.hide()
    }
    
    @objc func failedCastingMedia(_ notification : Notification) {
        ProgressIndicator.shared.hide()
        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.FAILED_TO_LOAD_MEDIA), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
    
    @objc func updateNowPlayingStatus(_ notification : Notification) {
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        self.isPlaying = false
        self.playerViewController.isComingFromPIP = false
        self.playerViewController.playerView.isHidden = true
        self.hidePlayButton = false
        self.currentVideoContentUuid = ""
        
        if isFullScreen{
            isFullScreen = false
            fullScreenClosedSetup()
        }
        
        self.appD.currentVideoContentUuid = ""
        self.tableview.reloadData()
    }
}


extension RaidenVideoPlaylistViewController : PollViewDelegate {
    func closePollView(isAllPollSubmitted: Bool) {
        self.hidePollView()
        if isAllPollSubmitted {
            self.playerViewController.pollButton.isHidden = true
        } else {
            self.playerViewController.pollButton.isHidden = false
        }
    }
    
    //MARK: - Set the Poll View
    func setUpPollView(){
        pollInnerView = PollView(frame: self.view.bounds)
        pollInnerView.delegate = self
        pollInnerView.isFullScreen = self.isFullScreen
        self.view.addSubview(pollInnerView)
        self.pollInnerView.isHidden = true
        
        //
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        
        // Get the height of the navigation bar
        let navigationBarHeight: CGFloat
        if let navigationController = self.navigationController {
            navigationBarHeight = navigationController.navigationBar.frame.height
        } else {
            navigationBarHeight = 44.0
        }
        
        // Calculate the combined height of the status bar and the navigation bar
        let totalTopHeight = statusBarHeight + navigationBarHeight
        
        // Calculate the desired height
        let screenHeight = UIScreen.main.bounds.height
        let desiredHeight: CGFloat = (UIScreen.main.bounds.size.width * 9 / 16) + totalTopHeight
        self.potratitPollScreenHeight = screenHeight - desiredHeight
        
        self.landScapePollScreenWidth = UIScreen.main.bounds.width
        
        //Set initial constraints
        updatePollViewConstratints(isLandscape: UIDevice.current.orientation.isLandscape)
    }
    
    //MARK: - Update the Constratint
    func updatePollViewConstratints(isLandscape: Bool){
        self.pollInnerView.layoutMargins = .zero
        self.pollInnerView.deactivateAllConstraints()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        self.pollInnerView.updateConstraints()
        
        // Disable autoresizing mask constraints
        self.pollInnerView.translatesAutoresizingMaskIntoConstraints = false
        
        if isLandscape {
            // Set constraints for landscape mode
            NSLayoutConstraint.activate([
                self.pollInnerView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
                self.pollInnerView.topAnchor.constraint(equalTo: self.view.topAnchor),
                self.pollInnerView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
                self.pollInnerView.widthAnchor.constraint(equalToConstant: self.landScapePollScreenWidth)
            ])
            self.pollInnerView.updateConstraintsBottomSheet(isFullScreen: true)
        } else {
            // Set constraints for portrait mode
            NSLayoutConstraint.activate([
                self.pollInnerView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                self.pollInnerView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
                self.pollInnerView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
                self.pollInnerView.heightAnchor.constraint(equalToConstant: self.potratitPollScreenHeight)
            ])
            self.pollInnerView.updateConstraintsBottomSheet(isFullScreen: false)
        }
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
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
        self.playerViewController.isPollShowing = true
        pollInnerView.selectedPollsQuestionIndex = 0
        pollInnerView.attemptedQuestions = 1
        pollInnerView.loadPollData()
        pollInnerView.updatePollViewText()
        pollInnerView.pollTableView.reloadData()
    }
    
    
    func hidePollView(){
        if self.pollInnerView != nil {
            UIView.animate(withDuration: 0.3, animations: {
                self.pollInnerView.alpha = 0
            }) { _ in
                self.pollInnerView.isHidden = true
                self.playerViewController.isPollShowing = false
                // Remove items where isResultUpdated is true
                self.pollsViewModel.newPollData.removeAll { $0.isResultUpdated == true }
                
                //Hide Poll CTA
                if self.pollsViewModel.newPollData.count > 0 {
                    self.playerViewController.pollButton.isHidden = false
                } else {
                    self.playerViewController.pollButton.isHidden = true
                }
                DispatchQueue.main.async {
                    self.pollInnerView.pollTableView.reloadData()
                }
            }
        }
    }
}


extension  RaidenVideoPlaylistViewController {
    private func updateCategoriesArray() {
        print("Sub Categories::: \(self.selectedChildData?.contentSubCategoryUuid)")
        print("Categories::: \(self.selectedChildData?.contentCategoryUuid)")
        var combinedCategories: [String] = []
        
        if let categories = self.selectedChildData?.categories {
            combinedCategories = categories.compactMap { $0.categoryUuid }
            print("Categories Array::: \(combinedCategories)")
        }
        self.categoriesArray = combinedCategories
        
        print("Combined Categories Array::: \(self.categoriesArray)")
    }
}

extension RaidenVideoPlaylistViewController {
    @objc func resumeCallBack(_ sender: UIButton){
        self.hideStartOverStack()
        self.getResumeContentDetails()
    }
    
    @objc func startOverCallBack(_ sender: UIButton){
        self.hideStartOverStack()
        self.appD.startOverVOD = true
        self.getResumeContentDetails()
    }
    
    func hideStartOverStack(){
        self.hasResumed = false
        self.multipartViewModel.fromParentAudioContent = true
    }
    
    func getResumeContentDetails(){
        self.isParent = false
        let resumeData = self.multipartViewModel.resumeData
        var content = ContentList()
        content.contentUuid = resumeData?.contentUuid ?? ""
        content.rootParentUuid = resumeData?.rootParentUuid ?? ""
        content.contentName = resumeData?.contentName ?? ""
        content.contentAssetType = resumeData?.contentAssetType ?? 2
        content.maturityRating = resumeData?.maturityRating ?? 0
        content.isFreeContent = resumeData?.is_free_content ?? false
        content.contentDesc = resumeData?.description ?? ""
        if let posters = resumeData?.posters {
            content.posters = posters
        }
        content.contentCreatedBy = resumeData?.contentCreatedBy ?? ""
        content.contentParentUuid = resumeData?.contentParentUuid ?? ""
        self.multipartViewModel.selectedContentUuid = resumeData?.contentUuid ?? ""
        ProgressIndicator.shared.show()
        self.playPlayerResumeStartOver(content: content)
    }
    
    func playPlayerResumeStartOver(content: ContentList) {
        guard Reachability.isConnectedToNetwork() else {
            print("❌ No internet connection.")
            return
        }
        
        guard let dataArray = episodeContentList?.childContent, !dataArray.isEmpty else {
            print("❌ No episodes available to play.")
            return
        }
        
        guard let index = dataArray.firstIndex(where: { $0.contentUuid == content.contentUuid }) else {
            print("❌ Content not found in the episode list. Audio cannot be played.")
            return
        }
        
        // Set the currently playing playlist
        appD.playingPlaylistId = multipartViewModel.playlistUuid
        
        // Handle Chromecast connection
        let isConnectedToChromecast = GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected
        googleCastButton.isHidden = !isConnectedToChromecast
        Chromecast.shared.isPlaylist = isConnectedToChromecast
        
        // Update view model and selected content
        multipartViewModel.contentUuid = ""
        selectedIndex = index
        selectedChildData = dataArray[index]
        
        guard let selectedContent = selectedChildData else { return }
        
        currentVideoName = selectedContent.contentName ?? ""
        muvi_uniq_id = selectedContent.contentUuid ?? ""
        multipartViewModel.castDetails = selectedContent.castDetails ?? []
        seasonHeaderName = selectedContent.contentName ?? ""
        
        isLoadedFirst = true
        multipartViewModel.seasonName = seasonButtonTitle
        
        // Pause player if not in PiP mode
        if !(appD.pictureInPictureController?.isPictureInPictureActive ?? false) {
            playerViewController.playerView.player.pause()
        }
        
        playerViewController.isComingFromPIP = false
        appD.currentPlayingPlaylist = permalink ?? ""
        
        multipartViewModel.getContentParentsDetails(episodeContentList, selectedContentIndex: index, isPlayList: 1)
        
        self.goView()
        self.tableview.reloadData()
    }
}

//MARK: - Share
extension RaidenVideoPlaylistViewController {
    @objc func shareBtnTapped() {
        DispatchQueue.main.async {
            //            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
            //                self.gotoLoginPage()
            //                return
            //            }
            if self.isParent{
                ProgressIndicator.shared.show()
                
                let deeplinkData = Deeplink(contentUuid: self.permalink,
                                            rootParentUuid: self.permalink,
                                            seasonUuid: "",
                                            structureUuid: self.structureUuid,
                                            isParent: "0",
                                            contentLevel: "",
                                            contentAssetType: "1",
                                            isPlaylist: "1",
                                            contentCreatedBy: "",
                                            maturityRating: "\(self.episodeContentList?.maturityRating ?? 0)",
                                            userType: "\(self.episodeContentList?.userType ?? "")",
                                            contentName: self.contentName,
                                            contentPoster: self.poster)
                deeplinkData.shareContent(from: self)
                return
            }else{
                guard self.adminPlaylistData.playlistContentList?.count ?? 0 > 0 else {
                    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                
                ProgressIndicator.shared.show()
                let selectContentData = self.adminPlaylistData.playlistContentList?.filter({$0.contentUuid == self.multipartViewModel.selectedContentUuid})
                let deeplinkData = Deeplink(contentUuid: selectContentData?[0].contentUuid,
                                            rootParentUuid: selectContentData?[0].rootParentUuid,
                                            seasonUuid: selectContentData?[0].contentParentUuid,
                                            structureUuid: selectContentData?[0].structureUuid,
                                            isParent: "\(selectContentData?[0].isParent ?? 0)",
                                            contentLevel: "\(selectContentData?[0].contentLevel ?? 0)",
                                            contentAssetType: "1",
                                            isPlaylist: "0",
                                            contentCreatedBy: selectContentData?[0].contentCreatedBy,
                                            maturityRating: "\(selectContentData?[0].maturityRating ?? 0)",
                                            userType: selectContentData?[0].userType,
                                            contentName: selectContentData?[0].contentName,
                                            contentPoster: selectContentData?[0].posters?.mobileApps?[0].fileUrl ?? "")
                deeplinkData.shareContent(from: self)
            }
        }
    }
}

//MARK: - Download
extension RaidenVideoPlaylistViewController: DownloadTableViewCellDelegate {
    func didTapDownloadInCollection(at indexPath: IndexPath, inTable tableIndexPath: IndexPath, inCollection: UICollectionViewCell) {
        self.downloadPlaylistContent(index: indexPath.row, inCollection: inCollection)
    }
    
    func downloadPlaylistContent(index: Int, inCollection: UICollectionViewCell) {
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()
        
        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                self.gotoLoginPage()
                return
            }
            
            self.isDownloadContentAuthorized(index: index, inCollection: inCollection, self.episodeContentList?.childContent?[index], self.adminPlaylistData)
        }
    }
    
    func isDownloadContentAuthorized(index: Int, inCollection: UICollectionViewCell, _ content: ContentList?, _ adminplaylist: AdminPlayListContentList?) {
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == content?.contentUuid && $0.contentDetails?.contentParentUuid == content?.contentParentUuid})
            if let downloadInex = currentDownloadIndex{
                let currentDownloadData = downloaddata[downloadInex]
                self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                let downloadContentData = self.setDownloadData(content, adminplaylist)
                
                if let cell = inCollection as? RaidenEpisodeListCollectionViewCell {
                    self.multipartViewModel.downloadButton = cell.downloadButton
                    self.multipartViewModel.downloadButton.delegate = cell
                }
                
                self.multipartViewModel.isDownloadClicked = true
                self.multipartViewModel.content_types_id = "1"
                self.multipartViewModel.childForDownload = content
                self.multipartViewModel.selectedContentUuid = content?.contentUuid ?? ""
                self.multipartViewModel.rootParentUuid = content?.rootParentUuid ?? ""
                self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: index, isPlayList: 1)
                self.multipartViewModel.isPPVSuncsFunc(contentUuid: content?.contentUuid ?? "", true, downloadContent: downloadContentData, isPlaylist: true)
                ProgressIndicator.shared.show()
                return
            }
        }
    }
    
    func setDownloadData(_ content: ContentList?, _ adminplaylist: AdminPlayListContentList?) -> ContentDetailsEntityModel {
        self.multipartViewModel.childForDownload = content
        
        var downloadContent = ContentDetailsEntityModel()
        downloadContent.contentName = content?.contentName
        downloadContent.parentName = adminplaylist?.contentName
        downloadContent.permalink = content?.contentUuid
        downloadContent.contentLevel = 2
        downloadContent.contentParentUuid = adminplaylist?.contentUuid ?? ""
        downloadContent.movieUniqueId = content?.contentUuid
        downloadContent.movieStreamUniqueId = content?.contentUuid
        downloadContent.parentPoster = adminplaylist?.posters?.mobileApps?[0].fileUrl
        downloadContent.isParent = (content?.contentLevel?.stringValue == "1") ? "2": "1"
        downloadContent.chromeCastPoster = content?.posters?.mobileApps?[0].fileUrl
        downloadContent.parentBanner = adminplaylist?.banners?.mobileApps?[0].fileUrl
        downloadContent.parentStory = adminplaylist?.contentDesc
        downloadContent.childName = content?.contentName
        downloadContent.childPoster = content?.posters?.mobileApps?[0].fileUrl
        downloadContent.childStory = content?.contentDesc
        downloadContent.contentTypesId = "\(String(describing: content?.contentAssetType ?? 0))"
        downloadContent.episodeNumber = adminplaylist?.contentUuid ?? ""
        downloadContent.contentRootParentUuid = adminplaylist?.contentUuid ?? ""
        downloadContent.bulkDownload = "false"
        downloadContent.addToQueue = true
        downloadContent.seasonName = adminplaylist?.contentName ?? ""
        downloadContent.seasonNumber = adminplaylist?.contentUuid ?? ""
        downloadContent.seasonPoster = adminplaylist?.posters?.mobileApps?[0].fileUrl
        downloadContent.isAdminPlaylist = true
        downloadContent.isUserPlaylist = false
        downloadContent.isContentParent = content?.contentLevel ?? 0
        downloadContent.contentCreatedBy = content?.contentCreatedBy
        downloadContent.uploadedUserType = content?.userType
        
        return downloadContent
    }
}

//MARK: - Live Chat
extension RaidenVideoPlaylistViewController : ChatViewDelegate {
    
    private func updateChatAvailability(for contentUuid: String) {
        self.playerViewController.setupLive(isLiveChat: false)
        guard UDConstant.getBoolFromDefaults(key: UDKey.ENABLE_LIVE_CHAT) else { isChatEnabled = false; return }
        guard !contentUuid.isEmpty,
              let chatInnerView = chatInnerView else { return }
        
        // Call only once
        guard !hasCalledChatAvailabilityAPI else {
            return
        }
        
        hasCalledChatAvailabilityAPI = true
        chatInnerView.currentContentUuid = contentUuid
        
        chatInnerView.chatModel.getChatRoomInfo(contentUuid: contentUuid) { [weak self] output in
            
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isChatEnabled = output?.data?.isChatEnable == true
                self.hasCalledChatAvailabilityAPI = false
                self.playerViewController.setupLive(isLiveChat: self.isChatEnabled)
                self.tableview.reloadData()
            }
        }
    }
    
    private func configureChatCell(_ tableView: UITableView, cellForRowAt: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ChatOverlayCell.identifier,
            for: cellForRowAt
        ) as? ChatOverlayCell else {
            return UITableViewCell()
        }
        cell.onInputTap = { [weak self] in
            self?.chatInnerView.chatModel.getAllChat()
            self?.showChatView()
        }
        
        return cell
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        resizePlayer()
    }

    
    func resizePlayer() {
        let indexpath = IndexPath(row: 0, section: 0)

        guard let headerCell = tableview.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell else {
            return
        }

        let isLandscape = view.bounds.width > view.bounds.height

        let fullWidth = headerCell.bounds.width
        let fullHeight = headerCell.bounds.height

        let playerWidth = isLandscape ? chatInnerView.isHidden ? fullWidth : fullWidth * 0.6 : fullWidth

        playerViewController.playerView.frame = CGRect(
            x: 0,
            y: 0,
            width: playerWidth,
            height: fullHeight
        )
    }

    
    func setUpChatView() {
        chatInnerView = ChatView(frame: self.view.bounds)
        chatInnerView.delegate = self
        chatInnerView.isFullScreen = self.isFullScreen
        self.view.addSubview(chatInnerView)
        self.chatInnerView.isHidden = true
        
        self.chatInnerView.onActionTap = { [weak self] message in
            self?.showActionBottomSheet(for: message)
        }
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        
        // Get the height of the navigation bar
        let navigationBarHeight: CGFloat
        if let navigationController = self.navigationController {
            navigationBarHeight = navigationController.navigationBar.frame.height
        } else {
            navigationBarHeight = 44.0
        }
        
        // Calculate the combined height of the status bar and the navigation bar
        let totalTopHeight = statusBarHeight + navigationBarHeight
        
        // Calculate the desired height
        let screenHeight = UIScreen.main.bounds.height
        let desiredHeight: CGFloat = (UIScreen.main.bounds.size.width * 9 / 16) + totalTopHeight
        self.potratitPollScreenHeight = screenHeight - desiredHeight
        
        self.landScapePollScreenWidth = UIScreen.main.bounds.width
        
        chatInnerView.translatesAutoresizingMaskIntoConstraints = false
        playerViewController.view.translatesAutoresizingMaskIntoConstraints = false
        
        // Portrait → bottom
        portraitConstraints = [
            chatInnerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            chatInnerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            chatInnerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            chatInnerView.heightAnchor.constraint(equalToConstant: self.potratitPollScreenHeight)
        ]
        
        // Landscape → right side
        landscapeConstraints = [
            chatInnerView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            chatInnerView.topAnchor.constraint(equalTo: self.view.topAnchor),
            chatInnerView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            chatInnerView.widthAnchor.constraint(equalTo: self.view.widthAnchor, multiplier: 0.41)
        ]
        
        //Set initial constraints
        updateChatViewConstraints(isLandscape: UIDevice.current.orientation.isLandscape)
    }
    
    func updateChatViewConstraints(isLandscape: Bool) {
        
        NSLayoutConstraint.deactivate(
            portraitConstraints +
            landscapeConstraints
        )
        
        if isLandscape {
            NSLayoutConstraint.activate(landscapeConstraints)
            
            chatInnerView.updateConstraintsBottomSheet(isFullScreen: true)
        } else {
            NSLayoutConstraint.activate(portraitConstraints)
            
            chatInnerView.updateConstraintsBottomSheet(isFullScreen: false)
        }
        playerViewController.setupLive(isLiveChat: self.isChatEnabled, isLandscape: isLandscape)
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
    func showChatView() {
        guard let chatInnerView = self.chatInnerView else { return }
        if chatInnerView.chatModel.pinMessageData != nil {
            chatInnerView.chatModel.pinnedMessage = LiveChatMessage(
                id: chatInnerView.chatModel.pinMessageData?.data?.id ?? "",
                userId: "",
                messageId: "\(chatInnerView.chatModel.pinMessageData?.data?.msgId ?? 0)",
                name: chatInnerView.chatModel.pinMessageData?.data?.customerName ?? "",
                time: "",
                message: chatInnerView.chatModel.pinMessageData?.data?.msg ?? "",
                imageURL: ""
            )
        }

        // Prepare for display
        chatInnerView.isHidden = false
        chatInnerView.isUserInteractionEnabled = true
        chatInnerView.mainView.isUserInteractionEnabled = true
        self.view.bringSubviewToFront(chatInnerView)
        chatInnerView.layoutIfNeeded()
        updatePlayerContainerView()
        ProgressIndicator.shared.attach(to: chatInnerView.mainView)
        
        // Animate fade-in
        UIView.animate(withDuration: 0.3) {
            chatInnerView.alpha = 1
        }
        
        // Update content
        chatInnerView.prepareForDisplay()
    }
    
    
    func hideChatView(){
        if self.chatInnerView != nil {
            UIView.animate(withDuration: 0.3, animations: {
                self.chatInnerView.alpha = 0
            }) { _ in
                self.chatInnerView.isHidden = true
                self.chatInnerView.actionBottomView.chatTextField.resignFirstResponder()
                ProgressIndicator.shared.attach(to: self.view)
                
                DispatchQueue.main.async {
                    self.chatInnerView.chatTableView.reloadData()
                }
            }
        }
    }
    
    // MARK: - Live chat Bottom Sheet
    private func setupChatBottomSheet() {
        
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        dimView.alpha = 0
        dimView.translatesAutoresizingMaskIntoConstraints = false
        
        bottomSheet.backgroundColor = UIColor.appbackgroundColor()
        bottomSheet.layer.cornerRadius = 16
        bottomSheet.clipsToBounds = true
        bottomSheet.translatesAutoresizingMaskIntoConstraints = false
        
        chatInnerView.innerView.addSubview(dimView)
        chatInnerView.innerView.addSubview(bottomSheet)
        
        NSLayoutConstraint.activate([
            
            dimView.topAnchor.constraint(equalTo: chatInnerView.innerView.topAnchor),
            dimView.leadingAnchor.constraint(equalTo: chatInnerView.innerView.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: chatInnerView.innerView.trailingAnchor),
            dimView.bottomAnchor.constraint(equalTo: chatInnerView.innerView.bottomAnchor),
            
            // ✅ Bottom Sheet
            bottomSheet.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            bottomSheet.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            
            // Width control (THIS is the key)
            bottomSheet.widthAnchor.constraint(
                lessThanOrEqualTo: self.view.widthAnchor,
                multiplier: 0.6 // 👈 landscape looks perfect
            ),
            
            bottomSheet.widthAnchor.constraint(
                greaterThanOrEqualToConstant: 300 // 👈 minimum width for portrait
            ),
            
            bottomSheet.heightAnchor.constraint(equalToConstant: 132)
        ])
        
        setupChatBottomSheetContent()
        
        // Tap to dismiss
        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(hideBottomSheet)))
    }
    
    private func setupChatBottomSheetContent() {
        
        let title = UILabel()
        title.text = ""
        title.textColor = .white
        title.font = .boldSystemFont(ofSize: 18)
        
        let close = UIButton(type: .system)
        close.setTitle("✕", for: .normal)
        close.tintColor = UIColor.textColor()
        close.addTarget(self, action: #selector(hideBottomSheet), for: .touchUpInside)
        
        //        let blockBtn = UIButton(type: .system)
        //        blockBtn.setImage(UIImage(systemName:"nosign"), for: .normal)
        //        blockBtn.tintColor = UIColor.textColor()
        //        blockBtn.setTitle("Block User", for: .normal)
        //        blockBtn.setTitleColor(.textColor(), for: .normal)
        
        let deleteBtn = UIButton(type: .system)
        deleteBtn.setImage(UIImage(systemName:"trash"), for: .normal)
        deleteBtn.tintColor = .red
        deleteBtn.setTitle("Delete", for: .normal)
        deleteBtn.setTitleColor(.red, for: .normal)
        deleteBtn.addTarget(self, action: #selector(deleteChat), for: .touchUpInside)
        
        //        let stack = UIStackView(arrangedSubviews: [blockBtn, deleteBtn])
        let stack = UIStackView(arrangedSubviews: [deleteBtn])
        stack.axis = .vertical
        stack.spacing = 20
        
        [title, close, stack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            bottomSheet.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: bottomSheet.topAnchor, constant: 16),
            title.leadingAnchor.constraint(equalTo: bottomSheet.leadingAnchor, constant: 20),
            
            close.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            close.trailingAnchor.constraint(equalTo: bottomSheet.trailingAnchor, constant: -20),
            
            stack.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 30),
            stack.leadingAnchor.constraint(equalTo: bottomSheet.leadingAnchor, constant: 20)
        ])
    }
    
    private func showActionBottomSheet(for message: LiveChatMessage) {
        
        if bottomSheet.superview == nil {
            setupChatBottomSheet()
        }
        
        chatInnerView.layoutIfNeeded()
        
        bottomSheet.transform = CGAffineTransform(translationX: 0, y: 250)
        
        UIView.animate(withDuration: 0.3) {
            self.dimView.alpha = 1
            self.bottomSheet.transform = .identity
        }
    }
    
    @objc private func hideBottomSheet() {
        UIView.animate(withDuration: 0.3, animations: {
            self.dimView.alpha = 0
            self.bottomSheet.transform = CGAffineTransform(translationX: 0, y: 250)
        })
    }
    
    @objc private func deleteChat() {
        chatInnerView.deleteChat()
        hideBottomSheet()
    }
    
    // MARK: - ChatView Delegate
    func closeChatView() {
        self.hideChatView()
    }
}
