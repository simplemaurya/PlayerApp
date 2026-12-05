//
//  HomePageViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 13/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import Muvi6APISDK

class HomePageViewModel{
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var featureSectionCount: Int = 0
    var perPage = 10
    var currentPage = 1
    var numPages = 0
    
    //Page For Category
    var catPerPage = 10
    var catCurrPage = 1
    var catNumPages = 0
    var categoryDataCount : Int = 0
    var catPerPageContent = 18
    var isCategoryParent = 0
    var catPageContent = 1

    //Page For Category with SubCategory
    var subCategoryDataCount : Int = 0
    var subCategoryContentListCount : Int = 0
    var subCatPerPage = 5
    var subCatCurrPage = 1
    var subCatNumPages = 0
    var subCatPageContent = 1
    
    
    var featureSectionData = [FeatureContentListModel]()
    var partnerDetailArr = [ContentPartnerModel]()
    var alertUtility = AlertUtility()
    var User_id:String!
    var PPVData: PPVCheckModel?
    var content_types_id:String!
    //sub menu
    var myList :[String] = []
    var myPermalinkList :[String] = []
    var sectionArray:[String] = []
    var subMenuTitle :[String] = []
    var subMenuPermalink :[String] = []
    var subMenuTitleMain = [[String]]()
    var subMenuPermalinkMain = [[String]]()
    var lang = ""
    var objectC = Controller()
    var sectionId = [String]()
    var sectionList = [String]()
    var totalContent = [String]()
    var mainArray = [[ContentData]]()
    var willStop: Bool = false
    var sectionOffSet = 1
    let apiQueue = OperationQueue()
    var movie_stream_uniq_id:String!
    var movie_id:String!
    var movie_stream_id:String!
    var ppv_plan_id:String!
    var full_movie:String!
    var genre:String = ""
    var release_date:String!
    var isInternetAvailable: Bool = false
    var story:String!
    
    var isUserSubscribed: Bool?
    var video_type:String = ""
    var isAuthorized = 0
    var showPaymentPageAlert = true
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var playerInput:[PlayerVCInputData] = [PlayerVCInputData]()
    var videoData:MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    var movieUrl:String!
    var actualUrl:URL!
    var searchComeing:String! = "no"
    var poster = ""
    var banner = ""
    var season_id = ""
    var castData: ChromcastOutputModel?
    var activeCasting = false
    var chromeSeason = ""
    var episodeNumber = ""
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var ip:String!
    var name = ""
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    var actionToPerform = ""
    var bannerText = [String]()
    var video_card_enabled = 0
    var refreshControll : UIRefreshControl = UIRefreshControl()
    var controler = Muvi6ApiController()
    var buttonType = [Int]()
    var firstBannerText = [String]()
    var textOfButtonOnBanner = [String]()
    var chromecastTimer:Timer!
    var timer:Timer!
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    var remoteClient:GCKRemoteMediaClient!
    var mediaData:String!
    var googleCastButto:GCKUICastButton!
    var mediaInformation: GCKMediaInformation?
    var castToSwitchButton:UIButton!
    //Audio Content
    var audioCastName : String = ""
    var endChildName:String = ""
    var endChildPoster:String = ""
    var endChildBanner: String = ""
    var muvi_uniq_id:String!
    var Isparent = ""
    var rootParentUuid = ""
    var contentParentUuid = ""
    var selectedContentUuid = ""
    var contentName = ""
    var structureUuid = ""
    var vc: UIViewController!
    
    //Category List Data
    var categoryList : [CategoriesListData] = [CategoriesListData]()
    var categoryNameArray: [String] = ["All"]
    
    //Category Wise Content List
    var categorywiseContentResponse: CategoryContentListOutputResponse?
    var categoryContentList: [ContentList] = [ContentList]()
    var categoryContents : [ContentList] = [ContentList]() {
        didSet {
            if self.categoryContents.count != 0{
                self.reloadTableview?(true)
            }
        }
    }
    var allQueueAudioContents: [ContentList] = [ContentList]()
    
    //MARK: - Call Backs
    // ==== Call Backs For Home VC ====
    var reloadTableview: ((Bool) -> ())?
    var shimmeringEffect: ((Bool) -> ())?
    var endRefreshing: ((Bool) -> ())?
    var finishInfiniteScroll: ((Bool) -> ())?
    var showAlert: ((String) -> ())?
    var sendTopaymentPage: ((String,String) -> ())?
    var makeToast: ((String) -> ())?
    var noInternet: ((Bool) -> ())?
    var gotoYoutubePlayer: ((Bool) -> ())?
    var gotoHtmlPlayer: ((Bool) -> ())?
    var gotoPlayerViewController: ((Bool,MuviPlayerModel,Int) -> ())?
    var setNotificationCount: ((Int) -> ())?
    var reloadCategoryCollectionView: ((Bool)-> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var showNoContentData: ((Bool)->())?
    var showCollectionView: ((Bool)-> ())?
    var showTableView : ((Bool)-> ())?
    var goToLoginPage: ((Bool) -> ())?
    var showAudioMiniView: ((Bool, ContentList?, AudioPlayerModel?, AudioAdInfo?)-> ())?
    var showDefalutAlertController: ((UIAlertController) -> ())?
    var sendToPaymentViewController: ((String)-> ())?
    
    var isDownloadClicked = false
    var aodEndLevelChildDetails = ContentList()
    var aodEndLevelBannerChildDetails = BannerContentModel()
    var contentLevel = Int()
    
   var categoryUUIDs: [String] = []
   var audioContentDetails = ContentList()
  
   var recentWatchFeatureSectionId = "c4e7b1b053b446839393d3413ead8978"
   var fromShorts = false
  
    // =========== Content Related, Notifications, Language Translate, Menus, Sections APIs All Start ==================
    
    //1. MARK: - Get Content List
    func contentList(refreshControllIsrefreshing:Bool) {
        
        self.shimmeringEffect?(true)

        // Getting data from cache
        let apiName = "\(CacheOperation.cacheAPIName.FeatureContentsList.value)"
        if CacheData.hasCacheData(with: apiName) && (self.currentPage == 1),
           let featureContentsListResp = CacheController.shared.getFeatureContentsListCacheData() {
            self.reloadingFeatureContent(featureContentsListOutput: featureContentsListResp, isCache: true)
            self.shimmeringEffect?(false)
        }
        
        if Reachability.isConnectedToNetwork() == true {

            if featureSectionCount > 0 {
              if (self.currentPage > Int(ceil((Double(self.featureSectionCount)/Double(self.perPage))))) {
                  self.finishInfiniteScroll?(true)
                  self.shimmeringEffect?(false)
                  self.endRefreshing?(true)
                  return
              }
            }
            if let con = UserDefaults.standard.string(forKey: "Keylogin")
            {
                self.User_id = UserDefaults.standard.string(forKey: "id")
            }else{
                self.User_id = ""
            }
            
            self.endRefreshing?(true)
            //============
            ApiGateway.shared.getFeatureContentsList(isMiniFeature: 0, page: currentPage, perPage: perPage) { (output, page, error) in
                self.endRefreshing?(true)
                self.finishInfiniteScroll?(true)
                if let output = output {
                    self.featureSectionCount = output.featuredContentList?.pageInfo?.totalCount ?? 0
                    //=========
                    var featureContentArr: [FeatureContentListModel] = (output.featuredContentList?.featuredContentList?.map({
                      let recentWatch = $0.featureCriteriaUuid == self.recentWatchFeatureSectionId
                        return FeatureContentListModel(featureSectionName: $0.featureSectionName, featureSectionType: $0.featureSectionType, featureSectionUuid: $0.featureSectionUuid, sectionContentList: $0.sectionContentList, cellSize: .zero, isMiniFeature: $0.isMiniFeature,isRecentWatchSection: recentWatch,showRanking: $0.showRanking, featureCriteriaUuid: $0.featureCriteriaUuid)
                    }))!
                    //calculate 1st content width/height
                    self.getContentSize(of: &featureContentArr)
                    if page == 1 {
                        for i in 0..<featureContentArr.count {
                            ImageSize.saveImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)", size: featureContentArr[i].cellSize)
                        }
                        self.featureSectionData.removeAll()
                        self.currentPage = 1
                    }
                  if page == self.currentPage {
                    self.featureSectionData.append(contentsOf: featureContentArr)
                    self.currentPage += 1
                    self.shimmeringEffect?(false)
                    self.reloadTableview?(true)
                    self.finishInfiniteScroll?(true)
                  }
                } else {
                  self.shimmeringEffect?(false)
                  self.reloadTableview?(true)
                  self.finishInfiniteScroll?(true)
                }
            }
            self.finishInfiniteScroll?(true)
            self.endRefreshing?(true)
        } else{
            //Show The No Internet Page\
            self.shimmeringEffect?(false)
            self.finishInfiniteScroll?(true)
            self.endRefreshing?(true)
            self.noInternet?(true)
        }
    }
    
    func isItemInPartnerPortalSection(_ contentList: [ContentList]) -> Bool {
        return contentList.filter({ $0.userType == UDKey.ROLE_PARTNER }).count > 0
    }
    
    //2. MARK: - Get Content Size
    func getContentSize(of featureContentList: inout [FeatureContentListModel]) {
        for index in 0..<featureContentList.count {
            let isMiniFeature = featureContentList[index].isMiniFeature
            let isRecentWatch = featureContentList[index].featureCriteriaUuid == self.recentWatchFeatureSectionId
            if let contentList = featureContentList[index].sectionContentList?.contentList{
                if contentList.count > 0{
                    let urlString = featureContentList[index].sectionContentList?.contentList?[0].posters?.mobileApps?[0].fileUrl ?? ""
                    
                    if urlString == "" {
                      featureContentList[index].cellSize = (MuviTemplate.shared.activeTemplate == .Phoenix || isMiniFeature == 1) ? CellSize.shared.getPortrateCellSize(forShorts:fromShorts) : CellSize.shared.getLandscapeCellSize(forShorts:fromShorts)
                      if isRecentWatch
                      {
                        featureContentList[index].cellSize = CGSize(width: featureContentList[index].cellSize.width, height: featureContentList[index].cellSize.height+50)
                      }
                    } else {
                            featureContentList[index].cellSize = (MuviTemplate.shared.activeTemplate == .Phoenix || isMiniFeature == 1) ? CellSize.shared.getPortrateCellSize(forShorts:fromShorts) : CellSize.shared.getLandscapeCellSize(forShorts:fromShorts)
                      if isRecentWatch
                      {
                        featureContentList[index].cellSize = CGSize(width: featureContentList[index].cellSize.width, height: featureContentList[index].cellSize.height+50)
                      }
                    }

                }else{
                  featureContentList[index].cellSize = (MuviTemplate.shared.activeTemplate == .Phoenix || isMiniFeature == 1) ? CellSize.shared.getPortrateCellSize(forShorts:fromShorts) : CellSize.shared.getLandscapeCellSize(forShorts:fromShorts)
                }
            }else{
              featureContentList[index].cellSize = (MuviTemplate.shared.activeTemplate == .Phoenix || isMiniFeature == 1) ? CellSize.shared.getPortrateCellSize(forShorts:fromShorts) : CellSize.shared.getLandscapeCellSize(forShorts:fromShorts)
            }
        }
    }
    
    
    //3. MARK: - Get Menu List
    func getMenuList() {
        //==========
        return
        let appMenuInput = AppMenuInput(languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "", outputString: DataModel.appMenu)
        ApiGateway.shared.getAppMenu(input: appMenuInput) { output, error in
            if let output = output {
                DispatchQueue.main.async {
                    self.myList = [String]()
                    self.myPermalinkList = [String]()
                    self.appD.myList.removeAll()
                    self.appD.myPermalinkList.removeAll()
                    self.appD.myList =  [String]()
                    self.appD.mylists.removeAll()
                    self.appD.mylists = [String]()
                    self.appD.myPermalinkList = [String]()
                    self.appD.footer_menuDis = [String]()
                    self.appD.footer_menuPer = [String]()
                    self.appD.subMenuTitleMain.removeAll()
                    self.appD.subMenuPermalinkMain.removeAll()
                    self.appD.footer_menuDis.removeAll()
                    self.appD.footer_menuPer.removeAll()
                    self.appD.staticPage.removeAll()
                    self.appD.staticPage_permalink.removeAll()
                    self.appD.staticPage_link_type.removeAll()
                    self.appD.settingPage_permalink.removeAll()
                    self.appD.settingPage.removeAll()
                    guard let myBoard = output.data else {
                        return
                    }
                    for index:Int in 0  ..< myBoard.count {
                        let lojson = myBoard[index]
                        if lojson.linkType == 0 || (lojson.linkType == 3 && (lojson.permalink == "faqs" || lojson.permalink == "blog" || lojson.permalink == "muvikart" || lojson.permalink == "playout")) {
                            
                            self.myPermalinkList.append(lojson.permalink ?? "")
                            self.myList.append(lojson.title ?? "")
                            self.appD.staticPage_link_type.append(String(describing: lojson.linkType))
                            if lojson.child != nil {
                                guard var childPart = lojson.child else {
                                    return
                                }
                                self.subMenuTitle.removeAll()
                                self.subMenuPermalink.removeAll()
                                if childPart.count > 0{
                                    for index:Int in 0 ..< childPart.count
                                    {
                                        let submenu = childPart[index]
                                        if submenu.linkType == 0{
                                            self.subMenuTitle.append(submenu.title ?? "")
                                            self.subMenuPermalink.append(submenu.permalink ?? "")
                                        }
                                    }
                                    self.appD.subMenuTitleMain.append(self.subMenuTitle)
                                    self.appD.subMenuPermalinkMain.append(self.subMenuPermalink)
                                }
                                else{
                                    let arr:[String] = [String]()
                                    self.appD.subMenuTitleMain.append(arr)
                                    self.appD.subMenuPermalinkMain.append(arr)
                                }
                            }
                            else{
                                self.appD.subMenuTitle = []
                                self.appD.subMenuPermalink = []
                                self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                                self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            }
                        }else if lojson.linkType == 1 || lojson.linkType == 2  {
                            
                            if((lojson.permalink ?? "").contains("about-us") || (lojson.permalink ?? "").contains("terms")){
                                
                                self.appD.settingPage_permalink.append(lojson.permalink ?? "")
                                self.appD.settingPage.append(lojson.title ?? "")
                                
                            }
                            else{
                                self.appD.staticPage_permalink.append(lojson.permalink ?? "")
                                self.appD.staticPage.append(lojson.title ?? "")
                                self.appD.footer_menuPer.append(String(describing: lojson.linkType))
                                self.appD.subMenuTitle = []
                                self.appD.subMenuPermalink = []
                                self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                                self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            }
                            
                        }
                        
                    }
                    if UserDefaults.standard.string(forKey: "Keylogin") != nil
                    {
                        self.appD.mylists.append(contentsOf: self.myList)
                        self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                        self.appD.myList.append(contentsOf: self.myList)
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                    }
                    else
                    {
                        self.appD.mylists.append(contentsOf: self.myList)
                        self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                        self.appD.myList.append(contentsOf: self.myList)
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                        
                    }
                }
                
            } else if let _ = error {
                ProgressIndicator.shared.hide()
            }
        }
    }
    //MARK: - Get Language Translate
    /// getLangTranslate : For Getting the Language Choose Option
    /// - Retuns: Void
    /// getLangTranslate : Function for Language Translate
    /// - Returns: Void
    func getLangTranslate(){
        
        _ = UserDefaults.standard
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.lang = c
        }
        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
            _ = Storage.retrieve("textTranslation\(self.lang)App.json", from: .caches, as: Data())
        }
        else {
            self.objectC.langTextPost(params: ["authToken": self.appD.authToken, "lang_code": self.lang], url: self.appD.appBaseUrl + "textTranslation") {
                (succeeded: Bool, msg: String) -> () in
                
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    if(!succeeded){
//                        self.showAlert?(UDConstant.getLangString(language: Language.NO_INTERNET_CONNECTION))
                        
                    }
                    else
                    {
                        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
                            Storage.remove("textTranslation\(self.lang)App.json", from: .caches)
                        }
                        if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                            Storage.addObject(Data(), to: .caches, as: "textTranslation\(self.lang)App.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                        }
                    }
                    
                })
            }
        }
    }
    
    
    //MARK: - Get Section List
    /// getSectionList : For getting sectionList
    /// - Returns: Void
    func getSectionList(){
        sectionId = [String]()
        sectionList = [String]()
        totalContent = [String]()
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.appD.lang = c
            print("Default Language:-\(c)")
        }
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.User_id = UserDefaults.standard.string(forKey: "id")
        }else{
            self.User_id = ""
        }
        
        self.mainArray.removeAll()
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        UserDefaults.standard.removeObject(forKey: "sectionId")
        UserDefaults.standard.removeObject(forKey: "sectionList")
        UserDefaults.standard.removeObject(forKey: "totalContent")
        Storage.clear(.caches)
        //self.myCollectionView.reloadData()
        self.willStop = false
        self.sectionOffSet = 1
        
        let op1 = BlockOperation {
            self.getMenuList()
        }
        let op2 = BlockOperation {
            self.getLanguageTranslate()
        }
        apiQueue.addOperation(op1)
        apiQueue.addOperation(op2)
        
//        self.navigationItem.rightBarButtonItem?.isEnabled = true
        
    }
    
    //MARK: - Get Notification List
    /// getNoOfunreadNotification : function for number of Notification
    /// - Returns: Void
    func getNoOfunreadNotification(){
        let deviceID = self.objectC.getUniqueDeviceIdentifierAsString()
        self.objectC.noticount(params: ["authToken": (self.appD.authToken),"device_id": deviceID,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: (self.appD.appBaseUrl) + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    
                }
                else
                {
                    var count = 0
                    
                    count = UserDefaults.standard.integer(forKey: "countt")
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
                        count = 0
                    }
                    //count = count + con
                    
                    self.setNotificationCount?(count)
                    
                }
                
            })
        }
    }
    
    //MARK: - Feature Section Append for Cache Data
    func reloadingFeatureContent(featureContentsListOutput: FeatureContentsListOutputResponse, isCache: Bool = false) {
        self.shimmeringEffect?(true)
        self.categoryContents.removeAll()
        self.featureSectionData.removeAll()
        
        var featureContentArr: [FeatureContentListModel] = featureContentsListOutput.featuredContentList?.featuredContentList?.map({
          let recentWatch = $0.featureCriteriaUuid == self.recentWatchFeatureSectionId
            return FeatureContentListModel(featureSectionName: $0.featureSectionName, featureSectionType: $0.featureSectionType, featureSectionUuid: $0.featureSectionUuid, sectionContentList: $0.sectionContentList, cellSize: CGSize.zero, isMiniFeature: $0.isMiniFeature,isRecentWatchSection: recentWatch,showRanking: $0.showRanking,  featureCriteriaUuid: $0.featureCriteriaUuid)
        }) ?? [FeatureContentListModel]()
        if isCache {
            for i in 0..<featureContentArr.count {
                featureContentArr[i].cellSize = ImageSize.getImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)")
            }
            
        } else {
            //calculate 1st content width/height
            self.getContentSize(of: &featureContentArr)
            
            for i in 0..<featureContentArr.count {
                ImageSize.saveImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)", size: featureContentArr[i].cellSize)
            }
        }
        self.featureSectionData.append(contentsOf: featureContentArr)
        self.finishInfiniteScroll?(true)
        self.endRefreshing?(true)
        self.reloadTableview?(true)
        //Hide the Shimmer after 1.5 sec.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
          self.shimmeringEffect?(false)
        }
    }


    
    /// getLanguageTranslate : For Getting the Language Choose Option
    /// - Retuns: Void
    /// getLanguageTranslate : Function for Language Translate
    /// - Returns: Void
    func getLanguageTranslate(){
        
        _ = UserDefaults.standard
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.lang = c
        }
        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
            _ = Storage.retrieve("textTranslation\(self.lang)App.json", from: .caches, as: Data())
        }
        else {
            self.objectC.langTextPost(params: ["authToken": self.appD.authToken, "lang_code": self.lang], url: self.appD.appBaseUrl + "textTranslation") {
                (succeeded: Bool, msg: String) -> () in
                
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    if(!succeeded){
                        //    alert.show()
                        
                        
                    }
                    else
                    {
                        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
                            Storage.remove("textTranslation\(self.lang)App.json", from: .caches)
                        }
                        if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                            Storage.addObject(Data(), to: .caches, as: "textTranslation\(self.lang)App.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                        }
                        //                        let op3 = BlockOperation {
                        ////                            self.contentList()
                        //                        }
                        //                        self.apiQueue.addOperation(op3)
                        
                    }
                    
                })
            }
        }
        
    }
    
    func updateTableRefreshing(_ isCompleted: Bool) {
        self.endRefreshing?(isCompleted)
        self.finishInfiniteScroll?(isCompleted)
    }
    
    //MARK: - Get CategoryWise Content List
    func getCategoryWiseContentList(categoryUuid: String, refreshControllIsrefreshing: Bool){
        
        self.shimmeringEffect?(true)

        let apiName = "\(CacheOperation.cacheAPIName.categoryWiseContentList.value + "/id=" + categoryUuid)"
        print("Dheeraj ==> categoryUuid ", categoryUuid)
        
        if self.appD.ThanthiLiveTvCategoryUUID == categoryUuid && self.appD.targetName == Target.ThanthiOne {
           
        } else {
            if CacheData.hasCacheData(with: apiName)
                && ((self.subCategoryDataCount > 0 ? self.catCurrPage : self.catPageContent) == 1),
               let featureContentsListResp = CacheController.shared.getCategoryWiseContentListCacheData(categoryUuid: categoryUuid) {
                self.setFeatureSectionCategoryData(categoryResponse: featureContentsListResp, isForCaching: true)
                self.shimmeringEffect?(false)
            }
        }
        
        if Reachability.isConnectedToNetwork() == true {
            
            if self.subCategoryDataCount > 0 {
                // page++
                if self.catCurrPage != 1
                    && (((self.catCurrPage-1) * self.catPerPage) >= self.subCategoryDataCount) {
                    self.updateTableRefreshing(true)
                    return
                }

            } else {
                // page_content++
                if self.catPageContent != 1
                    && (((self.catPageContent-1) * self.catPerPageContent) >= self.categoryDataCount) {
                    self.updateTableRefreshing(true)
                    return
                }

            }
            
            ApiGateway.shared.getCategoryWiseContentList(page: catCurrPage, perPage: catPerPage, categoryUuid: categoryUuid, pageContent: catPageContent, perPageContent: catPerPageContent) { (output, error) in
                
                self.updateTableRefreshing(true)
                
                if let output = output {
                    if output.data?.categoryContentList?.categories?[0].categoryContentList?.contentList?.count ?? 0 == 0{
                        self.shimmeringEffect?(false)
                        self.showNoContentData?(true)
                      return
                    }
                    let LiveTvID = output.data?.categoryContentList?.categories?[0].categoryContentList?.contentList?[0]
                    print("\(LiveTvID)")
                   
                    
                    if self.appD.targetName == Target.ThanthiOne && self.appD.ThanthiOneLiveTvUUID == LiveTvID?.contentUuid {
                        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
                        viewController.permalink = LiveTvID?.contentUuid ?? ""
                        viewController.name = LiveTvID?.contentName ?? ""
                        viewController.poster = LiveTvID?.posters?.mobileApps?[0].fileUrl ?? ""
                        viewController.videoUrl = LiveTvID?.videoDetails?.fileUrl ?? ""
                        viewController.hidesBottomBarWhenPushed = true
                        viewController.isComingFromSettings = true
                        viewController.isLiveTv = true
                        self.vc.navigationController?.pushViewController(viewController, animated: true)
                    } else {
                        self.categoryDataCount = output.data?.categoryContentList?.categories?[0].categoryContentList?.pageInfo?.totalCount ?? 0
                        self.subCategoryDataCount = output.data?.categoryContentList?.categories?[0].subcategories?.pageInfo?.totalCount ?? 0
                        if self.catCurrPage == 1 {
                            self.featureSectionData.removeAll()
                        }
                        if self.catPageContent == 1 {
                            self.categoryContents.removeAll()
                        }
                        
                        if self.subCategoryDataCount > 0 {
                            self.catCurrPage += 1
                        } else {
                            self.catPageContent += 1
                        }
                        self.setFeatureSectionCategoryData(categoryResponse: output)
                        self.shimmeringEffect?(false)
                        self.finishInfiniteScroll?(true)
                        self.endRefreshing?(true)
                    }
                } else {
                    self.shimmeringEffect?(false)
                    self.updateTableRefreshing(true)
                    print("Category Error: \(error)")
                }
            }
        } else {
            self.shimmeringEffect?(false)
            self.updateTableRefreshing(true)
            self.noInternet?(true)
        }
    }

    //MARK: - Set Feature Section Data
    func setFeatureSectionCategoryData(categoryResponse: CategoryContentListOutputResponse, isForCaching: Bool = false){
        if let data = categoryResponse.data?.categoryContentList?.categories?[0].subcategories?.subcategoryList {
            if data.count == 0 && self.featureSectionData.count == 0{
                if let categoryContent = categoryResponse.data?.categoryContentList?.categories?[0].categoryContentList?.contentList {
                    if categoryContent.count == 0 {
                        //Show No Content
                        self.showNoContentData?(true)
                    } else {
                        if isForCaching { self.categoryContents.removeAll() }
                        self.categoryContents.append(contentsOf: categoryContent)
                    }
                }
                self.showCollectionView?(true)
            } else {
                if isForCaching { self.featureSectionData.removeAll() }
                for data in data {
                    self.featureSectionData.append(FeatureContentListModel(featureSectionName: data.categoryName ?? "", featureSectionType: nil, featureSectionUuid: data.categoryUuid ?? "", sectionContentList: data.subcategoryContentList, cellSize: .zero))
                }
                self.getContentSize(of: &featureSectionData)
               
            }
            self.shimmeringEffect?(false)
            self.reloadTableview?(true)
        } else {
          self.showNoContentData?(true)
          self.reloadTableview?(true)
          self.shimmeringEffect?(false)
        }
    }
    
    //MARK: - Get Categories List
    func getCategoriesList(limit: Int = 100) {
        if Reachability.isConnectedToNetwork() {
            ApiGateway.shared.getCategoryList(page: 1, perPage: limit) { (output, error) in
                if let output = output {
                    self.getCategoryListOutput(categoryOutputResponse: output)
                    
                    //Category UUID for LIVE TV
                    if let categoryList = output.data?.categoryList?.categoryList{
                        let firstCategory = categoryList.filter({ $0.categoryName == "Live TV"})
                        if firstCategory.count > 0 {
                            if let uuid = firstCategory[0].categoryUuid {
                                UserDefaults.standard.set(uuid, forKey: "live_tv")
                                print("Live TV UUID :::: \(uuid)")
                            }
                        }
                    }
                    
                } else {
                    print("Error: \(String(describing: error))")
                }
            }
        } else {
            self.noInternet?(true)
        }
    }

    
    func getCategoryListOutput(categoryOutputResponse: CategoriesListOutputResponse){
        if var data = categoryOutputResponse.data?.categoryList?.categoryList {
            
            //Remove category with name : Mini/Minis
            if let alldata = data.indices.filter({ data[$0].isMini == true}).first { ///{ data[$0].categoryName == "Mini"}
                data.remove(at: alldata)
            }
            if self.targetName == "Starrrt App",
                let prescriptionCategory = data.filter({ $0.categoryName == "Prescriptions" }).first {
                self.categoryList.append(prescriptionCategory)
                data.removeAll(where: {$0.categoryName == prescriptionCategory.categoryName})
            }
            
            self.categoryList.append(contentsOf: self.targetName == "Starrrt App" ? data.reversed() : data)
            for categoryName in self.categoryList {
                if targetName == "Chilling" && categoryName.categoryName ?? "" == "Ambience Only"{
                    self.appD.chillingAmbienceListCatUuid = categoryName.categoryUuid ?? ""
                }else{
                 
                    self.categoryNameArray.append(categoryName.categoryName ?? "")
                }
               
            }
            self.reloadCategoryCollectionView?(true)
        }
    }
    
    
    // =========== Content Related, Notifications, Language Translate, Menus, Sections APIs All End ==================
    
    func playEndLevelChild(content: BannerContentModel){
        self.aodEndLevelBannerChildDetails = content
        self.getContentParentsDetailsForBannerContent(content)
        let contentUuid = content.contentUuid ?? ""
        self.content_types_id = String(describing: content.contentAssetType)
        self.muvi_uniq_id = content.contentUuid ?? ""
        self.endChildName = content.contentName ?? ""

        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1"{
            self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid ?? "")
            return
        } else {
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
            {
                DispatchQueue.main.async {
                    self.showActivityIndicator?(true)
                    self.checkPPVSubscriptionForEndChild(contentUuid:  self.muvi_uniq_id)
                    return
                }
            } else {
                self.goToLoginPage?(true)
            }
        }
    }
    
    //MARK: - Video, Audio, Payment Realted All APIS
    //=========== Video, Audio, Payment Realted All APIS and Methods Start ========================
    
    //1. MARK: - Play End Level Child
    func playEndLevelChild(content: ContentList, fromdeeplink: Bool = false){
        self.aodEndLevelChildDetails = content
        self.getContentParentsDetails([content])
        let contentUuid = content.contentUuid ?? ""
        self.content_types_id = String(describing: content.contentAssetType)
        self.muvi_uniq_id = content.contentUuid ?? ""
        self.endChildName = content.contentName ?? ""
        self.endChildPoster = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.endChildBanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioCastName = ""
        self.audioContentDetails = content
      
        //Categories
        let combinedCategories: [String] = content.categories?.compactMap { $0.categoryUuid } ?? []
        self.categoryUUIDs = combinedCategories
      
        if let castDetails = content.castDetails {
            self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
            self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
        }
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || (!appD.loginRequiredFreeContent && content.isFreeContent ?? false){
            self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid ?? "")
            return
        } else {
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
            {
                if content.isFreeContent ?? false{
                    self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid ?? "")
                    return
                }
                DispatchQueue.main.async {
                    self.showActivityIndicator?(true)
                    self.checkPPVSubscriptionForEndChild(contentUuid:  self.muvi_uniq_id)
                    return
                }
            } else {
                if fromdeeplink {
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"deeplink_observer"), object: self, userInfo: nil)
                }
                else {
                    self.goToLoginPage?(true)
                }
            }
        }
    }
    
    
    func getAllRelatedAudioContentLists(contentUuid: String, parentUuid: String, completion: @escaping (Bool) -> Void){
        guard !parentUuid.isEmpty else {
            completion(false)
            return
        }
        
        guard Reachability.isConnectedToNetwork() else {
            self.noInternet?(true)
            completion(false)
            return
        }
        
        self.showActivityIndicator?(true)
        var allChildContent: [ContentList] = []
        var filteredChildContent: [ContentList] = []
        let dispatchGroup = DispatchGroup()
        var totalCount = 0
        var fetchedPages = Set<Int>()
        
        func fetchPage(page: Int) {
            guard !fetchedPages.contains(page) else {
                print("⚠️ Page \(page) already fetched, skipping")
                return
            }
            fetchedPages.insert(page)
            
            print("📄 Fetching page \(page)...")
            
            dispatchGroup.enter()
            
            ApiGateway.shared.getAllChildContentList(parentUuid: parentUuid, page: page) { output, response, currentPage, error in
                defer { dispatchGroup.leave() }
                
                if let error = error {
                    print("❌ API Error on page \(page): \(error.localizedDescription)")
                    return
                }
                
                if let output = output, let childList = output.childList?.childList?.childContent {
                    print("✅ Page \(page) fetched with \(childList.count) contents")
                    allChildContent.append(contentsOf: childList)
                    let filteredContents = childList.filter { $0.audioDetails?.fileUrl?.isEmpty == false }
                    filteredChildContent.append(contentsOf: filteredContents)
                } else {
                    print("⚠️ Page \(page) returned empty child list")
                }
                
                if totalCount == 0, let fetchedTotalCount = output?.childList?.pageInfo?.totalCount {
                    totalCount = fetchedTotalCount
                    print("🔢 Total content count: \(totalCount)")
                }
                
                print("📊 Current fetched count: \(allChildContent.count) / \(totalCount)")
                
                // Fetch next page only if needed
                if allChildContent.count < totalCount {
                    fetchPage(page: page + 1)
                }
            }
        }
        
        // Start fetching from page 1
        fetchPage(page: 1)
        
        dispatchGroup.notify(queue: .main) {
            if filteredChildContent.isEmpty {
                print("⚠️ No content fetched, returning nil.")
                completion(false)
                return
            }
            self.showActivityIndicator?(false)
            self.allQueueAudioContents = filteredChildContent
            print("✅ Successfully fetched \(filteredChildContent.count) contents.")
            completion(true)
        }
    }
    
    
    //2. MARK: - This function is used to check for PPV Subscription.
    func checkPPVSubscriptionForEndChild(contentUuid: String){
        if Reachability.isConnectedToNetwork() == true {
            var user_id = ""
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            } else {
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                }
                else{
                    return
                }
            }

            self.showActivityIndicator?(true)
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN") { output, error in
                DispatchQueue.main.async {
                    self.showActivityIndicator?(false)
                    if let output = output {
                        let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                        if isAuthorized == 1 {
                            self.getVideoDetailsForEndChild("", "")
                        } else if isAuthorized == 0 || isAuthorized == 2 {
                            let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                            self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                        }
                    } else if let error = error {
                        self.showActivityIndicator?(false)
                        self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                    }
                }
            }
        } else {
            self.showActivityIndicator?(false)
            self.noInternet?(true)
        }
        
    }
    
    //3. MARK: - Get subscription details
    func isSubscriptionEnable(monetizationMethods : [MonetizationMethods]?){
        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
        let isSubscriptionEnableInput = SubscriptionEnabledInput.init(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.isSubscriptionEnabled)
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        self.showActivityIndicator?(true)
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let response = response {
                    let subscriptionData = response.value(forKey: "data") as? NSDictionary
                    let isSubscriptionEnabledData = subscriptionData?.value(forKey: "isSubscriptionEnabled") as? NSDictionary
                    self.isUserSubscribed = isSubscriptionEnabledData?.value(forKey: "is_user_subscribed") as? Bool
                    print(self.isUserSubscribed ?? "false")
                    if self.isUserSubscribed ?? false {
                        defaults.set("true", forKey: "subscribed")
                    }else{
                        defaults.set("false", forKey: "subscribed")
                    }
                    self.appD.subscriptionPlans.removeAll()
                    self.appD.subscribedPPVPlans.removeAll()
                    self.appD.unsubscribedPPVPlans.removeAll()
                    
                    var isSubscriptionMonetizationEnabled = false
                    var isPpvMonetizationEnabled = false
                    
                    if monetizationMethods?.count ?? 0 > 0 {
                        for methods in monetizationMethods! {
                            if methods.monetizationCode ?? "" == "subscription" {
                                isSubscriptionMonetizationEnabled = true
                            }
                            if methods.monetizationCode ?? "" == "ppv" {
                                isPpvMonetizationEnabled = true
                            }
                        }
                        
                        if isSubscriptionMonetizationEnabled {
                            self.getPurchaseDetailsSubscription(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT), code: 0, isPPVEnabled: isPpvMonetizationEnabled)
                            return
                        }
                        else if isPpvMonetizationEnabled {
                            self.callppvListApi()
                        }
                        else {
                            ProgressIndicator.shared.hide()
                            return
                        }
                    }
                    
                } else if let _ = error {
                    self.showActivityIndicator?(false)
                }
            }
        }
    }
    
    //4. MARK: - Get Purchase Details Subscription
     func getPurchaseDetailsSubscription(title:String, desc:String, code:Int, isPPVEnabled: Bool = false){
         self.showActivityIndicator?(true)

         ApiGateway.shared.getSubScriptionPlans(contentUuid: self.muvi_uniq_id) { output, error in
             DispatchQueue.main.async {
                 if let output = output {
                     self.appD.subscriptionPlans.removeAll()
                     SubscriptionService.shared.externalIds.removeAll()
                     let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                         PlanListModel(planList: $0)
                     })
                     self.appD.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                     let externalIds = output.subscriptionPlans?.subscriptionPlansList?.compactMap({ return
                         $0.externalPlanId
                     })
                     if externalIds != nil {
                         SubscriptionService.shared.externalIds = externalIds ?? []
                     } else {
                         SubscriptionService.shared.externalIds = []
                     }
                     
                     //MARK: Get ppv list
                     if isPPVEnabled {
                         self.callppvListApi()
                     }
                     else {
                         ProgressIndicator.shared.hide()
                         self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
                     }

                 } else if let error = error {
                     self.showActivityIndicator?(false)
                     self.showPurchaseAlert(code: error.errorCode)
                 }
             }
         }
     }
    
    // 5. MARK: - Call PPV
    func callppvListApi(){
        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
        let ppvPlanListInput : PpvPlanListInput!
        if self.Isparent == "0" || self.Isparent == "" {
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        } else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.rootParentUuid, contentType: 2, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
                
        self.showActivityIndicator?(true)
        
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    self.showActivityIndicator?(false)
                    self.appD.unsubscribedPPVPlans.removeAll()
                    self.appD.subscribedPPVPlans.removeAll()
                    let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                    if self.Isparent == "0" || self.Isparent == "" {
                        for ppvPlan in ppvPlanList {
                            let unsubscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 0}
                            let subscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 1}
                            var subscribedPlanArr = [PPVPlanListModel]()
                            var unSubscribedPlanArr = [PPVPlanListModel]()
                            if unsubscribePpvPlans!.count > 0 {
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_unsub"
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if subscribePpvPlans!.count > 0 {
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            if subscribedPlanArr.count > 0{
                                self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if unSubscribedPlanArr.count > 0{
                                self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                        }
                    }
                    
                    if self.Isparent == "1" {
                        let levelDict = self.callContentSettingsAPI()
                        for ppvPlan in ppvPlanList{
                            let parentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 0}
                            let parentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 1}
                            let subParentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 0}
                            let subParentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 1}
                            let childUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 0}
                            let childSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 1}
                           
                            var subscribedPlanArr = [PPVPlanListModel]()
                            var unSubscribedPlanArr = [PPVPlanListModel]()
                            
                            if parentUnsubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            
                            if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_season_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_sub"
                               
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_season_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            
                            if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_unsub"
                              
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_episode_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_sub"
                               
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid ?? "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_episode_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            
                            if subscribedPlanArr.count > 0{
                                self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            
                            if unSubscribedPlanArr.count > 0{
                                self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                        }
                    }
                    self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
                    
                } else if let _ = error {
                    self.showActivityIndicator?(false)
                }
            }
        }
    }
    
    //6. MARK: - Show The Purchase Alert for PPV Code
    func showPurchaseAlert(code: Int){
        if (code == 425){
            self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
        if (self.PPVData?.code == 426){
            self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
        
        if(self.PPVData?.code == 427){
            self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_AVAILABLE_IN_YOUR_COUNTRY))
        }
        if(self.PPVData?.code == 428){
            self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.CROSSED_MAX_LIMIT_OF_WATCHING))
        }
        if(self.PPVData?.code == 431){
        }
        if self.PPVData?.code! == 430 || self.PPVData?.code! == 811 {
            self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
    }
    
    //7. MARK: - Send To Payment Page
    func sendTopaymentPage(title:String, desc:String){
        hideOverlay()
        self.showPaymentPageAlert = false
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        var purchaseButtonTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE)
        var btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
        if targetName != "Starrrt App" && targetName != "EKEflicks" && targetName != Target.Vicaflix{
            alertController.addAction(UIAlertAction(title: purchaseButtonTitle, style: .default, handler: { (alert: UIAlertAction!) in
                
                if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                    self.sendToPaymentViewController?("guestUser")
                }
                self.appD.selectedContentUUID = self.muvi_uniq_id
                self.appD.muvi_id = self.muvi_uniq_id
                self.appD.season_id = self.season_id
                self.appD.stream_unique_id = ""
                self.appD.contentName = self.contentName
                
                if Deeplink.shared.fromDeeplink {
                    Deeplink.shared.fromDeeplink = false
                    self.navigateToPaymentVC()
                    return
                }
                if PushNotification.shared.fromNotification {
                    PushNotification.shared.fromNotification = false
                    self.navigateToPaymentVC()
                    return
                }
                
                self.sendToPaymentViewController?("")
                
            }))
        }
        
        let cancelAction = UIAlertAction(title: btnok, style: .cancel) {  UIAlertAction in
            NSLog("Cancel Pressed")
            Deeplink.shared.fromDeeplink = false
            PushNotification.shared.fromNotification = false
            self.showPaymentPageAlert = true
        }
        
        alertController.addAction(cancelAction)
        //self.showDefalutAlertController?(alertController)
        UIApplication.topViewController()?.present(alertController, animated: true, completion: nil)
        
    }
    
    func navigateToPaymentVC() {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        //paymentVc.modalPresentationStyle = .fullScreen
        //paymentVc.page = output
        paymentVc.isMultipartContent = true
        
        if self.contentLevel == 2 {
            self.appD.selectedContentUUID = self.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(self.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(self.contentParentUuid)
            paymentVc.multiPartContentUUIDs.append(self.selectedContentUuid)
        }
        else if self.contentLevel == 1 {
            self.appD.selectedContentUUID = self.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(self.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(self.selectedContentUuid)
        }
        paymentVc.hidesBottomBarWhenPushed = true
        UIApplication.topViewController()?.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    
    //8. MARK: - Call Content Setting API
    func callContentSettingsAPI() -> [Int:String]{
        var levelDict = [Int:String]()
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        if let levelConfigData = levelConfigCacheData  {
            do {
                let decoder = JSONDecoder()
                 decoder.keyDecodingStrategy = .convertFromSnakeCase
                 let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                let levelConfigHeading = levelConfigData.data?.contentSettings
                for i in 0..<(levelConfigHeading?.levelStructures!.count)!{
                    let levelStructures = levelConfigHeading?.levelStructures![i]
                    if self.structureUuid == levelStructures?.structureUuid{
                        for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                            print("level number ::\(levelStructures?.levelStructureDetail?[j].levelName)")
                               levelDict[(levelStructures?.levelStructureDetail?[j].level)!] = levelStructures?.levelStructureDetail?[j].levelName
                        }
                    }
                }
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return levelDict
    }
    
    
    //9. MARK: - Show Success Payment Alert
    func showAlertForSuccessPayment(){
        var payment_success = LanguageTranslation.shared.getLangString(key: LanguageKey.THANK_YOU_FOR_YOUR_PAYMENT)
        var payment_msg = LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_WILL_RECEIVE_AN_EMAIL_WITH_DOWNLOAD_LINK)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        let alertController = UIAlertController(title: payment_success, message: payment_msg  , preferredStyle: .alert)
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            alertController.dismiss(animated: true)
        }
        alertController.addAction(okAction)
        self.showDefalutAlertController?(alertController)
    }
    
    //10. MARK: - Show Alert For No Monetisation
    func showAlertForNoMonetisation(){
        var no_monetisation = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_MONETIZATION_INVOLVED_WITH_YOUR_ACCOUNT_PLEASE_ACTIVATE)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: no_monetisation  , preferredStyle: .alert)
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            alertController.dismiss(animated: true)
        }
        alertController.addAction(okAction)
        self.showDefalutAlertController?(alertController)
    }
    
    //11. MARK: - Custom Alertcontroller for alert Popup
    func noContentAlertController(_ alertText: String, _ noContentText: String, _ btnOkText: String ) -> UIAlertController {
        let alertController = UIAlertController(title: alertText, message: noContentText, preferredStyle: .alert)
        let okAction = UIAlertAction(title: btnOkText, style: .default)
        alertController.addAction(okAction)
        return alertController
    }
    
    //MARK: - Get Video Details for End Level Child
    /// This function is used to get the details of a Particular Video Content.
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    func getVideoDetailsForEndChild(_ muvi_uniq_id:String, _ contentUuid: String){
        if Reachability.isConnectedToNetwork() == true {
            self.showActivityIndicator?(true)
            ApiGateway.shared.getVideoMediaDetails(self.muvi_uniq_id) { (output, error) in
                self.showActivityIndicator?(false)
                hideOverlay()
                if let output = output {
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    
                    if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                        self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                        return
                    }
                    
                    if output.data?.mediaDetails?.contentAssetType == 2 {
                      if !Deeplink.shared.fromPlaylist{
                        if self.contentLevel == 0{
                          let audioModel = output.data?.mediaDetails.map({ return
                              AudioPlayerModel(mediadetails: $0)
                          })
                          audioModel?.contentUniqID = self.muvi_uniq_id
                          audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                          self.playSingleAudioContent(audioData: audioModel ?? AudioPlayerModel(), mediadetails: output.data?.mediaDetails)
                        }else{
                          self.getAllRelatedAudioContentLists(contentUuid: self.muvi_uniq_id ,parentUuid: self.contentParentUuid) { success in
                            if success {
                              self.endChildName = output.data?.mediaDetails?.contentName ?? ""
                              self.endChildPoster = output.data?.mediaDetails?.posters?.mobileApps?[0].fileUrl ?? ""
                              self.endChildBanner = output.data?.mediaDetails?.posters?.mobileApps?[0].fileUrl ?? ""
                              self.appD.audioBannerUrl = output.data?.mediaDetails?.posters?.mobileApps?[0].fileUrl ?? ""
                              if let audioDetails = output.data?.mediaDetails?.audioDetails {
                                let audioModel = output.data?.mediaDetails.map({ return
                                  AudioPlayerModel(mediadetails: $0)
                                })
                                audioModel?.contentUniqID = self.muvi_uniq_id
                                audioModel?.childContentName = self.endChildName
                                self.playChildAudio(audioData: audioModel ?? AudioPlayerModel(), mediadetails: output.data?.mediaDetails)
                              } else {
                                self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_AUDIO_DETAILS_AVAILABLE))
                              }
                            }
                          }
                        }
                      }
                      else {
                          Deeplink.shared.fromPlaylist = false
                          let audioModel = output.data?.mediaDetails.map({ return
                              AudioPlayerModel(mediadetails: $0)
                          })
                          audioModel?.contentUniqID = self.muvi_uniq_id
                          audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                          self.playSingleAudioContent(audioData: audioModel ?? AudioPlayerModel(), mediadetails: output.data?.mediaDetails)
                      }
                    } else {
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = self.movie_stream_uniq_id
                        contentData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                        self.videoData = contentData
                        //                        self.videoData?.duration = self.videoDurations ?? "00:00"
                        self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? "00:00"
                        //self.videoData = contentData
                        self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.name ?? ""
                        //                        self.licenseUrl = self.videoData?.licenseUrl!
                        if UserDefaults.standard.string(forKey: "resume_watch_status") == "1"{
                            
                            self.played_length = (self.videoData?.played_length) ?? ""
                            self.isResume = true
                        }else{
                            self.played_length = "0"
                            self.isResume = false
                        }
                        
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                        
                        self.played_length = (self.videoData?.played_length)!
                        
                        if self.videoData?.thirdparty_url != "" {
                            
                            if(self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))!{
                                self.gotoYoutubePlayer?(true)
                                
                            }
                            else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))!{
                                self.gotoHtmlPlayer?(true)
                                
                            }else{
                                self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))
                            }
                        }else if self.movieUrls == ""{
                            self.showAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))
                        }
                        else {
                            let playerData = self.videoData
                            playerData?.parentContentName = self.name
                            playerData?.childContentName = self.name
                            playerData?.contentStory = self.story ?? ""
                            self.playVideo(with: self.videoData ?? MuviPlayerModel())
                        }
                    }
                } else if !ApiGateway.shared.isInvalidSessionError(error) {
                    self.makeToast?("\(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR)) \(error?.localizedDescription ?? "")")
                }
            }
        } else {
            self.showActivityIndicator?(false)
            self.noInternet?(true)
        }
    }
    
    /// This method is used to play the video
    /// - Parameters:
    ///   - data: Player Details Data
    ///   - isTrailer: Indicate that the video is trailer or not
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            
            self.gotoPlayerViewController?(true,data,self.PPVData?.code ?? 0)
        }
        else{
//            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
        }
    }

  //MARK:  - Audio Player Controller
  func playSingleAudioContent(audioData: AudioPlayerModel, mediadetails: MediaDetails?){
      self.appD.currentQueue.removeAll()
      let currentSong = QueueModel(name: self.endChildName, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "" , posterUrl: self.endChildPoster, bannerUrl: self.endChildBanner , content_types_id: "2", cast: self.audioCastName,0, categoryUUIDs: self.categoryUUIDs, isLive: audioData.isLive ?? 0)
      self.appD.currentQueue.append(currentSong)
      self.appD.content_uniq_id = audioData.contentUniqID ?? ""
      self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
      self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
      self.appD.currentAudioPlayingId = self.muvi_uniq_id
      self.appD.isAudioPlaying = true
      
      //Start Over AOD : Setting the Resume time to 0 if Click on the Start Over
      if self.appD.startOverAOD {
          audioData.resumeTime = 0.0
      }
      
      //Fetch audio ad details
      AudioAd.shared.isAudioAdExist(audioData.ad, audioData.duration?.durationInSeconds() ?? 0) { preroll, midroll, postroll in
          //If preroll ad is nil, then play audio content, else play preroll ad
          if preroll == nil {
              
              //Audio live
              let audioURL: String = audioData.getAudioURL()
              AudioPlayerManager.shared.play(urlString: audioURL)
              
              if self.appD.startOverAOD {
                  self.appD.resumePlay = false
                  AudioPlayerManager.shared.seek(toTime: CMTime.zero)
              } else {
                  if let resumeTime = audioData.resumeTime, resumeTime > 0,
                     UserDefaults.standard.string(forKey: "Keylogin") != nil {
                      let time = CMTimeMake(value: Int64(resumeTime), timescale: 1)
                      self.appD.resumePlay = true
                      AudioPlayerManager.shared.seek(toTime: time)
                  }
              }
          }
          else {
              // AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
              //  AudioPlayerManager.shared.pause()
          }
          
          let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
          if targetName == "Chilling" {
              if self.appD.defaultAmbienceSelectedFileurl != ""{
                  self.appD.ambiencePlayer1.playForChillingAmbience(urlString: self.appD.defaultAmbienceSelectedFileurl)
                  
                  if defaults.float(forKey: "ambience_volume_value") != nil{
                      self.appD.ambiencePlayer1.player?.volume = defaults.float(forKey: "ambience_volume_value")
                  }
                  
                  self.appD.ambienceSoundIsPlaying = true
              }
          }
          
          Audio.shared.miniPlayerIsLoading = false
          let audioAdInfo = AudioAdInfo(preRoll: preroll, midRoll: midroll, postRoll: postroll)
        if Deeplink.shared.fromDeeplink {
            Deeplink.shared.fromDeeplink = false
        //    self.appD.currentIndex = index
            audioData.castName = self.appD.audioCastName
            Deeplink.shared.playAudioChild(contentdata: self.audioContentDetails, audiodata: audioData, audioaddata: audioAdInfo, mediadetails: mediadetails)
        }else{
          self.showAudioMiniView?(true, self.audioContentDetails, audioData, audioAdInfo)
        }
      }
  }
  
    //MARK: - Play Content Audio
    func playChildAudio(audioData: AudioPlayerModel, mediadetails: MediaDetails?) {
        //Getting the index of the Selected Song
        let index = self.allQueueAudioContents.firstIndex { $0.contentUuid == audioData.contentUniqID } ?? 0
        // ✅ Step 2: Validate index after filtering
        guard index >= 0, index < self.allQueueAudioContents.count else {
            print("❌ Invalid index: \(index). Audio cannot be played.")
            return
        }
        
        self.appD.currentQueue.removeAll()
        self.appD.audioContentData.removeAll()
        
        print("🎵 Current Queue Count Before Adding: \(self.allQueueAudioContents.count)")
        
        self.allQueueAudioContents.forEach { content in
            let combinedCategories: [String] = content.categories?.compactMap { $0.categoryUuid } ?? []
            let currentSong = QueueModel(
                name: content.contentName ?? "",
                permalink: content.contentUuid ?? "",
                movieStreamID: content.contentUuid ?? "",
                movieStreamUniqID: content.contentUuid ?? "",
                uniq_id: content.contentUuid ?? "",
                posterUrl: content.posters?.mobileApps?.first?.fileUrl ?? "",
                bannerUrl: content.banners?.mobileApps?.first?.fileUrl ?? "",
                content_types_id: "",
                cast: ContentSupport.shared.getSingerName(castDetails: content.castDetails ?? []),
                content.audioDetails?.isOffline ?? 0,
                isFreeContent: content.isFreeContent ?? false,
                categoryUUIDs: combinedCategories,
                isLive: (content.audioDetails?.isFeed == true) ? 1 : 0
            )
            self.appD.currentQueue.append(currentSong)
            
            var audioContentData = ContentList()
            audioContentData.contentName = content.contentName
            audioContentData.userType = content.userType
            audioContentData.contentCreatedBy = content.contentCreatedBy
            audioContentData.rootParentUuid = content.rootParentUuid
            audioContentData.maturityRating = audioData.maturityRating
            audioContentData.contentUuid = content.contentUuid
            audioContentData.contentParentUuid = content.contentParentUuid
            audioContentData.structureUuid = content.structureUuid
            audioContentData.isParent = content.isParent
            audioContentData.contentLevel = content.contentLevel
            self.appD.audioContentData.append(audioContentData)
        }
       
        // ✅ Step 5: Set the current index safely
        self.appD.currentIndex = (index < self.appD.currentQueue.count) ? index : 0
        print("✅ Selected Index Set: \(self.appD.currentIndex)")
        
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
        self.appD.isAudioPlaying = true
        
        // Reset resume time if Start Over is enabled
        if self.appD.startOverAOD {
            self.appD.startOverAOD = false
            audioData.resumeTime = 0.0
        }
                
        
        //Fetch audio ad details
        AudioAd.shared.isAudioAdExist(audioData.ad, audioData.duration?.durationInSeconds() ?? 0) { preroll, midroll, postroll in
            //If preroll ad is nil, then play audio content, else play preroll ad
            if preroll == nil {
                
                //Audio live
                let audioURL: String = audioData.getAudioURL()
                AudioPlayerManager.shared.play(urlString: audioURL)
                
                if audioData.resumeTime ?? 0.0 > 0 && UserDefaults.standard.string(forKey: "Keylogin") != nil{
                    let time = CMTimeMake(value: Int64(audioData.resumeTime!), timescale: 1)
                    self.appD.resumePlay = true
                    AudioPlayerManager.shared.seek(toTime: time)
                }
            }
            else {
//                AudioPlayerManager.shared.play(urlString: audioCurrentData.audioUrl ?? "")
 //               AudioPlayerManager.shared.pause()
            }
          
            let audioAdInfo = AudioAdInfo(preRoll: preroll, midRoll: midroll, postRoll: postroll)
            if Deeplink.shared.fromDeeplink {
                Deeplink.shared.fromDeeplink = false
            //    self.appD.currentIndex = index
                audioData.castName = self.appD.audioCastName
                Deeplink.shared.playAudioChild(contentdata: allQueueAudioContents[index], audiodata: audioData, audioaddata: audioAdInfo, mediadetails: mediadetails)
            }else if PushNotification.shared.fromNotification{
                PushNotification.shared.fromNotification = false
                PushNotification.shared.playAudioChild(contentdata: allQueueAudioContents[index], audiodata: audioData, audioaddata: audioAdInfo, mediadetails: mediadetails)
            }
            else {
                self.showAudioMiniView?(true, allQueueAudioContents[index], audioData, audioAdInfo)
            }
        }
    }
    
    
    //MARK: Get content parent details
    func getContentParentsDetailsForBannerContent(_ contentDetails: BannerContentModel) {
        self.rootParentUuid.removeAll()
        self.contentParentUuid.removeAll()
        self.selectedContentUuid.removeAll()
        self.structureUuid.removeAll()
        self.contentName.removeAll()
        self.Isparent.removeAll()
        
     
        //MARK: For multi part 3 level content
        if contentDetails.contentLevel == 2 {
            self.rootParentUuid = contentDetails.rootParentUuid ?? ""
            self.contentParentUuid = contentDetails.contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails.contentUuid ?? ""
            self.structureUuid = contentDetails.structureUuid ?? ""
            self.contentName = contentDetails.contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = 2
        }
        //MARK: For multi part 2 level content
        else if contentDetails.contentLevel == 1 {
            self.rootParentUuid = contentDetails.rootParentUuid ?? ""
            self.contentParentUuid = contentDetails.contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails.contentUuid ?? ""
            self.structureUuid = contentDetails.structureUuid ?? ""
            self.contentName = contentDetails.contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = 1
          //  self.appD.rootParentName = contentDetails[0].path ?? ""
        }
        //MARK: For single part content
        else if contentDetails.contentLevel == 0 {
            self.rootParentUuid = contentDetails.rootParentUuid ?? ""
            self.selectedContentUuid = contentDetails.contentUuid ?? ""
            self.contentName = contentDetails.contentName ?? ""
            self.Isparent = "0"
            self.contentLevel = 0
        }
    }
    
    //MARK: Get content parent details
    func getContentParentsDetails(_ contentDetails: [ContentList]) {
        self.rootParentUuid.removeAll()
        self.contentParentUuid.removeAll()
        self.selectedContentUuid.removeAll()
        self.structureUuid.removeAll()
        self.contentName.removeAll()
        self.Isparent.removeAll()
        
        //MARK: For multi part 3 level content
        if contentDetails[0].contentLevel == 2 {
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.contentParentUuid = contentDetails[0].contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid ?? ""
            self.structureUuid = contentDetails[0].structureUuid ?? ""
            self.contentName = contentDetails[0].contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = 2
        }
        //MARK: For multi part 2 level content
        else if contentDetails[0].contentLevel == 1 {
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.contentParentUuid = contentDetails[0].contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid ?? ""
            self.structureUuid = contentDetails[0].structureUuid ?? ""
            self.contentName = contentDetails[0].contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = 1
            self.appD.rootParentName = contentDetails[0].path ?? ""
        }
        //MARK: For single part content
        else if contentDetails[0].contentLevel == 0 {
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid ?? ""
            self.contentName = contentDetails[0].contentName ?? ""
            self.Isparent = "0"
            self.contentLevel = 0
        }
        
        print("$$$$$ rootParentUuid", self.rootParentUuid)
        print("$$$$$ contentParentUuid", self.contentParentUuid)
        print("$$$$$ selectedContentUuid", self.selectedContentUuid)
        print("$$$$$ structureUuid", self.structureUuid)
        print("$$$$$ contentName", self.contentName)
        print("$$$$$ Isparent", self.Isparent)
    }
    
    
    func actionAfterPayment(){
        print("$$$$$ home child details", aodEndLevelChildDetails)

        if aodEndLevelChildDetails.contentUuid != nil && aodEndLevelChildDetails.contentUuid != "" {
            self.appD.loginPlay = false
            ProgressIndicator.shared.show()
            //self.isPPVSuncsFunc()
            self.checkPPVSubscriptionForEndChild(contentUuid: aodEndLevelChildDetails.contentUuid ?? "")
            return
        }
        else if aodEndLevelBannerChildDetails.contentUuid != nil && aodEndLevelBannerChildDetails.contentUuid != "" {
            self.appD.loginPlay = false
            ProgressIndicator.shared.show()
            //self.isPPVSuncsFunc()
            self.checkPPVSubscriptionForEndChild(contentUuid: aodEndLevelBannerChildDetails.contentUuid ?? "")
            return
        }
    }
    
    func getPurchaseDetailsSubscriptionsForStudio(){
        let parameters: Parameters = ["authToken": self.appD.authToken,"device_type":"3"]
        Alamofire.request(self.appD.appBaseUrl + "getStudioPlanLists", method: .get, parameters: parameters).responseJSON { response in
                        //debugPrint(response)
                        if let JSON = response.result.value {
                            let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                            print("BBMarlin\(dictionary)")
                            self.appD.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                            ProgressIndicator.shared.hide()
                            if dictionary["code"] as? Int == 200{
                                ProgressIndicator.shared.hide()
                                print("Status code:200")
                                
                                if let c = dictionary["plans"] as? NSArray{
                                    
                                    self.appD.price_array = [String]()
                                    self.appD.name_array = [String]()
                                    self.appD.description_array = [String]()
                                    self.appD.planId_array = [String]()
                                    self.appD.trial_array = [String]()
                                    self.appD.subscriptionPlans.removeAll()
                                    let myBoard: NSArray = c
                                    if myBoard.count > 0{
                                        for i in 0..<myBoard.count {
                                            let myResolutions = myBoard.object(at: i) as! NSDictionary
                                            if let c = myResolutions["price"] as? String{
                                                
                                                let currency = myResolutions["currency"] as? NSDictionary ?? NSDictionary()
                                                self.appD.price_array.append((myResolutions["price"] as? String)!)
                                                self.appD.name_array.append((myResolutions["name"] as? String)!)
                                                self.appD.description_array.append((myResolutions["short_desc"]
                                                    as? String)!)
                                                self.appD.planId_array.append((myResolutions["unique_id"] as? String)!)
                                                self.appD.duration_array.append((myResolutions["frequency"] as? String)! + " " + (myResolutions["recurrence"] as? String)!)
                                                let currentPlan = PlanListModel(id: myResolutions["id"] as? String ?? "",price: myResolutions["price"] as? String ?? "", name: myResolutions["name"] as? String ?? "", short_desc: myResolutions["short_desc"] as? String ?? "", unique_id: myResolutions["unique_id"] as? String ?? "", frequency: (myResolutions["frequency"] as? String ?? ""), recurrence: (myResolutions["recurrence"] as? String ?? ""), symbol: (currency["symbol"] as? String ?? ""), trial_recurrence: (myResolutions["trial_recurrence"] as? String ?? ""), trial_period: (myResolutions["trial_period"] as? String ?? ""), isSelected: (myResolutions["id"] as? String ?? "" == myResolutions["default_plan"] as? String ?? ""),externalProductId:myResolutions["external_product_id"] as? String ?? "",currency_id:(currency["id"] as? String ?? ""))
                                                self.appD.subscriptionPlans.append(currentPlan)
                                            }
                                            else{
                                                
                                                
                                            }
                                            
                                        }
                                        
                                        //add
                                       // self.sendTopaymentPage(title: title, desc: desc)
                                        
                                    }
                                    else{
                                        //self.showPurchaseAlert(code: code)
                                    }
                                    
                                }
                                
                            }
                            else{
                               // self.showPurchaseAlert(code: code)
                            }
                            
                        }
                        
                }

    }
    
    /// This function is used to check for PPV Subscription.
      func isPPVSuncsFunc() {
          if self.isInternetAvailable {
              self.noInternet?(true)
              var user_id = ""
              if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                  user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
              }
              else{
                  if let c = UserDefaults.standard.object(forKey: "id"){
                      user_id = c as! String
                  }
                  else{
                      return
                  }
              }
              
              var purchaseType = "show"
              
              if self.content_types_id == "3"{
                  purchaseType = "episode"
              }
              ProgressIndicator.shared.show()
              //=========
              
              ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.movie_stream_uniq_id ?? "") { (output, error) in
                  ProgressIndicator.shared.hide()
                  if let output = output {
                      let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                     // isAuthorized = true
                      if isAuthorized == 1{
                          self.getVideoDetailsForEndChild("", "")
                      }else{
                          self.GetMonetizationDetails(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT), code: 0)
                      }
                  } else {
                      
                      self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                  }
              }
          }
          else{
              self.noInternet?(false)
  //            if self.noInternetView != nil{
  //                self.noInternetView.isHidden = false
  //            }
              ProgressIndicator.shared.hide()
          }

      }
    
        /// This function is used to get the MonetizationDetails.
        ///
        /// - Parameters:
        ///   - title: It is used to set the Title for Alert.
        ///   - desc: It is used to set the Description for Alert.
        ///   - code: It is used to set the Code.
        func GetMonetizationDetails(title:String, desc:String,code:Int){
            ProgressIndicator.shared.show()
            
            var is_a_guestuser = ""
            var user_id = ""
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
                is_a_guestuser = "1"
            }
            else{
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                    is_a_guestuser = "0"
                }
                else{
                    return
                }
            }
            //======
            ApiGateway.shared.getMonetizationDetails("") { (output, error) in
                ProgressIndicator.shared.hide()
                if let output = output {
                    self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
                } else {
                    self.showPurchaseAlert(code: code)
                }
            }
             
        }
}

extension HomePageViewModel{
  func formatContentName(contentList:ContentList?) -> String{
    var contentName = ""
    if contentList?.contentLevel == 0{
      contentName = contentList?.contentName ?? ""
    }
    else if contentList?.contentLevel == 1{
      self.structureUuid = contentList?.structureUuid ?? ""
      let levelDict = self.callContentSettingsAPI()
      if let child = levelDict[1],
         let childPrefix = child.first {
         contentName = "\(childPrefix)\(contentList?.episodeNumber ?? 0)"
      }
      
    }else if contentList?.contentLevel == 2{
      self.structureUuid = contentList?.structureUuid ?? ""
      let levelDict = self.callContentSettingsAPI()
      if let subParent = levelDict[1],
         let subParentPrefix = subParent.first ,
         let child = levelDict[2],
         let childPrefix = child.first
      {
        contentName = "\(subParentPrefix)\(contentList?.seasonNumber ?? 0)・\(childPrefix)\(contentList?.episodeNumber ?? 0)"
      }
    }
    return contentName
  }

  func calculateLeftDuration(contentList:ContentList?) -> (Int,Int,Int){
    let durationLeftSec = (contentList?.totalDuration ?? 0) - (contentList?.playedDuration ?? 0)
    
    let hours = durationLeftSec / 3600
    let minutes = (durationLeftSec % 3600)/60
    let seconds = durationLeftSec % 60
    
    return (hours,minutes,seconds)
  }
}
