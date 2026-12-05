//
//  PhoenixAudioDetailsPageViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 01/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK
import QuickLook
import MuviPlayer

class PhoenixAudioDetailsPageViewController: UIViewController, UIGestureRecognizerDelegate,NSURLConnectionDataDelegate
    
{
    @IBOutlet weak var tableView: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var poster:String!
    var searchComeing:String! = ""
    var posterForDownload = ""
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
    var content_type:String = "1"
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
    
    //Start Over
    var hideResumeView = false
    var hasResumed: Bool = false
    var showPlayButton: Bool = false
    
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
    var noInternetView : PhoenixNoInternetView!
    var alertUtility = AlertUtility()
    var cellSizeRelatedContent = CGSize(width: 0.0, height: 0.0)
    var selectedContentModels:ViewAllViewModel?
    var window:UIWindow!
    let detailsViewModel = ContentDetailsSinglePartViewModel()
    var relatedcontent_total_count = 0
    var fromContentPartner : Bool = false
    
    var currentAudioPlayingUuid : String? {
        didSet {
            let indexPath = IndexPath(item: 0, section: 1)
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
    }
    
    var isAudioPlaying : Bool?
    var isContentFavourite : Int = 0
    
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    
    var backButton = UIBarButtonItem()
    
    var filePath:URL?
    var addOnTapped = false
    var addOnList : AddOnList?
    
    var isFullScreen:Bool = false
    var isPlaying = false
    
    var fromDocAddon = false
    
    //Polls
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var isPollShowing: Bool = false
    var isPollViewShowing: Bool = false
    
    var recentlyWatchedContent = false
    var recentWatchAPICalled = false
  
    //MARK: -  Lifecycle Function
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stickyPlayerTableSpacing == nil {
            stickyPlayerTableSpacing = StickyAudioPlayerTableSpacing(tableView: tableView, tabBarController: tabBarController, additionalSpacing: 16)
        }
        stickyPlayerTableSpacing?.updateInsets()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        initialSetup()
        setupCallBack()
        setUpTableView()
        setUpForNotificationObserver()
        setUpNavigationBarMenu()
        changeStatusBarStyle()
        self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setUpPollView()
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
        Audio.shared.miniPlayerIsLoading = false
        self.appD.currentlySelectedContentUuid = self.permalink
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        showPaymentPageAlert = true
        isCellSelected = false
        setUpForNotificationObserver()
        self.appD.allowRotate = false
        self.detailsViewModel.isDownloadClicked = self.isDownloadClicked
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            detailsViewModel.actionAfterPayment()
        }
        if self.isDownloadClicked{
            
            //  self.detailsViewModel.isPPVSuncsFunc(true)
        }
        if self.appD.comingFromSingleAODAddon && playerViewController.isComingFromPIP{
            self.addOnTapped = true
            playerViewController.isFullScreen = true
            self.isFullScreen = true
            self.shimmer.stopShimmeringEffect()
            fullScreenStartSetup()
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
        
        self.isAudioPlaying = self.appD.isAudioPlaying
        if let audioId = self.appD.currentAudioPlayingId {
            self.currentAudioPlayingUuid = audioId
        }
        
        //Check Polls
        if let currentAudioId = self.appD.currentAudioPlayingId, self.appD.isAudioPlaying {
            if currentAudioId == self.permalink {
                self.fetchCategorySubPolls(contentData: self.pollsViewModel.currentContentList)
            } else {
                self.isPollShowing = false
            }
        } else {
            self.isPollShowing = false
        }
        
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
          DispatchQueue.main.async {
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
          }
        }
    }
    
    //MARK: - Initial SetUp
    func initialSetup(){
        AudioPlayerManager.shared.pausePlayerInBackgrd = false
        playerViewController.playerDelagte = self
        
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
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.detailsViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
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
        self.isAudioPlaying = self.appD.isAudioPlaying
        if let audioId = self.appD.currentAudioPlayingId {
            self.currentAudioPlayingUuid = audioId
        }
        
        let viewcontroller = PhoenixAudioMiniViewController.shared
        viewcontroller.phoenixAudioPlayerDelegate = self
        viewcontroller.audioMenuDelegate = self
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
        self.tableView.allowsSelection = true
        
        tableView.rowHeight = UITableView.automaticDimension
        
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_CREDITS_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_CREDITS_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_DETAILS_PAGE_INFO_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_INFO_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_RELATED_CONTENT_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_RELATED_CONTENT_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_ADD_ON_TABLE_VIEW_CELL)
        //Season Details Table View Cell
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL)
        
    }
    
    // MARK: - Call all notification observer
    fileprivate func setUpForNotificationObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(reloadContentDetails), name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefreshDetails(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.playAudio(_:)), name: NSNotification.Name(rawValue: "Purchase"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.getContentData), name: NSNotification.Name(rawValue: "reloadReview"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshAudioData(_:)), name: Notification.Name("audioMiniClose"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(audioMiniPlayStatus(_:)), name: Notification.Name("audioMiniPlayStatus"), object: nil)
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAdHideNotification(_:)),
            name: .audioAdDidHidePoll,
            object: nil
        )

    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .audioAdDidHidePoll, object: nil)
    }
    
    
    //MARK: - Setup Navigation Bar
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
    //MARK: - Back Action
    @objc func backAction(){
        
        if self.isPollViewShowing == true {
            self.hidePollView()
            return
        }
        
        if ProgressIndicator.shared.activityIndicator.isAnimating {
            return
        }
        
        ProgressIndicator.shared.hide()
        AudioPlayerManager.shared.pausePlayerInBackgrd = true
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - Setup Call Backs From View Model
    private func setupCallBack(){
        //Show Alert
        detailsViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //Make Toast
        detailsViewModel.showToastMessage = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        //Reload Table View
        detailsViewModel.reloadTableView = { success in
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
        
        // Set Content List Response
        detailsViewModel.setContentListResponse = { result in
            self.dataAarray = result.contentList?.contentList ?? []

            guard let firstContent = self.dataAarray.first else {
                self.showPlayButton = false
                self.isContentFavourite = 0
                self.castdetails = []
                self.tableView.reloadData()
                return
            }

            self.isContentFavourite = firstContent.isFavourite ?? 0
            self.castdetails = firstContent.castDetails ?? []

            self.showPlayButton = !self.hasResumed && firstContent.audioDetails != nil

            if self.recentlyWatchedContent && !self.recentWatchAPICalled{
              self.recentWatchAPICalled = true
              self.playAudio(UIButton())
            }
            // Reload table view
            self.tableView.reloadData()
        }
        
        //Resume Watch - Status
        self.detailsViewModel.setResumeStatus = { success in
            if success {
                self.hasResumed = (self.detailsViewModel.resumeData?.isResume ?? 0 == 1)
                if self.hasResumed  && !self.recentlyWatchedContent{
                    self.showPlayButton = false
                } else {
                    if self.dataAarray.count > 0 {
                        if self.dataAarray[0].audioDetails != nil {
                            self.showPlayButton = true
                        } else {
                            self.showPlayButton = false
                        }
                    }
                }
                DispatchQueue.main.async {
                    let indexPaths = [IndexPath(row: 0, section: 0), IndexPath(row: 1, section: 0)]
                    self.tableView.reloadRows(at: indexPaths, with: .automatic)
                }
            }
        }
        
        //show Invalid ContentError
        detailsViewModel.setInvalidContentError = { success in
            if success {
                self.tableView.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
            }
        }
        
        //Show No Content Found Error
        detailsViewModel.setNoDataError = { success in
            if success {
                self.tableView.isHidden = true
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA), isPushed: true)
            }
        }
        
        //Show Table View
        detailsViewModel.tableViewIsHidden = { success in
            self.tableView.isHidden = success
        }
        
        //is CacheDataShowing
        detailsViewModel.isCacheDataShowing = { success in
            if success {
                self.isCacheDataShowing = true
            } else {
                self.isCacheDataShowing = false
            }
        }
        
        //Set Related Content Data
        detailsViewModel.setRelatedContentData = { result in
            DispatchQueue.main.async {
                self.relatedcontent_array_Vod =
                    (result.relatedContentList?.relatedContentList ?? []).filter {
                        !$0.contentList.isEmpty
                    }

                self.relatedcontent_total_count = result.relatedContentList?.pageInfo?.totalCount ?? 0

                self.tableView.reloadData()
            }
        }
        
        //set RelatedContent Cell Size
        detailsViewModel.setRelatedContentCellSize = { data in
            self.cellSizeRelatedContent = self.getCollectionViewCellSize(imageUrl: data)
        }
        
        //MARK: - Set Addon Data
        detailsViewModel.setAddOnContentData = {success in
            DispatchQueue.main.async {
                self.tableView.reloadSections(IndexSet(integer: 4), with: .none)
                
            }
        }
        
        //MARK: - Play Addon Content
        detailsViewModel.playAddOnContent = { result in
            if self.addOnList?.mediaType == 1{
                self.openVideoPlayer(addOnDetails:self.addOnList)
            }else if self.addOnList?.mediaType == 2{
                self.openAudioPlayer(addOnDetails: self.addOnList)
            }else if self.addOnList?.mediaType == 3{
                self.openDocument(addOnDetails: self.addOnList)
            }
        }
        
        //userInteraction Table
        detailsViewModel.userInteractionTable = { success in
            if success {
                self.tableView.isUserInteractionEnabled = true
            } else {
                self.tableView.isUserInteractionEnabled = false
            }
        }
        
        //show Progress Indicator
        detailsViewModel.showProgressIndicator = { success in
            if success {
                //self.backButton.isEnabled = false
                ProgressIndicator.shared.show()
                // self.navigationItem.leftBarButtonItem?.isEnabled = false
            } else {
                //                self.navigationItem.leftBarButtonItem?.isEnabled = true
                //                self.backButton.isEnabled = true
                ProgressIndicator.shared.hide()
            }
        }
        
        //No Internet -
        detailsViewModel.noInternet = { success in
            if success {
                self.shimmer.stopShimmeringEffect()
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
                self.tableView.isScrollEnabled = false
                self.tableView.isUserInteractionEnabled = false
                ProgressIndicator.shared.hide()
            }
        }
        
        //goToLoginPage
        detailsViewModel.goToLoginPage = { success in
            ProgressIndicator.shared.hide()
            if success {
                //TODO: - Go To Phoenix Login Page
                self.gotoLoginPage()
            }
        }
        
        //show DeafultAlert
        detailsViewModel.showDeafultAlert = { message in
            self.alertUtility.showAlertDefault(vc: self, message: message)
        }
        
        //send To PaymentViewController
        detailsViewModel.sendToPaymentViewController = { output in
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
        
        // show PaymentAlert Action
        detailsViewModel.showPaymentAlertAction = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //go To Video Resolution Controller
        detailsViewModel.goToVideoResolutionController = { data,success in
            if success {
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
                destination.delegate = self
                destination.currentVideoData = data
                self.present(destination, animated: false, completion: nil)
            }
        }
        
        //Go To Youtube Player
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
        
        //Go To HTML Player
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
        
        //Go To Player
        detailsViewModel.gotoPlayerViewController = { success, data, code in
            if success {
                let playerViewController = MuviPlayerViewController.shared
                playerViewController.muviPlayerData = data
                playerViewController.code = code
                playerViewController.modalPresentationStyle = .fullScreen
                self.present(playerViewController, animated: true, completion: nil)
            }
        }
        
        //Go To Video Player Controller
        detailsViewModel.playerViewControllerForVideo = { data in
            self.playerViewController.playerView.isHidden = false
            self.playerViewController.muviPlayerData = data
            self.playerViewController.initialPlayerSetup()
            self.playerViewController.playerView.player.play()
        }
        
        detailsViewModel.showShimmerEffict = { success in
            if success{
                self.shimmer.startShimmeringEffect()
            } else{
                self.shimmer.stopShimmeringEffect()
            }
        }
        
        detailsViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
            if success {
                ProgressIndicator.shared.hide()
                
                //Push Notification
                self.appD.homeAodData = audiodata ?? nil
                
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = false
                viewcontroller.posterUrl = self.detailsViewModel.endChildPoster
                viewcontroller.name = self.detailsViewModel.endChildName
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
                viewcontroller.audioMenuDelegate = self
                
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
        }
        
        detailsViewModel.enableNavigationBar = { enable in
            self.navigationItem.leftBarButtonItem?.isEnabled = enable
            self.navigationItem.removeBarButtonGlass()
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
    
    /// play Audio: For Playing Audio
    ///
    /// - Parameter notification: NSNotification
    @objc func playAudio(_ sender: UIButton){
        //MARK: Do not play audio if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        //Do not hide pip when doc is showing
        if !fromDocAddon {
            if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
                self.appD.pipFromBackground = false
                playerViewController.maximize_Player = false
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
                
            }
        }
        self.showPlayButton = false
        self.appD.playingPlaylistId = ""
        self.playChildAudio()
    }
    
    //Func for Child Click Action
    func playChildAudio(){
        if self.dataAarray[0].audioDetails != nil {
            ProgressIndicator.shared.show()
            Audio.shared.miniPlayerIsLoading = true
            self.currentAudioPlayingUuid = self.dataAarray[0].contentUuid ?? ""
            self.detailsViewModel.playEndLevelChild(content: self.dataAarray[0], isChildClicked: false)
        } else {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
    
    /// This function will reload the content details in corresponding language after language is changed.
    ///
    /// - Parameter no: It is used for information broadcast through a notification center to all registered observers.
    @objc func remoteRefreshDetails(_ no:NSNotification) {
        ProgressIndicator.shared.show()
        
        let contentDetailsOperation = BlockOperation{
            self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
        }
        apiQueue.addOperation(contentDetailsOperation)
    }
    
    func checkForSunbs() {
        ProgressIndicator.shared.show()
        self.detailsViewModel.isPPVSuncsFunc()
        return
    }
    
    func startPlaying(_ sender:Notification)  {
        self.detailsViewModel.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    }
    
    //MARK: - Data reload
    @objc func reloadContentDetails() {
        self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
    }
    
    //MARK: - Audio Mini Closed
    @objc func refreshAudioData(_ notification : Notification) {
        if let data = notification.userInfo as? [String: Bool]{
            let check = data["data"] ?? false
            if check {
                self.appD.currentAudioPlayingId = ""
                self.appD.isAudioPlaying = false
                self.isAudioPlaying = false
                self.currentAudioPlayingUuid = ""
                self.isPollShowing = false
                DispatchQueue.main.async {
                    let indexPaths = [IndexPath(item: 0, section: 0), IndexPath(item: 0, section: 1)]
                    self.tableView.reloadRows(at: indexPaths, with: .none)
                }
                self.hidePollSheetView()
            }
        }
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
            let indexPath = IndexPath(item: 0, section: 1)
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
    }
    
    func gotoLoginPage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .overFullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    //MARK: Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        //TODO - Need to show view all controller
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
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ headerCell: PhoenixAudioHeaderTableViewCell ) {
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.fromvc = "singlepartvc"
        playerViewController.didMove(toParent: self)
        
        headerCell.addSubview(playerViewController.playerView)
        self.addChild(self.playerViewController)
        playerViewController.playerView.bringSubviewToFront(headerCell)
        
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen ? false : true
        playerViewController.playerView.frame = headerCell.bounds
        playerViewController.playerView.bringSubviewToFront(headerCell)
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.addOnTapped ? self.addOnList?.labelName ?? self.appD.name : self.name, isHidde: !isFullScreen)
    }
    
    //MARK: - PIP Here
    func updatePIPData(){
        if self.appD.pictureInPictureController != nil {
            if #available(iOS 14.0, *){
                playerViewController.shouldPIPStop = false
                self.appD.pictureInPictureController.startPictureInPicture()
                self.appD.playerBrightness = UIScreen.main.brightness
            }
        }
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromSingleAODAddon = self.addOnTapped ? true : false
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromMultiDOCAddon = false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromMultiAODAddon = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.permalink = self.permalink
        if self.addOnTapped{
            self.appD.name = self.addOnList?.mediaType != 3 ? self.addOnList?.labelName ?? self.appD.name : self.appD.name
        }else{
            self.appD.name = self.name
        }
        self.appD.poster = self.poster ?? ""
    }
    
    func fullScreenClosedSetup(){
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.tableView.contentOffset = CGPoint(x:0.0, y:-20.0)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.tableView.isScrollEnabled = true
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
        //   self.updatePollViewConstratints(isLandscape: false)
    }
    
    func fullScreenStartSetup() {
        DispatchQueue.main.async {
            if self.dataAarray.count > 0 {
                self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
            } else {
                self.tableView.scrollsToTop = true
            }

            // First, set the orientation and background color
            self.appD.restrictRotation = .landscapeRight
            self.view.backgroundColor = UIColor.appbackgroundColor()

            // Change the orientation to landscape immediately (before any UI updates)
            UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
            
            // Call rotation attempt after changing orientation value
            UIViewController.attemptRotationToDeviceOrientation()
          
            self.tableView.contentOffset = CGPoint(x: 0.0, y: 0.0)
            
            // Now apply other changes after rotation is initiated
            self.navigationController?.setNavigationBarHidden(true, animated: false)
            self.tableView.isScrollEnabled = false
            
            self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
            self.playerViewController.updateFastForwardButtonConstraints(isFullView: true)
        }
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
        self.isAudioPlaying = false
        self.appD.isAudioPlaying = false
        self.currentAudioPlayingUuid = ""
        self.isPollShowing = false
        self.appD.currentAudioPlayingId = ""
        
        self.reinitializePIPValues()
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
}

extension PhoenixAudioDetailsPageViewController: NoInternetConnectionViewDelegate{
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
extension PhoenixAudioDetailsPageViewController{
    
    @objc func downloadContentVideo()  {
        DispatchQueue.main.async {
            print("download button working")
            if self.isInternetAvailable{
                if (defaults.string(forKey: "Keylogin") != nil){
                    self.afterloginDownloadButtonClicked = true
                    self.isDownloadClicked = true
                    self.afterCheckWifiDownload(index: 0)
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
    
    func afterCheckWifiDownload(index: Int){
        
        self.muvi_uniq_id = self.dataAarray[0].contentUuid
        self.streamUnique = self.dataAarray[0].contentUuid ?? ""
        self.movie_stream_uniq_id = self.dataAarray[0].contentUuid
        self.movieUrls = self.dataAarray[0].videoDetails?.hlsPath
        self.permalink = self.dataAarray[0].contentUuid ?? ""
        self.posterForDownload = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
        self.story = self.dataAarray[0].contentDesc
        self.videoDurations = self.dataAarray[0].audioDetails?.duration
        self.name = self.dataAarray[0].contentName ?? ""
        self.detailsViewModel.contentName = self.name
        self.detailsViewModel.audioContentDetails = self.dataAarray[0]
        self.detailsViewModel.isDownloadClicked = true
        self.appD.selectedContentUUID = self.dataAarray[0].contentUuid ?? ""
        
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id && $0.contentDetails?.contentParentUuid == self.dataAarray[0].contentParentUuid})
            if let downloadInex = currentDownloadIndex{
              let currentDownloadData = downloaddata[downloadInex]
              self.detailsViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                self.detailsViewModel.isPPVSuncsFunc(true)
                ProgressIndicator.shared.show()
                return
            }
        }
    }
}

extension PhoenixAudioDetailsPageViewController: VideoResolutionViewControllerDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        if (resolution != nil && videoData != nil){
            self.detailsViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
        }
        
    }
}


// MARK:  - MuviDownloadButton Delegates, MuviDownloadManagerDelegate

extension PhoenixAudioDetailsPageViewController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        DispatchQueue.main.async {
            if self.dataAarray.count > 0{
                let currentParentUuid: String = self.dataAarray[0].contentParentUuid ?? ""
                if self.dataAarray[0].contentUuid == content.contentDetails?.movieStreamUniqueId && currentParentUuid == content.contentDetails?.contentParentUuid {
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
}
// Download Feature End

// MARK: - Handle Header Cell Height Dynamically

extension PhoenixAudioDetailsPageViewController: PhoenixHeaderCellDelegate{
    func updateTableView(noImage: Bool) {
        
    }
    func updateTableView() {
        self.headerHeight = UITableView.automaticDimension
        self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    }
}

extension PhoenixAudioDetailsPageViewController:UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 5
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return 2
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
        
        if section == 2
        {
            headerButton.isHidden = true
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CREDITS)
        }else if section == 3 && relatedcontent_array_Vod.count > 0{
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
            if relatedcontent_total_count > relatedcontent_array_Vod.count {
                headerButton.isHidden = false
            } else {
                headerButton.isHidden = true
            }
        }
        else if section == 4 && self.detailsViewModel.addOnArray.count > 0{
            headerButton.isHidden = true
            headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADDONS)
        }
        headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
       // if section == 1 || section == 2 {
        if (section == 2 && self.castdetails.count > 0) || (section == 3 && relatedcontent_array_Vod.count > 0) || (section == 4 && self.detailsViewModel.addOnArray.count > 0) {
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
            else if indexPath.row == 1{
                return UITableView.automaticDimension
            }
        } else if indexPath.section == 1 {
            if self.dataAarray.count > 0 {
                if let audioData = self.dataAarray[0].audioDetails {
                    return 80
                } else {
                    return 0
                }
            } else {
                return 0
            }
        } else if indexPath.section == 2 {
            if self.castdetails.count == 0 {
                return 0
            } else {
                let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
                let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
                return (cellWidth * 1.31) + 15
            }
        }else if indexPath.section == 3 {
            if self.relatedcontent_array_Vod.count == 0{
                return 0
            } else {
              if self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
                let cellSize = CellSize.shared.getPortrateCellSize()
                let height : CGFloat = cellSize.height
                return height + 15
              } else {
                if let cellSize = CellSize.shared.cellSizeRelatedContent{
                  let height = cellSize.height
                  return height + 15
                } else{
                  let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:  self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
                  let height = cellSize.height
                  return height + 15
                }
              }
            }
        }
        else if indexPath.section == 4{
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
        
        if indexPath.section == 0{
            if indexPath.row == 0
            {
                return self.configHeaderCell(tableView, cellForRowAt: indexPath)
                            
            }
            else if indexPath.row == 1{
                
                return self.configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
                
                                
            }
        } else if indexPath.section == 1 {
            if self.dataAarray.count > 0 {
                if let audioData = self.dataAarray[0].audioDetails {
                    return self.configSongCell(tableView, cellForRowAt: indexPath)
                } else {
                    return UITableViewCell()
                }
            } else {
                return UITableViewCell()
            }
        }
        else if indexPath.section == 2 {
            return self.configCeditCell(tableView, cellForRowAt: indexPath)
        }
        else if indexPath.section == 3 {
            return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
        }
        else if indexPath.section == 4 {
            return self.configAddOnContentCell(tableView, cellForRowAt: indexPath)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 {
            if self.hasResumed {
                self.hasResumed = false
            }
            let indexPaths = [IndexPath(row: 0, section: 0), IndexPath(row: 1, section: 0)]
            self.tableView.reloadRows(at: indexPaths, with: .automatic)
            self.playAudio(UIButton())
        }
    }
    
    func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAudioHeaderTableViewCell{
        let cell: PhoenixAudioHeaderTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, for: indexPath) as! PhoenixAudioHeaderTableViewCell
        cell.btnPlayNow.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.8))
        cell.btnPlayNow.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
        cell.btnPlayNow.addTarget(self, action: #selector(self.playAudio(_:)), for: .touchUpInside)
        cell.btnSeasonName.isHidden = true
        cell.selectionStyle = .none
        if hasResumed  && !self.recentlyWatchedContent{
            cell.btnPlayNow.isHidden = true
        } else {
            cell.btnPlayNow.isHidden = !showPlayButton
        }
        self.embedMuviPlayer(cell)
        self.tableView.alwaysBounceVertical = false
        
        //Polls
        cell.configure(showPolls: self.isPollShowing)
        cell.pollButton.addTarget(self, action: #selector(self.pollsButtonAction(_:)), for: .touchUpInside)
        
        if  self.dataAarray != nil {
            if dataAarray.count > 0 {
                
                //Not playlist
                if self.appD.playingPlaylistId == "" || self.appD.playingPlaylistId == nil {
                    //Audio live
                    if self.dataAarray[indexPath.row].audioDetails?.isFeed == true {
                        
                        let currentAudioId = self.appD.currentAudioPlayingId
                        if currentAudioId == self.permalink {
                            cell.btnPlayNow.isHidden = true
                        } else {
                            cell.btnPlayNow.isHidden = false
                        }
                    }
                    //Ondemand
                    else {
                        if hasResumed {
                            cell.btnPlayNow.isHidden = true
                        } else {
                            cell.btnPlayNow.isHidden = !showPlayButton
                        }
                    }
                } else {
                    //Audio live
                    if self.dataAarray[indexPath.row].audioDetails?.isFeed == true {
                        cell.btnPlayNow.isHidden = false
                    }
                }
                
                if self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl != nil {
                    self.poster = self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl
                    cell.setCustomImage(posterUrl:  self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl ?? "")
                } else {
                    cell.setCustomImage(posterUrl:  "")
                }
            }
        }
        return cell
    }

    /// Updates playback-only header controls without recreating the artwork cell.
    /// Live playback emits several state and poll callbacks in quick succession;
    /// reloading the row for each callback makes the details page visibly flash.
    func refreshVisibleAudioHeader() {
        let indexPath = IndexPath(row: 0, section: 0)
        guard let cell = tableView.cellForRow(at: indexPath) as? PhoenixAudioHeaderTableViewCell else {
            return
        }

        cell.configure(showPolls: isPollShowing)

        guard let audioDetails = dataAarray.first?.audioDetails else {
            cell.btnPlayNow.isHidden = true
            return
        }

        if audioDetails.isFeed == true {
            let isCurrentLiveContent = appD.currentAudioPlayingId == permalink
            let isPlayingPlaylist = !(appD.playingPlaylistId ?? "").isEmpty
            cell.btnPlayNow.isHidden = !isPlayingPlaylist && isCurrentLiveContent
        } else {
            cell.btnPlayNow.isHidden = (hasResumed && !recentlyWatchedContent) || !showPlayButton
        }
    }
    
    func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageInfoCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixDetailsPageInfoCell", for: indexPath) as! PhoenixDetailsPageInfoCell
        cell.stackLiveView.isHidden = true
        cell.lblGenre.isHidden = true
        //Rating and Review
        cell.btnAddRating.setTitle(" \(LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_RATING))", for: .normal)
        cell.btnAddRating.isHidden = !(self.appD.isReviewEnabled || self.appD.isRatingEnabled)
        cell.btnAddRating.addTarget(self, action: #selector(self.addRatingandReview(_:)), for: .touchUpInside)
        cell.btnAddRating.tag = 2

        cell.customButtonView.isHidden = true
      
        //Start Over and Resume
        cell.stackStartOver.isHidden = false
        cell.stackStartOver.axis = .horizontal
        cell.stackStartOver.distribution = .fillEqually
        if hasResumed && !self.recentlyWatchedContent{
            cell.stackStartOver.isHidden = false
        } else {
            cell.stackStartOver.isHidden = true
        }
        print("Show Play Buttons ::::: \(self.showPlayButton)")
        cell.btnResume.addTarget(self, action: #selector (self.resumeCallBack), for: .touchUpInside)
        cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack), for: .touchUpInside)
    
        cell.btnType.setTitle(" \("Comedy, Drama")", for: .normal)
        cell.btnType.isHidden = true
        cell.stackTypeRating.isHidden = true
        
        //Marturity Rating
        if UserDefaults.standard.string(forKey: "require_registration") != "1" {
            cell.stackTypeRating.isHidden = true
            cell.btnAddRating.isHidden = true
        }
        if self.dataAarray.first?.maturityRating ?? 0 != 0 && appD.isMaturityRatingEnabled{
            cell.btnMaturityRating.isHidden = false
            cell.btnMaturityRating.setTitle("\(String(self.dataAarray.first?.maturityRating  ?? 0))+", for: .normal)
        } else{
            cell.btnMaturityRating.isHidden = true
        }
        cell.stackRating.isHidden = cell.btnRating.isHidden && cell.btnAddRating.isHidden && cell.btnMaturityRating.isHidden
        cell.lblReleaseYear.text = " • \("2021-2022")"
        cell.lblReleaseYear.isHidden = true

        //Favourite
        if self.appD.favouriteContentEnabled == true {
          cell.viewFavourite.isHidden = false
        } else {
          cell.viewFavourite.isHidden = true
        }
        cell.viewAddToList.isHidden = true
        
        //Share
        cell.viewShare.isHidden = false
        cell.btnShare.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
        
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
        
        //Ratings
        if self.dataAarray.count > 0 {
            if self.dataAarray[0].avgRating ?? 0.0 > 0.0 && self.appD.isRatingEnabled && UserDefaults.standard.string(forKey: "require_registration") == "1" {
                cell.btnRating.isHidden = false
                cell.btnRating.setTitle(" \(self.dataAarray[0].avgRating ?? 0.0) ", for: .normal)
                cell.btnRating.addTarget(self, action: #selector(self.addRatingandReview(_:)), for: .touchUpInside)
                cell.btnRating.tag = 1
            }else{
                cell.btnRating.isHidden = true
            }

            //Download and Offline
            self.videoDurations = self.dataAarray[0].audioDetails?.duration ?? ""
            if (self.dataAarray[0].offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled{
                setupDownloadButton(btnDownload: cell.btnDownload, lblDownload: cell.lblDownload)
                cell.viewDownload.isHidden = false
                cell.btnDownload.tag = indexPath.row
                if self.detailsViewModel.downloadButton != nil {
                    self.detailsViewModel.downloadButton.delegate = self
                }
                self.detailsViewModel.downloadButton = cell.btnDownload
            }else{
                cell.viewDownload.isHidden = true
            }
            cell.viewDownload.isHidden = true
            if self.appD.targetName == "Red Eye Valley" || self.appD.targetName == "Sigma" {
                cell.viewDownload.isHidden = true
            }
            
            //Title
            cell.lblTitle.text = self.dataAarray[0].contentName?.safeDisplay ?? ""
            cell.lblTitle.font = UIFont.lblBold().withSize(20)
            if UIDevice.current.userInterfaceIdiom == .pad {
                cell.lblTitle.font = UIFont.lblBold().withSize(20)
            }
            
            self.story = (self.dataAarray[0].contentDesc! as NSString).replacingOccurrences(of: "<br>", with: "")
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
        
            //Cast Details
            if let castDetails = dataAarray[0].castDetails{
                let directedName : String = ContentSupport.shared.getDirectorName(castDetails: castDetails)
                if directedName == "" {
                    cell.stackReleaseRating.isHidden = true
                    cell.lblDirectedBy.isHidden = true
                    cell.lblDirectorName.isHidden = true
                    cell.lblDirectorName.text = ""
                } else {
                    cell.stackReleaseRating.isHidden = false
                    cell.lblDirectedBy.isHidden = false
                    cell.lblDirectorName.isHidden = false
                    cell.lblDirectorName.text = directedName
                }
            }else{
                cell.stackReleaseRating.isHidden = true
                cell.lblDirectedBy.isHidden = true
                cell.lblDirectorName.isHidden = true
                cell.lblDirectorName.text = ""
            }
        }
      
        self.detailsViewModel.downloadButton = cell.btnDownload
        
        if UserDefaults.standard.string(forKey: "require_registration") == "1" {
            if cell.viewDownload.isHidden, cell.viewShare.isHidden, cell.viewFavourite.isHidden, cell.viewAddToList.isHidden{
                cell.contentActionButtonsView.isHidden = true
            }
        } else {
            cell.contentActionButtonsView.isHidden = true
        }
        
        cell.ambienceDelegate = self
        cell.isShowAmbienceBtn = true
        
        // For audio live only share option should display
        if let firstItem = self.dataAarray.first, firstItem.audioDetails?.isFeed == true {
            cell.viewDownload.isHidden = true
            cell.stackStartOver.isHidden = true
        }
        
        return cell
        
    }
    
    func configSongCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsAudioTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, for: indexPath) as! PhoenixSeasonDetailsAudioTableViewCell
        if self.dataAarray.count > 0 {
            cell.childContentDetails = self.dataAarray[0]
        }
        //MARK: - To Do Equalizer
        if let currentAudioId = self.appD.currentAudioPlayingId  {
          if !self.appD.isAudioAddonPlaying && currentAudioId == self.permalink && self.appD.playingPlaylistId == "" {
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
        }
        
        if UserDefaults.standard.string(forKey: "require_registration") == "1" {
            cell.btnDownload.tag = indexPath.row
            cell.btnDownload.movieStreamUniqueId = self.dataAarray[0].contentUuid
            if self.detailsViewModel.downloadButton != nil {
                self.detailsViewModel.downloadButton.delegate = self
            }
            self.detailsViewModel.downloadButton = cell.btnDownload
            setupDownloadButton(btnDownload: cell.btnDownload, lblDownload: UILabel())
          if (self.dataAarray[0].offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled{
                cell.btnDownload.isHidden = false
            }
            else
            {
                cell.btnDownload.isHidden = true
            }
        }
        else {
            cell.btnDownload.isHidden = true
        }
        
        cell.btnExpand.isHidden = false
        cell.btnExpand.addTarget(self, action: #selector(self.songMenuButtonAction(sender:)), for: .touchUpInside)
        cell.btnExpand.tag = indexPath.row
        cell.btnExpand.tintColor = .textColor()
        
        cell.freeTagWidthConst.constant = 0
        
        // For audio live hide download option
        if let firstItem = self.dataAarray.first, firstItem.audioDetails?.isFeed == true {
            cell.btnDownload.isHidden = true
        }
        
        return cell
    }
    
    @objc func songMenuButtonAction(sender: UIButton) {
        guard let firstContent = self.dataAarray.first else {
            return
        }
        
        let vc = PlayListStoryboardManager.instantiateViewController(.AudioPlayerMenuSheetViewController, from: .Playlist) as! AudioPlayerMenuSheetViewController
        vc.contentList = firstContent
        vc.contentUuid = firstContent.contentUuid ?? ""
        vc.contentName = firstContent.contentName ?? ""
        vc.contentDuration = firstContent.audioDetails?.duration ?? ""
        vc.posterImageUrl = firstContent.posters?.mobileApps?[0].fileUrl ?? ""
        vc.contentType = 2
        vc.delegate = self
        vc.isComingFromDetailsPage = true
        vc.isLive = (firstContent.audioDetails?.isFeed as? Bool == true) ? 1 : 0
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }
    
    
    func configCeditCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixCreditsTableViewCell{
        let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixCreditsTableViewCell", for: indexPath) as! PhoenixCreditsTableViewCell
        if self.dataAarray.count > 0, let castDetails = dataAarray[0].castDetails {
            cell.castDetails = castDetails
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
    
    func setupDownloadButton(btnDownload:MuviDownloadButton, lblDownload: UILabel){
        btnDownload.progressColor = .clear
        btnDownload.outlineColor = .clear
        btnDownload.progressTextColor = .clear
        btnDownload.downloadImageColor = UIColor.textColor()
        btnDownload.progress = 0.0
        btnDownload.downloadImage = UIImage.gifImageWithName("downloading_icon")?.images?.first?.withRenderingMode(.alwaysTemplate)
        btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")?.withRenderingMode(.alwaysTemplate)
        btnDownload.downloadCompleteImage = UIImage(named: "downloaded.png")?.withRenderingMode(.alwaysTemplate)
        if #available(iOS 13.0, *) {
            if let gifFrames = UIImage.gifImageWithName("downloading_icon")?.images {
                let tintedFrames = gifFrames.map { frame in
                    frame.withRenderingMode(.alwaysTemplate).withTintColor(UIColor.textColor())
                }
                btnDownload.downloadingImage = UIImage.animatedImage(with: tintedFrames, duration: 1.5)
            }
        }
        
        btnDownload.delegate = self
        btnDownload.showProgress = true
        btnDownload.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        let currentParentUuid: String = self.dataAarray[0].contentParentUuid ?? ""
        let offlineVideoContent = VideoDetailsEntity.fetchData(userId: currentUserId).first(where: {$0.movieStreamUniqueId == self.dataAarray[0].contentUuid && $0.parentUuid == currentParentUuid})
        if offlineVideoContent != nil{
            if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
                
                CoreDataHelper.fetchModelsForUniqueId(with: offlineVideoContent?.movieStreamUniqueId ?? "", parentUuid: offlineVideoContent?.parentUuid ?? "") { data in
                    if let audioData = data {
                        if audioData.downloadStatus == DownloadStatus.downloaded{
                            btnDownload.status = .downloaded
                            lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
                        }else{
                            btnDownload.status = .intermediate
                            lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
                        }
                    } else {
                        btnDownload.status = .intermediate
                        lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
                    }
                }
            }else{
                btnDownload.status = .downloaded
                lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
            }
        }else{
            btnDownload.downloadImageColor = UIColor.textColor()
            btnDownload.status = .download
            lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
        }
        btnDownload.statusLabel = lblDownload
    }
    
    @objc func addRatingandReview(_ sender: UIButton){
        if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_REVIEW_RATING, bundle: nil)
            let reviewratingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.REVIEW_RATING_VIEW_CONTROLLER) as! ReviewRatingViewController
            reviewratingVC.contentUuid = self.dataAarray[0].contentUuid ?? ""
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
}

extension PhoenixAudioDetailsPageViewController:RelatedContentDelegate{
    
    func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
        self.detailsViewModel.playEndLevelChild(content: content, isChildClicked: true)
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.topViewController() != destination{
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
}


extension PhoenixAudioDetailsPageViewController : CastDetailsDelegate {
    func goToCastVC(castDetail: Muvi6APISDK.CastDetails) {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixCastDetailsViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CAST_DETAILS_VIEW_CONTROLLER) as! PhoenixCastDetailsViewController
        viewController.castDetails = castDetail
        viewController.castUuid = castDetail.castUuid
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
}

extension PhoenixAudioDetailsPageViewController : PlayerDelegate {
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
    self.appD.currentVideoPlayingId = ""
    if self.appD.airplayConnected == true {
        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_VIDEO_HAS_COMPLETED_PLAYING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
    }
      if self.appD.comingFromSingleAODAddon{
          self.appD.comingFromSingleAODAddon = false
      }
      if isFullScreen || addOnTapped{
        isFullScreen = false
        addOnTapped = false
        self.playerViewController.updatePollButtonConstraints(isFullView: false)
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
        fullScreenClosedSetup()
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
    
  func backButtonTabbed() {
      if self.appD.airplayConnected == true {
          self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
    //  self.setChromeCast()
      self.isFullScreen = false
      self.navigationController?.navigationBar.isHidden = false
      self.tableView.reloadData()
      fullScreenClosedSetup()
      if addOnTapped{
          if self.appD.isExpPictureInPicture{
              updatePIPData()
          }
          else{
              self.stopVideoPlayer()
          }
      }
      
      
  }

  func previoutButtonTapped(media: MediaQueueModel) {

  }

  func nextButtonTapped(media: MediaQueueModel, isAutoplay: Bool) {

  }
    
    func pollsButtonTapped(status: Bool) {
       
    }
    
    func airPlayConnectionChanged(status: Bool) {
       
    }
    
    func airPlayConnected(status: Bool) {
       
    }
}

extension PhoenixAudioDetailsPageViewController : PhoenixAudioPlayerDelegate , PhoenixAmbienceMenuClickDelegate {
    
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
                self.refreshVisibleAudioHeader()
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
                self.refreshVisibleAudioHeader()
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
            self.refreshVisibleAudioHeader()
        }
    }
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        if self.appD.isAudioPlaying{
            self.appD.currentAudioPlayingId = audioUuid
            self.currentAudioPlayingUuid = audioUuid
            
            DispatchQueue.main.async {
                let indexPath = IndexPath(item: 0, section: 1)
                self.tableView.reloadRows(at: [indexPath], with: .none)

            }
        }
    }
    
    func isAudioPlaying(status: Bool) {
        if status == true {
            self.isAudioPlaying = true
            self.appD.isAudioPlaying = true
        } else {
            self.appD.isAudioPlaying = false
            self.isAudioPlaying = false
        }
      
        DispatchQueue.main.async {
            let indexPath = IndexPath(item: 0, section: 1)
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
    }
    
    
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            self.appD.currentAudioPlayingId = ""
            self.appD.isAudioPlaying = false
            self.isAudioPlaying = false
            self.currentAudioPlayingUuid = ""
            
            if self.isPollViewShowing == true {
                self.hidePollSheetView()
            }
            
            self.isPollShowing = false
            
            let indexPaths = [IndexPath(item: 0, section: 0), IndexPath(item: 0, section: 1)]
            self.tableView.reloadRows(at: indexPaths, with: .none)
        }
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


extension PhoenixAudioDetailsPageViewController : AudioMenuListActionDelegate, AudioMenuSelectionAction {
    func isAddToListButtonTapped(status: Bool, contentUuid: String) {
        if status == true {
            AudioPlayerManager.shared.pause()
            self.hideAudioStickyPlayer()
            self.appD.currentAudioPlayingId = ""
            self.appD.isAudioPlaying = false
            self.isAudioPlaying = false
            self.currentAudioPlayingUuid = ""
            self.isPollShowing = false
            
            DispatchQueue.main.async {
                let indexPaths = [IndexPath(row: 0, section: 0), IndexPath(row: 0, section: 1)]
                self.tableView.reloadRows(at: indexPaths, with: .none)
            }
            
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                self.gotoLoginPage()
                return
            }
            self.goToPlaylistAddAction(contentUuid: contentUuid)
        }
    }
    
    func selectedMenu(menuType: Int, contentUuid: String) {
        if menuType == 1 {
            return
        }
        else if menuType == 3 && self.appD.targetName == Target.Chilling {
            
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
            viewController.ambienceMenuFrom = .detailPage
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
            
        } 
        else if menuType == 4 {
            self.shareContent()
            return
        }
        else {
            //AudioPlayerManager.shared.pause()
            //self.hideAudioStickyPlayer()
            self.appD.currentAudioPlayingId = ""
            self.appD.isAudioPlaying = false
            self.isAudioPlaying = false
            self.currentAudioPlayingUuid = ""
            self.isPollShowing = false
            
            DispatchQueue.main.async {
                let indexPaths = [IndexPath(row: 0, section: 0), IndexPath(row: 0, section: 1)]
                self.tableView.reloadRows(at: indexPaths, with: .none)
            }
            
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                self.gotoLoginPage()
                return
            }
            self.goToPlaylistAddAction(contentUuid: contentUuid)
        }
    }
    
    func goToPlaylistAddAction(contentUuid: String){
        let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
        vc.contentUuid = contentUuid
        vc.selectedPlaylistType = 2
        vc.isComingFromPlayerVc = false
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: - Share
extension PhoenixAudioDetailsPageViewController {
    func shareContent() {
        self.setDeeplink()
    }
    
    @objc func shareBtnTapped() {
        self.setDeeplink()
    }
    
    func setDeeplink() {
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
                                        isParent: "0",
                                        contentLevel: "0",
                                        contentAssetType: "2",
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
extension PhoenixAudioDetailsPageViewController:PhoenixAddOnContentDelegate{
    func contentClicked(addOnDetails: AddOnList?){
        self.addOnTapped = true
        self.detailsViewModel.addOnTapped = true
        self.addOnList = addOnDetails
        
        fromDocAddon = false
        if addOnDetails?.mediaType == 3 {
            fromDocAddon = true
        }
        
        self.playAudio(UIButton())
    }
    
    func openVideoPlayer(addOnDetails:AddOnList?)
    {
        stopCurrentPlayer()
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
        let muviPlayerData = MuviPlayerModel(videoURL: addOnDetails?.mediaDetails?.fileUrl ?? "")
        
        self.isPlaying = true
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
            self.tableView.reloadData()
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

extension PhoenixAudioDetailsPageViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
        return filePath! as QLPreviewItem
    }
}


extension PhoenixAudioDetailsPageViewController {
    @objc func resumeCallBack(){
        self.hideStartOverStack()
        self.playAudio(UIButton())
    }
    @objc func startOverCallBack(){
        self.hideStartOverStack()
        self.appD.startOverAOD = true
        self.playAudio(UIButton())
    }
    func hideStartOverStack(){
        self.hasResumed = false
        let indexPaths = [IndexPath(row: 0, section: 0), IndexPath(row: 1, section: 0)]
        self.tableView.reloadRows(at: indexPaths, with: .automatic)
    }
}

extension PhoenixAudioDetailsPageViewController : PollViewDelegate {
   
    /*
     // MARK: - Set the Poll View
     func setUpPollView() {
         var window: UIWindow?
         var statusBarHeight: CGFloat = 0

         if #available(iOS 13.0, *) {
             if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }) {
                 window = keyWindow
                 statusBarHeight = windowScene.statusBarManager?.statusBarFrame.height ?? 0
             }
         } else {
             window = UIApplication.shared.keyWindow
             statusBarHeight = UIApplication.shared.statusBarFrame.height
         }

         guard let window = window else {
             print("Unable to retrieve UIWindow.")
             return
         }

         // Remove existing poll view if present
         pollInnerView?.removeFromSuperview()

         // Initialize PollView
         pollInnerView = PollView(frame: window.bounds)
         pollInnerView.delegate = self
         pollInnerView.isFullScreen = false
         pollInnerView.isHidden = true
         pollInnerView.translatesAutoresizingMaskIntoConstraints = false
         pollInnerView.tag = 9999
         window.addSubview(pollInnerView)
         window.bringSubviewToFront(pollInnerView)

         // Calculate navigation bar height
         let navigationBarHeight: CGFloat = navigationController?.navigationBar.frame.height ?? 44.0
         let totalTopHeight = statusBarHeight + navigationBarHeight
         let screenHeight = UIScreen.main.bounds.height
         let desiredHeight = (UIScreen.main.bounds.width * 9 / 16) + totalTopHeight
         self.potratitPollScreenHeight = screenHeight - desiredHeight

         self.updatePollViewConstratints(parentView: window)
     }
     */
    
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
                            self.refreshVisibleAudioHeader()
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
    
    @objc func pollsButtonAction(_ sender: UIButton){
        if self.isPollViewShowing {
            return
        }
        
        self.showPollView()
    }
}
