//
//  RaidenMultiPartDocumentViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 09/02/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import UIKit
import Muvi6APISDK
import QuickLook
import MuviPlayer

class RaidenMultiPartDocumentViewController: UIViewController {
    @IBOutlet weak var multipartTableView: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?
   
    @IBOutlet weak var viewMoreButton: UIButton!
    @IBOutlet var seasonListView: UIView!

    @IBOutlet weak var seasonListCollectionView: UICollectionView!
   
    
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
    var mainParentUuid = ""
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
    
    let multipartViewModel = MultipartViewModel()
    //Button Sheet
    var isButtonSheetShowing: Bool = false
    var seasonDataArray: [ContentList] = []
    var seasonButtonTitle : String = ""
    var episodeName: String = ""
    var currentSelectedSeason = 0
    var allowedLevel = 0
    var selectedTrack = 0
    var isLoadedFirst = false
    
    var hidePreviewButton = true
    var hideDownloadButton = false
    var selectedIndex = -1
    var selectedChildData : ContentList?
  
    var viewDocument = false
    var fromSearchVC = false
    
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
                    if $0.contentUuid == self.multipartViewModel.selectedSeasonUUID{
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
    
    // Media-log enhancement
    var contentCreatedBy: String = ""
    var userType: String = ""
    
    var totalEpisodeCount = 0
    
    var fileURL: URL?
    
    var addOnTapped = false
    var addOnList : AddOnList?
    var fromAddOn = false
    
    var isFullScreen:Bool = false
    var isPlaying = false
    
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
        self.getContentDetails()
        self.setUpNavigationBarMenu()
        self.setUpTableView()
        self.changeStatusBarStyle()
        self.setupChildContent()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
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
        if !self.view.contains(ProgressIndicator.shared.activityIndicator){
          self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }
        Audio.shared.miniPlayerIsLoading = false
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.appD.allowRotate = false
        self.multipartViewModel.isDownloadClicked = self.isDownloadClicked
        
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            self.multipartViewModel.actionAfterPayment()
        }
        else if self.viewDocument{
          self.viewDocument = false
          ProgressIndicator.shared.hide()
        }
        else if self.isDownloadClicked{
            self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id, true)
        }
        if self.appD.comingFromMultiDOCAddon && playerViewController.isComingFromPIP{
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
        
        
        if let tabBarController = self.tabBarController as? RaidenTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
      
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
      //  self.isDownloadClicked = false
    }
    
    //MARK: - Initial Setup for the VC
    private func initialSetup(){
        self.playerViewController.playerDelagte = self
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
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
        
    }
    
    //MARK: - Table View Setup
    func setUpTableView(){
        self.setBackgroundColor()
        self.multipartTableView.delegate = self
        self.multipartTableView.dataSource = self
        self.multipartTableView.tableFooterView = UIView()
        self.multipartTableView.separatorStyle = .none
        //        self.multipartTableView.rowHeight = UITableView.automaticDimension
        self.multipartTableView.backgroundColor = UIColor.clear
        if #available(iOS 15.0, *) {
            multipartTableView.sectionHeaderTopPadding = 0
        }
       
        //Header Table View Cell
        self.multipartTableView.register(UINib(nibName: Storyboard.PHOENIX_DOC_HEADER_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DOC_HEADER_CELL)
        
        //Document Table View Cell
        self.multipartTableView.register(UINib(nibName: Storyboard.PHOENIX_DOCUMENT_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DOCUMENT_CELL)
        
        // Content Info Table View Cell
        self.multipartTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_DETAILSPAGE_INFO_TV_CELL)
        self.multipartTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL, bundle: nil), forCellReuseIdentifier:  StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL)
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
        self.muvi_uniq_id = self.permalink ?? ""
        self.multipartViewModel.allowedLevel = self.allowedLevel
        self.multipartViewModel.rootParentUuid = self.rootParentUuid
        self.multipartViewModel.contentParentUuid = self.contentParentUuid
        if self.allowedLevel == 2 {
            if isParent{
                //MARK: End lavel child
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.contentParentUuid
                self.multipartViewModel.selectedSeasonUUID = self.contentParentUuid
                self.multipartViewModel.getChildContent(permalink: self.contentParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
                self.multipartViewModel.selectedContentUuid = self.permalink ?? ""
                if fromSearchVC {
                  self.multipartViewModel.getParentDetails(permalink: self.contentParentUuid)
                }
            }else{
                //MARK: Root Parent
                self.multipartViewModel.parentUuid = self.permalink ?? ""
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
                if !self.contentParentUuid.isEmpty && self.contentParentUuid != self.rootParentUuid {
                    self.multipartViewModel.selectedSeasonUUID = self.contentParentUuid
                }
                self.multipartViewModel.getChildContent(permalink: self.permalink ?? "")
                self.multipartViewModel.getAddonDetails(contentUuid: self.permalink ?? "")
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }else if contentParentUuid == rootParentUuid {
                //MARK: Parent
                self.isLoadedFirst = true
                self.multipartViewModel.parentUuid = self.permalink ?? ""
                self.multipartViewModel.selectedSeasonUUID = self.permalink ?? ""
                self.multipartViewModel.getChildContent(permalink: self.contentParentUuid)
                self.multipartViewModel.getAddonDetails(contentUuid: self.rootParentUuid)
                self.multipartViewModel.getRelatedContent(contentUuid: self.rootParentUuid)
                self.permalink = self.rootParentUuid
            }else{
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
                DispatchQueue.main.asyncAfter(deadline: .now()+1.0, execute: {
                    self.shimmer.stopShimmeringEffect()
                })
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
        
        //MARK: - PLAY ADD ON CONTENT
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
            
            self.multipartViewModel.allTypesDocumentChildList = self.episodeContentList?.childContent ?? [ContentList]()
            if let episodeData = self.episodeContentList?.childContent {
                if self.isLoadedFirst{
                    if (self.rootParentUuid != self.permalink) {
                        episodeData.map({data in
                            if data.contentUuid == self.permalink{
                              self.selectedChildData = data
                              if data.documentDetails?.fileUrl != "" && data.documentDetails?.fileUrl != nil{
                                  print("Preview Button Hide ========= FALSE")
                                self.hidePreviewButton = false
                              }else{
                                  print("Preview Button Hide ========= TRUE")
                                  self.hidePreviewButton = true
                              }
                                self.setEpisodeData(episodeData: data)
                            }
                        })
                      self.selectedIndex = episodeData.firstIndex(where: {$0.contentUuid == self.permalink}) ?? -1
                    }
                }
            }
            self.multipartTableView.reloadData()
            ProgressIndicator.shared.hide()
        }
        
        //SET CHILD CONTENT RESPONSE
        multipartViewModel.setChildContentResponse = { data in
            self.ParentContentList = data
            self.rating = self.ParentContentList?.avgRating ?? 0.0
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
            if let childPoster = self.ParentContentList?.banners?.mobileApps?[0].fileUrl {
                self.poster =  childPoster
            } else {
                self.poster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
            }
          if let dataArray = self.ParentContentList?.childContent,dataArray.count > 0 {
                self.seasonDataArray.removeAll()
                self.seasonDataArray.append(contentsOf: dataArray)
//                self.seasonButtonTitle = self.seasonDataArray[0].contentName ?? ""
                
                /*MARK: Update cast and description based on season selection
                 if self.isSeason {
                 for i in 0...dataArray.count-1 {
                 if self.permalink == dataArray[i].contentUuid {
                 self.contentDesc = dataArray[i].contentDesc ?? ""
                 self.multipartViewModel.castDetails = dataArray[i].castDetails ?? [CastDetails]()
                 break
                 }
                 }
                 }
                 */
            }
            self.seasonListCollectionView.reloadData()
        }
        
        multipartViewModel.previewDocument = {success in
            if success{
                self.viewDocument = true
                self.openDocument()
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
            self.goToPaymentVc(data: data)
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
                self.appD.isAudioChannelPlaying = false
                
                viewcontroller.seasonUUID = self.multipartViewModel.selectedSeasonUUID
                viewcontroller.posterUrl = self.multipartViewModel.endLevelChildPoster
                viewcontroller.name = self.multipartViewModel.endLevelChildName
                viewcontroller.contentParentUuid = self.multipartViewModel.contentParentUuid
                viewcontroller.isPlaylist = 0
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
                
                //MARK: Audio Content Type
                Audio.shared.isChildAudio = true
                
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
    }
    
    //MARK: Set Episode data
    func setEpisodeData(episodeData:ContentList){
        self.contentName = episodeData.contentName ?? ""
        self.contentDesc = episodeData.contentDesc ?? ""
        self.episodeName = episodeData.contentName ?? ""
        if let childPoster = episodeData.banners?.mobileApps?[0].fileUrl {
            self.poster =  childPoster
        } else {
            self.poster = episodeData.posters?.mobileApps?[0].fileUrl ?? ""
        }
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
    
    //MARK: - Preview Document Action
    @objc func previewDoc(_ sender: Any){
        //     ProgressIndicator.shared.show()
        
        if Reachability.isConnectedToNetwork() == true {            
            
            self.appD.rootParentName = ParentContentList?.contentName ?? ""
            
            //Do not cloase audio player when doc add-on is tapped
            if !self.fromAddOn {
                self.stopCurrentPlayer()
                AudioPlayerManager.shared.pause()
                ContentSupport.shared.closeAudioPlayer()
                guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = true
            }
        
            self.fromAddOn = false
            
            if episodeContentList?.childContent?.count ?? 0 > 0 {
                for i in 0...episodeContentList!.childContent!.count-1 {
                    if episodeContentList?.childContent?[i].contentUuid == self.selectedChildData?.contentUuid {
                        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: i, isPlayList: 0)
                    }
                }
            }
            if !isAChildContent{
                if let parentContentList = self.ParentContentList{
                    self.multipartViewModel.rootParentUuid = self.rootParentUuid
                    self.multipartViewModel.contentName = self.contentName
                    self.multipartViewModel.checkAuthorizationForRootParent(contentList:parentContentList)
                }
            }else{
                self.multipartViewModel.playEndLevelChild(content: self.selectedChildData ?? ContentList())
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
    
    //MARK: - configHeaderCell
    func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDocHeaderTableViewCell {
        let cell: PhoenixDocHeaderTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DOC_HEADER_CELL, for: indexPath) as! PhoenixDocHeaderTableViewCell
        cell.previewButton.addTarget(self, action: #selector(self.previewDoc(_:)), for: .touchUpInside)
        cell.selectionStyle = .none
        self.embedMuviPlayer(cell)
        cell.previewButton.isHidden = hidePreviewButton
        if self.poster != ""{
            cell.setCustomImage(posterUrl: self.poster)
        }else{
          cell.headerImage.image = UIImage(named: "no_image")
        }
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
    cell.contentDesc.text = self.contentDesc
      if self.contentDesc.isEmpty {
        cell.contentDescView.isHidden = true
      }
      else {
        cell.contentDescView.isHidden = false
      }

    cell.downloadBtn.isHidden = true
    cell.plusBtn.isHidden = true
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
      
    // Share
    cell.shareBtn.isHidden = false
    cell.shareBtn.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
      
    if cell.favBtn.isHidden, cell.plusBtn.isHidden, cell.shareBtn.isHidden, cell.downloadBtn.isHidden , cell.watchTrailerBtn.isHidden, cell.maturityRatingBTN.isHidden {
        cell.mainButtonStackView.isHidden = true
    }
    cell.stackStartOver.isHidden = true
    return cell
}
    
    //MARK: - Config Credit Cell
    func configCeditCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenTheCastViewTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_THECAST_INFO_TV_CELL, for: indexPath) as! RaidenTheCastViewTableViewCell
        /*
        let castDetails = self.multipartViewModel.castDetails
        cell.castDetails = castDetails
        
        if let castDetails = self.ParentContentList?.castDetails {
            cell.castDetails = castDetails
        }*/
        cell.castDetails = self.multipartViewModel.castDetails
        cell.castDelegate = self
        return cell
    }
    
    //MARK: - Add On Table Cell
    func configAddOnContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenAddOnTableViewCell{
          let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_TABLE_VIEW_CELL, for: indexPath) as! RaidenAddOnTableViewCell
          cell.addOnContentDelegate = self
          cell.addOnList = self.multipartViewModel.addOnArray
          return cell
    }
    
    //MARK: - Config Related Content Table Cell
    func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenRelatedContentTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_TV_CELL, for: indexPath) as! RaidenRelatedContentTableViewCell
        cell.relatedContentDelegate = self
        cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
        return cell
    }
    
    //MARK: - Season Table Cell
    func configDocumentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDocumentCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DOCUMENT_CELL, for: indexPath) as! PhoenixDocumentCell
        
        cell.childContentDetails = self.episodeContentList?.childContent?[indexPath.row]
        
      if UserDefaults.standard.string(forKey: "require_registration") == "1" && self.appD.isOfflineDownloadEnabled {
            cell.btnDownload.tag = indexPath.row
            cell.btnDownload.movieStreamUniqueId = self.episodeContentList?.childContent?[indexPath.row].contentUuid
            if self.multipartViewModel.downloadButton != nil {
                self.multipartViewModel.downloadButton.delegate = self
            }
            self.multipartViewModel.downloadButton = cell.btnDownload
          cell.btnDownload.setup(for: self.episodeContentList?.childContent?[indexPath.row].contentUuid, parentUuid: self.episodeContentList?.childContent?[indexPath.row].contentParentUuid, delegate: self)
            cell.btnDownload.delegate = self
            cell.btnDownload.isHidden = false
            
            if self.episodeContentList?.childContent?[indexPath.row].documentDetails?.fileUrl == nil {
                cell.btnDownload.isHidden = true
            }
        }
        else {
            cell.btnDownload.isHidden = true
        }
      
        cell.btnExpand.isHidden = true
        cell.freeTagWidthConst.constant = 0
        
        return cell
    }
    
    @objc func addRatingandReview(_ sender: UIButton){
        if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_REVIEW_RATING, bundle: nil)
            let reviewratingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.REVIEW_RATING_VIEW_CONTROLLER) as! ReviewRatingViewController
            reviewratingVC.contentUuid = self.muvi_uniq_id
            reviewratingVC.contentName = self.contentName
            reviewratingVC.shouldShowWriteReview = sender.tag == 1 ? true : false
            self.navigationController?.pushViewController(reviewratingVC, animated: true)
        }else{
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
        vc.delegate = self
        vc.isComingFromDetailsPage = true
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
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
                self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            }
        }
    }
    
    //MARK: - Go to Login
    func gotoLoginPage(){
        //self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .overFullScreen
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
        }
      paymentVc.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    
    //MARK: - Setup Download Button
    func setupDownloadButton(btnDownload:MuviDownloadButton){
        btnDownload.progressColor = .clear
        btnDownload.outlineColor = .clear
        btnDownload.progressTextColor = .clear
        btnDownload.downloadImageColor = UIColor.textColor()
        btnDownload.progress = 0.0
        btnDownload.downloadImage = UIImage(named: "download_icon")
        if #available(iOS 13.0, *) {
            btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")?.withTintColor(UIColor.textColor(), renderingMode: .alwaysTemplate)
        } else {
            btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")
        }
        btnDownload.downloadCompleteImage = UIImage(named: "downloaded.png")
        btnDownload.delegate = self
        btnDownload.showProgress = true
        btnDownload.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
        
      let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        let offlineVideoContent = VideoDetailsEntity.fetchData(userId: currentUserId).first(where: {$0.movieStreamUniqueId == self.episodeContentList?.childContent?[btnDownload.tag].contentUuid && $0.parentUuid == self.episodeContentList?.childContent?[btnDownload.tag].contentParentUuid})
        if offlineVideoContent != nil{
            if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
                if let audioData = ContentDetailsEntity.fetchData(with: offlineVideoContent?.movieStreamUniqueId ?? "", parentUuid: offlineVideoContent?.parentUuid ?? "") {
                    if audioData.downloadStatus == DownloadStatus.downloaded{
                        btnDownload.status = .downloaded
                    }else{
                        btnDownload.status = .intermediate
                    }
                } else {
                    btnDownload.status = .intermediate
                }
            }else{
                btnDownload.status = .downloaded
            }
        }else{
            btnDownload.downloadImageColor = UIColor.textColor()
            btnDownload.status = .download
        }
        
    }
    
    @IBAction func viewMoreButtonAction(_ sender: UIButton) {
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: nil)
        let viewController : RaidenDocumentViewAllViewController  = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIEWALL_DOC_VC) as! RaidenDocumentViewAllViewController
        viewController.documentViewAllDelegate = self
        viewController.episodeContentList = self.episodeContentList
       
        if let data = self.episodeContentList?.childContent {
            viewController.dataAarray.append(contentsOf: data)
            viewController.multipartViewModel.allTypesDocumentChildList.append(contentsOf: data)
        }
        viewController.isComingFromPlaylist = 0
        
      viewController.rootParentUUID = self.rootParentUuid
      if self.multipartViewModel.seasonNumber == "" && self.allowedLevel == 3{
        viewController.seasonNumber = self.seasonDataArray[currentSelectedSeason].contentUuid ?? ""
        viewController.seasonName = self.seasonDataArray[currentSelectedSeason].contentName ?? ""
        viewController.seasonPoster = self.seasonDataArray[currentSelectedSeason].posters?.mobileApps?[0].fileUrl ?? ""
      }else{
        viewController.seasonName = self.multipartViewModel.seasonName
        viewController.seasonNumber = self.multipartViewModel.seasonNumber
        viewController.seasonPoster = self.multipartViewModel.seasonPoster
      }
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    func childClick(indexValue: Int) {

        self.isAChildContent = true
        multipartViewModel.contentUuid = ""
        
        guard indexValue < self.episodeContentList?.childContent?.count ?? 0 else { return }
        
        if self.episodeContentList?.childContent?[indexValue].documentDetails?.fileUrl != "" && self.episodeContentList?.childContent?[indexValue].documentDetails?.fileUrl != nil{
            hidePreviewButton = false
        }else{
            self.playerViewController.playerView.player.replaceCurrentItem(with: nil)
            hidePreviewButton = true
        }
        
        selectedIndex = indexValue
        selectedChildData = self.episodeContentList?.childContent?[indexValue]
       
        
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
//        self.multipartViewModel.getLavel2Data(contentUUid: self.episodeContentList?.childContent?[indexValue].contentUuid ?? "")
        isLoadedFirst = true
        self.multipartViewModel.seasonName = self.seasonButtonTitle
        self.multipartTableView.reloadData()
        
        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: selectedIndex, isPlayList: 0)
    }
    
    func openDocument(){
      self.stopVideoPlayer()
        let previewController = QLPreviewController()
        previewController.dataSource = self

      if let selectedChildData = self.selectedChildData, let url = selectedChildData.documentDetails?.fileUrl {
            URLSession.shared.dataTask(with: URL(string: url)!) { data, response, error in
                guard let data = data else{
                    return
                }
           
                let fileName = (selectedChildData.contentName ?? "") + "." + (selectedChildData.documentDetails?.fileName?.pathExtension ?? "")
                self.fileURL = FileManager().temporaryDirectory.appendingPathComponent(fileName)
                if let fileUrl = self.fileURL{
                   do{
                        try data.write(to:fileUrl,options: .atomic)
                        
                        if QLPreviewController.canPreview(fileUrl as QLPreviewItem){
                            previewController.currentPreviewItemIndex = 0
                            DispatchQueue.main.async {
                                self.present(previewController, animated: true,completion: nil)
                            }
                           
                        }
                    }catch{
                        print("unsupported file url")
                    }
                    
                }

            }.resume()
        }
    }
    
    //MARK: - PIP Here
    func updatePIPData(){
        if #available(iOS 14.0, *){
            playerViewController.shouldPIPStop = false
            self.appD.pictureInPictureController.startPictureInPicture()
            self.appD.playerBrightness = UIScreen.main.brightness
        }
        self.appD.comingFromMultiDOCAddon = true
        self.appD.comingFromSingleDOCAddon = false
        self.appD.comingFromSingleDetails = false
        self.appD.comingFromMultiDetails = false
        self.appD.comingFromMultiAODAddon = false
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
    func embedMuviPlayer(_ headerCell: PhoenixDocHeaderTableViewCell ) {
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
    
    func fullScreenClosedSetup(){
        self.multipartTableView.contentOffset = CGPoint(x:0.0, y:-20.0)
        self.multipartTableView.isScrollEnabled = true
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.appD.restrictRotation = .portrait
        UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
    }

    func fullScreenStartSetup(){
        self.multipartTableView.contentOffset = CGPoint(x:0.0, y:0.0)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.appD.restrictRotation = .landscapeRight
        UIDevice.current.setValue(UIDeviceOrientation.landscapeRight.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        
        self.multipartTableView.isScrollEnabled = false
        
        DispatchQueue.main.async {
            let section = 0
            if self.multipartTableView.numberOfSections > section,
               self.multipartTableView.numberOfRows(inSection: section) > 0 {
                self.multipartTableView.scrollToRow(at: IndexPath(row: 0, section: section), at: .top, animated: false)
            } else {
                self.multipartTableView.scrollsToTop = true
            }
        }
    }
    
    func showAirPlayAlert() {
        self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE))
    }
}

extension RaidenMultiPartDocumentViewController : UITableViewDelegate, UITableViewDataSource {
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
            }else{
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
    
    //MARK: Header Button Action
    @objc func secHeaderButtonTapped(sender: UIButton) {
        //TODO - Need to show view all controller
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
    
    func setUpSectionHeader(title:String, isButtonShowing: Bool) -> UIView? {
        let headerView = UIView()
        let headerButton = UIButton()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        headerView.addSubview(headerButton)
        headerView.addSubview(headerLabel)
        headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 6, leftConstant: 8, bottomConstant: 6, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        headerLabel.font = UIFont.lblHeader()
        if UIDevice.current.userInterfaceIdiom == .pad{
            headerLabel.font = UIFont.lblHeader().withSize(20)
        }else{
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
        if isButtonShowing == true && self.multipartViewModel.relatedcontent_total_count > self.multipartViewModel.relatedcontent_array_Vod.count {
            headerButton.isHidden = false
        } else {
            headerButton.isHidden = true
        }
        headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
        return headerView
    }
    
    func setViewAllButton(){
            self.viewMoreButton.setTitle("\(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_ALL))", for: .normal)
            self.viewMoreButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            self.viewMoreButton.titleLabel?.font = UIFont.lblBold().withSize(15)
            self.viewMoreButton.isHidden = totalEpisodeCount <= 5
    }


  //(self.seasonDataArray.count < 1) || (self.allowedLevel == 2) self.episodeContentList?.childContent?.count ?? 0 > 5
  //(section == 2 && self.multipartViewModel.castDetails.count > 0) || (section == 3 && self.multipartViewModel.relatedcontent_array_Vod.count > 0)
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if (section == 1) {
          if self.allowedLevel == 2 {
            if self.episodeContentList?.childContent?.count ?? 0 > 5 {
              return 44.0
            } else {
              return 0
            }
          } else {
            if self.seasonDataArray.count >= 1 {
              return 44.0
            } else {
              return 0
            }
          }
        } else if (section == 2 && self.multipartViewModel.castDetails.count > 0) || (section == 3 && self.multipartViewModel.relatedcontent_array_Vod.count > 0) || (section == 4 && self.multipartViewModel.addOnArray.count > 0) {
          return 44.0
        }
        return 0.0
      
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
                if self.multipartViewModel.castDetails.count == 0{
                    return 0
                }
                let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5.5 : 3.5
                let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((16 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
                return (cellWidth * 1.25) + 25
            } else if indexPath.section == 3 {
                if self.multipartViewModel.relatedcontent_array_Vod.count == 0{
                  return 0
                } else {
                    let cellSize = CellSize.shared.getLandscapeCellSize()
                    let height : CGFloat = cellSize.height
                    return height + 15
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
            return self.configDocumentCell(tableView, cellForRowAt: indexPath)
        }
        else if indexPath.section == 2 {
            return self.configCeditCell(tableView, cellForRowAt: indexPath)
        } else if indexPath.section == 3 {
            return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
        }else if indexPath.section == 4 {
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
        
        if indexPath.section == 1 {
              if Reachability.isConnectedToNetwork() == true {
                self.childClick(indexValue: indexPath.row)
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
}

extension RaidenMultiPartDocumentViewController :  PhoenixHeaderCellDelegate, NoInternetConnectionViewDelegate {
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

extension RaidenMultiPartDocumentViewController : RelatedContentDelegate {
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


extension RaidenMultiPartDocumentViewController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        print("# current progress: \(progress)")
        
        if let currentContentIndex = self.episodeContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}){
            let currentIndexPath = IndexPath(row: currentContentIndex, section: 1)
            print("# current progress: \(progress)")
            if let currentCell = multipartTableView.cellForRow(at: currentIndexPath) as? PhoenixDocumentCell{
                self.downloadButton = currentCell.btnDownload
                if progress == 1.0{
                    self.downloadButton.status = .downloaded
                    currentCell.btnDownload.status = .downloaded
                    // self.multipartTableView.reloadRows(at: [currentIndexPath], with: .none)
                    DispatchQueue.main.async {
                        self.multipartTableView.reloadData()
                    }
                }else{
                  print("Download Not Completed ::-----")
                    currentCell.btnDownload.status = .downloading
                }
            }
        }
    }
    
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            print(state)
            if self.multipartViewModel.allTypesDocumentChildList.count > 0{
                self.isDownloadClicked = true
             //   self.multipartViewModel.isDownloadClicked = true
                
                if self.multipartViewModel.seasonNumber == "" && self.allowedLevel == 3 {
                  self.multipartViewModel.seasonNumber = self.seasonDataArray[currentSelectedSeason].contentUuid ?? ""
                    self.multipartViewModel.seasonName = self.seasonDataArray[currentSelectedSeason].contentName ?? ""
                    self.multipartViewModel.seasonPoster = self.seasonDataArray[currentSelectedSeason].posters?.mobileApps?[0].fileUrl ?? ""
                }
                self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: sender.tag, isPlayList: 0)
                self.multipartViewModel.selectedContentUuid = self.multipartViewModel.allTypesDocumentChildList[sender.tag].contentUuid ?? ""
                self.multipartViewModel.downloadContentVideo(allTypesChildList: self.multipartViewModel.allTypesDocumentChildList[sender.tag], index: sender.tag)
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
    
}


extension RaidenMultiPartDocumentViewController : PhoenixMultiPartContentDelegate {
    func childClickAction(indexValue: Int, isAutoPlay: Bool) {
        print()
    }
    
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
    
}

extension RaidenMultiPartDocumentViewController : CastDetailsDelegate {
    func goToCastVC(castDetail: Muvi6APISDK.CastDetails) {
        if self.appD.airplayConnected == true {
            self.showAirPlayAlert()
            return
        }
      let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: nil)
      let viewController : RaidenCastDetailsViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_CASTDETAILS_VC) as! RaidenCastDetailsViewController
      viewController.castDetails = castDetail
      viewController.castUuid = castDetail.castUuid
      viewController.modalPresentationStyle = .fullScreen
      viewController.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(viewController, animated: true)
    }
}

extension RaidenMultiPartDocumentViewController {
    @objc func downloadContentVideo(){
        self.muvi_uniq_id = self.multipartViewModel.selectedContentUuid
            
        if self.isInternetAvailable{
            if (defaults.string(forKey: "Keylogin") != nil){
                self.afterloginDownloadButtonClicked = true
                self.isDownloadClicked = true
                self.afterCheckWifiDownload(index: 0)
            }
            else{
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
                let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
                viewController.mainTabbar = self.tabBarController
                viewController.modalPresentationStyle = .fullScreen
                //viewController.content_types_id = self.muvi_uniq_id
                //viewController.mainPageComing = "no"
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
        
        let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})

        if let downloadInex = currentDownloadIndex{
            let currentDownloadData = CurrentDownloadEntity.fetchData()[downloadInex]
            self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
        }
        else{
            self.multipartViewModel.isDownloadClicked = true
            self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id)
            ProgressIndicator.shared.show()
            return
        }
    }
}

extension RaidenMultiPartDocumentViewController: PhoenixVideoResolutionDelegate, PhoenixAmbienceMenuClickDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        if (resolution != nil && videoData != nil){
            self.multipartViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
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

extension RaidenMultiPartDocumentViewController : AudioMenuSelectionAction, AudioMenuListActionDelegate {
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
        } else if menuType == 3 && self.appD.targetName == Target.Chilling{
            
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
            viewController.ambienceMenuFrom = .detailPage
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
            
        } else {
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


extension RaidenMultiPartDocumentViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        
        return fileURL! as QLPreviewItem
    }
}

extension RaidenMultiPartDocumentViewController:RaidenDocumentViewAllDelegate{
    func goToMultipartDocumentPage(indexValue: Int) {
        self.childClick(indexValue: indexValue)
    }
    
}

extension RaidenMultiPartDocumentViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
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

//MARK: - Video Player Delegate
extension RaidenMultiPartDocumentViewController : PlayerDelegate {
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
         
      }
      self.multipartTableView.reloadData()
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

extension RaidenMultiPartDocumentViewController:RaidenAddOnContentDelegate{
    func contentClicked(addOnDetails: AddOnList?){
        ProgressIndicator.shared.show()
        self.addOnTapped = true
        self.multipartViewModel.addOnTapped = true
        self.addOnList = addOnDetails
        
        //Do not hide audio mini player when doc content is tapped
        if addOnDetails?.mediaType == 3 {
            self.fromAddOn = true
        }
        self.previewDoc(UIButton())
    }
    
    func openVideoPlayer(addOnDetails:AddOnList?)
    {
        stopCurrentPlayer()

        self.playerViewController.playerView.isHidden = false
        if !(self.appD.pictureInPictureController?.delegate is RaidenPlayerViewController){
            if self.appD.isExpPictureInPicture {
                playerViewController.setupPictureInPicture()
            } else {
                if self.appD.pictureInPictureController != nil {
                    self.appD.pictureInPictureController = nil
                }
            }
        }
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
                if QLPreviewController.canPreview(self.fileURL! as QLPreviewItem){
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
                self.fileURL = FileManager().temporaryDirectory.appendingPathComponent(fileName)
            
                if let fileUrl = self.fileURL{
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

//MARK: - Share
extension RaidenMultiPartDocumentViewController {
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
          if let contentData = ParentContentList {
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
            if let contentData = ParentContentList {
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
   
    func setDeeplinkData(isparent: Int, contentlevel: Int, allowedlevel: Int, parentdata: ParentContentList?, childdata: ContentList?, seasondata: ContentList?) {
        var selectedcontentuuid = ""
        var selectedseasonuuid = ""
        var selectedparentuuid = ""
        var contentlevelIndx = "0"
        var contentStructureUuid = parentdata?.structureUuid
        
        if isparent == 1 {
            let contentData = parentdata
           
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
                contentStructureUuid = seasondata?.structureUuid
                contentlevelIndx = "1"
            }
            
            DispatchQueue.main.async {
//                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
//                    self.gotoLoginPage()
//                    return
//                }
                
                ProgressIndicator.shared.show()
                
                let deeplinkData = Deeplink(contentUuid: selectedcontentuuid,
                                            rootParentUuid: selectedparentuuid,
                                            seasonUuid: selectedseasonuuid,
                                            structureUuid: contentStructureUuid,
                                            isParent: "\(isparent)",
                                            contentLevel: contentlevelIndx,
                                            contentAssetType: "6",
                                            isPlaylist: "0",
                                            contentCreatedBy: contentData?.contentCreatedBy,
                                            maturityRating: "\(contentData?.maturityRating ?? 0)",
                                            userType: contentData?.userType,
                                            contentName: contentData?.contentName,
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
//                if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
//                    self.gotoLoginPage()
//                    return
//                }
                
                ProgressIndicator.shared.show()
                
                let deeplinkData = Deeplink(contentUuid: selectedcontentuuid,
                                            rootParentUuid: selectedparentuuid,
                                            seasonUuid: selectedseasonuuid,
                                            structureUuid: contentData?.structureUuid,
                                            isParent: "\(isparent)",
                                            contentLevel: contentlevelIndx,
                                            contentAssetType: "6",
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
