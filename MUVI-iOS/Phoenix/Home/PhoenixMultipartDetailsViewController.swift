//
//  PhoenixMultipartDetailsViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 16/11/22.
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
import QuickLook

class PhoenixMultipartDetailsViewController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var multipartTableView: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?
    @IBOutlet weak var bottomSheetView: UIView!
    @IBOutlet weak var seasonListTableView: UITableView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var bottonSheetHeaderLabel: UILabel!
    @IBOutlet weak var bottonSheetHeaderView: UIView!
    //NSLayoutConstraint
    @IBOutlet weak var bottonSheetHeightConstraint: NSLayoutConstraint!
    
//    //VARIABLES
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var headerHeight = CGFloat(0.0)
    var currentConnectivityType : ConnectivityType?
    var shimmer: VodMultiPartShimmer!
    var levelConfigHeading: LevelConfigData?
    var alertUtility = AlertUtility()
    let apiQueue = OperationQueue()
    var permalink: String?
    var structureUuid: String?
    var contentDesc = ""
    var contentName = ""
    var maturityRating = ""
    var rating : Double = 0.0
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
    var afterloginDownloadButtonClicked = false
    var movie_stream_uniq_id:String!
    
    //Video Details Variables
    var playerViewController = PhoenixPlayerViewController.shared
    var hidePlayButton = true {
        didSet {
            if hasResumed {
                hidePlayButton = true
            }
        }
    }
    var hideDownloadButton = true
    var hideTrailerButton = true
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
//    var isRootParent = false
    var path = ""
    let multipartViewModel = MultipartViewModel()
    var headerCell : PhoenixDetailsPageHeaderCell?
    //Button Sheet
    var isButtonSheetShowing: Bool = false
    private var shouldRestoreAudioStickyPlayerAfterSeasonPopup = false
    var seasonDataArray: [ContentList] = []
    var seasonHeaderName : String = ""
    var seasonButtonTitle : String = ""
    var episodeName: String = ""
    var currentSelectedSeason = 0
    var allowedLevel = 0
    var isLoadedFirst = false
    var selectedCellIndex : Int?
    var rootParentUuid = ""
    var mainParentUuid = ""
    var isComingFromSettings : Bool = false
    var watchHistoryChildUuid: String?
    var trailerButtonTapped : Bool = false
    var comingFromLoginPage : Bool = false
    var playNextSeasonFirstContent : Bool = false
    var playLastSeasonLastContent : Bool = false
    var contentParentUuid = ""{
        didSet{
            isParent = (contentParentUuid != "")
        }
    }
    
    var parentContentList: ParentContentList?{
        didSet {
            self.multipartTableView.reloadData()
        }
    }
    var episodeContentList : ParentContentList?{
        didSet {
            if seasonDataArray.count > 0 {
                let seasonData = seasonDataArray.filter({
                    if $0.contentUuid == self.multipartViewModel.selectedSeasonUUID{
                        self.currentSelectedSeason = seasonDataArray.firstIndex(where: {$0.contentUuid == self.multipartViewModel.selectedSeasonUUID}) ?? 0
                        return true
                    }
                    return false
                })
                //            self.seasonHeaderName = ((seasonData.count > 0) ? seasonData[0].contentName : seasonDataArray[0].contentName) ?? ""
                self.seasonButtonTitle = ((seasonData.count > 0) ? seasonData[0].contentName : seasonDataArray[0].contentName) ?? ""
                self.multipartViewModel.seasonNumber = ((seasonData.count > 0) ? seasonData[0].contentUuid : seasonDataArray[0].contentUuid) ?? ""
                self.multipartViewModel.seasonName = ((seasonData.count > 0) ? seasonData[0].contentName : seasonDataArray[0].contentName) ?? ""
                self.multipartViewModel.seasonPoster = (seasonData.count > 0) ? seasonData[0].posters?.mobileApps?[0].fileUrl ?? "" : seasonDataArray[0].posters?.mobileApps?[0].fileUrl ?? ""
                self.seasonListTableView.reloadData()
                //            self.multipartTableView.reloadData()
            }
        }
    }
   
    //Set the Category Array when the Data is Set
    var selectedChildData : ContentList? {
        didSet {
            self.updateCategoriesArray()
        }
    }
    var playNextLessonContent :Bool = false
    var nextMedia = MediaQueueModel()
    var nextMediaChild : ContentList?
    var isAutoPlay = false
    private var playingSeasonChildren: [ContentList]?
    private var playingSeasonIndex: Int?
    
    //Favourite Content
    var isFavouriteContent : Int = 0
    var isAChildContent : Bool = false
  
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    
    //Live Chat
    private var chatInnerView: ChatView!
    var portraitConstraints: [NSLayoutConstraint] = []
    var landscapeConstraints: [NSLayoutConstraint] = []
    private let dimView = UIView()
    private let bottomSheet = UIView()
    private var isChatEnabled = false
    private var hasCalledChatAvailabilityAPI = false
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var categoriesArray: [String] = [String]()
    var totalEpisodeCount = 0
    var googleCastButton = GCKUICastButton()
    
    var hideStartOver = false
    var contentseasonuuid = ""
    var hasResumed: Bool = false
    var showPlayButton: Bool = false
    var isResumeFetched: Bool = false
    var isPlayAllChild: Bool = false
    
    var filePath:URL?
    var addOnTapped = false
    var addOnList : AddOnList?
    var fromAddOn = false
    var bulkdownload = BulkDownload()
    var fromsearchvc: Bool = false
  
    var backButton = UIBarButtonItem()
    
    //TableView
    var section0Rows: [Section0Row] {
        var rows: [Section0Row] = [.header, .info]

        if selectedChildData?.videoDetails?.isLiveFeed == true && isChatEnabled {
            rows.append(.chat)
        }

        rows.append(.season)

        return rows
    }
  
    var recentlyWatchedContent = false
    var recentWatchAPICalled = false

  
    //MARK: - LifeCycle Method
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stickyPlayerTableSpacing == nil {
            stickyPlayerTableSpacing = StickyAudioPlayerTableSpacing(tableView: multipartTableView, tabBarController: tabBarController, additionalSpacing: 16)
        }
        stickyPlayerTableSpacing?.updateInsets()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.initialSetup()
        self.setUpCallBack()
        // self.getContentLevel()
        self.getContentDetails()
        self.setUpNavigationBarMenu()
        self.setUpTableView()
        self.setUpSeasonTableView()
        self.setupBottomSheet()
        // playerViewController.setupPictureInPicture()
        playerViewController.playerDelagte = self
        playerViewController.onChatTap = { [weak self] in
            print("Live button tapped")
            self?.showChatView()
        }
        changeStatusBarStyle()
        self.setupChildContent()
        self.setUpPollView()
        self.setUpChatView()
        NotificationCenter.default.addObserver(self, selector: #selector(self.adError), name:Notification.Name(rawValue: "adError"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateCastButton), name:Notification.Name(rawValue: "update_cast"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.castMediaLoaded), name:Notification.Name(rawValue: "CastMediaLoded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.failedCastingMedia), name:Notification.Name(rawValue: "failed_cast"), object: nil)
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
    override func viewDidAppear(_ animated: Bool) {
        print("appeared")
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if self.headerCell != nil && !self.appD.comingFromLoginPage{
            self.embedMuviPlayer(headerCell!)
        }
        self.appD.comingFromLoginPage = false
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(isFullScreen, animated: false)
        disableIQKeyboardManager()
        playerViewController.playerDelagte = self

        self.setChromeCast()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.appD.allowRotate = false
        if self.appD.comingFromLoginPage && !isPlaying { isChatEnabled = false }
      //  hidePlayButton = !self.isEpisode
        self.backButton.isEnabled = true
        self.multipartViewModel.isDownloadClicked = self.isDownloadClicked
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            if self.appD.bulkDownload && episodeContentList?.childContent?.count ?? 0 > 0 {
                self.fetchBulkDownloadData(frompayment: true, allowedlevel: self.allowedLevel)
            }
            else {
                self.multipartViewModel.actionAfterPayment()
            }
        }
        else if self.isDownloadClicked{
            self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id, true)
        }

        MuviDownloadManager.shared.delegate = self
        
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
        if !self.appD.comingFromLoginPage{
            self.multipartTableView.reloadData()
        }
        if self.appD.comingFromMultiVODAddon && playerViewController.isComingFromPIP{
            self.addOnTapped = true
            playerViewController.isFullScreen = true
            self.isFullScreen = true
            self.shimmer.stopShimmeringEffect()
            fullScreenStartSetup()
        }
        
        if playerViewController.isComingFromPIP {
            self.appD.currentVideoPlayingId = self.addOnTapped ? "" : self.permalink
            self.updateChatAvailability(for: self.permalink ?? "")
            self.multipartTableView.reloadData()
        }
      if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
        tabBarController.updateAudioStricyPlayerPortion(viewController: self)
      }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        enableIQKeyboardManager()

        self.appD.currentVideoPlayingId = ""
        if !trailerButtonTapped{
            let indexpath = IndexPath(row: 0, section: 0)
            let headerCell = multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
            headerCell?.headerImage.isHidden = false
            if self.selectedChildData != nil{
                if selectedChildData?.videoDetails?.hlsPath != "" && selectedChildData?.videoDetails?.hlsPath != nil{
                    self.hidePlayButton = false
                }else{
                    //                                    self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                    self.hidePlayButton = true
                }
            }
            
            headerCell?.playButton.isHidden = hidePlayButton
            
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
                        print("Go to PIP Here.....")
                        if self.appD.isExpPictureInPicture {
                            self.updatePIPData()
                        } else {
                            self.stopVideoPlayer()
                        }
                    }
                    
                }
            }
            self.playerViewController.playerView.isHidden = true
        }
      //  self.isDownloadClicked = false
          //  self.playerViewController.playerView.player.pause()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        SocketManager.shared.disconnect()
        self.chatInnerView.chatModel.messages.removeAll()
    }
    
    //MARK: - Initial Setup for the VC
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
    }
    
    //MARK: - Setup Bottom Sheet
    func setupBottomSheet(){
        self.bottomSheetView.backgroundColor = UIColor.clear
        self.bottomSheetView.isHidden = true
        self.bottonSheetHeaderView.backgroundColor = UIColor.tabBarColor()
        self.closeButton.backgroundColor = UIColor.tabBarColor()
        self.closeButton.tintColor = UIColor.textColor()
        self.closeButton.layer.cornerRadius = self.closeButton.frame.size.height / 2
        self.closeButton.layer.masksToBounds = true
        self.bottonSheetHeightConstraint.constant = 0
        self.closeButton.addTarget(self, action: #selector(self.closeButtonAction), for: .primaryActionTriggered)
    }
    
    //MARK: - Table View Setup
    func setUpTableView(){
        self.setBackgroundColor()
        self.multipartTableView.delegate = self
        self.multipartTableView.dataSource = self
        self.multipartTableView.tableFooterView = UIView()
//        self.multipartTableView.rowHeight = UITableView.automaticDimension
        self.multipartTableView.backgroundColor = UIColor.clear
        if #available(iOS 15.0, *) {
            multipartTableView.sectionHeaderTopPadding = 0
        }
        
        //Table header Cell // Player Cell
        self.multipartTableView.register(UINib(nibName: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL)
        
        // Content Info Table View Cell
        self.multipartTableView.register(UINib(nibName: "PhoenixDetailsPageInfoCell", bundle: nil), forCellReuseIdentifier: "PhoenixDetailsPageInfoCell")
        
        //Season Details Table View Cell
        self.multipartTableView.register(UINib(nibName: "PhoenixSeasonDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixSeasonDetailsTableViewCell")
        
        
        //Credits Table View Call
        self.multipartTableView.register(UINib(nibName: "PhoenixCreditsTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixCreditsTableViewCell")
        
        //Related Table View Cell
        self.multipartTableView.register(UINib(nibName: "PhoenixRelatedContentTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixRelatedContentTableViewCell")
        
        //Add On Table View Cell
        self.multipartTableView.register(UINib(nibName: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL)
        
        self.multipartTableView.register(ChatOverlayCell.self, forCellReuseIdentifier: ChatOverlayCell.identifier)

    }
    
    //MARK: - Season POP UP Table View
    func setUpSeasonTableView(){
        self.seasonListTableView.backgroundColor = UIColor.tabBarColor()
        self.seasonListTableView.delegate = self
        self.seasonListTableView.dataSource = self
        self.seasonListTableView.register(UINib(nibName: Storyboard.PHOENIX_SEASON_LIST_TABLEVIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_SEASON_LIST_TABLEVIEW_CELL)
        self.seasonListTableView.separatorColor = UIColor.placeHolderColor()
    }
    
    //MARK: - Setup Navigation Bar Menu
    func setUpNavigationBarMenu() {
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        
        backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        self.navigationItem.leftBarButtonItem = backButton
        self.navigationItem.removeBarButtonGlass()
    }
    
    func updatePIPData(){
        playerViewController.multipartPIPViewController = self
        playerViewController.playerDelagte = self
        if #available(iOS 14.0, *){
            playerViewController.shouldPIPStop = false
            self.appD.pictureInPictureController.startPictureInPicture()
            self.appD.playerBrightness = UIScreen.main.brightness
        }
        self.appD.comingFromMultiDetails = self.addOnTapped ? false : true
        self.appD.comingFromMultiVODAddon = self.addOnTapped ? true : false
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingFromDownloads = false
        self.appD.comingFromEpgDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromSingleAODAddon = false
        self.appD.comingFromMultiAODAddon = false
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromMultiDOCAddon = false
        self.appD.permalink = self.permalink ?? ""
        if self.addOnTapped{
            self.appD.name = self.addOnList?.mediaType != 3 ? self.addOnList?.labelName ?? self.appD.name : self.appD.name
        }else{
            self.appD.name = self.contentName
        }
     //   self.appD.name = (self.addOnTapped && self.addOnList?.mediaType != 3 ? self.addOnList?.labelName ?? self.appD.name : self.contentName)
        self.appD.structureUuid = self.structureUuid ?? ""
        self.appD.contentParentUuid = self.contentParentUuid
        self.appD.rootParentUuid = self.rootParentUuid
        self.appD.path = self.path
        self.appD.parentid = self.mainParentUuid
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
    
    //MARK: - Show AIR Play
    func showAirPlayAlert() {
        self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE))
    }
    
    //MARK: - Back Action
    @objc func backAction(){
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
    
    //MARK: - Get Config Level for Multipart
    func getContentLevel(){
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        if let levelConfigData = levelConfigCacheData {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                self.levelConfigHeading = levelConfigData.data?.contentSettings
                let _ = self.levelConfigHeading?.levelStructures?.filter({
                    if  $0.structureUuid == self.structureUuid{
                        self.allowedLevel = $0.allowedLevel ?? 0
                        return true
                    }
                    return false
                })
                
//                for i in 0..<(self.levelConfigHeading?.levelStructures!.count)! {
//                    let levelStructures = self.levelConfigHeading?.levelStructures![i]
//                    if (self.structureUuid == levelStructures?.structureUuid) && levelStructures?.allowedLevel == 2  {
//                        self.multipartViewModel.getLavel1Data(parentUuid: self.permalink ?? "")
//                        self.multipartViewModel.getRelatedContent(contentUuid: self.episodeContentList?.contentUuid ?? "")
//                    } else if (self.structureUuid == levelStructures?.structureUuid) && levelStructures?.allowedLevel == 3 {
//                        self.multipartViewModel.getChildContent(permalink: self.permalink ?? "")
//                        self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
//                    }
//                }
            } catch let myJSONError {
                print(myJSONError)
            }
        }
    }
    
    func getContentDetails(){
        self.allowedLevel = self.getContentLevel(structureUuid: self.structureUuid ?? "")
        self.multipartViewModel.allowedLevel = self.allowedLevel
        self.multipartViewModel.rootParentUuid = self.rootParentUuid
        self.multipartViewModel.contentParentUuid = self.contentParentUuid
        self.multipartViewModel.getContentDetails(permalink: self.permalink ?? "")
        self.muvi_uniq_id = self.permalink ?? ""
        self.isResumeFetched = false
        self.isPlayAllChild = false
        if self.allowedLevel == 2 {
            if (self.rootParentUuid == self.contentParentUuid) &&
               (permalink != self.rootParentUuid && permalink != self.contentParentUuid) {
                print("Resume Watch ::::: Child Clicked :::::: 2 Level")
                print("2 Level Content :::::: Child Level")
            } else if (self.rootParentUuid == self.contentParentUuid) && (permalink == self.rootParentUuid && permalink == self.contentParentUuid) {
                print("2 Level Content :::::: Parent Level")
                print("Resume Watch ::::: Parent Clicked :::::: 2 Level")
                self.getResumeStatus(permalink: self.rootParentUuid)
            }
            if isParent{
                //MARK: End level child
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.contentParentUuid
                self.multipartViewModel.selectedSeasonUUID = self.contentParentUuid
                self.multipartViewModel.seasonNumber = self.contentParentUuid
                self.multipartViewModel.getChildContent(permalink: self.contentParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                self.multipartViewModel.selectedContentUuid = self.permalink ?? ""
                if fromsearchvc {
                    self.multipartViewModel.getParentDetails(permalink: self.contentParentUuid)
                }
            }else{
                //MARK: Root Parent
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.mainParentUuid != "" ? self.mainParentUuid : self.permalink ?? ""
                self.multipartViewModel.selectedSeasonUUID = self.permalink ?? ""
                self.multipartViewModel.seasonNumber = self.permalink ?? ""
                self.multipartViewModel.getChildContent(permalink: self.permalink ?? "")
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }
        }else{
            if rootParentUuid == permalink{
                //MARK: Root Parent
                print("Resume Watch ::::: Root Parent Clicked :::::: 3 Level")
                print("3 Level Content :::::: Root Parent Level")
                self.multipartViewModel.isRootParent = true
                self.multipartViewModel.parentUuid = self.permalink ?? ""
                if !self.contentParentUuid.isEmpty && self.contentParentUuid != self.rootParentUuid {
                    self.multipartViewModel.selectedSeasonUUID = self.contentParentUuid
                }
                self.multipartViewModel.getChildContent(permalink: self.permalink ?? "")
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                self.getResumeStatus(permalink: self.rootParentUuid)
            }else if contentParentUuid == rootParentUuid{
                //MARK: Parent(Season)
                print("3 Level Content :::::: Parent Level")
                print("Resume Watch ::::: Season Clicked :::::: 3 Level")
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.permalink ?? ""
                self.multipartViewModel.selectedSeasonUUID = self.permalink ?? ""
                self.multipartViewModel.seasonNumber = self.permalink ?? ""
                //                if self.contentParentUuid == "" {
                //                    self.contentParentUuid = self.permalink ?? ""
                //                } For Banner redirection Code is Commented
                if appD.targetName == Target.ThanthiOne {
                    self.muvi_uniq_id = self.contentParentUuid
                }
                self.multipartViewModel.getChildContent(permalink: self.contentParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.rootParentUuid)
                self.multipartViewModel.getRelatedContent(contentUuid: self.rootParentUuid)
                self.getResumeStatus(permalink: self.rootParentUuid)
            }else{
                //MARK: End level child
                print("3 Level Content :::::: Child Level")
                print("Resume Watch ::::: End Level Child Clicked :::::: 3 Level")
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = contentParentUuid
                self.multipartViewModel.selectedSeasonUUID = contentParentUuid
                self.multipartViewModel.seasonNumber = contentParentUuid
                self.multipartViewModel.getChildContent(permalink: self.rootParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                self.hasResumed = false
            }
        }
    }


  //MARK: - Setup Child Content For My Favourite
  func setupChildContent(){
    self.allowedLevel = self.getContentLevel(structureUuid: self.structureUuid ?? "")
    self.multipartViewModel.allowedLevel = self.allowedLevel
    if self.allowedLevel == 2 {
      if (self.contentParentUuid == self.rootParentUuid) && (self.permalink != self.contentParentUuid && self.permalink != self.rootParentUuid){
        self.isAChildContent = true
        self.isPlayAllChild = false
      } else {
        self.isAChildContent = false
        self.isPlayAllChild = false
      }
    } else {
      if (self.contentParentUuid != self.rootParentUuid) && (self.permalink != self.contentParentUuid && self.permalink != self.rootParentUuid) {
        self.isAChildContent = true
        self.isPlayAllChild = false
      } else {
        self.isAChildContent = false
        self.isPlayAllChild = false
      }
    }
    
  }
    
    //MARK: - Setup Call Backs
    private func setUpCallBack(){
        multipartViewModel.watchHistoryChildDetailsLoaded = { [weak self] child in
            self?.prepareWatchHistoryChild(child)
        }
        //Hide Table View
        multipartViewModel.hideTableView = { success in
            if success {
                self.multipartTableView.isHidden = true
            }
        }
        
        //Show Hide Shimmer
        multipartViewModel.showHideShimmerEffect = { success in
            if success {
                if !self.isLoadedFirst {
                    self.shimmer.startShimmeringEffect()
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now()+2.0, execute: {
                    self.shimmer.stopShimmeringEffect()
                    if self.playNextSeasonFirstContent{
                        self.playNextSeasonFirstContent = false
                        guard 0 < self.episodeContentList?.childContent?.count ?? 0 else { return }
                        self.nextMediaChild =  self.episodeContentList?.childContent?[0]
                        self.childClickAction(indexValue: 0, isAutoPlay: false)
                        self.goView(isAutoPlay: true)
                    }
                    if self.playLastSeasonLastContent {
                        self.playLastSeasonLastContent = false
                        guard 0 < self.episodeContentList?.childContent?.count ?? 0 else { return }
                        self.nextMediaChild =  self.episodeContentList?.childContent?[(self.episodeContentList?.childContent?.count ?? 0) - 1]
                        self.childClickAction(indexValue: (self.episodeContentList?.childContent?.count ?? 0) - 1, isAutoPlay: false)
                        self.goView(isAutoPlay :true)
                    }
                })
            }
        }
        
        multipartViewModel.updatePlayerControls = { prevMedia, nextMedia in
            
            if let currentPrevMedia = prevMedia {
                self.playerViewController.playerView.controls?.rewindButton?.isEnabled = true
                self.playerViewController.prevMedia = currentPrevMedia
            } else {
                self.playerViewController.playerView.controls?.rewindButton?.isEnabled = false
            }
            if let currentNextMedia = nextMedia {
                self.playerViewController.playerView.controls?.forwardButton?.isEnabled = true
                self.playerViewController.nextMedia = currentNextMedia
            } else {
                self.playerViewController.playerView.controls?.forwardButton?.isEnabled = false
            }
            
        }
        
        //RELOAD TABLE ROWS
//        multipartViewModel.reloadTableViewRows = { row, section in
//            self.multipartTableView.reloadRows(at: [IndexPath(row: row, section: section)] , with: .none)
//        }
//
//        //RELOAD TABLEVIEW SECTION
//        multipartViewModel.reloadTableViewSection = { index in
//            self.multipartTableView.reloadSections(IndexSet(integer: index), with: .none)
//        }
        
        //SHOW NO DATA ALERT
        multipartViewModel.showNoDataAlert = { success, message in
            if success {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA), isPushed: true)
            }
        }
        
        //SHOW INVALID ALERT
        multipartViewModel.showInvalidContentAlert = { success in
            if success {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
            }
        }
        
        multipartViewModel.setResumeDetails = { success in
            self.hasResumed = success
            self.showPlayButton = !success
            DispatchQueue.main.async {
                self.multipartTableView.reloadRows(at: [
                    IndexPath(row: 0, section: 0),
                    IndexPath(row: 1, section: 0)
                ], with: .automatic)
            }
        }
        
        //SET EPISODE CONTENT RESPONSE
        multipartViewModel.setEpisodeContentResponse = { data,totalEpisodes,page,isFromCache,fromBulkDownload in
            //MARK: Bulk Download - Fetch child contents for downloading
//            if fromBulkDownload {
//                self.totalEpisodeCount = totalEpisodes
//                self.setBulkEpisode(episodes: data)
//                return
//            }
            
            self.totalEpisodeCount = totalEpisodes
            
            if page != 1{
                if let episodes = data.childContent
                {
                    for episode in episodes{
                        self.episodeContentList?.childContent?.append(episode)
                    }
                }
            }
            else{
                self.episodeContentList = nil
                self.episodeContentList = data

                let currentSeasonUuid = data.contentUuid
                    ?? data.childContent?.first?.contentParentUuid
                    ?? self.multipartViewModel.parentUuid

                if let currentSeasonIndex = self.seasonDataArray.firstIndex(where: {
                    $0.contentUuid == currentSeasonUuid
                }) {
                    let currentSeasonName = self.seasonDataArray[currentSeasonIndex].contentName ?? ""
                    self.currentSelectedSeason = currentSeasonIndex
                    self.seasonHeaderName = currentSeasonName
                    self.seasonButtonTitle = currentSeasonName
                    self.multipartViewModel.selectedSeasonUUID = currentSeasonUuid
                    self.multipartViewModel.seasonName = currentSeasonName
                }
            }
            print("Total Episodes Are :- \(totalEpisodes), episodes in array are :- \(self.episodeContentList?.childContent?.count ?? 0),page is :- \(page) ")
            if self.episodeContentList?.childContent?.count ?? 0 < totalEpisodes && !isFromCache{
                self.multipartViewModel.getLavel1Data(parentUuid: self.episodeContentList?.childContent?.first?.contentParentUuid ?? "",page: page+1,perPage: 50)
                return
            }
            
            if self.fromsearchvc {
                print("$$$ from search", self.permalink)
                let selected_ChildData = self.episodeContentList?.childContent?.filter({ $0.contentUuid == self.permalink })
                if selected_ChildData?.count ?? 0 > 0 {
                    self.multipartViewModel.setChildDataForDownload(data: selected_ChildData![0])
                }
            }
            
            //Set the Child Data for first Time
            if let episodeData = self.episodeContentList?.childContent {
                if self.isLoadedFirst && !(self.watchHistoryChildUuid != nil && self.selectedChildData != nil){
                    if (self.rootParentUuid != self.permalink) && (self.rootParentUuid == self.contentParentUuid){
                        episodeData.map({data in
                            if data.contentUuid == self.permalink{
                                self.permalink = ""
                                self.selectedChildData = data
                                self.multipartViewModel.selectedChildData = data
                                if data.videoDetails?.hlsPath != "" && data.videoDetails?.hlsPath != nil{
                                    self.hidePlayButton = false
                                }else{
                                    self.hidePlayButton = true
                                }
                                self.setEpisodeData(episodeData: data)
                            }
                        })
                    }
                    else if (self.rootParentUuid != self.permalink) && (self.rootParentUuid != self.contentParentUuid) {
                        episodeData.map({data in
                            if data.contentUuid == self.permalink{
                                self.permalink = ""
                                self.selectedChildData = data
                                self.multipartViewModel.selectedChildData = data
                                if data.videoDetails?.hlsPath != "" && data.videoDetails?.hlsPath != nil{
                                    self.hidePlayButton = false
                                }else{
                                    self.hidePlayButton = true
                                }
                                if data.trailerDetails?.fileUrl != "" && data.trailerDetails?.fileUrl != nil{
                                    self.hideTrailerButton = false
                                }else{
                                    self.hideTrailerButton = true
                                }
                                self.setEpisodeData(episodeData: data)
                            }
                        })
                    }
                }
                
                //Play all button for first Content
                if episodeData.count > 0 {
                    if let videoURLOfFisrtEpisode = episodeData.first?.videoDetails?.fileUrl {
                        if self.isResumeFetched {
                            self.hidePlayButton = false
                            self.setChildDataForPlayAll(data: episodeData.first)
                        }
                    } else {
                        self.hidePlayButton = true
                    }
                }
            }
            
            self.multipartTableView.reloadData()
            ProgressIndicator.shared.hide()
        }

        
        //SET CHILD CONTENT RESPONSE
        multipartViewModel.setChildContentResponse = { data in
            self.parentContentList = data
            self.rating = self.parentContentList?.avgRating ?? 0.0
            self.contentName = self.parentContentList?.contentName ?? ""
            self.contentDesc = self.parentContentList?.contentDesc ?? ""
            if self.parentContentList?.maturityRating ?? 0 != 0
            {
                self.maturityRating = "\(String(self.parentContentList?.maturityRating ?? 0))+"
            }

            if self.parentContentList?.trailerDetails?.fileUrl != "" && self.parentContentList?.trailerDetails?.fileUrl != nil{
                self.hideTrailerButton = false
            }else{
                self.hideTrailerButton = true
            }
            //For Fav or Not
            if let isFav = self.parentContentList?.isFavourite {
                self.isFavouriteContent = isFav
            }
            if let childPoster = self.parentContentList?.banners?.mobileApps?[0].fileUrl {
                self.poster =  childPoster
            } else {
                self.poster = self.parentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
            }
          if let dataArray = self.parentContentList?.childContent, dataArray.count > 0 {
                self.seasonDataArray.removeAll()
                self.seasonDataArray.append(contentsOf: dataArray)
                
                if self.seasonDataArray.count > 0 {
                    let targetIndex = self.seasonDataArray.firstIndex(where: {
                        (!self.contentParentUuid.isEmpty && $0.contentUuid == self.contentParentUuid) ||
                        (!self.multipartViewModel.selectedSeasonUUID.isEmpty && $0.contentUuid == self.multipartViewModel.selectedSeasonUUID)
                    }) ?? 0
                    
                    self.currentSelectedSeason = targetIndex
                    let selectedSeason = self.seasonDataArray[targetIndex]
                    self.seasonHeaderName = selectedSeason.contentName ?? ""
                    self.seasonButtonTitle = selectedSeason.contentName ?? ""
                    self.multipartViewModel.selectedSeasonUUID = selectedSeason.contentUuid ?? ""
                    self.multipartViewModel.seasonNumber = selectedSeason.contentUuid ?? ""
                    self.multipartViewModel.seasonName = selectedSeason.contentName ?? ""
                    self.multipartViewModel.seasonPoster = selectedSeason.posters?.mobileApps?[0].fileUrl ?? ""
                }
            }
            self.seasonListTableView.reloadData()
            if let child = self.selectedChildData {
                self.prepareWatchHistoryChild(child)
            }
        }
        
        //MARK: - Set Addon Data
        multipartViewModel.setAddOnContentData = {success in
            self.multipartTableView.reloadSections(IndexSet(integer: 3), with: .none)
        }
        
        multipartViewModel.playAddOnContent = { result in
            if self.addOnList?.mediaType == 1{
              self.openVideoPlayer(addOnDetails:self.addOnList)
            }else if self.addOnList?.mediaType == 2{
                self.openAudioPlayer(addOnDetails: self.addOnList)
            }else if self.addOnList?.mediaType == 3{
                self.openDocument(addOnDetails: self.addOnList)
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
        
        //MARK: - Go To Trailer Player
        multipartViewModel.gotoPlayerViewController = { success, data, code in
            if success {
//                let playerViewController = NonDRMOfflineViewController.shared
//                playerViewController.playerDelagte = self
//                playerViewController.isFullScreen = true
//                playerViewController.muviPlayerData = data
//                playerViewController.isComingFromOffline = false
//                playerViewController.modalPresentationStyle = .fullScreen
//                self.appD.restrictRotation = .landscape
//                UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
//                UIViewController.attemptRotationToDeviceOrientation()
//                DispatchQueue.main.async {
//                    if self.appD.topViewController() != playerViewController{
//                        self.present(playerViewController, animated: true) {
//                            playerViewController.initializePlayer()
//                        }
//                    }
//                }
                self.isPlaying = true
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.muviPlayerData = data
                self.playerViewController.contentName = self.contentName
                self.playerViewController.muviPlayerData?.contentParentUuid = self.contentParentUuid

                self.playerViewController.isPlaylist = 0
                self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                self.playerViewController.customData.contentName = self.contentName
                self.playerViewController.customData.contentCreatedBy = data.contentCreatedBy ?? ""
                self.playerViewController.customData.userType = data.userType ?? ""
                self.playerViewController.pollButton.isHidden = true
                self.playerViewController.isTrailer = true
                self.playerViewController.isVideoAddon = false
                self.playerViewController.isFullScreen = true
                self.isFullScreen = true
                self.fullScreenStartSetup()
                self.playerViewController.initialPlayerSetup()
            }
        }
        
        //Go To PLayer
        multipartViewModel.playerViewControllerForVideo = { data in
//                let playerViewController = MuviPlayerViewController.shared
                self.backButton.isEnabled = true
                if data.videoUrl != ""{
                    if self.playNextLessonContent {
                        self.playerViewController.prepareNextEpisodePlayback()
                    }
                    self.isPlaying = true
                    self.updateChatAvailability(for: self.selectedChildData?.contentUuid ?? "")
                    self.addOnTapped = false
                    self.appD.currentVideoPlayingId = self.muvi_uniq_id
                    self.hidePlayButton = true
                    self.permalink = data.contentUniqID ?? ""
                    self.playerViewController.playerView.isHidden = false
                    self.playerViewController.muviPlayerData = data
                    self.playerViewController.contentName = self.contentName
                    self.playerViewController.muviPlayerData?.contentParentUuid = self.contentParentUuid
                    self.playerViewController.isPlaylist = 0
                    self.playerViewController.playerState = .play
                    self.playerViewController.isTrailer = false
                    self.playerViewController.isVideoAddon = false
                    
                    //Polls Check
                    print("Categories UUID Found:::: \(self.categoriesArray)")
                    print("Content UUID::: \(data.contentUniqID ?? "")")
                    self.hidePollView()
                    self.pollsViewModel.newPollData.removeAll()
                    self.playerViewController.isPollShowing = false
                    if self.categoriesArray.count > 0 {
                        self.pollsViewModel.category = self.categoriesArray
                        self.pollsViewModel.contentUuid = data.contentUniqID ?? ""
                    }
                    
                    self.playerViewController.initialPlayerSetup()
                    self.playerViewController.playerView.play()
                    if self.playNextLessonContent{
                        self.playNextLessonContent = false
                        self.contentName = self.nextMedia.content_title
                        self.contentDesc = self.nextMediaChild?.contentDesc ?? ""
                        self.multipartViewModel.castDetails = self.nextMediaChild?.castDetails ?? [CastDetails]()
                        self.multipartViewModel.getAddonDetails(contentUuid: self.nextMediaChild?.contentUuid ?? "")
                        self.multipartViewModel.getRelatedContent(contentUuid: self.nextMediaChild?.contentUuid ?? "")
                        self.multipartTableView.reloadData()
                    }
                    if self.appD.isAutoPlayEnable {
                        self.playerViewController.getMediaQueue(stream_uniq_id: self.permalink ?? "")
                    }
                    
                    //Custom data for medialog
                    self.playerViewController.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                    self.playerViewController.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                    self.playerViewController.customData.contentName = self.contentName
                    self.playerViewController.customData.contentCreatedBy = data.contentCreatedBy ?? ""
                    self.playerViewController.customData.userType = data.userType ?? ""
                }
                else{
                    self.playerViewController.playerView.player.pause()
                    if self.isAutoPlay{
                        self.playerViewController.initialPlayerSetup(isAutoplay: self.isAutoPlay)
                    }
                    self.playNextLessonContent = false
                    self.nextMedia = MediaQueueModel()
                    self.nextMediaChild = nil
                    self.isAutoPlay = false
                    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DETAILS_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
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
        
        //User Interaction on Table
//        multipartViewModel.userInteractionTable = { success in
//            if success {
//                self.multipartTableView.isUserInteractionEnabled = true
//            } else {
//                self.multipartTableView.isUserInteractionEnabled = false
//            }
//        }
        
        //go To LoginPage
        multipartViewModel.goToLoginPage = { success in
            ProgressIndicator.shared.hide()
            if success {
                
                if self.appD.airplayConnected == true {
                    self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                }
    
                self.gotoLoginPage()
            }
        }
        
        //send To Payment View Controller
        multipartViewModel.sendToPaymentViewController = { data, bulkdownload in
            //TODO: - Send to Phoenix Payment VC
            self.goToPaymentVc(data: data, bulkdownload: bulkdownload)
        }
        
        //show Payment Alert Action
        multipartViewModel.showPaymentAlertAction = { alert in
            // If next content is not monetized and air play is connected, replace current player item to nil to avoid video playback
            self.backButton.isEnabled = true
            if self.appD.airplayConnected {
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            }
            
            if self.multipartViewModel.isAutoPlay{
                self.multipartViewModel.isAutoPlay = false
                self.playerViewController.playerView.player.pause()
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }else{
                self.present(alert, animated: true, completion: nil)
            }
        }
        
        //MARK: - Reload Table View
        multipartViewModel.reloadTableView = { success in
            self.multipartTableView.reloadData()
        }
        
        //MARK: - Go To Video Resolution Controller
        multipartViewModel.goToVideoResolutionController = { data,success in
            if success {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "PhoenixVideoResolutionViewController") as! PhoenixVideoResolutionViewController
                destination.modalPresentationStyle = .overFullScreen
                destination.delegate = self
                destination.currentVideoData = data
                self.tabBarController?.present(destination, animated: false, completion: nil)
            }
        }
        
        //MARK: - Show Audio Mini View Call Back
        multipartViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
            if success {
                //Push Notification
                self.appD.homeAodData = audiodata ?? nil
                
                if self.isPlaying{
                    self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                    self.playbackDidEnd()
                }
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = false
                viewcontroller.posterUrl = self.multipartViewModel.endLevelChildPoster
                viewcontroller.name = self.multipartViewModel.endLevelChildName
                viewcontroller.rootParentUuid = audiodata?.rootParentUuid
                viewcontroller.maturityRatingMinAge = audiodatamodel?.maturityRating ?? 0
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = self.multipartViewModel.endLevelChildName
                viewcontroller.customData.contentCreatedBy = audiodata?.contentCreatedBy ?? ""
                viewcontroller.customData.userType = audiodata?.userType ?? ""
                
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
                
        //MARK: - Reload Table View
        multipartViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        multipartViewModel.showToastMessage = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            self.playNextLessonContent = false
        }

      //MARK: - Show Internet
      multipartViewModel.noInternet = { success in
        if success {
          if self.noInternetView != nil {
            self.noInternetView.isHidden = false
          }
          self.multipartTableView.isScrollEnabled = false
          self.multipartTableView.isUserInteractionEnabled = false
          ProgressIndicator.shared.hide()
        }
      }
        
        multipartViewModel.chromecastResponse = { success in
            self.googleCastButton.isHidden = true
        }
        
        Chromecast.shared.response = { sessionend in
            self.setChromeCast()
        }
        
        multipartViewModel.stopVideoPlayer = { success, isautoplay in
            if isautoplay {
                self.playerViewController.showPlayerControllers = true
                self.playerViewController.playerView.isHidden = false
                self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: false, playPreRollAd: false)
                return
            }
            
            self.stopCurrentPlayer()
        }
        
        multipartViewModel.hideAirPlayPlayer = { success in
            if success {
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
                let indexpath = IndexPath(row: 0, section: 0)
                let headerCell = self.multipartTableView.cellForRow(at: indexpath) as! PhoenixDetailsPageHeaderCell
                headerCell.headerImage.isHidden = false
                headerCell.playButton.isHidden = false
                headerCell.playButton.isUserInteractionEnabled = true
                self.isPlaying = false
                self.playerViewController.isComingFromPIP = false
                self.playerViewController.playerView.isHidden = true
                self.hidePlayButton = false
                if self.isFullScreen || self.trailerButtonTapped{
                    self.isFullScreen = false
                    self.trailerButtonTapped = false
                    self.multipartTableView.beginUpdates()
                    self.multipartTableView.endUpdates()
                    self.multipartTableView.layoutIfNeeded()
                    self.fullScreenClosedSetup()
                }
            }
        }
        
        multipartViewModel.showToast = { message in
            UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        multipartViewModel.setAllChildResponse = { seasonuuid, childlist, totalchild, page, iscache, frombulkdownload, allowedlevel in
            if frombulkdownload {
                self.setBulkEpisode(seasonuuid: seasonuuid, episodes: childlist)
                return
            }
        }
        
        multipartViewModel.streamRestriction = {
            self.backButton.isEnabled = true
            
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                self.googleCastButton.isHidden = false
            }
        }
    }
    
    
    //MARK: - Get Resume Status
    func getResumeStatus(permalink: String){
        self.multipartViewModel.getPlayerResumeStatus("", permalink, 1, 0) { success, message in
            if success {
                self.isResumeFetched = true
                let haseResume = (self.multipartViewModel.resumeData?.isResume == 1)
                self.hasResumed = haseResume
                self.showPlayButton = !haseResume
                print("Play Button Should Show ::: \(!haseResume)")
                DispatchQueue.main.async {
                    self.multipartTableView.reloadRows(at: [
                        IndexPath(row: 0, section: 0),
                        IndexPath(row: 1, section: 0)
                    ], with: .automatic)
                }
            }
        }
    }
    
    //MARK: Set Episode data
    private func prepareWatchHistoryChild(_ child: ContentList) {
        guard let childUuid = watchHistoryChildUuid, !childUuid.isEmpty,
              allowedLevel == 2, child.contentUuid == childUuid,
              permalink == childUuid else { return }
        selectedChildData = child
        isAChildContent = true
        isPlayAllChild = false
        multipartViewModel.selectedChildData = child
        multipartViewModel.childForDownload = child
        multipartViewModel.selectedContentUuid = childUuid
        multipartViewModel.structureUuid = child.structureUuid ?? structureUuid ?? ""
        multipartViewModel.contentLevel = child.contentLevel ?? 1
        multipartViewModel.contentName = child.contentName ?? ""
        multipartViewModel.Isparent = "1"
        setEpisodeData(episodeData: child)
        hidePlayButton = isPlaying || (child.videoDetails?.hlsPath ?? "").isEmpty
        hideTrailerButton = (child.trailerDetails?.fileUrl ?? "").isEmpty
        shimmer.stopShimmeringEffect()
        multipartTableView.reloadData()
    }

    func setEpisodeData(episodeData:ContentList){
        self.rating = episodeData.avgRating ?? 0.0
        self.contentName = episodeData.contentName ?? ""
        self.contentDesc = episodeData.contentDesc ?? ""
        if let childPoster = episodeData.banners?.mobileApps?[0].fileUrl {
          self.poster =  childPoster
        } else {
          self.poster = episodeData.posters?.mobileApps?[0].fileUrl ?? ""
        }
        self.episodeName = episodeData.contentName ?? ""
        self.seasonHeaderName = seasonButtonTitle
        self.permalink = episodeData.contentUuid
//        if self.isEpisode{
//            self.multipartViewModel.contentUuid = self.permalink ?? ""
//            self.multipartViewModel.getVideoDetails("", "")
//        }
        self.multipartViewModel.castDetails = episodeData.castDetails ?? [CastDetails]()
        
        if (episodeData.offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled {
            self.hideDownloadButton = false	
        }  else {
            self.hideDownloadButton = true
        }
      
      if self.recentlyWatchedContent && !self.recentWatchAPICalled{
        self.recentWatchAPICalled = true
        self.isAChildContent = true
        self.goView()
      }
    }
  
    //MARK: - Back functionality
    @objc func dissmiss(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - Season Buttom Action
    @objc func seasonButtonAction(){
        self.seasonListTableView.reloadData()
        self.bottonSheetHeaderLabel.text = self.parentContentList?.contentName ?? ""
        self.bottonSheetHeaderLabel.textColor = UIColor.textColor()
        self.bottonSheetHeaderLabel.font = UIFont.lblBold().withSize(20)
        self.bottomSheetView.isHidden = false
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
            self.shouldRestoreAudioStickyPlayerAfterSeasonPopup =
                self.shouldRestoreAudioStickyPlayerAfterSeasonPopup || !tabBarController.audioStickyPlayer.isHidden
            tabBarController.audioStickyPlayer.isHidden = true
        }
        let totalSeasons = self.seasonDataArray.count
        let dynamicHeight : CGFloat = CGFloat(totalSeasons * 44) + 120
        let height : CGFloat = self.view.frame.size.height / 2
        UIView.animate(withDuration: 0.1, animations: {
            if dynamicHeight > height {
                self.bottonSheetHeightConstraint.constant = height
            } else {
                self.bottonSheetHeightConstraint.constant = dynamicHeight
            }
            self.view.layoutIfNeeded()
        }) { (status) in
            self.isButtonSheetShowing = true
            UIView.animate(withDuration: 0.1, animations: {
                if dynamicHeight > height {
                    self.bottonSheetHeightConstraint.constant = height
                } else {
                    self.bottonSheetHeightConstraint.constant = dynamicHeight
                }
                self.view.layoutIfNeeded()
            }) { (status) in
                
            }
        }
    }
    
    //MARK: - Season Close Button
    @objc func closeButtonAction(){
        self.bottomSheetView.isHidden = true
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController,
           self.shouldRestoreAudioStickyPlayerAfterSeasonPopup {
            tabBarController.audioStickyPlayer.isHidden = false
        }
        self.shouldRestoreAudioStickyPlayerAfterSeasonPopup = false
        if (isButtonSheetShowing){
            UIView.animate(withDuration: 0.1, animations: {
                self.bottonSheetHeightConstraint.constant = 0
                self.view.layoutIfNeeded()
            }) { (status) in
                self.isButtonSheetShowing = false
                UIView.animate(withDuration: 0.1, animations: {
                    self.bottonSheetHeightConstraint.constant = 0
                    self.view.layoutIfNeeded()
                }) { (status) in
                // not to be used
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
        
        self.multipartViewModel.isDownloadClicked = false
        self.comingFromLoginPage = true
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    
    //MARK: - Go to Payment VC
    func goToPaymentVc(data: String, bulkdownload: Bool = false){
        //MARK: - Send to Phoenix Payment VC
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.page = data
        paymentVc.isMultipartContent = true
        paymentVc.bulkdownload = bulkdownload
        
        //MARK: Bulk Download
        if bulkdownload {
            if self.allowedLevel == 3 {
                self.appD.selectedContentUUID = self.rootParentUuid
                paymentVc.multiPartContentUUIDs.append(self.rootParentUuid)
                paymentVc.multiPartContentUUIDs.append(self.contentParentUuid)
            }
            else if self.allowedLevel == 2 {
                self.appD.selectedContentUUID = self.contentParentUuid
                paymentVc.multiPartContentUUIDs.append(self.contentParentUuid)
            }
        }
        else {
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
            }
        }
       
        paymentVc.allowedlevel = self.allowedLevel
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
}
extension PhoenixMultipartDetailsViewController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        if tableView == self.multipartTableView {
            return 4
        } else {
            return 1
        }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.multipartTableView {
            if section == 0 {
                return section0Rows.count
            } else {
                return 1
            }
        } else {
            return self.seasonDataArray.count
        }
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if tableView == self.multipartTableView {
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
                headerButton.isHidden = true
                headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CREDITS)
            } else if section == 2 {
                if self.multipartViewModel.relatedcontent_total_count > self.multipartViewModel.relatedcontent_array_Vod.count {
                    headerButton.isHidden = false
                } else {
                    headerButton.isHidden = true
                }
                headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            }else if section == 3{
                headerButton.isHidden = true
                headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADDONS)
            }
            headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
            return headerView
        } else {
            return UIView()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if tableView == self.multipartTableView {
            if (section == 1 && self.multipartViewModel.castDetails.count ?? 0 > 0) || (section == 2 && self.multipartViewModel.relatedcontent_array_Vod.count > 0) || (section == 3 && self.multipartViewModel.addOnArray.count > 0){
                 return 44.0
             }
             return 0.0
        } else {
            return 0.0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView == self.multipartTableView {
            if indexPath.section == 0 {
                let rowType = section0Rows[indexPath.row]

                switch rowType {

                case .header:
                    if isFullScreen {
                        return UIScreen.main.bounds.height
                    } else {
                        return UIScreen.main.bounds.width * 9 / 16
                    }

                case .info:
                    return UITableView.automaticDimension

                case .chat:
                    return UITableView.automaticDimension

                case .season:
                    return getSeasonHeight()
                }
            } else if indexPath.section == 1{
                if self.multipartViewModel.castDetails.count == 0{
                    return 0
                }
                let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
                let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
                return (cellWidth * 1.31) + 15
                
            } else if indexPath.section == 2 {
                if self.multipartViewModel.relatedcontent_array_Vod.count == 0{
                    return 0
                } else {
                    if self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
                        let cellSize = CellSize.shared.getPortrateCellSize()
                        let height : CGFloat = cellSize.height
                        return height + 15
                    } else {
                        if let cellSize = CellSize.shared.cellSizeRelatedContent{
                            let height : CGFloat = cellSize.height
                            return height + 15
                        }else{
                            let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
                            let height : CGFloat = cellSize.height
                            return height + 15
                        }
                    }
                }
            }else if indexPath.section == 3{
                if self.multipartViewModel.addOnArray.count == 0{
                    return 0
                } else {
                    let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
                    let addonCellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
                    return addonCellWidth
                }
            }
            return .zero
        } else {
            return 44.0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.multipartTableView {
            let cell: UITableViewCell = UITableViewCell()
            if indexPath.section == 0 {
                switch section0Rows[indexPath.row] {

                case .header:
                    return configHeaderCell(tableView, cellForRowAt: indexPath)

                case .info:
                    return configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)

                case .chat:
                    return configureChatCell(tableView, cellForRowAt: indexPath)

                case .season:
                    return configSeasonTableCell(tableView, cellForRowAt: indexPath)
                }
            } else if indexPath.section == 1 {
                return self.configCeditCell(tableView, cellForRowAt: indexPath)
            } else if indexPath.section == 2 {
                return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
            }else if indexPath.section == 3 {
                return self.configAddOnContentCell(tableView, cellForRowAt: indexPath)
            }
            return cell
        } else {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_SEASON_LIST_TABLEVIEW_CELL, for: indexPath) as? PhoenixSeasonListTableViewCell else {
                return UITableViewCell()
            }
            cell.backgroundColor = UIColor.tabBarColor()
            cell.seasonTitleLable.text = self.seasonDataArray[indexPath.row].contentName ?? ""
            if indexPath.row == self.currentSelectedSeason {
                cell.seasonIconCheck.image = UIImage(named: "icon_check")?.withRenderingMode(.alwaysTemplate)
                cell.seasonIconCheck.tintColor = UIColor.buttonColor()
            } else {
                cell.seasonIconCheck.image = UIImage(named: "Icon_uncheck")?.withRenderingMode(.alwaysTemplate).alpha(0.9)
                cell.seasonIconCheck.tintColor = UIColor.descriptionTextColor()
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == self.seasonListTableView {
            if self.isPlaying && self.playingSeasonChildren == nil {
                self.playingSeasonChildren = self.episodeContentList?.childContent
                self.playingSeasonIndex = self.seasonDataArray.firstIndex(where: {
                    $0.contentUuid == self.contentParentUuid
                }) ?? self.currentSelectedSeason
            }
            self.setSeason(indexPath.row)
        }
    }
    
    func setSeason(_ indexValue : Int){
        reinitializePIPValues()
        if Reachability.isConnectedToNetwork() == true {
          if let seasonContentUuid = self.seasonDataArray[indexValue].contentUuid {
              ProgressIndicator.shared.show()
              self.episodeContentList?.childContent?.removeAll()
              self.multipartViewModel.parentUuid = ""
              self.multipartViewModel.selectedSeasonUUID = seasonContentUuid
              self.multipartViewModel.seasonNumber = seasonContentUuid
              self.multipartViewModel.seasonName = self.seasonDataArray[indexValue].contentName ?? ""
              self.multipartViewModel.seasonPoster = self.seasonDataArray[indexValue].posters?.mobileApps?[0].fileUrl ?? ""
              self.multipartViewModel.getLavel1Data(parentUuid: seasonContentUuid)
              self.currentSelectedSeason = indexValue
//                self.seasonHeaderName = self.seasonDataArray[indexPath.row].contentName ?? ""
              self.seasonButtonTitle = self.seasonDataArray[indexValue].contentName ?? ""
              self.closeButtonAction()
              isLoadedFirst = true
          }
          if let seasonPoster = self.seasonDataArray[indexValue].posters{
              self.multipartViewModel.seasonPoster = seasonPoster.mobileApps?[0].fileUrl ?? ""
          }

        } else {
          if self.noInternetView != nil {
            self.noInternetView.isHidden = false
          }
          self.multipartTableView.isScrollEnabled = false
          self.multipartTableView.isUserInteractionEnabled = false
          ProgressIndicator.shared.hide()
        }
      }
    
    func getSeasonHeight() -> CGFloat {

        guard let childContent = episodeContentList?.childContent else {
            if allowedLevel != 2 {
                return seasonDataArray.count > 1 ? 44.0 : 0
            } else {
                return 0
            }
        }

        if let posters = childContent.first?.posters,
           let imageUrl = posters.mobileApps?.first?.fileUrl,
           !imageUrl.isEmpty {

            let cellSize = CellSize.shared.cellSizeEpisodeVideo ??
                           CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: imageUrl)

            return cellHeightForEpisode(cellSize: cellSize)

        } else {

            let cellSize = CellSize.shared.getPortrateCellSize()

            if allowedLevel == 2 {
                return (childContent.count > 5)
                    ? seasonCellWithHeader(cellSize: cellSize)
                    : seasonCellWithOutHeader(cellSize: cellSize)
            } else {
                return (seasonDataArray.count > 0)
                    ? seasonCellWithHeader(cellSize: cellSize)
                    : seasonCellWithOutHeader(cellSize: cellSize)
            }
        }
        
       /* {
            if let _ = self.episodeContentList?.childContent{
                if let _ = self.episodeContentList?.childContent?[0].posters
                {
                    if let imageUrl = self.episodeContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl, imageUrl != "" {
                        if let cellSize = CellSize.shared.cellSizeEpisodeVideo{
                            return cellHeightForEpisode(cellSize: cellSize)
                        }else{
                            let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:imageUrl)
                            return cellHeightForEpisode(cellSize: cellSize)
                        }
                    }
                    else{
                        let cellSize = CellSize.shared.getPortrateCellSize()
                        if self.allowedLevel == 2 {
                            if self.episodeContentList?.childContent?.count ?? 0 > 5 {
                                return seasonCellWithHeader(cellSize: cellSize)
                            } else {
                                return seasonCellWithOutHeader(cellSize: cellSize)
                            }
                        } else {
                            if self.seasonDataArray.count > 0 {
                                return seasonCellWithHeader(cellSize: cellSize)
                            } else {
                                return seasonCellWithOutHeader(cellSize: cellSize)
                            }
                        }
                    }
                } else {
                  let cellSize = CellSize.shared.getPortrateCellSize()
                  if self.allowedLevel == 2 {
                    if self.episodeContentList?.childContent?.count ?? 0 > 5 {
                      return seasonCellWithHeader(cellSize: cellSize)
                    } else {
                      return seasonCellWithOutHeader(cellSize: cellSize)
                    }
                  } else {
                    if self.seasonDataArray.count > 0 {
                     return seasonCellWithHeader(cellSize: cellSize)
                    } else {
                     return seasonCellWithOutHeader(cellSize: cellSize)
                    }
                  }
                }
            } else {
              if self.allowedLevel != 2 {
                if self.seasonDataArray.count > 1 {
                  return 44.0
                } else {
                  return 0
                }
              } else {
                return 0
              }
            }
            
        }*/
    }
    
    func cellHeightForEpisode(cellSize:CGSize) -> CGFloat{
      if self.allowedLevel == 2 {
        if self.episodeContentList?.childContent?.count ?? 0 > 5 {
         return seasonCellWithHeader(cellSize: cellSize)
        } else {
         return seasonCellWithOutHeader(cellSize: cellSize)
        }
      } else {
        if self.seasonDataArray.count > 1 {
         return seasonCellWithHeader(cellSize: cellSize)
        } else {
            if self.episodeContentList?.childContent?.count ?? 0 > 5 {
                return seasonCellWithHeader(cellSize: cellSize)
            } else {
                return seasonCellWithOutHeader(cellSize: cellSize)
            }
        }
      }
    }

    //MARK: - Season Cell With Header
    func seasonCellWithHeader(cellSize: CGSize) -> CGFloat {
      if cellSize.height > cellSize.width {
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 2.5
        let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
        return (cellWidth * 1.5) + 50
      } else {
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 2.5 : 1.2
        let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
        return (cellWidth * 0.568) + 50
      }
    }
    //MARK: - Season Cell Without Header
  func seasonCellWithOutHeader(cellSize: CGSize) -> CGFloat {
    if cellSize.height > cellSize.width {
      let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 2.5
      let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
      return (cellWidth * 1.5) + 10
    } else {
      let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 2.5 : 1.2
      let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
      return (cellWidth * 0.568) + 10
    }
  }
    
    override func viewWillTransition(to size: CGSize,
                                     with coordinator: UIViewControllerTransitionCoordinator) {

        super.viewWillTransition(to: size, with: coordinator)

        coordinator.animate(alongsideTransition: nil) { _ in

            self.multipartTableView.beginUpdates()
            self.multipartTableView.endUpdates()

            self.multipartTableView.reloadSections(
                IndexSet(integer: 0),
                with: .none
            )
        }
    }
    
    //MARK: - configHeaderCell
    func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageHeaderCell {
        let cell: PhoenixDetailsPageHeaderCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_HEADER_CELL, for: indexPath) as! PhoenixDetailsPageHeaderCell
        //cell.btnBack.addTarget(self, action: #selector(self.dissmiss(_:)), for: .touchUpInside)
        //cell.btnWatchNow.addTarget(self, action: #selector(trailerFunc(_:)), for: .touchUpInside)
        self.headerCell = cell
        self.embedMuviPlayer(cell)
        cell.delegate = self
        cell.btnWatchNow.isHidden = true
        cell.selectionStyle = .none
        if self.content_types_id == "3" {
            cell.headerImage.kf.setImage(with: URL(string: self.poster))
            cell.playButton.isHidden = false
            return cell 
        } else {
            cell.playButton.isHidden = hidePlayButton
            cell.playButton.addTarget(self, action: #selector(self.goView), for: .touchUpInside)
            cell.headerImage.isHidden = self.muvi_uniq_id == self.appD.currentVideoPlayingId ? true:false
            cell.gradientOverlay.isHidden = self.muvi_uniq_id == self.appD.currentVideoPlayingId ? true:false
            
            if self.appD.pictureInPictureController != nil {
                if self.appD.pictureInPictureController.isPictureInPictureActive {
                    cell.gradientOverlay.isHidden = false
                }
            }
           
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
    }
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ headerCell: PhoenixDetailsPageHeaderCell) {
        // Dheeraj
        
        playerViewController.didMove(toParent: self)
        
//        //Ad Integration
//        if playerViewController.adPlayingInPip == true && self.muvi_uniq_id == playerViewController.playingContentId && playerViewController.isComingFromPIP && playerViewController.adIsPlaying {
//
//            headerCell.addSubview(playerViewController.playerView)
//            /*
//            playerViewController.adsViewController.removeFromParent()
//            headerCell.addSubview(playerViewController.adsViewController.view)
//            playerViewController.adsViewController.view.frame = headerCell.bounds
//            playerViewController.avPlayerLayerForAd.frame = playerViewController.adsViewController.view.frame
//            playerViewController.adsViewController.view.layer.addSublayer(playerViewController.avPlayerLayerForAd)
//            */
//        }
//        else if playerViewController.adPlayingInPip == true {
            headerCell.addSubview(playerViewController.playerView)
//        }
//        else {
//            playerViewController.adsViewController.view.removeFromSuperview()
//            playerViewController.adsViewController.removeFromParent()
//            headerCell.addSubview(playerViewController.playerView)
//        }
        
        playerViewController.fromvc = "multipartvc"
        if playerViewController.parent !== self {
            playerViewController.willMove(toParent: nil)
            playerViewController.removeFromParent()
            self.addChild(playerViewController)
            playerViewController.didMove(toParent: self)
        }
        
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen || (self.muvi_uniq_id == self.appD.currentVideoPlayingId && self.muvi_uniq_id != "") ? false : true
        playerViewController.playerView.frame = headerCell.bounds
        playerViewController.playerView.bringSubviewToFront(headerCell)
        playerViewController.phoenixMultiPartDetailsPage = self
      //  playerViewController.phoenixDetailsPage = self
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.addOnTapped ? self.addOnList?.labelName ?? self.appD.name : self.contentName, isHidde: !isFullScreen)
        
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
    
    func resizePlayer(){
        let indexpath = IndexPath(row: 0, section: 0)
        if let headerCell = multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell {
            headerCell.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            playerViewController.playerView.frame = CGRect.init(x: 0, y: 0, width: headerCell.frame.width, height: headerCell.frame.height)
        }
    
    }
    
    //MARK: - Config Details Cell
    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageInfoCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixDetailsPageInfoCell", for: indexPath) as! PhoenixDetailsPageInfoCell
        cell.stackLiveView.isHidden = true
      
        //Rating and Maturity
        if self.rating > 0.0 && self.appD.isRatingEnabled && UserDefaults.standard.string(forKey: "require_registration") == "1" {
            cell.btnRating.setTitle(" \(self.rating) ", for: .normal)
            cell.btnRating.isHidden = false
            cell.btnRating.addTarget(self, action: #selector(self.addRatingandReview(_:)), for: .touchUpInside)
            cell.btnRating.tag = 1
        }else{
            cell.btnRating.isHidden = true
        }
        if self.maturityRating != "" && appD.isMaturityRatingEnabled{
            cell.btnMaturityRating.isHidden = false
            cell.btnMaturityRating.setTitle(self.maturityRating, for: .normal)
        }
        else{
            cell.btnMaturityRating.isHidden =  true
        }
        cell.btnAddRating.setTitle(" \(LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_RATING))", for: .normal)
        cell.btnAddRating.isHidden = !(self.appD.isReviewEnabled || self.appD.isRatingEnabled)
        cell.btnAddRating.addTarget(self, action: #selector(self.addRatingandReview(_:)), for: .touchUpInside)
        cell.btnAddRating.tag = 2

        cell.btnType.setTitle(" \("Comedy, Drama")", for: .normal)
        cell.btnType.isHidden = true
        
        cell.customButtonView.isHidden = true
        if !cell.btnAddRating.isHidden && UserDefaults.standard.string(forKey: "require_registration") == "1" {
            ///cell.stackTypeRating.isHidden = cell.btnAddRating.isHidden
        } else {
            cell.stackTypeRating.isHidden = true
            cell.btnAddRating.isHidden = true
        }
        
        cell.lblReleaseYear.text = " • \("2021-2022")"
        cell.lblReleaseYear.isHidden = true

        cell.viewAddToList.isHidden = true
        
        // Share
        cell.viewShare.isHidden = false
        cell.btnShare.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)

        //CMS Driven Favourite
        if self.appD.favouriteContentEnabled == true {
          if self.isAChildContent == true  {
            cell.viewFavourite.isHidden = true
          } else {
            cell.viewFavourite.isHidden = false
          }
        } else {
          cell.viewFavourite.isHidden = true
        }
        
        //Playlist Enable or Not
        if UserDefaults.standard.value(forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED) != nil {
            if UserDefaults.standard.value(forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED) as? String == "1" {
                if self.isAChildContent == true  {
                    cell.viewAddToList.isHidden = false
                } else {
                  cell.viewAddToList.isHidden = true
                }
            } else {
                cell.viewAddToList.isHidden = true
            }
        } else {
            cell.viewAddToList.isHidden = true
        }
        cell.btnAddToList.setImage(UIImage(named: "addToListPlaylist")?.withRenderingMode(.alwaysTemplate), for: .normal)
        cell.btnAddToList.tintColor = .textColor()
        cell.btnAddToList.addTarget(self, action: #selector(self.addToListAction), for: .touchUpInside)
        
        if self.isAChildContent == true{
            cell.btnAddRating.isHidden = true
            cell.btnRating.isHidden = true
        }
        cell.stackTypeRating.isHidden = true
        
        //MY Favourite Implementation
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            if self.isFavouriteContent == 1 {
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
        
        self.videoDurations = self.episodeContentList?.videoDetails?.duration
        if self.isAChildContent {
            cell.btnDownload.setup(for: self.selectedChildData?.contentUuid, parentUuid: self.selectedChildData?.contentParentUuid, delegate: self, with: cell.lblDownload, isChild: self.isAChildContent)
        } else {
            cell.btnDownload.setup(for: self.episodeContentList?.contentUuid, parentUuid: self.episodeContentList?.contentParentUuid, delegate: self, with: cell.lblDownload, isChild: self.isAChildContent)
        }
        
        cell.btnDownload.tag = indexPath.row
        
        if self.appD.targetName == "Red Eye Valley" || self.appD.targetName == "Sigma" {
            self.hideDownloadButton = true
        }
        
        //Bulk Download
        if !self.isAChildContent {
            self.hideDownloadButton = self.appD.isOfflineDownloadEnabled ? false : true
        }
        
        if self.hideDownloadButton {
            cell.viewDownload.isHidden = true
        } else {
            cell.viewDownload.isHidden = false
        }
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            cell.lblTitle.font = UIFont.lblBold().withSize(20)
        }
        
        //Title and Desc
        cell.lblTitle.text = self.contentName.safeDisplay
        cell.lblTitle.font = UIFont.lblBold().withSize(20)
        cell.lblDescription.text = self.contentDesc.htmlToString.safeDisplay
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        cell.lblDescription.font = UIFont.lblNormal().withSize(targetName == "Starrrt App" ? 17 : 13)
        
        if let text = cell.lblDescription.text, !text.isEmpty {
            cell.lblDescView.isHidden = false
            cell.lblDescBottomConstraint.constant = cell.lblDescription.numoflines ? 25 : 15
        } else {
            cell.lblDescView.isHidden = true
            cell.lblDescBottomConstraint.constant = 0.0
        }
        
        cell.trailerButton.isHidden = hideTrailerButton
        cell.trailerButton.addTarget(self, action: #selector(self.viewTrailer), for: .touchUpInside)
        
        cell.stackRating.isHidden = cell.btnRating.isHidden && cell.btnAddRating.isHidden && cell.btnMaturityRating.isHidden ? true : false
        cell.stackReleaseRating.isHidden =  !self.appD.isMaturityRatingEnabled
        if self.multipartViewModel.castDetails.count > 0  && ContentSupport.shared.getDirectorName(castDetails: self.multipartViewModel.castDetails) != "" {
            cell.lblDirectedBy.isHidden = false
            cell.lblDirectorName.isHidden = false
            cell.stackReleaseRating.isHidden = false
            cell.lblDirectorName.text = ContentSupport.shared.getDirectorName(castDetails: self.multipartViewModel.castDetails)
        } else {
            cell.lblDirectedBy.isHidden = true
            cell.lblDirectorName.isHidden = true
            cell.stackReleaseRating.isHidden = true
        }
        
        self.multipartViewModel.downloadButton = cell.btnDownload
        self.multipartViewModel.downloadButton.delegate = self
        
        if UserDefaults.standard.string(forKey: "require_registration") == "1" {
            if cell.viewDownload.isHidden, cell.viewShare.isHidden, cell.viewFavourite.isHidden, cell.viewAddToList.isHidden{
                cell.contentActionButtonsView.isHidden = true
            }else{
                cell.contentActionButtonsView.isHidden = false
            }
        } else {
            cell.contentActionButtonsView.isHidden = true
        }
        
        //Resume and Start Over
        if hasResumed && !self.recentlyWatchedContent{
            cell.stackStartOver.isHidden = false
            hidePlayButton = true
        } else {
            cell.stackStartOver.isHidden = true
            if selectedChildData?.videoDetails?.hlsPath != "" && selectedChildData?.videoDetails?.hlsPath != nil{
                self.hidePlayButton = false
            } else {
                self.hidePlayButton = true
            }
        }
        cell.btnResume.addTarget(self, action: #selector(self.resumeCallBack(_:)), for: .touchUpInside)
        cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack(_:)), for: .touchUpInside)
        
        if self.appD.targetName == Target.StripeTV || self.appD.targetName == Target.TribeDigitalTV{
            
            let customFieldData = self.multipartViewModel.contentDetails.first?.customFieldData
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
    @objc func addToListAction(){
        
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
            self.gotoLoginPage()
            return
        }
        
        guard let data = self.selectedChildData else {
            return
        }
        let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
        vc.contentUuid = data.contentUuid ?? ""
        vc.selectedPlaylistType = 1
        vc.isComingFromPlayerVc = false
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK: - Config Credit Cell
    func configCeditCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixCreditsTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixCreditsTableViewCell", for: indexPath) as! PhoenixCreditsTableViewCell
        cell.castDetails = self.multipartViewModel.castDetails
        cell.castDelegate = self
        return cell
    }
    
    //MARK: - Config Related Content Table Cell
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixRelatedContentTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixRelatedContentTableViewCell", for: indexPath) as! PhoenixRelatedContentTableViewCell
        cell.relatedContentDelegate = self
        cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
        return cell
    }
    
    func configAddOnContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAddOnTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL, for: indexPath) as! PhoenixAddOnTableViewCell
        cell.addOnContentDelegate = self
        cell.addOnList = self.multipartViewModel.addOnArray
        return cell
    }
    
    //MARK: - Season Table Cell
    func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixSeasonDetailsTableViewCell", for: indexPath) as! PhoenixSeasonDetailsTableViewCell
        cell.seasonName = self.seasonButtonTitle
        cell.ParentContentList = self.episodeContentList
        print("cell total episode counts are :- \(self.totalEpisodeCount)")
        cell.totalEpisodeCount = self.totalEpisodeCount
        cell.episodeDelegate = self
        cell.seasonButton.addTarget(self, action: #selector(self.seasonButtonAction), for: .primaryActionTriggered)
        cell.seasonButton.tag = indexPath.row
        cell.isPlayListCell = false
        cell.seasonButton.isHidden = (self.seasonDataArray.count < 1) || (self.allowedLevel == 2)
      if self.allowedLevel == 2 {
        if self.episodeContentList?.childContent?.count ?? 0 > 5 {
          cell.seasonHeaderView.isHidden = false
          cell.seasonHeaderViewHeightConstraints.constant = 50
          cell.setNeedsUpdateConstraints()
        } else {
          cell.seasonHeaderView.isHidden = true
          cell.seasonHeaderViewHeightConstraints.constant = 10
          cell.setNeedsUpdateConstraints()
        }
      } else {
        if self.seasonDataArray.count >= 1 {
          cell.seasonHeaderView.isHidden = false
          cell.seasonButton.isHidden = false
          //cell.viewAllButton.isHidden = false
          cell.seasonHeaderViewHeightConstraints.constant = 50
          cell.setNeedsUpdateConstraints()
        } else {
            if self.episodeContentList?.childContent?.count ?? 0 > 5 {
                cell.seasonHeaderView.isHidden = false
                cell.seasonHeaderView.isHidden = false
                cell.seasonButton.isHidden = true
                cell.viewAllButton.isHidden = false
                cell.seasonHeaderViewHeightConstraints.constant = 50
                cell.setNeedsUpdateConstraints()
            } else {
                cell.seasonHeaderView.isHidden = true
                cell.seasonButton.isHidden = true
                cell.viewAllButton.isHidden = true
                cell.seasonHeaderViewHeightConstraints.constant = 10
                cell.setNeedsUpdateConstraints()
            }
        }
      }
        return cell
    }
    
    
    //MARK: Header Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
            return
        }
        
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
            let contentListingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTENT_LISTING_VIEW_CONTROLLER) as! PhoenixContentListingViewController
            contentListingVC.permalink = self.multipartViewModel.relatedContentSourceUuid.isEmpty
                ? sender.accessibilityLabel
                : self.multipartViewModel.relatedContentSourceUuid
            contentListingVC.call = "2"
            contentListingVC.titleName = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            contentListingVC.modalPresentationStyle = .fullScreen
            self.navigationController?.pushViewController(contentListingVC, animated: true)

        }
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
        
        if let headerCell = multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell {
            headerCell.headerImage.isHidden = false
            if self.selectedChildData != nil{
                if selectedChildData?.videoDetails?.hlsPath != "" && selectedChildData?.videoDetails?.hlsPath != nil{
                    headerCell.playButton.isHidden = false
                    hidePlayButton = false
                }else{
                    headerCell.playButton.isHidden = true
                    hidePlayButton = true
                }
            }
        }
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        
        if self.selectedChildData != nil {//Child content
            var trailerPosterImage = ""
           
            if self.selectedChildData?.banners?.mobileApps?[0].fileUrl != nil || self.selectedChildData?.banners?.mobileApps?[0].fileUrl?.isEmpty == false {
                trailerPosterImage = self.selectedChildData?.banners?.mobileApps?[0].fileUrl ?? ""
            }
            else if self.selectedChildData?.posters?.mobileApps?[0].fileUrl != nil || self.selectedChildData?.posters?.mobileApps?[0].fileUrl?.isEmpty == false {
                trailerPosterImage = self.selectedChildData?.posters?.mobileApps?[0].fileUrl ?? ""
            }
            
            self.multipartViewModel.trailerAPiCalled(self.muvi_uniq_id, fromParent: false, poster: trailerPosterImage, contentname: selectedChildData?.contentName ?? "", desc: selectedChildData?.contentDesc ?? "")
        }
        else {//Parent content
            self.multipartViewModel.trailerAPiCalled(self.muvi_uniq_id, fromParent: true, poster: "", contentname: "", desc: "")
        }

        //Ad
        self.playerViewController.destroyAdsPlayer()
        self.playerViewController.hidePlayerControls(false)
    }
    
    @objc func addRatingandReview(_ sender: UIButton){
        
        if self.appD.airplayConnected == true {
            showAirPlayAlert()
            return
        }
        
        if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_REVIEW_RATING, bundle: nil)
            let reviewratingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.REVIEW_RATING_VIEW_CONTROLLER) as! ReviewRatingViewController
            reviewratingVC.contentUuid = self.muvi_uniq_id
            reviewratingVC.contentName = self.contentName
            reviewratingVC.shouldShowWriteReview = sender.tag == 1 ? true : false
            self.navigationController?.pushViewController(reviewratingVC, animated: true)
        } else {
            self.gotoLoginPage()
        }
    }
    
    //MARK: - Favourite Action
    @objc func favouriteAction() {
        if self.isFavouriteContent == 1 {
            self.multipartViewModel.favouriteAction(favKey: "0", permalink: self.rootParentUuid)
            self.isFavouriteContent = 0
        } else {
            self.multipartViewModel.favouriteAction(favKey: "1", permalink: self.rootParentUuid)
            self.isFavouriteContent = 1
        }
    }
    
    func fullScreenClosedSetup(){
        self.multipartTableView.contentOffset = CGPoint(x:0.0, y:-20.0)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.multipartTableView.isScrollEnabled = true
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.updatePollViewConstratints(isLandscape: false)
        self.updateChatViewConstraints(isLandscape: false)
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.backButton.isEnabled = true
    }
    
    func fullScreenStartSetup(){
         self.multipartTableView.contentOffset = CGPoint(x:0.0, y:0.0)
         self.multipartTableView.scrollsToTop = true
         self.navigationController?.setNavigationBarHidden(true, animated: false)
         self.multipartTableView.isScrollEnabled = false
         self.view.backgroundColor = UIColor.appbackgroundColor()
         self.appD.restrictRotation = .landscapeRight
         UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
         UIViewController.attemptRotationToDeviceOrientation()
   
         if self.parentContentList != nil{
             self.multipartTableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
         }else{
             self.multipartTableView.scrollsToTop = true
         }

         self.updatePollViewConstratints(isLandscape: true)
        self.updateChatViewConstraints(isLandscape: true)
         self.playerViewController.updateFastForwardButtonConstraints(isFullView: true)
    }
    
}

extension PhoenixMultipartDetailsViewController :  PhoenixHeaderCellDelegate, NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.multipartTableView.isScrollEnabled = true
            self.multipartTableView.isUserInteractionEnabled = true
            //Shimmer
            shimmer = VodMultiPartShimmer(frame: self.view.bounds)
            self.view.addSubview(shimmer)
            self.getContentDetails()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
    
    func updateTableView(noImage: Bool) {
        
    }
    func updateTableView() {
        self.headerHeight = UITableView.automaticDimension
        self.multipartTableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    }
}

extension PhoenixMultipartDetailsViewController : RelatedContentDelegate {
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
        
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

extension PhoenixMultipartDetailsViewController : PhoenixMultiPartContentDelegate {
    func goToViewAllEpisodePage(episodeContentList: Muvi6APISDK.ParentContentList) {
        self.isDownloadClicked = false
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixEpisodeViewAllViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EPISODE_VIEWALL_VIEWCONTROLLER) as! PhoenixEpisodeViewAllViewController
        viewController.episodeContentList = episodeContentList
        if let data = episodeContentList.childContent {
            viewController.dataAarray.append(contentsOf: data)
        }
        viewController.currentVideoContentUuid = ""
        viewController.episodeViewAllDelegate = self
        viewController.fromNestedvod = true
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    func childClickAction(indexValue: Int, isAutoPlay: Bool = false) {
        if !isAutoPlay {
            playingSeasonChildren = nil
            playingSeasonIndex = currentSelectedSeason
            playNextLessonContent = false
            nextMedia = MediaQueueModel()
            nextMediaChild = nil
            self.isAutoPlay = false
        }
      //  hidePlayButton = false
        self.isAChildContent = true
        self.isPlayAllChild = false
        self.appD.currentVideoPlayingId = ""
        multipartViewModel.contentUuid = ""
        if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false) && !isAutoPlay{
            self.playerViewController.playerView.player.pause()
        }
        
        if isAutoPlay {
            self.isPlaying = true
            self.playerViewController.playerView.isHidden = false
        } else {
            // if self.isPlaying { updatePIPData() }
            self.isPlaying = false
            self.playerViewController.playerView.isHidden = true
        }
        playerViewController.isComingFromPIP = false
        
        guard indexValue < self.episodeContentList?.childContent?.count ?? 0 else { return }
        if hasResumed {
            hasResumed = false
        }
        if self.episodeContentList?.childContent?[indexValue].videoDetails?.hlsPath != "" && self.episodeContentList?.childContent?[indexValue].videoDetails?.hlsPath != nil{
            hidePlayButton = false
        }else{
            self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            hidePlayButton = true
        }
        if self.episodeContentList?.childContent?[indexValue].trailerDetails?.fileUrl != "" && self.episodeContentList?.childContent?[indexValue].trailerDetails?.fileUrl != nil{
            hideTrailerButton = false
        }else{
         //   self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            hideTrailerButton = true
        }
        if (self.episodeContentList?.childContent?[indexValue].offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled  {
            self.hideDownloadButton = false
        } else {
            self.hideDownloadButton = true
        }
        selectedIndex = indexValue
        selectedChildData = self.episodeContentList?.childContent?[indexValue]
        if let childData = self.episodeContentList?.childContent?[indexValue] {
            multipartViewModel.selectedChildData = childData
        }
        // self.goView(index: indexValue)
        
        if isAutoPlay {
            self.multipartViewModel.playEndLevelChild(content: self.selectedChildData ?? ContentList(),isAutoPlay: true)
        }
        
        self.permalink = self.episodeContentList?.childContent?[indexValue].contentUuid ?? ""
        self.muvi_uniq_id = self.episodeContentList?.childContent?[indexValue].contentUuid ?? ""
        self.rating =  self.episodeContentList?.childContent?[indexValue].avgRating ?? 0.0
        self.contentName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        self.contentDesc = self.episodeContentList?.childContent?[indexValue].contentDesc ?? ""
        self.episodeName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        self.contentParentUuid = self.episodeContentList?.childContent?[indexValue].contentParentUuid ?? ""
        if let childPoster = self.episodeContentList?.childContent?[indexValue].banners?.mobileApps?[0].fileUrl {
            self.poster = childPoster
        } else {
            self.poster = self.episodeContentList?.childContent?[indexValue].posters?.mobileApps?[0].fileUrl ?? ""
        }
        self.multipartViewModel.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
        self.multipartViewModel.getAddonDetails(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
        self.multipartViewModel.getRelatedContent(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
        self.seasonHeaderName = self.seasonButtonTitle
//        self.multipartViewModel.getLavel2Data(contentUUid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
        isLoadedFirst = true
        self.multipartViewModel.seasonName = self.seasonButtonTitle
        self.isChatEnabled = false
        self.multipartTableView.reloadData()
        
        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: selectedIndex, isPlayList: 0)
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
    
    @objc func goView(isAutoPlay : Bool = false){
        ProgressIndicator.shared.show()
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
        }
        
        //Ad
        self.backButton.isEnabled = false
        self.appD.isTrailerPlaying = false
        playerViewController.removeAdData()
        playerViewController.pausePlayerInBackgrd = false
        
        if Reachability.isConnectedToNetwork() == true {
            if !(self.appD.pictureInPictureController?.delegate is PhoenixPlayerViewController){
                if self.appD.isExpPictureInPicture {
                    if !self.appD.pictureInPictureController.isPictureInPictureActive {
                        playerViewController.setupPictureInPicture()
                    }
                } else {
                    if self.appD.pictureInPictureController != nil {
                        self.appD.pictureInPictureController = nil
                    }
                }
            }
             
            //Do not cloase audio player when doc add-on is tapped
            if !self.fromAddOn {
                self.stopCurrentPlayer()
                AudioPlayerManager.shared.pause()
                ContentSupport.shared.closeAudioPlayer()
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
            }
        
            self.fromAddOn = false
            if let selectedData = self.selectedChildData {
                self.multipartViewModel.selectedChildData = selectedData
            }
            self.appD.rootParentName = parentContentList?.contentName ?? ""
            if episodeContentList?.childContent?.count ?? 0 > 0 {
                for i in 0...episodeContentList!.childContent!.count-1 {
                    if episodeContentList?.childContent?[i].contentUuid == self.selectedChildData?.contentUuid {
                        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: i, isPlayList: 0)
                    }
                }
            }
            if !isAChildContent && !isPlayAllChild{
                if let parentContentList = self.parentContentList{
                    self.multipartViewModel.rootParentUuid = self.rootParentUuid
                    self.multipartViewModel.contentName = self.contentName
                    self.multipartViewModel.checkAuthorizationForRootParent(contentList:parentContentList)
                }
            }else{
                if isPlayAllChild {
                    self.isPlayAllChild = false
                    setChildMetaData(data: self.selectedChildData)
                }
                self.multipartViewModel.playEndLevelChild(content: self.selectedChildData ?? ContentList(),isAutoPlay: isAutoPlay)
            }
      } else {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.multipartTableView.isScrollEnabled = false
        self.multipartTableView.isUserInteractionEnabled = false
        ProgressIndicator.shared.hide()
      }
    }
}

extension PhoenixMultipartDetailsViewController : CastDetailsDelegate {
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

extension PhoenixMultipartDetailsViewController : PhoenixEpisodeViewAllDelegate {
    func goToMultipartDetailsPage(indexValue: Int) {
        
        self.childClickAction(indexValue: indexValue)
        return
        
        self.isAChildContent = true
        self.isPlayAllChild = false
        self.contentName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        self.contentDesc = self.episodeContentList?.childContent?[indexValue].contentDesc ?? ""
        self.episodeName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
        if let childPoster = self.episodeContentList?.childContent?[indexValue].banners?.mobileApps?[0].fileUrl {
            self.poster = childPoster
        } else {
            self.poster = self.episodeContentList?.childContent?[indexValue].posters?.mobileApps?[0].fileUrl ?? ""
        }
        if self.episodeContentList?.childContent?[indexValue].videoDetails?.hlsPath != "" && self.episodeContentList?.childContent?[indexValue].videoDetails?.hlsPath != nil{
            hidePlayButton = false
        }else{
            hidePlayButton = true
        }
        
        if (self.episodeContentList?.childContent?[indexValue].offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled {
            self.hideDownloadButton = false
        } else {
            self.hideDownloadButton = true
        }
        selectedIndex = indexValue
        selectedChildData = self.episodeContentList?.childContent?[indexValue]
        self.multipartViewModel.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
        self.multipartViewModel.getRelatedContent(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
        isLoadedFirst = true
        self.selectedCellIndex = indexValue
        self.selectedChildData = self.episodeContentList?.childContent?[indexValue]
        self.multipartViewModel.selectedChildData = self.episodeContentList?.childContent?[indexValue] ?? ContentList()
      /*
        if let cell = multipartTableView.cellForRow(at: IndexPath(item: 2, section: 0)) as? PhoenixSeasonDetailsTableViewCell{
            cell.seasonEpisodeCollectionView.scrollToItem(at: IndexPath(item: indexValue, section: 0), at: .left, animated: true)
        }
       */
        self.multipartTableView.reloadData()
    }
}

extension PhoenixMultipartDetailsViewController: PhoenixVideoResolutionDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        self.isDownloadClicked = false
        if (resolution != nil && videoData != nil){
            self.multipartViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
        }
        
    }
}

extension PhoenixMultipartDetailsViewController: PlayerDelegate{
    func pauseAd() {
        
    }
    
    func adPlayCompleted() {
        
    }
    
    func previoutButtonTapped(media: MediaQueueModel) {
        self.playNextLessonContent = true
        self.nextMedia = media
        if media.content_uniq_id != ""{
            self.playNextContent(media: media, isAutoPlay: false, isNext: false)
        }
        else{
            self.playbackDidEnd()
        }
//        if let foundIndex = self.episodeContentList?.childContent?.firstIndex(where: { $0.contentUuid == media.content_uniq_id }) {
//            guard media.isPurchased else {
//                self.playerViewController.playerView.player.pause()
//                self.view.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                return
//            }
//            self.childClickAction(indexValue: foundIndex, isAutoPlay: true)
//        }
    }
    
    //Polls
    func pollsButtonTapped(status: Bool) {
        if status == true {
            self.showPollView()
        }
    }
    
    func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool) {
        self.playNextLessonContent = true
        self.nextMedia = media
        self.isAutoPlay = isAutoplay
        if media.content_uniq_id != ""
        {
            self.playNextContent(media: media, isAutoPlay: isAutoplay, isNext: true)
        }
        else{
            self.playbackDidEnd()
        }
//        if let foundIndex = self.episodeContentList?.childContent?.firstIndex(where: { $0.contentUuid == media.content_uniq_id }) {
//            guard media.isPurchased else {
//                self.playerViewController.playerView.player.pause()
//                self.view.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                if isAutoplay {
//                  self.playerViewController.initialPlayerSetup(isAutoplay: true)
//                }
//                self.playerViewController.playerView.player.pause()
//                return
//            }
//            self.childClickAction(indexValue: foundIndex, isAutoPlay: true)
//        }
    }
    
    func playNextContent(media:MediaQueueModel,isAutoPlay:Bool,isNext :Bool){
        //If next/prev content is on same season
        let playingSeasonChild = playingSeasonChildren?.first(where: {
            $0.contentUuid == media.content_uniq_id
        })
        let displayedSeasonChild = episodeContentList?.childContent?.first(where: {
            $0.contentUuid == media.content_uniq_id
        })

        if let nextChild = playingSeasonChild ?? displayedSeasonChild {
            
            guard media.isPurchased else {
                self.playerViewController.showPlayerControllers = true
                UIApplication.shared.keyWindow?.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                
                if self.appD.pictureInPictureController != nil {
                    if self.appD.pictureInPictureController.isPictureInPictureActive {
                        self.appD.comingFromMultiDetails = false
                        self.appD.stopPIP = true
                        self.isPlaying = false
                        self.playerViewController.isComingFromPIP = false
                        self.appD.pictureInPictureController.stopPictureInPicture()
                        // Stop player when next content is not monetized
                        self.stopCurrentPlayer()
                        return
                    }
                }
                
                //Hide Airplay View if the next content is not monetized
                if isAutoPlay {
                    self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: media.isPurchased, playPreRollAd: media.isPurchased)
                }
                
                self.playerViewController.playerView.player.pause()
                return
            }
            
            if playingSeasonChild == nil {
                playingSeasonChildren = nil
                playingSeasonIndex = currentSelectedSeason
            }

            self.nextMediaChild = nextChild
            self.selectedChildData = nextChild
            self.multipartViewModel.selectedChildData = nextChild
            self.contentParentUuid = nextChild.contentParentUuid ?? self.contentParentUuid

            if let playingSeasonIndex,
               seasonDataArray.indices.contains(playingSeasonIndex) {
                let playingSeason = seasonDataArray[playingSeasonIndex]
                multipartViewModel.seasonNumber = playingSeason.contentUuid ?? ""
                multipartViewModel.seasonName = playingSeason.contentName ?? ""
                multipartViewModel.seasonPoster = playingSeason.posters?.mobileApps?[0].fileUrl ?? ""
            }

            if (nextChild.offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled{
                self.hideDownloadButton = false
               
            }
            else{
                self.hideDownloadButton = true
            }
          //  self.multipartTableView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .automatic)
            self.multipartViewModel.contentUuid = media.content_uniq_id
            self.multipartViewModel.muvi_uniq_id = media.content_uniq_id
            
            //Categories for Player
            let uuidArray = media.categories.split(separator: ",").map { String($0) }
            self.categoriesArray = uuidArray
            
            self.multipartViewModel.playEndLevelChild(content: self.nextMediaChild ?? ContentList(),isAutoPlay: true)
            return
        }
        
        //If next/prev content is on different season
        else {
            let userUuid:String = defaults.string(forKey: "id") ?? ""
            
            //Next/prev content is free
            if media.isFreeContent {
                self.playNextPrevContent(isNext: isNext)
            }
            
            //Next/prev content is not free
            else if !media.isFreeContent {
                //Free content login n reg required
                if appD.loginRequiredFreeContent {
                    if !userUuid.isEmpty {
                        self.isNextPrevContentMonetized(isNext: isNext, media: media)
                    }
                }
                
                //Free content login n reg not required
                else if !appD.loginRequiredFreeContent {
                    if userUuid.isEmpty {
                        self.multipartViewModel.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_LOGIN_TO_PLAY_THE_CONTENT))
                        self.multipartViewModel.stopVideoPlayer?(true,true)
                    }
                    else {
                        self.isNextPrevContentMonetized(isNext: isNext, media: media)
                    }
                }
                
                return
            }
        }
        
        /*
         if let foundIndex = self.episodeContentList?.childContent?.firstIndex(where: { $0.contentUuid == media.content_uniq_id }) {
         guard media.isPurchased else {
         
         self.playerViewController.showPlayerControllers = true
         UIApplication.shared.keyWindow?.makeToast(message: media.purchaseMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
         if self.appD.pictureInPictureController != nil {
         if self.appD.pictureInPictureController.isPictureInPictureActive {
         self.appD.comingFromMultiDetails = false
         self.appD.stopPIP = true
         self.isPlaying = false
         self.playerViewController.isComingFromPIP = false
         self.appD.pictureInPictureController.stopPictureInPicture()
         
         // Stop player when next content is not monetized
         self.stopCurrentPlayer()
         return
         }
         }
         
         //Hide Airplay View if the next content is not monetized
         
         
         if isAutoPlay {
         self.playerViewController.initialPlayerSetup(isAutoplay: true, playPostRollAd: media.isPurchased)
         }
         self.playerViewController.playerView.player.pause()
         return
         }
         self.nextMediaChild = self.episodeContentList?.childContent?[foundIndex]
         self.selectedChildData = self.episodeContentList?.childContent?[foundIndex]
         self.multipartViewModel.contentUuid = media.content_uniq_id
         self.multipartViewModel.muvi_uniq_id = media.content_uniq_id
         self.multipartViewModel.playEndLevelChild(content: self.nextMediaChild ?? ContentList(),isAutoPlay: true)
         }
         // if user is not logged in and the next content is not a free content
         else if ((defaults.string(forKey: "Keylogin") == nil) && (defaults.string(forKey: "UserIdForGuest") == nil)) && (!appD.loginRequiredFreeContent && !media.isFreeContent ){
         self.multipartViewModel.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_LOGIN_TO_PLAY_THE_CONTENT))
         self.multipartViewModel.stopVideoPlayer?(true,true)
         
         }
         // if user is logged in and the next content is not a free content
         
         else  if ((defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil)) &&  !media.isFreeContent {
         if  !Reachability.isConnectedToNetwork(){
         self.stopCurrentPlayer()
         ProgressIndicator.shared.hide()
         self.multipartViewModel.noInternet?(true)
         }
         
         self.multipartViewModel.isPPVSuncsFunc(contentUuid: media.content_uniq_id,isNext: true)
         self.multipartViewModel.isPurchased = { purchased in
         ProgressIndicator.shared.hide()
         if purchased{
         if isNext && self.currentSelectedSeason < self.seasonDataArray.count-1{
         self.setSeason(self.currentSelectedSeason+1)
         self.playNextSeasonFirstContent = true
         }
         else if  !isNext {
         if !(self.currentSelectedSeason-1 < 0){
         self.setSeason(self.currentSelectedSeason-1)
         self.playLastSeasonLastContent = true
         }
         }
         }
         else{
         self.multipartViewModel.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED))
         self.multipartViewModel.stopVideoPlayer?(true,true)
         }
         
         }
         }
         // if user is eitherlogged in or not and the next content is a free content
         else{
         if isNext && self.currentSelectedSeason < self.seasonDataArray.count-1{
         self.setSeason(self.currentSelectedSeason+1)
         self.playNextSeasonFirstContent = true
         }
         else if  !isNext {
         if !(self.currentSelectedSeason-1 < 0){
         self.setSeason(self.currentSelectedSeason-1)
         self.playLastSeasonLastContent = true
         }
         }
         }
         */

    }
    
    func playNextPrevContent(isNext: Bool) {
        let sourceSeasonIndex = playingSeasonIndex ?? currentSelectedSeason

        if isNext && sourceSeasonIndex < self.seasonDataArray.count-1{
            let targetSeasonIndex = sourceSeasonIndex + 1
            playingSeasonChildren = nil
            playingSeasonIndex = targetSeasonIndex
            self.playNextSeasonFirstContent = true
            self.setSeason(targetSeasonIndex)
       }
        else if !isNext {
            let targetSeasonIndex = sourceSeasonIndex - 1
            if targetSeasonIndex >= 0 {
                playingSeasonChildren = nil
                playingSeasonIndex = targetSeasonIndex
                self.playLastSeasonLastContent = true
                self.setSeason(targetSeasonIndex)
            }
        }
    }
    
    func isNextPrevContentMonetized(isNext: Bool, media:MediaQueueModel) {
        guard Reachability.isConnectedToNetwork() else {
            self.stopCurrentPlayer()
            ProgressIndicator.shared.hide()
            self.multipartViewModel.noInternet?(true)
            return
        }
        
        self.multipartViewModel.isPPVSuncsFunc(contentUuid: media.content_uniq_id,isNext: true)
        self.multipartViewModel.isPurchased = { purchased in
            ProgressIndicator.shared.hide()
            if purchased {
                self.playNextPrevContent(isNext: isNext)
            }
            else{
                self.multipartViewModel.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CONTENT_IS_NOT_PURCHASED))
                self.multipartViewModel.stopVideoPlayer?(true,true)
            }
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
                let indexpath = IndexPath(row: 0, section: 0)
                let headerCell = self.multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
                headerCell?.headerImage.isHidden = false
                if self.selectedChildData != nil{
                    if self.selectedChildData?.videoDetails?.hlsPath != "" && self.selectedChildData?.videoDetails?.hlsPath != nil{
                        headerCell?.playButton.isHidden = false
                    }else{
                        headerCell?.playButton.isHidden = true
                    }
                }
                self.playerViewController.playerView.isHidden = true
            }
        }        
        self.multipartTableView.reloadData()
        if addOnTapped{
            if self.appD.isExpPictureInPicture{
                updatePIPData()
            }
            else{
                self.stopVideoPlayer()
            }
        }
        self.fullScreenClosedSetup()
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
    
    func playbackDidEnd() {
    
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        
        if self.appD.airplayConnected == true {
            self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        self.appD.currentVideoPlayingId = ""
        let indexpath = IndexPath(row: 0, section: 0)
        guard let headerCell = multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell
        else{
          return
        }
        self.hidePlayButton = false
        headerCell.headerImage.isHidden = false
        headerCell.gradientOverlay.isHidden = false
        headerCell.playButton.isHidden = hidePlayButton
        print("Hide Play Button :::: \(hidePlayButton)")
        headerCell.playButton.isUserInteractionEnabled = true
      //  self.appD.pictureInPictureController = nil
        self.isPlaying = false
        self.playerViewController.isComingFromPIP = false
        self.playerViewController.playerView.isHidden = true
        self.hidePollView()
       
        if self.appD.comingFromMultiVODAddon{
            self.appD.comingFromMultiVODAddon = false
        }
        if isFullScreen || trailerButtonTapped || self.addOnTapped{
            isFullScreen = false
            trailerButtonTapped = false
            self.addOnTapped = false
            playerViewController.updatePollButtonConstraints(isFullView: false)
            playerViewController.updateFastForwardButtonConstraints(isFullView: false)
            self.multipartTableView.beginUpdates()
            self.multipartTableView.endUpdates()
            self.multipartTableView.layoutIfNeeded()
            fullScreenClosedSetup()
        }
    }
    
//    func playerInterrupted() {
//        print("player interrupted by call")
//
//        let indexpath = IndexPath(row: 0, section: 0)
//        if let headerCell = multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell {
//            headerCell.headerImage.isHidden = false
//            headerCell.playButton.isHidden = false
//        }
//
//        self.isPlaying = false
//        self.playerViewController.playerView.isHidden = true
//        self.multipartTableView.beginUpdates()
//        self.multipartTableView.endUpdates()
//        self.multipartTableView.layoutIfNeeded()
//    }
    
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

    extension PhoenixMultipartDetailsViewController: NonDRMOfflinePlayerDelegate{
      func playbackDidEnd(player: MuviPlayer.MuviVideoPlayer) {
        //
      }
      
        func backButtonTapped() {
            self.trailerButtonTapped = false
            self.multipartTableView.beginUpdates()
            self.multipartTableView.endUpdates()
            self.multipartTableView.layoutIfNeeded()
        }
    }

//MARK: - Chromecast
extension PhoenixMultipartDetailsViewController  {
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


extension PhoenixMultipartDetailsViewController : PollViewDelegate {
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

extension PhoenixMultipartDetailsViewController {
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

//MARK: - Share
extension PhoenixMultipartDetailsViewController {
    @objc func shareBtnTapped() {
        // 2-level content
        if self.allowedLevel == 2 {
            self.setDeeplinkFor2Level()
        }
        
        // 3-level content
        else if self.allowedLevel == 3 {
            self.setDeeplinkFor3Level()
        }
    }
    
    func setDeeplinkFor2Level() {
        // Root parent content
        if self.permalink == self.rootParentUuid {
            if let contentData = parentContentList {
                self.setDeeplinkData(isparent: 1, contentlevel: 0, allowedlevel: 2, parentdata: contentData, childdata: nil, seasondata: nil)
                return
            }
        }
        // Child content
        else if self.episodeContentList?.childContent?.count ?? 0 > 0 {
            for i  in 0...((self.episodeContentList?.childContent?.count ?? 0 )-1) {
                if let contentData = self.episodeContentList?.childContent?[i], self.permalink == contentData.contentUuid {
                    self.setDeeplinkData(isparent: 0, contentlevel: 1, allowedlevel: 2, parentdata: nil, childdata: contentData, seasondata: nil)
                    return
                }
            }
        }
        
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        return
    }
    
    func setDeeplinkFor3Level() {
        // Root parent content
        if self.permalink == self.rootParentUuid {
            if let contentData = parentContentList {
                let seasonData = self.getSeasonData(0)
                self.setDeeplinkData(isparent: 1, contentlevel: 0, allowedlevel: 3, parentdata: contentData, childdata: nil, seasondata: seasonData)
                return
            }
        }
        
        // Season parent content
        else if self.contentParentUuid == self.rootParentUuid {
            let seasonData = self.getSeasonData(1)
            self.setDeeplinkData(isparent: 1, contentlevel: 1, allowedlevel: 3, parentdata: nil, childdata: seasonData, seasondata: seasonData)
            return
        }
        
        // Child content
        else if self.episodeContentList?.childContent?.count ?? 0 > 0 {
            var contentData:ContentList? = ContentList()
            var seasonData = self.getSeasonData(2)
            
            for i  in 0...((self.episodeContentList?.childContent?.count ?? 0 )-1) {
                contentData = self.episodeContentList?.childContent?[i]
                if self.permalink == contentData?.contentUuid {
                    self.setDeeplinkData(isparent: 0, contentlevel: 2, allowedlevel: 3, parentdata: nil, childdata: contentData, seasondata: seasonData)
                    return
                }
            }
            
            ///when season change but metadata of old season
            contentData?.contentUuid = self.permalink
            contentData?.contentParentUuid = self.contentParentUuid
            self.setDeeplinkData(isparent: 0, contentlevel: 2, allowedlevel: 3, parentdata: nil, childdata: contentData, seasondata: seasonData)
            return
        }
        else {
            let seasonData = self.getSeasonData(1)
            var childData = ContentList()
            childData.rootParentUuid = self.rootParentUuid
            childData.contentUuid = self.permalink
            if seasonData?.noOfChildContent == nil {
                self.setDeeplinkData(isparent: 0, contentlevel: 2, allowedlevel: 3, parentdata: nil, childdata: childData, seasondata: nil)
            }
        }
    }
    
    func getSeasonData(_ level: Int = 0) -> ContentList? {
        if seasonDataArray.count > 0 {
            var seasonData = self.seasonDataArray.filter({$0.contentUuid == self.multipartViewModel.selectedSeasonUUID})
            let seasonUuid = ((seasonData.count > 0) ? seasonData[0].contentUuid : seasonDataArray[0].contentUuid)

            if level == 0 {
                return ((seasonData.count > 0) ? seasonData[0] : seasonDataArray[0])
            }
            else if level == 1 || level == 2 {
                seasonData = seasonDataArray.filter({$0.contentUuid == seasonUuid})
                return seasonData[0]
            }
        }
        
        return nil
    }
    //seasonUuid 3d4f17e6fc884d7db139b8d0eec4fe87
    func setDeeplinkData(isparent: Int, contentlevel: Int, allowedlevel: Int, parentdata: ParentContentList?, childdata: ContentList?, seasondata: ContentList?) {
//        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
//            self.gotoLoginPage()
//            return
//        }
        
        var selectedcontentuuid = ""
        var selectedseasonuuid = ""
        var selectedparentuuid = ""
        var contentlevelIndx = "0"
        
        if isparent == 1 {
            let contentData = parentdata
            var contentName = contentData?.contentName
            var contentStructureUUID = contentData?.structureUuid
           
            // 2-level content parent
            if allowedlevel == 2 {
                selectedcontentuuid = contentData?.contentUuid ?? ""
                selectedseasonuuid = ""
                selectedparentuuid = contentData?.contentUuid ?? ""
                contentlevelIndx = "0"
            }
            // 3-level content parent
            else if allowedlevel == 3 && contentlevel == 0 {
                selectedcontentuuid = contentData?.contentUuid ?? ""
                selectedseasonuuid = seasondata?.contentUuid ?? ""
                selectedparentuuid = contentData?.contentUuid ?? ""
                contentlevelIndx = "0"
            }
            // 3-level content season
            else if allowedlevel == 3 && contentlevel == 1 {
                selectedcontentuuid = seasondata?.rootParentUuid ?? ""
                selectedseasonuuid = seasondata?.contentUuid ?? ""
                selectedparentuuid = seasondata?.rootParentUuid ?? ""
                contentName = self.contentName
                contentStructureUUID = childdata?.structureUuid
                contentlevelIndx = "1"
            }
            
            DispatchQueue.main.async {
                ProgressIndicator.shared.show()
                
                let deeplinkData = Deeplink(contentUuid: selectedcontentuuid,
                                            rootParentUuid: selectedparentuuid,
                                            seasonUuid: selectedseasonuuid,
                                            structureUuid: contentStructureUUID,
                                            isParent: "\(isparent)",
                                            contentLevel: contentlevelIndx,
                                            contentAssetType: "1",
                                            isPlaylist: "0",
                                            contentCreatedBy: contentData?.contentCreatedBy,
                                            maturityRating: "\(contentData?.maturityRating ?? 0)",
                                            userType: contentData?.userType,
                                            contentName: contentName,
                                            contentPoster: contentData?.posters?.mobileApps?[0].fileUrl ?? "")
                deeplinkData.shareContent(from: self)
            }
        }
        
        else if isparent == 0 {
            let contentData = childdata
           
            // 2-level content episode
            if allowedlevel == 2 {
                selectedcontentuuid = contentData?.contentUuid ?? ""
                selectedseasonuuid = contentData?.rootParentUuid ?? ""
                selectedparentuuid = contentData?.rootParentUuid ?? ""
                contentlevelIndx = "1"
            }
            // 3-level content episode
            else if allowedlevel == 3 && contentlevel == 2 {
                selectedcontentuuid = contentData?.contentUuid ?? ""
                selectedseasonuuid = contentData?.contentParentUuid ?? ""
                selectedparentuuid = contentData?.rootParentUuid ?? ""
                contentlevelIndx = "2"
            }
            
            DispatchQueue.main.async {
                ProgressIndicator.shared.show()
                
                let deeplinkData = Deeplink(contentUuid: selectedcontentuuid,
                                            rootParentUuid: selectedparentuuid,
                                            seasonUuid: selectedseasonuuid,
                                            structureUuid: contentData?.structureUuid,
                                            isParent: "\(isparent)",
                                            contentLevel: contentlevelIndx,
                                            contentAssetType: "1",
                                            isPlaylist: "0",
                                            contentCreatedBy: contentData?.contentCreatedBy,
                                            maturityRating: "\(self.multipartViewModel.maturityRating)",
                                            userType: contentData?.userType,
                                            contentName: contentData?.contentName,
                                            contentPoster: contentData?.posters?.mobileApps?[0].fileUrl ?? "")
                deeplinkData.shareContent(from: self)
            }
        }
    }
}

extension PhoenixMultipartDetailsViewController:PhoenixAddOnContentDelegate{
    func contentClicked(addOnDetails: AddOnList?){
        self.addOnTapped = true
        self.multipartViewModel.addOnTapped = true
        self.addOnList = addOnDetails
        self.isPlayAllChild = false
      
        //Do not hide audio mini player when doc content is tapped
        if addOnDetails?.mediaType == 3 {
            self.fromAddOn = true
        }
        
        self.goView()
    }
    
    func openVideoPlayer(addOnDetails:AddOnList?)
    {
        stopCurrentPlayer()
        let indexpath = IndexPath(row: 0, section: 0)
        
        if let headerCell = multipartTableView.cellForRow(at: indexpath) as? PhoenixDetailsPageHeaderCell {
            headerCell.headerImage.isHidden = false
            if self.selectedChildData != nil{
                if selectedChildData?.videoDetails?.hlsPath != "" && selectedChildData?.videoDetails?.hlsPath != nil{
                    headerCell.playButton.isHidden = false
                    hidePlayButton = false
                }else{
                    headerCell.playButton.isHidden = true
                    hidePlayButton = true
                }
            }
        }
        self.addOnTapped = true
        if !(self.appD.pictureInPictureController?.delegate is PhoenixPlayerViewController){
            if self.appD.isExpPictureInPicture {
                playerViewController.setupPictureInPicture()
            } else {
                if self.appD.pictureInPictureController != nil {
                    self.appD.pictureInPictureController = nil
                }
            }
        }
        
        self.isPlaying = true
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
                        ProgressIndicator.shared.hide()
                        self.present(previewController, animated: true,completion: nil)
                    }
                }
            }
        }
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

extension PhoenixMultipartDetailsViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
        return filePath! as QLPreviewItem
    }
}


extension PhoenixMultipartDetailsViewController {
    
    @objc func resumeCallBack(_ sender: UIButton){
        self.hideStartOverStack()
    }
    
    @objc func startOverCallBack(_ sender: UIButton){
        self.appD.startOverVOD = true
        self.hideStartOverStack()
    }
    
    func hideStartOverStack(){
        self.hasResumed = false
        self.isPlayAllChild = false
        self.getResumeContentDetails()
    }
    
    func getResumeContentDetails(){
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
        
        if self.allowedLevel == 2 {
            self.multipartViewModel.getAllSeasonEpisodesListDataTask(parentUuid: content.contentParentUuid ?? "") { success, dataArray, seasonData in
                if success {
                    let totalEpisodes = dataArray.count
                    if let data = seasonData {
                        self.totalEpisodeCount = totalEpisodes
                        self.episodeContentList = nil
                        self.episodeContentList = data
                        self.episodeContentList?.childContent = dataArray
                        self.multipartViewModel.episodeContentList?.childContent = dataArray
                        self.playResumeContentPlayer(content: content)
                    }
                }
            }
        } else {
            self.getSeasonDetailsDataTask(seasonUuid: content.contentParentUuid ?? "") { success in
                if success {
                    self.playResumeContentPlayer(content: content)
                }
            }
        }
    }
    
    func playResumeContentPlayer(content: ContentList){
        ProgressIndicator.shared.show()
        
        // Hide Google Cast Button if not connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
            self.googleCastButton.isHidden = true
        }
        
        // Reset Ad & Player State
        self.appD.isTrailerPlaying = false
        playerViewController.removeAdData()
        playerViewController.pausePlayerInBackgrd = false
        
        // Check for Internet Connectivity
        guard Reachability.isConnectedToNetwork() else {
            self.noInternetView?.isHidden = false
            self.multipartTableView.isScrollEnabled = false
            self.multipartTableView.isUserInteractionEnabled = false
            ProgressIndicator.shared.hide()
            return
        }
        
        // Handle Picture-in-Picture (PiP)
        if !(self.appD.pictureInPictureController?.delegate is PhoenixPlayerViewController) {
            if self.appD.isExpPictureInPicture {
                if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false) {
                    playerViewController.setupPictureInPicture()
                }
            } else {
                self.appD.pictureInPictureController = nil
            }
        }
        
        // Handle Audio Player & Add-ons
        if !self.fromAddOn {
            self.stopCurrentPlayer()
            AudioPlayerManager.shared.pause()
            ContentSupport.shared.closeAudioPlayer()
            
            if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
                tabBarController.audioStickyPlayer.isHidden = true
            }
        }
        self.fromAddOn = false
        
        // Check & Play Episode Content
        guard let childListData = episodeContentList?.childContent, !childListData.isEmpty else {
            print("❌ No episodes available.")
            return
        }
        
        let index = childListData.firstIndex { $0.contentUuid == content.contentUuid } ?? 0
        guard index < childListData.count else {
            print("❌ Invalid index: \(index). Video cannot be played.")
            return
        }
        
        self.appD.rootParentName = parentContentList?.contentName ?? ""
        self.childClickAction(indexValue: index, isAutoPlay: false)
        
        // Handle Parent or Child Content Play
        if !isAChildContent, let parentContentList = self.parentContentList {
            self.multipartViewModel.rootParentUuid = self.rootParentUuid
            self.multipartViewModel.contentName = self.contentName
            self.multipartViewModel.checkAuthorizationForRootParent(contentList: parentContentList)
        } else {
            self.multipartViewModel.playEndLevelChild(content: self.selectedChildData ?? ContentList(), isAutoPlay: isAutoPlay)
        }
    }
    
    
    func getSeasonDetailsDataTask(seasonUuid: String, completion: @escaping (Bool) -> Void) {
        guard !seasonUuid.isEmpty else {
            completion(false)
            return
        }
        
        guard Reachability.isConnectedToNetwork() else {
            if let noInternetView = self.noInternetView {
                noInternetView.isHidden = false
            }
            self.multipartTableView.isScrollEnabled = false
            self.multipartTableView.isUserInteractionEnabled = false
            ProgressIndicator.shared.hide()
            completion(false)
            return
        }
        
        guard let index = self.seasonDataArray.firstIndex(where: { $0.contentUuid == seasonUuid }),
              index >= 0, index < self.seasonDataArray.count else {
            print("❌ Invalid index: \(String(describing: index)). Audio cannot be played.")
            completion(false)
            return
        }
        
        self.reinitializePIPValues()
       
        let seasonContent = self.seasonDataArray[index]
        guard let seasonContentUuid = seasonContent.contentUuid else {
            completion(false)
            return
        }
        
        // Reset data and update ViewModel
        self.episodeContentList?.childContent?.removeAll()
        self.multipartViewModel.parentUuid = ""
        self.multipartViewModel.selectedSeasonUUID = seasonContentUuid
        self.multipartViewModel.seasonNumber = seasonContentUuid
        self.multipartViewModel.seasonName = seasonContent.contentName ?? ""
        self.multipartViewModel.seasonPoster = seasonContent.posters?.mobileApps?.first?.fileUrl ?? ""
        self.currentSelectedSeason = index
        self.seasonButtonTitle = seasonContent.contentName ?? ""
        if let seasonPoster = seasonContent.posters{
            self.multipartViewModel.seasonPoster = seasonPoster.mobileApps?[0].fileUrl ?? ""
        }
        self.multipartViewModel.getAllSeasonEpisodesListDataTask(parentUuid: seasonContentUuid) { success, dataArray, seasonData in
            if success {
                let totalEpisodes = dataArray.count
                if let data = seasonData {
                    self.totalEpisodeCount = totalEpisodes
                    self.episodeContentList = nil
                    self.episodeContentList = data
                    self.episodeContentList?.childContent = dataArray
                    self.multipartViewModel.episodeContentList?.childContent = dataArray
                    self.multipartTableView.reloadData()
                    completion(true)
                }
            } else {
                completion(false)
            }
        }
    }
}

extension PhoenixMultipartDetailsViewController {
    func setChildDataForPlayAll(data: ContentList?) {
        guard let content = data else { return }
        self.isPlayAllChild = true
        selectedChildData = content
        self.multipartViewModel.rootParentUuid.removeAll()
        self.multipartViewModel.contentParentUuid.removeAll()
        self.multipartViewModel.selectedContentUuid.removeAll()
        self.multipartViewModel.structureUuid.removeAll()
        self.multipartViewModel.contentName.removeAll()
        self.multipartViewModel.Isparent.removeAll()
        if content.contentLevel == 2 {
            self.multipartViewModel.rootParentUuid = content.rootParentUuid ?? ""
            self.multipartViewModel.contentParentUuid = content.contentParentUuid ?? ""
            self.multipartViewModel.selectedContentUuid = content.contentUuid ?? ""
            self.multipartViewModel.structureUuid = content.structureUuid ?? ""
            self.multipartViewModel.contentName = content.contentName ?? ""
            self.multipartViewModel.Isparent = "1"
            self.multipartViewModel.contentLevel = content.contentLevel ?? 0
        } else {
            self.multipartViewModel.rootParentUuid = content.rootParentUuid ?? ""
            self.multipartViewModel.selectedContentUuid = content.contentUuid ?? ""
            self.multipartViewModel.structureUuid = content.structureUuid ?? ""
            self.multipartViewModel.contentName = content.contentName ?? ""
            self.multipartViewModel.Isparent = "1"
            self.multipartViewModel.contentLevel = content.contentLevel ?? 0
        }
    }
    
    func setChildMetaData(data: ContentList?){
        guard let content = data else { return }
        guard let contentList = self.episodeContentList?.childContent else { return }
        guard let index = contentList.firstIndex(where: { $0.contentUuid == content.contentUuid }) else { return }
        
        self.isAChildContent = true
        self.isPlayAllChild = false
        self.appD.currentVideoPlayingId = ""
        multipartViewModel.contentUuid = ""
        if !(self.appD.pictureInPictureController?.isPictureInPictureActive ?? false) {
            self.playerViewController.playerView.player.pause()
        }
        self.isPlaying = false
        self.playerViewController.playerView.isHidden = true
        playerViewController.isComingFromPIP = false
        if hasResumed {
            hasResumed = false
        }
        if content.trailerDetails?.fileUrl != "" && content.trailerDetails?.fileUrl != nil{
            hideTrailerButton = false
        } else {
            hideTrailerButton = true
        }
        if (content.offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled  {
            self.hideDownloadButton = false
        } else {
            self.hideDownloadButton = true
        }
        selectedIndex = index
        self.contentName = content.contentName ?? ""
        self.contentDesc = content.contentDesc ?? ""
        self.episodeName = content.contentName ?? ""
        if let childPoster = content.banners?.mobileApps?[0].fileUrl {
            self.poster = childPoster
        } else {
            self.poster = content.posters?.mobileApps?[0].fileUrl ?? ""
        }
        self.multipartViewModel.castDetails = content.castDetails ?? [CastDetails]()
        self.multipartViewModel.getAddonDetails(contentUuid: content.contentUuid ?? "")
        self.multipartViewModel.getRelatedContent(contentUuid: content.contentUuid ?? "")
        self.seasonHeaderName = self.seasonButtonTitle
        isLoadedFirst = true
        self.multipartViewModel.seasonName = self.seasonButtonTitle
        self.multipartTableView.reloadData()
    }
}

extension PhoenixMultipartDetailsViewController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate, BulkDownloadProtocol {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        DispatchQueue.main.async {
            if let currentContentIndex = self.episodeContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId && $0.contentParentUuid == content.contentDetails?.contentParentUuid}){
                let currentIndexPath = IndexPath(row: 1, section: 0)
                
                if let currentCell = self.multipartTableView.cellForRow(at: currentIndexPath) as? PhoenixDetailsPageInfoCell{
                    if progress == 1.0{
                        currentCell.btnDownload.status = .downloaded
                        self.multipartTableView.reloadData()
                    }
                }
            }
        }
    }
    
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                self.gotoLoginPage()
                return
            }
            
            self.isDownloadClicked = true
          
            if episodeContentList?.childContent?.count ?? 0 > 0 {
                for i in 0...episodeContentList!.childContent!.count-1 {
                    if episodeContentList?.childContent?[i].contentUuid == self.selectedChildData?.contentUuid {
                        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: i, isPlayList: 0)
                    }
                }
            }
          
            //If it's a child content
            if self.isAChildContent {
                if let contentList = self.selectedChildData{
                    self.multipartViewModel.downloadContentVideo(allTypesChildList: contentList, index: selectedIndex)
                }
            }
         
            //If it's a parent content
            else {
                ProgressIndicator.shared.show()
                
                //Delay is given to fetch all content from api call
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    self.downloadBulkVideo()
                }
            }
            
            break
        case .downloading:
            print(state)
            break
        case .intermediate:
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
            guard let cell = self.multipartTableView.cellForRow(at: indexPath) as? PhoenixDetailsPageInfoCell else{return}
            switch state {
            case .download:
                cell.lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD)
                break
            case .downloading, .intermediate:
                cell.lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
                break
            case .downloaded:
                cell.lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
                break
            }
        }
    }
    
    func downloadBulkVideo(frompayment: Bool = false) {
        if self.allowedLevel == 2 {
            self.fetchBulkDownloadData(allowedlevel: self.allowedLevel)
        }
        else if self.allowedLevel == 3 {
            ProgressIndicator.shared.hide()
            
            if frompayment {
                self.selectedSeason(seasonuuid: self.contentParentUuid)
                return
            }
            
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
            let viewController : BulkDownloadViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.BULK_DOWNLOAD_VC) as! BulkDownloadViewController
            viewController.delegate = self
            viewController.seasonData = seasonDataArray
            viewController.episodeContentList = self.episodeContentList
            viewController.modalPresentationStyle = .overFullScreen
            self.present(viewController, animated: true)
        }
    }
    
    func selectedSeason(seasonuuid: String) {
        guard !seasonuuid.isEmpty else {
            ProgressIndicator.shared.hide()
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_EPISODES_TO_DOWNLOAD), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
        
        // No action - If season child contents are already downloading or downloaded
        self.bulkdownload.isBulkDownloadStartedModels(parentUUID: seasonuuid) { isDownloaded in
            if isDownloaded {
                self.bulkdownload.downloadStatusModels(parentUUID: seasonuuid) { downloadstate in
                    ProgressIndicator.shared.hide()
                    
                    if downloadstate == 2 {
                        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.SEASON_IS_ALREADY_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                    }
                    else {
                        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.SEASON_IS_DOWNLOADING), backgroundColor: nil, messageColor: .toast_message_Color())
                    }
                }
            }
            else {
                self.multipartViewModel.getAllChildData(parentUuid: seasonuuid, page: 1, fromBulkDownload: true, allowedlevel: 3)
            }
        }
    }
    
    func fetchBulkDownloadData(frompayment: Bool = false, allowedlevel: Int) {
        if allowedlevel == 2 {
            let sortedChild: [ContentList] = sortChildContents(childList: self.episodeContentList?.childContent ?? [], contentType: 1) ?? []
            
            //Child with no video url
            guard sortedChild.count > 0 else {
                ProgressIndicator.shared.hide()
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_EPISODES_TO_DOWNLOAD), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            
            fetchNotDownloadContents(parentuuid:  self.episodeContentList?.contentUuid ?? "", childList: sortedChild) { anyContentToDownload in
                guard anyContentToDownload.count > 0 else {
                    ProgressIndicator.shared.hide()
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                    return
                }
                
                self.bulkdownload.isBulkDownloadStartedModels(parentUUID: self.episodeContentList?.contentUuid ?? "") { isDownloaded in
                    if isDownloaded {
                        self.bulkdownload.downloadStatusModels(parentUUID: self.episodeContentList?.contentUuid ?? "") { downloadstate in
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
                        self.bulkdownload.insertOrUpdateChildModels(parentUUID: self.episodeContentList?.contentUuid ?? "", totalChild: Double(sortedChild.count)) {
                            self.multipartViewModel.bulkDownloadForParent(allowedlevel: allowedlevel, parentuuid: self.episodeContentList?.contentUuid ?? "", childlist: anyContentToDownload, totalchildcount: sortedChild.count, seasonList: [], contenttype: 1)
                        }
                    }
                }
            }
        }
    }
    
    func setBulkEpisode(seasonuuid: String, episodes: [ContentList]) {
        let sortedChild: [ContentList] = sortChildContents(childList: episodes, contentType: 1) ?? []
        
        //Child with no video url
        guard sortedChild.count > 0 else {
            ProgressIndicator.shared.hide()
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_EPISODES_TO_DOWNLOAD), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
   
        fetchNotDownloadContents(parentuuid: seasonuuid, childList: sortedChild) { anyContentToDownload in
            guard anyContentToDownload.count > 0 else {
                ProgressIndicator.shared.hide()
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.SEASON_IS_ALREADY_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            self.bulkdownload.isBulkDownloadStartedModels(parentUUID: seasonuuid) { isDownloaded in
                if isDownloaded {
                    self.bulkdownload.downloadStatusModels(parentUUID: seasonuuid) { downloadstate in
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
                    self.bulkdownload.insertOrUpdateChildModels(parentUUID: seasonuuid, totalChild: Double(sortedChild.count)) {
                        self.multipartViewModel.bulkDownloadForParent(allowedlevel: self.allowedLevel, parentuuid: seasonuuid, childlist: anyContentToDownload, totalchildcount: sortedChild.count, seasonList: self.seasonDataArray, contenttype: 1)
                    }
                }
            }
        }
    }
}

//MARK: - Live Chat
extension PhoenixMultipartDetailsViewController : ChatViewDelegate {
    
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
                self.multipartTableView.reloadData()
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

enum Section0Row {
    case header
    case info
    case chat
    case season
}
