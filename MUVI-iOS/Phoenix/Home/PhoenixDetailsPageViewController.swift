//
//  PhoenixDetailsPageViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 09/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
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
import LinkPresentation
import QuickLook
import IQKeyboardManager
import SafariServices

class PhoenixDetailsPageViewController: UIViewController, UIGestureRecognizerDelegate,NSURLConnectionDataDelegate

{
    @IBOutlet weak var tableView: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var poster:String!
    var searchComeing:String! = ""
    var posterForDownload = ""
    var videoUrl = ""
    var streamUnique = ""
    var trailerUrl:String!
    var streaming_restriction:Int = 0
    var isDownloadClicked = false
    var permalink: String = ""
    var name = ""
    var story: String?
    var genre: String?
    var videoDurations:String?
    var content_types_id:String = "1"
    var numOfRelatedContentToShow = 0
 
    var isPPV:Bool = false
    var movieUrl:String!
    var muvi_uniq_id:String!
    var movie_stream_uniq_id:String!
    var isPotrait = true
    var movieUrls:String!
    var afterloginDownloadButtonClicked = false
    var actualUrl:URL!
    var playTraier:String!
    var isComingFromOffline = false
    var banner = ""
    var Isparent = ""
    var structureUuid = ""
    var showPaymentPageAlert = true
    var headerHeight = CGFloat(0.0)
    var isCacheDataShowing = false
    var isInternetAvailable: Bool = false
    var isPotrait_vod = true
    var isPotrait_aod = true
    var isCellSelected = false
    var hidePlayButton = false
    var playerViewController = PhoenixPlayerViewController.shared
    let apiQueue = OperationQueue()
    var contentDetails: ContentDetails!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var castdetails: [CastDetails] = [CastDetails]()
    var dataAarray: [ContentList] = [ContentList]()
    var videoData: MuviPlayerModel?
    var trailerData: MuviPlayerModel?
    var PPVData: PPVCheckModel?
    var shimmer : DetailsShimmer!
    //    var downloadButton: MuviDownloadButton!
    var relatedcontent_array_Vod =  [RelatedContentList]()
    var relatedcontent_total_count = 0
    var noInternetView : PhoenixNoInternetView!
    var alertUtility = AlertUtility()
    var cellSizeRelatedContent = CGSize(width: 0.0, height: 0.0)
    var selectedContentModels:ViewAllViewModel?
    var window:UIWindow!
    let detailsViewModel = ContentDetailsSinglePartViewModel()
    let contentListModel =  ContentListingViewModel()
    var isFullScreen:Bool = false
    var isPlaying = false
    
    var isContentFavourite : Int = 0
    var isComingFromSettings : Bool = false
    var trailerButtonTapped : Bool = false
    
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    
    var googleCastButton = GCKUICastButton()
    var isLiveTv: Bool = false
    var hideStartOver = false
    var hasResumed: Bool = false
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    
    //Live Chat
    private var chatInnerView: ChatView!
    var portraitConstraints: [NSLayoutConstraint] = []
    var landscapeConstraints: [NSLayoutConstraint] = []
    private let dimView = UIView()
    private let bottomSheet = UIView()
    private var isChatEnabled = false
    private var hasCalledChatAvailabilityAPI = false
    
    var addOnTapped = false
    var addOnList : AddOnList?
    var filePath:URL?
    var fromAddOn = false
    
    var backButton = UIBarButtonItem()
  
    var recentlyWatchedContent = false
    var recentWatchAPICalled = false
  
    var contentType:Int!
  
    //MARK: Lifecycle Function
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setupCallBack()
        setUpTableView()
        setUpForNotificationObserver()
        setUpNavigationBarMenu()
        playerViewController.playerDelagte = self
        playerViewController.onChatTap = { [weak self] in
            print("Live button tapped")
            self?.showChatView()
        }
        changeStatusBarStyle()
        setUpPollView()
        setUpChatView()
        //        self.detailsViewModel.getContentDetails(permalink: self.permalink)
        //        self.detailsViewModel.getAddonDetails(permalink: self.permalink)
        //        self.detailsViewModel.getRelatedContent(permalink: self.permalink)
        self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateDownloadButton), name: NSNotification.Name(rawValue: "updateDownloadButton"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.adError), name:Notification.Name(rawValue: "adError"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateCastButton), name:Notification.Name(rawValue: "update_cast"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.castMediaLoaded), name:Notification.Name(rawValue: "CastMediaLoded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.failedCastingMedia), name:Notification.Name(rawValue: "failed_cast"), object: nil)
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: { _ in
            // Determine if the new size indicates a landscape orientation
            let isLandscape = size.width > size.height
            
            // Print the new width and height
            print("New Width: \(size.width)")
            print("New Height: \(size.height)")
            
        }, completion: nil)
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
    
    @objc func adError(_ notification : Notification) {
        if let errorInfo = notification.userInfo as? [String: Any]{
            if let code = errorInfo["code"] as? String, let message = errorInfo["message"] as? String {
                self.view.makeToast(message: "\(code): \(message)", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
    }
    
    @objc func updateDownloadButton() {
        
        self.detailsViewModel.downloadButton.status = .downloaded
        self.detailsViewModel.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
        self.tableView.reloadData()
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        enableIQKeyboardManager()
        self.appD.currentVideoPlayingId = ""
        if !trailerButtonTapped{
            let indexpath = IndexPath(row: 0, section: 0)
            let headerCell = tableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
            headerCell?.headerImage.isHidden = false
            if hasResumed || self.contentType == 4 || self.contentType == 8{
                headerCell?.playButton.isHidden = true
            } else {
                if dataAarray.count > 0 {
                    if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
                        headerCell?.playButton.isHidden = false
                    } else {
                        headerCell?.playButton.isHidden = true
                    }
                }
            }
            self.appD.isPlayerPlaying = self.playerViewController.playerView.isPlaying
            if self.isPlaying{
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
            self.isPlaying = false
            self.playerViewController.playerView.isHidden = true
        }
        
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
        ProgressIndicator.shared.attach(to: self.view)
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
        self.appD.currentlySelectedContentUuid = ""
        SocketManager.shared.disconnect()
        self.chatInnerView.chatModel.messages.removeAll()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        disableIQKeyboardManager()
        playerViewController.playerDelagte = self
        let indexpath = IndexPath(row: 0, section: 0)
        let headerCell = tableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
        if headerCell != nil{
            embedMuviPlayer(headerCell!)
        }
        self.appD.currentlySelectedContentUuid = self.permalink
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.setChromeCast()
        
        showPaymentPageAlert = true
        isCellSelected = false
        isChatEnabled = false
        if self.appD.comingFromLoginPage && !isPlaying { isChatEnabled = false }
        self.backButton.isEnabled = true
        setUpForNotificationObserver()
        self.appD.allowRotate = false
        self.detailsViewModel.isDownloadClicked = self.isDownloadClicked
        //        self.detailsViewModel.getContentDetails(permalink: self.permalink)
        //        self.detailsViewModel.getRelatedContent(permalink: self.permalink)
        ///self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        MuviDownloadManager.shared.delegate = self
        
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
            DispatchQueue.main.async {
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
            }
        }
        
        self.detailsViewModel.loadAllContentDetails(permalink: self.permalink,comingFromPIP:playerViewController.isComingFromPIP)
        
        if self.appD.comingFromSingleVODAddon && playerViewController.isComingFromPIP{
            self.addOnTapped = true
            playerViewController.isFullScreen = true
            playerViewController.updateFastForwardButtonConstraints(isFullView: true)
            self.isFullScreen = true
            self.shimmer.stopShimmeringEffect()
            fullScreenStartSetup()
        }
        
        if playerViewController.isComingFromPIP {
            self.appD.currentVideoPlayingId = self.addOnTapped ? "" : self.permalink
            self.updateChatAvailability(for: self.permalink)
            self.tableView.reloadData()
        }
        
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            self.detailsViewModel.actionAfterPayment()
        }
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
        
        backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        self.navigationItem.leftBarButtonItem = backButton
        self.navigationItem.removeBarButtonGlass()
    }
    
    func updatePIPData(){
        if #available(iOS 14.0, *){
            playerViewController.shouldPIPStop = false
            self.appD.pictureInPictureController.startPictureInPicture()
            self.appD.playerBrightness = UIScreen.main.brightness
        }
        self.appD.comingFromSingleDetails = self.addOnTapped ? false : true
        self.appD.comingFromSingleVODAddon = self.addOnTapped ? true : false
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingFromDownloads = false
        self.appD.comingFromEpgDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromSingleAODAddon = false
        self.appD.comingFromMultiAODAddon = false
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromMultiDOCAddon = false
        self.appD.permalink = self.permalink
        self.appD.contentType = self.contentType
        if self.addOnTapped{
            self.appD.name = self.addOnList?.mediaType != 3 ? self.addOnList?.labelName ?? self.appD.name : self.appD.name
        }else{
            self.appD.name = self.name
        }
        self.appD.poster = self.poster ?? ""
        //     self.addOnTapped = false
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
    
    func showAirPlayAlert() {
        self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE))
    }
    
    //MARK: - Back Action
    @objc func backAction(){
        if isLiveTv {
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
            let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
            viewController.delegate = self
            
            //MARK: Update Tabbar item
            if UserDefaults.standard.value(forKey: "mini_status") == nil {
                viewController.viewControllers?.remove(at: 2)
            }
            
            else if UserDefaults.standard.value(forKey: "mini_status") != nil {
                if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                    viewController.viewControllers?.remove(at: 2)
                }
            }
            
            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false)
        }
        ProgressIndicator.shared.hide()
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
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
        /*
         if isPlaying{
         if self.isComingFromSettings == true {
         self.navigationController?.popViewController(animated: true)
         } else {
         self.navigationController?.popToRootViewController(animated: true)
         }
         }else{
         self.navigationController?.popViewController(animated: true)
         }
         */
    }
    
    //MARK: - Initial SetUp For VC
    func initialSetup(){
        self.detailsViewModel.recentlyWatchedContent = self.recentlyWatchedContent
        self.setBackgroundColor()
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        self.window = UIWindow(frame: UIScreen.main.bounds)
        MuviDownloadManager.shared.delegate = self
        
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        //downloadButton.delegate = self
        self.detailsViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        //Shimmer View
        shimmer = DetailsShimmer(frame: self.view.bounds)
        self.view.addSubview(shimmer)
        
        
        if UserDefaults.standard.string(forKey: "isStream") == "1"
        {
            self.streaming_restriction = 1
        }
        
        if isComingFromOffline == false{
            detailsViewModel.actionIfPageNotComingFromOffline(permalink: self.permalink)
        }
        else{
            self.playTraier = "playTraier"
        }
        
        detailsViewModel.contentType = 1
        
        self.appD.selectedRelatedChildAod = false
        
    }
    override func canAutoRotate() -> Bool {
        
        return false
        
    }
    // MARK: - Initially set Table View
    fileprivate func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.tableView?.isHidden = true
        tableView.estimatedRowHeight = 44.0
        
        tableView.rowHeight = UITableView.automaticDimension
        
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_CREDITS_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_CREDITS_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_DETAILS_PAGE_INFO_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_INFO_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_RELATED_CONTENT_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_RELATED_CONTENT_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL)
        self.tableView.register(ChatOverlayCell.self, forCellReuseIdentifier: ChatOverlayCell.identifier)
        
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
    
   
  
    //MARK: - Setup Call Backs From View Model
    private func setupCallBack(){
        //MARK: - Show Alert
        detailsViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //MARK: - Toast
        detailsViewModel.showToastMessage = { message in
          DispatchQueue.main.async {
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          }
        }
        
        //MARK: - Reload Table View
        detailsViewModel.reloadTableView = { success in
            self.tableView.reloadData()
        }
      
        detailsViewModel.joinMeeting = {success in
          self.detailsViewModel.joinMeetingTapped = false
          self.backButton.isEnabled = true
          if success{
            let urlString = "\(Utility.shared.meetDomain)\(self.detailsViewModel.meetingUuid)"
            
            if let url = URL(string: urlString) {
                let safariVC = SFSafariViewController(url: url)
                self.present(safariVC, animated: true)
            }
          }
          else{
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_LIVE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          }       
        }
      
        detailsViewModel.setReminder = {success in
          if success{
            self.dataAarray[0].remindMeEnabled = true
            DispatchQueue.main.async{
              let indexPath = IndexPath(row: 1, section: 0)
              self.tableView.reloadRows(at: [indexPath], with: .none)
            }
          }
        }
        
        //MARK: -  Set Content List Response
        detailsViewModel.setContentListResponse = { result in
            self.dataAarray = result.contentList?.contentList ?? [ContentList]()
            self.muvi_uniq_id = self.dataAarray[0].contentUuid ?? ""
            self.movie_stream_uniq_id = self.dataAarray[0].contentUuid
            self.isContentFavourite = self.dataAarray[0].isFavourite ?? 0
            if let castdetails = self.dataAarray[0].castDetails{
                self.castdetails = castdetails
            }
            if self.recentlyWatchedContent && !self.recentWatchAPICalled{
              self.recentWatchAPICalled = true
              self.goView(UIButton())
            }
            else if (self.appD.fromPaymentPage){
                self.appD.fromPaymentPage = false
                return
            }
            else if (self.appD.loginPlay){
                self.detailsViewModel.actionAfterPayment()
            }
            else if self.isDownloadClicked{
                self.detailsViewModel.isPPVSuncsFunc(true)
            }
        
          let customFieldData = self.detailsViewModel.dataAarray.first?.customFieldData
        
          if let customFieldData = customFieldData{
            if self.contentType == 4{
              self.detailsViewModel.handleWatchLiveForLiveStream(customFieldData: customFieldData)
              self.detailsViewModel.handleRemindMeButton(customFieldData: customFieldData)
            }else if self.contentType == 8{
              self.detailsViewModel.handleWatchLiveForMeeting(customFieldData: customFieldData)
              self.detailsViewModel.handleRemindMeButton(customFieldData: customFieldData)
              self.detailsViewModel.handleJoinMeeting(customFieldData: customFieldData)
            }
          }
          
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
        
        //Resume Watch - Status
        self.detailsViewModel.setResumeStatus = { success in
            if success {
                self.hasResumed = (self.detailsViewModel.resumeData?.isResume ?? 0 == 1)
              print("resumeStatus \(self.hasResumed)")
              if self.hasResumed && !self.recentlyWatchedContent{
                self.hidePlayButton = true
              }
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
        }
        
        //MARK: - Set Addon Data
        detailsViewModel.setAddOnContentData = {success in
            DispatchQueue.main.async {
                self.tableView.reloadSections(IndexSet(integer: 3), with: .none)
            }
        }
        
        detailsViewModel.playAddOnContent = { result in
            if self.addOnList?.mediaType == 1{
                self.openVideoPlayer(addOnDetails:self.addOnList)
            }else if self.addOnList?.mediaType == 2{
                self.openAudioPlayer(addOnDetails: self.addOnList)
            }else if self.addOnList?.mediaType == 3{
                self.openDocument(addOnDetails: self.addOnList)
            }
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
                
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA), isPushed: true)
            }
        }
        
        //MARK: -  Show Table View
        detailsViewModel.tableViewIsHidden = { success in
            self.tableView.isHidden = success
        }
        
        //MARK: - is CacheDataShowing
        detailsViewModel.isCacheDataShowing = { success in
            if success {
                self.isCacheDataShowing = true
            } else {
                self.isCacheDataShowing = false
            }
        }
        
        //MARK: - Set Related Content Data
        detailsViewModel.setRelatedContentData = { result in
            self.relatedcontent_array_Vod = (result.relatedContentList?.relatedContentList ?? [RelatedContentList]()).filter{
                return $0.contentList.count != 0
            }
            self.relatedcontent_total_count = result.relatedContentList?.pageInfo?.totalCount ?? 0
        }
        
        //MARK: - Set RelatedContent Cell Size
        detailsViewModel.setRelatedContentCellSize = { data in
            self.cellSizeRelatedContent = self.getCollectionViewCellSize(imageUrl: data)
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
                //TODO: - Go To Phoenix Login Page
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
            
            paymentVc.backActionWithoutPurchase = {
                self.isDownloadClicked = false
            }
            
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
            /*
             let navBar = UINavigationController(rootViewController: paymentVc)
             navBar.modalPresentationStyle = .fullScreen
             self.present(navBar, animated: false)
             */
        }
        
        //MARK: - Show PaymentAlert Action
        detailsViewModel.showPaymentAlertAction = { alert in
            self.backButton.isEnabled = true
            self.present(alert, animated: true, completion: nil)
        }
        
        //MARK: - Go To Video Resolution Controller
        detailsViewModel.goToVideoResolutionController = { data,success in
            if success {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "PhoenixVideoResolutionViewController") as! PhoenixVideoResolutionViewController
                destination.modalPresentationStyle = .overFullScreen
                destination.delegate = self
                destination.currentVideoData = data
                self.tabBarController?.present(destination, animated: false, completion: nil)
            }
        }
        
        //MARK: - Go To Youtube Player
        detailsViewModel.gotoYoutubePlayer = { success in
            if success {
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                destination.thirdparty_url = self.videoData?.thirdparty_url
                navCon.modalPresentationStyle = .fullScreen
                self.present(navCon, animated: true, completion: nil)
            }
        }
        
        //MARK: - Go To HTML Player
        detailsViewModel.gotoHtmlPlayer = { success in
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
        
        //MARK: - Go To Trailer Player
        detailsViewModel.gotoPlayerViewController = { success, data, code in
            if success {
                
                self.isPlaying = true
                self.updateChatAvailability(for: self.dataAarray[0].contentUuid ?? "")
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = self.name
                
                self.playerViewController.isPlaylist = 0
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = data.childContentName ?? ""
                self.playerViewController.customData.contentCreatedBy = self.contentCreatedBy
                self.playerViewController.customData.userType = self.userType
                self.playerViewController.pollButton.isHidden = true
                self.playerViewController.isTrailer = true
                self.playerViewController.isVideoAddon = false
                self.playerViewController.isFullScreen = true
                self.isFullScreen = true
                self.fullScreenStartSetup()
                self.playerViewController.initialPlayerSetup()
                
            }
        }
        
        //MARK: - Go To Video Player Controller
        detailsViewModel.playerViewControllerForVideo = { data in
          self.backButton.isEnabled = true
          if self.detailsViewModel.contentType == 1 || (self.detailsViewModel.contentType == 4 && self.detailsViewModel.isContentLive) || (self.detailsViewModel.contentType == 8 && self.detailsViewModel.isMeetingLive){
            self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
            self.isPlaying = true
            self.updateChatAvailability(for: self.dataAarray[0].contentUuid ?? "")
            self.addOnTapped = false
            self.appD.currentVideoPlayingId = self.muvi_uniq_id
            self.playerViewController.playerView.isHidden = false
            self.playerViewController.muviPlayerData = data
            self.playerViewController.contentName = self.name
            self.playerViewController.isPlaylist = 0
            self.playerViewController.playerState = .play
            self.playerViewController.isTrailer = false
            self.playerViewController.isVideoAddon = false
            self.playerViewController.pollButton.isHidden = true
            
            //Custom data for medialog
            self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
            self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
            self.playerViewController.customData.contentName = data.childContentName ?? ""
            self.playerViewController.customData.contentCreatedBy = data.contentCreatedBy ?? ""
            self.playerViewController.customData.userType = data.userType ?? ""
            
            //Polls Check
            self.pollsViewModel.newPollData.removeAll()
            print("Sub Categories::: \(self.dataAarray[0].contentSubCategoryUuid)")
            print("Categories::: \(self.dataAarray[0].contentCategoryUuid)")
            self.playerViewController.isPollShowing = false
            var combinedCategories: [String] = []
            if self.dataAarray.count > 0 {
              
              if let categories = self.dataAarray[0].categories {
                combinedCategories = categories.compactMap { $0.categoryUuid }
                print("Categories Array::: \(combinedCategories)")
              }
              
              // Assign to pollsViewModel.category
              self.pollsViewModel.category = combinedCategories
              self.pollsViewModel.contentUuid = self.muvi_uniq_id
            }
            
            self.playerViewController.initialPlayerSetup()
            if !self.playerViewController.isComingFromPIP{
              self.playerViewController.playerView.player.play()
            }
            let indexPath = IndexPath(row: 1, section: 0)
            self.tableView.reloadRows(at: [indexPath], with: .automatic)
          }else if !self.recentlyWatchedContent{
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_LIVE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          }else{
            let indexPath = IndexPath(row: 1, section: 0)
            self.tableView.reloadRows(at: [indexPath], with: .automatic)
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
            if success {
                //Push Notification
                self.appD.homeAodData = audiodata ?? nil
                
                if self.isPlaying{
                    self.playbackDidEnd()
                    self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                }
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = false
                viewcontroller.posterUrl = self.detailsViewModel.endChildPoster
                viewcontroller.name = self.detailsViewModel.endChildName
                viewcontroller.rootParentUuid = audiodata.rootParentUuid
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
                AudioAd.shared.currentAudioURL = audiodatamodel?.audioUrl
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
                
                viewcontroller.tabBarControllerRef = tabBarController
                viewcontroller.phoenixAudioPlayerDelegate = self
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
        
        /*
         detailsViewModel.hideAudioStickyPlayerView = { success in
         if success {
         guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else {
         return
         }
         tabBarController.audioStickyPlayer.isHidden = true
         }
         }
         */
        
        detailsViewModel.chromecastResponse = { success in
            self.googleCastButton.isHidden = true
        }
        
        Chromecast.shared.response = { sessionend in
            self.setChromeCast()
        }
        
        detailsViewModel.streamRestriction = {
            DispatchQueue.main.async {
                self.backButton.isEnabled = true
                
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                    self.googleCastButton.isHidden = false
                }
            }
        }
    }
    
    
    //MARK: Content Details
    @objc func getContentData(){
        self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
    }
    
    //add for ppv auto play
    /// This function is used to auto play Video.
    ///
    /// - Parameter notification: It is used for information broadcast through a notification center to all registered observers.
    
    /// playVideo : for playing video
    ///
    /// - Parameter notification: NSNotification
    @objc func playVideo(_ notification: NSNotification){
        
        
        self.tableView?.isHidden = false
        // self.tableView.backgroundColor = UIColor.appbackgroundColor()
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
    @objc func dissmiss(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: true)
        
    }
    
    /// This function will reload the content details in corresponding language after language is changed.
    ///
    /// - Parameter no: It is used for information broadcast through a notification center to all registered observers.
    @objc func remoteRefreshDetails(_ no:NSNotification)
    
    {
        ProgressIndicator.shared.show()
        
        let contentDetailsOperation = BlockOperation{
            self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
        }
        apiQueue.addOperation(contentDetailsOperation)
        
    }
    
    /// This function is used to check the subscription.
    func getContentDetailsFunc()
    {
        self.searchComeing = "detailsPagePlay"
        self.checkForSunbs()
    }
    @objc func PlayButtonAction(_ sender: Any)
    {
        
        
        self.navigationController?.isNavigationBarHidden = false
        self.tableView.isScrollEnabled = true
        
        
    }
    
    
    // Trailor function
    @objc func trailerFunc(_ sender: UIButton)
    {
        
        //        self.muvi_uniq_id = self.dataAarray[0].contentUuid
        //        if self.isInternetAvailable{
        //            if self.noInternetView != nil{
        //                self.noInternetView.isHidden = true
        //            }
        //            //trilerApi called here
        //            detailsViewModel.trailerAPiCalled(self.muvi_uniq_id ?? "")
        //        }
        //        else{
        //            if self.noInternetView != nil{
        //                self.noInternetView.isHidden = false
        //            }
        //        }
        
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.modalPresentationStyle = .fullScreen
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    func checkForSunbs()
    {
        ProgressIndicator.shared.show()
        self.detailsViewModel.isPPVSuncsFunc()
        return
    }
    
    
    
    
    //RElated Content for audio data
    func playRelatedContentAudio(audioData: AudioPlayerModel) {
        
        //MARK: Implementaion of Audioplayer
    }
    
    func startPlaying(_ sender:Notification)  {
        self.detailsViewModel.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    }
    
    //MARK: - Data reload
    @objc func reloadContentDetails()
    {
        //        self.navController?.hideDropDownMenu()
        self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
    }
    
    //MARK: - Login Page Func
    func gotoLoginPage(){
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    func reinitializePIPValues(){
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromMultiAODAddon = false
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        self.appD.currentVideoPlayingId = ""
        self.isPlaying = false
        
        self.reinitializePIPValues()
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
    
    func LiveTvPlay(){
        ProgressIndicator.shared.show()
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
        }
        
        if !(self.appD.pictureInPictureController?.delegate is PhoenixPlayerViewController){
            playerViewController.setupPictureInPicture()
        }
        if self.appD.targetName == Target.ThanthiOne && self.appD.ThanthiOneLiveTvUUID == self.permalink {
            self.playerViewController.isThanthiOneLiveTv = true
        }
        self.stopCurrentPlayer()
        
        AudioPlayerManager.shared.pause()
        ContentSupport.shared.closeAudioPlayer()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            ProgressIndicator.shared.hide()
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        
        //Ad
        self.appD.isTrailerPlaying = false
        playerViewController.removeAdData()
        playerViewController.pausePlayerInBackgrd = false
        
        self.detailsViewModel.getVideoDetails(self.appD.ThanthiOneLiveTvUUID, self.appD.ThanthiOneLiveTvUUID)
        
    }
    
    // for visiting signin Viewcontroller
    @objc func goView(_ sender: UIButton)
    {
        DispatchQueue.main.async {
            self.backButton.isEnabled = false
            self.hidePlayButton = false
            
            ProgressIndicator.shared.show()
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                self.googleCastButton.isHidden = true
            }
            
            if !(self.appD.pictureInPictureController?.delegate is PhoenixPlayerViewController){
                if self.appD.targetName != "Sigma" {
                    if self.appD.isExpPictureInPicture {
                        if !self.appD.pictureInPictureController.isPictureInPictureActive {
                            self.playerViewController.setupPictureInPicture()
                        }
                    } else {
                        if self.appD.pictureInPictureController != nil {
                            self.appD.pictureInPictureController = nil
                        }
                    }
                }
            }
            
            //Do not cloase audio player when doc add-on is tapped
            if !self.fromAddOn {
                self.stopCurrentPlayer()
                AudioPlayerManager.shared.pause()
                ContentSupport.shared.closeAudioPlayer()
                
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    ProgressIndicator.shared.hide()
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
            }
            
            self.fromAddOn = false
            
            //Ad
            self.appD.isTrailerPlaying = false
            self.playerViewController.removeAdData()
            self.playerViewController.pausePlayerInBackgrd = false
            
            self.detailsViewModel.goView(sender)
        }
    }
    
    //MARK: - Go To Download Page
    func goToDownload(){
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let downloadVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_VIEWCONTROLLER) as! PhoenixMyDownloadViewController
            downloadVc.modalPresentationStyle = .fullScreen
            downloadVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(downloadVc, animated: true)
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

extension PhoenixDetailsPageViewController : PollViewDelegate {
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
}

//MARK: - No Internet Delegate
extension PhoenixDetailsPageViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.tableView.isScrollEnabled = true
            self.tableView.isUserInteractionEnabled = true
            //Shimmer View
            shimmer = DetailsShimmer(frame: self.view.bounds)
            self.view.addSubview(shimmer)
            self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
        }
    }
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}

//MARK:  - Download Feature Started
extension PhoenixDetailsPageViewController{
    
    @objc func downloadContentVideo()  {
        //Get selected content details
        self.detailsViewModel.getContentParentsDetails(dataAarray)
        
        if self.isInternetAvailable{
            if (defaults.string(forKey: "Keylogin") != nil){
                self.afterloginDownloadButtonClicked = true
                self.isDownloadClicked = true
                self.afterCheckWifiDownload(index: 0)
            }
            else{
                
                if self.appD.airplayConnected == true {
                    self.showAirPlayAlert()
                    return
                }
                
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
                let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
                viewController.mainTabbar = self.tabBarController
                viewController.modalPresentationStyle = .fullScreen
                //viewController.content_types_id = self.dataAarray[0].contentUuid
                //viewController.mainPageComing = "no"
                // self.isDownloadClicked = true
                self.present(viewController, animated: false, completion: nil)
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func afterCheckWifiDownload(index: Int){
        self.muvi_uniq_id = self.dataAarray[0].contentUuid
        self.streamUnique = self.dataAarray[0].contentUuid ?? ""
        self.movie_stream_uniq_id = self.dataAarray[0].contentUuid
        self.movieUrls = self.dataAarray[0].videoDetails?.hlsPath
        self.permalink = self.dataAarray[0].contentUuid ?? ""
        self.posterForDownload = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
        self.story = self.dataAarray[0].contentDesc
        self.videoDurations = self.dataAarray[0].videoDetails?.duration
        self.name = self.dataAarray[0].contentName ?? ""
        
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id && $0.contentDetails?.contentParentUuid == self.dataAarray[0].contentParentUuid ?? ""})
            if let downloadInex = currentDownloadIndex{
                let currentDownloadData = downloaddata[downloadInex]
                self.detailsViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                self.detailsViewModel.isDownloadClicked = true
                self.detailsViewModel.isPPVSuncsFunc(true)
                ProgressIndicator.shared.show()
                return
            }
        }
        
        //        let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})
        //
        //        if let downloadInex = currentDownloadIndex{
        //            let currentDownloadData = CurrentDownloadEntity.fetchData()[downloadInex]
        //            self.detailsViewModel.cancelDownloadAction(data: currentDownloadData)
        //        }
        //        else{
        //            self.detailsViewModel.isDownloadClicked = true
        //            self.detailsViewModel.isPPVSuncsFunc(true)
        //            ProgressIndicator.shared.show()
        //            return
        //        }
    }
}

extension PhoenixDetailsPageViewController: PhoenixVideoResolutionDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        self.isDownloadClicked = false
        if (resolution != nil && videoData != nil){
            self.detailsViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
            self.detailsViewModel.isDownloadClicked = false
        }
        
    }
}

extension PhoenixDetailsPageViewController: MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        print("# current progress: \(progress)")
        
        if dataAarray.count > 0{
            if dataAarray[0].contentUuid == content.contentDetails?.movieStreamUniqueId && dataAarray[0].contentParentUuid == content.contentDetails?.contentParentUuid {
                
                //                self.detailsViewModel.downloadButton.progress = Float(progress)
                self.detailsViewModel.downloadButton.progressColor = .clear
                
                if progress == 1.0{
                    self.detailsViewModel.downloadButton.status = .downloaded
                    self.detailsViewModel.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
                    self.tableView.reloadData()
                }else{
                    self.detailsViewModel.downloadButton.status = .downloading
                    self.detailsViewModel.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
                }
            }
        }
    }
    
}

// MARK:- MuviDownloadButton Delegates
extension PhoenixDetailsPageViewController : MuviDownloadButtonDelegate{
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            print(state)
            downloadContentVideo()
            break
        case .downloading, .intermediate:
            print(state)
            break
        case .downloaded:
            print(state)
            break
        }
    }
    func downloadAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        let indexPath = IndexPath(row: sender.tag, section: 0)
        DispatchQueue.main.async {
            guard let cell = self.tableView.cellForRow(at: indexPath) as? PhoenixDetailsPageInfoCell else{return}
            switch state {
            case .download:
                break
            case .downloading, .intermediate:
                break
            case .downloaded:
                break
            }
        }
        
    }
}
// Download Feature End

// MARK: - Handle Header Cell Height Dynamically

extension PhoenixDetailsPageViewController: PhoenixHeaderCellDelegate{
    func updateTableView(noImage: Bool) {
        
    }
    func updateTableView() {
        self.headerHeight = UITableView.automaticDimension
        self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    }
}

extension PhoenixDetailsPageViewController:UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            let isFeed = dataAarray[safe: 0]?.videoDetails?.isLiveFeed == true
            return isFeed && isChatEnabled ? 3 : 2
        }else{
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
        if section == 1 && self.castdetails.count > 0
        {
            headerButton.isHidden = true
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CREDITS)
        } else if section == 2 && relatedcontent_array_Vod.count > 0 {
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            if relatedcontent_total_count > relatedcontent_array_Vod.count {
                headerButton.isHidden = false
            } else {
                headerButton.isHidden = true
            }
        }else if section == 3 && self.detailsViewModel.addOnArray.count > 0{
            headerButton.isHidden = true
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADDONS)
        }
        headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        // if section == 1 || section == 2 {
        if (section == 1 && self.castdetails.count > 0) || (section == 2 && relatedcontent_array_Vod.count > 0) || (section == 3 && self.detailsViewModel.addOnArray.count > 0){
            return 44.0
        }
        return 0.0
        
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if indexPath.section == 0{
            if indexPath.row == 0 {
                if isFullScreen{
                    return UIScreen.main.bounds.size.height
                }else{
                    return UIScreen.main.bounds.size.width * 9/16
                }
            }
            else if indexPath.row == 1 || indexPath.row == 2{
                return UITableView.automaticDimension
            }
        }else if indexPath.section == 1 {
            if self.castdetails.count == 0{
                return 0
            }else{
                let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
                let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
                return (cellWidth * 1.31) + 15
                
            }
            
        }else if indexPath.section == 2{
            if self.relatedcontent_array_Vod.count == 0{
                return 0
            } else {
                //                if self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
                let cellSize = CellSize.shared.getPortrateCellSize()
                let height : CGFloat = cellSize.height
                return height + 15
                //                } else {
                //                  if let cellSize = CellSize.shared.cellSizeRelatedContent{
                //                    let height = cellSize.height
                //                    return height + 45
                //                  } else{
                //                    let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:  self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
                //                    let height = cellSize.height
                //                    return height + 45
                //                  }
                //               }
            }
        }else if indexPath.section == 3{
            if self.detailsViewModel.addOnArray.count == 0{
                return 0
            } else {
                let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
                let addonCellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
                return addonCellWidth
            }
        }
        return .zero
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell: UITableViewCell = UITableViewCell()
        
        if indexPath.section == 0 {
            switch indexPath.row {
            case 0:
                return configHeaderCell(tableView, cellForRowAt: indexPath)
            case 1:
                return configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
            case 2:
                return configureChatCell(tableView, cellForRowAt: indexPath)
            default:
                return UITableViewCell()
            }
        }else if indexPath.section == 1 {
            return self.configCeditCell(tableView, cellForRowAt: indexPath)
        }
        else if indexPath.section == 2 {
            return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
            
        }
        else if indexPath.section == 3 {
            return self.configAddOnContentCell(tableView, cellForRowAt: indexPath)
            
        }
        
        return cell
    }
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ headerCell: PhoenixDetailsPageHeaderCell) {
        // Dheeraj
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.didMove(toParent: self)
        
        if playerViewController.isAdPlaying && playerViewController.isComingFromPIP {
            playerViewController.setAdPlayer(headerCell: headerCell)
        }
        else {
            headerCell.addSubview(playerViewController.playerView)
        }
        
        playerViewController.fromvc = "singlepartvc"
        self.addChild(self.playerViewController)
        
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || (self.muvi_uniq_id == self.appD.currentVideoPlayingId && self.muvi_uniq_id != "") ? false : true
        headerCell.layoutIfNeeded()
        resizePlayer()
        playerViewController.playerView.bringSubviewToFront(headerCell)
        playerViewController.phoenixDetailsPage = self
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.addOnTapped ? self.addOnList?.labelName ?? self.appD.name : self.name, isHidde: !isFullScreen)
        
        if playerViewController.isComingFromPIP {
            headerCell.headerImage.isHidden = true
            //  playerViewController.isComingFromPIP = false
            playerViewController.playerView.isHidden = false
            
            if playerViewController.isAdPlaying {
                headerCell.playButton.isUserInteractionEnabled = false
                
                if !(playerViewController.adsManager?.adPlaybackInfo.isPlaying ?? false) {
                    playerViewController.adsManager?.resume()
                }
            }
            else {
                //Player should pause on maximize if pip is paused
                if playerViewController.playerView.player.isPlaying {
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
    
    func resizePlayer() {
        let indexpath = IndexPath(row: 0, section: 0)

        guard let headerCell = tableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell else {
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
    
    //MARK: - View Trailer
    @objc func viewTrailer(){
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
        self.appD.isTrailerPlaying = true
        trailerButtonTapped = true
        stopCurrentPlayer()
        //        PhoenixPlayerViewController.shared.pausePlayer()
        //        AudioPlayerManager.shared.pause()
        //        NonDRMOfflineViewController.shared.pausePlayer()
        //        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        //        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
        //            return
        //        }
        //        tabBarController.audioStickyPlayer.isHidden = true
        
        let indexpath = IndexPath(row: 0, section: 0)
        
        if let headerCell = tableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell {
            headerCell.headerImage.isHidden = false
            if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
                headerCell.playButton.isHidden = false
            } else {
                headerCell.playButton.isHidden = true
            }
        }
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        self.detailsViewModel.trailerAPiCalled(self.muvi_uniq_id, contentname: self.dataAarray[0].contentName ?? "", desc: self.dataAarray[0].contentDesc ?? "")
        
        //Ad
        self.playerViewController.destroyAdsPlayer()
        self.playerViewController.hidePlayerControls(false)
    }
    
    @objc func addRatingandReview(_ sender: UIButton){
        print(sender)
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
            return
        }
        
        if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_REVIEW_RATING, bundle: nil)
            let reviewratingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.REVIEW_RATING_VIEW_CONTROLLER) as! ReviewRatingViewController
            reviewratingVC.contentUuid = self.muvi_uniq_id
            reviewratingVC.contentName = self.name
            reviewratingVC.shouldShowWriteReview = sender.tag == 1 ? true : false
            self.navigationController?.pushViewController(reviewratingVC, animated: true)
        }else{
            self.gotoLoginPage()
        }
    }
    
    //MARK: - Favourite Action
    @objc func favouriteAction() {
        if self.dataAarray.count > 0 {
            if self.isContentFavourite == 1 {
                self.detailsViewModel.favouriteAction(favKey: "0")
                self.isContentFavourite = 0
            } else {
                self.detailsViewModel.favouriteAction(favKey: "1")
                self.isContentFavourite = 1
            }
        }
    }
    
    @objc func addToListAction(){
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
            self.gotoLoginPage()
            return
        }
        
        if self.dataAarray.count > 0 {
            let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
            vc.contentUuid = self.dataAarray[0].contentUuid ?? ""
            vc.selectedPlaylistType = 1
            vc.isComingFromPlayerVc = false
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            return
        }
    }
    
    //MARK: Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        //TODO - Need to show view all controller
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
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
    
    func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageHeaderCell{
        let cell: PhoenixDetailsPageHeaderCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, for: indexPath) as! PhoenixDetailsPageHeaderCell
        if hasResumed && !self.recentlyWatchedContent {
            cell.playButton.isHidden = true
        } else {
            cell.playButton.isHidden = hidePlayButton
        }
        cell.btnWatchNow.isHidden = true
        cell.btnWatchNow.addTarget(self, action: #selector(trailerFunc(_:)), for: .touchUpInside)
        self.embedMuviPlayer(cell)
        cell.delegate = self
        cell.btnWatchNow.isHidden = true
        cell.selectionStyle = .none
        
        //Set Ads Controls
        VideoAds.shared.setAdsControls(cell)
        ///VideoAds.shared.adsDelegate = self
        
        if self.content_types_id == "3"
        {
            cell.headerImage.kf.setImage(with: URL(string: self.poster!))
            if self.searchComeing == "episodeDetailsSingleTrailer" && self.appD.isReadyToCast == true
            {
                self.tableView.isHidden = false
                cell.playButton.isHidden = true
                cell.headerImage.kf.setImage(with: URL(string: self.banner))
                
            } else if self.content_types_id == "3" && self.appD.isReadyToCast == false
            {
                cell.playButton.isHidden = true
                cell.headerImage.isHidden = true
                cell.gradientOverlay.isHidden = true
                cell.contentView.backgroundColor = UIColor.appbackgroundColor()
            }
            else
            {
                cell.playButton.isHidden = hidePlayButton
            }
            return cell
        }
        else{
            if dataAarray.count > 0{
                if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
                    cell.playButton.isHidden = hidePlayButton
                } else {
                    cell.playButton.isHidden = true
                }
            }
          if self.contentType == 4 || self.contentType == 8{
            cell.playButton.isHidden = true
          }
            self.tableView.alwaysBounceVertical = false
            cell.headerImage.isHidden = self.isPlaying ? true:false
            cell.gradientOverlay.isHidden = false
            cell.contentView.backgroundColor = UIColor.appbackgroundColor()
            if UIDevice.current.orientation.isLandscape
            {
                cell.headerImage.isHidden = true
                self.playerViewController.playerView.isHidden = false
            }
            cell.playButton.addTarget(self, action: #selector(self.goView(_:)), for: .touchUpInside)
            //Comment now
            if  self.dataAarray != nil {
                if dataAarray.count > 0{
                    if self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! != nil && self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! != ""{
                        cell.setCustomImage(posterUrl: self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! ?? "")
                    }else if self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl != nil && self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl != ""{
                        cell.setCustomImage(posterUrl: self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl! ?? "")
                    }else{
                        cell.headerImage.image = UIImage(named: "no_image")
                    }
                    self.poster = self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl ?? ""
                }
            }
            if self.appD.targetName == Target.ThanthiOne && self.appD.ThanthiOneLiveTvUUID == self.permalink {
                cell.headerImage.isHidden = true
                cell.playButton.isHidden = true
                LiveTvPlay()
            }
            return cell
        }
        
    }
    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageInfoCell{
        
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_INFO_CELL, for: indexPath) as! PhoenixDetailsPageInfoCell
        
        //Rating
        cell.btnAddRating.setTitle(" \(LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_RATING))", for: .normal)
        cell.btnAddRating.isHidden = (self.appD.isRatingEnabled || self.appD.isReviewEnabled) ? false : true
        cell.btnAddRating.addTarget(self, action: #selector(self.addRatingandReview(_:)), for: .touchUpInside)
        cell.btnAddRating.tag = 2
        cell.btnType.setTitle(" \("Comedy, Drama")", for: .normal)
        cell.btnType.isHidden = true
        cell.stackTypeRating.isHidden = true
        
        if UserDefaults.standard.string(forKey: "require_registration") != "1" {
            cell.stackTypeRating.isHidden = true
            cell.btnAddRating.isHidden = true
        }
        
        cell.lblReleaseYear.text = " • \("2021-2022")"
        cell.lblReleaseYear.isHidden = true
        
        // Favourite - Show fav button only if enabled in CMS and not for live content
        cell.viewFavourite.isHidden = true
        if appD.favouriteContentEnabled {
            cell.viewFavourite.isHidden = false
        }
        
        //Playlist - Show add_to_playlist button only if enabled in CMS and not for live content
        cell.viewAddToList.isHidden = true
      if let isPlaylistEnabled = UserDefaults.standard.value(forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED) as? String, isPlaylistEnabled == "1", let isFeed = dataAarray.first?.videoDetails?.isFeed,self.contentType != 8,self.contentType != 4 {
            cell.viewAddToList.isHidden = false
        }
        
        cell.btnAddToList.addTarget(self, action: #selector(self.addToListAction), for: .touchUpInside)
        cell.btnAddToList.setImage(UIImage(named: "addToListPlaylist")?.withRenderingMode(.alwaysTemplate), for: .normal)
        cell.btnAddToList.tintColor = .textColor()
        
        // Share
        cell.viewShare.isHidden = false
        cell.btnShare.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
        
        cell.btnType.isHidden = true
        
        cell.btnDownload.tag = indexPath.row
        if self.dataAarray.count > 0 {
            
            //Rating
            if self.dataAarray[0].avgRating ?? 0.0 > 0.0 && self.appD.isRatingEnabled && UserDefaults.standard.string(forKey: "require_registration") == "1" {
                cell.btnRating.isHidden = false
                cell.btnRating.setTitle(" \(self.dataAarray[0].avgRating ?? 0.0) ", for: .normal)
                cell.btnRating.addTarget(self, action: #selector(self.addRatingandReview(_:)), for: .touchUpInside)
                cell.btnRating.tag = 1
            }else{
                cell.btnRating.isHidden = true
            }
            
            //Download
            self.videoDurations = self.dataAarray[0].videoDetails?.duration ?? ""
            let isLiveContent = self.contentType == 4 || self.contentType == 8 ||
                self.detailsViewModel.contentType == 4 || self.detailsViewModel.contentType == 8 ||
                self.dataAarray[0].contentAssetType == 4 || self.dataAarray[0].contentAssetType == 8 ||
                self.dataAarray[0].videoDetails?.isLiveFeed == true || self.dataAarray[0].videoDetails?.isFeed == true ||
                self.dataAarray[0].videoDetails?.isFeed == true ||
                self.isLiveTv ||
                self.detailsViewModel.isContentLive || self.detailsViewModel.isMeetingLive

            if (self.dataAarray[0].offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled && !isLiveContent {
                cell.btnDownload.setup(for: self.dataAarray[0].contentUuid, parentUuid: self.dataAarray[0].contentParentUuid, delegate: self, with: cell.lblDownload)
                cell.btnDownload.delegate = self
                cell.viewDownload.isHidden = false
                if self.detailsViewModel.downloadButton != nil {
                    self.detailsViewModel.downloadButton.delegate = self
                }
                self.detailsViewModel.downloadButton = cell.btnDownload
            }else{
                cell.viewDownload.isHidden = true
                cell.btnDownload.isHidden = true
            }
            self.detailsViewModel.downloadButton = cell.btnDownload
            if self.appD.targetName == "Red Eye Valley" || self.appD.targetName == "Sigma" || isLiveContent {
                cell.viewDownload.isHidden = true
                cell.btnDownload.isHidden = true
            }
            
            //Maturity Rating
            if self.dataAarray.first?.maturityRating  ?? 0 != 0 && appD.isMaturityRatingEnabled{
                cell.btnMaturityRating.isHidden =  false
                cell.btnMaturityRating.setTitle("\(String(self.dataAarray.first?.maturityRating  ?? 0))+", for: .normal)
            } else {
                cell.btnMaturityRating.isHidden =  true
            }
            
            //Title
            cell.lblTitle.text = self.dataAarray[0].contentName?.safeDisplay ?? ""
            cell.lblTitle.font = UIFont.lblBold().withSize(20)
            if UIDevice.current.userInterfaceIdiom == .pad {
                cell.lblTitle.font = UIFont.lblBold().withSize(20)
            }
            
            //Desc
            let contentDesc = self.dataAarray[0].contentDesc ?? ""
            self.story = (contentDesc as NSString).replacingOccurrences(of: "<br>", with: "")
            cell.lblDescription.text = self.story?.htmlToString.safeDisplay ?? ""
            if let text = cell.lblDescription.text, !text.isEmpty {
                cell.lblDescView.isHidden = false
                cell.lblDescBottomConstraint.constant = cell.lblDescription.numoflines ? 25 : 15
            } else {
                cell.lblDescView.isHidden = true
                cell.lblDescBottomConstraint.constant = 0.0
            }
            
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            cell.lblDescription.font = UIFont.lblNormal().withSize(targetName == "Starrrt App" ? 17 : 13)
            
            //Trailer
            if self.dataAarray[0].trailerDetails?.fileUrl != nil && self.dataAarray[0].trailerDetails?.fileUrl != "" {
                cell.trailerButton.isHidden = false
            } else {
                cell.trailerButton.isHidden = true
            }
            cell.trailerButton.addTarget(self, action: #selector(self.viewTrailer), for: .touchUpInside)
            cell.stackRating.isHidden = cell.btnRating.isHidden && cell.btnAddRating.isHidden && cell.btnMaturityRating.isHidden ? true : false
            
            //Cast Details
            if let castDetails = dataAarray[0].castDetails, ContentSupport.shared.getDirectorName(castDetails: castDetails) != ""{
                cell.lblDirectorName.isHidden = false
                cell.stackReleaseRating.isHidden = false
                cell.lblDirectorName.text = ContentSupport.shared.getDirectorName(castDetails: castDetails)
            }else{
                cell.lblDirectedBy.isHidden = true
                cell.stackReleaseRating.isHidden = true
                cell.lblDirectorName.isHidden = true
            }
                    
            //Favourite
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                if self.isContentFavourite == 1 {
                    if appD.targetName == Target.ThanthiOne {
                        cell.btnFevourite.setImage(UIImage(named: "minus"), for: .normal)
                    } else {
                        cell.btnFevourite.setImage(UIImage(named: "favouriteFillIcon"), for: .normal)
                    }
                    cell.btnFevourite.tintColor = UIColor.buttonColor()
                } else {
                    if appD.targetName == Target.ThanthiOne {
                        cell.btnFevourite.setImage(UIImage(named: "plus"), for: .normal)
                    } else {
                        cell.btnFevourite.setImage(UIImage(named: "IconHeart"), for: .normal)
                    }
                    cell.btnFevourite.tintColor = UIColor.textColor()
                }
            } else {
                if appD.targetName == Target.ThanthiOne {
                    cell.btnFevourite.setImage(UIImage(named: "plus"), for: .normal)
                } else {
                    cell.btnFevourite.setImage(UIImage(named: "IconHeart"), for: .normal)
                }
                cell.btnFevourite.tintColor = UIColor.textColor()
            }
            cell.btnFevourite.addTarget(self, action: #selector(self.favouriteAction), for: .touchUpInside)
            
            //MARK: isFeed is true for live content
            if isLiveContent || dataAarray[0].videoDetails?.isFeed == true {
                cell.viewDownload.isHidden = true
                cell.btnDownload.isHidden = true
            }
        }
        
        //Genre
        cell.lblGenre.isHidden = true
        if self.appD.targetName == Target.StripeTV || self.appD.targetName == Target.TribeDigitalTV{
            let customFieldData = self.detailsViewModel.dataAarray.first?.customFieldData
            var rating : String = ""
            var year : String = ""
            var genre : String = ""
            if let customFieldData =  customFieldData {
                for field in customFieldData {
                    switch field.customFieldName {
                    case "Rating":
                        rating = field.customFieldValue ?? ""
                    case "Year":
                        year = field.customFieldValue ?? ""
                    case "Genre":
                        genre = field.customFieldValue ?? ""
                    default:
                        break
                    }
                }
            }
            let finalString = getFormattedText(part1: rating, part2: year, part3: genre)
            cell.lblGenre.isHidden = false
            cell.lblGenre.text = finalString
        }else{
            cell.lblGenre.isHidden = true
        }
        
        self.detailsViewModel.downloadButton = cell.btnDownload
        
        if UserDefaults.standard.string(forKey: "require_registration") == "1" {
            if cell.viewDownload.isHidden, cell.viewShare.isHidden, cell.viewFavourite.isHidden, cell.viewAddToList.isHidden{
                cell.contentActionButtonsView.isHidden = true
            }
        } else {
            cell.contentActionButtonsView.isHidden = true
        }
        
        //Resume Watch
      if self.contentType == 4 || self.contentType == 8{
        self.hidePlayButton = true
        cell.stackStartOver.isHidden = true
      }
       else if self.hasResumed && !self.isPlaying && !self.recentlyWatchedContent{
            cell.stackStartOver.isHidden = false
            self.hidePlayButton = true
            print("Header Play Button ::::: Hide Play Button :::::: ######## ")
        } else {
            cell.stackStartOver.isHidden = true
            if dataAarray.count > 0 {
                if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
                    self.hidePlayButton = false
                    print("Header Play Button ::::: Show Play Button :::::: ######## ")
                } else {
                    self.hidePlayButton = true
                }
            } else {
                self.hidePlayButton = true
            }
        }
        cell.btnResume.addTarget(self, action: #selector (self.resumeCallBack), for: .touchUpInside)
        cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack), for: .touchUpInside)
        
      cell.startDateTime.text = self.detailsViewModel.eventStartDateTime != "" ? "\(self.detailsViewModel.eventStartDateTime.utcToLocal(outputFormat:"dd MMM yyyy, hh:mm a") ?? "")" : ""
      cell.endDateTime.text = self.detailsViewModel.eventEndDateTime != "" ? "- \(self.detailsViewModel.eventEndDateTime.utcToLocal(outputFormat:"dd MMM yyyy, hh:mm a") ?? "")" : ""
    //  cell.liveIcon.isEnabled = detailsViewModel.isContentLive
      cell.liveIcon.backgroundColor = detailsViewModel.isContentLive ? .red : .gray
      cell.customButtonView.isHidden = self.contentType == 4 || self.contentType == 8 ? false : true
      cell.stackLiveView.isHidden = self.contentType == 4 || self.contentType == 8 ? false : true
      cell.watchLiveButton.isHidden = self.contentType == 4 ? (self.isPlaying ? true : false) : (self.isPlaying ? true : !detailsViewModel.isMeetingLive)
      isChatEnabled = self.contentType == 4 || self.contentType == 8  ? cell.watchLiveButton.isHidden == true ? isChatEnabled : cell.watchLiveButton.isHidden : isChatEnabled
      cell.joinMeetingButton.isHidden = self.contentType == 8 ? false : true
      cell.remindMeButton.isHidden  = !detailsViewModel.showRemindmeButton
      cell.remindMeButton.isEnabled = dataAarray.count > 0 ? !(self.dataAarray[0].remindMeEnabled ?? false) : true
      
      cell.watchLiveButton.addTarget(self, action: #selector(self.watchLiveTapped), for: .touchUpInside)
      cell.joinMeetingButton.addTarget(self, action: #selector(self.joinMeetingTapped), for: .touchUpInside)
      cell.remindMeButton.addTarget(self, action: #selector(self.remindMeTapped), for: .touchUpInside)
      
        return cell
    }
    
    func getFormattedText(part1: String?, part2: String?, part3: String?) -> String {
        var finalString = ""
        
        if let part1 = part1, !part1.isEmpty {
            finalString = part1
        }
        
        if let part2 = part2, !part2.isEmpty {
            if !finalString.isEmpty {
                finalString += " • "
            }
            finalString += part2
        }
        
        if let part3 = part3, !part3.isEmpty {
            if !finalString.isEmpty {
                finalString += " • "
            }
            finalString += part3
        }
        
        return finalString
    }
    
    func configCeditCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixCreditsTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixCreditsTableViewCell", for: indexPath) as! PhoenixCreditsTableViewCell
        if self.dataAarray.count > 0, let castDetails = dataAarray[0].castDetails {
            cell.castDetails = castDetails
            print("Cast Details Page Updated :::::::")
        }
        cell.castDelegate = self
        return cell
        
    }
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixRelatedContentTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixRelatedContentTableViewCell", for: indexPath) as! PhoenixRelatedContentTableViewCell
        cell.relatedContentDelegate = self
        cell.relatedContentList = self.relatedcontent_array_Vod
        return cell
    }
    
    func configAddOnContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAddOnTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL, for: indexPath) as! PhoenixAddOnTableViewCell
        cell.addOnContentDelegate = self
        cell.addOnList = self.detailsViewModel.addOnArray
        return cell
    }
    
    func fullScreenClosedSetup(){
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.tableView.contentOffset = CGPoint(x:0.0, y:-20.0)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.tableView.isScrollEnabled = true
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.updatePollViewConstratints(isLandscape: false)
        self.updateChatViewConstraints(isLandscape: false)
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
        self.backButton.isEnabled = true
    }
    
    func fullScreenStartSetup(){
        if self.dataAarray.count > 0{
            self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
        }else{
            self.tableView.scrollsToTop = true
        }
        self.appD.restrictRotation = .landscapeRight
        self.view.backgroundColor = UIColor.appbackgroundColor()
        UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.tableView.contentOffset = CGPoint(x:0.0, y:0.0)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        self.tableView.isScrollEnabled = false
        self.tableView.beginUpdates()
        self.tableView.endUpdates()
        //   self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
        self.updatePollViewConstratints(isLandscape: true)
        self.updateChatViewConstraints(isLandscape: true)
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stickyPlayerTableSpacing == nil {
            stickyPlayerTableSpacing = StickyAudioPlayerTableSpacing(tableView: tableView, tabBarController: tabBarController, additionalSpacing: 16)
        }
        stickyPlayerTableSpacing?.updateInsets()
        resizePlayer()
    }
    
    func ambienceMenuClicked() {
        
        
        if self.isInternetAvailable{
            
            if (defaults.string(forKey: "Keylogin") != nil){
                
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
                viewController.ambienceMenuFrom = .detailPage
                viewController.modalPresentationStyle = .fullScreen
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
                
            }else{
                self.gotoLoginPage()
            }
        }else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
        
    }
}

extension PhoenixDetailsPageViewController:RelatedContentDelegate{
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
            return
        }
        
        self.detailsViewModel.contentType = 2
        self.detailsViewModel.playEndLevelChild(content: content, isChildClicked: true)
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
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


extension PhoenixDetailsPageViewController : CastDetailsDelegate {
    func goToCastVC(castDetail: Muvi6APISDK.CastDetails) {
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
            return
        }
        
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixCastDetailsViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CAST_DETAILS_VIEW_CONTROLLER) as! PhoenixCastDetailsViewController
        viewController.castDetails = castDetail
        viewController.castUuid = castDetail.castUuid
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
}

//--Anu
extension PhoenixDetailsPageViewController {
    @objc func playButtonTapped(_ sender: UIButton){
        self.detailsViewModel.goView(sender)
    }
}

extension PhoenixDetailsPageViewController: PlayerDelegate{
    func pauseAd() {
        ///self.adsPlayPause()
    }
    
    func adPlayCompleted() {
        //        print("#####Ads Event: adPlayCompleted")
        //        let indexpath = IndexPath(row: 0, section: 0)
        //        let headerCell = tableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
        //        headerCell?.headerImage.isHidden = true
        //        playerViewController.playerView.isHidden = false
    }
    
    
    func previoutButtonTapped(media: MediaQueueModel) {
        
    }
    
    func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool) {
        
    }
    
    
    //Polls
    func pollsButtonTapped(status: Bool) {
        if status == true {
            self.showPollView()
        }
    }
    
    func backButtonTabbed() {
        self.setChromeCast()
        self.isFullScreen = false
        self.navigationController?.navigationBar.isHidden = false
        if trailerButtonTapped{
            trailerButtonTapped = false
            self.isPlaying = false
            DispatchQueue.main.async {
                self.playerViewController.playerView.isHidden = true
                let indexpath = IndexPath(row: 0, section: 0)
                let headerCell = self.tableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
                headerCell?.headerImage.isHidden = false
                if self.dataAarray.count > 0{
                    if self.dataAarray[0].videoDetails?.hlsPath != nil && self.dataAarray[0].videoDetails?.hlsPath != "" {
                        headerCell?.playButton.isHidden = false
                    } else {
                        headerCell?.playButton.isHidden = true
                    }
                }
            }
        }
        self.tableView.reloadData()
        fullScreenClosedSetup()
        if self.addOnTapped{
            if self.appD.isExpPictureInPicture{
                updatePIPData()
            }
            else{
                self.stopVideoPlayer()
            }
        }
    }
    
    func fullscreenButtonTapped(isFullScreen:Bool,isVideoVertical:Bool,item: MuviPlayerItem?) {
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
    
    func playbackDidEnd() {
        
        print("playbackDidEnd Details#####")
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        
        self.appD.currentVideoPlayingId = ""
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        self.hidePollView()
        let indexPath = IndexPath(row: 0, section: 0)
        self.tableView.reloadRows(at: [indexPath], with: .automatic)
        if self.appD.airplayConnected == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        if self.appD.comingFromSingleVODAddon{
            self.appD.comingFromSingleVODAddon = false
        }
        if isFullScreen || trailerButtonTapped || self.addOnTapped{
            isFullScreen = false
            trailerButtonTapped = false
            self.addOnTapped = false
            playerViewController.updatePollButtonConstraints(isFullView: false)
            playerViewController.updateFastForwardButtonConstraints(isFullView: false)
            fullScreenClosedSetup()
        }
    }
    
    func airPlayConnectionChanged(status: Bool) {
        if status == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
    
    func airPlayConnected(status: Bool) {
        if status == true || self.isPlaying == true {
            self.googleCastButton.isHidden = true
            return
        } else {
            self.setCastBtn()
        }
    }
}

extension PhoenixDetailsPageViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        
    }
    func isAudioPlaying(status: Bool) {
        
    }
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        
    }
}

extension PhoenixDetailsPageViewController: NonDRMOfflinePlayerDelegate{
    func playbackDidEnd(player: MuviPlayer.MuviVideoPlayer) {
        //
    }
    
    func backButtonTapped() {
        if self.appD.airplayConnected == true {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        self.trailerButtonTapped = false
        
    }
}

//MARK: - Chromecast
extension PhoenixDetailsPageViewController {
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
}

extension PhoenixDetailsPageViewController : UITabBarControllerDelegate{
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        print("tabbar")
    }
}

extension PhoenixDetailsPageViewController {
    @objc func resumeCallBack(){
        self.hideStartOverStack()
        self.goView(UIButton())
    }
    
    @objc func startOverCallBack(){
        self.hideStartOverStack()
        self.appD.startOverVOD = true
        self.goView(UIButton())
    }
    
    func hideStartOverStack(){
        self.hasResumed = false
        let index = IndexPath(row: 1, section: 0)
        self.tableView.reloadRows(at: [index], with: .automatic)
    }
}

//MARK: - Share
extension PhoenixDetailsPageViewController {
    @objc func shareBtnTapped() {
        guard self.dataAarray.count > 0 else {
            self.window.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        DispatchQueue.main.async {
            //            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
            //                self.gotoLoginPage()
            //                return
            //            }
            
            ProgressIndicator.shared.show()
            
            let contentData = self.dataAarray[0]
            let deeplinkData = Deeplink(contentUuid: contentData.contentUuid,
                                        rootParentUuid: contentData.contentUuid,
                                        seasonUuid: "",
                                        structureUuid: self.structureUuid,
                                        isParent: "\(contentData.isParent ?? 1)",
                                        contentLevel: "0",
                                        contentAssetType: "\(self.contentType ?? 1)",
                                        isPlaylist: "0",
                                        contentCreatedBy: contentData.contentCreatedBy,
                                        maturityRating: "\(contentData.maturityRating ?? 0)",
                                        userType: contentData.userType,
                                        contentName: contentData.contentName,
                                        contentPoster: contentData.posters?.mobileApps?[0].fileUrl ?? "")
            deeplinkData.shareContent(from: self)
            return
        }
    }
}

extension PhoenixDetailsPageViewController{
  @objc func watchLiveTapped(){
    self.goView(UIButton())
  }
  
  @objc func joinMeetingTapped(){
    self.detailsViewModel.joinMeetingTapped = true
    self.goView(UIButton())
  }
  
  @objc func remindMeTapped(){
    self.detailsViewModel.remindMeApiCalling(contentUuid: self.dataAarray[0].contentUuid ?? "")
  }
}

extension PhoenixDetailsPageViewController:PhoenixAddOnContentDelegate{
    func contentClicked(addOnDetails: AddOnList?){
        self.addOnTapped = true
        self.detailsViewModel.addOnTapped = true
        self.addOnList = addOnDetails
        
        //Do not hide audio mini player when doc content is tapped
        if addOnDetails?.mediaType == 3 {
            self.fromAddOn = true
        }
        
        self.goView(UIButton())
    }
    
    func openVideoPlayer(addOnDetails:AddOnList?)
    {
        stopCurrentPlayer()
        self.playerViewController.playerView.isHidden = false
        let muviPlayerData = MuviPlayerModel(videoURL: addOnDetails?.mediaDetails?.fileUrl ?? "")
        
        self.playerViewController.muviPlayerData = muviPlayerData
        self.playerViewController.contentName = addOnDetails?.labelName ?? ""
        
        self.playerViewController.isPlaylist = 0
        self.playerViewController.isVideoAddon = true
        self.playerViewController.isTrailer = false
        self.playerViewController.pollButton.isHidden = true
        
        self.playerViewController.isFullScreen = true
        self.isFullScreen = true
        
        self.playerViewController.initialPlayerSetup()
        self.fullScreenStartSetup()
    }
    
    func openAudioPlayer(addOnDetails:AddOnList?){
        self.appD.currentQueue.removeAll()
        self.appD.isAudioAddonPlaying = true
        
        let currentSong = QueueModel(name: addOnDetails?.labelName ?? "", permalink:"", movieStreamID:"", movieStreamUniqID:"", uniq_id:"" , posterUrl:"", bannerUrl:"" , content_types_id: "2", cast:"",0, isLive: (addOnDetails?.mediaDetails?.isFeed == true) ? 1 : 0)
        self.appD.currentQueue.append(currentSong)
        
        let audioModel = AudioPlayerModel()
        audioModel.hlsPath = addOnDetails?.mediaDetails?.hlsPath ?? ""
        audioModel.audioUrl = addOnDetails?.mediaDetails?.fileUrl ?? ""
        
        //Audio live
        let audioURL: String = audioModel.getAudioURL()
        AudioPlayerManager.shared.play(urlString: audioURL)
        
        DispatchQueue.main.async {
            self.addMiniView()
            ProgressIndicator.shared.hide()
      }
   }
    
    func addMiniView(){
        let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
        self.appD.isComingFromOffline = false
        self.appD.isAudioChannelPlaying = false
      
        viewcontroller.isPlaylist = 0
        viewcontroller.rootParentUuid = ""
        
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        
        //MARK: Audio ad
        tabBarController.audioStickyPlayer.isHidden = true
        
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
            
            print("$$ audio play 000")
        }
        let playerVC = PhoenixAudioMiniViewController.shared
        
        if let selectedViewController = tabBarController.selectedViewController as? UINavigationController{
            playerVC.hidesBottomBarWhenPushed = true
            playerVC.isComingFromOffline = false
            self.appD.expandViewShowing = true
            selectedViewController.pushViewController(playerVC, animated: true)
        }
    }
    
    func openDocument(addOnDetails:AddOnList?) {
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
            if tabBarController.audioStickyPlayer.isHidden == false && !AudioPlayerManager.shared.isPlaying() {
                self.appD.fromAddon = true
            }
            else {
                self.appD.fromAddon = false
            }
        }
        
        let previewController = QLPreviewController()
        previewController.dataSource = self
        self.getPreviewItem(addOnDetails: addOnDetails) { url in
            if url != nil{
                if QLPreviewController.canPreview(self.filePath! as QLPreviewItem){
                    previewController.currentPreviewItemIndex = 0
                    DispatchQueue.main.async {
                        self.present(previewController, animated: true,completion: nil)
                    }
                }
            }
        }
        //        filePath = getPreviewItem(mediaDetails: addOnDetails?.mediaDetails)
        //        if filePath != nil{
        //            if QLPreviewController.canPreview(filePath as QLPreviewItem){
        //                previewController.currentPreviewItemIndex = 0
        //                DispatchQueue.main.async {
        //                    self.present(previewController, animated: true,completion: nil)
        //                }
        //            }
        //        }
        
    }
    
    func getPreviewItem(addOnDetails:AddOnList?,completed: @escaping(URL?) -> Void){
        
        if let url = addOnDetails?.mediaDetails?.fileUrl{
            URLSession.shared.dataTask(with: URL(string: url)!) { data, response, error in
                guard let data = data else{
                    return
                }
                
                let fileName = (addOnDetails?.labelName ?? "") + "." + (addOnDetails?.mediaDetails?.fileName?.pathExtension ?? "")
                self.filePath = FileManager().temporaryDirectory.appendingPathComponent(fileName)
                if let fileUrl = self.filePath{
                    do{
                        try data.write(to:fileUrl,options: .atomic)
                        completed(fileUrl)
                    }catch{
                        print("unsupported file url")
                    }
                }
                
            }.resume()
        }
    }
    
}

extension PhoenixDetailsPageViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
        return filePath! as QLPreviewItem
    }
}


extension String {
  func utcToLocal(
    inputFormat: String = "yyyy-MM-dd HH:mm:ss",
    outputFormat: String = "dd/MM/yy HH:mm"
  ) -> String? {
    let formatter = DateFormatter()
    formatter.dateFormat = inputFormat
    formatter.timeZone = TimeZone(abbreviation: "UTC")
    
    guard let date = formatter.date(from: self) else {
      return nil
    }
      formatter.timeZone = .current
      formatter.dateFormat = outputFormat
      return formatter.string(from: date)
    }
}


//MARK: - Live Chat
extension PhoenixDetailsPageViewController : ChatViewDelegate {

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
