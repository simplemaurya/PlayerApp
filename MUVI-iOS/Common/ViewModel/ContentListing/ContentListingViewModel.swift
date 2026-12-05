//
//  ContentListingModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 03/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK

class ContentListingViewModel {
    //App Delegate
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    var permalink: String!
    var isMiniFeature: Int!
    
    //Muvi6 API SDK
    var controler = Muvi6ApiController()
    
    let apiQueue = OperationQueue()
    // for PPV data
    var PPVData: PPVCheckModel?
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    //Shimmer view
    var shimmer: ViewallShimmer!
    
    // used for duration
    var durations:String!
    
    //For Subtitle Data
    var subTitleLanguage:String = ""
    // for subtitle code
    var subTitleCode:String = ""
    // for sub title url store
    var subTitleUrl:String = ""
    var contentCategoryUuid: String = ""
    
    // used for default language store
    let defaultsLang = UserDefaults.standard
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var codeExecuted = false
    var sectionOffSet = 1
    var viewAllModels = [ViewAllViewModel]()
    var bannerUrl = ""
    var parentContentList: ParentContentList? // used for nested content
    var relatedContentList = [RelatedContentList]() // used for nested content
    
    var contentUuid:String! //Previously Muvi stream Uuid
    
    /// Pagination
    var contentCurrentPage = 1
    let contentPerPage = (UIDevice.current.userInterfaceIdiom == .pad) ? 30 : 18
    var contentsTotalCount = 0
    
    
    var videoData:MuviPlayerModel?
    var movieUrl:String!
    var played_length:String = ""
    var isResume:Bool = false
    var movieUrls:String!
    var muvi_uniq_id:String!
    var story:String!
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var season_id = ""
    
    
    //Audio Content
    var audioCastName : String = ""
    var endChildName:String = ""
    var endChildPoster:String = ""
    var endChildBanner: String = ""
    var content_types_id:String!
    
    //Payment
    var Isparent = ""
    var rootParentUuid = ""
    var contentParentUuid = ""
    var selectedContentUuid = ""
    var contentName = ""
    var structureUuid = ""
    
    var isUserSubscribed: Bool?
    var video_type:String = ""
    var isAuthorized = 0
    var showPaymentPageAlert = true
    
    var allQueueAudioContents: [ContentList] = [ContentList]()
    
    
    var setFeatureContentData : ((FeatureContentsListOutputResponse) -> ())?
    var shimmeringEffect: ((Bool) -> ())?
    var finishInfiniteScroll: ((Bool) -> ())?
    var noInternet: ((Bool) -> ())?
    var reloadCollectionView : ((Bool)-> ())?
    var collectionViewHideAction: ((Bool)-> ())?
    var collectionViewShowAction: ((Bool)-> ())?
    var showAlert: ((UIAlertController) -> ())?
    var gotoYoutubePlayer: ((Bool) -> ())?
    var gotoHtmlPlayer: ((Bool) -> ())?
    var gotoPlayerViewController: ((Bool,MuviPlayerModel,Int) -> ())?
    var setNotificationCount: ((Int) -> ())?
    var showAudioMiniView: ((Bool, ContentList?, AudioPlayerModel?, AudioAdInfo?)-> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var goToLoginPage: ((Bool)-> ())?
    var makeToast : ((String)->())?
    var sendToPaymentViewController: ((String)-> ())?
    var showDefaultAlert: ((String) -> ())?
    
    
    
    var UserId: String!
    
    //Image Size Calculation
   
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    
    var contentType:String!
    var index:Int! = 0
    
    var aodEndLevelChildDetails = [ViewAllViewModel]()
    var sendTopaymentPage: ((String,String) -> ())?
    var showDefalutAlertController: ((UIAlertController) -> ())?
    var movie_stream_uniq_id:String!
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var showAlert1: ((String) -> ())?
    var isDownloadClicked = false
    var contentLevel = Int()
  
   var audioContentDetails : ViewAllViewModel!
  
    var recentlyWatchedSection = false
    
    /// refreshList : for refreshing and Notification show
    ///
    /// - Parameter notification: NSNotification
    @objc func refreshList(_ notification: NSNotification)
    {
        self.viewAllModels.removeAll(keepingCapacity: false)
        if let myDict = notification.object as? [String:Any]
        {
            if let myInt = myDict["myRow"] as? Int {
                index = myInt
                self.contentType = self.appD.myList[index]
            }
        }
    }
    
    //MARK:  - Get feature Content:
    //This Function is used to get the Feature Contnet Data by the Permalink.
    func getFeatureContents(){
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.finishInfiniteScroll?(true)
                self.reloadCollectionView?(true)
                return
            }
        }
        if Reachability.isConnectedToNetwork() == true {
            self.shimmeringEffect?(true)
            if let con = UserDefaults.standard.string(forKey: "Keylogin")
            {
                self.UserId = UserDefaults.standard.string(forKey: "id")
            }else{
                self.UserId = ""
            }
            
          //Getting Data From the Cache
          /*
          if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value + self.permalink) && (self.contentCurrentPage == 1) {
            if let featureContentsListResponse = CacheController.shared.getFeatureContentsCacheData(featureSectionUuid: self.permalink){
              self.reloadingFeatureContent(featureContentsListOutput: featureContentsListResponse, isCache: true)
              self.finishInfiniteScroll?(true)
            }
          }
           */
            //API Call
            ApiGateway.shared.getFeatureContents(isMiniFeature: 2, featureSectionUuid: self.permalink, userUuid: self.UserId, page: 1, perPage: 10, contentCurrentPage: self.contentCurrentPage) { [self] (output, page, error) in
                self.finishInfiniteScroll?(true)
                self.shimmeringEffect?(false)
                if let output = output {
                    self.contentsTotalCount = output.featuredContentList?.featuredContentList?[0].sectionContentList?.pageInfo?.totalCount ?? 0
                    if page == 1 {
                        self.viewAllModels.removeAll()
                    }
                  if page == self.contentCurrentPage {
                    self.contentCurrentPage += 1
                    self.reloadingFeatureContent(featureContentsListOutput: output)
                    self.finishInfiniteScroll?(true)
                  }
                } else {
                    self.finishInfiniteScroll?(true)
                    self.shimmeringEffect?(false)
                }
            }
        } else {
            self.shimmeringEffect?(false)
            self.finishInfiniteScroll?(true)
            self.noInternet?(true)
        }
    }
    
    
    //MARK: - Reloading the Collection View or Table View
    //This Function used to load the Collection view after the API response.
    func reloadingFeatureContent(featureContentsListOutput: FeatureContentsListOutputResponse, isCache: Bool = false){
        let viewAllModel = featureContentsListOutput.featuredContentList?.featuredContentList?[0].sectionContentList?.contentList?.map({
            return ViewAllViewModel(context: $0)
        })
        if viewAllModel?.count ?? 0 == 0{
            return
        }
        
        var isPortrait = CellSize.shared.checkPortrait(imageUrl: viewAllModel![0].poster_url!)
        isPortrait = (self.isMiniFeature == 1) ? true : isPortrait
        
        for i in 0..<viewAllModel!.count{
                viewAllModel![i].cellSize = (MuviTemplate.shared.activeTemplate == .Phoenix || isMiniFeature == 1) ? CellSize.shared.getPortrateCellSize(forShorts:isPortrait) : CellSize.shared.getLandscapeCellSize(forShorts:isPortrait)
            if self.recentlyWatchedSection
              {
              viewAllModel![i].cellSize = CGSize(width: viewAllModel![i].cellSize.width, height: isPortrait ? viewAllModel![i].cellSize.height+30 : viewAllModel![i].cellSize.height+50)
              }

        }
        self.viewAllModels.append(contentsOf: viewAllModel ?? [ViewAllViewModel]())
        let cellSize = setCellSizeForTemplate()
        self.imageSizeWidth = cellSize.width
        self.imageSizeHeight = cellSize.height
        self.reloadCollectionView?(true)
        self.collectionViewShowAction?(true)
        self.shimmeringEffect?(false)
        self.finishInfiniteScroll?(true)
    }
    
    
    //MARK: - Get CategoryFeatureSectionData
    func getContentListByCategory(categoryUuid: String){
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.finishInfiniteScroll?(true)
                self.reloadCollectionView?(true)
                return
            }
        }
        if Reachability.isConnectedToNetwork() == true {
            self.shimmeringEffect?(true)
            var userId:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                userId = con
            }
            /*
            if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.ContentList.value + categoryUuid) {
              if let contentListResponse = CacheController.shared.getContentListByCategoryCacheData(contentCategoryUuid: categoryUuid) {
                  self.viewAllModels.removeAll()
                  self.reloadingContentList(contentListOutput: contentListResponse)
              }
            }
           */
          ApiGateway.shared.getContentListByCategory(contentCategoryUuid: categoryUuid, order: "", page: self.contentCurrentPage, onlyParent: true) { (output, page, error) in
                self.finishInfiniteScroll?(true)
                self.shimmeringEffect?(false)
                if let output = output {
                    self.contentsTotalCount = output.contentList?.pageInfo?.totalCount ?? 0
                    if page == 1  {
                        self.viewAllModels.removeAll()
                    }
                  if page == self.contentCurrentPage {
                    self.contentCurrentPage += 1
                    self.reloadingContentList(contentListOutput: output)
                    self.finishInfiniteScroll?(true)
                  }
                } else {
                    self.finishInfiniteScroll?(true)
                    self.shimmeringEffect?(false)
                }
            }
        } else {
            self.finishInfiniteScroll?(true)
            self.shimmeringEffect?(false)
            self.noInternet?(true)
        }
    }
    
    func isContentInPartnerRow(index: Int,contentData:[ViewAllViewModel]) -> Bool {
        let isForRaiden: Bool = MuviTemplate.shared.activeTemplate == .Raiden ? true : false
        let isPortrait = !isForRaiden ? CellSize.shared.checkPortrait(imageUrl: contentData[0].poster_url ?? "") : false
        let numberOfItemsInRow = (UIDevice.current.userInterfaceIdiom == .pad) ? (isPortrait ? 5: 3) : (isPortrait ? 3: 2)
        let row = index/numberOfItemsInRow

        var indexArray: [Int] = []
        
        for number in 0...contentData.count-1 {
            if number/numberOfItemsInRow == row {
                indexArray.append(number)
            }
        }

        var partnerAvailable = false
        
        for myIndex in indexArray {
            partnerAvailable = isPartnerRow(index: myIndex,contentData: contentData) || partnerAvailable
        }

        return partnerAvailable
    }
        
    func isPartnerRow(index: Int,contentData:[ViewAllViewModel]) -> Bool {
        guard index < contentData.count else { return false }
        if contentData[index].userType == UDKey.ROLE_PARTNER && UserDefaults.standard.string(forKey: "partner_portal") == "1" { return true }
        return false
    }
    
    //MARK: - Reloading Content List
    func reloadingContentList(contentListOutput: ContentListOutputResponse) {
        let contentData = contentListOutput.contentList?.contentList?.map({ return
            ViewAllViewModel(context: $0)
        })
        for i in 0..<contentData!.count{
//            let urlString = contentData![i].poster_url! ?? ""
//            if isPortrait{
//                contentData![i].cellSize = CellSize.shared.getPortrateCellSize()
//            }else{
//                contentData![i].cellSize = CellSize.shared.getLandscapeCellSize()
//            }
          contentData![i].cellSize = (MuviTemplate.shared.activeTemplate == .Phoenix || isMiniFeature == 1) ? CellSize.shared.getPortrateCellSize() : CellSize.shared.getLandscapeCellSize()
        }
        self.viewAllModels.append(contentsOf: contentData ?? [ViewAllViewModel]())
        let cellSize = setCellSizeForTemplate()
        self.imageSizeWidth = cellSize.width
        self.imageSizeHeight = cellSize.height
        self.reloadCollectionView?(true)
        self.collectionViewShowAction?(true)
        self.shimmeringEffect?(false)
        self.finishInfiniteScroll?(true)
    }
    
    
    //MARK: - Get Related Content View All
    func getRelatedContentViewAllData(contentUuid: String) {
      if self.contentsTotalCount > 0 {
          if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
              self.finishInfiniteScroll?(true)
              self.reloadCollectionView?(true)
              return
          }
      }
        if Reachability.isConnectedToNetwork() == true {
            self.shimmeringEffect?(true)
          /*
          if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.relatedContent.value + (contentUuid)) && self.contentCurrentPage == 1 {
              if let relatedContentResponse = CacheController.shared.getRelatedContentListCacheData(contentUuid) {
                  self.reloadingrelatedContentData(relatedContentDataOutput: relatedContentResponse)
              }
          }
           */
            ApiGateway.shared.getRelatedContentList(contentUuid, page: self.contentCurrentPage, perPage: contentPerPage) { (output,page, error) in
                if let output = output {
                    self.finishInfiniteScroll?(true)
                    self.shimmeringEffect?(false)
                    self.contentsTotalCount = output.relatedContentList?.pageInfo?.totalCount ?? 0
                    if page == 1 {
                        self.viewAllModels.removeAll()
                    }
                  if page == self.contentCurrentPage {
                    self.contentCurrentPage += 1
                    self.reloadingrelatedContentData(relatedContentDataOutput: output)
                    self.finishInfiniteScroll?(true)
                  }
                } else {
                    self.finishInfiniteScroll?(true)
                    self.shimmeringEffect?(false)
                }
            }
        } else {
          self.finishInfiniteScroll?(true)
          self.shimmeringEffect?(false)
          self.noInternet?(true)
        }
    }
    
    func reloadingrelatedContentData(relatedContentDataOutput: RelatedContentOutputResponse){
        self.relatedContentList = relatedContentDataOutput.relatedContentList?.relatedContentList ?? [RelatedContentList]()
//        let contentData = self.relatedContentList.map {
//            return ViewAllViewModel(context: $0.contentList[0])
//        }
        
        let contentData: [ViewAllViewModel] = self.relatedContentList.compactMap { item in
            guard let firstContent = item.contentList.first else {
                return nil
            }
            return ViewAllViewModel(context: firstContent)
        }

        for i in 0..<contentData.count{
//            if isPortrait{
//                contentData[i].cellSize = CellSize.shared.getPortrateCellSize()
//            }else{
//                contentData[i].cellSize = CellSize.shared.getLandscapeCellSize()
//            }
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                contentData[i].cellSize = CellSize.shared.getPortrateCellSize()
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
                contentData[i].cellSize = CellSize.shared.getLandscapeCellSize()
            }
        }
        self.viewAllModels.append(contentsOf: contentData )
        let cellSize = setCellSizeForTemplate()
        self.imageSizeWidth = cellSize.width
        self.imageSizeHeight = cellSize.height
        self.reloadCollectionView?(true)
        self.collectionViewShowAction?(true)
        self.shimmeringEffect?(false)
        self.finishInfiniteScroll?(true)
    }

  //MARK: - Check For the Landscaped or Potrait
  func setCellSizeForTemplate() -> CGSize {
    var cellSize = CGSize(width: 0.0, height: 0.0)
      if let imageUrl = self.viewAllModels[safe:0]?.poster_url {
      if imageUrl != "" {
          
          if MuviTemplate.shared.activeTemplate == .Phoenix {
            //  cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.viewAllModels[0].poster_url!)
              cellSize = CellSize.shared.getPortrateCellSize()
          } else if self.isMiniFeature == 1 {
              cellSize = CellSize.shared.getPortrateCellSize()
          } else {
              cellSize = CellSize.shared.getLandscapeCellSize()
          }

      }
    } else {
      if MuviTemplate.shared.activeTemplate == .Phoenix {
        cellSize = CellSize.shared.getPortrateCellSize()
      } else if MuviTemplate.shared.activeTemplate == .Raiden {
        cellSize = CellSize.shared.getLandscapeCellSize()
      }
    }
    return cellSize
  }
    
    
    //MARK: - Play End Level Child Audio
    func playEndLevelChild(content: ViewAllViewModel){
        self.aodEndLevelChildDetails = [content]
        self.getContentParentsDetails([content])
        let contentUuid = content.permalink ?? ""
        self.content_types_id = String(describing: content.contentAssetType)
        self.muvi_uniq_id = content.permalink ?? ""
        self.endChildName = content.name ?? ""
        self.endChildPoster = content.poster_url ?? ""
        self.endChildBanner = content.bannerUrl ?? ""
        self.appD.audioBannerUrl = content.poster_url ?? ""
        self.audioContentDetails = content
      
      
        if let castDetails = content.castDetails {
            self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
            self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
        }
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || (!appD.loginRequiredFreeContent && content.isFreeContent ?? false){
            self.getVideoDetails(muvi_uniq_id ?? "", contentUuid)
            return
        } else {
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
            {
                if content.isFreeContent ?? false{
                    self.getVideoDetails(muvi_uniq_id ?? "", contentUuid)
                    return
                }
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
            
            var purchaseType = "show"
            if self.content_types_id == "3"{
                purchaseType = "episode"
            }
            self.showActivityIndicator?(true)
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN") { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                        if isAuthorized == 1 {
                            self.getVideoDetails("", "")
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
    func callppvListApi() {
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
            self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
        if (self.PPVData?.code == 426){
            self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
        
        if(self.PPVData?.code == 427){
            self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_AVAILABLE_IN_YOUR_COUNTRY))
        }
        if(self.PPVData?.code == 428){
            self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.CROSSED_MAX_LIMIT_OF_WATCHING))
        }
        if(self.PPVData?.code == 431){
        }
        if self.PPVData?.code! == 430 || self.PPVData?.code! == 811 {
            self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
    }
    
    //7. MARK: - Send To Payment Page
    func sendTopaymentPage(title:String, desc:String){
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
                self.sendToPaymentViewController?("")
            }))
        }
        
        let cancelAction = UIAlertAction(title: btnok, style: .cancel) {  UIAlertAction in
            NSLog("Cancel Pressed")
            self.showPaymentPageAlert = true
        }
        
        alertController.addAction(cancelAction)
        self.showAlert?(alertController)
        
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
        self.showAlert?(alertController)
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
        self.showAlert?(alertController)
    }
    
    //11. MARK: - Custom Alertcontroller for alert Popup
    func noContentAlertController(_ alertText: String, _ noContentText: String, _ btnOkText: String ) -> UIAlertController {
        let alertController = UIAlertController(title: alertText, message: noContentText, preferredStyle: .alert)
        let okAction = UIAlertAction(title: btnOkText, style: .default)
        alertController.addAction(okAction)
        return alertController
    }
    
    
    
    //MARK: - Play Audio
    func playChildAudio(audioData: AudioPlayerModel) {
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
        
        /*
         let currentSong = QueueModel(name: self.endChildName, permalink: self.muvi_uniq_id ?? "", movieStreamID: self.muvi_uniq_id ?? "", movieStreamUniqID: self.muvi_uniq_id ?? "", uniq_id: self.muvi_uniq_id ?? "" , posterUrl: self.endChildPoster, bannerUrl: self.endChildBanner , content_types_id: "2", cast: self.audioCastName,0)
         self.appD.currentQueue.append(currentSong)
         self.appD.content_uniq_id = self.muvi_uniq_id //audioData.contentUniqID ?? ""
         self.appD.stream_uniq_id = self.muvi_uniq_id //audioData.contentUniqID ?? ""
         self.appD.currentAudioPlayingId = self.muvi_uniq_id
         self.appD.isAudioPlaying = true
         
         //Custom data for media log
         var audioContentData = ContentList()
         audioContentData.contentName = self.endChildName
         let selectedAod = aodEndLevelChildDetails[0]
         if selectedAod.movie_id == self.muvi_uniq_id {
             audioContentData.userType = selectedAod.userType
             audioContentData.contentCreatedBy = selectedAod.contentCreatedBy
             audioContentData.rootParentUuid = selectedAod.rootParentUuid
         }
         
         audioContentData.maturityRating = selectedAod.maturityRating
         audioContentData.contentUuid =  self.muvi_uniq_id
         audioContentData.contentParentUuid = selectedAod.contentParentUuid
         audioContentData.structureUuid = selectedAod.structureuuid
         audioContentData.isParent = selectedAod.isParent
         audioContentData.contentLevel = selectedAod.contentLevel
         self.appD.audioContentData.removeAll()
         self.appD.audioContentData.append(audioContentData)
         */
        
        //Start Over AOD : Setting the Resume time to 0 if Click on the Start Over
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
             //   AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
             //   AudioPlayerManager.shared.pause()
            }
            
            let audioAdInfo = AudioAdInfo(preRoll: preroll, midRoll: midroll, postRoll: postroll)
            self.showAudioMiniView?(true, self.allQueueAudioContents[index], audioData, audioAdInfo)
        }
    }
    
    //MARK: - Get Video Details API
    //This function is used to get the details of a Particular Video Content.
    // - Parameters:
    //Muvi_uniq_id: It identifies the uniq id for the video.
    //ContentUuid: It identifies the stream uniq id for the video.
    func getVideoDetails(_ muviUuid: String, _ contentUuid: String){
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getVideoMediaDetails(self.muvi_uniq_id) { [self] (output, error) in
                self.showActivityIndicator?(false)
                if let output = output {
                    self.showActivityIndicator?(false)
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    if output.data?.mediaDetails?.contentAssetType == 2 {
                      if self.contentLevel == 0{
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        audioModel?.contentUniqID = self.muvi_uniq_id
                        audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                        self.playSingleAudioContent(audioData: audioModel ?? AudioPlayerModel(), mediadetails: output.data?.mediaDetails)
                      }
                      else {
                        self.getAllRelatedAudioContentLists(contentUuid: self.muvi_uniq_id, parentUuid: self.contentParentUuid) { success in
                          let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                          })
                          audioModel?.contentUniqID = self.muvi_uniq_id
                          audioModel?.maturityRating = self.aodEndLevelChildDetails[0].maturityRating
                          self.playChildAudio(audioData: audioModel ?? AudioPlayerModel())
                        }
                      }
                    } else {
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = self.contentUuid
                        contentData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                        self.videoData = contentData
                        self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? "00:00"
                        self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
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
                            if(self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                                self.gotoYoutubePlayer?(true)
                            } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))!{
                                self.gotoHtmlPlayer?(true)
                            } else {
                                
                                //Show the Alert if the Video Not supported or error in playing the 3rd Party Video URL
                                //Show The Alert if No Content Found
                                var noContentText = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))!"
                                var alertText = LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR)
                                var btnOkText:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
                                let alertController = self.noContentAlertController(alertText, noContentText, btnOkText)
                                self.showAlert?(alertController)
                            }
                        } else {
                            let playerData = self.videoData
                            playerData?.parentContentName = self.name
                            playerData?.childContentName = self.name
                            playerData?.contentStory = self.story ?? ""
                            self.playVideo(with: self.videoData ?? MuviPlayerModel())
                        }
                    }
                } else {
                    self.showActivityIndicator?(false)
                    print("Error")
                }
            }
        } else {
            self.noInternet?(true)
        }
    }
    
    
    //MARK: - Play Video
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false){
        self.gotoPlayerViewController?(true, data, self.PPVData?.code ?? 0)
    }
    
    //================= Payment ===================
    
    
    //MARK: - Get content parent details
    func getContentParentsDetails(_ contentDetails: [ViewAllViewModel]) {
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
            self.selectedContentUuid = contentDetails[0].movie_id ?? ""
            self.structureUuid = contentDetails[0].structureuuid ?? ""
            self.contentName = contentDetails[0].name ?? ""
            self.Isparent = "1"
            self.contentLevel = 2
        }
        //MARK: For multi part 2 level content
        else if contentDetails[0].contentLevel == 1 {
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.contentParentUuid = contentDetails[0].contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].movie_id ?? ""
            self.structureUuid = contentDetails[0].structureuuid ?? ""
            self.contentName = contentDetails[0].name ?? ""
            self.Isparent = "1"
            self.contentLevel = 1
        }
        //MARK: For single part content
        else if contentDetails[0].contentLevel == 0 {
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].movie_id ?? ""
            self.contentName = contentDetails[0].name ?? ""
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
}

extension ContentListingViewModel {
    func actionAfterPayment(){
        print("$$$$$ home child details", aodEndLevelChildDetails)

        if aodEndLevelChildDetails.count > 0 {
            self.appD.loginPlay = false
            ProgressIndicator.shared.show()
            self.checkPPVSubscriptionForEndChild(contentUuid: self.muvi_uniq_id)
            return
        }
    }
}



extension ContentListingViewModel {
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
            self.showActivityIndicator?(false)
            if filteredChildContent.isEmpty {
                print("⚠️ No content fetched, returning nil.")
                completion(false)
                return
            }
            self.allQueueAudioContents = filteredChildContent
            print("✅ Successfully fetched \(filteredChildContent.count) contents.")
            
            completion(true)
        }
    }
}

extension ContentListingViewModel{
  func formatContentName(viewAllModel:ViewAllViewModel?) -> String{
    var contentName = ""
    if viewAllModel?.contentLevel == 0{
      contentName = viewAllModel?.name ?? ""
    }
    else if viewAllModel?.contentLevel == 1{
      self.structureUuid = viewAllModel?.structureuuid ?? ""
      let levelDict = self.callContentSettingsAPI()
      if let child = levelDict[1],
         let childPrefix = child.first {
         contentName = "\(childPrefix)\(viewAllModel?.episodeNumber ?? 0)"
      }
      
    }else if viewAllModel?.contentLevel == 2{
      self.structureUuid = viewAllModel?.structureuuid ?? ""
      let levelDict = self.callContentSettingsAPI()
      if let subParent = levelDict[1],
         let subParentPrefix = subParent.first ,
         let child = levelDict[2],
         let childPrefix = child.first
      {
        contentName = "\(subParentPrefix)\(viewAllModel?.seasonNumber ?? 0)・\(childPrefix)\(viewAllModel?.episodeNumber ?? 0)"
      }
    }
    return contentName
  }

  func calculateLeftDuration(viewAllModel:ViewAllViewModel?) -> (Int,Int,Int){
    let durationLeftSec = (viewAllModel?.totalDuration ?? 0) - (viewAllModel?.playedDuration ?? 0)
    
    let hours = durationLeftSec / 3600
    let minutes = (durationLeftSec % 3600)/60
    let seconds = durationLeftSec % 60
    
    return (hours,minutes,seconds)
  }
}

extension ContentListingViewModel{
  
  //MARK:  - Play Single Audio content
  func playSingleAudioContent(audioData: AudioPlayerModel, mediadetails: MediaDetails?){
      self.appD.currentQueue.removeAll()
    let currentSong = QueueModel(name: self.endChildName, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "" , posterUrl: self.endChildPoster, bannerUrl: self.endChildBanner , content_types_id: "2", cast: self.audioCastName,0, categoryUUIDs: [], isLive: audioData.isLive ?? 0)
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
              AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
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
        
        
        var audioContentData = ContentList()
        audioContentData.contentName = self.audioContentDetails.name
        audioContentData.userType = self.audioContentDetails.userType
        audioContentData.contentCreatedBy = self.audioContentDetails.contentCreatedBy
        audioContentData.rootParentUuid = self.audioContentDetails.rootParentUuid
        audioContentData.maturityRating = self.audioContentDetails.maturityRating
        audioContentData.contentUuid = self.audioContentDetails.contentUuid
        audioContentData.contentParentUuid = self.audioContentDetails.contentParentUuid
        audioContentData.structureUuid = self.audioContentDetails.structureuuid
        audioContentData.isParent = self.audioContentDetails.isParent
        audioContentData.contentLevel = self.audioContentDetails.contentLevel
        self.appD.audioContentData.append(audioContentData)
        
        self.showAudioMiniView?(true, audioContentData, audioData, audioAdInfo)
      }
  }
}
