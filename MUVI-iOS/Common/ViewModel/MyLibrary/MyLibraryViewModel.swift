//
//  MyLibraryViewModel.swift
//  MUVI-iOS
//
//  Created by Abdul Jaafar on 06/04/26.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import UIKit

public class MyLibraryViewModel {
    let appD = UIApplication.shared.delegate as! AppDelegate
    var offsetNumber = 1;
    var limitNo = 18
    
    var myLibraryContents : [ContentList] = [ContentList]()
    
    
    /// Added : Required for child content play
    // movie url
    var movieUrl:String!
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var played_length:String = ""
    var isResume:Bool = false
    var movieUrls:String!

    var SearchString:String!
    var isSearchOn:Bool! = false
    var itemCount:Int!
    var titles:[SearchModelData] = [SearchModelData]()
    
    //App Delegate
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var sortedBy:Int = 0
    var movieID: String!
    var movieName: String = ""
    var posterImage:String = ""
    var movieGenre:String!
    var permaLink:String!
    var desc:String!
    var content_types_id:String!
    var displayName:String!
    var videoURL:String!
    var is_Episode:Bool!
    var isSorting:Bool = false
    var country:String!
    var taskID:Int!
    var connection:NSURLConnection!
    var length:Int!
    var startTime:Date!
    var internetSpeed:Double!
    var ip:String!
    var selectedTabIndex = 0;
    var index:Int = 0
    var embedUrl:String!
    var limit:String! = "10"
    var story:String!
    var is_episode:String!
    var muvi_uniq_id:String!
    var movie_stream_uniq_id:String!
    var contentUuid:String! //Previously movie_stream_uniq_id
    var is_advance:Int!
    var is_ppv:Int!
    var activityIndicator:NVActivityIndicatorView!
    var thirdparty_url:String!
    var objectC = Controller()
    var willSearchStop = false
    
    //It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var button2: UIBarButtonItem!
    var video_duration:String!
    var release_date:String!
   
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var columncount: Int = 0
    var miniInteriorSpacing: Int = 0
    var firstSearch = true
    var searchTimer: Timer!
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var controler = Muvi6ApiController()
    var bannerUrl: String = ""
    
    // for PPV data
    var PPVData: PPVCheckModel?
    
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
    var season_id = ""
    
    /// Pagination
    var searchCurrentPage = 1
    var searchTotalCount = 0
    var perPage = 12
    
    
    //Audio Content
    var audioCastName : String = ""
    var endChildName:String = ""
    var endChildPoster:String = ""
    var endChildBanner: String = ""
    var contentLevel: Int?
    var maturityRating = 0
    
    
    //Call Backs
    var reloadTableView : ((Bool, Int)-> ())?
    var showActivityIndicator : ((Bool)-> ())?
    var showNoInternetView : ((Bool)-> ())?
    var showAlert : ((UIAlertController)-> ())?
    var showNoDataAlert : ((Bool,String)-> ())?
    var showNoContentMsg : ((Bool)-> ())?
    var noInternet: ((Bool) -> ())?
    var goToLoginPage: ((Bool) -> ())?
    var allQueueAudioContents: [ContentList] = [ContentList]()
    var showAudioMiniView: ((Bool, ContentList?, AudioPlayerModel?, AudioAdInfo?)-> ())?
    var sendToPaymentViewController: ((String)-> ())?
    var showToast: ((String)-> ())?
    
    var apiIsCalling : Bool = false
    
    func showMyLibraryContents(){
        //User Id
        let defaults = UserDefaults.standard
        let id = defaults.string(forKey: "id")
        if Reachability.isConnectedToNetwork() == true {
            self.showActivityIndicator?(true)
            apiIsCalling = true
            ApiGateway.shared.getAllMyLibraryContentsList(page: self.offsetNumber, perPage: self.limitNo) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.apiIsCalling = false
                        self.showActivityIndicator?(false)
                        let totalCount = output.data?.myLibrary?.pageInfo?.totalCount ?? 0
                        if totalCount > 0 {
                            // 🚫 Prevent duplicate append
                            if self.myLibraryContents.count >= totalCount {
                                return
                            }
                            if self.offsetNumber == 1 {
                                if let data = output.data?.myLibrary?.contentList {
                                    self.myLibraryContents = data
                                }
                            }
                            else {
                                if let data = output.data?.myLibrary?.contentList {
                                    self.myLibraryContents.append(contentsOf: data)
                                }
                            }
                            self.reloadTableView?(true, output.data?.myLibrary?.pageInfo?.totalCount ?? 0)
                        }
                        else {
                            self.showNoContentMsg?(true)
                            self.reloadTableView?(false, 0)
                        }
                        
                    } else if let _ = error {
                        self.apiIsCalling = false
                        self.showActivityIndicator?(false)
                        self.showNoContentMsg?(true)
                    }
                }
            }
        } else {
            self.showActivityIndicator?(false)
            self.showNoInternetView?(true)
        }
    }
}

extension MyLibraryViewModel {
    
    //MARK: - Play Child Content Audio
    func playEndLevelChild(content: SearchModelData){
        self.getContentParentsDetails([content])
        let contentUuid = content.contentUuid
        self.content_types_id = String(describing: content.contentAssetType)
        self.muvi_uniq_id = content.contentUuid
        self.endChildName = content.movieName
        self.endChildPoster = content.posterImage
        self.endChildBanner = content.bannerImage
        self.appD.audioBannerUrl = content.posterImage
        self.contentLevel = content.contentLevel
        
        if let castDetails = content.castName {
            self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
            self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
        }
        
        var audioContentData = ContentList()
        audioContentData.contentName = self.endChildName
        audioContentData.userType = content.userType
        audioContentData.contentCreatedBy = content.contentCreatedBy
        audioContentData.rootParentUuid = content.rootParentUuid
        audioContentData.maturityRating = content.maturityRating
        audioContentData.contentUuid =  contentUuid
        audioContentData.contentParentUuid = content.contentParentUuid
        audioContentData.structureUuid = content.structureUuid
        audioContentData.isParent = content.isParent
        audioContentData.contentLevel = content.contentLevel
        self.appD.audioContentData.removeAll()
        self.appD.audioContentData.append(audioContentData)
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || (!appD.loginRequiredFreeContent && content.isFreeContent){
            self.getVideoDetails(muvi_uniq_id ?? "", contentUuid)
            return
        } else {
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
            {
                if content.isFreeContent{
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
    
    //MARK: Get content parent details
    func getContentParentsDetails(_ contentDetails: [SearchModelData]) {
        self.rootParentUuid.removeAll()
        self.contentParentUuid.removeAll()
        self.selectedContentUuid.removeAll()
        self.structureUuid.removeAll()
        self.contentName.removeAll()
        self.Isparent.removeAll()
        
        //MARK: For multi part 3 level content
        if contentDetails[0].contentLevel == 2 {
            self.rootParentUuid = contentDetails[0].rootParentUuid
            self.contentParentUuid = contentDetails[0].contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid
            self.structureUuid = contentDetails[0].structureUuid
            self.contentName = contentDetails[0].movieName
            self.Isparent = "1"
        }
        //MARK: For multi part 2 level content
        else if contentDetails[0].contentLevel == 1 {
            self.rootParentUuid = contentDetails[0].rootParentUuid
            self.contentParentUuid = contentDetails[0].contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid
            self.structureUuid = contentDetails[0].structureUuid
            self.contentName = contentDetails[0].movieName
            self.Isparent = "1"
        }
        //MARK: For single part content
        else if contentDetails[0].contentLevel == 0 {
            self.rootParentUuid = contentDetails[0].rootParentUuid
            self.selectedContentUuid = contentDetails[0].contentUuid
            self.contentName = contentDetails[0].movieName
            self.Isparent = "0"
        }
        
        print("$$$$$ rootParentUuid", self.rootParentUuid)
        print("$$$$$ contentParentUuid", self.contentParentUuid)
        print("$$$$$ selectedContentUuid", self.selectedContentUuid)
        print("$$$$$ structureUuid", self.structureUuid)
        print("$$$$$ contentName", self.contentName)
        print("$$$$$ Isparent", self.Isparent)
    }
    
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    //MARK: - Get Video Details
    open func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String){
        self.showActivityIndicator?(true)
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getVideoMediaDetails(self.muvi_uniq_id ?? "") { (output, error) in
                self.showActivityIndicator?(false)
                if let output = output {
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    
                    if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                        self.showToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                        return
                    }
                    
                    if output.data?.mediaDetails?.contentAssetType == 2 {
                        if output.data?.mediaDetails?.audioDetails?.fileUrl == nil {
                            //Show Alert
                        } else {
                            self.getAllRelatedAudioContentLists(contentUuid: self.muvi_uniq_id ?? "", parentUuid: self.contentParentUuid) { success in
                                if success {
                                    let audioModel = output.data?.mediaDetails.map({ return
                                        AudioPlayerModel(mediadetails: $0)
                                    })
                                    audioModel?.contentUniqID = self.muvi_uniq_id ?? ""
                                    self.playChildAudio(audioData: audioModel ?? AudioPlayerModel())
                                }
                            }
                        }
                    } else {
                        //Video Content
                    }
                } else {
                    self.showActivityIndicator?(false)
                }
            }
        } else {
          self.showActivityIndicator?(false)
          self.noInternet?(true)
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
    
    // MARK: - Play Audio
    func playChildAudio(audioData: AudioPlayerModel) {
        
        //Getting the index of the Selected Song
        let index = self.allQueueAudioContents.firstIndex { $0.contentUuid == audioData.contentUniqID } ?? 0
        
        // ✅ Step 2: Validate index after filtering
        guard index >= 0, index < self.allQueueAudioContents.count else {
            print("❌ Invalid index: \(index). Audio cannot be played.")
            return
        }
        
        // ✅ Step 3: Clear previous queue data
        self.appD.currentQueue.removeAll()
        self.appD.audioContentData.removeAll()
        
        print("🎵 Queue Count Before Adding: \(self.allQueueAudioContents.count)")
        
        // ✅ Step 4: Populate queue with valid audio content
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
                isLive: 0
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
        
        // ✅ Step 6: Set up current playing metadata
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
        self.appD.isAudioPlaying = true
        
        // ✅ Step 7: Handle "Start Over" functionality
        if self.appD.startOverAOD {
            self.appD.startOverAOD = false
            audioData.resumeTime = 0.0
        }
        
        // ✅ Step 8: Fetch audio ad details before playing the content
        AudioAd.shared.isAudioAdExist(audioData.ad, audioData.duration?.durationInSeconds() ?? 0) { preroll, midroll, postroll in
            
            if preroll == nil {
                // 🎵 No pre-roll ad, play the audio immediately
                //Audio live
                let audioURL: String = audioData.getAudioURL()
                AudioPlayerManager.shared.play(urlString: audioURL)
                
                if let resumeTime = audioData.resumeTime, resumeTime > 0, UserDefaults.standard.string(forKey: "Keylogin") != nil {
                    let time = CMTimeMake(value: Int64(resumeTime), timescale: 1)
                    self.appD.resumePlay = true
                    AudioPlayerManager.shared.seek(toTime: time)
                }
                
                // ✅ Step 9: Handle background ambience for "Chilling" app
                if Bundle.main.infoDictionary?["CFBundleName"] as? String == "Chilling",
                   !self.appD.defaultAmbienceSelectedFileurl.isEmpty {
                    
                    self.appD.ambiencePlayer1.playForChillingAmbience(urlString: self.appD.defaultAmbienceSelectedFileurl)
                    
                    if let ambienceVolume = defaults.float(forKey: "ambience_volume_value") as? Float {
                        self.appD.ambiencePlayer1.player?.volume = ambienceVolume
                    }
                    
                    self.appD.ambienceSoundIsPlaying = true
                }
            }
            
            // ✅ Step 10: Pass ad details & show mini player view
            let audioAdInfo = AudioAdInfo(preRoll: preroll, midRoll: midroll, postRoll: postroll)
            self.showAudioMiniView?(true, self.allQueueAudioContents[index], audioData, audioAdInfo)
        }
    }
    
    //MARK: - Payment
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
                    } else if let _ = error {
                        self.showActivityIndicator?(false)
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
        self.showActivityIndicator?(true)
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let output = output, let response = response {
                    let subscriptionData = response.value(forKey: "data") as? NSDictionary
                    let isSubscriptionEnabledData = subscriptionData?.value(forKey: "isSubscriptionEnabled") as? NSDictionary
                    self.isUserSubscribed = isSubscriptionEnabledData?.value(forKey: "is_user_subscribed") as? Bool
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
                            self.getPurchaseDetailsSubscription(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO), code: 0, isPPVEnabled: isPpvMonetizationEnabled)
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
                    print("$$$$ SubscriptionService externalIds :: \(SubscriptionService.shared.externalIds)")
                    print("$$$$ SubscriptionPlans :: \(self.appD.subscriptionPlans)")
                    
                    //MARK: Get ppv list
                    if isPPVEnabled {
                        self.callppvListApi()
                    }
                    else {
                        ProgressIndicator.shared.hide()
                        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                        if targetName == "Samuh Bhutan" || targetName == "EKEflicks" || targetName == Target.Vicaflix{
                            
                            if self.appD.targetName == Target.Vicaflix{
                                
                                self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION_UNAVAILAVLE_TO_WATCH_VIDEO_VICAFLIX))
                                
                            }else{
                                
                                self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION_UNAVAILAVLE_TO_WATCH_VIDEO))
                                
                            }
                        }else{
                            self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
                        }
                    }

                } else if let error = error {
                    self.showActivityIndicator?(false)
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
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if subscribePpvPlans!.count > 0 {
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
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
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            
                            if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_season_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_sub"
                               
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_season_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            
                            if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_unsub"
                              
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_episode_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_sub"
                               
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_episode_sub" : "")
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
                    
                    self.sendTopaymentPage(title:  LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
                } else if let _ = error {
                    self.showActivityIndicator?(false)
                }
            }
        }
    }
    //7. MARK: - Send To Payment Page
    func sendTopaymentPage(title:String, desc:String){
        self.showPaymentPageAlert = false
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        var purchaseButtonTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE)
        var btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
        if targetName != "Starrrt App" && targetName != "EKEflicks" && targetName != Target.Vicaflix {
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
}
