//
//  VideoUserPlaylistDetailsViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 11/06/24.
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

class VideoUserPlaylistDetailsViewController: UIViewController , AVPictureInPictureControllerDelegate {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var videoPlaylistTableview: UITableView!
    @IBOutlet weak var viewMoreButton: UIButton!
    @IBOutlet var seasonHeaderView: UIView!
    @IBOutlet weak var seasonButton: UIButton!
    @IBOutlet weak var muviPlayerView: UIView!
    @IBOutlet weak var muviPlayerOverlayImage: UIImageView!
    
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
    var playerViewController = PhoenixPlayerViewController.shared
    var hidePlayButton = false
    var hideDownloadButton = true
    var selectedIndex = -1
    var isEpisode = false
    var videoData:MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    var isDownloadClicked = false
    var isFullScreen:Bool = false
    var isPlaying = false
    //PPV Details Variables
    var PPVData: PPVCheckModel?
    //Is Parent
    var Isparent = ""
    var isParent = false
    var path = ""
    let multipartViewModel = MultipartViewModel()
    let playlistViewModel = MyPlaylistListsViewModel()
    var headerCell : PhoenixDetailsPageHeaderCell?
    //Button Sheet
    var isButtonSheetShowing: Bool = false
    var seasonDataArray: [ContentList] = []
    var seasonHeaderName : String = ""
    var seasonButtonTitle : String = ""
    var episodeName: String = ""
    var currentSelectedSeason = 0
    var allowedLevel = 0
    var isLoadedFirst = false
    var selectedCellIndex : Int?
    var rootParentUuid = ""
    var isComingFromSettings : Bool = false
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
    
    //Playlist Album Details
    var albumName: String = ""
    var albumCount: Int = 0
    var albumCreationDate: String = ""
    var playlistUuid: String = ""
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var categoriesArray: [String] = [String]()

    //Live Chat
    private var chatInnerView: ChatView!
    var portraitConstraints: [NSLayoutConstraint] = []
    var landscapeConstraints: [NSLayoutConstraint] = []
    private let dimView = UIView()
    private let bottomSheet = UIView()
    private var isChatEnabled = false
    private var hasCalledChatAvailabilityAPI = false

    var userPlaylistData: PlaylistItem?
    var bulkdownload = BulkDownload()
    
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
        
        self.updatePlayerContainerView()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.adError), name:Notification.Name(rawValue: "adError"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateCastButton), name:Notification.Name(rawValue: "update_cast"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.castMediaLoaded), name:Notification.Name(rawValue: "CastMediaLoded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateNowPlayingStatus), name:Notification.Name(rawValue: "now_playing"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.failedCastingMedia), name:Notification.Name(rawValue: "failed_cast"), object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.muviPlayerView.isHidden = true
        self.embedMuviPlayer(self.muviPlayerView)
        self.muviPlayerView.backgroundColor = UIColor.clear
        self.muviPlayerOverlayImage.backgroundColor = .appbackgroundColor()
        self.muviPlayerOverlayImage.image = nil
        /*
         if self.headerCell != nil{
             self.embedMuviPlayer(headerCell!)
         }
         */
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        disableIQKeyboardManager()
        MuviDownloadManager.shared.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        //self.setChromeCast()
        self.appD.allowRotate = false
        self.isEpisodeViewAll = false
        if self.appD.comingFromLoginPage && !isPlaying { isChatEnabled = false }
        self.multipartViewModel.playlistUuid = self.permalink ?? ""
        self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "", isAdminPalylist: false) { succeeded in
            if succeeded {
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }
        }
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            if self.multipartViewModel.isDownloadClicked {
                DispatchQueue.main.async {
                    self.appD.loginPlay = false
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
            self.appD.loginPlay = false
            self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.currentDownloadContent.movieUniqueId ?? "", true, downloadContent: self.multipartViewModel.currentDownloadContent, isPlaylist: true)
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
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        self.currentVideoContentUuid = self.appD.currentVideoContentUuid
        if self.playerViewController.isComingFromPIP {
            self.updateChatAvailability(for: currentVideoContentUuid ?? appD.currentVideoContentUuid)
        }
        if self.appD.airplayConnected == true && isPaymentShow == true {
            let indexpath = IndexPath(row: 0, section: 0)
            let headerCell = videoPlaylistTableview.cellForRow(at: indexpath) as! PhoenixDetailsPageHeaderCell
            headerCell.headerImage.isHidden = false
            headerCell.playButton.isHidden = false
            headerCell.playButton.isUserInteractionEnabled = true
            self.playerViewController.isComingFromPIP = false
            self.currentVideoContentUuid = ""
            self.isPlaying = false
            self.muviPlayerView.isHidden = true
            self.muviPlayerOverlayImage.isHidden = false
            self.playerViewController.playerView.isHidden = true
        }
    }
    
    // Call this function when orientation changes
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: { _ in
            self.updatePlayerContainerView()
            self.updateChatViewConstraints(isLandscape: size.width > size.height)
        })
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        enableIQKeyboardManager()
        let indexpath = IndexPath(row: 0, section: 0)
        let headerCell = videoPlaylistTableview.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
        
        if self.appD.airplayConnected == true {
            self.isPlaying = true
            return
        }
        
        if self.isPlaying {
            self.muviPlayerView.isHidden = false
            self.muviPlayerOverlayImage.isHidden = true
            self.playerViewController.playerView.isHidden = false
            //headerCell?.headerImage.isHidden = true
            //headerCell?.playButton.isHidden = true
            
            if self.playerViewController.isPreRollPlaying && self.playerViewController.adsManager?.adPlaybackInfo.isPlaying != true {
                self.stopVideoPlayer()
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
        self.muviPlayerView.isHidden = true
        self.muviPlayerOverlayImage.isHidden = false
        self.playerViewController.playerView.isHidden = true
        // headerCell?.playButton.isHidden = false
        // headerCell?.headerImage.isHidden = false
        self.isPlaying = false
        self.appD.isPlayerPlaying = self.playerViewController.playerView.isPlaying
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        SocketManager.shared.disconnect()
        self.chatInnerView.chatModel.messages.removeAll()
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
        PlayListStoryboardManager.registerTableViewCell(.PhoenixDetailsPageHeaderCell, in: self.videoPlaylistTableview)
        
        PlayListStoryboardManager.registerTableViewCell(.MyPlaylistInfoDetailsTableViewCell, in: self.videoPlaylistTableview)
        
        PlayListStoryboardManager.registerTableViewCell(.VideoPlaylistSeasonContentTableViewCell, in: self.videoPlaylistTableview)
        
        PlayListStoryboardManager.registerTableViewCell(.PhoenixRelatedContentTableViewCell, in: self.videoPlaylistTableview)
        
        PlayListStoryboardManager.registerTableViewCell(.AddToPlaylistActionTableViewCell, in: self.videoPlaylistTableview)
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
        self.appD.comingEndUserFromVideoPlaylist = true
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromDownloads = false
        self.appD.comingFromEpgDetails = false
        self.appD.comingFromVideoPlaylistDetails = false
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
        // Closing playback must also cancel the shared player's current ad session.
        self.playerViewController.removeAdData()
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        self.playerViewController.isComingFromPIP = false
        self.appD.currentVideoPlayingId = ""
        self.appD.currentVideoContentUuid = ""
        self.appD.currentPlayingPlaylist = ""
        self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
        self.currentVideoContentUuid = ""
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
            }
        }
        
        
        //Set Playlist Details
        self.multipartViewModel.setPlayListDetails = { data in
            if data.count > 0 {
                self.albumName =  data[0].contentName ?? ""
                if let playlistCreationDate = data[0].contentCreatedDate {
                    self.albumCreationDate = "\(ContentSupport.shared.formattedDateString(from: playlistCreationDate)) • \(data[0].playlistContentList?.count ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO_S))"
                }
                
                if let playlistData = data[0].playlistContentList {
                    if playlistData.count > 0 {
                        self.poster = playlistData.first?.posters?.mobileApps?[0].fileUrl ?? ""
                    } else {
                        self.poster = ""
                    }
                } else {
                    self.poster = ""
                }
                
                self.videoPlaylistTableview.reloadData()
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
                    self.muviPlayerView.isHidden = false
                    self.playerViewController.playerView.isHidden = false
                    self.muviPlayerOverlayImage.isHidden = true
                    self.playerViewController.muviPlayerData = data
                    self.playerViewController.contentName = self.currentVideoName ?? ""
                    self.playerViewController.muviPlayerData?.contentParentUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.muviPlayerData?.rootParentUuid = self.multipartViewModel.playlistUuid
                    self.playerViewController.isPlaylist = 1
                    self.playerViewController.code = code
                    self.playerViewController.playerState = .play
                    self.isPaymentShow = false
                    //Custom data for medialog
                    self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                    self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                    self.playerViewController.customData.contentName = self.currentVideoName ?? ""
                    self.playerViewController.customData.contentCreatedBy = self.contentCreatedBy
                    self.playerViewController.customData.userType = self.userType
                    ProgressIndicator.shared.hide()
                    self.playerViewController.initialPlayerSetup()
                    self.playerViewController.playerView.player.play()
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
                self.muviPlayerView.isHidden = false
                self.muviPlayerOverlayImage.isHidden = true
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = data.childContentName ?? ""
                self.playerViewController.muviPlayerData?.contentParentUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.muviPlayerData?.rootParentUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.isPlaylist = 1
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = data.childContentName ?? ""
                self.playerViewController.customData.contentCreatedBy = self.contentCreatedBy
                self.playerViewController.customData.userType = self.userType
                self.playerViewController.playlistUuid = self.permalink ?? ""
                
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
                self.playerViewController.initialPlayerSetup(isPlaylist: true)
                self.playerViewController.playerView.player.play()
                self.videoPlaylistTableview.reloadData()
                // if self.appD.isAutoPlayEnable {
                DispatchQueue.main.async {
                    self.playerViewController.getMediaQueue(stream_uniq_id: self.muvi_uniq_id,playlistUuid: self.permalink ?? "", isEndUserPlaylist: 1)
                }
                
                //     }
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
            self.videoPlaylistTableview.reloadData()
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
                viewcontroller.tabBarControllerRef = tabBarController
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
            self.videoPlaylistTableview.reloadData()
        }
        
        multipartViewModel.stopVideoPlayer = { success, isautoplay in
            if isautoplay {
                self.playerViewController.showPlayerControllers = true
                self.muviPlayerView.isHidden = false
                self.muviPlayerOverlayImage.isHidden = true
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.playlistUuid = self.multipartViewModel.playlistUuid
                self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: false, isPlaylist: true, playPreRollAd: false)
                return
            }
            
            self.stopCurrentPlayer()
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
        self.muviPlayerView.isHidden = true
        self.muviPlayerOverlayImage.isHidden = false
        self.playerViewController.playerView.isHidden = true
        self.hidePollView()
        self.appD.currentVideoContentUuid = ""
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
            playerViewController.updatePollButtonConstraints(isFullView: false)
            playerViewController.updateFastForwardButtonConstraints(isFullView: false)
            fullScreenClosedSetup()
        }
        self.videoPlaylistTableview.reloadData()
        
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
    
    
    /*
     //MARK: - Player Full Screen Close
     func fullScreenClosedSetup(){
         self.videoPlaylistTableview.contentOffset = CGPoint(x:0.0, y:-20.0)
         self.navigationController?.setNavigationBarHidden(false, animated: false)
         self.videoPlaylistTableview.isScrollEnabled = true
         self.view.backgroundColor = UIColor.appbackgroundColor()
         self.appD.restrictRotation = .portrait
         UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
         UIViewController.attemptRotationToDeviceOrientation()
         self.videoPlaylistTableview.reloadData()
     }
     
     //MARK: - Player Full Screen Set
     func fullScreenStartSetup(){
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
         //self.videoPlaylistTableview.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
     }
     */
    
    
}



//MARK: - No Internet Delegate and Header Cell Delegate
extension VideoUserPlaylistDetailsViewController : NoInternetConnectionViewDelegate, PhoenixHeaderCellDelegate {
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
extension VideoUserPlaylistDetailsViewController : RelatedContentDelegate {
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        self.multipartViewModel.playEndLevelChild(content: content)
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        if self.appD.topViewController() != destination{
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
}

//MARK: - Table View Delegate and Data Source
extension VideoUserPlaylistDetailsViewController : UITableViewDelegate, UITableViewDataSource {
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
    
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 {
            return setUpSectionHeader()
        } else {
            return UIView()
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
        self.seasonButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS), for: .normal)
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
    }
    
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 1 && self.multipartViewModel.playListArray.count > 0) {
            return 0
        }
        return 0.0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        let screenHeight = UIScreen.main.bounds.size.height
        let navigationBarHeight = self.navigationController?.navigationBar.frame.height ?? 0
        let statusBarHeight = UIApplication.shared.statusBarFrame.height
        let tabBarHeight = self.tabBarController?.tabBar.frame.height ?? 0
        
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                if isFullScreen {
                    return UIScreen.main.bounds.size.height
                } else{
                    return UIScreen.main.bounds.size.width * 9/16
                }
            } else {
                return UITableView.automaticDimension
            }
        } else if indexPath.section == 1 {
            if self.multipartViewModel.playListArray.count == 0 {
                return 0
            } else {
                guard MuviTemplate.shared.activeTemplate != .Raiden else {
                    return CellSize.shared.getLandscapeCellSize().height + 10
                }
                let cellSize = CellSize.shared.getPortrateCellSize()
                let height = cellSize.height
                return height + 10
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
        //self.embedMuviPlayer(cell)
        cell.delegate = self
        cell.btnWatchNow.isHidden = true
        cell.selectionStyle = .none
        if let data = self.episodeContentList?.childContent {
            if data.count > 0 {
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
        if self.isPlaying {
            self.muviPlayerView.isHidden = false
            self.muviPlayerOverlayImage.isHidden = true
        } else {
            self.muviPlayerView.isHidden = true
            self.muviPlayerOverlayImage.isHidden = false
        }
        if self.poster != "" {
            cell.posterImage.isHidden = true
            cell.gradientOverlay.isHidden = false
            cell.defaultPosterImage.isHidden = true
            cell.setCustomImage(posterUrl: self.poster)
        } else {
            cell.posterImage.isHidden = false
            cell.defaultPosterImage.isHidden = false
            cell.gradientOverlay.isHidden = true
            cell.headerImage.image = nil
            cell.headerImage.backgroundColor = .appbackgroundColor()
            cell.posterImage.backgroundColor = .placeHolderColor()
            cell.defaultPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")
            cell.defaultPosterImage.tintColor = .textColor()
            cell.defaultPosterImage.contentMode = .scaleAspectFit
        }
        cell.btnSeasonName.isHidden = true
        cell.seasonName = self.seasonHeaderName
        cell.episodeName = self.episodeName
        
        //MARK: Bulk Download
        cell.downloadButton.delegate = self
        cell.isHideDownloadBtn = (!self.isPlaying && self.appD.isOfflineDownloadEnabled && isOnlySubscriptionEnabled() == true && self.episodeContentList?.childContent?.count ?? 0 > 0) ? false : true
        cell.downloadButton.setup(for: self.userPlaylistData?.playlistUuid, parentUuid: self.userPlaylistData?.playlistUuid, delegate: self, isChild: false)
    
        return cell
    }
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ mainPlayerView: UIView ) {
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.fromvc = "enduserplaylist"
        playerViewController.didMove(toParent: self)
        self.addChild(self.playerViewController)
        playerViewController.videoPlaylistDetailsPage = self
        playerViewController.playerView.frame = mainPlayerView.bounds
        playerViewController.playlistUuid = self.permalink ?? ""
        if playerViewController.isAdPlaying && playerViewController.isComingFromPIP {
            playerViewController.setAdPlayer(muviPlayerView: self.muviPlayerView)
        }
        else {
            muviPlayerView.addSubview(playerViewController.playerView)
        }
        mainPlayerView.addSubview(playerViewController.playerView)
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
        self.playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || self.currentVideoContentUuid == self.appD.currentVideoPlayingId ? false : true
        self.muviPlayerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || self.currentVideoContentUuid == self.appD.currentVideoPlayingId ? false : true
        self.muviPlayerOverlayImage.isHidden = false
        playerViewController.playerView.frame = mainPlayerView.bounds
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.currentVideoName ?? "", isHidde: !isFullScreen)
        mainPlayerView.bringSubviewToFront(self.muviPlayerOverlayImage)
        //Set Ads Controls
        VideoAds.shared.setAdsControlsForView(self.muviPlayerView)
        if playerViewController.isComingFromPIP {
            self.muviPlayerView.isHidden = false
            self.muviPlayerOverlayImage.isHidden = true
            self.updateChatAvailability(for: self.selectedChildData?.contentUuid ?? self.muvi_uniq_id)
            if playerViewController.isAdPlaying {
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
    }
 
    func fullScreenClosedSetup(){
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.muviPlayerView.backgroundColor = .clear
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
        self.muviPlayerView.backgroundColor = .black
        self.view.backgroundColor = UIColor.appbackgroundColor()
        UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.updatePlayerContainerView()
        self.updatePollViewConstratints(isLandscape: true)
        self.updateChatViewConstraints(isLandscape: true)
    }

    func updatePlayerContainerView(){
        let screenBounds = UIScreen.main.bounds
        let safeArea = self.view.safeAreaInsets
        if isFullScreen {
            self.muviPlayerView.frame = CGRect(x: 0, y: 0, width: screenBounds.width, height: screenBounds.height)
        } else {
            self.muviPlayerView.frame = CGRect(x: 0, y: 0, width: screenBounds.width, height: screenBounds.width * 9 / 16)
        }
    }
   
    
    //MARK: - Config Details Cell
    private var shouldShowInlineChat: Bool {
        return self.selectedChildData?.videoDetails?.isLiveFeed == true && isChatEnabled
    }

    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> MyPlaylistInfoDetailsTableViewCell {
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .MyPlaylistInfoDetailsTableViewCell, for: indexPath) as! MyPlaylistInfoDetailsTableViewCell
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.contentView.backgroundColor = .clear
        cell.albumNameTextLabel.text = self.albumName
        cell.albumDetailsTextLabel.text = self.albumCreationDate
        cell.videoInnerView.isHidden = false
        cell.innerView.isHidden = true
        cell.videoPlusButton.addTarget(self, action: #selector(self.goToVideoAddPlaylistVC), for: .touchUpInside)
        cell.isInlineChatVisible = shouldShowInlineChat
        cell.onChatInputTap = { [weak self] in
            self?.chatInnerView.chatModel.getAllChat()
            self?.showChatView()
        }

        if self.multipartViewModel.playListArray.count == 0 {
            cell.videoInnerView.isHidden = true
        }
        
        cell.hideSettingsOption = true

        return cell
    }
    
    @objc func goToVideoAddPlaylistVC(){
        let vc = PlayListStoryboardManager.instantiateViewController(.AddToPlaylistViewController, from: .Playlist) as! AddToPlaylistViewController
        vc.searchType = 1
        vc.currentPlaylistUuid = self.playlistUuid
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func configAddToPlaylistActionCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> AddToPlaylistActionTableViewCell {
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .AddToPlaylistActionTableViewCell, for: indexPath) as! AddToPlaylistActionTableViewCell
        cell.backgroundColor = .clear
        cell.firstHeadingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LETS_START_BUILDING_PLAYLIST)
        cell.secondHeadingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_YOUR_FAVOURITE_VIDEOS)
        cell.addButton.addTarget(self, action: #selector(self.goToVideoAddPlaylistVC), for: .touchUpInside)
        return cell
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        resizePlayer()
    }

    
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
    
    //MARK: - Config Related Content Table Cell
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixRelatedContentTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixRelatedContentTableViewCell", for: indexPath) as! PhoenixRelatedContentTableViewCell
        cell.relatedContentDelegate = self
        cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
        return cell
    }
    
    //MARK: - Season Table Cell
    func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> VideoPlaylistSeasonContentTableViewCell {
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .VideoPlaylistSeasonContentTableViewCell, for: indexPath) as! VideoPlaylistSeasonContentTableViewCell
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        let data = self.multipartViewModel.playListArray[indexPath.row]
        cell.playlistNameLabel.text = data.contentName ?? ""
        cell.playlistNameLabel.font = (MuviTemplate.shared.activeTemplate == .Raiden) ? UIFont.headerlable().withSize(15) : UIFont.lblBold().withSize(14)
        cell.playlistNameLabel.textColor = UIColor.textColor()
        cell.playlistNameLabel.numberOfLines = 2
        cell.playlistCreatedDateLabel.text = ContentSupport.shared.getCastName(castDetails: data.castDetails ?? [CastDetails]())
        cell.playlistCreatedDateLabel.textColor = UIColor.descriptionTextColor()
        cell.playlistCreatedDateLabel.font = UIFont.lblNormal().withSize(12)
        
        if let banner = data.posters?.mobileApps?[0].fileUrl {
            cell.playlistPosterImage.kf.setImage(with: URL(string: banner))
            cell.playlistPosterImage.contentMode = .scaleAspectFill
        } else {
            cell.playlistPosterImage.backgroundColor = .gray
            cell.playlistPosterImage.image = nil
            cell.playlistPosterImage.tintColor = .descriptionTextColor()
            cell.playlistPosterImage.contentMode = .center
        }
        
        // A remembered content UUID alone does not mean playback is still active.
        let hasPlayerItem = self.playerViewController.playerView.player.currentItem != nil
        let hasPlayback = (hasPlayerItem && (self.isPlaying || self.playerViewController.playerView.isPlaying))
            || self.playerViewController.isAdPlaying
        let isNowPlaying = hasPlayback
            && self.currentVideoContentUuid?.isEmpty == false
            && data.contentUuid == self.currentVideoContentUuid
            && !self.playlistUuid.isEmpty
            && self.playlistUuid == self.appD.currentPlayingPlaylist
        cell.nowPlayingLabel.isHidden = !isNowPlaying
        cell.nowPlayingOverlay.isHidden = !isNowPlaying
    
        cell.playlistMenuButton.isHidden = false
        cell.playlistMenuButton.tag = indexPath.row
        cell.playlistMenuButton.addTarget(self, action: #selector(self.menuButtonAction(sender:)), for: .touchUpInside)
        cell.playlistMenuButton.tintColor = .textColor()
        
        //MARK: Download
        cell.downloadbtn.delegate = self
        cell.downloadbtn.tag = indexPath.row
        cell.downloadbtn.movieStreamUniqueId = self.multipartViewModel.playListArray[indexPath.row].contentUuid
        if self.multipartViewModel.downloadButton != nil {
            self.multipartViewModel.downloadButton.delegate = self
        }
        self.multipartViewModel.downloadButton = cell.downloadbtn
        cell.downloadbtn.setup(for: self.multipartViewModel.playListArray[indexPath.row].contentUuid, parentUuid: self.playlistUuid, delegate: self, isChild: true)
        //Store offline enabled & not a live content
        cell.downloadbtn.isHidden = (self.appD.isOfflineDownloadEnabled == true && self.multipartViewModel.playListArray[indexPath.row].videoDetails?.isFeed == false) ? false : true
        self.multipartViewModel.downloadButtons[self.multipartViewModel.playListArray[indexPath.row].contentUuid ?? ""] = cell.downloadbtn
        
        return cell
    }
    
    @objc func menuButtonAction(sender: UIButton){
        let index = sender.tag
        let contentData = self.multipartViewModel.playListArray[index]
        let vc = PlayListStoryboardManager.instantiateViewController(.PlaylistActionSheetViewController, from: .Playlist) as! PlaylistActionSheetViewController
        vc.contentType = 1
        vc.contentUuid = contentData.contentUuid ?? ""
        vc.contentList = contentData
        vc.delegate = self
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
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
            if indexPath.row == 0 {
                return self.configHeaderCell(tableView, cellForRowAt: indexPath)
            } else {
                return self.configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
            }
        } else if indexPath.section == 1 {
            return self.configSeasonTableCell(tableView, cellForRowAt: indexPath)
        } else if indexPath.section == 2 {
            return self.configAddToPlaylistActionCell(tableView, cellForRowAt: indexPath)
        }
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if indexPath.section == 1 {
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                self.googleCastButton.isHidden = true
                Chromecast.shared.isPlaylist = false
            } else {
                Chromecast.shared.isPlaylist = true
            }
            
            let data = self.multipartViewModel.playListArray[indexPath.row]
            self.multipartViewModel.contentUuid = ""
            self.currentVideoName = data.contentName ?? ""
            if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
                self.playerViewController.playerView.player.pause()
            }
            self.playerViewController.playerView.player.pause()
            playerViewController.isComingFromPIP = false
            selectedIndex = indexPath.row
            selectedChildData = data
            self.isChatEnabled = false
            self.muvi_uniq_id = data.contentUuid ?? ""
            self.multipartViewModel.castDetails = data.castDetails ?? [CastDetails]()
            self.seasonHeaderName = data.contentName ?? ""
            isLoadedFirst = true
            self.multipartViewModel.seasonName = self.seasonButtonTitle
            self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: selectedIndex, isPlayList: 1)
            appD.currentPlayingPlaylist =  self.permalink ?? ""
            self.goView(false, isFreeContent: selectedChildData?.isFreeContent ?? false)
            self.videoPlaylistTableview.reloadData()
        }
    }
}


//MARK: - MultipartContent Delegate for All Video Contents
extension VideoUserPlaylistDetailsViewController : PhoenixMultiPartContentDelegate {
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
        viewController.episodeViewAllDelegate = self
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    //MARK: - Child Click Action
    func childClickAction(indexValue: Int, isAutoPlay: Bool = false) {
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
            Chromecast.shared.isPlaylist = false
        }
        else {
            Chromecast.shared.isPlaylist = true
        }
        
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
            if episodeContentList?.childContent?.count ?? 0 > 0 {
                for i in 0...episodeContentList!.childContent!.count-1 {
                    if episodeContentList?.childContent?[i].contentUuid == self.selectedChildData?.contentUuid {
                        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: i, isPlayList: 1)
                    }
                }
            }
            self.multipartViewModel.playEndLevelChild(content: self.selectedChildData ?? ContentList(), isAutoPlay: isAutoPlay)
            self.appD.currentPlayingPlaylist =  self.permalink ?? ""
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


extension VideoUserPlaylistDetailsViewController : PhoenixEpisodeViewAllDelegate {
    func goToMultipartDetailsPage(indexValue: Int) {
        appD.currentPlayingPlaylist =  self.permalink ?? ""
        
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


extension VideoUserPlaylistDetailsViewController: PlayerDelegate {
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
            self.childClickAction(indexValue: foundIndex, isAutoPlay: true)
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
    }
    
    func fullscreenButtonTapped(isFullScreen:Bool,isVideoVertical:Bool,item:MuviPlayerItem?) {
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
            //self.setCastBtn()
        }
    }
    
}

//MARK: - Chromecast
extension VideoUserPlaylistDetailsViewController {
    func setChromeCast() {
        if self.appD.pictureInPictureController != nil {
            // Hide cast button if video is playing and cast not connected
            if self.appD.isPipActive && GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                return
            }
        }
        
        //self.setCastBtn()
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
        //self.setCastBtn()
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
        self.muviPlayerView.isHidden = true
        self.muviPlayerOverlayImage.isHidden = false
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

extension VideoUserPlaylistDetailsViewController: SelectContentType {
    func selectedType(type: Int, contentUuid: String) {
        //Add to Other Playlist
        if type == 1 {
            let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
            vc.contentUuid = contentUuid
            vc.selectedPlaylistType = 1
            vc.isComingFromPlayerVc = false
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else if type == 2{
            
            if self.appD.airplayConnected == true {
                self.showAirPlayAlert()
                return
            }
            
            self.playlistViewModel.removedPlaylistContent(playlistUuid: self.permalink ?? "", playlistItems: [contentUuid])
        } else {
          self.shareContent(isparent: false, contentuuid: contentUuid)
         }
    }
}




extension  VideoUserPlaylistDetailsViewController: PollViewDelegate {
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
            print("Landscape Screen Width::: \(self.landScapePollScreenWidth)")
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

extension VideoUserPlaylistDetailsViewController {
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

//MARK: - Download
extension VideoUserPlaylistDetailsViewController: MuviDownloadManagerDelegate {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        if self.userPlaylistData?.playlistUuid == content.contentDetails?.contentParentUuid {
            if let downloadIndex = self.multipartViewModel.playListArray.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}) {
                let downloadIndexPath = IndexPath(row: downloadIndex, section: 1)
               
                DispatchQueue.main.async {
                    if let cell = self.videoPlaylistTableview.cellForRow(at: downloadIndexPath) as? VideoPlaylistSeasonContentTableViewCell {
                        cell.downloadbtn.status = (progress == 1.0) ? .downloaded : .downloading
                    }
                }
            }
        }
    }
}

extension VideoUserPlaylistDetailsViewController: MuviDownloadButtonDelegate {
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            if self.isInternetAvailable {
                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                    self.gotoLoginPage()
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
                self.gotoLoginPage()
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


extension VideoUserPlaylistDetailsViewController {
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
                                          contentAssetType: "1",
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
              let deeplinkData = Deeplink(contentUuid: contentuuid,
                                          rootParentUuid: selectContentData[0].rootParentUuid,
                                          seasonUuid: selectContentData[0].contentParentUuid,
                                          structureUuid: selectContentData[0].structureUuid,
                                          isParent: "\(selectContentData[0].isParent ?? 0)",
                                          contentLevel: "\(selectContentData[0].contentLevel ?? 0)",
                                          contentAssetType: "1",
                                          isPlaylist: "0",
                                          contentCreatedBy: selectContentData[0].contentCreatedBy,
                                          maturityRating: "\(selectContentData[0].maturityRating ?? 0)",
                                          userType: selectContentData[0].userType,
                                          contentName: selectContentData[0].contentName,
                                          contentPoster: selectContentData[0].posters?.mobileApps?[0].fileUrl ?? "")
              deeplinkData.shareContent(from: self)
              return
          }
      }
  }
}

//MARK: - Bulk Download
extension VideoUserPlaylistDetailsViewController {
    func bulkDownloadPlaylist() {
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()

        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                self.gotoLoginPage()
                return
            }
        }
     
        self.fetchBulkDownloadData(allowedlevel: 2, userplaylist: self.userPlaylistData)
    }
    
    func fetchBulkDownloadData(frompayment: Bool = false, allowedlevel: Int, userplaylist: PlaylistItem?) {
        let sortedChild: [ContentList] = sortChildContents(childList: self.multipartViewModel.playListArray, contentType: 1) ?? []
            
        //Child with no video url
        guard sortedChild.count > 0 else {
            ProgressIndicator.shared.hide()
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_EPISODES_TO_DOWNLOAD), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
        
        fetchNotDownloadContents(parentuuid: userplaylist?.playlistUuid ?? "", childList: sortedChild) { anyContentToDownload in
            guard anyContentToDownload.count > 0 else {
                ProgressIndicator.shared.hide()
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            
            self.bulkdownload.isBulkDownloadStartedModels(parentUUID: userplaylist?.playlistUuid ?? "", isPlaylist: true, totalchild: sortedChild.count) { isDownloaded in
                if isDownloaded {
                    self.bulkdownload.downloadStatusModels(parentUUID: userplaylist?.playlistUuid ?? "") { downloadstate in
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
                    self.bulkdownload.insertOrUpdateChildModels(parentUUID: userplaylist?.playlistUuid ?? "", totalChild: Double(sortedChild.count)) {
                        self.multipartViewModel.bulkDownloadForPlaylist(userplaylist: userplaylist, childlist: anyContentToDownload, totalchildcount: sortedChild.count, contenttype: 1, isAdminPlaylist: false, isUserPlaylist: true, userPlaylistPoster: self.poster)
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
extension VideoUserPlaylistDetailsViewController : ChatViewDelegate {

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
