//
//  RaidenSinglepartAudioViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 28/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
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

class RaidenSinglepartAudioViewController: UIViewController {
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

  var playerViewController = RaidenPlayerViewController.shared
  let apiQueue = OperationQueue()
  var contentDetails: ContentDetails!
  let appD = UIApplication.shared.delegate as! AppDelegate
  var castdetails: [CastDetails] = [CastDetails]()
  var dataAarray: [ContentList] = [ContentList]()
  var videoData: MuviPlayerModel?
  var trailerData: MuviPlayerModel?
  var PPVData: PPVCheckModel?
  var shimmer : RaidenSinglePartAudioShimmer!
  var relatedcontent_array_Vod =  [RelatedContentList]()
  var noInternetView : PhoenixNoInternetView!
  var alertUtility = AlertUtility()
  var cellSizeRelatedContent = CGSize(width: 0.0, height: 0.0)
  var selectedContentModels:ViewAllViewModel?
  var window:UIWindow!
  let detailsViewModel = ContentDetailsSinglePartViewModel()
  var relatedcontent_total_count = 0
  var isFullScreen:Bool = false
  var isPlaying = false

  //Resume Start Over
  var hasResumed: Bool = false
  var showPlayButton: Bool = false

  var currentAudioPlayingUuid : String? {
    didSet {
      let indexPath = IndexPath(item: 0, section: 1)
      self.tableView.reloadRows(at: [indexPath], with: .none)
    }
  }

  var isAudioPlaying : Bool?
  var isContentFavourite : Int = 0

  var backButton = UIBarButtonItem()
    
 var filePath:URL?
 var addOnTapped = false
 var addOnList : AddOnList?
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
  }
  override func viewWillAppear(_ animated: Bool) {
    Audio.shared.miniPlayerIsLoading = false
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    showPaymentPageAlert = true
    isCellSelected = false
    setUpForNotificationObserver()
    self.appD.allowRotate = false
    self.self.detailsViewModel.isDownloadClicked = self.isDownloadClicked
    if (self.appD.fromPaymentPage){
      self.appD.fromPaymentPage = false
      return
    }
    else if (self.appD.loginPlay) {
      self.detailsViewModel.actionAfterPayment()
    }
    if self.isDownloadClicked{

      //  self.self.detailsViewModel.isPPVSuncsFunc(true)
    }
      if self.appD.comingFromSingleAODAddon && playerViewController.isComingFromPIP{
          self.addOnTapped = true
          playerViewController.isFullScreen = true
          self.isFullScreen = true
          self.shimmer.stopShimmeringEffect()
          fullScreenStartSetup()
      }
    MuviDownloadManager.shared.delegate = self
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
    if let tabBarController = self.tabBarController as? RaidenTabbarViewController{
      DispatchQueue.main.async {
        tabBarController.updateAudioStricyPlayerPortion(viewController: self)
      }
    }
      
      //Check Polls
      if self.appD.isAudioPlaying {
          self.fetchCategorySubPolls(contentData: self.pollsViewModel.currentContentList)
      }
  }

  //MARK: - Initial SetUp
  func initialSetup(){
    self.playerViewController.playerDelagte = self
    AudioPlayerManager.shared.pausePlayerInBackgrd = false
    self.setBackgroundColor()
    self.tableView.backgroundColor = UIColor.clear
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
    self.self.detailsViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
    self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
    self.view.backgroundColor = UIColor.appbackgroundColor()
    //Shimmer View
    shimmer = RaidenSinglePartAudioShimmer(frame: self.view.bounds)
    self.view.addSubview(shimmer)
    if UserDefaults.standard.string(forKey: "isStream") == "1"
    {
      self.streaming_restriction = 1
    }

    if isComingFromOffline == false{
      self.detailsViewModel.actionIfPageNotComingFromOffline(permalink: self.permalink)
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
    //CAST Cell
    self.tableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL)

    //Details Page Info Cell
    self.tableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL)

    //Audio Header Page
    self.tableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL)

    //Realated Content Cell
    self.tableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL)

    //Season Details Table View Cell
    self.tableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL)
    
    //Add On Table View Cell
    self.tableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL)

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
    self.detailsViewModel.showAlert = { alert in
      self.present(alert, animated: true, completion: nil)
    }

    //Make Toast
    self.detailsViewModel.showToastMessage = { message in
      self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }

    //Reload Table View
    self.detailsViewModel.reloadTableView = { success in
      DispatchQueue.main.async {
        self.tableView.reloadData()
      }
    }

      //MARK: - Set Addon Data
      self.detailsViewModel.setAddOnContentData = {success in
          self.tableView.reloadSections(IndexSet(integer: 4), with: .none)
      }
      
    //MARK: - Play Addon Content
    self.detailsViewModel.playAddOnContent = { result in
          if self.addOnList?.mediaType == 1{
            self.openVideoPlayer(addOnDetails:self.addOnList)
          }else if self.addOnList?.mediaType == 2{
              self.openAudioPlayer(addOnDetails: self.addOnList)
          }else if self.addOnList?.mediaType == 3{
              self.openDocument(addOnDetails: self.addOnList)
          }
      }
      
    //Set Content List Response
    self.detailsViewModel.setContentListResponse = { result in
      self.dataAarray = result.contentList?.contentList ?? [ContentList]()
      self.isContentFavourite = self.dataAarray[0].isFavourite ?? 0
      if let castdetails = self.dataAarray[0].castDetails{
        self.castdetails = castdetails
      }
      if self.hasResumed && !self.recentlyWatchedContent{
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
      
      if self.recentlyWatchedContent && !self.recentWatchAPICalled{
        self.recentWatchAPICalled = true
        self.playAudio(UIButton())
      }
      
      self.tableView.reloadData()
    }
    
    
      //Resume Watch - Status
      self.detailsViewModel.setResumeStatus = { success in
          if success {
              self.hasResumed = (self.detailsViewModel.resumeData?.isResume ?? 0 == 1)
              if self.hasResumed && !self.recentlyWatchedContent{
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
    self.detailsViewModel.setInvalidContentError = { success in
      if success {
        self.tableView.isHidden = true
        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
      }
    }

    //Show No Content Found Error
    self.detailsViewModel.setNoDataError = { success in
      if success {
        self.tableView.isHidden = true
        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA))
      }
    }

    //Show Table View
    self.detailsViewModel.tableViewIsHidden = { success in
      self.tableView.isHidden = success
    }

    //is CacheDataShowing
    self.detailsViewModel.isCacheDataShowing = { success in
      if success {
        self.isCacheDataShowing = true
      } else {
        self.isCacheDataShowing = false
      }
    }

    //Set Related Content Data
    self.detailsViewModel.setRelatedContentData = { result in
        self.relatedcontent_array_Vod = (result.relatedContentList?.relatedContentList ?? [RelatedContentList]()).filter{
           return $0.contentList.count != 0
        }
        self.relatedcontent_total_count = result.relatedContentList?.pageInfo?.totalCount ?? 0
    }

    //No Internet -
    self.detailsViewModel.noInternet = { success in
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
    self.detailsViewModel.goToLoginPage = { success in
        ProgressIndicator.shared.hide()
      if success {
        //TODO: - Go To Phoenix Login Page
        self.gotoLoginPage()
      }
    }

    //show DeafultAlert
    self.detailsViewModel.showDeafultAlert = { message in
      self.alertUtility.showAlertDefault(vc: self, message: message)
    }

    //send To PaymentViewController
    self.detailsViewModel.sendToPaymentViewController = { output in
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
      let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
      paymentVc.page = output
      paymentVc.isMultipartContent = false

      if self.self.detailsViewModel.contentLevel == 2 {
        self.appD.selectedContentUUID = self.self.detailsViewModel.rootParentUuid
        paymentVc.multiPartContentUUIDs.append(self.self.detailsViewModel.rootParentUuid)
        paymentVc.multiPartContentUUIDs.append(self.self.detailsViewModel.contentParentUuid)
        paymentVc.multiPartContentUUIDs.append(self.self.detailsViewModel.selectedContentUuid)
        paymentVc.isMultipartContent = true
      }
      else if self.self.detailsViewModel.contentLevel == 1 {
        self.appD.selectedContentUUID = self.self.detailsViewModel.rootParentUuid
        paymentVc.multiPartContentUUIDs.append(self.self.detailsViewModel.rootParentUuid)
        paymentVc.multiPartContentUUIDs.append(self.self.detailsViewModel.selectedContentUuid)
        paymentVc.isMultipartContent = true
      }

      paymentVc.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(paymentVc, animated: true)
    }

    // show PaymentAlert Action
    self.detailsViewModel.showPaymentAlertAction = { alert in
      self.present(alert, animated: true, completion: nil)
    }

    //go To Video Resolution Controller
    self.detailsViewModel.goToVideoResolutionController = { data,success in
      if success {
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
        destination.delegate = self
        destination.currentVideoData = data
        self.present(destination, animated: false, completion: nil)
      }
    }
      
    //Go To Video Player Controller
    self.detailsViewModel.playerViewControllerForVideo = { data in
      self.playerViewController.playerView.isHidden = false
      self.playerViewController.muviPlayerData = data
      self.playerViewController.initialPlayerSetup()
      self.playerViewController.playerView.player.play()
    }

    self.detailsViewModel.showShimmerEffict = { success in
      if success{
          self.shimmer.startShimmeringEffect()
      } else{
          self.shimmer.stopShimmeringEffect()
      }

    }

      self.detailsViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
          if success {
              ProgressIndicator.shared.hide()
              
              //Push Notification
              self.appD.homeAodData = audiodata ?? nil
              
              let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
              self.appD.isComingFromOffline = false
              self.appD.isAudioAddonPlaying = false
              self.appD.isAudioChannelPlaying = false
              viewcontroller.posterUrl = self.self.detailsViewModel.endChildPoster
              viewcontroller.name = self.self.detailsViewModel.endChildName
              viewcontroller.rootParentUuid = audiodata.rootParentUuid
              viewcontroller.maturityRatingMinAge = audiodatamodel?.maturityRating ?? 0
              
              //Custom data for media log
              viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
              viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
              viewcontroller.customData.contentName = self.self.detailsViewModel.endChildName
              viewcontroller.customData.contentCreatedBy = audiodata.contentCreatedBy ?? ""
              viewcontroller.customData.userType = audiodata.userType ?? ""
              
              //MARK: Audio ad
              viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
              viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
              AudioAd.shared.isAudioAdPlaying = false
              AudioAd.shared.currentTrackInfo = nil
              AudioAd.shared.isSliderSeeking = false
              AudioAd.shared.currentAudioURL = audiodata.audioDetails?.fileUrl
              AudioAd.shared.currentAudioResumeTime = audiodatamodel?.resumeTime ?? 0.0
              NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
              self.appD.isAudioPostRollPlaying = false
              
              //Check the Polls for the Audio
              if self.permalink == audiodata.contentUuid {
                  self.fetchCategorySubPolls(contentData: audiodata)
              }
              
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
      
      self.detailsViewModel.enableNavigationBar = { enable in
        self.navigationItem.leftBarButtonItem?.isEnabled = enable
        self.navigationItem.removeBarButtonGlass()
      }
      
      self.detailsViewModel.streamRestriction = {
          ProgressIndicator.shared.hide()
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
      
      //Do not hide pip when doc is showing
      if !fromDocAddon {
          if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
              self.appD.pipFromBackground = false
              playerViewController.maximize_Player = false
              self.appD.stopPIP = true
              self.appD.pictureInPictureController.stopPictureInPicture()
          }
      }
      
      self.appD.playingPlaylistId = ""
      self.playChildAudio()
  }

  //Func for Child Click Action
  func playChildAudio(){
    if self.dataAarray[0].audioDetails != nil {
        ProgressIndicator.shared.show()
        Audio.shared.miniPlayerIsLoading = true
        self.currentAudioPlayingUuid = self.dataAarray[0].contentUuid ?? ""
        self.self.detailsViewModel.playEndLevelChild(content: self.dataAarray[0], isChildClicked: false)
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
    self.self.detailsViewModel.isPPVSuncsFunc()
    return
  }

  func startPlaying(_ sender:Notification)  {
    self.self.detailsViewModel.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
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
        self.hidePollSheetView()
          
        DispatchQueue.main.async {
          let indexPaths = [IndexPath(item: 0, section: 0), IndexPath(row: 0, section: 1)]
          self.tableView.reloadRows(at: indexPaths, with: .none)
        }
      }
    }
  }
    
    //MARK: - PIP Here
    func updatePIPData(){
        if #available(iOS 14.0, *){
            playerViewController.shouldPIPStop = false
            self.appD.pictureInPictureController.startPictureInPicture()
            self.appD.playerBrightness = UIScreen.main.brightness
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
    
    // MARK:  - Muvi Player
    func embedMuviPlayer(_ mainPlayerView: UIView ) {
        playerViewController.beginAppearanceTransition(true, animated: true)
        playerViewController.fromvc = "singlepartvc"
        playerViewController.didMove(toParent: self)
        self.addChild(self.playerViewController)
        playerViewController.playerView.frame = mainPlayerView.bounds
        mainPlayerView.addSubview(playerViewController.playerView)
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
 
        playerViewController.playerView.isHidden = playerViewController.isComingFromPIP || isFullScreen ? false : true
        playerViewController.playerView.frame = mainPlayerView.bounds
        playerViewController.playerView.bringSubviewToFront(mainPlayerView)
        playerViewController.playerView.controls?.backButton?.isHidden = !isFullScreen
        playerViewController.playerView.controls?.setTitle(value: self.addOnTapped ? self.addOnList?.labelName ?? self.appD.name : self.name, isHidde: !isFullScreen)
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
        RaidenPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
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
    
  func gotoLoginPage(){
    //self.stopCurrentPlayer()
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
    let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
    viewController.mainTabbar = self.tabBarController
    viewController.modalPresentationStyle = .overFullScreen
    self.present(viewController, animated: false, completion: nil)
  }

  //MARK: Button Action
  @objc func secHeaderButtonTapped(sender: UIButton) {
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
    
    func fullScreenClosedSetup(){
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.tableView.contentOffset = CGPoint(x:0.0, y:-20.0)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.tableView.isScrollEnabled = true
        self.view.backgroundColor = UIColor.appbackgroundColor()
     //   self.updatePollViewConstratints(isLandscape: false)
    }
    
    func fullScreenStartSetup(){
        if self.dataAarray.count > 0{
            DispatchQueue.main.async {
                self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
            }
        }else{
            DispatchQueue.main.async {
                self.tableView.scrollsToTop = true
            }
        }
        
        self.appD.restrictRotation = .landscapeRight
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        DispatchQueue.main.async {
            UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
            self.tableView.contentOffset = CGPoint(x:0.0, y:0.0)
            self.navigationController?.setNavigationBarHidden(true, animated: false)
            self.tableView.isScrollEnabled = false
        }
        
      //  self.tableView.reloadData()
     //   self.updatePollViewConstratints(isLandscape: true)
    }

}

extension RaidenSinglepartAudioViewController: NoInternetConnectionViewDelegate{
  func refreshCurrentViewController(sender: UIButton) {
    if Reachability.isConnectedToNetwork() == true {
      if self.noInternetView != nil{
        self.noInternetView.isHidden = true
      }
      self.tableView.isScrollEnabled = true
      self.tableView.isUserInteractionEnabled = true
      //Shimmer View
      shimmer = RaidenSinglePartAudioShimmer(frame: self.view.bounds)
      self.view.addSubview(shimmer)
      self.detailsViewModel.loadAllContentDetails(permalink: self.permalink)
    }
  }
  func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
    self.isInternetAvailable = isInternetAvailable
  }
}

// MARK: - Handle Header Cell Height Dynamically
extension RaidenSinglepartAudioViewController: PhoenixHeaderCellDelegate {
  func updateTableView(noImage: Bool) {

  }
  func updateTableView() {
    self.headerHeight = UITableView.automaticDimension
    self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
  }
}

extension RaidenSinglepartAudioViewController:UITableViewDelegate, UITableViewDataSource{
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

    if section == 2 {
      headerButton.isHidden = true
      headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CAST)
    } else if section == 3 && relatedcontent_array_Vod.count > 0{
      headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
      if relatedcontent_total_count > relatedcontent_array_Vod.count {
        headerButton.isHidden = false
      } else {
        headerButton.isHidden = true
      }
    } else if section == 4 && self.self.detailsViewModel.addOnArray.count > 0{
        headerButton.isHidden = true
        headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADDONS)
    }
    headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
    return headerView
  }
  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
      if (section == 2 && self.castdetails.count > 0) || (section == 3 && relatedcontent_array_Vod.count > 0) || (section == 4 && self.self.detailsViewModel.addOnArray.count > 0){
      return 44.0
    }
    return CGFloat.leastNormalMagnitude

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
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5.5 : 3.5
        let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((16 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
        return (cellWidth * 1.25) + 25
      }
    }else if indexPath.section == 3 {
      if self.relatedcontent_array_Vod.count == 0{
        return 0
      } else {
        if self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
          let cellSize = CellSize.shared.getLandscapeCellSize()
          let height : CGFloat = cellSize.height
          return height + 15
        } else {
          if let cellSize = CellSize.shared.cellSizeRelatedContent{
            let height = cellSize.height
            return height + 15
          } else{
            let cellSize = MuviTemplate.shared.activeTemplate == .Raiden
              ? CellSize.shared.getLandscapeCellSize()
              : CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:  self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
            let height = cellSize.height
            return height + 15
          }
        }
      }
    }else if indexPath.section == 4{
          if self.self.detailsViewModel.addOnArray.count == 0{
              return 0
          } else {
              let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
              let addonCellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
              return addonCellWidth
          }
      }
    return .zero
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell: UITableViewCell = UITableViewCell()
    if indexPath.section == 0{
      if indexPath.row == 0 {
        return self.configHeaderCell(tableView, cellForRowAt: indexPath)
      } else if indexPath.row == 1{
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
          //MARK: Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          if self.appD.airplayConnected == true {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          if self.hasResumed {
              self.hasResumed = false
          }
          let indexPaths = [IndexPath(row: 0, section: 0), IndexPath(row: 1, section: 0)]
          self.tableView.reloadRows(at: indexPaths, with: .automatic)
          if indexPath.section == 1 {
              self.appD.playingPlaylistId = ""
              self.playChildAudio()
          }
      }
  }

  
  func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAudioHeaderTableViewCell{
    let cell: PhoenixAudioHeaderTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, for: indexPath) as! PhoenixAudioHeaderTableViewCell
    cell.btnPlayNow.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.8))
    cell.btnPlayNow.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
    cell.btnPlayNow.addTarget(self, action: #selector(self.playAudio(_:)), for: .touchUpInside)
    if hasResumed && !self.recentlyWatchedContent{
      cell.btnPlayNow.isHidden = true
    } else {
      cell.btnPlayNow.isHidden = !showPlayButton
    }
    cell.btnSeasonName.isHidden = true
    cell.selectionStyle = .none
    self.embedMuviPlayer(cell)
    self.tableView.alwaysBounceVertical = false
    if  self.dataAarray != nil {
      if dataAarray.count > 0 {
        if self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl != nil {
          self.poster = self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl
          cell.setCustomImage(posterUrl:  self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl ?? "")
        } else {
          cell.btnPlayNow.isHidden = !showPlayButton
        }
        
        cell.btnSeasonName.isHidden = true
        cell.selectionStyle = .none
        self.embedMuviPlayer(cell)
        self.tableView.alwaysBounceVertical = false
            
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
        
        //Polls
        cell.configure(showPolls: self.isPollShowing)
        cell.pollButton.addTarget(self, action: #selector(self.pollsButtonAction(_:)), for: .touchUpInside)
        
        return cell
      }

  /// Updates playback-only header controls without recreating the artwork cell.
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


  func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenDetailsPageInfoTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, for: indexPath) as! RaidenDetailsPageInfoTableViewCell
    if self.dataAarray.count > 0 {
      self.videoDurations = self.dataAarray[0].audioDetails?.duration ?? ""
      cell.contentDuration.isHidden = true
      //cell.contentDuration.text = ContentSupport.shared.convertTimeDuration(self.videoDurations)
        cell.contentName.text = self.dataAarray[0].contentName ?? ""
        self.story = (self.dataAarray[0].contentDesc! as NSString).replacingOccurrences(of: "<br>", with: "")
        cell.contentDesc.text = self.story ?? ""
        if cell.contentDesc.text == "" {
            cell.contentDescView.isHidden = true
            cell.contentDescBottomConstraint.constant = 0.0
        } else {
             cell.contentDescView.isHidden = false
              cell.contentDescBottomConstraint.constant = 25.0
        }
      if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
          if self.isContentFavourite == 1 {
              if appD.targetName == Target.ThanthiOne {
                  cell.favBtn.setImage(UIImage(named: "minus"), for: .normal)
              } else {
                  cell.favBtn.setImage(UIImage(named: "favouriteFillIcon"), for: .normal)
              }
              cell.favBtn.tintColor = UIColor.buttonColor()
          } else {
              if appD.targetName == Target.ThanthiOne {
                  cell.favBtn.setImage(UIImage(named: "plus"), for: .normal)
              } else {
                  cell.favBtn.setImage(UIImage(named: "IconHeart"), for: .normal)
              }
              cell.favBtn.tintColor = UIColor.textColor()
          }
      } else {
          if appD.targetName == Target.ThanthiOne {
              cell.favBtn.setImage(UIImage(named: "plus"), for: .normal)
          } else {
              cell.favBtn.setImage(UIImage(named: "IconHeart"), for: .normal)
          }
          cell.favBtn.tintColor = UIColor.textColor()
      }
      cell.favBtn.addTarget(self, action: #selector(self.favouriteAction), for: .touchUpInside)
      cell.plusBtn.isHidden = true
      
      // Share
      cell.shareBtn.isHidden = false
      cell.shareBtn.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
        
      cell.watchTrailerBtn.isHidden = true
      cell.watchTrailerView.isHidden = true

      //Download
      cell.downloadBtn.tag = indexPath.row
      cell.downloadBtn.isHidden = true
    }
      if self.dataAarray.first?.maturityRating ?? 0 != 0 && appD.isMaturityRatingEnabled {
        //  cell.maturityRatingView.isHidden = false
          cell.maturityRatingBTN.isHidden = false
          cell.maturityRatingBTN.setTitle("\(String(self.dataAarray.first?.maturityRating ?? 0))+", for: .normal)
      }
      else{
          cell.maturityRatingBTN.isHidden = true
       //   cell.maturityRatingView.isHidden = true
      }
    self.self.detailsViewModel.downloadButton = cell.downloadBtn
    if cell.favBtn.isHidden, cell.plusBtn.isHidden, cell.shareBtn.isHidden, cell.downloadBtn.isHidden , cell.watchTrailerBtn.isHidden, cell.maturityRatingBTN.isHidden{
        cell.mainButtonStackView.isHidden = true
    }
      
      cell.stackStartOver.isHidden = false
      if hasResumed && !self.recentlyWatchedContent{
          cell.stackStartOver.isHidden = false
      } else {
          cell.stackStartOver.isHidden = true
      }
      cell.btnResume.addTarget(self, action: #selector (self.resumeCallBack), for: .touchUpInside)
      cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack), for: .touchUpInside)
      
      // For audio live only share option should display
      if let firstItem = self.dataAarray.first, firstItem.audioDetails?.isFeed == true {
          cell.downloadBtn.isHidden = true
          cell.stackStartOver.isHidden = true
      }
      
    return cell
  }

  func configSongCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsAudioTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, for: indexPath) as! PhoenixSeasonDetailsAudioTableViewCell
    if self.dataAarray.count > 0 {
      cell.childContentDetails = self.dataAarray[0]
      cell.audioPosterLeadingConstraint.constant = 8
      cell.setNeedsLayout()
      //MARK: - To Do Equalizer
      if let currentAudioId = self.appD.currentAudioPlayingId {
        if !self.appD.isAudioAddonPlaying && currentAudioId == self.permalink && self.appD.playingPlaylistId == ""{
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
    }
    cell.btnDownload.tag = indexPath.row
    cell.btnExpand.isHidden = true
      if (self.dataAarray[0].offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled {
          cell.btnDownload.isHidden = false
          setupDownloadButton(btnDownload: cell.btnDownload, lblDownload: UILabel())
        if self.self.detailsViewModel.downloadButton != nil {
            self.self.detailsViewModel.downloadButton.delegate = self
        }
        self.self.detailsViewModel.downloadButton = cell.btnDownload
      } 
      else {
        /*
        if UserDefaults.standard.string(forKey: "require_registration") == "1" {
          cell.btnDownload.tag = indexPath.row
          cell.btnDownload.movieStreamUniqueId = self.dataAarray[0].contentUuid
          if self.self.detailsViewModel.downloadButton != nil {
              self.self.detailsViewModel.downloadButton.delegate = self
          }
          self.self.detailsViewModel.downloadButton = cell.btnDownload
          setupDownloadButton(btnDownload: cell.btnDownload, lblDownload: UILabel())
          */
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
        vc.isLive = (firstContent.audioDetails?.isFeed as? Bool == true) ? 1 : 0
        vc.delegate = self
        vc.isComingFromDetailsPage = true
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }

  func configCeditCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenTheCastViewTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL, for: indexPath) as! RaidenTheCastViewTableViewCell
    if self.dataAarray.count > 0, let castDetails = dataAarray[0].castDetails {
      cell.castDetails = castDetails
    }
    cell.castDelegate = self
    return cell
  }

  func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenRelatedContentTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, for: indexPath) as! RaidenRelatedContentTableViewCell
    cell.relatedContentDelegate = self
    cell.relatedContentList = self.relatedcontent_array_Vod
    return cell
  }
    
  func configAddOnContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenAddOnTableViewCell{
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL, for: indexPath) as! RaidenAddOnTableViewCell
    cell.addOnContentDelegate = self
    cell.addOnList = self.self.detailsViewModel.addOnArray
    return cell
  }

  //MARK: - Favourite Action
  @objc func favouriteAction() {
    if self.dataAarray.count > 0 {
      if self.isContentFavourite == 1 {
        self.self.detailsViewModel.favouriteAction(favKey: "0")
        self.isContentFavourite = 0
      } else {
        self.self.detailsViewModel.favouriteAction(favKey: "1")
        self.isContentFavourite = 1
      }
    }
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
        let cuurentParentUuid:String = self.dataAarray[0].contentParentUuid ?? ""
        let offlineVideoContent = VideoDetailsEntity.fetchData(userId: currentUserId).first(where: {$0.movieStreamUniqueId == self.dataAarray[0].contentUuid && $0.parentUuid == cuurentParentUuid})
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
                
                
//                if let audioData = CoreDataHelper.fetchModelsForUniqueId(with: offlineVideoContent?.movieStreamUniqueId ?? "") {
//                    if audioData.downloadStatus == DownloadStatus.downloaded{
//                        btnDownload.status = .downloaded
//                        lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
//                    }else{
//                        btnDownload.status = .intermediate
//                        lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
//                    }
//                } else {
//                    btnDownload.status = .intermediate
//                    lblDownload.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
//                }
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
}

extension RaidenSinglepartAudioViewController:RelatedContentDelegate{

  func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
      if self.appD.airplayConnected == true {
          UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
    self.self.detailsViewModel.playEndLevelChild(content: content, isChildClicked: true)
  }

  func gotoDetailsPage(destination: UIViewController) {
    if self.appD.topViewController() != destination{
      destination.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(destination, animated: true)
    }
  }
}


extension RaidenSinglepartAudioViewController : CastDetailsDelegate {
  func goToCastVC(castDetail: Muvi6APISDK.CastDetails) {
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: nil)
    let viewController : RaidenCastDetailsViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_CASTDETAILS_VC) as! RaidenCastDetailsViewController
    viewController.castDetails = castDetail
    viewController.castUuid = castDetail.castUuid
    viewController.modalPresentationStyle = .fullScreen
    viewController.hidesBottomBarWhenPushed = true
    self.navigationController?.pushViewController(viewController, animated: true)
  }
}


extension RaidenSinglepartAudioViewController : PhoenixAudioPlayerDelegate {
  func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
      if self.appD.isAudioPlaying{
          self.appD.currentAudioPlayingId = audioUuid
          self.currentAudioPlayingUuid = audioUuid
          let indexPath = IndexPath(item: 0, section: 1)
          self.tableView.reloadRows(at: [indexPath], with: .none)
      }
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
    
    func audioPlaybackEnd(status: Bool) {
        if status == true {
            self.hidePollView()
            
            DispatchQueue.main.async {
                self.refreshVisibleAudioHeader()
            }
        }
    }
    
    public func showHidePollButton() {
        let isLoggedIn = UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        let isPollEnabled = UserDefaults.standard.string(forKey: UDKey.IS_POLL_ENABLED) == "1"
        let hasPollData = self.pollsViewModel.newPollData.count > 0
        self.isPollShowing = (isLoggedIn && isPollEnabled && hasPollData)
    }

  func isAudioPlaying(status: Bool) {
    if status == true {
      self.isAudioPlaying = true
      self.appD.isAudioPlaying = true

    } else {
      self.appD.isAudioPlaying = false
      self.isAudioPlaying = false
    }
    let indexPath = IndexPath(item: 0, section: 1)
    self.tableView.reloadRows(at: [indexPath], with: .none)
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
            
            
            
            DispatchQueue.main.async {
                let indexPaths = [IndexPath(item: 0, section: 0), IndexPath(item: 0, section: 1)]
                self.tableView.reloadRows(at: indexPaths, with: .none)
            }
        }
    }
}


//MARK:  - Download Feature Started
extension RaidenSinglepartAudioViewController {
    @objc func downloadContentVideo()  {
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
        self.self.detailsViewModel.contentName = self.name
        self.self.detailsViewModel.audioContentDetails = self.dataAarray[0]
        self.self.detailsViewModel.isDownloadClicked = true
        self.appD.selectedContentUUID = self.dataAarray[0].contentUuid ?? ""
//        let con = self.dataAarray[0].freecontent
//        self.appD.isContentFree = con ?? 0
//        let pv = self.dataAarray[0].isPPV
//        let av = self.dataAarray[0].isADV
        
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
        
//        let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})
//
//        if let downloadInex = currentDownloadIndex{
//            let currentDownloadData = CurrentDownloadEntity.fetchData()[downloadInex]
//            self.self.detailsViewModel.cancelDownloadAction(data: currentDownloadData)
//        }
//        else{
//            self.self.detailsViewModel.isPPVSuncsFunc(true)
//            ProgressIndicator.shared.show()
//            return
//        }
    }
}

extension RaidenSinglepartAudioViewController : PlayerDelegate {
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
            
      self.fullScreenClosedSetup()
      if addOnTapped{
          if self.appD.isExpPictureInPicture{
              updatePIPData()
          }
          else{
              self.stopVideoPlayer()
          }
          self.isPlaying = false
      }
      self.tableView.reloadData()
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

extension RaidenSinglepartAudioViewController : VideoResolutionViewControllerDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        if (resolution != nil && videoData != nil){
            self.self.detailsViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
        }

    }
}


// MARK:  - MuviDownloadButton Delegates, MuviDownloadManagerDelegate
extension RaidenSinglepartAudioViewController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        DispatchQueue.main.async {
            if self.dataAarray.count > 0{
                let currentParentUuid: String = self.dataAarray[0].contentParentUuid ?? ""
                if self.dataAarray[0].contentUuid == content.contentDetails?.movieStreamUniqueId && currentParentUuid == content.contentDetails?.contentParentUuid {
                    self.self.detailsViewModel.downloadButton.progressColor = .clear
                    if progress == 1.0{
                        self.self.detailsViewModel.downloadButton.status = .downloaded
                        self.self.detailsViewModel.downloadButton.statusLabel?.text = "Downloaded"
                        self.tableView.reloadData()
                    }else{
                        self.self.detailsViewModel.downloadButton.status = .downloading
                        self.self.detailsViewModel.downloadButton.statusLabel?.text = "Downloading"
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
            guard let cell = self.tableView.cellForRow(at: indexPath) as? RaidenDetailsPageInfoTableViewCell else{return}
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




extension RaidenSinglepartAudioViewController : AudioMenuListActionDelegate, AudioMenuSelectionAction {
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
        } else if menuType == 3 && self.appD.targetName == Target.Chilling{
            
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
            let indexPath = IndexPath(item: 0, section: 1)
            self.tableView.reloadRows(at: [indexPath], with: .none)
            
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
extension RaidenSinglepartAudioViewController {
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

extension RaidenSinglepartAudioViewController:RaidenAddOnContentDelegate{
    func contentClicked(addOnDetails: AddOnList?){        
        self.addOnTapped = true
        self.self.detailsViewModel.addOnTapped = true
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
        if !(self.appD.pictureInPictureController?.delegate is RaidenPlayerViewController){
            if self.appD.isExpPictureInPicture {
                playerViewController.setupPictureInPicture()
            } else {
                if self.appD.pictureInPictureController != nil {
                    self.appD.pictureInPictureController = nil
                }
            }
        }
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
        
        self.fullScreenStartSetup()
        self.playerViewController.initialPlayerSetup()
    }
    
    func openAudioPlayer(addOnDetails:AddOnList?){
        self.appD.isAudioAddonPlaying = true
        self.appD.currentQueue.removeAll()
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

        viewcontroller.isPlaylist = 0
        viewcontroller.rootParentUuid = ""

        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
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
        if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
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

extension RaidenSinglepartAudioViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
        return filePath! as QLPreviewItem
    }
}


extension RaidenSinglepartAudioViewController {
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


extension RaidenSinglepartAudioViewController : PollViewDelegate {
   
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
            self.refreshVisibleAudioHeader()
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
