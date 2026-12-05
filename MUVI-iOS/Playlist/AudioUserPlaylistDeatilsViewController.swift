//
//  AudioUserPlaylistDeatilsViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 10/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK

class AudioUserPlaylistDeatilsViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var viewMoreButton: UIButton!
    @IBOutlet var seasonHeaderView: UIView!
    @IBOutlet weak var seasonButton: UIButton!
    @IBOutlet weak var tableviewBottomConst: NSLayoutConstraint!
  
  //VARIABLES
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var headerHeight = CGFloat(0.0)
    var currentConnectivityType : ConnectivityType?
    var downloadButton: MuviDownloadButton!
    var shimmer: AodMultiPartShimmer!
    var levelConfigHeading: LevelConfigData?
    var alertUtility = AlertUtility()
    let apiQueue = OperationQueue()
    var permalink: String?
    var structureUuid: String?
    var contentDesc = ""
    var contentName = ""
    var videoDurations:String?
    var content_types_id:String?
    var content_types_id_for_relatedcontent:String?
    let appD = UIApplication.shared.delegate as! AppDelegate
    var dataAarray: [ContentList] = [ContentList]()
    var langChoose:String!
    var offset = 1
    var series_number:String! = ""
    var muvi_uniq_id:String = ""
    var poster = ""
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    
    //View Model
    let multipartViewModel = MultipartViewModel()
    let playlistViewModel = MyPlaylistListsViewModel()
    
    var relatedcontent_total_count = 0
    
    //Video Details Variables
    var playerViewController = MuviPlayerViewController.shared
    var videoData:MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    var isDownloadClicked = false
    //PPV Details Variables
    var PPVData: PPVCheckModel?
    //Is Parent
    var Isparent = ""
    var isParent = false
    var isRootParent = false
    var path = ""
    var isEpisode = false
    
    //Button Sheet
    var isButtonSheetShowing: Bool = false
    var seasonDataArray: [ContentList] = []
    var seasonHeaderName : String = ""
    var seasonButtonTitle : String = ""
    var episodeName: String = ""
    var currentSelectedSeason = 0
    var allowedLevel = 0
    var isLoadedFirst = false
    
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    
    //Playlist Album Details
    var albumName: String = ""
    var albumCount: Int = 0
    var albumCreationDate: String = ""
    var playlistUuid: String = ""
    
    var currentAudioPlayingUuid : String? {
        didSet {
            self.tableView.reloadData()
        }
    }
    var isAudioPlaying : Bool? {
        didSet {
            self.tableView.reloadData()
        }
    }
    
    var episodeContentList : ParentContentList?{
        didSet {
            self.tableView.reloadData()
        }
    }
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var isPollShowing: Bool = false
    var isPollViewShowing: Bool = false
    
    var userPlaylistData: PlaylistItem?
    var lastReportedProgress: Float = 0.0
    var bulkdownload = BulkDownload()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetUp()
        self.setUpTableView()
        self.setUpCallBack()
        self.changeStatusBarStyle()
        self.setUpNavigationBarMenu()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.setUpPollView()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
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
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.isDownloadClicked = false
        self.hidePollView()
    }
    
    
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
        self.appD.currentlySelectedContentUuid = ""
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        self.multipartViewModel.isPlayList = 1
        MuviDownloadManager.shared.delegate = self
        
        let viewcontroller = PhoenixAudioMiniViewController.shared
        viewcontroller.phoenixAudioPlayerDelegate = self
        let miniVc = PhoenixAudioMiniViewController.sharedVc
        miniVc.phoenixAudioPlayerDelegate = self
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.appD.allowRotate = false
        self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "", isAdminPalylist: false) { succeeded in
            if succeeded {
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                
                //Check Polls
                if let currentAudioId = self.appD.currentAudioPlayingId, self.appD.isAudioPlaying {
                    let isCurrentAudioInList = self.multipartViewModel.playListArray.contains(where: { $0.contentUuid == currentAudioId })
                    if isCurrentAudioInList {
                        self.fetchCategorySubPolls(contentData: self.pollsViewModel.currentContentList)
                    } else {
                        self.isPollShowing = false
                    }
                } else {
                    self.isPollShowing = false
                }
            }
        }
       
       self.updateAudioMiniViewForProfile()
        
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            self.appD.loginPlay = false
            if self.multipartViewModel.isDownloadClicked {
                DispatchQueue.main.async {
                    self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.currentDownloadContent.movieUniqueId ?? "", true, downloadContent: self.multipartViewModel.currentDownloadContent, isPlaylist: true)
                }
            }
            else {
                if self.appD.bulkDownload && self.multipartViewModel.playListArray.count > 0 {
                    self.fetchBulkDownloadData(frompayment: true, allowedlevel: 2, userplaylist: self.userPlaylistData)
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
        if let audioId = self.appD.currentAudioPlayingId {
            self.currentAudioPlayingUuid = audioId
        }
        
        self.isAudioPlaying = self.appD.isAudioPlaying
        self.updateTabbarStickyPlayerView()
    }
    
    
    //MARK: - Initial SetUp
    public func initialSetUp(){
        AudioPlayerManager.shared.pausePlayerInBackgrd = false
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        //Shimmer
        shimmer = AodMultiPartShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)
        
        if let audioId = self.appD.currentAudioPlayingId {
            self.currentAudioPlayingUuid = audioId
        }
        self.isAudioPlaying = self.appD.isAudioPlaying
//        let viewcontroller = PhoenixAudioMiniViewController.shared
//        viewcontroller.phoenixAudioPlayerDelegate = self
//        
//        let miniVc = PhoenixAudioMiniViewController.sharedVc
//        miniVc.phoenixAudioPlayerDelegate = self
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshAudioData(_:)), name: Notification.Name("audioMiniClose"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(audioMiniPlayStatus(_:)), name: Notification.Name("audioMiniPlayStatus"), object: nil)
        
        NotificationCenter.default.addObserver(
              self,
              selector: #selector(handleTrackUpdateNotification(_:)),
              name:  Notification.Name("currentTrackDidUpdate"),
              object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAdHideNotification(_:)),
            name: .audioAdDidHidePoll,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioPlaybackEnd(_:)),
            name: .audioPlaybackEnd,
            object: nil
        )
        
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("currentTrackDidUpdate"), object: nil)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("audioMiniPlayStatus"), object: nil)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("audioMiniClose"), object: nil)
        NotificationCenter.default.removeObserver(self, name: .audioAdDidHidePoll, object: nil)
        NotificationCenter.default.removeObserver(self, name: .audioPlaybackEnd, object: nil)
    }
    
    
    override func canAutoRotate() -> Bool {
        return false
    }
    
    // MARK: - Initially set Table View
    fileprivate func setUpTableView() {
        self.setBackgroundColor()
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.tableFooterView = UIView()
        self.tableView.separatorStyle = .none
        self.tableView.backgroundColor = UIColor.clear
        if #available(iOS 15.0, *) {
            self.tableView.sectionHeaderTopPadding = 0
        }
        
        tableView.rowHeight = UITableView.automaticDimension
        PlayListStoryboardManager.registerTableViewCell(.MyPlaylistInfoDetailsTableViewCell, in: self.tableView)
        PlayListStoryboardManager.registerTableViewCell(.PhoenixAudioHeaderTableViewCell, in: self.tableView)
        PlayListStoryboardManager.registerTableViewCell(.PhoenixSeasonDetailsAudioTableViewCell, in: self.tableView)
        PlayListStoryboardManager.registerTableViewCell(.PhoenixRelatedContentTableViewCell, in: self.tableView)
        PlayListStoryboardManager.registerTableViewCell(.AddToPlaylistActionTableViewCell, in: self.tableView)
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
    
    //MARK: - Back Action
    @objc func backAction(){
        if self.isPollViewShowing == true {
            self.hidePollView()
            return
        }
        
        if ProgressIndicator.shared.activityIndicator.isAnimating {
            return
        }
        AudioPlayerManager.shared.pausePlayerInBackgrd = true
        self.navigationController?.popViewController(animated: true)
    }
    
    
    //MARK: - Call Backs for The VC
    private func setUpCallBack(){
        //AppD
        self.appD.reloadTableView = { success in
            if success {
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
        }
        
        //Hide Table View
        multipartViewModel.hideTableView = { success in
            if success {
                self.tableView.isHidden = true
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
        self.multipartViewModel.reloadTableView = { succss in
            if succss {
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
        }
        
        self.multipartViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
            } else {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = true
                }
            }
        }
        
        self.multipartViewModel.setPlayListParentContent = { data in
         //   let filtered = data.filter {$0.audioDetails?.fileUrl != nil}
            self.episodeContentList = ParentContentList(childContent: data)
            self.multipartViewModel.allTypesAudioChildList = self.episodeContentList?.childContent ?? [ContentList]()
            self.multipartViewModel.episodeContentList = self.episodeContentList
        }
        
        //Show Alert Utility
        self.multipartViewModel.showAlertUtility = { msg in
            self.alertUtility.showAlertDefault(vc: self, message: msg)
        }
        
        
        //Show Alert
        self.multipartViewModel.showAlert = { alert in
            self.present(alert, animated: false, completion: nil)
        }
        
        //go To LoginPage
        self.multipartViewModel.goToLoginPage = { success in
            if success {
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    self.gotoPhoenixLoginPage()
                } else {
                    self.gotoRaidenLoginPage()
                }
            }
        }
        
        //send To Payment View Controller
        self.multipartViewModel.sendToPaymentViewController = { data, bulkdownload in
            self.goToPaymentVc(data: data)
        }
        
        //show Payment Alert Action
        self.multipartViewModel.showPaymentAlertAction = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //Show Audio Mini View
        self.multipartViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
            if success {
                //Push Notification
                self.appD.homeAodData = audiodata ?? nil
                self.tableviewBottomConst.constant = 80
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = false
                self.currentAudioPlayingUuid = self.appD.currentAudioPlayingId
                viewcontroller.posterUrl = self.multipartViewModel.endLevelChildPoster
                viewcontroller.name = self.multipartViewModel.endLevelChildName
                viewcontroller.contentParentUuid = self.multipartViewModel.contentParentUuid
                viewcontroller.isPlaylist = 1
                viewcontroller.rootParentUuid = self.multipartViewModel.playlistUuid // audiodata?.rootParentUuid
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = self.multipartViewModel.endLevelChildName
                viewcontroller.customData.contentCreatedBy = self.contentCreatedBy
                viewcontroller.customData.userType = self.userType
                
                //MARK: Audio ad
                viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
                viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
                AudioAd.shared.isAudioAdPlaying = false
                AudioAd.shared.currentTrackInfo = nil
                AudioAd.shared.isSliderSeeking = false
                AudioAd.shared.currentAudioURL = audiodata?.audioDetails?.fileUrl
                AudioAd.shared.currentAudioResumeTime = audiodatamodel?.resumeTime ?? 0.0
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
                self.appD.isAudioPostRollPlaying = false
                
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
                
                if audiodata?.audioDetails?.isFeed == true {
                    let hlsPath = audiodata?.audioDetails?.hlsPath
                    viewcontroller.currentURL = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                    Audio.shared.url = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                } else {
                    viewcontroller.currentURL = audiodata?.audioDetails?.fileUrl ?? ""
                    Audio.shared.url = audiodata?.audioDetails?.fileUrl ?? ""
                }
                
                viewcontroller.tabBarControllerRef = tabBarController
                viewcontroller.phoenixAudioPlayerDelegate = self
                if tabBarController.audioStickyPlayer.isHidden == true {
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
        
        self.multipartViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.multipartViewModel.showToastMessage = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        //MARK: - Show Internet
        self.multipartViewModel.noInternet = { success in
            if success {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = false
                }
                self.tableView.isScrollEnabled = false
                self.tableView.isUserInteractionEnabled = false
                ProgressIndicator.shared.hide()
            }
        }
        
        //MARK: Show alert if no data found
        self.multipartViewModel.showNoDataAlert = { success, message in
            if !success {
                self.tableView.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message, isPushed: true)
            }
        }
        
        //Set Playlist Details
        self.multipartViewModel.setPlayListDetails = { data in
            if data.count > 0 {
                self.contentDesc = data[0].contentDesc ?? ""
                self.contentName = data[0].contentName ?? ""
                
                if let playlistData = data[0].playlistContentList {
                    if playlistData.count > 0 {
                        self.poster = playlistData.first?.posters?.mobileApps?[0].fileUrl ?? ""
                    } else {
                        self.poster = ""
                    }
                } else {
                    self.poster = ""
                }
                
                //For End User Playlist
                self.albumName =  data[0].contentName ?? ""
                if let playlistCreationDate = data[0].contentCreatedDate {
                    self.albumCreationDate = "\(ContentSupport.shared.formattedDateString(from: playlistCreationDate)) • \(data[0].playlistContentList?.count ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.TRACK_S))"
                }
                self.tableView.reloadData()
            }
        }
        
        self.playlistViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.playlistViewModel.makeToast = { msg in
            self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        self.playlistViewModel.reloadTableview = { success in
            self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "", isAdminPalylist: false) { succeeded in
                if succeeded {
                    self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                }
            }
        }
        
        self.multipartViewModel.showToast = { message in
            DispatchQueue.main.async {
                UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
        self.multipartViewModel.showPaymentAlert = { message, isbulkdownload in
            if isbulkdownload {
                self.showPaymentAlert(isbulkdownload: isbulkdownload)
            }
        }
    }
    
    //MARK: - Audio Mini Closed
    @objc func refreshAudioData(_ notification : Notification) {
        if let data = notification.userInfo as? [String: Bool]{
            let check = data["data"] ?? false
            if check{
                self.currentAudioPlayingUuid = ""
                self.appD.currentAudioPlayingId = ""
                self.appD.isAudioPlaying = false
                self.isAudioPlaying = false
                self.isPollShowing = false
                self.hidePollSheetView()
                
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    //MARK: - Go to Payment VC
    func goToPaymentVc(data: String, isBulkDownload: Bool = false){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.page = data
        paymentVc.isMultipartContent = true
        self.currentAudioPlayingUuid = ""
        
        //From bulkdownload
        if isBulkDownload {
            paymentVc.bulkdownload = isBulkDownload
            paymentVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(paymentVc, animated: true)
            return
        }
        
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
            self.appD.selectedContentUUID = multipartViewModel.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
        }
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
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
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
    //MARK: - Go to Login
    func gotoPhoenixLoginPage(){
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    //MARK: - Go to Login
    func gotoRaidenLoginPage(){
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
        let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    
    //MARK: - Audio Mini Play Status -- Play or Pause
    @objc func audioMiniPlayStatus(_ notification : Notification) {
        if let data = notification.userInfo as? [String: Bool]{
            let check = data["data"] ?? false
            if check {
                self.isAudioPlaying = true
                self.appD.isAudioPlaying = true
            } else {
                self.isAudioPlaying = false
                self.appD.isAudioPlaying = false
            }
        }
    }
    
    //Current Song
    @objc private func handleTrackUpdateNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let audioUuid = userInfo["audioUuid"] as? String,
              let index = userInfo["index"] as? Int else {
            return
        }

        print("🔁 Received track update: audioUuid = \(audioUuid), index = \(index)")
       
        
        if self.isPollViewShowing {
            DispatchQueue.main.async {
                if let _ = self.pollInnerView {
                    self.hidePollView()
                } else {
                    if let pollView = self.view.viewWithTag(9999) {
                        pollView.removeFromSuperview()
                    }
                }
            }
        }
        
        if let matchedContent =  self.multipartViewModel.playListArray.first(where: { $0.contentUuid == audioUuid }) {
            print("Matched content found: \(matchedContent)")
            
            //Fetch Polls
            self.fetchCategorySubPolls(contentData: matchedContent)
            
        } else {
            print("No matching content found for UUID: \(audioUuid)")
        }
    }
    
    @objc func viewAllButtonAction(_ sender: UIButton) {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixAudioViewAllViewController  = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIOVIEW_ALL_CONTROLLER) as! PhoenixAudioViewAllViewController
        viewController.episodeContentList = self.episodeContentList
        viewController.dataAarray.append(contentsOf: self.multipartViewModel.playListArray)
        viewController.multipartViewModel.allTypesAudioChildList.append(contentsOf:  self.multipartViewModel.playListArray)
        viewController.audioViewAllDelegate = self
        viewController.isComingFromPlaylist = 1
        viewController.currentAudioPlayingUuid = self.currentAudioPlayingUuid ?? ""
        viewController.isLoadedFirstTime = 0
        viewController.isAudioPlaying = self.isAudioPlaying ?? false
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
}

extension AudioUserPlaylistDeatilsViewController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return 2
        } else if section == 1 {
            return self.multipartViewModel.playListArray.count
        } else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        let screenHeight = UIScreen.main.bounds.size.height
        let navigationBarHeight = self.navigationController?.navigationBar.frame.height ?? 0
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        let tabBarHeight = self.tabBarController?.tabBar.frame.height ?? 0
        
        if indexPath.section == 0{
            if indexPath.row == 0 {
                return UIScreen.main.bounds.size.width * 9/16
            } else if indexPath.row == 1 {
                return UITableView.automaticDimension
            }
        } else if indexPath.section == 1 {
            if self.multipartViewModel.playListArray.count == 0 {
                return 0
            } else {
                return 80
            }
        } else if indexPath.section == 2 {
            if self.multipartViewModel.playListArray.count == 0 {
                // Calculate the remaining height
                let section0Row0Height = UIScreen.main.bounds.size.width * 9/16
                let section0Row1Height: CGFloat = 100
                let section1Height: CGFloat = self.multipartViewModel.playListArray.count == 0 ? 0 : CGFloat(self.multipartViewModel.playListArray.count * 80)
                let usedHeight = section0Row0Height + section0Row1Height + section1Height + navigationBarHeight + statusBarHeight + tabBarHeight
                let remainingHeight = screenHeight - usedHeight
                
                return max(remainingHeight, 0) // Ensure non-negative height
            } else {
                return 0
            }
        }
        return 44.0
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell = UITableViewCell()
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                return self.configHeaderCell(tableView, cellForRowAt: indexPath)
            } else if indexPath.row == 1 {
                return self.configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
            }
        } else if indexPath.section == 1 {
            return self.configSeasonTableCell(tableView, cellForRowAt: indexPath)
        } else if indexPath.section == 2 {
            return self.configAddToPlaylistActionCell(tableView, cellForRowAt: indexPath)
        }
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 {
            return setUpSectionHeader()
        } else {
            return UIView()
        }
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if tableView == self.tableView {
            self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid
            if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
                self.appD.pipFromBackground = false
                playerViewController.maximize_Player = false
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
            if indexPath.section == 1 {
                if Reachability.isConnectedToNetwork() == true {
                    self.childClickAction(indexValue: indexPath.row)
                    if self.multipartViewModel.playListArray[indexPath.row].audioDetails == nil {
                        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    } else {
                        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: indexPath.row, isPlayList: 1)
                        self.multipartViewModel.playEndLevelAudioContent(content: self.episodeContentList?.childContent ?? [ContentList](), index: indexPath.row)
                    }
                    
                }
            }
        }
    }
    
    //MARK: Header Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
            let contentListingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTENT_LISTING_VIEW_CONTROLLER) as! PhoenixContentListingViewController
            contentListingVC.permalink = sender.accessibilityLabel
            contentListingVC.call = "2"
            contentListingVC.titleName = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            contentListingVC.modalPresentationStyle = .fullScreen
            self.navigationController?.pushViewController(contentListingVC, animated: true)
        }
    }
    
    func setUpSectionHeader(title:String, isButtonShowing: Bool) -> UIView? {
        let headerView = UIView()
        let headerButton = UIButton()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        headerView.addSubview(headerButton)
        headerView.addSubview(headerLabel)
        headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 12, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        headerLabel.font = UIFont.lblHeader()
        if UIDevice.current.userInterfaceIdiom == .pad{
            headerLabel.font = UIFont.lblHeader().withSize(20)
        } else {
            headerLabel.font = UIFont.lblHeader().withSize(14)
        }
        headerLabel.text = title
        headerButton.accessibilityLabel = self.permalink
        headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
        headerButton.clipsToBounds = true
        headerButton.backgroundColor = UIColor.clear
        headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
        //View All Button Icon Image
        let viewAllOriginalImg = UIImage(named: "Icon_viewall")
        let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
        headerButton.setImage(viewAllTintedImage , for: .normal)
        headerButton.tintColor = UIColor.textColor()
        headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        headerButton.imageView?.contentMode = .scaleAspectFill
        headerButton.isHidden = isButtonShowing
        headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
        return headerView
    }
    
    func setUpSectionHeader() -> UIView?{
        self.seasonButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.TRACKS), for: .normal)
        self.seasonButton.setTitleColor(UIColor.textColor(), for: .normal)
        self.seasonButton.titleLabel?.font = UIFont.lblBold().withSize(15)
        self.seasonButton.imageView?.isHidden = true
        self.seasonHeaderView.backgroundColor = UIColor.appbackgroundColor()
        self.viewMoreButton.tintColor = UIColor.buttonColor()
        setViewAllButton()
        return self.seasonHeaderView
    }
    
    func setViewAllButton(){
        self.viewMoreButton.setTitle("", for: .normal)
        let viewAllOriginalImg = UIImage(named: "Icon_viewall")
        let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
        self.viewMoreButton.setImage(viewAllTintedImage, for: .normal)
        self.viewMoreButton.semanticContentAttribute = .forceRightToLeft
        self.viewMoreButton.tintColor = UIColor.textColor()
        let padding: CGFloat = 20.0
        let imageWidth = viewAllTintedImage?.size.width ?? 0
        let buttonWidth = self.viewMoreButton.bounds.width
        let leftInset = buttonWidth - imageWidth - padding
        let inset = UIEdgeInsets(top: 0, left: leftInset, bottom: 0, right: 0)
        self.viewMoreButton.imageEdgeInsets = inset
        self.viewMoreButton.imageView?.contentMode = .scaleAspectFill
        self.viewMoreButton.setTitleColor(UIColor.buttonColor(), for: .normal)
        self.viewMoreButton.titleLabel?.font = UIFont.lblBold().withSize(15)
        self.viewMoreButton.isHidden = self.multipartViewModel.playListArray.count < 6
        self.viewMoreButton.addTarget(self, action: #selector(self.viewAllButtonAction(_:)), for: .touchUpInside)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 1 && self.multipartViewModel.playListArray.count > 0) {
            return 0.0
        }
        return 0.0
    }
    
    func childClickAction(indexValue: Int) {
        self.multipartViewModel.castDetails = self.multipartViewModel.playListArray[indexValue].castDetails ?? [CastDetails]()
        isLoadedFirst = true
        self.tableView.reloadData()
    }
    
    //MARK: - configHeaderCell
    func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAudioHeaderTableViewCell {
        let cell: PhoenixAudioHeaderTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, for: indexPath) as! PhoenixAudioHeaderTableViewCell
        cell.btnPlayNow.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.8))
        cell.btnPlayNow.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
        cell.btnPlayNow.isHidden = true
        if let data = self.episodeContentList?.childContent {
            if data.count > 0 {
                cell.btnPlayNow.isHidden = false
            }
        }
        cell.btnPlayNow.addTarget(self, action: #selector(playButtonAction), for: .touchUpInside)
        cell.btnPlayNow.tag = indexPath.row
        cell.btnSeasonName.isHidden = true
        
        cell.selectionStyle = .none
        cell.seasonName = self.seasonHeaderName
        cell.episodeName = self.episodeName
        
        cell.configure(showPolls: self.isPollShowing)
        cell.pollButton.addTarget(self, action: #selector(self.pollsButtonAction(_:)), for: .touchUpInside)

        
        if self.poster == "" {
            cell.audioPosterImage.image = nil
            cell.blurImageBackground.image = nil
            cell.audioDefaultImage.isHidden = false
            cell.audioDefaultImage.tintColor = .textColor()          
            cell.audioPosterImage.backgroundColor = .placeHolderColor()
            cell.audioDefaultImage.image = UIImage(named: "musicImageIcon")
            cell.audioDefaultImage.contentMode = .center
        } else {
            cell.audioDefaultImage.isHidden = true
            cell.setCustomImage(posterUrl: self.poster)
        }
        
        //MARK: Bulk Download
        cell.downloadButton.delegate = self
        cell.isHideDownloadBtn = (self.appD.isOfflineDownloadEnabled && isOnlySubscriptionEnabled() == true && self.episodeContentList?.childContent?.count ?? 0 > 0) ? false : true
        cell.downloadButton.setup(for: self.userPlaylistData?.playlistUuid, parentUuid: self.userPlaylistData?.playlistUuid, delegate: self, isChild: false)
    
        return cell
    }
    
    @objc func playButtonAction(sender : UIButton) {
        //MARK: Do not play audio if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if Reachability.isConnectedToNetwork() == true {
            if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
                self.appD.pipFromBackground = false
                playerViewController.maximize_Player = false
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
                
            }
            self.childClickAction(indexValue: self.currentSelectedSeason)
            self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid
            
            if self.episodeContentList?.childContent?[self.currentSelectedSeason].audioDetails == nil {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            } else {
                self.multipartViewModel.callFromVc = 0
                self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: 0, isPlayList: 1)
                self.multipartViewModel.playEndLevelAudioContent(content: self.episodeContentList?.childContent ?? [ContentList](), index: 0)
            }
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
            self.tableView.isScrollEnabled = false
            self.tableView.isUserInteractionEnabled = false
            ProgressIndicator.shared.hide()
        }
    }
    
    //MARK: - Config Details Cell
    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> MyPlaylistInfoDetailsTableViewCell {
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .MyPlaylistInfoDetailsTableViewCell, for: indexPath) as! MyPlaylistInfoDetailsTableViewCell
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.contentView.backgroundColor = .clear
        cell.albumNameTextLabel.text = self.albumName
        cell.albumDetailsTextLabel.text = self.albumCreationDate
        cell.videoInnerView.isHidden = true
        cell.innerView.isHidden = false
        cell.plusButton.addTarget(self, action: #selector(self.goToAudioAddPlaylistVC), for: .touchUpInside)
        if self.multipartViewModel.playListArray.count == 0 {
            cell.innerView.isHidden = true
        }
        
        cell.hideSettingsOption = true
        
        return cell
    }
    
    @objc func goToAudioAddPlaylistVC(){
        let vc = PlayListStoryboardManager.instantiateViewController(.AddToPlaylistViewController, from: .Playlist) as! AddToPlaylistViewController
        vc.searchType = 2
        vc.currentPlaylistUuid = self.playlistUuid
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func configAddToPlaylistActionCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> AddToPlaylistActionTableViewCell {
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .AddToPlaylistActionTableViewCell, for: indexPath) as! AddToPlaylistActionTableViewCell
        cell.backgroundColor = .clear
        cell.firstHeadingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LETS_START_BUILDING_PLAYLIST)
        cell.secondHeadingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_YOUR_FAVOURITE_SONGS)
        cell.addButton.addTarget(self, action: #selector(self.goToAudioAddPlaylistVC), for: .touchUpInside)
        return cell
    }
    
    //MARK: - Config Related Content Table Cell
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixRelatedContentTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixRelatedContentTableViewCell", for: indexPath) as! PhoenixRelatedContentTableViewCell
        cell.relatedContentList.removeAll()
        cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
        cell.relatedContentDelegate = self
        return cell
    }
    
    //MARK: - Season Table Cell
    func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsAudioTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, for: indexPath) as! PhoenixSeasonDetailsAudioTableViewCell
        cell.childContentDetails = self.multipartViewModel.playListArray[indexPath.row]
        //MARK: - To Do Equalizer
        if self.currentAudioPlayingUuid == self.multipartViewModel.playListArray[indexPath.row].contentUuid,
           self.multipartViewModel.playlistUuid == self.appD.playingPlaylistId {
            cell.audioOverlayImage.isHidden = false
            if self.isAudioPlaying == true {
                cell.audioEqualizerImage.isHidden = true
                cell.activityIndicator.startAnimating()
            } else {
                cell.audioEqualizerImage.isHidden = false
                cell.activityIndicator.stopAnimating()
            }
        } else {
            cell.audioEqualizerImage.isHidden = true
            cell.activityIndicator.stopAnimating()
            cell.audioOverlayImage.isHidden = true
        }
        
        //MARK: Download
        cell.btnDownload.delegate = self
        cell.btnDownload.tag = indexPath.row
        cell.btnDownload.movieStreamUniqueId = self.multipartViewModel.playListArray[indexPath.row].contentUuid
        if self.multipartViewModel.downloadButton != nil {
            self.multipartViewModel.downloadButton.delegate = self
        }
        self.multipartViewModel.downloadButton = cell.btnDownload
        cell.btnDownload.setup(for: self.multipartViewModel.playListArray[indexPath.row].contentUuid, parentUuid: self.userPlaylistData?.playlistUuid, delegate: self, isChild: true)
        
        if self.appD.isOfflineDownloadEnabled == true {
            cell.btnDownload.isHidden = false
            
            //Audio Live
            if self.multipartViewModel.playListArray[indexPath.row].audioDetails?.isFeed == true {
                cell.btnDownload.isHidden = true
            }
        } else {
            cell.btnDownload.isHidden = true
        }
        
        self.multipartViewModel.downloadButtons[self.multipartViewModel.playListArray[indexPath.row].contentUuid ?? ""] = cell.btnDownload
        
        //Btn Expand
        cell.btnExpand.isHidden = false
        cell.btnExpand.tag = indexPath.row
        cell.btnExpand.addTarget(self, action: #selector(self.menuButtonAction(sender:)), for: .touchUpInside)
        cell.btnExpand.tintColor = .textColor()
        
        cell.freeTagWidthConst.constant = 0
        return cell
    }
    
    @objc func menuButtonAction(sender: UIButton){
        let index = sender.tag
        let contentData = self.multipartViewModel.playListArray[index]
        let vc = PlayListStoryboardManager.instantiateViewController(.PlaylistActionSheetViewController, from: .Playlist) as! PlaylistActionSheetViewController
        vc.contentType = 2
        vc.contentUuid = contentData.contentUuid ?? ""
        vc.contentList = contentData
        vc.delegate = self
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }
}


//MARK: - NoInternet
extension  AudioUserPlaylistDeatilsViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.tableView.isScrollEnabled = true
            self.tableView.isUserInteractionEnabled = true
            ProgressIndicator.shared.hide()
            //Shimmer
            shimmer = AodMultiPartShimmer(frame: self.view.bounds)
            self.view.addSubview(shimmer)
            self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "") { succeeded in
                if succeeded {
                    self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                }
            }
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}

//MARK: - Audio Delegates
extension AudioUserPlaylistDeatilsViewController : PhoenixAudioPlayerDelegate {
    func isAudioPlaying(status: Bool) {
        if status == true {
            self.isAudioPlaying = true
            self.appD.isAudioPlaying = true
        } else {
            self.isAudioPlaying = false
            self.appD.isAudioPlaying = false
        }
        self.currentAudioPlayingUuid = self.appD.currentAudioPlayingId
        self.tableView.reloadData()
    }
    
    @objc private func handleAdHideNotification(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let isAdShowing = userInfo["isAdShowing"] as? Bool {
            print("Ad Player was hidden. Manually closed: \(isAdShowing)")
            
            if isAdShowing {
                DispatchQueue.main.async {
                    self.hidePollSheetView()
                    self.isPollShowing = false
                }
            } else {
                self.showHidePollButton()
            }
            
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
    }
    
    func isAudioAdsPlaying(status: Bool) {
       
    }
    
    @objc private func handleAudioPlaybackEnd(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let status = userInfo["status"] as? Bool else {
            return
        }

        print("🎧 Audio Playback Ended. Status: \(status)")

        if status {
            if self.isPollViewShowing {
                DispatchQueue.main.async {
                    if let _ = self.pollInnerView {
                        self.hidePollView()
                    } else {
                        if let pollView = self.view.viewWithTag(9999) {
                            pollView.removeFromSuperview()
                        }
                    }
                }
            }
            
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        } else {
            // Playback stopped or interrupted
        }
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
        self.isPollShowing = (isLoggedIn && isPollEnabled && hasPollData)
    }
    
    func audioMiniClosed(playerStatus: Bool) {
      self.tableviewBottomConst.constant = 0
        if playerStatus == true {
            self.currentAudioPlayingUuid = ""
            self.appD.currentAudioPlayingId = ""
            self.appD.isAudioPlaying = false
            if self.isPollViewShowing == true {
                self.hidePollView()
            }
            self.isPollShowing = false
            self.tableView.reloadData()
        }
    }
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        self.appD.currentAudioPlayingId = audioUuid
        self.currentAudioPlayingUuid = audioUuid
        
        if self.isPollViewShowing {
            DispatchQueue.main.async {
                if let _ = self.pollInnerView {
                    self.hidePollView()
                } else {
                    if let pollView = self.view.viewWithTag(9999) {
                        pollView.removeFromSuperview()
                    }
                }
            }
        }
        
        if let matchedContent =  self.multipartViewModel.playListArray.first(where: { $0.contentUuid == audioUuid }) {
            print("Matched content found: \(matchedContent)")
            
            //Fetch Polls
            self.fetchCategorySubPolls(contentData: matchedContent)
            
        } else {
            print("No matching content found for UUID: \(audioUuid)")
        }
    }
}


extension AudioUserPlaylistDeatilsViewController : PhoenixAudioViewAllDelegate, RelatedContentDelegate {
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.topViewController() != destination{
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
    
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        self.multipartViewModel.playEndLevelChild(content: content)
    }
    
    func goToMultipartAudioDetailsPage(indexValue: Int) {
        self.multipartViewModel.castDetails = self.multipartViewModel.playListArray[indexValue].castDetails ?? [CastDetails]()
        isLoadedFirst = true
        if let cell = self.tableView.cellForRow(at: IndexPath(item: 2, section: 0)) as? PhoenixSeasonDetailsTableViewCell{
            cell.seasonEpisodeCollectionView.scrollToItem(at: IndexPath(item: indexValue, section: 0), at: .left, animated: true)
        }
        self.tableView.reloadData()
    }
}

extension AudioUserPlaylistDeatilsViewController: SelectContentType {
    func selectedType(type: Int, contentUuid: String) {
        //Add to Other Playlist
        if type == 1 {
            let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
            vc.contentUuid = contentUuid
            vc.isComingFromPlayerVc = false
            vc.selectedPlaylistType = 2
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else if type == 2{
            
            /*
             if self.currentAudioPlayingUuid == contentUuid {
                 self.stopCurrentPlayer()
             }
             */
            
            self.playlistViewModel.removedPlaylistContent(playlistUuid: self.permalink ?? "", playlistItems: [contentUuid])
        } else {
            self.shareContent(isparent: false, contentuuid: contentUuid)
        }
    }
}



extension AudioUserPlaylistDeatilsViewController : PollViewDelegate {
    func setUpPollView() {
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
            pollInnerView.bottomAnchor.constraint(equalTo: parentView.bottomAnchor, constant: -65)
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
                self.isPollViewShowing = false
                self.pollInnerView.isHidden = true
                
                // Remove items where isResultUpdated is true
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
                self.isPollViewShowing = false
                self.pollInnerView.isHidden = true
                
                // Remove items where isResultUpdated is true
                self.pollsViewModel.newPollData.removeAll { $0.isResultUpdated == true }
                
                //Hide Poll CTA
                if self.pollsViewModel.newPollData.count > 0 {
                    self.isPollShowing = true
                } else {
                    self.isPollShowing = false
                }
                
                DispatchQueue.main.async {
                    self.pollInnerView.pollTableView.reloadData()
                }
            }
        }
    }
    
    func closePollView(isAllPollSubmitted: Bool) {
        self.hidePollSheetView()
        if isAllPollSubmitted {
            self.isPollShowing = false
        } else {
            self.isPollShowing = true
        }
        
        DispatchQueue.main.async {
            self.tableView.reloadData()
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
                            self.tableView.reloadData()
                        }
                    }
                } else {
                    self.isPollShowing = false
                }
            } else {
                self.isPollShowing = false
            }
        }
        
        DispatchQueue.main.async {
            guard let pollInnerView = self.pollInnerView else { return }
            pollInnerView.pollTableView.reloadData()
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
    
    @objc func pollsButtonAction(_ sender: UIButton){
        if self.isPollViewShowing {
            return
        }
        
        self.showPollView()
    }
}

//MARK: - Download
extension AudioUserPlaylistDeatilsViewController: MuviDownloadManagerDelegate {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        if self.userPlaylistData?.playlistUuid == content.contentDetails?.contentParentUuid {
            if let downloadIndex = self.multipartViewModel.playListArray.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}) {
                let downloadIndexPath = IndexPath(row: downloadIndex, section: 1)
                
                // Update UI only when the progress changes by 1% (or a threshold you choose)
                if (progress == 1.0 || progress - self.lastReportedProgress >= 0.01) {  // Update for every 1% change
                    self.lastReportedProgress = progress
                   
                    DispatchQueue.main.async {
                        if let cell = self.tableView.cellForRow(at: downloadIndexPath) as? PhoenixSeasonDetailsAudioTableViewCell {
                            self.lastReportedProgress = (progress == 1.0) ? 0.0 : self.lastReportedProgress
                            cell.btnDownload.status = (progress == 1.0) ? .downloaded : .downloading
                            //self.tableView.reloadRows(at: [downloadIndexPath], with: .none)
                        }
                    }
                }
            }
        }
    }
}

extension AudioUserPlaylistDeatilsViewController: MuviDownloadButtonDelegate {
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            if self.isInternetAvailable {
                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                    if MuviTemplate.shared.activeTemplate == .Phoenix {
                        self.gotoPhoenixLoginPage()
                    } else {
                        self.gotoRaidenLoginPage()
                    }
                    return
                }
                
                if sender.isChild {
                    self.downloadPlaylistContent(index: sender.tag)
                }
                else {
                    ProgressIndicator.shared.show()
                        
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        self.bulkDownloadPlaylist()
                    }
                }
            }
           
            break
        case .downloading:
            break
        case .intermediate:
            break
        case .downloaded:
            break
        }
    }
    
    func downloadPlaylistContent(index: Int) {
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()

        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    self.gotoPhoenixLoginPage()
                } else {
                    self.gotoRaidenLoginPage()
                }
                return
            }
            
            self.isDownloadContentAuthorized(index: index, self.multipartViewModel.playListArray[index], self.userPlaylistData)
        }
    }
    
    func isDownloadContentAuthorized(index: Int, _ content: ContentList?, _ userplaylist: PlaylistItem?) {
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == content?.contentUuid && $0.contentDetails?.contentParentUuid == content?.contentParentUuid})
            if let downloadInex = currentDownloadIndex{
                let currentDownloadData = downloaddata[downloadInex]
                self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                let downloadContentData = self.setDownloadData(content, userplaylist)
                self.multipartViewModel.isDownloadClicked = true
                self.multipartViewModel.content_types_id = "2"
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
     
     func setDownloadData(_ content: ContentList?, _ userplaylist: PlaylistItem?) -> ContentDetailsEntityModel {
         self.multipartViewModel.childForDownload = content
         
         var downloadContent = ContentDetailsEntityModel()
         downloadContent.contentName = content?.contentName
         downloadContent.parentName = userplaylist?.playlistName
         downloadContent.permalink = content?.contentUuid
         downloadContent.contentLevel = 2
         downloadContent.contentParentUuid = userplaylist?.playlistUuid ?? ""
         downloadContent.movieUniqueId = content?.contentUuid
         downloadContent.movieStreamUniqueId = content?.contentUuid
         downloadContent.parentPoster = self.poster
         downloadContent.isParent = (content?.contentLevel?.stringValue == "1") ? "2": "1"
         downloadContent.chromeCastPoster = content?.posters?.mobileApps?[0].fileUrl
         downloadContent.parentBanner = self.poster
         downloadContent.parentStory = userplaylist?.playlistDescription ?? ""
         downloadContent.childName = content?.contentName
         downloadContent.childPoster = content?.posters?.mobileApps?[0].fileUrl
         downloadContent.childStory = content?.contentDesc
         downloadContent.contentTypesId = "\(String(describing: content?.contentAssetType ?? 0))"
         downloadContent.episodeNumber = userplaylist?.playlistUuid ?? ""
         downloadContent.contentRootParentUuid = userplaylist?.playlistUuid ?? ""
         downloadContent.bulkDownload = "false"
         downloadContent.addToQueue = true
         downloadContent.seasonName = userplaylist?.playlistName ?? ""
         downloadContent.seasonNumber = userplaylist?.playlistUuid ?? ""
         downloadContent.seasonPoster = self.poster
         downloadContent.castDetails = ContentSupport.shared.getSingerName(castDetails: content?.castDetails ?? [CastDetails]())
         downloadContent.isAdminPlaylist = false
         downloadContent.isUserPlaylist = true
         downloadContent.isContentParent = content?.contentLevel ?? 0
         downloadContent.contentCreatedBy = content?.contentCreatedBy
         downloadContent.uploadedUserType = content?.userType
         return downloadContent
     }
 }


extension AudioUserPlaylistDeatilsViewController {
  func shareContent(isparent: Bool = true, contentuuid: String = "") {
      
      DispatchQueue.main.async {
          if isparent {
              ProgressIndicator.shared.show()
              let deeplinkData = Deeplink(contentUuid: self.permalink,
                                          rootParentUuid: self.permalink,
                                          seasonUuid: "",
                                          structureUuid: self.structureUuid,
                                          isParent: "0",
                                          contentLevel: "",
                                          contentAssetType: "2",
                                          isPlaylist: "1",
                                          contentCreatedBy: self.contentCreatedBy,
                                          maturityRating: "\(self.episodeContentList?.maturityRating ?? 0)",
                                          userType: self.userType,
                                          contentName: self.contentName,
                                          contentPoster: self.poster)
              deeplinkData.shareContent(from: self)
              return
          }
          else {
              
              ProgressIndicator.shared.show()
              
              let selectContentData = self.multipartViewModel.playListArray.filter({$0.contentUuid == contentuuid})
              if selectContentData[0].rootParentUuid != selectContentData[0].contentUuid{
              let deeplinkData = Deeplink(contentUuid: contentuuid,
                                          rootParentUuid: selectContentData[0].rootParentUuid,
                                          seasonUuid: selectContentData[0].contentParentUuid,
                                          structureUuid: selectContentData[0].structureUuid,
                                          isParent: "\(selectContentData[0].isParent ?? 0)",
                                          contentLevel: "\(selectContentData[0].contentLevel ?? 0)",
                                          contentAssetType: "2",
                                          isPlaylist: "1",
                                          contentCreatedBy: selectContentData[0].contentCreatedBy,
                                          maturityRating: "\(selectContentData[0].maturityRating ?? 0)",
                                          userType: selectContentData[0].userType,
                                          contentName: selectContentData[0].contentName,
                                          contentPoster: selectContentData[0].posters?.mobileApps?[0].fileUrl ?? "")
                deeplinkData.shareContent(from: self)
             }else{
                let deeplinkData = Deeplink(contentUuid: contentuuid,
                                           rootParentUuid: selectContentData[0].rootParentUuid,
                                           seasonUuid: selectContentData[0].contentParentUuid,
                                           structureUuid: selectContentData[0].structureUuid,
                                           isParent: "\(selectContentData[0].isParent ?? 0)",
                                           contentLevel: "\(selectContentData[0].contentLevel ?? 0)",
                                           contentAssetType: "2",
                                           isPlaylist: "0",
                                           contentCreatedBy: selectContentData[0].contentCreatedBy,
                                           maturityRating: "\(selectContentData[0].maturityRating ?? 0)",
                                           userType: selectContentData[0].userType,
                                           contentName: selectContentData[0].contentName,
                                           contentPoster: selectContentData[0].posters?.mobileApps?[0].fileUrl ?? "")
               deeplinkData.shareContent(from: self)
             }
              return
          }
      }
  }
}

//MARK: - Bulk Download
extension AudioUserPlaylistDeatilsViewController {
    func bulkDownloadPlaylist() {
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()

        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    self.gotoPhoenixLoginPage()
                } else {
                    self.gotoRaidenLoginPage()
                }
                return
            }
        }
     
        self.fetchBulkDownloadData(allowedlevel: 2, userplaylist: self.userPlaylistData)
    }
    
    func fetchBulkDownloadData(frompayment: Bool = false, allowedlevel: Int, userplaylist: PlaylistItem?) {
        let sortedChild: [ContentList] = sortChildContents(childList: self.multipartViewModel.playListArray, contentType: 2) ?? []
            
        //Child with no video url
        guard sortedChild.count > 0 else {
            ProgressIndicator.shared.hide()
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING_NOT_SUPPORTED_FOR_THIS_CONTENT), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
        
        fetchNotDownloadContents(parentuuid: userplaylist?.playlistUuid ?? "", childList: sortedChild) { anyContentToDownload in
            guard anyContentToDownload.count > 0 else {
                ProgressIndicator.shared.hide()
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKS_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            
            self.bulkdownload.isBulkDownloadStartedModels(parentUUID: userplaylist?.playlistUuid ?? "", isPlaylist: true, totalchild: sortedChild.count) { isDownloaded in
                if isDownloaded {
                    self.bulkdownload.downloadStatusModels(parentUUID: userplaylist?.playlistUuid ?? "") { downloadstate in
                        ProgressIndicator.shared.hide()
                        
                        if downloadstate == 2 {
                            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKS_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                        }
                        else {
                            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKS_ARE_DOWNLOADING), backgroundColor: nil, messageColor: .toast_message_Color())
                        }
                    }
                }
                else {
                    //Child contents are available to download
                    self.bulkdownload.insertOrUpdateChildModels(parentUUID: userplaylist?.playlistUuid ?? "", totalChild: Double(sortedChild.count)) {
                        self.multipartViewModel.bulkDownloadForPlaylist(userplaylist: userplaylist, childlist: anyContentToDownload, totalchildcount: sortedChild.count, contenttype: 2, isAdminPlaylist: false, isUserPlaylist: true, userPlaylistPoster: self.poster)
                    }
                }
            }
        }
    }
    
    func showPaymentAlert(isbulkdownload: Bool = false) {
        ProgressIndicator.shared.hide()
        
        DispatchQueue.main.async {
            let alert:String = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
            let message:String = LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO)
            let okBtn:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
            let purchaseBtn:String = LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE)
            
            let alertController = UIAlertController(title: alert, message: message, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: purchaseBtn, style: .default, handler: { (alert: UIAlertAction!) in
                self.goToPaymentVc(data: "", isBulkDownload: isbulkdownload)
            }))
            
            
            let cancelAction = UIAlertAction(title: okBtn, style: .cancel) {  UIAlertAction in }
            alertController.addAction(cancelAction)
            self.present(alertController, animated: true, completion: nil)
        }
    }
}
