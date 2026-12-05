//
//  EPGDetailsPageViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 03/12/24.
//  Copyright © 2024 Muvi. All rights reserved.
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
import MediaPlayer


var currentProgramFrame = CGRect()

class EPGDetailsPageViewController: UIViewController, NoInternetConnectionViewDelegate {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var playerContainerView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var contentPoster: UIImageView!
    @IBOutlet weak var contentOverlay: UIImageView!
    @IBOutlet weak var headerPlayButton: UIButton!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var playerViewController = PhoenixPlayerViewController.shared
    let appD = UIApplication.shared.delegate as! AppDelegate
    var shimmer : DetailsShimmer!
    var noInternetView : PhoenixNoInternetView!
    var isFullScreen:Bool = false
    var isPlaying = false
    var window:UIWindow!
    var permalink: String = ""
    var structureUuid: String = ""
    var poster: String = ""
    var banner: String = ""
    var contentDesc: String = ""
    var channelDetails: ChannelModel?
    var dataAarray: [ContentList] = [ContentList]()
    var muvi_uniq_id: String = ""
    var movie_stream_uniq_id: String = ""
    var contentName: String = ""
    var alertUtility = AlertUtility()
    let apiQueue = OperationQueue()
    var selectedDayIndex : Int = 0
    var programDate: String = ""
    var programTime: String = ""
    var programDuration: String = ""
    var programDetails: String = ""
    
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    
    //View Models
    let epgViewModel = EPGViewModel.shared
    let detailsViewModel = ContentDetailsSinglePartViewModel()
    
    
    //EPG Details
    var programTimesArray = [Date]()
    var programDaysData = [String]()
    var programName = ""
    var epgChannelDetailsCalled = false
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var isContentLive = false
    var addToEPGFlag = false
    var isPollShowing: Bool = false
    var isPollViewShowing: Bool = false
    
    var recentlyWatchedContent = false
    var recentWatchAPICalled = false
    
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
        self.changeStatusBarStyle()
        self.initialSetup()
        self.setUpTableView()
        self.setupCallBack()
        self.setupPlayerView()
        self.setUpPollView()
        self.setUpChatView()
        self.playerViewController.playerDelagte = self
        self.playerViewController.onChatTap = { [weak self] in
            print("Live button tapped")
            self?.showChatView()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        disableIQKeyboardManager()
        
        self.appD.allowRotate = false
        if self.appD.comingFromLoginPage && !isPlaying { isChatEnabled = false }
        self.detailsViewModel.getContentDetails(permalink: self.permalink) {
            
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
        if self.playerViewController.isComingFromPIP {
            self.updateChatAvailability(for: self.permalink)
        }
        
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        enableIQKeyboardManager()
        
        self.appD.currentVideoPlayingId = ""
        self.contentPoster.isHidden = false
        //        if dataAarray.count > 0 {
        //            if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
        //                self.headerPlayButton.isHidden = false
        //            } else {
        //                self.headerPlayButton.isHidden  = true
        //            }
        //        }
        self.appD.isPlayerPlaying = self.playerViewController.playerView.isPlaying
        if self.isPlaying {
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
        if self.playerViewController.isComingFromPIP{
            self.appD.currentVideoPlayingId = self.permalink
        }
        self.playerViewController.playerView.isHidden = true
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        if !self.appD.comingFromLoginPage{
            self.embedMuviPlayer(self.playerContainerView)
        }
        self.appD.comingFromLoginPage = false
        self.getCurrentProgram()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        SocketManager.shared.disconnect()
        self.chatInnerView.chatModel.messages.removeAll()
        
    }
    
    //MARK: - Override the Status Bar
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }
    
    func changeStatusBarStyle(){
        switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    override func canAutoRotate() -> Bool {
        return false
    }
    
    // MARK: - Initially set Table View
    fileprivate func setUpTableView() {
        self.tableView.backgroundColor = UIColor.clear
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.tableView.estimatedRowHeight = 44.0
        self.tableView.rowHeight = UITableView.automaticDimension
        
        EPGStoryboardManager.registerTableViewCell(.EPGDetailsPageInfoTableViewCell, in: self.tableView)
        EPGStoryboardManager.registerTableViewCell(.EPGChannelDetailsProgramTableViewCell, in: self.tableView)
        self.tableView.register(ChatOverlayCell.self, forCellReuseIdentifier: ChatOverlayCell.identifier)
    }
    
    
    //MARK: - Initial Setup
    private func initialSetup(){
        self.detailsViewModel.recentlyWatchedContent = self.recentlyWatchedContent
        self.setUpNavigationBarMenu()
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        self.window = UIWindow(frame: UIScreen.main.bounds)
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.view.backgroundColor = UIColor.appbackgroundColor()
        //Shimmer View
        shimmer = DetailsShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)
        self.detailsViewModel.contentType = 1
        self.programTimesArray = self.generateTimeArray()
        self.programDaysData = self.getWeekdayNamesStartingFromToday()
    }
    
    
    
    //MARK: - Setup Navigation Bar Menu
    func setUpNavigationBarMenu() {
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        self.navigationItem.leftBarButtonItem = backButton
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction(){
        //Air Play
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        //Close the Poll If Open First
        if self.playerViewController.isPollShowing == true {
            self.hidePollView()
            return
        }
        
        self.appD.currentVideoPlayingId = ""
        playerViewController.pausePlayerInBackgrd = true
        self.navigationController?.popViewController(animated: true)
    }
    
    
    func getCurrentProgram() {
        let currentTime = Date()
        let localTimeZone = TimeZone.current
        let localFormatter = DateFormatter()
        localFormatter.timeZone = localTimeZone
        localFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        // Convert current UTC time to local IST time
        let localTimeString = localFormatter.string(from: currentTime)
        guard let localCurrentTime = localFormatter.date(from: localTimeString) else {
            print("Failed to convert current time to local timezone.")
            return
        }
        
        let key = "\(self.selectedDayIndex)"
        
        if let channelData = self.channelDetails?.groupedSchedule[key] {
            for (_, program) in channelData.enumerated() {
                guard let startString = program.start,
                      let endString = program.end,
                      let startTime = DateFormatter.epgDateFormatter.date(from: startString),
                      let endTime = DateFormatter.epgDateFormatter.date(from: endString) else {
                    continue
                }
                
                if localCurrentTime >= startTime && localCurrentTime <= endTime {
                    let durationInMinutes = Int(endTime.timeIntervalSince(startTime) / 60)
                    let hours = durationInMinutes / 60
                    let minutes = durationInMinutes % 60
                    let duration: String
                    
                    if hours > 0 && minutes > 0 {
                        duration = "\(hours) \(hours > 1 ? "\(LanguageTranslation.shared.getLangString(key: LanguageKey.HOURS))" : "\(LanguageTranslation.shared.getLangString(key: LanguageKey.HOUR))") \(minutes) \(minutes > 1 ? "\(LanguageTranslation.shared.getLangString(key: LanguageKey.MINS))" : "\(LanguageTranslation.shared.getLangString(key: LanguageKey.MINUTE))")"
                    } else if hours > 0 {
                        duration = "\(hours) \(hours > 1 ? "\(LanguageTranslation.shared.getLangString(key: LanguageKey.HOURS))" : "\(LanguageTranslation.shared.getLangString(key: LanguageKey.HOUR))")"
                    } else {
                        duration = "\(minutes) \(minutes > 1 ? "\(LanguageTranslation.shared.getLangString(key: LanguageKey.MINS))" : "\(LanguageTranslation.shared.getLangString(key: LanguageKey.MINUTE))")"
                    }
                    
                    let displayFormatter = DateFormatter()
                    displayFormatter.dateFormat = "EEE dd MMM   |   hh:mm a"
                    displayFormatter.timeZone = localTimeZone
                    let formattedStartTime = displayFormatter.string(from: startTime)
                    
                    let programDetails = "\(formattedStartTime)   |   \(duration)"
                    self.programName = program.title ?? "No Program"
                    self.contentDesc = program.description ?? ""
                    self.programDetails = programDetails
                    break
                }
            }
        }
    }
    
    
    
    //MARK: - Setup View
    private func setupPlayerView(){
        self.playerContainerView.backgroundColor = UIColor.clear
        if self.poster != "" && self.poster != nil {
            self.contentPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                if error != nil || image == nil {
                    self.contentPoster.image = UIImage(named: "no_image")
                } else {
                    self.contentPoster.contentMode = .scaleAspectFill
                    self.contentPoster.autoresizingMask = [
                        .flexibleBottomMargin,
                        .flexibleHeight,
                        .flexibleRightMargin,
                        .flexibleLeftMargin,
                        .flexibleTopMargin,
                        .flexibleWidth
                    ]
                }
            })
        } else {
            self.contentPoster.image =  UIImage(named: "no_image")
        }
        self.contentPoster.contentMode = .scaleAspectFill
        self.contentOverlay.tintColor = UIColor.appbackgroundColor()
        self.contentOverlay.isHidden = false
        self.headerPlayButton.backgroundColor = UIColor.buttonColor().withAlphaComponent(0.6)
        self.headerPlayButton.layer.cornerRadius = self.headerPlayButton.frame.height / 2
        self.headerPlayButton.layer.masksToBounds = true
        self.headerPlayButton.setImage(UIImage(named: "raidenPlayVector"), for: .normal)
        self.headerPlayButton.tintColor = UIColor.appbackgroundColor()
        self.headerPlayButton.isHidden = false
        
        //        if dataAarray.count > 0 {
        //            if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
        //                self.headerPlayButton.isHidden = false
        //            } else {
        //                self.headerPlayButton.isHidden = true
        //            }
        //        }
        self.headerPlayButton.addTarget(self, action: #selector(self.goView(_:)), for: .touchUpInside)
    }
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ mainPlayerView: UIView ) {
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.fromvc = "channelVc"
        playerViewController.epgChannelDetailsPage = self
        playerViewController.didMove(toParent: self)
        self.addChild(self.playerViewController)
        playerViewController.playerView.frame = mainPlayerView.bounds
        mainPlayerView.addSubview(playerViewController.playerView)
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || (self.muvi_uniq_id == self.appD.currentVideoPlayingId && self.muvi_uniq_id != "") ? false : true
        playerViewController.playerView.frame = mainPlayerView.bounds
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.contentName, isHidde: !isFullScreen)
    }
    
    // MARK: - Call all notification observer
    fileprivate func setUpForNotificationObserver() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.PlayButtonAction(_:)),
                                               name: NSNotification.Name("PlayButtonAction"),
                                               object: nil)
        //triggering notifiation for data reload
        NotificationCenter.default.addObserver(self, selector: #selector(reloadContentDetails), name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefreshDetails(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.playVideo(_:)), name: NSNotification.Name(rawValue: "Purchase"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.Dismiss(_:)), name: NSNotification.Name(rawValue: "NoPurchase"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.getContentData), name: NSNotification.Name(rawValue: "reloadReview"), object: nil)
    }
    
    
    //MARK: - PIP Here
    func updatePIPData(){
        if #available(iOS 14.0, *){
            playerViewController.shouldPIPStop = false
            self.appD.pictureInPictureController.startPictureInPicture()
            self.appD.playerBrightness = UIScreen.main.brightness
        }
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingFromDownloads = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromSingleAODAddon = false
        self.appD.comingFromMultiAODAddon = false
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromMultiDOCAddon = false
        self.appD.comingFromEpgDetails = true
        self.appD.permalink = self.permalink
        self.appD.name = self.contentName
        self.appD.poster = self.poster ?? ""
        if let data = self.channelDetails {
            self.appD.channelDetails = data
        }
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
    
    @objc func goView(_ sender: UIButton){
        if !(self.appD.pictureInPictureController?.delegate is PhoenixPlayerViewController){
            if self.appD.targetName != "Sigma" {
                if self.appD.isExpPictureInPicture {
                    playerViewController.setupPictureInPicture()
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController.setValue(1, forKey: "requiresLinearPlayback")
                    }
                } else {
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController = nil
                    }
                }
            }
        }
        self.stopCurrentPlayer()
        AudioPlayerManager.shared.pause()
        ContentSupport.shared.closeAudioPlayer()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        playerViewController.pausePlayerInBackgrd = false
        ProgressIndicator.shared.show()
        if self.dataAarray[0].videoDetails != nil{
            self.detailsViewModel.goView(sender)
        }
        else{
            self.detailsViewModel.playEndLevelChild(content: self.dataAarray[0])
        }
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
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
    
    func fullScreenClosedSetup(){
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.updatePlayerContainerView()
        self.updatePollViewConstratints(isLandscape: false)
        self.updateChatViewConstraints(isLandscape: false)
    }
    
    func fullScreenStartSetup(){
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        self.appD.restrictRotation = .landscape
        self.view.backgroundColor = UIColor.appbackgroundColor()
        UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.updatePlayerContainerView()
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
                ($0.firstItem as? UIView) === playerContainerView ||
                ($0.secondItem as? UIView) === playerContainerView
            } + playerContainerView.constraints.filter {
                let firstView = $0.firstItem as? UIView
                let secondView = $0.secondItem as? UIView
                return firstView === playerContainerView && (secondView == nil || secondView === playerContainerView)
            }
        }
        
        if isFullScreen {
            NSLayoutConstraint.deactivate(playerContainerOriginalConstraints)
            
            if playerContainerFullscreenConstraints.isEmpty {
                playerContainerView.translatesAutoresizingMaskIntoConstraints = false
                playerContainerFullscreenConstraints = [
                    playerContainerView.topAnchor.constraint(equalTo: view.topAnchor),
                    playerContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                    playerContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                    playerContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
                ]
            }
            
            NSLayoutConstraint.activate(playerContainerFullscreenConstraints)
            view.bringSubviewToFront(playerContainerView)
            view.bringSubviewToFront(chatInnerView)
        } else {
            NSLayoutConstraint.deactivate(playerContainerFullscreenConstraints)
            NSLayoutConstraint.activate(playerContainerOriginalConstraints)
        }
        
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }
    
    func gotoLoginPage(){
        if self.appD.airplayConnected {
            self.showAirPlayAlert()
            return
        }
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.appD.comingFromChildVc = true
        self.present(viewController, animated: false, completion: nil)
    }
    
    func showAirPlayAlert() {
        self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE))
    }
}

extension EPGDetailsPageViewController {
    @objc func PlayButtonAction(_ sender: Any) {
        self.navigationController?.isNavigationBarHidden = false
        self.tableView.isScrollEnabled = true
    }
    
    //MARK: - Data reload
    @objc func reloadContentDetails() {
        self.detailsViewModel.getContentDetails(permalink: self.permalink) {
            
        }
    }
    
    //MARK: - Check For PPV
    func checkForSunbs() {
        ProgressIndicator.shared.show()
        self.detailsViewModel.isPPVSuncsFunc()
        return
    }
    
    //MARK: Content Details
    @objc func getContentData(){
        self.detailsViewModel.getContentDetails(permalink: self.permalink) {
            
        }
    }
    
    //add for ppv auto play
    /// - Parameter notification: NSNotification
    @objc func playVideo(_ notification: NSNotification){
        self.tableView?.isHidden = false
        self.tableView.reloadData()
        ProgressIndicator.shared.show()
        self.detailsViewModel.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    }
    
    /// This function is used todismiss the current ViewController.
    ///
    /// - Parameter notification: It is used for information broadcast through a notification center to all registered observers.
    @objc func Dismiss(_ notification: NSNotification){
        self.navigationController?.popViewController(animated: true)
        //self.dismiss(animated: true, completion: nil)
    }
    
    /// This function is used to dismiss the current ViewController.
    ///
    /// - Parameter sender: It holds the sender Object.
    @objc func dissmiss(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    /// This function will reload the content details in corresponding language after language is changed.
    ///
    /// - Parameter no: It is used for information broadcast through a notification center to all registered observers.
    @objc func remoteRefreshDetails(_ no:NSNotification){
        ProgressIndicator.shared.show()
        let contentDetailsOperation = BlockOperation{
            self.detailsViewModel.getContentDetails(permalink: self.permalink) {
                
            }
        }
        apiQueue.addOperation(contentDetailsOperation)
    }
}

extension EPGDetailsPageViewController : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (isChatEnabled ? 1 : 0) + (addToEPGFlag ? 1 : 0) + 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let defaultCell = UITableViewCell()
        if indexPath.row == 0 {
            guard let infoCell = EPGStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .EPGDetailsPageInfoTableViewCell, for: indexPath) as? EPGDetailsPageInfoTableViewCell else {
                return defaultCell
            }
            infoCell.backgroundColor = .clear
            infoCell.contentTitleLabel.text = self.programName == "" && self.epgChannelDetailsCalled ? self.contentName : self.programName
            infoCell.timeDescLabel.text = self.programDetails
            //  infoCell.liveIcon.isEnabled = isContentLive
            infoCell.liveIcon.backgroundColor = isContentLive ? .red : .gray
            infoCell.setDescription(self.contentDesc)
            return infoCell
        } else if indexPath.row == 1 && isChatEnabled {
            return configureChatCell(tableView, cellForRowAt: indexPath)
        } else if (indexPath.row == 1 || indexPath.row == 2) && addToEPGFlag{
            guard let epgCell = EPGStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .EPGChannelDetailsProgramTableViewCell, for: indexPath) as? EPGChannelDetailsProgramTableViewCell else {
                return defaultCell
            }
            epgCell.backgroundColor = .clear
            if let data = self.channelDetails {
                epgCell.setData(channelData: data, timeData: self.programTimesArray, dateData: self.programDaysData)
            }
            return epgCell
        }
        return defaultCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 0 {
            return UITableView.automaticDimension
        } else if indexPath.row == 1 && isChatEnabled {
            return UITableView.automaticDimension
        } else {
            return 300
        }
    }
}


extension EPGDetailsPageViewController {
    func refreshCurrentViewController(sender: UIButton) {
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        
    }
    
    //MARK: - Set Poster
    func setContentPoster(){
        if self.poster != "" && self.poster != nil {
            self.contentPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                if error != nil || image == nil {
                    self.contentPoster.image = UIImage(named: "no_image")
                } else {
                    self.contentPoster.contentMode = .scaleAspectFill
                    self.contentPoster.autoresizingMask = [
                        .flexibleBottomMargin,
                        .flexibleHeight,
                        .flexibleRightMargin,
                        .flexibleLeftMargin,
                        .flexibleTopMargin,
                        .flexibleWidth
                    ]
                }
            })
        }
        else {
            self.contentPoster.image =  UIImage(named: "no_image")
        }
        self.contentPoster.contentMode = .scaleAspectFill
    }
    
    private func setupCallBack(){
        //MARK: - Show Alert
        detailsViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //MARK: - Toast
        detailsViewModel.showToastMessage = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        //MARK: - Reload Table View
        detailsViewModel.reloadTableView = { success in
            self.tableView.reloadData()
        }
        
        //MARK: -  Set Content List Response
        detailsViewModel.setContentListResponse = { result in
            self.dataAarray = result.contentList?.contentList ?? []
            guard let firstContent = self.dataAarray.first else { return }
            
            self.muvi_uniq_id = firstContent.contentUuid ?? ""
            self.movie_stream_uniq_id = firstContent.contentUuid ?? ""
            
            // Handle payment-related flags
            if self.appD.fromPaymentPage {
                self.appD.fromPaymentPage = false
                return
            } else if self.appD.loginPlay {
                self.detailsViewModel.actionAfterPayment()
            }
            if self.recentlyWatchedContent && !self.recentWatchAPICalled{
                self.recentWatchAPICalled = true
                self.goView(UIButton())
            }
            var channelType = ""
            var isRunning = ""
            var serverState = ""
            var jsonUrl = ""
            
            let customFieldData = self.detailsViewModel.dataAarray.first?.customFieldData
            
            if let customFieldData =  customFieldData {
                for field in customFieldData {
                    switch field.customFieldName {
                    case PlayoutConstant.Channel_Source:
                        channelType = field.customFieldValue ?? ""
                    case PlayoutConstant.Server_State:
                        serverState = field.customFieldValue ?? ""
                    case PlayoutConstant.Is_Running:
                        isRunning = field.customFieldValue ?? ""
                    case PlayoutConstant.Json:
                        jsonUrl = field.customFieldValue ?? ""
                    case PlayoutConstant.addToEPG:
                        self.addToEPGFlag = field.customFieldValue == "1" ? true : false
                        
                    default:
                        break
                    }
                    
                }
            }
            
            //EPG Channel Details
            self.epgViewModel.getEpgChannelDetails(content: firstContent, epgUrlJson: jsonUrl) { channel in
                if let data = channel {
                    self.channelDetails = data
                    self.getCurrentProgram()
                    self.epgChannelDetailsCalled = true
                    DispatchQueue.main.async {
                        self.shimmer.stopShimmeringEffect()
                        self.tableView.reloadData()
                    }
                }else{
                    self.epgChannelDetailsCalled = true
                }
            }
            
            // Update header play button visibility
            if channelType == PlayoutConstant.External{
                let hasHLSPath = !(firstContent.videoDetails?.hlsPath?.isEmpty ?? true) || !(firstContent.audioDetails?.hlsPath?.isEmpty ?? true)
                self.isContentLive = hasHLSPath
                //self.headerPlayButton.isHidden = !hasHLSPath
            }else if channelType == PlayoutConstant.Playout{
                if serverState == "2" && isRunning == "1"{
                    self.isContentLive = true
                    // self.headerPlayButton.isHidden = false
                }
            }
            
            // Set poster URL
            self.poster = firstContent.banners?.mobileApps?.first?.fileUrl ??
            firstContent.posters?.mobileApps?.first?.fileUrl ?? ""
            
            // Update poster and reload table view
            self.setContentPoster()
            self.tableView.reloadData()
        }
        
        //MARK: -  Show Invalid ContentError
        detailsViewModel.setInvalidContentError = { success in
            if success {
                self.tableView.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY), isPushed: true)
            }
        }
        
        //MARK: -  Show No Content Found Error
        detailsViewModel.setNoDataError = { success in
            if success {
                self.tableView.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA), isPushed: true)
            }
        }
        
        //MARK: -  Show Table View
        detailsViewModel.tableViewIsHidden = { success in
            self.tableView.isHidden = success
        }
        
        //MARK: - UserInteraction Table
        detailsViewModel.userInteractionTable = { success in
            if success {
                self.tableView.isUserInteractionEnabled = true
            } else {
                self.tableView.isUserInteractionEnabled = false
            }
        }
        
        //MARK: - Show Progress Indicator
        detailsViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        //MARK: - No Internet -
        detailsViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = false
                }
                ProgressIndicator.shared.hide()
                self.tableView.isScrollEnabled = false
                self.tableView.isUserInteractionEnabled = false
            }
        }
        
        //MARK: - goToLoginPage
        detailsViewModel.goToLoginPage = { success in
            if success {
                self.gotoLoginPage()
            }
        }
        
        //MARK: - show DeafultAlert
        detailsViewModel.showDeafultAlert = { message in
            self.alertUtility.showAlertDefault(vc: self, message: message)
        }
        
        //MARK: - send To PaymentViewController
        detailsViewModel.sendToPaymentViewController = { output in
            //MARK: - Send to Phoenix Payment VC
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
            let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
            paymentVc.page = output
            paymentVc.isMultipartContent = false
            
            if self.detailsViewModel.contentLevel == 2 {
                self.appD.selectedContentUUID = self.detailsViewModel.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.detailsViewModel.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.detailsViewModel.contentParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.detailsViewModel.selectedContentUuid)
                paymentVc.isMultipartContent = true
            }
            else if self.detailsViewModel.contentLevel == 1 {
                self.appD.selectedContentUUID = self.detailsViewModel.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.detailsViewModel.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.detailsViewModel.selectedContentUuid)
                paymentVc.isMultipartContent = true
            }
            paymentVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(paymentVc, animated: true)
        }
        
        //MARK: - Show PaymentAlert Action
        detailsViewModel.showPaymentAlertAction = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //MARK: - Go To Player
        detailsViewModel.gotoPlayerViewController = { success, data, code in
            if success {
                self.isPlaying = true
                self.updateChatAvailability(for: self.dataAarray.first?.contentUuid ?? "")
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = self.contentName
                self.playerViewController.isTrailer = true
                self.playerViewController.isFullScreen = true
                self.isFullScreen = true
                self.playerViewController.pollButton.isHidden = true
                self.playerViewController.isPlaylist = 0
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = data.childContentName ?? ""
                self.playerViewController.customData.contentCreatedBy = data.contentCreatedBy ?? ""
                self.playerViewController.customData.userType = data.userType ?? ""
                self.fullScreenStartSetup()
                self.playerViewController.initialPlayerSetup(isLiveChannel: true)
            }
        }
        
        //MARK: - Go To Video Player Controller
        detailsViewModel.playerViewControllerForVideo = { [weak self] data in
            guard let self else { return }
            
            Task { @MainActor in
                
                let videoURL = ((data.licenseUrl != "")
                                ? data.hls_url
                                : data.videoUrl)
                
                self.detailsViewModel.showProgressIndicator?(true)
                
                let isDRM = (data.isDrm == 1) ? true : false
                
                guard self.isContentLive,
                      let videoURL,
                      !videoURL.isEmpty,
                      let url = URL(string: videoURL),
                      await self.playerViewController.isVideoPlayable(url, isDRM: isDRM) else {
                    
                    self.detailsViewModel.showProgressIndicator?(false)
                    
                    if !self.recentlyWatchedContent {
                        self.view.makeToast(
                            message: LanguageTranslation.shared.getLangString(
                                key: LanguageKey.CONTENT_NOT_LIVE
                            ),
                            backgroundColor: nil,
                            messageColor: UIColor.toast_message_Color()
                        )
                    }
                    return
                }
                
                self.detailsViewModel.showProgressIndicator?(false)
                self.isPlaying = true
                self.updateChatAvailability(for: self.dataAarray.first?.contentUuid ?? "")
                self.appD.currentVideoPlayingId = self.muvi_uniq_id
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.isTrailer = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = self.contentName
                self.playerViewController.isPlaylist = 0
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = data.childContentName ?? ""
                self.playerViewController.customData.contentCreatedBy = data.contentCreatedBy ?? ""
                self.playerViewController.customData.userType = data.userType ?? ""
                
                
                //Polls Check
                self.pollsViewModel.newPollData.removeAll()
                self.playerViewController.isPollShowing = false
                var combinedCategories: [String] = []
                if self.dataAarray.count > 0 {
                    
                    if let categories = self.dataAarray[0].categories {
                        combinedCategories = categories.compactMap { $0.categoryUuid }
                    }
                    
                    // Assign to pollsViewModel.category
                    self.pollsViewModel.category = combinedCategories
                    self.pollsViewModel.contentUuid = self.muvi_uniq_id
                }
                
                self.playerViewController.initialPlayerSetup(isLiveChannel: true)
                self.playerViewController.playerState = .play
                if self.appD.isExpPictureInPicture {
                    self.playerViewController.setupPictureInPicture()
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController.setValue(1, forKey: "requiresLinearPlayback")
                    }
                } else {
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController = nil
                    }
                }
                if !self.playerViewController.isComingFromPIP{
                    self.playerViewController.playerView.player.play()
                }
                
            }
        }
        //MARK: - Shimmer Effect
        detailsViewModel.showShimmerEffict = { success in
            if success {
                self.shimmer.startShimmeringEffect()
            }else{
                self.shimmer.stopShimmeringEffect()
            }
        }
        
        //MARK: - Show Audio Mini View Call Back
        detailsViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
            if success && self.isContentLive{
                ProgressIndicator.shared.hide()
                self.headerPlayButton.isHidden = true
                
                //Push Notification
                var audio_data = audiodata
                audio_data.contentName = self.programName == "" && self.epgChannelDetailsCalled ? self.contentName : self.programName
                self.appD.homeAodData = audio_data
                if self.appD.currentQueue.count > 0 {
                    self.appD.currentQueue[0].name = self.programName == "" && self.epgChannelDetailsCalled ? self.contentName : self.programName
                }
                
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = true
                
                viewcontroller.posterUrl = self.detailsViewModel.endChildPoster
                viewcontroller.name = self.programName == "" && self.epgChannelDetailsCalled ? self.contentName : self.programName
                viewcontroller.isPlaylist = 0
                viewcontroller.rootParentUuid = ""
                viewcontroller.maturityRatingMinAge = audiodatamodel?.maturityRating ?? 0
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = self.detailsViewModel.endChildName
                viewcontroller.customData.contentCreatedBy = audiodata.contentCreatedBy ?? ""
                viewcontroller.customData.userType = audiodata.userType ?? ""
                
                //MARK: Audio ad
                viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
                viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
                AudioAd.shared.isAudioAdPlaying = false
                AudioAd.shared.currentTrackInfo = nil
                AudioAd.shared.isSliderSeeking = false
                AudioAd.shared.currentAudioResumeTime = audiodatamodel?.resumeTime ?? 0.0
                AudioAd.shared.currentAudioURL = audiodata.audioDetails?.fileUrl
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
                self.appD.isAudioPostRollPlaying = false
                
                //MARK: Audio Content Type
                Audio.shared.isChildAudio = false
                
                //MARK: Repeat & shuffle
                Audio.shared.nextShuffleSet.removeAll()
                Audio.shared.shuffleLoop.removeAll()
                
                self.appD.mediaCustomData = viewcontroller.customData
                
                let def = UserDefaults.standard
                def.setValue("Yes", forKey: "showMini")
                def.synchronize()
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                
                //MARK: Audio ad
                tabBarController.audioStickyPlayer.isHidden = true
                
                //MARK: Audio Bitrate
                viewcontroller.audioBitrates.removeAll()
                viewcontroller.selectedBitrate = -1
                
                if audiodata.audioDetails?.isFeed == true {
                    let hlsPath = audiodata.audioDetails?.hlsPath
                    viewcontroller.currentURL = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata.audioDetails?.fileUrl) ?? ""
                    Audio.shared.url = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata.audioDetails?.fileUrl) ?? ""
                } else {
                    viewcontroller.currentURL = audiodata.audioDetails?.fileUrl ?? ""
                    Audio.shared.url = audiodata.audioDetails?.fileUrl ?? ""
                }
                
                viewcontroller.tabBarControllerRef = tabBarController
                viewcontroller.phoenixAudioPlayerDelegate = self
                //  viewcontroller.audioMenuDelegate = self
                
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
                
                //Check Polls
                if self.permalink == audiodata.contentUuid {
                    self.fetchCategorySubPolls(contentData: audiodata)
                }
                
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
                    
                    print("$$ audio play 000")
                }
            }
            else if !self.recentlyWatchedContent{
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_LIVE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
    }
}

extension EPGDetailsPageViewController : PlayerDelegate {
    //Polls
    func pollsButtonTapped(status: Bool) {
        if status == true {
            self.showPollView()
        }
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
    
    func playbackDidEnd() {
        
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        self.hidePollView()
        
        self.appD.currentVideoPlayingId = ""
        if self.appD.airplayConnected == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if isFullScreen {
            isFullScreen = false
            self.playerViewController.updatePollButtonConstraints(isFullView: false)
            self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
            fullScreenClosedSetup()
        }
    }
    
    func backButtonTabbed() {
        if self.appD.airplayConnected == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        self.isFullScreen = false
        self.navigationController?.navigationBar.isHidden = false
        self.fullScreenClosedSetup()
    }
    
    func previoutButtonTapped(media: MediaQueueModel) {
        
    }
    
    func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool) {
        
    }
    
    
    func airPlayConnectionChanged(status: Bool) {
        if status == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
    
    func airPlayConnected(status: Bool) {
        if self.isPlaying {
            return
        }
    }
}

extension EPGDetailsPageViewController{
    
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
        playerViewController.isPollShowing = true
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
                self.playerViewController.isPollShowing = false
                self.pollInnerView.isHidden = true
                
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

extension EPGDetailsPageViewController : PollViewDelegate {
    func closePollView(isAllPollSubmitted: Bool) {
        self.hidePollView()
        if self.playerViewController.isAdPlaying == false {
            if isAllPollSubmitted {
                self.playerViewController.pollButton.isHidden = true
            } else {
                self.playerViewController.pollButton.isHidden = false
            }
        } else {
            self.playerViewController.pollButton.isHidden = true
        }
    }
    
    func fetchCategorySubPolls(contentData: ContentList){
        //Polls Check
        self.pollsViewModel.newPollData.removeAll()
        print("Sub Categories::: \(String(describing: contentData.contentSubCategoryUuid))")
        print("Categories::: \(String(describing: contentData.contentCategoryUuid))")
        
        self.isPollShowing = false
        
        var combinedCategories: [String] = []
        if let categories = contentData.categories {
            combinedCategories = categories.compactMap { $0.categoryUuid }
            print("Categories Array::: \(combinedCategories)")
        }
        
        self.pollsViewModel.category = combinedCategories
        self.pollsViewModel.contentUuid = contentData.contentUuid ?? ""
        self.pollsViewModel.currentContentList = contentData
        
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            if UserDefaults.standard.value(forKey: UDKey.IS_POLL_ENABLED) != nil {
                if UserDefaults.standard.value(forKey: UDKey.IS_POLL_ENABLED) as? String == "1" {
                    self.checkPolls(contentUUID: contentData.contentUuid ?? "", categoryArray: self.pollsViewModel.category) { success in
                        if success {
                            if AudioAd.shared.isAudioAdPlaying {
                                self.isPollShowing = false
                            } else {
                                self.isPollShowing = true
                            }
                        } else {
                            self.isPollShowing = false
                        }
                        
                        DispatchQueue.main.async {
                            let indexPath = IndexPath(item: 0, section: 0)
                            self.tableView.reloadRows(at: [indexPath], with: .none)
                        }
                    }
                } else {
                    self.isPollShowing = false
                }
            } else {
                self.isPollShowing = false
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
}

//MARK: - Live Chat
extension EPGDetailsPageViewController : ChatViewDelegate {
    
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
                self.tableView.reloadData()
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
        let isLandscape = view.bounds.width > view.bounds.height
        let fullWidth = playerContainerView.bounds.width
        let fullHeight = playerContainerView.bounds.height
        let isChatVisible = chatInnerView != nil && chatInnerView.isHidden == false
        let playerWidth = isLandscape && isChatVisible ? fullWidth * 0.6 : fullWidth
        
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
        resizePlayer()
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

extension EPGDetailsPageViewController : PhoenixAudioPlayerDelegate , PhoenixAmbienceMenuClickDelegate {
    
    @objc private func handleAdHideNotification(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let isAdShowing = userInfo["isAdShowing"] as? Bool {
            print("Ad Player was hidden. Manually closed: \(isAdShowing)")
            
            if isAdShowing {
                DispatchQueue.main.async {
                    self.hidePollView()
                    self.isPollShowing = false
                }
            } else {
                self.showHidePollButton()
            }
            
            DispatchQueue.main.async {
                let indexPath = IndexPath(item: 0, section: 0)
                self.tableView.reloadRows(at: [indexPath], with: .none)
            }
        }
    }
    
    func isAudioAdsPlaying(status: Bool) {
        
    }
    
    func audioPlaybackEnd(status: Bool) {
        if status == true {
            self.hidePollView()
            
            //Reload Row 0
            DispatchQueue.main.async {
                let indexPath = IndexPath(item: 0, section: 0)
                self.tableView.reloadRows(at: [indexPath], with: .none)
            }
        }
    }
    
    public func showHidePollButton() {
        let isLoggedIn = UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        let isPollEnabled = UserDefaults.standard.string(forKey: UDKey.IS_POLL_ENABLED) == "1"
        let hasPollData = self.pollsViewModel.newPollData.count > 0
        
        if let currentAudioId = self.appD.currentAudioPlayingId {
            if currentAudioId == self.permalink  && self.appD.playingPlaylistId == "" {
                self.isPollShowing = (isLoggedIn && isPollEnabled && hasPollData)
                print("Audio Ads Playing :::: (=============) Is Poll Showing ::::: \(self.isPollShowing)")
            }
        }
        
        //Reload Row 0
        DispatchQueue.main.async {
            let indexPath = IndexPath(item: 0, section: 0)
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
    }
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        if self.appD.isAudioPlaying{
            self.appD.currentAudioPlayingId = audioUuid
            //  self.currentAudioPlayingUuid = audioUuid
            
            DispatchQueue.main.async {
                let indexPath = IndexPath(item: 0, section: 1)
                self.tableView.reloadRows(at: [indexPath], with: .none)
                
            }
        }
    }
    
    func isAudioPlaying(status: Bool) {
        if status == true {
            self.appD.isAudioPlaying = true
        } else {
            self.appD.isAudioPlaying = false
        }
        
    }
    
    
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            self.appD.currentAudioPlayingId = ""
            self.appD.isAudioPlaying = false
            //            self.isAudioPlaying = false
            //            self.currentAudioPlayingUuid = ""
            
            if self.isPollViewShowing == true {
                self.hidePollView()
            }
            
            self.isPollShowing = false
            
            let indexPaths = [IndexPath(item: 0, section: 0), IndexPath(item: 0, section: 1)]
            self.tableView.reloadRows(at: indexPaths, with: .none)
        }
    }
    
    func ambienceMenuClicked() {
        
    }
    
}
