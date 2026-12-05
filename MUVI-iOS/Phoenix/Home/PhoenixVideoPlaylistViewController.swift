//
//  PhoenixVideoPlaylistViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 16/05/23.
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

class PhoenixVideoPlaylistViewController: UIViewController, AVPictureInPictureControllerDelegate {
    
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var videoPlaylistTableview: UITableView!
    
    //VARIABLES
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var headerHeight = CGFloat(0.0)
    var shimmer: VodMultiPartShimmer!
    var levelConfigHeading: LevelConfigData?
    var alertUtility = AlertUtility()
    var permalink: String?
    var structureUuid: String?
    var contentDesc = ""
    var contentName = ""
    let appD = UIApplication.shared.delegate as! AppDelegate
    var langChoose:String!
    var offset = 1
    var series_number:String! = ""
    var muvi_uniq_id:String = ""
    var poster = ""
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    
    //Video Details Variables
    var playerViewController = PhoenixPlayerViewController.shared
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
    
    let multipartViewModel = MultipartViewModel()
    var headerCell : PhoenixDetailsPageHeaderCell?
    //Button Sheet
    
    var seasonHeaderName : String = ""
    var seasonButtonTitle : String = ""
    var episodeName: String = ""
    var isLoadedFirst = false
    var selectedCellIndex : Int?
    var rootParentUuid = ""
    
    var hasResumed: Bool = false
    var showPlayButton: Bool = false
    var isResumeCalled: Bool = false
    
    var adminPlaylistData = AdminPlayListContentList()
    
    var episodeContentList : ParentContentList? {
        didSet {
            self.videoPlaylistTableview.reloadData()
        }
    }
    var selectedChildData : ContentList? {
        didSet {
            self.updateCategoriesArray()
        }
    }
    var currentVideoContentUuid: String? {
        didSet {
            self.videoPlaylistTableview.reloadData()
        }
    }
    var currentVideoName : String?
    var isEpisodeViewAll : Bool = false
    var isPaymentShow: Bool = false
    
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    var googleCastButton = GCKUICastButton()
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var categoriesArray: [String] = [String]()
    var bulkdownload = BulkDownload()
    
    //Live Chat
    private var chatInnerView: ChatView!
    var portraitConstraints: [NSLayoutConstraint] = []
    var landscapeConstraints: [NSLayoutConstraint] = []
    private let dimView = UIView()
    private let bottomSheet = UIView()
    private var isChatEnabled = false
    private var hasCalledChatAvailabilityAPI = false
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.changeStatusBarStyle()
        self.setUpNavigationBarMenu()
        self.setUpTableView()
        self.setUpCallBack()
        self.setUpPollView()
        self.setUpChatView()
        playerViewController.playerDelagte = self
        playerViewController.onChatTap = { [weak self] in
            print("Live button tapped")
            self?.showChatView()
        }
        self.isResumeCalled = false
        NotificationCenter.default.addObserver(self, selector: #selector(self.adError), name:Notification.Name(rawValue: "adError"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateCastButton), name:Notification.Name(rawValue: "update_cast"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.castMediaLoaded), name:Notification.Name(rawValue: "CastMediaLoded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateNowPlayingStatus), name:Notification.Name(rawValue: "now_playing"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.failedCastingMedia), name:Notification.Name(rawValue: "failed_cast"), object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if self.headerCell != nil{
            self.embedMuviPlayer(headerCell!)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        disableIQKeyboardManager()

        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.setChromeCast()
        self.appD.allowRotate = false
        self.isEpisodeViewAll = false
        
        if self.playerViewController.isComingFromPIP {
            self.updateChatAvailability(for: self.appD.currentVideoContentUuid)
        }
        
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
                    self.fetchBulkDownloadData(frompayment: true, allowedlevel: 2, adminplaylist: self.adminPlaylistData)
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
        
        ///self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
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
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        self.currentVideoContentUuid = self.appD.currentVideoContentUuid
        
        if self.appD.airplayConnected == true && isPaymentShow == true {
            let indexpath = IndexPath(row: 0, section: 0)
            let headerCell = videoPlaylistTableview.cellForRow(at: indexpath) as! PhoenixDetailsPageHeaderCell
            headerCell.headerImage.isHidden = false
            headerCell.playButton.isHidden = false
            headerCell.playButton.isUserInteractionEnabled = true
            self.playerViewController.isComingFromPIP = false
            self.currentVideoContentUuid = ""
            self.isPlaying = false
            self.playerViewController.playerView.isHidden = true
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        enableIQKeyboardManager()

        self.appD.loginPlay = false
        let indexpath = IndexPath(row: 0, section: 0)
        let headerCell = videoPlaylistTableview.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
        
        if self.appD.airplayConnected == true {
            self.isPlaying = true
            return
        }
        
        if self.isPlaying {
            self.playerViewController.playerView.isHidden = false
            headerCell?.headerImage.isHidden = true
            headerCell?.playButton.isHidden = true
            
            if self.playerViewController.isPreRollPlaying && self.playerViewController.adsManager?.adPlaybackInfo.isPlaying != true {
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                self.playerViewController.destroyAdsPlayer()
            }
            else {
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
        }
        self.playerViewController.playerView.isHidden = true
        // headerCell?.playButton.isHidden = false
        // headerCell?.headerImage.isHidden = false
        self.isPlaying = false
        self.appD.isPlayerPlaying = self.playerViewController.playerView.isPlaying
    }
    
    //MARK: - Table View Setup
    func setUpTableView(){
        self.setBackgroundColor()
        self.videoPlaylistTableview.delegate = self
        self.videoPlaylistTableview.dataSource = self
        self.videoPlaylistTableview.tableFooterView = UIView()
        self.videoPlaylistTableview.backgroundColor = UIColor.clear
        self.videoPlaylistTableview.separatorStyle = .none
        if #available(iOS 15.0, *) {
            videoPlaylistTableview.sectionHeaderTopPadding = 0
        }
        
        //Table header Cell // Player Cell
        self.videoPlaylistTableview.register(UINib(nibName: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL)
        
        // Content Info Table View Cell
        self.videoPlaylistTableview.register(UINib(nibName: "PhoenixDetailsPageInfoCell", bundle: nil), forCellReuseIdentifier: "PhoenixDetailsPageInfoCell")
        
        //Season Details Table View Cell
        self.videoPlaylistTableview.register(UINib(nibName: "PhoenixSeasonDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixSeasonDetailsTableViewCell")
        
        //Related Table View Cell
        self.videoPlaylistTableview.register(UINib(nibName: "PhoenixRelatedContentTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixRelatedContentTableViewCell")
        self.videoPlaylistTableview.register(ChatOverlayCell.self, forCellReuseIdentifier: ChatOverlayCell.identifier)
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
    
    @objc func adError(_ notification : Notification) {
        if let errorInfo = notification.userInfo as? [String: Any]{
            if let code = errorInfo["code"] as? String, let message = errorInfo["message"] as? String {
                self.view.makeToast(message: "\(code): \(message)", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
    }
    
    func showAirPlayAlert() {
        self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE))
    }
    
    //MARK: - Back Action
    @objc func backAction(){
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        //Close the Poll If Open First
        if self.playerViewController.isPollShowing == true {
            self.hidePollView()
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
    
    //MARK: - Initail Setup for the ViewController
    private func initialSetup(){
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.multipartViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
        UserDefaults.standard.set(true, forKey: "isSerialNumber")
        if Storage.fileExists("episodeDetails\(permalink ?? "")\(self.series_number ?? "")\(String(self.offset) )\(self.langChoose ?? "").json", in: .caches) {
            self.offset = UserDefaults.standard.integer(forKey: "episodeDetails\(permalink ?? "")\(self.appD.lang )")
        }
        //Shimmer
        shimmer = VodMultiPartShimmer(frame: self.view.bounds)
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
                self.videoPlaylistTableview.isHidden = true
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
        
        //SHOW NO DATA ALERT
        multipartViewModel.showNoDataAlert = { success, message in
            if !success {
                self.videoPlaylistTableview.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message, isPushed: true)
            }
        }
        
        self.multipartViewModel.setResumeDetails = { success in
            self.hasResumed = success
            self.showPlayButton = !success
            DispatchQueue.main.async {
                self.videoPlaylistTableview.reloadData()
            }
        }
        
        //SHOW INVALID ALERT
        multipartViewModel.showInvalidContentAlert = { success in
            if success {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
            }
        }
        
        //Go to YoutubePlayer
        multipartViewModel.gotoYoutubePlayer = { success in
            if success {
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                destination.thirdparty_url = self.videoData?.thirdparty_url
                navCon.modalPresentationStyle = .fullScreen
                self.present(navCon, animated: true, completion: nil)
            }
        }
        
        //Go to HTML player
        multipartViewModel.gotoHtmlPlayer = { success in
            if success {
                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                vc.titleNav = "HTML Player"
                vc.movieUrl = self.videoData?.thirdparty_url
                
                let navigationController = UINavigationController(rootViewController: vc)
                navigationController.modalPresentationStyle = .fullScreen
                self.present(navigationController, animated: true, completion: nil)
            }
        }
        
        //Go To PLayer
        multipartViewModel.gotoPlayerViewController = { success, data, code in
            if success {
                if data.videoUrl != ""{
                    self.currentVideoContentUuid = self.muvi_uniq_id
                    self.appD.currentVideoContentUuid = self.muvi_uniq_id
                    self.isPlaying = true
                    self.updateChatAvailability(for: self.selectedChildData?.contentUuid ?? self.muvi_uniq_id)
                    self.hidePlayButton = true
                    self.playerViewController.playerView.isHidden = false
                    self.playerViewController.muviPlayerData = data
                    self.playerViewController.contentName = self.currentVideoName ?? ""
                    self.playerViewController.muviPlayerData?.contentParentUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.muviPlayerData?.rootParentUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.isPlaylist = 1
                    self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.code = code
                    self.playerViewController.playerState = .play
                    self.playerViewController.isTrailer = false
                    self.playerViewController.isVideoAddon = false
                    self.isPaymentShow = false
                    //Custom data for medialog
                    self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                    self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                    self.playerViewController.customData.contentName = self.currentVideoName ?? ""
                    self.playerViewController.customData.contentCreatedBy = self.contentCreatedBy
                    self.playerViewController.customData.userType = self.userType
                    
                    self.playerViewController.initialPlayerSetup(
                        isAutoplay: self.multipartViewModel.isAutoPlay,
                        isPlaylist: true
                    )
                    self.playerViewController.playerState = .play
                    self.playerViewController.playerView.play()
                    self.videoPlaylistTableview.reloadData()
                    //self.videoPlaylistTableview.reloadRows(at: [IndexPath(row: 2, section: 0)], with: .none)
                } else{
                }
            }
        }
        
        //MARK: - Go To Video Player Controller
        // Adding code after impacted for view trailer
        multipartViewModel.playerViewControllerForVideo = { data in
            if data.videoUrl != ""{
                self.currentVideoContentUuid = self.muvi_uniq_id
                self.appD.currentVideoContentUuid = self.muvi_uniq_id
                self.isPlaying = true
                self.updateChatAvailability(for: self.selectedChildData?.contentUuid ?? self.muvi_uniq_id)
                self.hidePlayButton = true
                self.isPaymentShow = false
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = data.childContentName ?? ""
                self.playerViewController.muviPlayerData?.contentParentUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.muviPlayerData?.rootParentUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.isPlaylist = 1
                self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.isTrailer = false
                self.playerViewController.isVideoAddon = false
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = data.childContentName ?? ""
                self.playerViewController.customData.contentCreatedBy = self.contentCreatedBy
                self.playerViewController.customData.userType = self.userType
                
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
                
                self.playerViewController.playerState = .play
                self.playerViewController.initialPlayerSetup(
                    isAutoplay: self.multipartViewModel.isAutoPlay,
                    isPlaylist: true
                )
                self.playerViewController.playerState = .play
                self.playerViewController.playerView.play()
                self.videoPlaylistTableview.reloadData()
                //self.videoPlaylistTableview.reloadRows(at: [IndexPath(row: 2, section: 0)], with: .none)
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
            DispatchQueue.main.async {
                self.videoPlaylistTableview.reloadData()
            }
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
                viewcontroller.customData.contentCreatedBy = self.contentCreatedBy
                viewcontroller.customData.userType = self.userType
                
                self.appD.mediaCustomData = viewcontroller.customData
                
                let def = UserDefaults.standard
                def.setValue("Yes", forKey: "showMini")
                def.synchronize()
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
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
                self.videoPlaylistTableview.isScrollEnabled = false
                self.videoPlaylistTableview.isUserInteractionEnabled = false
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
            DispatchQueue.main.async {
                self.videoPlaylistTableview.reloadData()
            }
        }
        
        multipartViewModel.stopVideoPlayer = { success, isautoplay in
            if isautoplay {
                self.playerViewController.showPlayerControllers = true
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: false, isPlaylist: true, playPreRollAd: false)
                return
            }
            
            self.stopCurrentPlayer()
        }
        
        multipartViewModel.updateDownloadUI = { contentUuid, success in
            if success {
                for case let tableCell as PhoenixSeasonDetailsTableViewCell in self.videoPlaylistTableview.visibleCells {
                    guard let collectionView = tableCell.seasonEpisodeCollectionView else { continue }
                    
                    for case let episodeCell as PhoenixEpisodeCollectionViewCell in collectionView.visibleCells {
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
    
    //MARK: - Go to Login
    func gotoLoginPage(){
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    
    //MARK: - Go to Payment VC
    func goToPaymentVc(data: String, isBulkDownload: Bool = false){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.page = data
        paymentVc.isMultipartContent = true
        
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
        
        
        let indexpath = IndexPath(row: 0, section: 0)
        
        guard let headerCell = videoPlaylistTableview.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
        else{
            return
        }
        headerCell.headerImage.isHidden = false
        headerCell.playButton.isHidden = false
        headerCell.playButton.isUserInteractionEnabled = true
        self.playerViewController.isComingFromPIP = false
        self.currentVideoContentUuid = ""
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        self.hidePollView()
        self.appD.currentVideoContentUuid = ""
        self.showPlayButton = true
        if let data = self.episodeContentList?.childContent {
            if data.count > 0 {
                self.hidePlayButton = false
                self.selectedChildData = data.first
            }
        }
        if isFullScreen{
            isFullScreen = false
            self.videoPlaylistTableview.beginUpdates()
            self.videoPlaylistTableview.endUpdates()
            self.videoPlaylistTableview.layoutIfNeeded()
            playerViewController.updatePollButtonConstraints(isFullView: false)
            playerViewController.updateFastForwardButtonConstraints(isFullView: false)
            fullScreenClosedSetup()
        }
        DispatchQueue.main.async {
            self.videoPlaylistTableview.reloadData()
        }
        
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
        DispatchQueue.main.async {
            self.videoPlaylistTableview.contentOffset = CGPoint(x:0.0, y:-20.0)
            self.navigationController?.setNavigationBarHidden(false, animated: false)
            self.videoPlaylistTableview.isScrollEnabled = true
            self.view.backgroundColor = UIColor.appbackgroundColor()
            self.appD.restrictRotation = .portrait
            UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
            self.videoPlaylistTableview.reloadData()
            self.updatePollViewConstratints(isLandscape: false)
            self.updateChatViewConstraints(isLandscape: false)
            self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
        }
    }
    
    //MARK: - Player Full Screen Set
    func fullScreenStartSetup(){
        DispatchQueue.main.async {
            self.videoPlaylistTableview.contentOffset = CGPoint(x:0.0, y:0.0)
            self.navigationController?.setNavigationBarHidden(true, animated: false)
            self.videoPlaylistTableview.isScrollEnabled = false
            self.view.backgroundColor = UIColor.appbackgroundColor()
            self.appD.restrictRotation = .landscape
            UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
            self.videoPlaylistTableview.beginUpdates()
            self.videoPlaylistTableview.endUpdates()
            self.videoPlaylistTableview.layoutIfNeeded()
            self.videoPlaylistTableview.reloadData()
            self.updatePollViewConstratints(isLandscape: true)
            self.updateChatViewConstraints(isLandscape: true)
            self.playerViewController.updateFastForwardButtonConstraints(isFullView: true)
        }
        //self.videoPlaylistTableview.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    }
}


//MARK: - No Internet Delegate and Header Cell Delegate
extension PhoenixVideoPlaylistViewController : NoInternetConnectionViewDelegate, PhoenixHeaderCellDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.videoPlaylistTableview.isScrollEnabled = true
            self.videoPlaylistTableview.isUserInteractionEnabled = true
            //Shimmer View
            shimmer = VodMultiPartShimmer(frame: self.view.bounds)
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
    
    func updateTableView(noImage: Bool) {
        
    }
    func updateTableView() {
        self.headerHeight = UITableView.automaticDimension
        self.videoPlaylistTableview.reloadData()
        //self.videoPlaylistTableview.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    }
}

//MARK: - Related Content Delegate
extension PhoenixVideoPlaylistViewController : RelatedContentDelegate {
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        self.multipartViewModel.playEndLevelChild(content: content)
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
}

//MARK: - Table View Delegate and Data Source
extension PhoenixVideoPlaylistViewController : UITableViewDelegate, UITableViewDataSource {
    private var shouldShowInlineChat: Bool {
        return selectedChildData?.videoDetails?.isLiveFeed == true && isChatEnabled
    }
    
    private func isInlineChatIndexPath(_ indexPath: IndexPath) -> Bool {
        return indexPath.section == 0 && shouldShowInlineChat && indexPath.row == 2
    }
    
    private func playlistContentRow(for indexPath: IndexPath) -> Int {
        guard indexPath.section == 0, shouldShowInlineChat, indexPath.row > 2 else {
            return indexPath.row
        }
        return indexPath.row - 1
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return shouldShowInlineChat ? 4 : 3
        } else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerButton = UIButton()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        headerView.addSubview(headerButton)
        headerView.addSubview(headerLabel)
        headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 12, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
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
        headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
        //View All Button Icon Image
        let viewAllOriginalImg = UIImage(named: "Icon_viewall")
        let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
        headerButton.setImage(viewAllTintedImage , for: .normal)
        headerButton.tintColor = UIColor.textColor()
        headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
        headerButton.imageView?.contentMode = .scaleAspectFill
        if section == 1 {
            if self.multipartViewModel.relatedcontent_total_count > self.multipartViewModel.relatedcontent_array_Vod.count {
                headerButton.isHidden = false
            } else {
                headerButton.isHidden = true
            }
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
        }
        headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 1 && self.multipartViewModel.relatedcontent_array_Vod.count > 0){
            return 44.0
        } else {
            return 0.0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            if isInlineChatIndexPath(indexPath) {
                return UITableView.automaticDimension
            }
            let contentRow = playlistContentRow(for: indexPath)
            if contentRow == 0 {
                if isFullScreen {
                    return UIScreen.main.bounds.size.height
                }else{
                    return UIScreen.main.bounds.size.width * 9/16
                }
            } else if contentRow == 1 {
                return UITableView.automaticDimension
            } else if contentRow == 2 {
                if let data = self.episodeContentList?.childContent {
                    if data.count > 0 {
                        if let imageUrl = self.episodeContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl, imageUrl != "" {
                            if let cellSize = CellSize.shared.cellSizeEpisodeVideo {
                                let height : CGFloat = cellSize.height
                                return height + 60
                            } else{
                                let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.episodeContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? "")
                                let height : CGFloat = cellSize.height
                                return height + 60
                            }
                        } else {
                            let cellSize = CellSize.shared.getPortrateCellSize()
                            let height : CGFloat = cellSize.height
                            return height + 60
                        }
                    }
                } else {
                    return 0
                }
            }
        } else if indexPath.section == 1 {
            if self.multipartViewModel.relatedcontent_array_Vod.count == 0 {
                return 0
            } else {
                if self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
                    let cellSize = CellSize.shared.getPortrateCellSize()
                    let height : CGFloat = cellSize.height
                    return height + 45
                } else {
                    if let cellSize = CellSize.shared.cellSizeRelatedContent{
                        let height : CGFloat = cellSize.height
                        return height + 45
                    }else{
                        let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
                        let height : CGFloat = cellSize.height
                        return height + 45
                    }
                }
            }
        }
        return .zero
    }
    
    //Height of Playlist Contents
    func cellHeightForEpisode(cellSize:CGSize) -> CGFloat{
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 2.5
        let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
        return (cellWidth * 1.5) + 50
    }
    
    //MARK: - configHeaderCell
    func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageHeaderCell {
        let cell: PhoenixDetailsPageHeaderCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, for: indexPath) as! PhoenixDetailsPageHeaderCell
        self.headerCell = cell
        self.embedMuviPlayer(cell)
        cell.delegate = self
        cell.btnWatchNow.isHidden = true
        cell.selectionStyle = .none
        if let data = self.episodeContentList?.childContent {
            if data.count > 0 && showPlayButton {
                cell.playButton.isHidden  = self.isPlaying ? true : false
                cell.playButton.isHidden = hidePlayButton
                cell.playButton.addTarget(self, action: #selector(self.goView), for: .touchUpInside)
            } else {
                cell.playButton.isHidden = true
            }
        } else {
            cell.playButton.isHidden = true
        }
        cell.headerImage.isHidden = self.isPlaying ? true:false
        cell.gradientOverlay.isHidden = self.isPlaying ? true:false
        cell.contentView.backgroundColor = UIColor.appbackgroundColor()
        if self.poster != ""{
            cell.setCustomImage(posterUrl: self.poster)
        }
        else{
            cell.headerImage.image = UIImage(named: "no_image")
        }
        cell.btnSeasonName.isHidden = true
        cell.seasonName = self.seasonHeaderName
        cell.episodeName = self.episodeName
        return cell
    }
    
    // MARK:  - Player View Embedded on Header Cell
    func embedMuviPlayer(_ headerCell: PhoenixDetailsPageHeaderCell) {
        playerViewController.didMove(toParent: self)
        
        //      //Ad Integration
        //      if playerViewController.adPlayingInPip == true && self.muvi_uniq_id == playerViewController.playingContentId && playerViewController.isComingFromPIP && playerViewController.adIsPlaying {
        //          playerViewController.adsViewController.removeFromParent()
        //          headerCell.addSubview(playerViewController.adsViewController.view)
        //          playerViewController.adsViewController.view.frame = headerCell.bounds
        //          playerViewController.avPlayerLayerForAd.frame = playerViewController.adsViewController.view.frame
        //          playerViewController.adsViewController.view.layer.addSublayer(playerViewController.avPlayerLayerForAd)
        //      }
        //      else if playerViewController.adPlayingInPip == true {
        headerCell.addSubview(playerViewController.playerView)
        //      }
        //      else {
        //          playerViewController.adsViewController.view.removeFromSuperview()
        //          playerViewController.adsViewController.removeFromParent()
        //          headerCell.addSubview(playerViewController.playerView)
        //      }
        //
        
        playerViewController.fromvc = "playlistvc"
        self.addChild(self.playerViewController)
        
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || self.isPlaying ? false : true
        playerViewController.playerView.frame = headerCell.bounds
        playerViewController.playerView.bringSubviewToFront(headerCell)
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.currentVideoName ?? "", isHidde: !isFullScreen)
        playerViewController.phoenixVideoPlaylistPage = self
        
        if playerViewController.isComingFromPIP {
            headerCell.headerImage.isHidden = true
            playerViewController.playerView.isHidden = false
            
            if playerViewController.isAdPlaying {
                headerCell.playButton.isUserInteractionEnabled = false
                
                if !(playerViewController.adsManager?.adPlaybackInfo.isPlaying ?? false) {
                    playerViewController.adsManager?.resume()
                }
            }
            else {
                //Player should pause on maximize if pip is paused
                if playerViewController.playerView.isPlaying {
                    playerViewController.playerView.player.play()
                } else {
                    playerViewController.playerView.player.pause()
                }
            }
        }
        
        if isFullScreen{
            resizePlayer()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        resizePlayer()
    }

    //MARK: - Resize the Player View
    func resizePlayer() {
        let indexpath = IndexPath(row: 0, section: 0)

        guard let headerCell = videoPlaylistTableview.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell else {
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
    
    //MARK: - Config Details Cell
    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageInfoCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixDetailsPageInfoCell", for: indexPath) as! PhoenixDetailsPageInfoCell
        cell.stackLiveView.isHidden = true
        // Playlists do not show release, genre or rating metadata.
        // Hide the arranged container so it does not reserve vertical space.
        cell.stackReleaseRatingGernerStackView.isHidden = true

        cell.btnRating.setTitle(" \(0.0) ", for: .normal)
        cell.btnRating.isHidden = true
        cell.btnAddRating.setTitle(" \(LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_RATING))", for: .normal)
        cell.btnAddRating.isHidden = true
        cell.btnType.setTitle(" \("Comedy, Drama")", for: .normal)
        cell.btnType.isHidden = true
        cell.stackTypeRating.isHidden = true
        cell.stackRating.isHidden = true
        
        cell.lblReleaseYear.text = " • \("2021-2022")"
        cell.lblReleaseYear.isHidden = true
        
        cell.viewAddToList.isHidden = true
        
        // Share
        cell.viewShare.isHidden = false
        cell.btnShare.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
        
        cell.viewFavourite.isHidden = true
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            cell.lblTitle.font = UIFont.lblBold().withSize(20)
        }
        cell.trailerButton.isHidden   = true
        cell.btnMaturityRating.isHidden = true
        cell.lblTitle.text = self.contentName.safeDisplay
        cell.lblTitle.font = UIFont.lblBold().withSize(20)
        cell.lblDescription.text = self.contentDesc.htmlToString.safeDisplay.trimmingCharacters(in: .whitespacesAndNewlines)
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        cell.lblDescription.font = UIFont.lblNormal().withSize(targetName == "Starrrt App" ? 17 : 13)
        if let text = cell.lblDescription.text, !text.isEmpty {
            cell.lblDescView.isHidden = false
            cell.lblDescBottomConstraint.constant = cell.lblDescription.numoflines ? 25 : 15
        } else {
            cell.lblDescView.isHidden = true
            cell.lblDescBottomConstraint.constant = 0.0
        }
        
        //MARK: Bulk Download
        cell.viewDownload.isHidden = (self.appD.isOfflineDownloadEnabled == true && isOnlySubscriptionEnabled() == true) ? false : true //store offline enabled
        cell.btnDownload.delegate = self
        cell.btnDownload.tag = indexPath.row
        cell.btnDownload.setup(for: self.permalink, parentUuid: self.permalink, delegate: self, isChild: false)
        ///if self.multipartViewModel.downloadButton != nil { self.multipartViewModel.downloadButton.delegate = self}
        ///self.multipartViewModel.downloadButton = cell.btnDownload
        ///self.multipartViewModel.downloadButtons[self.permalink ?? ""] = cell.btnDownload
        
        if cell.viewDownload.isHidden, cell.viewShare.isHidden, cell.viewFavourite.isHidden, cell.viewAddToList.isHidden{
            cell.contentActionButtonsView.isHidden = true
        }else{
            cell.contentActionButtonsView.isHidden = false
        }
        cell.stackReleaseRating.isHidden = true
        
        if self.appD.targetName == "Red Eye Valley" || self.appD.targetName == "Sigma" {
            cell.viewDownload.isHidden = true
        }
        
        //Start Over
        cell.stackStartOver.isHidden = false
        if hasResumed {
            cell.stackStartOver.isHidden = false
        } else {
            cell.stackStartOver.isHidden = true
        }
        
        // Hide resume/startover, if playback started
        if playerViewController.playerView.isHidden == false {
            cell.stackStartOver.isHidden = true
        }
        
        cell.btnResume.addTarget(self, action: #selector(self.resumeCallBack(_:)), for: .touchUpInside)
        cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack(_:)), for: .touchUpInside)
        
        return cell
    }
    
    //MARK: - Config Related Content Table Cell
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixRelatedContentTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixRelatedContentTableViewCell", for: indexPath) as! PhoenixRelatedContentTableViewCell
        cell.relatedContentDelegate = self
        cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
        return cell
    }
    
    //MARK: - Season Table Cell
    func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixSeasonDetailsTableViewCell", for: indexPath) as! PhoenixSeasonDetailsTableViewCell
        cell.seasonName = self.seasonButtonTitle
        cell.totalEpisodeCount = self.episodeContentList?.childContent?.count ?? 0
        cell.isPlayListCell = true
        cell.ParentContentList = self.episodeContentList
        cell.episodeDelegate = self
        cell.seasonButton.tag = indexPath.row
        cell.seasonButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS), for: .normal)
        cell.currentPlayingVideoUuid = self.currentVideoContentUuid ?? ""
        cell.playlistID = self.permalink ?? ""
        cell.seasonButton.imageView?.isHidden = true
        cell.seasonButton.setImage(nil, for: .normal)
        cell.seasonButton.isUserInteractionEnabled = true
        cell.downloadDelegate = self
        cell.tableIndexPath = indexPath
        
        return cell
    }
    
    
    //MARK: Header Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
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
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell = UITableViewCell()
        if indexPath.section == 0 {
            if isInlineChatIndexPath(indexPath) {
                return self.configureChatCell(tableView, cellForRowAt: indexPath)
            }
            let contentRow = playlistContentRow(for: indexPath)
            if contentRow == 0 {
                return self.configHeaderCell(tableView, cellForRowAt: indexPath)
            } else if contentRow == 1 {
                return self.configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
            } else if contentRow == 2 {
                return self.configSeasonTableCell(tableView, cellForRowAt: indexPath)
            }
        } else if indexPath.section == 1 {
            return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
        }
        return cell
    }
}


//MARK: - MultipartContent Delegate for All Video Contents
extension PhoenixVideoPlaylistViewController : PhoenixMultiPartContentDelegate {
    //MARK: - Go to View All Episode Page or View all Playlist Contents
    func goToViewAllEpisodePage(episodeContentList: Muvi6APISDK.ParentContentList) {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixEpisodeViewAllViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EPISODE_VIEWALL_VIEWCONTROLLER) as! PhoenixEpisodeViewAllViewController
        viewController.episodeContentList = episodeContentList
        if let data = episodeContentList.childContent {
            viewController.dataAarray.append(contentsOf: data)
        }
        self.isEpisodeViewAll = true
        viewController.playlistID = self.permalink ?? ""
        viewController.isPlayListVc = 1
        viewController.currentVideoContentUuid = self.currentVideoContentUuid ?? ""
        viewController.adminPlaylistData = self.adminPlaylistData
        viewController.episodeViewAllDelegate = self
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    //MARK: - Child Click Action
    func childClickAction(indexValue: Int, isAutoPlay: Bool = false) {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
            Chromecast.shared.isPlaylist = false
        }
        else {
            Chromecast.shared.isPlaylist = true
        }
        if hasResumed {
            self.hasResumed = false
        }
        self.isParent = false
        multipartViewModel.contentUuid = ""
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
        appD.currentPlayingPlaylist =  self.permalink ?? ""
        self.goView(isAutoPlay, isFreeContent: selectedChildData?.isFreeContent ?? false)
        self.videoPlaylistTableview.reloadData()
    }
    
    //MARK: - Stop The Current Player ( Audio or Video )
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
    
    //MARK: - On Click Starts Here
    @objc func goView(_ isAutoPlay : Bool = false, isFreeContent : Bool = true){
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
            Chromecast.shared.isPlaylist = false
        }
        else {
            Chromecast.shared.isPlaylist = true
        }
        
        //Ad
        if isFreeContent {
            playerViewController.removeAdData()
        }
        playerViewController.pausePlayerInBackgrd = false
        
        if Reachability.isConnectedToNetwork() == true {
            if !(self.appD.pictureInPictureController.delegate is PhoenixPlayerViewController){
                if self.appD.isExpPictureInPicture {
                    playerViewController.setupPictureInPicture()
                } else {
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController = nil
                    } else {
                        if self.appD.pictureInPictureController != nil {
                            self.appD.pictureInPictureController = nil
                        }
                    }
                }
            }
            self.stopCurrentPlayer()
            self.appD.currentPlayingPlaylist = self.permalink ?? ""
            AudioPlayerManager.shared.pause()
            ContentSupport.shared.closeAudioPlayer()
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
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
            self.showPlayButton = false
            self.multipartViewModel.playEndLevelChild(content: self.selectedChildData ?? ContentList(), isAutoPlay: isAutoPlay)
            self.muvi_uniq_id = self.selectedChildData?.contentUuid ?? ""
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
            self.videoPlaylistTableview.isScrollEnabled = false
            self.videoPlaylistTableview.isUserInteractionEnabled = false
            ProgressIndicator.shared.hide()
        }
    }
}


extension PhoenixVideoPlaylistViewController : PhoenixEpisodeViewAllDelegate {
    func goToMultipartDetailsPage(indexValue: Int) {
        self.isParent = false
        appD.currentPlayingPlaylist =  self.permalink ?? ""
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
        /*
         if let cell = videoPlaylistTableview.cellForRow(at: IndexPath(item: 2, section: 0)) as? PhoenixSeasonDetailsTableViewCell{
         cell.seasonEpisodeCollectionView.scrollToItem(at: IndexPath(item: indexValue, section: 0), at: .left, animated: true)
         }
         */
        self.muvi_uniq_id = self.episodeContentList?.childContent?[indexValue].contentUuid ?? ""
        self.currentVideoContentUuid = ""
        self.appD.currentVideoContentUuid = ""
        self.goView()
        self.videoPlaylistTableview.reloadData()
    }
}


extension PhoenixVideoPlaylistViewController: PlayerDelegate{
    func pauseAd() {
        
    }
    
    func adPlayCompleted() {
        
    }
    
    //Polls
    func pollsButtonTapped(status: Bool) {
        if status == true {
            self.showPollView()
        }
    }
    
    func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool) {
        
        if let data = self.episodeContentList?.childContent {
            if self.appD.airplayConnected == true  && (data.count - 1) == self.selectedIndex {
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                self.playbackDidEnd()
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
        if let foundIndex = self.episodeContentList?.childContent?.firstIndex(where: { $0.contentUuid == media.content_uniq_id }) {
            guard media.isPurchased else {
                self.playerViewController.showPlayerControllers = true
                self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                self.view.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                if isAutoplay {
                    self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: media.isPurchased, isPlaylist: true, playPreRollAd: media.isPurchased)
                }
                self.playerViewController.playerView.player.pause()
                return
            }
            self.childClickAction(indexValue: foundIndex, isAutoPlay: isAutoplay)
        }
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
    
    
    
    func backButtonTabbed() {
        self.isFullScreen = false
        self.fullScreenClosedSetup()
        //self.navigationController?.popViewController(animated: true)
    }
    
    func fullscreenButtonTapped(isFullScreen:Bool,isVideoVertical:Bool,item:MuviPlayerItem?) {
        self.isFullScreen = isFullScreen
        /*if isVideoVertical{
         if isFullScreen{
         let playerViewSize = item?.presentationSize ?? .zero
         if (playerViewSize.height > playerViewSize.width){
         
         self.playerViewController.isVideoVertical = true
         self.playerViewController.initialPlayerHeight = self.playerViewController.scrnProtraitHeightConst * 0.65
         self.appD.restrictRotation = .portrait
         self.view.backgroundColor = UIColor.placeHolderColor()
         
         }else{
         self.playerViewController.isVideoVertical = false
         self.playerViewController.initialPlayerHeight = self.playerViewController.scrnProtraitHeightConst * 0.35
         self.appD.restrictRotation = .allButUpsideDown
         self.view.backgroundColor = UIColor.placeHolderColor()
         }
         //  self.playerViewContainerHeight.constant = self.playerViewController.initialPlayerHeight
         
         }
         else{
         self.isFullScreen = true
         //  self.playerViewContainerHeight.constant = UIScreen.main.bounds.height
         }
         }*/
        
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
        print("#####\(self.isFullScreen)")
    }
    
    func airPlayConnectionChanged(status: Bool) {
        if status == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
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
    
}

//MARK: - Chromecast
extension PhoenixVideoPlaylistViewController {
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
        
        self.playerViewController.isComingFromPIP = false
        self.currentVideoContentUuid = ""
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        if let data = self.episodeContentList?.childContent {
            if data.count > 0 {
                self.selectedChildData = data.first
            }
        }
        if isFullScreen{
            isFullScreen = false
            self.videoPlaylistTableview.beginUpdates()
            self.videoPlaylistTableview.endUpdates()
            self.videoPlaylistTableview.layoutIfNeeded()
            fullScreenClosedSetup()
        }
        self.appD.currentVideoContentUuid = ""
        self.videoPlaylistTableview.reloadData()
    }
    
}


extension PhoenixVideoPlaylistViewController : PollViewDelegate {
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

extension PhoenixVideoPlaylistViewController {
    private func updateCategoriesArray() {
        var combinedCategories: [String] = []
        
        if let categories = self.selectedChildData?.categories {
            combinedCategories = categories.compactMap { $0.categoryUuid }
        }
        
        self.categoriesArray = combinedCategories
    }
}

//MARK: - Share
extension PhoenixVideoPlaylistViewController {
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
                                            contentCreatedBy: self.contentCreatedBy,
                                            maturityRating: "\(self.episodeContentList?.maturityRating ?? 0)",
                                            userType: self.userType,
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


extension PhoenixVideoPlaylistViewController{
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
        
        goView(false, isFreeContent: selectedContent.isFreeContent ?? false)
        videoPlaylistTableview.reloadData()
    }
}

//MARK: - Download
extension PhoenixVideoPlaylistViewController: DownloadTableViewCellDelegate {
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
                
                if let cell = inCollection as? PhoenixEpisodeCollectionViewCell {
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

//MARK: - Bulk Download


extension PhoenixVideoPlaylistViewController: MuviDownloadManagerDelegate {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        let downloadIndexPath = IndexPath(row: 1, section: 0)
        
        DispatchQueue.main.async {
            if let cell = self.videoPlaylistTableview.cellForRow(at: downloadIndexPath) as? PhoenixDetailsPageInfoCell {
                cell.btnDownload.status = .downloaded
            }
        }
    }
}

extension PhoenixVideoPlaylistViewController: MuviDownloadButtonDelegate {
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            if self.isInternetAvailable {
                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                    self.gotoLoginPage()
                    return
                }
                
                if !sender.isChild {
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
}

extension PhoenixVideoPlaylistViewController {
    func bulkDownloadPlaylist() {
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()
        
        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                self.gotoLoginPage()
                return
            }
        }
        
        self.fetchBulkDownloadData(allowedlevel: 2, adminplaylist: self.adminPlaylistData)
    }
    
    func fetchBulkDownloadData(frompayment: Bool = false, allowedlevel: Int, adminplaylist: AdminPlayListContentList) {
        let sortedChild: [ContentList] = sortChildContents(childList: self.episodeContentList?.childContent ?? [], contentType: 1) ?? []
        
        //Child with no video url
        guard sortedChild.count > 0 else {
            ProgressIndicator.shared.hide()
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_EPISODES_TO_DOWNLOAD), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
        
        fetchNotDownloadContents(parentuuid: adminplaylist.contentUuid ?? "", childList: sortedChild) { anyContentToDownload in
            guard anyContentToDownload.count > 0 else {
                ProgressIndicator.shared.hide()
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            
            self.bulkdownload.isBulkDownloadStartedModels(parentUUID: adminplaylist.contentUuid ?? "", isPlaylist: true, totalchild: sortedChild.count) { isDownloaded in
                if isDownloaded {
                    self.bulkdownload.downloadStatusModels(parentUUID: adminplaylist.contentUuid ?? "") { downloadstate in
                        ProgressIndicator.shared.hide()
                        
                        if downloadstate == 2 {
                            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                        }
                        else {
                            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_ARE_DOWNLOADING), backgroundColor: nil, messageColor: .toast_message_Color())
                        }
                    }
                }
                else {
                    //Child contents are available to download
                    self.bulkdownload.insertOrUpdateChildModels(parentUUID: adminplaylist.contentUuid ?? "", totalChild: Double(sortedChild.count)) {
                        self.multipartViewModel.bulkDownloadForPlaylist(adminplaylist: adminplaylist, childlist: anyContentToDownload, totalchildcount: sortedChild.count, contenttype: 1, isAdminPlaylist: true, isUserPlaylist: false)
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

//MARK: - Live Chat
extension PhoenixVideoPlaylistViewController : ChatViewDelegate {
    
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
                self.videoPlaylistTableview.reloadData()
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
