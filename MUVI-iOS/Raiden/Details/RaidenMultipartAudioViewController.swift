//
//  RaidenMultipartAudioViewController.swift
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


class RaidenMultipartAudioViewController: UIViewController {
  //MARK: - IBOutlets and Variables
  @IBOutlet weak var multipartTableView: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?

  //Season List View
  @IBOutlet var seasonListView: UIView!
  @IBOutlet weak var seasonListCollectionView: UICollectionView!
  @IBOutlet weak var viewMoreButton: UIButton!

  //VARIABLES
  var statusBarStyle: UIStatusBarStyle = .lightContent
  var headerHeight = CGFloat(0.0)
  var currentConnectivityType : ConnectivityType?
  var downloadButton: MuviDownloadButton!
  var shimmer: RaidenMultipartAudioShimer!
  var levelConfigHeading: LevelConfigData?
  var alertUtility = AlertUtility()
  let apiQueue = OperationQueue()
  var permalink: String?
  var structureUuid: String?
  var contentDesc = ""
  var contentName = ""
  var maturityRating = ""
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

  var isPlayList : Bool = false
  var fromContentPartner : Bool = false

  //Video Details Variables
  var playerViewController = RaidenPlayerViewController.shared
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
  var mainParentUuid = ""
  var filePath:URL?
  var addOnTapped = false
  var addOnList : AddOnList?
    
  var hasResumed: Bool = false
  var showPlayButton: Bool = false
  var isResumedFetch: Bool = false
  var selecetdChildData: ContentList?
  var isPlayAllChild: Bool = false
    
    //Polls Data
    let pollsViewModel = PollsViewModel.shared
    private var pollInnerView: PollView!
    let landScapeScreenBounds = UIScreen.main.bounds
    let potratitScreenBounds = UIScreen.main.bounds
    var potratitPollScreenHeight: CGFloat = 0.0
    var landScapePollScreenWidth: CGFloat = 0.0
    var isPollShowing: Bool = false
    var isPollViewShowing: Bool = false
    
  let multipartViewModel = MultipartViewModel()
  //Button Sheet
  var isButtonSheetShowing: Bool = false
  var seasonDataArray: [ContentList] = []
  var seasonHeaderName : String = ""
  var seasonButtonTitle : String = ""
  var episodeName: String = ""
  var currentSelectedSeason = 0
  var selectedTrack = 0
  var allowedLevel = 0
  var isLoadedFirst = false
  var currentAudioPlayingUuid : String? {
    didSet {
      self.multipartTableView.reloadData()
    }
  }
  var isAudioPlaying : Bool? {
    didSet {
      self.multipartTableView.reloadData()
    }
  }

  var contentParentUuid = "" {
    didSet{
      isParent = (contentParentUuid != "")
    }
  }
  var rootParentUuid = ""{
    didSet{
      isRootParent = (rootParentUuid != "")
    }
  }

  var ParentContentList: ParentContentList?{
    didSet {
      self.multipartTableView.reloadData()
    }
  }
  var episodeContentList : ParentContentList?{
    didSet {
      if seasonDataArray.count > 0{
        let seasonData = seasonDataArray.filter({
          if $0.contentUuid == self.multipartViewModel.selectedSeasonUUID {
            self.currentSelectedSeason = seasonDataArray.firstIndex(where: {$0.contentUuid == self.multipartViewModel.selectedSeasonUUID}) ?? 0
            return true
          }
          return false
        })
        self.seasonButtonTitle = ((seasonData.count > 0) ? seasonData[0].contentName : seasonDataArray[0].contentName) ?? ""
        self.multipartViewModel.seasonNumber = ((seasonData.count > 0) ? seasonData[0].contentUuid : seasonDataArray[0].contentUuid) ?? ""
        self.multipartViewModel.seasonName = ((seasonData.count > 0) ? seasonData[0].contentName : seasonDataArray[0].contentName) ?? ""
        self.multipartViewModel.seasonPoster = (seasonData.count > 0) ? seasonData[0].posters?.mobileApps?[0].fileUrl ?? "" : seasonDataArray[0].posters?.mobileApps?[0].fileUrl ?? ""
        self.seasonListCollectionView.reloadData()
      }
    }
  }

  var afterloginDownloadButtonClicked = false
  var movie_stream_uniq_id:String!
  var isSeason = false

  //Favourite Content
  var isFavouriteContent : Int = 0
  var isAChildContent : Bool = false
  var selectedChildData : ContentList?
  var selectedSeasonIndex : Int = 0
  var totalEpisodeCount = 0
    
  var isFullScreen:Bool = false
  var isPlaying = false
  var bulkdownload = BulkDownload()
   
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
    self.setUpCallBack()
    self.initialSetup()
    self.getContentDetails()
    self.setUpNavigationBarMenu()
    self.setUpTableView()
    self.changeStatusBarStyle()
    self.setupChildContent()
    self.isResumedFetch = false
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
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(true)

    Audio.shared.miniPlayerIsLoading = false
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
      
    self.appD.allowRotate = false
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
      if self.appD.comingFromMultiAODAddon && playerViewController.isComingFromPIP{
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
      
      //Check Polls
      if let currentAudioId = self.appD.currentAudioPlayingId {
          let isCurrentAudioInList = self.episodeContentList?.childContent?.contains(where: { $0.contentUuid == currentAudioId }) ?? false
          if isCurrentAudioInList {
              self.fetchCategorySubPolls(contentData: self.pollsViewModel.currentContentList)
          }  else {
              self.isPollShowing = false
          }
      }  else {
          self.isPollShowing = false
      }
      
    if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
      tabBarController.updateAudioStricyPlayerPortion(viewController: self)
    }
  }
    
    
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    self.isDownloadClicked = false
    self.hidePollView()
  }

  //MARK: - Initial Setup for the VC
  private func initialSetup(){
  //  self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    self.playerViewController.playerDelagte = self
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
    UserDefaults.standard.set(true, forKey: "isSerialNumber")
    if Storage.fileExists("episodeDetails\(permalink ?? "")\(self.series_number ?? "")\(String(self.offset) )\(self.langChoose ?? "").json", in: .caches) {
      self.offset = UserDefaults.standard.integer(forKey: "episodeDetails\(permalink ?? "")\(self.appD.lang )")
    }
    //Shimmer
    shimmer = RaidenMultipartAudioShimer(frame: self.view.bounds)
    self.view.addSubview(shimmer)

    if let audioId = self.appD.currentAudioPlayingId {
      self.currentAudioPlayingUuid = audioId
    }
    self.isAudioPlaying = self.appD.isAudioPlaying
    self.multipartViewModel.contentType = 2
    let viewcontroller = PhoenixAudioMiniViewController.shared
    viewcontroller.phoenixAudioPlayerDelegate = self

    let miniVc = PhoenixAudioMiniViewController.sharedVc
    miniVc.phoenixAudioPlayerDelegate = self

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
          selector: #selector(handleAudioPlaybackEnd(_:)),
          name: .audioPlaybackEnd,
          object: nil
      )
      
      NotificationCenter.default.addObserver(
          self,
          selector: #selector(handleAdHideNotification(_:)),
          name: .audioAdDidHidePoll,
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
    

  //MARK: - Table View Setup
  func setUpTableView(){
    self.setBackgroundColor()
    self.multipartTableView.delegate = self
    self.multipartTableView.dataSource = self
    self.multipartTableView.tableFooterView = UIView()
    self.multipartTableView.separatorStyle = .none
    self.multipartTableView.backgroundColor = UIColor.clear
    if #available(iOS 15.0, *) {
      multipartTableView.sectionHeaderTopPadding = 0
    }

    //Table header Cell // Player Cell
    self.multipartTableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL)

    // Content Info Table View Cell
    self.multipartTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL)

    //Season Details Table View Cell
    self.multipartTableView.register(UINib(nibName: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL)



    //The Cast Table View Call
    self.multipartTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL)

    //Related Table View Cell
    self.multipartTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL)

      //Add On Table View Cell
      self.multipartTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL)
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
      
      ProgressIndicator.shared.hide()
      AudioPlayerManager.shared.pausePlayerInBackgrd = true
      self.navigationController?.popViewController(animated: true)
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
      } catch let myJSONError {
        print(myJSONError)
      }
    }
  }


    //MARK: - Get Content details
    func getContentDetails(){
        self.allowedLevel = self.getContentLevel(structureUuid: self.structureUuid ?? "")
        self.multipartViewModel.allowedLevel = self.allowedLevel
        self.multipartViewModel.rootParentUuid = self.rootParentUuid
        self.multipartViewModel.contentParentUuid = self.contentParentUuid
        self.isPlayAllChild = false
        self.getResumeStatus(permalink: self.rootParentUuid)
        if self.allowedLevel == 2 {
            if isParent{
                //MARK: End lavel child
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.contentParentUuid
                self.multipartViewModel.selectedSeasonUUID = self.contentParentUuid
                self.multipartViewModel.getChildContent(permalink: self.contentParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }else{
                //MARK: Root Parent
                self.multipartViewModel.parentUuid = self.mainParentUuid != "" ? self.mainParentUuid : self.permalink ?? ""
                self.multipartViewModel.selectedSeasonUUID = self.permalink ?? ""
                self.multipartViewModel.seasonNumber = self.permalink ?? ""
                self.multipartViewModel.selectedSeasonUUID = self.permalink ?? ""
                self.multipartViewModel.getChildContent(permalink: self.permalink ?? "")
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }
        }else{
            if rootParentUuid == permalink {
                //MARK: Root Parent
                self.multipartViewModel.isRootParent = true
                self.multipartViewModel.parentUuid = self.permalink ?? ""
                self.multipartViewModel.getChildContent(permalink: self.permalink ?? "")
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            } else if contentParentUuid == rootParentUuid {
                //MARK: Parent
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.permalink ?? ""
                self.multipartViewModel.selectedSeasonUUID = self.permalink ?? ""
                self.multipartViewModel.getChildContent(permalink: self.contentParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.rootParentUuid)
                self.multipartViewModel.getRelatedContent(contentUuid: self.rootParentUuid)
                self.permalink = self.rootParentUuid
            } else{
                //MARK: End lavel child
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = contentParentUuid
                self.multipartViewModel.selectedSeasonUUID = contentParentUuid
                self.multipartViewModel.getChildContent(permalink: self.rootParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }
        }
    }

  //MARK: - Setup Child Content For My Favourite
  func setupChildContent(){
    self.allowedLevel = self.getContentLevel(structureUuid: self.structureUuid ?? "")
    self.multipartViewModel.allowedLevel = self.allowedLevel
    self.isPlayAllChild = false
    if self.allowedLevel == 2 {
      if (self.contentParentUuid == self.rootParentUuid) && (self.permalink != self.contentParentUuid && self.permalink != self.rootParentUuid){
        self.isAChildContent = true
      } else {
        self.isAChildContent = false
      }
    } else {
      if (self.contentParentUuid != self.rootParentUuid) && (self.permalink != self.contentParentUuid && self.permalink != self.rootParentUuid) {
        self.isAChildContent = true
      } else {
        self.isAChildContent = false
      }
    }
  }
    
    //MARK: - Get Resume Status
    func getResumeStatus(permalink: String){
        self.multipartViewModel.getPlayerResumeStatus("", permalink, 1, 0) { success, message in
            if success {
                let haseResume = (self.multipartViewModel.resumeData?.isResume == 1)
                self.hasResumed = haseResume
                self.showPlayButton = !haseResume
                self.isResumedFetch = true
                print("Resume API Called Here ::::::: ")
                DispatchQueue.main.async {
                    self.multipartTableView.reloadData()
                }
            }
        }
    }

  //MARK: - Setup Call Backs
  private func setUpCallBack(){

    //AppD
    self.appD.reloadTableView = { success in
      if success {
        self.multipartTableView.reloadData()
      }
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
            })
        }
    }

    //SHOW NO DATA ALERT
    multipartViewModel.showNoDataAlert = { success, message in
      if success {
          self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA), isPushed: true)
      }
    }

    //MARK: - Reload Table View
    multipartViewModel.reloadTableView = { success in
      DispatchQueue.main.async {
        self.multipartTableView.reloadData()
      }
    }

    //SHOW INVALID ALERT
    multipartViewModel.showInvalidContentAlert = { success in
      if success {
        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
      }
    }
      
      //MARK: - Set Addon Data
      multipartViewModel.setAddOnContentData = {success in
          self.multipartTableView.reloadSections(IndexSet(integer: 4), with: .none)
      }
      
    //PLAY ADD ON CONTENT
    multipartViewModel.playAddOnContent = { result in
          if self.addOnList?.mediaType == 1{
            self.openVideoPlayer(addOnDetails:self.addOnList)
          }else if self.addOnList?.mediaType == 2{
              self.openAudioPlayer(addOnDetails: self.addOnList)
          }else if self.addOnList?.mediaType == 3{
              self.openDocument(addOnDetails: self.addOnList)
          }
    }
      
    //SET EPISODE CONTENT RESPONSE
    multipartViewModel.setEpisodeContentResponse = { data,totalEpisodes,page,isFromCache,fromBulkDownload in
        //MARK: Bulk Download - Fetch child contents for downloading
//        if fromBulkDownload {
//            self.totalEpisodeCount = totalEpisodes
//            self.setBulkEpisode(aodchilds: data)
//            return
//        }
        
        self.totalEpisodeCount = totalEpisodes
        
        if page == 1 {
            self.episodeContentList = data
        } else if let episodes = data.childContent {
            self.episodeContentList?.childContent?.append(contentsOf: episodes)
        }
        
        let currentSeasonUuid = [
            self.multipartViewModel.selectedSeasonUUID,
            self.contentParentUuid,
            data.contentUuid ?? "",
            data.childContent?.first?.contentParentUuid ?? "",
            self.multipartViewModel.parentUuid
        ].first(where: { candidate in
            !candidate.isEmpty && self.seasonDataArray.contains(where: { $0.contentUuid == candidate })
        })

        if let currentSeasonUuid = currentSeasonUuid,
           let currentSeasonIndex = self.seasonDataArray.firstIndex(where: {
               $0.contentUuid == currentSeasonUuid
           }) {
            let currentSeasonName = self.seasonDataArray[currentSeasonIndex].contentName ?? ""
            self.currentSelectedSeason = currentSeasonIndex
            self.seasonHeaderName = currentSeasonName
            self.seasonButtonTitle = currentSeasonName
            self.multipartViewModel.selectedSeasonUUID = currentSeasonUuid
            self.multipartViewModel.seasonName = currentSeasonName
        }

        // First Content
        if let audioContentData = self.episodeContentList?.childContent, !audioContentData.isEmpty {
            if let firstContent = audioContentData.first,
               let fileUrl = firstContent.audioDetails?.fileUrl,
               !fileUrl.isEmpty {
                print("Child Content Data::::: \(firstContent) and Total Episodes :::: \(audioContentData.count)")
                self.selecetdChildData = firstContent
                self.selectedTrack = 0
                self.isPlayAllChild = true
                self.showPlayButton = !self.hasResumed
            } else {
                self.showPlayButton = false
            }
        }
        print("Content API Called Here ::::::: ")
        if let currentCount = self.episodeContentList?.childContent?.count, currentCount < totalEpisodes, !isFromCache {
            self.multipartViewModel.getLavel1Data(parentUuid: self.episodeContentList?.childContent?.first?.contentParentUuid ?? "", page: page + 1, perPage: 50)
            return
        }
        
        // Store all audio-containing child content
        self.multipartViewModel.allTypesAudioChildList = self.episodeContentList?.childContent ?? []
        
        if self.isLoadedFirst, let episodeData = self.episodeContentList?.childContent {
            if self.rootParentUuid != self.permalink, let matchedEpisode = episodeData.first(where: { $0.contentUuid == self.permalink }) {
                self.setEpisodeData(episodeData: matchedEpisode)
            }
        }
        self.multipartTableView.reloadData()
        ProgressIndicator.shared.hide()
    }

    //SET CHILD CONTENT RESPONSE
    multipartViewModel.setChildContentResponse = { data in
      self.ParentContentList = data
      self.contentName = self.ParentContentList?.contentName ?? ""
      self.contentDesc = self.ParentContentList?.contentDesc ?? ""
    if self.ParentContentList?.maturityRating ?? 0 != 0
     {
         self.maturityRating =  "\(String(self.ParentContentList?.maturityRating ?? 0))+"
     }
      //For Fav or Not
      if let isFav = self.ParentContentList?.isFavourite {
        self.isFavouriteContent = isFav
      }
      self.poster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
      if let dataArray = self.ParentContentList?.childContent,dataArray.count > 0 {
        self.seasonDataArray.removeAll()
        self.seasonDataArray.append(contentsOf: dataArray)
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
        let playerViewController = MuviPlayerViewController.shared
        playerViewController.muviPlayerData = data
        playerViewController.code = code
        playerViewController.modalPresentationStyle = .fullScreen
        self.present(playerViewController, animated: true, completion: nil)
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
        ProgressIndicator.shared.hide()
      if success {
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
      self.present(alert, animated: true, completion: nil)
    }

    //Show Audio Mini View
    multipartViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
        if success {
            ProgressIndicator.shared.hide()
            
            //Push Notification
            self.appD.homeAodData = audiodata ?? nil
            
            let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
            self.appD.isComingFromOffline = false
            self.appD.isAudioAddonPlaying = false
            self.appD.isAudioChannelPlaying = false
            self.currentAudioPlayingUuid = self.appD.currentAudioPlayingId
            viewcontroller.rootParentUuid = self.rootParentUuid
            viewcontroller.seasonUUID = self.multipartViewModel.selectedSeasonUUID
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
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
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

    //Go To Video Resolution Controller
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

    multipartViewModel.updateDownloadButton = { row in
      let currentIndexPath = IndexPath(row: row, section: 1)
      if let currentCell = self.multipartTableView.cellForRow(at: currentIndexPath) as? PhoenixSeasonDetailsAudioTableViewCell{
        currentCell.btnDownload.status = .intermediate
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
      
      multipartViewModel.showToast = { message in
          UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
      }
      
      multipartViewModel.setAllChildResponse = { seasonuuid, childlist, totalchild, page, iscache, frombulkdownload, allowedlevel in
          if frombulkdownload {
              self.setBulkEpisode(seasonuuid: seasonuuid, episodes: childlist)
              return
          }
      }
  }

  //MARK: Set Episode data
  func setEpisodeData(episodeData:ContentList){
    self.contentName = episodeData.contentName ?? ""
    self.contentDesc = episodeData.contentDesc ?? ""
    self.poster = episodeData.posters?.mobileApps?[0].fileUrl ?? ""
    self.episodeName = episodeData.contentName ?? ""
      let seasonData = seasonDataArray.filter({
          if $0.contentUuid == self.contentParentUuid{
              return true
          }
          return false
      })
      self.seasonButtonTitle = ((seasonData.count > 0) ? seasonData[0].contentName : seasonDataArray[0].contentName) ?? ""
    if self.isEpisode{
      self.multipartViewModel.contentUuid = self.permalink ?? ""
      self.multipartViewModel.getVideoDetails(self.permalink ?? "", "")
    }
    self.multipartViewModel.castDetails = episodeData.castDetails ?? [CastDetails]()
  }

  //MARK: - Back functionality
  @objc func dissmiss(_ sender: Any) {
    self.navigationController?.popViewController(animated: true)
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
          
          DispatchQueue.main.async {
              if self.pollInnerView != nil {
                  self.hidePollSheetView()
              } else {
                  if #available(iOS 13.0, *) {
                      if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                         let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }),
                         let pollView = keyWindow.viewWithTag(9999) {
                          pollView.removeFromSuperview()
                      }
                  } else {
                      if let keyWindow = UIApplication.shared.keyWindow,
                         let pollView = keyWindow.viewWithTag(9999) {
                          pollView.removeFromSuperview()
                      }
                  }
              }
          }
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
        
        if let matchedContent = self.episodeContentList?.childContent?.first(where: { $0.contentUuid == audioUuid }) {
            
            //Fetch Polls
            self.fetchCategorySubPolls(contentData: matchedContent)
            
        } else {
            print("No matching content found for UUID: \(audioUuid)")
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
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromMultiDOCAddon = false
        self.appD.comingFromMultiAODAddon = self.addOnTapped ? true : false
        self.appD.comingFromSingleVODAddon = false
        self.appD.comingFromSingleAODAddon = false
        self.appD.comingFromMultiVODAddon = false
        self.appD.comingFromVideoPlaylistDetails = false
        self.appD.comingEndUserFromVideoPlaylist = false
        self.appD.permalink = self.permalink ?? ""
        if self.addOnTapped{
            self.appD.name = self.addOnList?.mediaType != 3 ? self.addOnList?.labelName ?? self.appD.name : self.appD.name
        }else{
            self.appD.name = self.contentName
        }
        self.appD.structureUuid = self.structureUuid ?? ""
        self.appD.contentParentUuid = self.contentParentUuid
        self.appD.rootParentUuid = self.rootParentUuid
        self.appD.path = self.path
        self.appD.parentid = self.mainParentUuid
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
        playerViewController.playerView.controls?.setTitle(value: self.addOnTapped ? self.addOnList?.labelName ?? self.appD.name : self.contentName, isHidde: !isFullScreen)
    }

  //MARK: - configHeaderCell
  func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixAudioHeaderTableViewCell {
    let cell: PhoenixAudioHeaderTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOHEADER_PAGE_CELL, for: indexPath) as! PhoenixAudioHeaderTableViewCell
    //cell.backBtn.addTarget(self, action: #selector(self.dissmiss(_:)), for: .touchUpInside)
    cell.btnPlayNow.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.8))
    cell.btnPlayNow.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
    cell.btnPlayNow.addTarget(self, action: #selector(playButtonAction), for: .touchUpInside)
    cell.btnPlayNow.tag = indexPath.row
    cell.btnSeasonName.isHidden = true
    self.embedMuviPlayer(cell)
    cell.selectionStyle = .none
    if self.showPlayButton {
        if self.episodeContentList?.childContent == nil {
            cell.btnPlayNow.isHidden = true
        } else {
              cell.btnPlayNow.isHidden = false
        }
    } else {
        cell.btnPlayNow.isHidden = true
    }
    cell.seasonName = self.seasonHeaderName
    cell.episodeName = self.episodeName
    cell.setCustomImage(posterUrl: self.poster)
      
    //If Poll Available then Show
    cell.configure(showPolls: self.isPollShowing)
    cell.pollButton.addTarget(self, action: #selector(self.pollsButtonAction(_:)), for: .touchUpInside)
      
    return cell
  }

  //MARK: - Config Details Cell
  func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenDetailsPageInfoTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, for: indexPath) as! RaidenDetailsPageInfoTableViewCell

    //Favourite
    if self.appD.favouriteContentEnabled == true {
      if self.isAChildContent == true  {
        cell.favBtn.isHidden = true
      } else {
        cell.favBtn.isHidden = false
      }
    } else {
      cell.favBtn.isHidden = true
    }
    
    //Hide the Control For Child Content
    if self.isAChildContent == true {
        cell.btnStack.isHidden = true
    } else {
        cell.btnStack.isHidden = false
    }

    if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
      if self.isFavouriteContent == 1 {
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
    self.videoDurations = self.episodeContentList?.audioDetails?.duration
    if UIDevice.current.userInterfaceIdiom == .pad {
        cell.contentName.font = UIFont.lblBold().withSize(20)
    }
      cell.contentName.text = self.contentName
      cell.contentDesc.text = self.contentDesc.htmlToString ?? ""
      if cell.contentDesc.text == "" {
          cell.contentDescView.isHidden = true
          cell.contentDescBottomConstraint.constant = 0.0
      } else {
           cell.contentDescView.isHidden = false
            cell.contentDescBottomConstraint.constant = 25.0
      }
    cell.contentDuration.text = ContentSupport.shared.convertTimeDuration(self.videoDurations)
   
    //Bulk Download
      if !isAChildContent{
          cell.downloadBtn.setup(for: self.episodeContentList?.contentUuid, parentUuid: self.episodeContentList?.contentParentUuid, delegate: self, isChild: false)
          cell.downloadBtn.isHidden = self.appD.isOfflineDownloadEnabled ? false : true
      }
    
    cell.plusBtn.isHidden = true
    //Share
    cell.shareBtn.isHidden = false
    cell.shareBtn.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
    
    //Resume Watch
    cell.stackStartOver.isHidden = false
    if hasResumed {
      cell.stackStartOver.isHidden = false
    } else {
      cell.stackStartOver.isHidden = true
    }
    cell.btnResume.addTarget(self, action: #selector(self.resumeCallBack(_:)), for: .touchUpInside)
    cell.btnStartOver.addTarget(self, action: #selector(self.startOverCallBack(_:)), for: .touchUpInside)
      
    cell.watchTrailerBtn.isHidden = true
    cell.watchTrailerView.isHidden = true
    cell.contentDuration.isHidden = true
      if self.maturityRating != "" && appD.isMaturityRatingEnabled{
         // cell.maturityRatingView.isHidden = false
          cell.maturityRatingBTN.isHidden = false
          cell.maturityRatingBTN.setTitle(self.maturityRating, for: .normal)
      }
      else{
          cell.maturityRatingBTN.isHidden = true
         // cell.maturityRatingView.isHidden = true
      }
    if cell.favBtn.isHidden, cell.plusBtn.isHidden, cell.shareBtn.isHidden, cell.downloadBtn.isHidden , cell.watchTrailerBtn.isHidden, cell.maturityRatingBTN.isHidden {
        cell.mainButtonStackView.isHidden = true
    }
    
    return cell
  }

  //MARK: - Config Credit Cell
  func configCeditCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenTheCastViewTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL, for: indexPath) as! RaidenTheCastViewTableViewCell
    if let castDetails = self.ParentContentList?.castDetails {
      cell.castDetails = castDetails
    }
    cell.castDelegate = self
    return cell
  }

  //MARK: - Config Related Content Table Cell
  func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenRelatedContentTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, for: indexPath) as! RaidenRelatedContentTableViewCell
    cell.relatedContentDelegate = self
    cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
    return cell
  }

    func configAddOnContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenAddOnTableViewCell{
      let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL, for: indexPath) as! RaidenAddOnTableViewCell
      cell.addOnContentDelegate = self
      cell.addOnList = self.multipartViewModel.addOnArray
      return cell
    }
    
  //MARK: - Season Table Cell
  func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsAudioTableViewCell {
      let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, for: indexPath) as! PhoenixSeasonDetailsAudioTableViewCell
     
      guard indexPath.row < self.episodeContentList?.childContent?.count ?? 0 else {
          return cell
      }
      cell.childContentDetails = self.episodeContentList?.childContent?[indexPath.row]
      cell.audioPosterLeadingConstraint.constant = 8
      cell.setNeedsLayout()
    
      //MARK: - To Do Equalizer
      print("Current Playing UUID :::::::: \(self.appD.currentAudioPlayingId) and Contnet UUID :::::: \(self.episodeContentList?.childContent?[indexPath.row].contentUuid) and Multipart View Model Playlist UUID ::::: \(self.multipartViewModel.playlistUuid) and APPD Playlist UUID :::: \(self.appD.playingPlaylistId)")
      
      if !self.appD.isAudioAddonPlaying && self.appD.currentAudioPlayingId == self.episodeContentList?.childContent?[indexPath.row].contentUuid && self.multipartViewModel.playlistUuid == self.appD.playingPlaylistId {
          cell.audioOverlayImage.isHidden = false
          if self.isAudioPlaying == true {
              cell.audioEqualizerImage.isHidden = true
              cell.activityIndicator.startAnimating()
          } 
          else {
            cell.audioEqualizerImage.isHidden = false
            cell.activityIndicator.stopAnimating()
          }
      }
      
      // From content partner
      else if !self.appD.isAudioAddonPlaying && fromContentPartner && currentAudioPlayingUuid == self.episodeContentList?.childContent?[indexPath.row].contentUuid {
          cell.audioOverlayImage.isHidden = false
         
          if self.isAudioPlaying == true {
              cell.audioEqualizerImage.isHidden = true
              cell.activityIndicator.startAnimating()
          }
          else {
            cell.audioEqualizerImage.isHidden = false
            cell.activityIndicator.stopAnimating()
          }
      }
      
      else {
          cell.audioEqualizerImage.isHidden = true
          cell.activityIndicator.stopAnimating()
          cell.audioOverlayImage.isHidden = true
      }

      //Download
      cell.btnDownload.tag = indexPath.row
      cell.btnDownload.movieStreamUniqueId = self.episodeContentList?.childContent?[indexPath.row].contentUuid
      
      if self.multipartViewModel.downloadButton != nil {
          self.multipartViewModel.downloadButton.delegate = self
      }
    
      self.multipartViewModel.downloadButton = cell.btnDownload
      cell.btnDownload.setup(for: self.episodeContentList?.childContent?[indexPath.row].contentUuid, parentUuid: self.episodeContentList?.childContent?[indexPath.row].contentParentUuid, delegate: self, isChild: true)
      cell.btnDownload.delegate = self
     
      if (self.episodeContentList?.childContent?[indexPath.row].offlineDownloadEnabled ?? false == true ) && self.appD.isOfflineDownloadEnabled && self.episodeContentList?.childContent?[indexPath.row].audioDetails?.fileUrl != nil {
          cell.btnDownload.isHidden = false
      }
      else{
          cell.btnDownload.isHidden = true
      }
      
      if self.episodeContentList?.childContent?[indexPath.row].audioDetails?.isFeed == true {
          cell.btnDownload.isHidden = true
      }
      
      cell.btnExpand.isHidden = false
      cell.btnExpand.tag = indexPath.row
      cell.btnExpand.imageView?.tintColor = UIColor.textColor()
      cell.btnExpand.addTarget(self, action: #selector(moveToAudioDetailsPage(sender:)), for: .touchUpInside)
      cell.freeTagWidthConst.constant = 0
      
      return cell
    }
    
    
      @objc func moveToAudioDetailsPage(sender : UIButton) {
          let index = sender.tag
          guard let data = self.episodeContentList?.childContent?[index] else {
              return
          }
          
          let vc = PlayListStoryboardManager.instantiateViewController(.AudioPlayerMenuSheetViewController, from: .Playlist) as! AudioPlayerMenuSheetViewController
          vc.contentList = data
          vc.contentUuid = data.contentUuid ?? ""
          vc.contentName = data.contentName ?? ""
          vc.contentDuration = data.audioDetails?.duration ?? ""
          vc.posterImageUrl = data.posters?.mobileApps?[0].fileUrl ?? ""
          vc.contentType = 2
          vc.isLive = (data.audioDetails?.isFeed as? Bool == true) ? 1 : 0
          vc.delegate = self
          vc.isComingFromDetailsPage = true
          vc.modalPresentationStyle = .overFullScreen
          self.present(vc, animated: true)
      }



  //MARK: - Setup Download Button
//  func setupDownloadButton(btnDownload:MuviDownloadButton){
//      btnDownload.progressColor = .clear
//      btnDownload.outlineColor = .clear
//      btnDownload.progressTextColor = .clear
//      btnDownload.downloadImageColor = UIColor.textColor()
//      btnDownload.progress = 0.0
//      btnDownload.downloadImage = UIImage(named: "download_icon")
//      if #available(iOS 13.0, *) {
//          btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")?.withTintColor(UIColor.textColor(), renderingMode: .alwaysTemplate)
//      } else {
//          btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")
//      }
//      btnDownload.downloadCompleteImage = UIImage(named: "downloaded.png")
//      btnDownload.delegate = self
//      btnDownload.showProgress = true
//      btnDownload.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
//
//      let offlineVideoContent = VideoDetailsEntity.fetchData().first(where: {$0.movieStreamUniqueId == self.episodeContentList?.childContent?[btnDownload.tag].contentUuid})
//      if offlineVideoContent != nil{
//          if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
//              if let audioData = CoreDataHelper.fetchModelsForUniqueId(with: offlineVideoContent?.movieStreamUniqueId ?? "") {
//                  if audioData.downloadStatus == DownloadStatus.downloaded{
//                      btnDownload.status = .downloaded
//                  }else{
//                      btnDownload.status = .intermediate
//                  }
//              } else {
//                  btnDownload.status = .intermediate
//              }
//          }else{
//              btnDownload.status = .downloaded
//          }
//      }else{
//          btnDownload.downloadImageColor = UIColor.textColor()
//          btnDownload.status = .download
//      }
//
//  }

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

  @objc func playButtonAction(sender : UIButton) {
      //MARK: Do not play audio if chromecast already connected
      if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
          UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
      
      if Reachability.isConnectedToNetwork() == true {
          ProgressIndicator.shared.show()
          self.appD.rootParentName = ParentContentList?.contentName ?? ""
          
          if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
              self.appD.pipFromBackground = false
              playerViewController.maximize_Player = false
              self.appD.stopPIP = true
              self.appD.pictureInPictureController.stopPictureInPicture()
          }
          
          //No Audio if the Fisrt Button
          guard let firstContentAudio = self.selecetdChildData?.audioDetails?.fileUrl, isPlayAllChild else {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              if let audioData = self.selecetdChildData {
                  self.isPlayAllChild = false
                  self.setPlayAllMetaData(content: audioData)
              }
              ProgressIndicator.shared.hide()
              return
          }
          
          //When play btn tapped, play first audio having audio url
          let contentWithAudioFile = self.episodeContentList?.childContent?.enumerated().compactMap { (index, element) -> Int? in
              if element.audioDetails?.fileUrl != nil {
                  return index
              }
              
              return nil
          }
          
          self.selectedTrack = contentWithAudioFile?.first ?? 0
          self.childClickAction(indexValue: self.selectedTrack)
          
          if self.episodeContentList?.childContent?[self.selectedTrack].audioDetails == nil {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          } else {
              self.multipartViewModel.callFromVc = 0
              self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: self.selectedTrack, isPlayList: 0)
              self.multipartViewModel.playEndLevelAudioContent(content: self.episodeContentList?.childContent ?? [ContentList](), index: self.selectedTrack)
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
        self.isAudioPlaying = false
        self.appD.isAudioPlaying = false
        self.currentAudioPlayingUuid = ""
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
    
  //MARK: - Go to Login
  func gotoLoginPage(){
    //self.stopCurrentPlayer()
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
    let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
    viewController.mainTabbar = self.tabBarController
    viewController.modalPresentationStyle = .overFullScreen
    self.present(viewController, animated: false, completion: nil)
  }


  //MARK: - Go to Payment VC
  func goToPaymentVc(data: String, bulkdownload: Bool = false){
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
 
  @IBAction func viewMoreButtonAction(_ sender: Any) {
    let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
    let viewController : PhoenixAudioViewAllViewController  = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIOVIEW_ALL_CONTROLLER) as! PhoenixAudioViewAllViewController
    viewController.episodeContentList = self.episodeContentList
    viewController.maturityRating = self.multipartViewModel.maturityRating
    if let data = self.episodeContentList?.childContent {
      viewController.dataAarray.append(contentsOf: data)
    //  viewController.multipartViewModel.allTypesAudioChildList.append(contentsOf: data)
    }
    viewController.audioViewAllDelegate = self
    viewController.currentAudioPlayingUuid = self.currentAudioPlayingUuid ?? ""
    viewController.isLoadedFirstTime = 0
    viewController.isAudioPlaying = self.isAudioPlaying ?? false
    viewController.multipartViewModel.seasonName = self.multipartViewModel.seasonName
    viewController.multipartViewModel.seasonNumber = self.multipartViewModel.seasonNumber
    viewController.multipartViewModel.parentPosterUrls = self.poster
    viewController.parentName = self.multipartViewModel.ParentContentList?.contentName
    viewController.modalPresentationStyle = .fullScreen
    viewController.hidesBottomBarWhenPushed = true
    self.navigationController?.pushViewController(viewController, animated: true)
  }
    
    func fullScreenClosedSetup(){
        self.multipartTableView.contentOffset = CGPoint(x:0.0, y:-20.0)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.multipartTableView.isScrollEnabled = true
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
     //   self.updatePollViewConstratints(isLandscape: false)
    }
    
    func fullScreenStartSetup(){
        if self.ParentContentList != nil{
            DispatchQueue.main.async {
                self.multipartTableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
            }
        }else{
            DispatchQueue.main.async {
                self.multipartTableView.scrollsToTop = true
            }
        }
        
        self.appD.restrictRotation = .landscapeRight
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.playerViewController.updateFastForwardButtonConstraints(isFullView: false)
        DispatchQueue.main.async {
            UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
            self.navigationController?.setNavigationBarHidden(true, animated: false)
            self.multipartTableView.contentOffset = CGPoint(x:0.0, y:0.0)
            self.multipartTableView.isScrollEnabled = false
            self.multipartTableView.reloadData()
        }
    }

}

extension RaidenMultipartAudioViewController : UITableViewDelegate, UITableViewDataSource {
  func numberOfSections(in tableView: UITableView) -> Int {
    return 5
  }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    if section == 0 {
      return 2
    } else if section == 1{
      if self.episodeContentList?.childContent?.count ?? 0 >= 5 {
        return 5
      } else {
        return self.episodeContentList?.childContent?.count ?? 0
      }
    } else {
      return 1
    }
  }

  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
    if section == 1 {
      return setUpSeasonListView()
    } else if section == 2 {
      return setUpSectionHeader(title: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_CAST), isButtonShowing: false)
    } else if section == 3 {
      return setUpSectionHeader(title: LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS), isButtonShowing: true)
    }else if section == 4 && self.multipartViewModel.addOnArray.count > 0{
        return setUpSectionHeader(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ADDONS), isButtonShowing: false)
    }
    return UIView()
  }

  //MARK: Button Action
  @objc func secHeaderButtonTapped(sender: UIButton) {
      DispatchQueue.main.async {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_HOME, bundle: nil)
        let contentListingVC = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIEWALL_VC) as! RaidenViewAllViewController
          contentListingVC.permalink = self.multipartViewModel.relatedContentSourceUuid.isEmpty
              ? sender.accessibilityLabel
              : self.multipartViewModel.relatedContentSourceUuid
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
    headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 6, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
    headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 6, leftConstant: 8, bottomConstant: 6, rightConstant: 0, widthConstant: 0, heightConstant: 0)
    headerLabel.textColor = UIColor.textColor()
    headerLabel.font = UIFont.lblHeader()
    if UIDevice.current.userInterfaceIdiom == .pad {
      headerLabel.font = UIFont.lblHeader().withSize(20)
    }else{
      headerLabel.font = UIFont.lblHeader().withSize(14)
    }
    headerLabel.text = title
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
    if isButtonShowing == true && self.multipartViewModel.relatedcontent_total_count > self.multipartViewModel.relatedcontent_array_Vod.count {
      headerButton.isHidden = false
    } else {
      headerButton.isHidden = true
    }
    headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
    return headerView
  }

  func setUpSeasonListView() -> UIView? {
    self.seasonListView.backgroundColor = UIColor.appbackgroundColor()
    self.seasonListCollectionView.backgroundColor = UIColor.clear
    //Season List Collection View
    self.seasonListCollectionView.delegate = self
    self.seasonListCollectionView.dataSource = self
    self.seasonListCollectionView.isHidden = (self.seasonDataArray.count < 1) || (self.allowedLevel == 2)
    self.setViewAllButton()
    return seasonListView
  }

  func setViewAllButton(){
//    if let childContentCount = self.episodeContentList?.childContent?.count {
      self.viewMoreButton.setTitle("\(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_ALL))", for: .normal)
      self.viewMoreButton.backgroundColor = UIColor.clear
      self.viewMoreButton.tintColor = UIColor.textColor()
      self.viewMoreButton.setTitleColor(UIColor.buttonColor(), for: .normal)
      self.viewMoreButton.titleLabel?.font = UIFont.lblBold().withSize(13)
      self.viewMoreButton.isHidden = totalEpisodeCount <= 5
//    } else {
//      self.viewMoreButton.isHidden = true
//    }
  }

  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    if (section == 1) {
      if self.allowedLevel == 2 {
        if self.episodeContentList?.childContent?.count ?? 0 > 5 {
          return 44.0
        } else {
          return CGFloat.leastNormalMagnitude
        }
      } else {
        if self.seasonDataArray.count >= 1 {
          return 44.0
        } else {
          return CGFloat.leastNormalMagnitude
        }
      }
    } else if (section == 2 && self.multipartViewModel.castDetails.count > 0) || (section == 3 && self.multipartViewModel.relatedcontent_array_Vod.count > 0) || (section == 4 && self.multipartViewModel.addOnArray.count > 0) {
      return 44.0
    }
    return CGFloat.leastNormalMagnitude
  }

  func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    if indexPath.section == 0 {
      if indexPath.row == 0 {
          if isFullScreen{
              return UIScreen.main.bounds.size.height
          }else{
              return UIScreen.main.bounds.size.width * 9/16
          }
      } else if indexPath.row == 1 {
        return UITableView.automaticDimension
      }
    } else if indexPath.section == 1 {
      if self.episodeContentList?.childContent?.count == 0 {
        return 0
      } else {
        return 80
      }
    } else if indexPath.section == 2{
      if self.multipartViewModel.castDetails.count == 0 {
        return 0
      }
      let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5.5 : 3.5
      let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((16 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
      return (cellWidth * 1.25) + 25
    } else if indexPath.section == 3 {
      if self.multipartViewModel.relatedcontent_array_Vod.count == 0{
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
          } else {
            let cellSize = MuviTemplate.shared.activeTemplate == .Raiden
              ? CellSize.shared.getLandscapeCellSize()
              : CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
            let height : CGFloat = cellSize.height
            return height + 15
          }
        }
      }
    }else if indexPath.section == 4{
        if self.multipartViewModel.addOnArray.count == 0{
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
    if indexPath.section == 0 {
      if indexPath.row == 0 {
        return self.configHeaderCell(tableView, cellForRowAt: indexPath)
      } else if indexPath.row == 1 {
        return self.configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
      }
    } else if indexPath.section == 1 {
      return self.configSeasonTableCell(tableView, cellForRowAt: indexPath)
    }
    else if indexPath.section == 2 {
      return self.configCeditCell(tableView, cellForRowAt: indexPath)
    } else if indexPath.section == 3 {
      return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
    }
    else if indexPath.section == 4 {
        return self.configAddOnContentCell(tableView, cellForRowAt: indexPath)
      }
    return cell
  }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        //MARK: Do not play audio if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.pipFromBackground = false
            playerViewController.maximize_Player = false
            self.appD.stopPIP = true
            self.appD.pictureInPictureController.stopPictureInPicture()
        }
        if indexPath.section == 1 {
            if Reachability.isConnectedToNetwork() == true {
                if hasResumed {
                    self.hasResumed = false
                }
                ProgressIndicator.shared.show()
                if self.episodeContentList?.childContent?[indexPath.row].audioDetails == nil {
                    ProgressIndicator.shared.hide()
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                } else {
                    self.childClickAction(indexValue: indexPath.row)
                    Audio.shared.miniPlayerIsLoading = true
                    self.appD.rootParentName = ParentContentList?.contentName ?? ""
                    self.multipartViewModel.callFromVc = 0
                    self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: indexPath.row, isPlayList: 0)
                    self.multipartViewModel.playEndLevelAudioContent(content: self.episodeContentList?.childContent ?? [ContentList](), index: indexPath.row)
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
    
    func playContent(contentList:ParentContentList){
        //MARK: Do not play audio if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
          if Reachability.isConnectedToNetwork() == true {
              if !isAChildContent{
                  self.multipartViewModel.rootParentUuid = self.rootParentUuid
                  self.multipartViewModel.contentName = self.contentName
                  self.multipartViewModel.checkAuthorizationForRootParent(contentList:contentList)
              }else{
                  self.multipartViewModel.playEndLevelAudioContent(content: self.episodeContentList?.childContent ?? [ContentList](), index: self.selectedTrack)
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

extension RaidenMultipartAudioViewController :  PhoenixHeaderCellDelegate, NoInternetConnectionViewDelegate {
  func refreshCurrentViewController(sender: UIButton) {
    if self.isInternetAvailable{
      if self.noInternetView != nil{
        self.noInternetView.isHidden = true
      }
      self.multipartTableView.isScrollEnabled = true
      self.multipartTableView.isUserInteractionEnabled = true
      ProgressIndicator.shared.hide()
      //Shimmer
      shimmer = RaidenMultipartAudioShimer(frame: self.view.bounds)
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

extension RaidenMultipartAudioViewController : RelatedContentDelegate {
  func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
      if self.appD.airplayConnected == true {
          UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
    self.multipartViewModel.playEndLevelChild(content: content)
  }
  func gotoDetailsPage(destination: UIViewController) {
    if self.appD.topViewController() != destination{
      destination.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(destination, animated: true)
    }
  }
}

extension RaidenMultipartAudioViewController : PhoenixMultiPartContentDelegate {
  func goToViewAllEpisodePage(episodeContentList: Muvi6APISDK.ParentContentList) {
    let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
    let viewController : PhoenixEpisodeViewAllViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EPISODE_VIEWALL_VIEWCONTROLLER) as! PhoenixEpisodeViewAllViewController
    viewController.episodeContentList = episodeContentList
    if let data = episodeContentList.childContent {
      viewController.dataAarray.append(contentsOf: data)
    }
    viewController.modalPresentationStyle = .fullScreen
    viewController.hidesBottomBarWhenPushed = true
    viewController.currentVideoContentUuid = ""
    self.navigationController?.pushViewController(viewController, animated: true)
  }

  func childClickAction(indexValue: Int, isAutoPlay: Bool = false) {
    if hasResumed {
        self.hasResumed = false
    }
    self.showPlayButton = false
    self.isAChildContent = true
    self.isPlayAllChild = false
    self.permalink = self.episodeContentList?.childContent?[indexValue].contentUuid ?? ""
    self.contentName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
    self.contentDesc = self.episodeContentList?.childContent?[indexValue].contentDesc ?? ""
    self.episodeName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
    self.contentParentUuid = self.episodeContentList?.childContent?[indexValue].contentParentUuid ?? ""
    self.multipartViewModel.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
    self.ParentContentList?.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
    self.multipartViewModel.getAddonDetails(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
    self.multipartViewModel.getRelatedContent(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
    self.poster = self.episodeContentList?.childContent?[indexValue].posters?.mobileApps?[0].fileUrl ?? ""
    isLoadedFirst = true
    self.seasonHeaderName = self.seasonButtonTitle
    self.multipartTableView.reloadData()
  }

}

extension RaidenMultipartAudioViewController : CastDetailsDelegate {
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

//MARK: - Video Player Delegate
extension RaidenMultipartAudioViewController : PlayerDelegate {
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
      if self.appD.comingFromMultiAODAddon{
          self.appD.comingFromMultiAODAddon = false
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
     
      if addOnTapped{
          if self.appD.isExpPictureInPicture{
              updatePIPData()
          }
          else{
              self.stopVideoPlayer()
          }
          self.isPlaying = false
      }      
      self.multipartTableView.reloadData()
      self.fullScreenClosedSetup()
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

extension RaidenMultipartAudioViewController : PhoenixAudioPlayerDelegate {
  func isAudioPlaying(status: Bool) {
    if status == true {
      self.isAudioPlaying = true
      self.appD.isAudioPlaying = true
     //   self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid

    } else {
      self.isAudioPlaying = false
      self.appD.isAudioPlaying = false
      //  self.appD.playingPlaylistId = nil

    }
    self.multipartTableView.reloadData()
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
                self.multipartTableView.reloadData()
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
                self.multipartTableView.reloadData()
            }
        } else {
            // Playback stopped or interrupted
        }
    }
    
    func audioPlaybackEnd(status: Bool) {
       
    }
    
    public func showHidePollButton() {
        let isLoggedIn = UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        let isPollEnabled = UserDefaults.standard.string(forKey: UDKey.IS_POLL_ENABLED) == "1"
        let hasPollData = self.pollsViewModel.newPollData.count > 0
        self.isPollShowing = (isLoggedIn && isPollEnabled && hasPollData)
    }

    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            self.currentAudioPlayingUuid = ""
            self.appD.currentAudioPlayingId = ""
            self.appD.isAudioPlaying = false
            
            if self.isPollViewShowing == true {
                self.hidePollSheetView()
            }
            self.isPollShowing = false
        }
        
        DispatchQueue.main.async {
            let indexPath = IndexPath(item: 0, section: 0)
            self.multipartTableView.reloadRows(at: [indexPath], with: .none)
        }
    }
    
  func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
      if self.appD.isAudioPlaying{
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
          
          if let matchedContent = self.episodeContentList?.childContent?.first(where: { $0.contentUuid == audioUuid }) {
              
              //Fetch Polls
              self.fetchCategorySubPolls(contentData: matchedContent)
              
          } else {
              print("No matching content found for UUID: \(audioUuid)")
          }
      }
  }
}

extension RaidenMultipartAudioViewController : PhoenixAudioViewAllDelegate {
  func goToMultipartAudioDetailsPage(indexValue: Int) {
    self.contentName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
    self.contentDesc = self.episodeContentList?.childContent?[indexValue].contentDesc ?? ""
    self.episodeName = self.episodeContentList?.childContent?[indexValue].contentName ?? ""
    self.multipartViewModel.castDetails = self.episodeContentList?.childContent?[indexValue].castDetails ?? [CastDetails]()
    self.multipartViewModel.getAddonDetails(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
    self.multipartViewModel.getRelatedContent(contentUuid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
    isLoadedFirst = true
    //self.selectedCellIndex = indexValue
    if let cell = multipartTableView.cellForRow(at: IndexPath(item: 2, section: 0)) as? PhoenixSeasonDetailsTableViewCell{
      cell.seasonEpisodeCollectionView.scrollToItem(at: IndexPath(item: indexValue, section: 0), at: .left, animated: true)
    }
    self.multipartTableView.reloadData()
  }
}

extension RaidenMultipartAudioViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
  func numberOfSections(in collectionView: UICollectionView) -> Int {
    return 1
  }

  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return self.seasonDataArray.count
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard let seasonCell = seasonListCollectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_SEASON_LIST_CV_CELL, for: indexPath) as? RaidenSeasonListCollectionViewCell else {
      return UICollectionViewCell()
    }
    if self.currentSelectedSeason == indexPath.row {
      seasonCell.seasonNameLable.textColor = UIColor.textColor()
      seasonCell.seasonBottomView.isHidden = false
    } else {
      seasonCell.seasonNameLable.textColor = UIColor.descriptionTextColor()
      seasonCell.seasonBottomView.isHidden = true
    }
    seasonCell.backgroundColor = UIColor.clear
    seasonCell.seasonNameLable.text = self.seasonDataArray[indexPath.row].contentName ?? ""
    return seasonCell
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    let itemSize = (self.seasonDataArray[indexPath.row].contentName)?.size(withAttributes: [
            NSAttributedString.Key.font : UIFont.normalText()
        ])
    return CGSize(width: (itemSize?.width ?? 50), height: 44)
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
    return 16
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
    return 16
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    if self.currentSelectedSeason == indexPath.row {
      return
    }
    self.reinitializePIPValues()
    if Reachability.isConnectedToNetwork() == true {
      if let seasonContentUuid = self.seasonDataArray[indexPath.row].contentUuid {
          ProgressIndicator.shared.show()

          self.episodeContentList?.childContent?.removeAll()
          self.multipartViewModel.parentUuid = ""
          self.multipartViewModel.selectedSeasonUUID = seasonContentUuid
          self.multipartViewModel.seasonNumber = seasonContentUuid
          self.multipartViewModel.seasonName = self.seasonDataArray[indexPath.row].contentName ?? ""
          self.multipartViewModel.seasonPoster = self.seasonDataArray[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""
          self.multipartViewModel.getLavel1Data(parentUuid: seasonContentUuid)
          self.currentSelectedSeason = indexPath.row
          self.seasonHeaderName = self.seasonDataArray[indexPath.row].contentName ?? ""
          self.seasonButtonTitle = self.seasonDataArray[indexPath.row].contentName ?? ""
          isLoadedFirst = true
          self.seasonListCollectionView.reloadData()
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

extension RaidenMultipartAudioViewController {
    @objc func downloadContentVideo(){
        self.muvi_uniq_id = self.multipartViewModel.selectedContentUuid
        if self.isInternetAvailable{
            if (defaults.string(forKey: "Keylogin") != nil){
                self.afterloginDownloadButtonClicked = true
                self.isDownloadClicked = true
                self.afterCheckWifiDownload(index: 0)
            }
            else{
              let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
              let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
                viewController.mainTabbar = self.tabBarController
                viewController.modalPresentationStyle = .fullScreen
                self.isDownloadClicked = true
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
        self.movie_stream_uniq_id = self.muvi_uniq_id
        
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})
            if let downloadInex = currentDownloadIndex{
              let currentDownloadData = downloaddata[downloadInex]
              self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                self.multipartViewModel.isDownloadClicked = true
              self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id)
              ProgressIndicator.shared.show()
              return
            }
        }
        
//        let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})
//
//        if let downloadInex = currentDownloadIndex{
//            let currentDownloadData = CurrentDownloadEntity.fetchData()[downloadInex]
//            self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
//        }
//        else{
//            self.multipartViewModel.isDownloadClicked = true
//            self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id)
//            ProgressIndicator.shared.show()
//            return
//        }
    }
}

extension RaidenMultipartAudioViewController: PhoenixVideoResolutionDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        if (resolution != nil && videoData != nil){
            self.multipartViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
        }

    }
}


extension RaidenMultipartAudioViewController : AudioMenuSelectionAction, AudioMenuListActionDelegate {
    func isAddToListButtonTapped(status: Bool, contentUuid: String) {
        if status == true {
            AudioPlayerManager.shared.pause()
            self.hideAudioStickyPlayer()
            self.appD.isAudioPlaying = false
            self.appD.currentAudioPlayingId = ""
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
        else if menuType == 3 && self.appD.targetName == Target.Chilling{
            
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
            viewController.ambienceMenuFrom = .detailPage
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
            
        }  
        else if menuType == 4 {
            self.setDeeplink(true, contentUuid)
            return
        }
        else {
            //AudioPlayerManager.shared.pause()
            //self.hideAudioStickyPlayer()
            self.appD.isAudioPlaying = false
            self.appD.currentAudioPlayingId = ""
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
extension RaidenMultipartAudioViewController {
    @objc func shareBtnTapped() {
        self.setDeeplink()
    }
    
    func setDeeplink(_ fromchild: Bool = false, _ contentuuid: String = "") {
        // 2-level content
        if self.allowedLevel == 2 {
            self.setDeeplinkFor2Level(fromchild, contentuuid)
        }
        
        // 3-level content
        else if self.allowedLevel == 3 {
            self.setDeeplinkFor3Level(fromchild, contentuuid)
        }
    }
    
    func setDeeplinkFor2Level(_ fromchild: Bool = false, _ contentuuid: String = "") {
        print(fromchild)
        print(contentuuid)
        
        // Root parent content
        if self.permalink == self.rootParentUuid && !fromchild {
            if let contentData = ParentContentList {
                self.setDeeplinkData(isparent: 1, parentdata: contentData, childdata: nil, seasondata: nil)
                return
            }
        }
        // Child content
        else if self.episodeContentList?.childContent?.count ?? 0 > 0 && fromchild {
            for i  in 0...((self.episodeContentList?.childContent?.count ?? 0 )-1) {
                if let contentData = self.episodeContentList?.childContent?[i], contentuuid == contentData.contentUuid {
                    self.setDeeplinkData(isparent: 0, parentdata: nil, childdata: contentData, seasondata: nil)
                    return
                }
            }
        }
        
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        return
    }
    
    func setDeeplinkFor3Level(_ fromchild: Bool = false, _ contentuuid: String = "") {
        // Root parent content
        if self.permalink == self.rootParentUuid && !fromchild{
            if let contentData = ParentContentList {
                //let seasonData = self.getSeasonData(0)
                self.setDeeplinkData(isparent: 1, parentdata: contentData, childdata: nil, seasondata: nil)
                return
            }
        }
        
        // Child content
        else if self.episodeContentList?.childContent?.count ?? 0 > 0 && fromchild {
            for i  in 0...((self.episodeContentList?.childContent?.count ?? 0 )-1) {
                if let contentData = self.episodeContentList?.childContent?[i], contentuuid == contentData.contentUuid {
                    self.setDeeplinkData(isparent: 0, parentdata: nil, childdata: contentData, seasondata: nil)
                    return
                }
            }
        }
        
        UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        return
    }
    
    func setDeeplinkData(isparent: Int, parentdata: ParentContentList?, childdata: ContentList?, seasondata: ContentList?) {
        DispatchQueue.main.async {
//            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
//                self.gotoLoginPage()
//                return
//            }
            
            ProgressIndicator.shared.show()
           
            if isparent == 1 {
                let contentData = parentdata
                let deeplinkData = Deeplink(contentUuid: contentData?.contentUuid,
                                            rootParentUuid: contentData?.rootParentUuid,
                                            seasonUuid: "",
                                            structureUuid: contentData?.structureUuid,
                                            isParent: "\(contentData?.isParent ?? 1)",
                                            contentLevel: "\(contentData?.contentLevel ?? 0)",
                                            contentAssetType: "2",
                                            isPlaylist: "0",
                                            contentCreatedBy: contentData?.contentCreatedBy,
                                            maturityRating: "\(contentData?.maturityRating ?? 0)",
                                            userType: contentData?.userType,
                                            contentName: contentData?.contentName,
                                            contentPoster: self.poster)
                deeplinkData.shareContent(from: self)
            }
            else if isparent == 0 {
                let contentData = childdata
                let castname  = ContentSupport.shared.getSingerName(castDetails: contentData?.castDetails ?? [CastDetails]())
                let deeplinkData = Deeplink(contentUuid: contentData?.contentUuid,
                                            rootParentUuid: contentData?.rootParentUuid,
                                            seasonUuid: contentData?.contentParentUuid,
                                            structureUuid: contentData?.structureUuid,
                                            isParent: "\(contentData?.isParent ?? 1)",
                                            contentLevel: "\(contentData?.contentLevel ?? 0)",
                                            contentAssetType: "2",
                                            isPlaylist: "0",
                                            contentCreatedBy: contentData?.contentCreatedBy,
                                            maturityRating: "\(contentData?.maturityRating ?? 0)",
                                            userType: contentData?.userType,
                                            contentName: contentData?.contentName,
                                            contentPoster: contentData?.posters?.mobileApps?[0].fileUrl ?? "")
                deeplinkData.shareContent(from: self)
            }
        }
    }
}
extension RaidenMultipartAudioViewController:RaidenAddOnContentDelegate{
    func contentClicked(addOnDetails: AddOnList?){
        ProgressIndicator.shared.show()
        
        self.episodeContentList?.childContent?.enumerated().compactMap { (index, element) -> Int in
            if self.appD.currentAudioPlayingId == element.contentUuid {
                self.appD.currentAudioPlayingId = ""
                let audioIndex = index
                let indexPath = IndexPath(row: index, section: 1)
                self.multipartTableView.reloadRows(at: [indexPath], with: .automatic)
                return index
            }
            
            return 0
        }
        
        self.addOnTapped = true
        self.multipartViewModel.addOnTapped = true
        self.addOnList = addOnDetails
        if let isParentContent = self.ParentContentList{
            self.playContent(contentList: isParentContent)
        }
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
        self.isPlaying = false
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
            self.multipartTableView.reloadData()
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

extension RaidenMultipartAudioViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> any QLPreviewItem {
        return filePath! as QLPreviewItem
    }
}


extension  RaidenMultipartAudioViewController {
    @objc func resumeCallBack(_ sender: UIButton){
        self.hideStartOverStack()
        self.getResumeContentDetails()
    }
    
    @objc func startOverCallBack(_ sender: UIButton){
        self.hideStartOverStack()
        self.appD.startOverAOD = true
        self.getResumeContentDetails()
    }
    
    func hideStartOverStack(){
        self.hasResumed = false
        self.isPlayAllChild = false
        self.multipartViewModel.fromParentAudioContent = true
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
            self.multipartViewModel.getAllSeasonChildListDataTask(parentUuid: content.contentParentUuid ?? "") { success, dataArray in
                ProgressIndicator.shared.hide()
                if success {
                    let totalEpisodes = dataArray.count
                    if totalEpisodes > 0 {
                        self.totalEpisodeCount = totalEpisodes
                        self.episodeContentList?.childContent = dataArray
                        self.appD.audioContentData = dataArray
                        self.multipartViewModel.allTypesAudioChildList = dataArray
                        self.multipartViewModel.episodeContentList?.childContent = dataArray
                        self.playStartOverResumePlayer(content: content)
                    } else {
                        print("⚠️ No episodes found for season.")
                    }
                } else {
                    print("❌ Failed to fetch season episodes.")
                }
            }
        } else {
            self.getSeasonDetailsDataTask(seasonUuid: content.contentParentUuid ?? "") { success in
                if success {
                    self.playStartOverResumePlayer(content: content)
                }
            }
        }
    }
    
    
    func playStartOverResumePlayer(content: ContentList){
        if let contentWithAudioFile = self.multipartViewModel.resumeData?.fileUrl, let childListData = self.episodeContentList?.childContent  {
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            ProgressIndicator.shared.show()
            if self.appD.airplayConnected == true {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            if Reachability.isConnectedToNetwork() == true {
                let index = childListData.firstIndex { $0.contentUuid == content.contentUuid ?? "" } ?? 0
                guard index >= 0, index < childListData.count else {
                    print("❌ Invalid index: \(index). Audio cannot be played.")
                    return
                }
                self.appD.rootParentName = ParentContentList?.contentName ?? ""
                if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
                    self.appD.pipFromBackground = false
                    playerViewController.maximize_Player = false
                    self.appD.stopPIP = true
                    self.appD.pictureInPictureController.stopPictureInPicture()
                    
                }
                if childListData[self.selectedTrack].audioDetails == nil {
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                } else {
                    self.selectedTrack = index
                    self.childClickAction(indexValue: index)
                    Audio.shared.miniPlayerIsLoading = true
                    self.multipartViewModel.callFromVc = 0
                    self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: self.selectedTrack, isPlayList: 0)
                    self.multipartViewModel.playEndLevelAudioContent(content: childListData, index: self.selectedTrack)
                }
            }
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
        ProgressIndicator.shared.show()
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

        self.multipartViewModel.getAllSeasonChildListDataTask(parentUuid: seasonContentUuid) { success, dataArray in
            ProgressIndicator.shared.hide()
            if success {
                let totalEpisodes = dataArray.count
                if totalEpisodes > 0 {
                    self.totalEpisodeCount = totalEpisodes
                    self.episodeContentList?.childContent = dataArray
                    self.appD.audioContentData = dataArray
                    self.multipartViewModel.allTypesAudioChildList = dataArray
                    self.multipartViewModel.episodeContentList?.childContent = dataArray
                    completion(true)
                } else {
                    print("⚠️ No episodes found for season.")
                    completion(false)
                }
            } else {
                print("❌ Failed to fetch season episodes.")
                completion(false)
            }
        }

        self.currentSelectedSeason = index
        self.selectedTrack = 0
        self.seasonHeaderName = seasonContent.contentName ?? ""
        self.seasonButtonTitle = seasonContent.contentName ?? ""
        self.isLoadedFirst = true
    }
    
    
    func setPlayAllMetaData(content: ContentList) {
        if hasResumed {
            self.hasResumed = false
        }
        self.showPlayButton = false
        self.isAChildContent = true
        self.selecetdChildData = content
        self.muvi_uniq_id = content.contentUuid ?? ""
        self.permalink = content.contentUuid ?? ""
        self.contentName = content.contentName ?? ""
        self.contentDesc = content.contentDesc ?? ""
        self.episodeName = content.contentName ?? ""
        self.poster = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.contentParentUuid = content.contentParentUuid ?? ""
        self.multipartViewModel.castDetails = content.castDetails ?? [CastDetails]()
        self.ParentContentList?.castDetails = content.castDetails ?? [CastDetails]()
        self.multipartViewModel.getAddonDetails(contentUuid: content.contentUuid ?? "")
        self.multipartViewModel.getRelatedContent(contentUuid: content.contentUuid ?? "")
        self.multipartTableView.reloadData()
    }
}

extension RaidenMultipartAudioViewController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate, BulkDownloadProtocol{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        DispatchQueue.main.async {
            if let currentContentIndex = self.episodeContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId && $0.contentParentUuid == content.contentDetails?.contentParentUuid}){
                let currentIndexPath = IndexPath(row: currentContentIndex, section: 1)
                if let currentCell = self.multipartTableView.cellForRow(at: currentIndexPath) as? PhoenixSeasonDetailsAudioTableViewCell{
                    self.downloadButton = currentCell.btnDownload
                    if progress == 1.0{
                        self.downloadButton.status = .downloaded
                        currentCell.btnDownload.status = .downloaded
                        DispatchQueue.main.async {
                            self.multipartTableView.reloadData()
                        }
                    }else{
                        currentCell.btnDownload.status = .downloading
                    }
                }
            }
        }
    }

    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            print(state)
            
            if self.isInternetAvailable {
                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                    self.gotoLoginPage()
                    return
                }
                
                if sender.isChild {
                    self.downloadChildAudio(tag: sender.tag)
                }
                else{
                    self.downloadBulkAudio()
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
    
    
    func downloadChildAudio(tag: Int) {
        if self.multipartViewModel.allTypesAudioChildList.count > 0{
            self.isDownloadClicked = true
            if self.multipartViewModel.seasonNumber == "" {
                self.multipartViewModel.seasonNumber = self.seasonDataArray[0].contentUuid ?? ""
                self.multipartViewModel.seasonName = self.seasonDataArray[0].contentName ?? ""
                self.multipartViewModel.seasonPoster = self.seasonDataArray[0].posters?.mobileApps?[0].fileUrl ?? ""
            }
            
            if self.allowedLevel == 3 {
                self.multipartViewModel.aodChildParentName = self.multipartViewModel.ParentContentList?.contentName ?? ""
            }
            
            self.multipartViewModel.allTypesAudioChildList[tag].maturityRating = self.episodeContentList?.maturityRating
            self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: tag, isPlayList: 0)
            self.multipartViewModel.selectedContentUuid = self.multipartViewModel.allTypesAudioChildList[tag].contentUuid ?? ""
            self.multipartViewModel.downloadContentVideo(allTypesChildList: self.multipartViewModel.allTypesAudioChildList[tag], index: tag)
        }
    }
    
    func downloadBulkAudio(frompayment: Bool = false) {
        if self.allowedLevel == 2 {
            self.fetchBulkDownloadData(allowedlevel: self.allowedLevel)
        }
        else if self.allowedLevel == 3 {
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
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_AUDIO_TO_DOWNLOAD), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
        
        // No action - If season child contents are already downloading or downloaded
        self.bulkdownload.isBulkDownloadStartedModels(parentUUID: seasonuuid) { isDownloaded in
            if isDownloaded {
                self.bulkdownload.downloadStatusModels(parentUUID: seasonuuid) { downloadstate in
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
            let sortedChild: [ContentList] = sortChildContents(childList: self.episodeContentList?.childContent ?? [], contentType: 2) ?? []
            
            //Child with no video url
            guard sortedChild.count > 0 else {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING_NOT_SUPPORTED_FOR_THIS_CONTENT), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            
            fetchNotDownloadContents(parentuuid:  self.episodeContentList?.contentUuid ?? "", childList: sortedChild) { anyContentToDownload in
                guard anyContentToDownload.count > 0 else {
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKS_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                    return
                }
                
                self.bulkdownload.isBulkDownloadStartedModels(parentUUID: self.episodeContentList?.contentUuid ?? "") { isDownloaded in
                    if isDownloaded {
                        self.bulkdownload.downloadStatusModels(parentUUID: self.episodeContentList?.contentUuid ?? "") { downloadstate in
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
                        self.bulkdownload.insertOrUpdateChildModels(parentUUID: self.episodeContentList?.contentUuid ?? "", totalChild: Double(sortedChild.count)) {
                            self.multipartViewModel.bulkDownloadForParent(allowedlevel: allowedlevel, parentuuid: self.episodeContentList?.contentUuid ?? "", childlist: anyContentToDownload, totalchildcount: sortedChild.count, seasonList: [], contenttype: 2)
                        }
                    }
                }
            }
        }
    }
    
    func setBulkEpisode(seasonuuid: String, episodes: [ContentList]) {
        let sortedChild: [ContentList] = sortChildContents(childList: episodes, contentType: 2) ?? []
        
        //Child with no video url
        guard sortedChild.count > 0 else {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING_NOT_SUPPORTED_FOR_THIS_CONTENT), backgroundColor: nil, messageColor: .toast_message_Color())
            return
        }
   
        fetchNotDownloadContents(parentuuid: seasonuuid, childList: sortedChild) { anyContentToDownload in
            guard anyContentToDownload.count > 0 else {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKS_ARE_DOWNLOADED), backgroundColor: nil, messageColor: .toast_message_Color())
                return
            }
            
            self.bulkdownload.isBulkDownloadStartedModels(parentUUID: seasonuuid) { isDownloaded in
                if isDownloaded {
                    self.bulkdownload.downloadStatusModels(parentUUID: seasonuuid) { downloadstate in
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
                    self.bulkdownload.insertOrUpdateChildModels(parentUUID: seasonuuid, totalChild: Double(sortedChild.count)) {
                        self.multipartViewModel.bulkDownloadForParent(allowedlevel: self.allowedLevel, parentuuid: seasonuuid, childlist: anyContentToDownload, totalchildcount: sortedChild.count, seasonList: self.seasonDataArray, contenttype: 2)
                    }
                }
            }
        }
    }
}


extension RaidenMultipartAudioViewController : PollViewDelegate {
   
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
            let indexPath = IndexPath(item: 0, section: 0)
            self.multipartTableView.reloadRows(at: [indexPath], with: .none)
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
                            self.isPollShowing = true
                        } else {
                            self.isPollShowing = false
                        }
                        
                        if AudioAd.shared.isAudioAdPlaying {
                            self.isPollShowing = false
                        }
                        
                        DispatchQueue.main.async {
                            self.multipartTableView.reloadData()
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
