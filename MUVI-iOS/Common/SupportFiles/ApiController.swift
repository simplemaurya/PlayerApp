//
//  ApiController.swift
//  MUVI-iOS
//
//  Created by Manoranjan on 03/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class ApiController: NSObject {
    
//    var token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
    var userId = UserDefaults.standard.string(forKey: "id") ?? ""
    var languageCode = LanguageTranslation.shared.getLangCode()
    var appD = UIApplication.shared.delegate as? AppDelegate
    
    lazy var countryCode: String = {
        return getCountryCode()
    }()
    
    lazy var countryName: String = {
        return getCountryName()
    }()
    
    lazy var ipAddress: String = {
        return getIPAddress()
    }()
   
    static let shared = ApiController()
    private override init() {}
    
    
    func getCastDetails(_ castUuid: String, postCompleted: @escaping (CastDetailsOutputResponse?, MSError?) -> Void) {
        let castDetailsInput = CastDetailsInput.init(castUuid: castUuid, userUuid: userId, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.getCastDetails)
        
        MuviAPISDK.controller.getCastDetailsDataTask(castDetailsInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    //                    print("success :: \(response)")
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.castDetails.value + castDetailsInput.castUuid, cacheJson: response)
                    postCompleted(output, nil)
                case.failure(let error):
                    print("CastDetails error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getContentDetails(_ contentUuid: String, postCompleted: @escaping (ContentListOutputResponse?, MSError?) -> Void) {
        let contentDetailsInput = ContentDetailsInput(userUuid: userId, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.contentDetails)
        
        MuviAPISDK.controller.getContentDetailsDataTask(contentDetailsInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result{
                case .success((let output, let response)):
                    print("success :: \(output)")
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.ContentDetails.value + contentUuid, cacheJson: response)
                    postCompleted(output, nil)
                case.failure(let error):
                    print("ContentDetails error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
   func getAddOnDetails(_ contentuuid:String, postCompleted: @escaping (AddOnOutputData?, MSError?) -> Void){
       let addOnInput = AddOnInput(page: 1, perPage: 100,contentUuid: contentuuid)
       MuviAPISDK.controller.getAddOnDetailTask(addOnInput,token:getAccessTokenFromDefaults()){ (result) in
            DispatchQueue.main.async {
                switch result{
                case .success((let output, let response)):
                    print("success :: \(output)")
                    postCompleted(output,nil)
                case .failure(let error):
                    print("AddOns error :: \(error.errorDescription)")
                    postCompleted(nil,error)
                }
            }
            
        }
    }
    
    func getFeatureContentsList(page: Int, perPage: Int, postCompleted: @escaping (FeatureContentsListOutputResponse?, Int, MSError?) -> Void) {
        
        var isMiniFeature = 0
        if UserDefaults.standard.value(forKey: "mini_status") != nil && UserDefaults.standard.string(forKey: "require_registration") == "1" {
            if UserDefaults.standard.value(forKey: "mini_status") as! String == "1" {
                isMiniFeature = 2
            }
        }
        
        var featureContentList = FeatureContentsListInput(page: page, perPage: perPage, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, isMiniFeature: isMiniFeature, outputString: DataModel.FeatureContentsList)
        featureContentList.pageContent = 1
        if self.appD?.targetName == "YOADREANNE!" {
            featureContentList.perPageContent = 15
        } else if self.appD?.targetName == "Dambe Warriors" {
            featureContentList.perPageContent = 10
        } else{
            featureContentList.perPageContent = (UIDevice.current.userInterfaceIdiom == .pad) ? 10 : 5
        }
    
        
        print("featureContentList", featureContentList)
        MuviAPISDK.controller.getFeatureContentsListDataTask(featureContentList, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    print("check333 featuresection")
                    print("featurecontent success :: \(output)")
                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("featurecontent #:::: \(error.errorDescription)")
                    postCompleted(nil, featureContentList.page, error)
                    break
                }
            }
        }
    }
    
    func getFeatureContents(isMiniFeature: Int = 0, featureSectionUuid: String, userUuid: String, page: Int, perPage: Int, contentCurrentPage: Int, postCompleted: @escaping (FeatureContentsListOutputResponse?, Int, MSError?) -> Void) {

        var featureContentInput = FeatureContentsInput.init(userUuid: userUuid, featureSectionUuid: featureSectionUuid, page: page, perPage: perPage, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, isMiniFeature: isMiniFeature, outputString: DataModel.FeatureContentsList)
        featureContentInput.pageContent = contentCurrentPage
        featureContentInput.perPageContent = Utility.shared.perPageContent

        MuviAPISDK.controller.getFeatureContentsDataTask(featureContentInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    print("FeatureContents success :: \(output.featuredContentList?.featuredContentList)")

                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value + featureSectionUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("FeatureContents error :::: \(error.errorDescription)")
                    postCompleted(nil, featureContentInput.pageContent, error)
                    break
                }
            }
        }
    }
    
  func getContentListByCategory(contentCategoryUuid: String, order: String, page: Int, onlyParent: Bool, postCompleted: @escaping (ContentListOutputResponse?, Int, MSError?) -> Void) {
    let contentListInput = ContentListInput.init(userUuid: userId, page: page, order: order, contentCategoryUuid: contentCategoryUuid, onlyParent: onlyParent, perPage: Utility.shared.perPageContent, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.contentList, isPlaylist: 2)
       
        MuviAPISDK.controller.getContentCategoryListDataTask(contentListInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response, let currentPage)):
                    print("success :: \(output.contentList?.contentList)")
                    
                    if page == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.ContentList.value + contentCategoryUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("ContentList error :::: \(error.errorDescription)")
                    postCompleted(nil, contentListInput.page, error)
                    break
                }
            }
        }
    }
    
    
  func getPolicyRules(search: String = "", page: Int = 0, pageSize: Int = 20, postCompleted: @escaping (PolicyRulesOutput?, MSError?) -> Void) {
    let policyRulesInput = PolicyRulesInput.init(userUuid: userId, search: search, page: page, pageSize: pageSize)
        MuviAPISDK.controller.getPolicyRules(policyRulesInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("PolicyRules output :: \(response)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("ContentList error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Get Categories List API By Soubhagya
    func getCategoryList(page: Int, perPage: Int, postCompleted: @escaping (CategoriesListOutputResponse?, MSError?) -> Void){
        let categoriesListInput = CategoriesListInput.init(limit: page, offset: perPage, languageCode: LanguageTranslation.shared.getLangCode(), outputString: DataModel.categoriesList)
        MuviAPISDK.controller.getCategoriesListDatatask(categoriesListInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success(let output, let response):
                    postCompleted(output, nil)
                case .failure(let error):
                    print("ContentList error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                }
            }
        }
        
    }
    
    
    //Get Categories Wise Content List By Soubhagya
    func getCategoryWiseContentList(page: Int, perPage: Int, categoryUuid: String, pageContent: Int, perPageContent: Int, postCompleted: @escaping(CategoryContentListOutputResponse?, MSError?) -> Void){
        let categoriesWiseListInput = CategoriesContentList(categoryUuid: categoryUuid, page: page, perPage: perPage, pageContent: pageContent, perPageContent: perPageContent, languageCode: LanguageTranslation.shared.getLangCode(), sortBy: "", outputString: DataModel.categoriesWiseContent)
        MuviAPISDK.controller.getCategoriesWiseContentListDatatask(categoriesWiseListInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    if pageContent == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.categoryWiseContentList.value + "/id=" + categoryUuid, cacheJson: response)
                    }
                    postCompleted(output, nil)
                case .failure(let error):
                    postCompleted(nil, error)
                }
            }
        }
    }
    
    
    func getAllChildContentList(parentUuid: String, page: Int,perPage :Int = 50, postCompleted: @escaping (ChildListOutputResponse?, Int, MSError?) -> Void) {
        let allChildInput = AllchildInput(parentUuid: parentUuid, page: page, perPage: perPage, languageCode: LanguageTranslation.shared.getLangCode(), outputString: DataModel.childList)

        MuviAPISDK.controller.getAllChildContentListDataTask(allChildInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                print("result--->", result)
                switch result{
                case .success((let output, let response,let currentPage)):
                    print("success :: \(output)")
                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.childList.value + parentUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("error :::: \(error.errorDescription)")
                    postCompleted(nil, allChildInput.page, error)
                    break
                }
            }
        }
    }
    
    func getRelatedContentList(_ contentUuid: String, page: Int,perPage: Int, postCompleted: @escaping (RelatedContentOutputResponse?, Int, MSError?) -> Void) {
        
        let relatedContentInput = RelatedContentInput(parentUuid: contentUuid, page: page, perPage: perPage, languageCode: LanguageTranslation.shared.getLangCode())
        
        MuviAPISDK.controller.getRelatedContentDataTask(relatedContentInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response, let currentPage)):
                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.relatedContent.value + contentUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("RelatedContent error :::: \(error.errorDescription)")
                    postCompleted(nil, relatedContentInput.page, error)
                    break
                }
            }
        }
    }
    
    func getMediaQueue(_ contentUuid: String, playlistUuid: String = "", isEnduserPlaylist: Int = 0, postCompleted: @escaping (Bool, String, MediaQueueOutputResponse?, MSError?) -> Void) {
        
        let mediaQueueInput = MediaQueueInput(contentUuid: contentUuid, playlistUuid: playlistUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, isEnduserPlaylist: isEnduserPlaylist)
        
        MuviAPISDK.controller.getMediaQueueDataTask(mediaQueueInput, token: getAccessTokenFromDefaults()) { result in
            
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response)):
                    print("Get Media Queue success :: \(output)")
                    postCompleted(true, output.message ?? "", output, nil)
                case .failure(let error):
                    print("Get Media Queue error :::: \(error.errorDescription)")
                    postCompleted(true, error.localizedDescription, nil, error)
                }
            }
        }
        
    }
    
    func getVideoMediaDetails(_ contentUuid: String, postCompleted: @escaping (MediaVideoDetailsOutputResponse?, MSError?) -> Void) {
        let mediaDetailsInput = MediaVideoDetailsInput(contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.mediaVideoDetails)
        

        //MARK: Admacros
        let adMacros = AdMacros.shared.getAdMacrosParams()
        let adMacrosInput = AdmacroInput(playerWidth: adMacros.playerWidth,
                                         playerHeight: adMacros.playerHeight,
                                         deviceUniqueId: adMacros.deviceUniqueId,
                                         appBundle: adMacros.appBundle,
                                         appStoreURL: adMacros.appStoreURL,
                                         appName: adMacros.appName,
                                         appDomain: adMacros.appDomain,
                                         deviceMake: adMacros.deviceMake,
                                         deviceModel: adMacros.deviceModel,
                                         deviceOS: adMacros.deviceOS,
                                         userAgent: adMacros.userAgent,
                                         ipAddress: adMacros.ipAddress)
                
        MuviAPISDK.controller.getVideoMediaDetailsDataTask(mediaDetailsInput, adMacrosInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((var output, let response)):
                    print("Media details success :: \(output)")
                    output.data?.mediaDetails?.videoDetails?.subtitle?.sort { (subtitle1, subtitle2) -> Bool in
                        if let name1 = subtitle1.languageType, let name2 = subtitle2.languageType {
                            return name1 < name2
                        }
                        
                        return false
                    }
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Media details error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getTrailerMediaDetails(_ contentUuid: String, postCompleted: @escaping (MediaTrailerDetailsOutputResponse?, MSError?) -> Void) {
        let mediaDetailsInput = MediaTrailerDetailsInput(contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.mediaTrailerDetails)

        MuviAPISDK.controller.getTrailerMediaDetailsDataTask(mediaDetailsInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async{
                switch result {
                case .success(var output, let response):
                    print("TrailerMedia success :: \(output)")
                    
                    output.data?.mediaDetails?.trailerDetails?.subtitle?.sort { (subtitle1, subtitle2) -> Bool in
                        if let name1 = subtitle1.languageType, let name2 = subtitle2.languageType {
                            return name1 < name2
                        }
                        return false
                    }
                    postCompleted(output, nil)
                case.failure(let error):
                    print("TrailerMedia error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    // self.getPurchaseDetailsSubscription()
                    break
                }
            }
        }
    }
    
    func getUserDetails(postCompleted: @escaping (UserDetailsOutputResponse?, MSError?) -> Void) {
        let userDetailsInput = UserDetailsInput.init(languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode)
        MuviAPISDK.controller.getUserDetailsDataTask(userDetailsInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("GetUserDetails success :: \(output.data?.getUserDetails)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("GetUserDetails error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func updateUserProfile(userName: String, address: String, mobileNo: String, accountType: Int = 0, profilePicUrl:String = "", postCompleted: @escaping (UpdateProfileOutput?, MSError?) -> Void) {
        let updateProfileInput = UpdateProfileInput.init(mobile: mobileNo, userName: userName, address: address, accountType: 0,profilePicUrl: profilePicUrl)
        MuviAPISDK.controller.updateProfileDataTask(updateProfileInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("UpdateProfile success :: \(output)")
//                    UserDefaults.standard.set(self.name.text, forKey: "display_name")
//                    UserDefaults.standard.synchronize()
                    postCompleted(output, nil)
                case.failure(let error):
                    print("UpdateProfile error :::: \(error.errorDescription)")
                    
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func changePasswordWith(currentPassword: String, newPassword: String, confirmPassword: String, postCompleted: @escaping (ChangePasswordOutputResponse?, MSError?) -> Void){
        let changepasswordInput = ChangePasswordInput.init(password: currentPassword , newPassword: newPassword, cnfPassword: confirmPassword)
        MuviAPISDK.controller.changePasswordDataTask(changepasswordInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response)):
                    print("ChangePassword success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("ChangePassword error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getMonetizationDetails(_ contentUuid: String, postCompleted: @escaping (MonetizationDetailsOutputResponse?, MSError?) -> Void) {
        let moneTizationDetailsInput = MonetizationDetailsInput(contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.monetizationDetails)
        MuviAPISDK.controller.getMonetizationDetailsDataTask(moneTizationDetailsInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("MonetizationDetails success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("MonetizationDetails error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func isContentAuthorized(userUuid: String, contentUuid: String, postCompleted: @escaping (ContentAuthorizationOutputResponse?, MSError?) -> Void) {
        let contentAuthorizationInput = ContentAuthorizationInput.init(userUuid: userUuid, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode)
        MuviAPISDK.controller.getIsContentAuthorizedDataTask(contentAuthorizationInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response)):
                    print("IsContentAuthorized success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("IsContentAuthorized error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getSubScriptionPlans(page: Int, perPage: Int, postCompleted: @escaping (SubscriptionPlansOutputResponse?, MSError?) -> Void) {
        let planListInput = SubscriptionPlansInput(page: 1, perPage: 100, account_type: 3, device_type: 3, countryCode: countryCode, outputString: DataModel.subscriptionPlans)

        MuviAPISDK.controller.getSubScriptionPlansDataTask(planListInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response)):
                    print("SubScriptionPlans success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("SubScriptionPlans error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getSearchData(query: String, page: Int, searchType: Int = 0, isPlaylistSearch: Bool = false ,postCompleted: @escaping (SearchDataOutputResponse?, Int, MSError?) -> Void) {
        let searchInput = SearchDataInput.init(page: page, perPageOffset: Utility.shared.perPageContent, q: query, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, contentAssetType: String(searchType), content_meta_type: 3, asset_uploaded: 1 , isNormalSearch: isPlaylistSearch ? false : true)
        MuviAPISDK.controller.getSearchDataTask(searchInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    print("success :: \(output)")
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("Search error :::: \(error.errorDescription)")
                    postCompleted(nil, page, error)
                    break
                }
            }
        }
    }
    
    func getLevelConfig(postCompleted: @escaping (LevelConfigOutputResponse?, MSError?) -> Void){
        let levelConfigDataInput = LevelConfigInput(outputString: DataModel.levelConfig)
        MuviAPISDK.controller.getLevelConfigDataTask(levelConfigDataInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result{
                case .success((let output, let response)):
                    print("LevelConfig success :: \(output)")
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.levelConfig.value, cacheJson: response)
                    postCompleted(output, nil)
                case.failure(let error):
                    print("LevelConfig error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getAllConfig(postCompleted: @escaping (AllConfigDataOutputResponse?, MSError?) -> Void) {
        let getAllconfigData = AllConfigDataInput.init(languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.getAllConfigDataTask(getAllconfigData, token: getAccessTokenFromDefaults()){ (result ) in
            switch result {
            case .success((let output, let response)):
                print("getAllConfigData success :: \(output.data) \n\(response)")
//                let defaults = UserDefaults.standard
//                //ENABLE OR DISABLE API DATA CACHING
//                defaults.set(true, forKey: "APIDataCaching")
//                defaults.set(60 * 60000, forKey: "APIDataCachingExpireTime")
//                let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                
                postCompleted(output, nil)
            case .failure(let error):
                print("GetAllConfig error :::: \(error.errorDescription)")
                postCompleted(nil, error)
                break
            }
        }
    }
    
    /// Confirms the checkout process using the generated SST token.
    ///
    /// - Parameters:
    ///   - sstToken: SST token generated for the selected subscription plan.
    ///   - postCompleted: Returns the checkout response on success or an error on failure.
    func confirmCheckout(
        sstToken: String,
        postCompleted: @escaping (ConfirmCheckoutOutput?, MSError?) -> Void
    ) {
        let input = ConfirmCheckoutInput(
            token: getAccessTokenFromDefaults(),
            sstToken: sstToken
        )
        
        MuviAPISDK.controller.confirmCheckout(input) { result in
            switch result {
            case .success((let output, _)):
                postCompleted(output, nil)
                
            case .failure(let error):
                postCompleted(nil, error)
            }
        }
    }
    
    /// Generates an SST token for the selected subscription plan and pricing.
    ///
    /// - Parameters:
    ///   - planUUID: Unique identifier of the selected subscription plan.
    ///   - pricingUUID: Unique identifier of the selected pricing option.
    ///   - postCompleted: Returns the generated SST response on success or an error on failure.
    func generateSST(
        planUUID: String,
        pricingUUID: String,
        postCompleted: @escaping (GenerateSSTOutput?, MSError?) -> Void
    ) {
        let input = GenerateSSTInput(
            token: getAccessTokenFromDefaults(),
            planUUID: planUUID,
            pricingUUID: pricingUUID
        )
        
        MuviAPISDK.controller.generateSSTToken(input) { result in
            switch result {
            case .success((let output, _)):
                postCompleted(output, nil)
                
            case .failure(let error):
                postCompleted(nil, error)
            }
        }
    }
    
    /// Cancels an active subscription using the provided subscription UUID.
    ///
    /// - Parameters:
    ///   - subscriptionUUID: Unique identifier of the subscription to be cancelled.
    ///   - postCompleted: Returns the cancellation response on success or an error on failure.
    func cancelSubscription(
        subscriptionUUID: String = "",
        postCompleted: @escaping (CancelSubscriptionOutput?, MSError?) -> Void
    ) {
        let input = CancelPlanInput(
            token: getAccessTokenFromDefaults(),
            subscriptionUUID: subscriptionUUID,
            cancelReasonUUID: "8"
        )
        
        MuviAPISDK.controller.CancelSubscriptionDataTask(input) { result in
            switch result {
            case .success((let output, _)):
                postCompleted(output, nil)
                
            case .failure(let error):
                postCompleted(nil, error)
            }
        }
    }
    
    func checkGeoBlock() {
        let geoBlockInput = CheckGeoBlockInput(ipAddress: UserDefaults.standard.string(forKey: "ip") ?? "")
        MuviAPISDK.controller.checkGeoBlockDataTask(input: geoBlockInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    
                    let geoBlockOutput = output.data
        
                    if geoBlockOutput?.available ?? true {
                        result.map({ tt in
                            let data = tt.1.object(forKey: "data") as? NSDictionary
                            let location_details = data?.value(forKey: "location_details") as? NSDictionary
                            let country_code = location_details?.value(forKey: "country_code") ?? ""
                            UserDefaults.standard.setValue(country_code, forKey: "country_code")
                            print("$$$ Analytics cc:", country_code)
                        
                        })
                     
                    }
                    else {
                        self.appD?.isGeoBlockRestricted = false
                        self.appD?.geoBlockErrorMsg = output.message ?? "This app is not available in your country."
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showGeoBlockRestriction"), object: nil)
                    }
                    
                case .failure(let error):
                    print("Geoblock error ::\(error.errorDescription)")
//                    self.showGeoBlockAlert(msg: "This app is not available in your country.")
                }
            }
        }
    }
    
  func registerUser(fullName: String, email: String, mobile: String, password: String, referralCode: String, postCompleted: @escaping (RegisterUserOutputResponse?, MSError?) -> Void) {
        let deviceID = self.getUniqueDeviceIdentifierAsString()
        let registerUserInput = RegisterUserInput.init(token: ":app_token", fullName: fullName, mobile: mobile, email: email, password: password, deviceId: deviceID,referralCode:referralCode, marketingConsent: "")
        MuviAPISDK.controller.registerUserDataTask(registerUserInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("success :: \(output)")
                    //self.appd.logOutStatus = 0
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                    UserDefaults.standard.set("YES", forKey: "Keylogin")
                    UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                    UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                    UserDefaults.standard.set(password, forKey: UDKey.PASSWORD)
                    UserDefaults.standard.set(output.data?.mobile != nil ? output.data?.mobile : mobile, forKey: UDKey.MOBILE_NO)
                    //UserDefaults.standard.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                    UserDefaults.standard.set(output.data?.name, forKey: UDKey.DISPLAY_NAME)
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: output.data?.name ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: output.data?.email ?? "")
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.set(0, forKey: "logOutStatus")
                    // Utility.shared.token = output.token ?? ""
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("RegisterUser error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func loginUser(email: String, password: String,mobileNo: String, deviceId: String, fcmToken: String, postCompleted: @escaping (LoginUserOutputResponse?, MSError?) -> Void) {
        let loginInput = LoginUserInput(email: email, password: password, mobileNo: mobileNo, deviceInfo: "iPhone", deviceId: deviceId, osVersion : "", fcmToken : fcmToken)
        MuviAPISDK.controller.loginUserDataTask(loginInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    print("success :: \(output)")
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                    UserDefaults.standard.set("YES", forKey: "Keylogin")
                    UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                    UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                    UserDefaults.standard.set(password, forKey: UDKey.PASSWORD)
                    UserDefaults.standard.set(output.data?.mobile != nil ? output.data?.mobile : mobileNo, forKey: UDKey.MOBILE_NO)
                    //UserDefaults.standard.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                    UserDefaults.standard.set(output.data?.name, forKey: UDKey.DISPLAY_NAME)
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: output.data?.name ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: output.data?.email ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: "")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.set(0, forKey: "logOutStatus")
                    UserDefaults.standard.set(1, forKey: "searchUserLogin")
                    // Utility.shared.authToken = output.token ?? ""
                    // self.appd.logout_value = false
                    postCompleted(output, nil)
                case.failure(let error):
                    print("LoginUser error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func forgotPassword(email: String, postCompleted: @escaping (ForgotPasswordOutputResponse?, String?) -> Void) {
        let app_token = UserDefaults.standard.value(forKey: "app_token") as? String
        let forgotpasswordInput = ForgotPasswordInput.init(token: app_token ?? "", email: email, generatePwd: true, languageCode: LanguageTranslation.shared.getLangCode())
        
        MuviAPISDK.controller.forgotPasswordDataTask(forgotpasswordInput, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("success :: \(output)")
                    postCompleted(output, output.message)
                case.failure(let error):
                    print("error :::: \(error.errorDescription)")
                    postCompleted(nil, "\(error.errorDescription)")
                    break
                }
            }
        }
    }
    
    func planLists(page: Int, perPage: Int, postCompleted: @escaping (MyPlansOutputResponse?, MSError?) -> Void){
        let myplansInput = MyPlansInput(userUuid: userId, page: 1, perPage: 10)
       
        MuviAPISDK.controller.getMyPlansDataTask(myplansInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                
                switch result {
                case .success((let output, let response)):
                    print("PlanList success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("PlanList error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
//    func subscriptionActivation(planId: String,outSourceUserId: String, outSourcePlanId: String, postCompleted: @escaping (SetSubscriptionActivationOutput?, MSError?) -> Void){
//        let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token", planId: planId, deviceType: "3", outSourceUserId: outSourceUserId, outSourcePlanId: outSourcePlanId)
//        MuviAPISDK.controller.setSubscriptionActivationDataTask(setSubscriptionActivationInput, token: token){ (result ) in
//            DispatchQueue.main.async {
//                switch result {
//                case .success(let output, let response):
//                    print("success :: \(output)")
//                    
//                    postCompleted(output, nil)
//                  
//                case.failure(let error):
//                   
//                    print("PlanList error :::: \(error.errorDescription)")
//                    postCompleted(nil, error)
//                  
//                    break
//                }
//            }
//        }
//    }
    
    func paymentHistory(postCompleted: @escaping (PaymentHistoryOutputResponse?, MSError?) -> Void){
        let paymentHistoryInput = PaymentHistoryInput(page: 1, perPage: 50, userUuid: userId, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.paymentHistory)
        MuviAPISDK.controller.getPaymentHistoryDataTask(paymentHistoryInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                print(result)
                switch result {
                case .success((let output, let response)):
                    print("paymentHistory success :: \(output)")
                    
                    postCompleted(output,nil)
                
                case.failure(let error):
                    print("PaymentHistory error :::: \(error.errorDescription)")
                    postCompleted(nil,error)
                   
                    break
                }
            }
        }
    }
    func acessToken(postCompleted: @escaping (Bool, MSError?) -> Void){
        let userTokenDetails = UserTokenDetailsInput.init(appID: Utility.shared.appID, secretKey: Utility.shared.secretKey)
        
        MuviAPISDK.controller.getUserTokenDetailsDataTask(userTokenDetails) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let responsee)):
                    print("token ::::: \(String(describing: output.response))")
                    UserDefaults.standard.set(output.response?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.response?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.synchronize()
                    postCompleted(true,nil)
                case .failure(let error):
                    print("Refresh Token Error: \(error.errorDescription)")
                    postCompleted(false,error)
                }
            }
        }
    }
    
    func contactUsCall(email: String, firstname: String, lastname: String, message: String, postCompleted: @escaping (NSDictionary?, MSError?) -> Void) {
        let storeEmail:String = UserDefaults.standard.value(forKey: "store_email") as? String ?? ""
        let contactusInput = ContactUsInput(firstname: firstname, lastname: lastname, email: email, phone: "", reason: "Others", message: message, storeemail: storeEmail)
        let token = getAccessTokenFromDefaults()
        
        MuviAPISDK.controller.contactUsDataTask(contactusInput, token: token){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("contactUs success :: \(response)")
                    postCompleted(response, nil)
                case.failure(let error):
                    print("contactUs error :::: \(error.errorDescription)")
                    postCompleted(nil,error)
                    break
                }
            }
        }
    }
    
    func reFreshToken(postCompleted: @escaping (Bool, MSError?) -> Void){
        let token = UserDefaults.standard.string(forKey:"refreshToken")!
        MuviAPISDK.controller.refreshTokenDataTask(token: token){ (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let _response)):
                    print("token ::::: \(output.response)")
                    
                    UserDefaults.standard.set(output.response?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.response?.refreshToken, forKey: "refreshToken")
                   postCompleted(true,nil)
                case .failure(let error):
                    print("Refresh Token Error: \(error.errorDescription)")
                    self.appD?.isrefreshTokenPass = false
                    postCompleted(false,error)
                
                }
            }
        }
    }
    func privacy() {
        let appFormDatainput = AppFormDataInput(outputString: DataModel.appFormData)
        MuviAPISDK.controller.getAppFormDataTask(appFormDatainput, token: getAccessTokenFromDefaults()){ (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let _response)):
                    print("token ::::: \(String(describing: output.data))")
                    // self.appD?.isrefreshTokenPass = true
                    for i in (0..<(output.data?.section?[0].code!.count)!) {
                        let nodelabel = output.data?.section?[0].code?[i].nodeLabel ?? ""
                        if nodelabel == "Privacy Policy URL"{
                            UserDefaults.standard.set(output.data?.section?[0].code?[i].nodeValue, forKey: "nodeValue")
                            
                        }else{
                            
                        }
                    }
                    
                case .failure(let error):
                    print("Refresh Token Error: \(error.errorDescription)")
                    self.appD?.isrefreshTokenPass = false
                    
                //                        self.byPassRefreshToken()
                
                }
            }
        }
    }
    func ipAddress(postCompleted: @escaping (Bool, MSError?) -> Void){
        let url: String = "https://api.ipify.org/?format=json"
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "GET"
        var _: NSError?
        
        let task = session.dataTask(with: request) { (data, response, error) in
            guard let data = data else {
                return
            }
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJSON = json {
                    
                    if let ipAddr = parseJSON["ip"] as? String {
                        print("ipAddr === \(ipAddr)")
                        let defaults = UserDefaults.standard
                        defaults.set(ipAddr, forKey: "ip")
                        
                        defaults.synchronize()
                        
                        //self.callForCheckGeoBlock()
                    }
                    postCompleted(true, nil)
                    return
                }
            } catch {
                print("error")
                postCompleted(false, nil)
            }
        }
        task.resume()
    }
    func callVdApi(postCompleted: @escaping (VDOutputModel?,MSError?) -> Void){
        MuviAPISDK.controller.vdAPIDataTask(getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((var output, let response, let apppagesData)):
                    print("contactUs success :: \(output)")
                  
                    self.appD?.parseVDForPages(json: apppagesData ?? [:])
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.vdResponce.value, cacheJson: response)
                    
                    postCompleted(output, nil)
                case .failure(let error):
                    postCompleted(nil,error)
                    break
                }
            }
        }
    }
    //mediaType: 1- vod, aod: 2
    func callMediaLog(contentUuid: String,seasonUUID: String, playedLength: String, contentType: String, mediaType: String, resumeTime: String, watchStatus: String, contentParentUuid: String, isPlaylist: Int, isDrm: Int = 0, mediaDuration: Double, timeStamp : String, maturityRating : Int = 0, customData: MediaLogCustomData) {
        var mediaLogInput = MediaLogInput()
        mediaLogInput.contentUuid = contentUuid
        mediaLogInput.deviceType = "3"
        mediaLogInput.ipAddress = ipAddress
        mediaLogInput.country = countryName
        mediaLogInput.countryCode = countryCode
        mediaLogInput.contentType = contentType
        mediaLogInput.mediaType = mediaType
        if seasonUUID != contentParentUuid{
            mediaLogInput.contentSeasonUuid = seasonUUID
        }
        // 1. 1. Played length and resume time will be round off
        // 2. media duration will be in decimal
        // Converting the playedLength and resumeTime to Double, round off, and then convert back to String
        if let playedLengthDouble = Double(playedLength), let resumeTimeDouble = Double(resumeTime) {
            if playedLengthDouble.isNaN || playedLengthDouble.isInfinite {
                mediaLogInput.playedLength = "0.0"
            } else {
                mediaLogInput.playedLength = String(Int(playedLengthDouble.rounded()))
            }
            if resumeTimeDouble.isNaN || resumeTimeDouble.isInfinite {
                mediaLogInput.resumeTime = "0.0"
            } else {
                mediaLogInput.resumeTime = String(Int(resumeTimeDouble.rounded()))
            }
        } else {
            mediaLogInput.playedLength = "0.0"
            mediaLogInput.resumeTime = "0.0"
        }
        
        mediaLogInput.watchStatus = watchStatus
        mediaLogInput.languageCode = LanguageTranslation.shared.getLangCode()
        mediaLogInput.contentParentUuid = contentParentUuid
        mediaLogInput.isPlaylist = isPlaylist
        mediaLogInput.isDrm = isDrm
        mediaLogInput.customData = customData
        mediaLogInput.mediaDuration = mediaDuration
        mediaLogInput.profileUuid = (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil ? UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) : ""
        if maturityRating != 0{
            mediaLogInput.contentMaturityRating = maturityRating
        }
        
        print("$$$ Analytics: \(mediaLogInput)")

        guard let token = UserDefaults.standard.string(forKey:"jwtToken") else { return }
        MuviAPISDK.controller.mediaLogDataTask(mediaLogInput, timeStamp: timeStamp, token: token) { (result ) in
            switch result {
            case .success((let output, let response)):
                print("MediaLog success :: \(response)")
                break
            case.failure(let error):
                print("MediaLog error :::: \(error.errorDescription)")
                
                break
            }
        }
    }
    
    func getOfflineViewRemainingTime(_ params : Dictionary<String, String>,
                                     url : String,
                                     postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ accessExpiryTime : Int,_ createdDate : Int,_ downloadCompleteMsg: String) -> ()) {
            
            var request = URLRequest(url: URL(string: url)!)
            
            let session = URLSession.shared
            request.httpMethod = "GET"
     
            for index:Int in 0  ..< params.keys.count {
                request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
            }
            request.setValue(UserDefaults.standard.string(forKey: "LangChoose") ?? "en", forHTTPHeaderField: "lang_code")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            let task = session.dataTask(with: request) { (data, response, error) in
                guard let data = data else{
                    return
                }
                
                var json:NSDictionary!
                do {
                     json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                     
                     if let parseJson = json{
                    
                        if let success = parseJson["code"] as? Int {
                            print("Succes: \(success)")
                            
                            if success == 200{
                                var accessExpiryTime = 0
                                
                                if let accessTime =  json["access_expiry_time"] as? Int{
                                    accessExpiryTime = accessTime
                                }else if let accessTime =  json["access_expiry_time"] as? String{
                                    accessExpiryTime = Int(accessTime) ?? 0
                                }else{
                                    accessExpiryTime = 0
                                }
                               
                                let createdDate = json["created_date"] as? Int ?? 0
                                let downloadCompleteMsg = json["download_complete_msg"] as? String ?? ""
                                print(downloadCompleteMsg)
                                postCompleted(true, json["msg"] as? String ?? "",accessExpiryTime,createdDate, downloadCompleteMsg)
                                
                            }
                            else{
                                postCompleted(false, json["msg"] as? String ?? "",0,0, "")
                            }
                            
                        }
                        return
                    }
                    else {
                        
                        postCompleted(false, json["msg"] as? String ?? "",0,0, "")
                    }
                }
                catch {
                    postCompleted(false, "Error",0,0, "")
                }
            }
            task.resume()
        }
    
    /// For Pallyon Offline License
        /// - Parameters:
        ///   - params: parameter dictionary
        ///   - url: URL for the API Call
        ///   - postCompleted: to get the response
        func getOfflineLicenseTokenWebService(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data: OfflineLicenseTokenModel) -> ()) {
            
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
            request.setValue("2", forHTTPHeaderField: "license_type")
            request.setValue("2", forHTTPHeaderField: "drm_provider")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.setValue((UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0"), forHTTPHeaderField: "internet_speed")
            request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
            request.setValue(UserDefaults.standard.string(forKey: "id") ?? "", forHTTPHeaderField: "user_id")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    
                    postCompleted(false, "Error", OfflineLicenseTokenModel())
                    return
                }
                do {
                    let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary ?? NSDictionary()
                    
                    if((json["code"] as? Int ?? 0) == 200){
                        var offlineLicenseToken = OfflineLicenseTokenModel()
                        offlineLicenseToken.offlineLicenseUrl = json["offline_license_url"] as? String ?? ""
                        offlineLicenseToken.offlineLicenseToken = json["offline_license_token"] as? String ?? ""
                        postCompleted(true, json["msg"] as? String ?? "", offlineLicenseToken)
                    }
                    else{
                        postCompleted(false, "Error", OfflineLicenseTokenModel())
                    }
                }
                catch {
                    postCompleted(false, "Error", OfflineLicenseTokenModel())
                }
            })
            task.resume()
        }

    func getPartnerContentsList(userUuid: String, page: Int, perPage: Int,caller: String, contentUuid: String, userType: String, onlyParent: Bool, ugcContentType: Int, postCompleted: @escaping (PartnerContentListOutputResponse?, Int, MSError?) -> Void) {
        var partnerContentList = PartnerContentListInput(userUuid: userUuid, page: page, perPage: perPage, caller: caller, contentUuid: contentUuid, userType: userType, onlyParent: onlyParent, ugcContentType: ugcContentType)
        
        MuviAPISDK.controller.partnerContentListDataTask(partnerContentList, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    print("featurecontent success :: \(output)")
                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.ContentList.value  + userUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("featurecontent #:::: \(error.errorDescription)")
                    postCompleted(nil, partnerContentList.page, error)
                    break
                }
            }
        }
    }
    
    func sendOtp(emailId: String = "", username: String = "", mobileNumber: String, requestEventType:String, postCompleted: @escaping (SendOtpOutput?, MSError?) -> Void) {
        let sendOtpInput = SendOtpInput(otp_request_event_type: requestEventType, otp_request_mobile: mobileNumber, otp_request_email: emailId, username: username)
        MuviAPISDK.controller.sendOtpDataTask(sendOtpInput, getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success(let output, let response):
                    print("success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("SendOtp error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func resendOtp(mobileNumber:String,requestEventType:String, emailId: String, username: String, postCompleted: @escaping (ResendOtpOutput?, MSError?) -> Void) {
        let resendOtpInput = ResendOtpInput(otp_request_event_type: requestEventType, otp_request_mobile: mobileNumber, resend_otp_request: true, otp_request_email: emailId, username: username)
        MuviAPISDK.controller.reSendOtpDataTask(resendOtpInput, getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success(let output, let response):
                    print("success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("SendOtp error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func postReview(userUuid: String,contentUuid: String, rating: Int, comment: String, isDisabled: Bool = false, postCompleted: @escaping (ReviewRatingOutput?, MSError?) -> Void) {
        let reviewRatingInput = ReviewRatingInput(userUuid: userUuid, contentUuid: contentUuid, rating: rating, comment: comment, isdisabled: isDisabled)
        
        MuviAPISDK.controller.addReviewandRatingDataTask(reviewRatingInput,getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("postreview success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("postreview #:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }

    
    func validateOtp(mobileNumber:String, emailId: String, username: String, otp:String,requestEventType:String, postCompleted: @escaping (ValidateOtpOutput?, MSError?) -> Void) {
        let validateOtpInput = ValidateOtpInput(otp_request_event_type: requestEventType,otp_request_mobile: mobileNumber, otp_value: otp, otp_request_email: emailId, username: username)
        MuviAPISDK.controller.validateOtpDataTask(validateOtpInput, getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success(let output, let response):
                    print("success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("SendOtp error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    func reviewListing(contentUuid: String,contentName:String, page: Int, perPage: Int,postCompleted: @escaping (ReviewListingOutput?, MSError?,Int) -> Void) {
        let reviewListingInput = ReviewListingInput(contentUuid: contentUuid, page: page, perPage: perPage)
        
        MuviAPISDK.controller.reviewandRatingListingDataTask(reviewListingInput,getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response,let currentPage)):
                    print("reviewListing success :: \(output)")
                    
                    postCompleted(output, nil,currentPage)
                case.failure(let error):
                    print("reviewListing Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error,reviewListingInput.page)
                    break
                }
            }
        }
    }
    
    //MARK: Push Notification
    func saveDeviceDetails(appToken: String, deviceUUID: String, fcmToken: String, userUuid: String, postCompleted: @escaping (Bool?, String?) -> Void) {
        let inputParameters:SaveDeviceDataInput = SaveDeviceDataInput(appToken: appToken, deviceId: deviceUUID, fcmToken: fcmToken, userUuid: userUuid, deviceType: 3)
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
    
        print("$$$ save device details: \(inputParameters)")
              
        MuviAPISDK.controller.saveDeviceDataTask(inputParameters, token) { result in
            DispatchQueue.main.async {
                print("$$$ save device details: \(result)")
                switch result {
                    
                case .success((let output, let response)):
                    if output.code == 200 {
                        postCompleted(true, nil)
                        return
                    }
                    
                    postCompleted(false, nil)
                    return
                    
                case.failure(let error):
                    postCompleted(false, error.localizedDescription)
                    break
                }
            }
        }
    }
    
    func getAllNotificationList(page: Int, perPage: Int, postCompleted: @escaping(NotificationDataListOutput?, String, Bool) -> Void) {
        let inputParameters = NotificationDataListInput(appToken: ":app_token", productKey: ":product_key", subscriber: ":notification_subscriber", subscriberAppToken: ":muvi_app_token", searchKey: "", page: page, perPage: perPage, deviceType: "ios")
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
       
        MuviAPISDK.controller.getAllNotificationListDataTask(inputParameters, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                    
                case .success((let output, let response)):
                    if output.code == 200 {
                        postCompleted(output, "", true)
                        return
                    }
                    
                    postCompleted(nil, output.message ?? "", false)
                    return
                    
                case.failure(let error):
                    postCompleted(nil, error.localizedDescription, false)
                    break
                }
            }
        }
    }
    
    func getNotificationStatus(pushnotificationuuid: String, status: Int, readall: Bool, postCompleted: @escaping(String, Bool) -> Void) {
        let inputParameters = NotificationStatusInput(pushNotificationUuid: pushnotificationuuid, status: status, readAll: readall)
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
       
        MuviAPISDK.controller.getNotificationStatusDataTask(inputParameters, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                    
                case .success((let output, let response)):
                    if output.code == 200 {
                        postCompleted(output.message ?? LanguageTranslation.shared.getLangString(key: LanguageKey.STATUS_UPDATED_SUCCESSFULLY), true)
                        return
                    }
                    
                    postCompleted(output.message ?? LanguageTranslation.shared.getLangString(key: LanguageKey.UNABLE_TO_UPDATE_NOTIFICATION_STATUS), false)
                    return
                    
                case.failure(let error):
                    if error.errorCode == 204 {
                        postCompleted(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA_FOUND), false)
                        break
                    }
                    postCompleted(error.localizedDescription, false)
                    break
                }
            }
        }
    }
    
    func getProfileList(postCompleted: @escaping (ProfileListOutput?, MSError?) -> Void) {
        let profileListInput = ProfileListInput()
        
        MuviAPISDK.controller.getProfileListTask(profileListInput,token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("getProfileList success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("getProfileList Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func addProfile(profileName: String,avatarUuid:String, enduserMaturityRatingUuid: String, enduserMaturityRatingMinAge: String,postCompleted: @escaping (AddProfileOutput?, MSError?) -> Void) {
        let addProfileInput = AddProfileInput(profileName: profileName, avatarUuid: avatarUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid, enduserMaturityRatingMinAge: enduserMaturityRatingMinAge)
        
        MuviAPISDK.controller.addProfileDataTask(addProfileInput,token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("addProfile success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("addProfile Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func updateProfile(profileName: String,avatarUuid:String, enduserMaturityRatingUuid: String, enduserProfileUuid: String, enduserMaturityRatingMinAge:Int, postCompleted: @escaping (UpdateProfileOutput?, MSError?) -> Void) {
        let updateProfileInput = UpdateMultiProfileInput(profileName: profileName, avatarUuid: avatarUuid, enduserProfileUuid: enduserProfileUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid,enduserMaturityRatingMinAge:enduserMaturityRatingMinAge)
        
        MuviAPISDK.controller.updateMultiProfileDataTask(updateProfileInput,token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("updateProfile success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("updateProfile Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func deleteProfile(enduserProfileUuid: String,postCompleted: @escaping (DeleteProfileOutput?, MSError?) -> Void) {
        let deleteProfileInput = DeleteProfileInput(enduserProfileUuid: enduserProfileUuid)
        
        MuviAPISDK.controller.deleteProfileDataTask(deleteProfileInput,token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("deleteProfile success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("deleteProfile Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    /// Fetches the available avatar profile images for the user.
    ///
    /// - Parameter postCompleted: Completion handler that returns the profile image
    ///   data on success or an error if the request fails.
    func getProfileImage(postCompleted: @escaping (ProfileImageOutputData?, MSError?) -> Void) {
        
        MuviAPISDK.controller.getProfileImageTask(
            token: getAccessTokenFromDefaults(),
            postCompleted: { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success((let output, _)):
                        postCompleted(output, nil)

                    case .failure(let error):
                        postCompleted(nil, error)
                    }
                }
            }
        )
    }
    
    func getProfileTokenDetail(enduserProfileUuid: String, enduserMaturityRatingUuid: String,enduserMaturityRatingMinAge:Int, postCompleted: @escaping (GetProfileTokenDetailOutput?, MSError?) -> Void) {
        let profileTokenDetailInput = ProfileTokenDetailInput(enduserProfileUuid: enduserProfileUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid, enduserMaturityRatingMinAge: enduserMaturityRatingMinAge)
        
        MuviAPISDK.controller.getProfileTokenDetailTask(profileTokenDetailInput,token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("profileTokenDetail success :: \(output)")
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("profileTokenDetail Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    func getContentMaturityList(postCompleted: @escaping (ContentMaturityListOutput?, MSError?) -> Void){
        let input = ContentMaturityListInput(languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.getContentMaturityDataTask(input, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("ContentMaturity success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("ContentMaturity Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
            
        }
    }
    
    func verifySignInCode(tvCode:String,postCompleted: @escaping (VerifySigninCodeOutput?, MSError?) -> Void){
        let input = VerifySignInCodeInput(signinCode: tvCode)
        MuviAPISDK.controller.verifySignInCode(input, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("VerifySigninCode success :: \(output)")
                    
                    postCompleted(output, nil)
                case.failure(let error):
                    print("VerifySigninCode Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
            
        }
    }
    
    
    //Playlists APIs
    func getPlaylistLists(accountType: Int, playlistContentPerPage: Int, playlistContentPage: Int, perPage: Int, page: Int, contentAssetType : String, postCompleted:  @escaping(UserPlaylistListsOutputResponse?, MSError?) -> Void){
        
        let playlistInput = UserPlaylistListsInput(page: page, perPage: perPage, playlistContentPage: playlistContentPage, playlistContentPerPage: playlistContentPerPage, outputString: DataModel.PlaylistListsData , userUuid: ":me", userType: ":user_type", accountType: accountType, contentAssetType: contentAssetType, languageCode: LanguageTranslation.shared.getLangCode())
        
        MuviAPISDK.controller.getPlaylistListsDataTask(input: playlistInput , token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Create Playlist
    func createUserPlaylist(playlistName: String, playlistType: Int, accountType: String, playlistItems: [String], postCompleted:  @escaping(CreatePlaylistsOutputResponse?, MSError?) -> Void){
        // Determine if playlist items exist
        let isPlaylistItems = !playlistItems.isEmpty
        
        let playlistCreateInput = CreatePlaylistListsInput(playlistName: playlistName, playlistType: playlistType, accountType: accountType, playlistItems: playlistItems, isPlaylistItems: isPlaylistItems, languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.createPlaylistListDataTask(input: playlistCreateInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Delete End User Playlist
    func deleteEndUserPlaylist(playlistUuid: String, postCompleted:  @escaping(DeleteUserPlaylistOutputResponse?, MSError?) -> Void){
        let deletePlaylistInput = DeleteUserPlaylistInput(playlist_uuid: playlistUuid, languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.deletePlaylistListDataTask(input: deletePlaylistInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Edit End User Playlist
    func editEndUserPlaylist(playlistUuid: String, playlistName: String, playlistType: Int, accountType: String, postCompleted: @escaping(EditUserPlaylistOutputResponse?, MSError?) -> Void) {
        let editPlaylistInput = EditUserPlaylistInput(playlist_uuid: playlistUuid, playlistName: playlistName, playlistType: playlistType, accountType: accountType, languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.updatePlaylistListDataTask(input: editPlaylistInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Mapped Playlist
    func mappedPlaylistContent(playlistUuid: String, contentUuid: String,postCompleted: @escaping(MappedPlaylistContentOutputResponse?, MSError?) -> Void){
        let mappedPlaylistInput = MappedPlaylistContentInput(playlist_content_uuid: contentUuid, playlist_parent_uuid: playlistUuid, languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.mappedContentToPlaylistListDataTask(input: mappedPlaylistInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Mapped Playlist
    func removedPlaylistContent(playlistUuid: String, contentItems: [String],postCompleted: @escaping(RemovedPlaylistContentOutputResponse?, MSError?) -> Void){
        let removedPlaylistInput = RemovedPlaylistContentInput(playlist_uuid: playlistUuid, playlist_items: contentItems, languageCode: LanguageTranslation.shared.getLangCode())
        MuviAPISDK.controller.removedContentToPlaylistListDataTask(input: removedPlaylistInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    //Mapped Playlist
    func mappedMultiplePlaylistsContent(contentUuid: String, playlistUuid: String,postCompleted: @escaping(MappedMultiplePlaylistOutputResponse?, MSError?) -> Void){
        let multiplePlaylistInput = MappedMultiplePlaylistInput(playlist_content_uuid: contentUuid, playlist_parent_uuid: playlistUuid, languageCode: LanguageTranslation.shared.getLangCode())
        
        MuviAPISDK.controller.mappedContentToMultiplePlaylistsDataTask(input: multiplePlaylistInput, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    print("Playlist Response success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("Playlist Response Error#:::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    // Notification Prefrence Settings
    func changeNotificationPrefrence( notificationPrefrence: Int, deviceID: String, endUserUUid: String, postCompleted: @escaping (Bool, MSError?) -> Void){
        var input = NotificationSettingsInput(enduserProfileUuid: endUserUUid, deviceId: deviceID, notificationPrefrence: notificationPrefrence)
        MuviAPISDK.controller.changeNotificationSettingDataTask(input, token: getAccessTokenFromDefaults()) { (success, error) in
            DispatchQueue.main.async {
                if success {
                    postCompleted(true,error)
                }
                else{
                    postCompleted(false,error)
                }
            }
        }
    }
    
    // Fetch Notification Prefrence Settings
    func fetchNotificationPrefrence( notificationPrefrence: Int, deviceID: String, endUserUUid: String, postCompleted: @escaping (Bool,Int, MSError?) -> Void){
        var input = NotificationSettingsInput(enduserProfileUuid: endUserUUid, deviceId: deviceID, notificationPrefrence: notificationPrefrence)
        MuviAPISDK.controller.fetchNotificationSettingDataTask(input, token: getAccessTokenFromDefaults()) { (success,prefrence, error) in
            DispatchQueue.main.async {
                if success {
                    postCompleted(true,prefrence,nil)
                }
                else{
                    postCompleted(false,prefrence,error)
                }
            }
        }
    }
    
    // Login Using Google SSO
    func loginUsingSSO(email: String,mobileNo: String,name: String,sso:String, deviceId: String, fcmToken: String, postCompleted: @escaping (LoginUserOutputResponse?, MSError?) -> Void) {
        let deviceID = self.getUniqueDeviceIdentifierAsString()
        let input = RegisterUserInput(token: ":app_token", fullName: name, mobile: mobileNo, email: email, password: "", deviceId: deviceID, referralCode: "", marketingConsent: "")
        MuviAPISDK.controller.loginUserWithSSOCredentials(input, SSO: sso, token: getAccessTokenFromDefaults()){ (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success(let output, let response):
                    print("success :: \(output)")
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                    UserDefaults.standard.set("YES", forKey: "Keylogin")
                    UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                    UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                  //  UserDefaults.standard.set(password, forKey: UDKey.PASSWORD)
                    UserDefaults.standard.set(output.data?.mobile != nil ? output.data?.mobile : mobileNo, forKey: UDKey.MOBILE_NO)
                    //UserDefaults.standard.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                    UserDefaults.standard.set(output.data?.name, forKey: UDKey.DISPLAY_NAME)
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: output.data?.name ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: output.data?.email ?? "")
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    print(output.data?.accessToken)
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.set(0, forKey: "logOutStatus")
                    UserDefaults.standard.set(1, forKey: "searchUserLogin")
                    // Utility.shared.authToken = output.token ?? ""
                    // self.appd.logout_value = false
                    postCompleted(output, nil)
                case.failure(let error):
                    print("LoginUser error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    
    
    func getResumeStatus(_ contentUuid: String,_ contentParentUUID :String, _ isParent : Int, _ isPlaylist: Int, _ isEndUserPlaylist: Bool, postCompleted: @escaping (ResumeStatusOutputModel?, MSError?) -> Void) {
        let resumeStatusInput = ResumeStatusInputModel(contentParentUUID: contentParentUUID, contentChildUUID: contentUuid, isParent: isParent, isPlayList: isPlaylist,isEndUserPlaylist: isEndUserPlaylist)
        
        MuviAPISDK.controller.getResumeStatusDataTask(resumeStatusInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result {
                case .success((var output, let response)):
                    print("resume status success :: \(output)")
                    postCompleted(output, nil)
                case.failure(let error):
                    print("resume status error :::: \(error.errorDescription)")
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }

//Get Poll Data
func getPollsDataForContent(content: String, category: [String],postCompleted: @escaping(GetPollsOutputResponse?, MSError?) -> Void){
    let getPollsInput = GetPollsInput(content: content, category: category)
    
    MuviAPISDK.controller.getPollsDetailsForContentDataTask(input: getPollsInput, token: getAccessTokenFromDefaults()) { (result) in
        DispatchQueue.main.async {
            switch result {
            case .success((let output, let response)):
                print("Playlist Response success :: \(output)")
                postCompleted(output, nil)
            case.failure(let error):
                print("Playlist Response Error#:::: \(error.errorDescription)")
                postCompleted(nil, error)
                break
            }
        }
    }
}

//Mapped Playlist
    func submitPollsDataForContent(poll_uuid: String, option_uuid: String, contentUUID: String = "", categories: [String] = [],postCompleted: @escaping(SubmitPollsResponseOutputResponse?, MSError?) -> Void){
        
    let submitPollsInput = SubmitPollsResponseInput(poll_uuid: poll_uuid, option_uuid: option_uuid, content_uuid: contentUUID, categories: categories)
    
    print(String(describing: "Submit Poll Input :::: \(submitPollsInput)"))
        
    MuviAPISDK.controller.submitPollsResponsetDataTask(input: submitPollsInput, token: getAccessTokenFromDefaults()) { (result) in
        DispatchQueue.main.async {
            switch result {
            case .success((let output, let response)):
                print("Playlist Response success :: \(output)")
                postCompleted(output, nil)
            case.failure(let error):
                print("Playlist Response Error#:::: \(error.errorDescription)")
                postCompleted(nil, error)
                break
            }
        }
    }
}
    
    //Share
    func getAllChildForDeeplink(parentUuid: String, page: Int,perPage :Int = 50, postCompleted: @escaping (ChildListOutputResponse?, Int, MSError?) -> Void) {
        let allChildInput = AllchildInputForDeeplink(parentUuid: parentUuid, page: page, perPage: perPage, languageCode: LanguageTranslation.shared.getLangCode(), outputString: DataModel.childListForDeeplink)

        MuviAPISDK.controller.getAllChildForDeeplink(allChildInput, token: getAccessTokenFromDefaults()) { (result ) in
            DispatchQueue.main.async {
                switch result{
                case .success((let output, let response,let currentPage)):
                    print("success :: \(output)")
                    if currentPage == 1 {
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.childList.value + parentUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case.failure(let error):
                    print("error :::: \(error.errorDescription)")
                    postCompleted(nil, allChildInput.page, error)
                    break
                }
            }
        }
    }
    
    func getMonetizationData(postCompleted: @escaping(MonetizationDetailsResponse?) -> Void) {
        ProgressIndicator.shared.show()
       
        let appToken = UserDefaults.standard.string(forKey: "app_token") ?? ""
        let productKey = UserDefaults.standard.string(forKey: "product_key") ?? ""
        let storeKey = UserDefaults.standard.string(forKey: "store_key") ?? ""
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        
        let moneTizationDetailsInput = MonetizationDetailsInput(appToken: appToken,
                                                                productKey: productKey,
                                                                storeKey: storeKey)
        
        MuviAPISDK.controller.getMonetizationDataTask(moneTizationDetailsInput, token: token) { (result) in
            ProgressIndicator.shared.hide()
            
            switch result {
                case .success(let output, let response):
                postCompleted(output)
                case .failure(let error):
                postCompleted(nil)
            }
        }
    }
    
  func getReferralHistory(postCompleted: @escaping (ReferralHistoryOutputResponse?, MSError?) -> Void) {

      MuviAPISDK.controller.getReferralHistoryDataTask(token: getAccessTokenFromDefaults()) { result in
          switch result{
          case .success((let output, let response)):
              print("success :: \(output)")
              
              postCompleted(output, nil)
          case.failure(let error):
              print("error :::: \(error.errorDescription)")
              postCompleted(nil, error)
              break
          }
      }
    }
  
  func loggerForDownload(contentUuid:String,contentName:String,contentParentUuid:String,contentType:Int,mediaType:Int,uploadedUserType:String,contentCreatedby:String, postCompleted: @escaping (NSDictionary?, MSError?) -> Void) {
    let loggerDataInput = DownloadInsertDataInput(contentUuid: contentUuid, contentName: contentName, contentParentUuid: contentParentUuid, contentType: contentType, mediaType: mediaType, uploadedUserType: uploadedUserType, contentCreatedBy: contentCreatedby)
      MuviAPISDK.controller.loggerForDownloadDataTask(loggerDataInput, token: getAccessTokenFromDefaults()) { result in
        switch result{
        case .success((let response)):
            print("success :: \(response)")
            
            postCompleted(response, nil)
        case.failure(let error):
            print("error :::: \(error.errorDescription)")
            postCompleted(nil, error)
            break
        }
      }
    }
  
  func remindMe(contentUuid:String,userUuid:String,postCompleted: @escaping (RemindMeOutput?, MSError?) -> Void) {
      let remindMeInput = RemindMeInput(contentUuid: contentUuid, userUuid: userUuid)
      MuviAPISDK.controller.remindMeDataTask(remindMeInput, token: getAccessTokenFromDefaults()) { result in
        switch result{
        case .success((let output,let response)):
            print("success :: \(output)")
            
            postCompleted(output, nil)
        case.failure(let error):
            print("error :::: \(error.errorDescription)")
            postCompleted(nil, error)
            break
        }
      }
    }
}

// MARK: - EPG API Enhancement
extension ApiController{
    
    // Get templateuuid for fetching channel list
    func getEPGTemplateList(templateName:String, contentType:Int, postCompleted: @escaping (EPGTemplateListOutput?, MSError?) -> Void) {
        let inputParameters = EPGTemplateListInput(templateName: templateName,
                                                   contentType: contentType,
                                                   languageCode: LanguageTranslation.shared.getLangCode())
      
        MuviAPISDK.controller.getEPGTemplateListDataTask(inputParameters, token: UserDefaults.standard.string(forKey:"jwtToken") ?? "") { result in
            switch result{
            case .success((let output, let response)):
                postCompleted(output, nil)
                
            case.failure(let error):
                postCompleted(nil, error)
                break
            }
        }
    }
    
    // Get templateuuid for fetching channel list
    func getEPGChannelList(templateUuid: String, postCompleted: @escaping (EPGChannelListOutput?, MSError?) -> Void) {
        let inputParameters = EPGChannelListInput(languageCode: LanguageTranslation.shared.getLangCode(),
                                                  userUuid: ":me",
                                                  userType: ":user_type",
                                                  appToken: ":app_token",
                                                  page: -100,
                                                  contentAssetType: "7",
                                                  onlyParent: true,
                                                  sortBy: "atoz",
                                                  filterKey: templateUuid,
                                                  filterValue: "1")
      
        MuviAPISDK.controller.getEPGChannelListDataTask(inputParameters, token: UserDefaults.standard.string(forKey:"jwtToken") ?? "") { result in
            switch result{
            
            case .success((let output, let response)):
                let channelListCache = "\(CacheOperation.cacheAPIName.channelList.value + "/id=" + templateUuid)"
                CacheData.saveCacheData(with: channelListCache, cacheJson: response)
                postCompleted(output, nil)
                
            case.failure(let error):
                postCompleted(nil, error)
                break
            }
        }
    }
}


extension ApiController{
  func getAccessTokenFromDefaults()->String{
    return UserDefaults.standard.string(forKey:"jwtToken") ?? ""
  }
  
  func getStoreEmailFromDefaults()->String{
    return UserDefaults.standard.string(forKey:"store_email") ?? ""
  }
  
  func getUniqueDeviceIdentifierAsString() -> String {
    let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
    var strApplicationUUID = ""
    if let c = SAMKeychain.password(forService: appName, account: "incoding")
    {
      strApplicationUUID = c
    }
      return strApplicationUUID
  }
    
    func getCountryName() -> String {
      if let country_name = UserDefaults.standard.string(forKey: "country_name"), !country_name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return country_name
      }
      
      return "India"
    }
    
    func getCountryCode() -> String {
      if let country_code = UserDefaults.standard.string(forKey: "country_code"), !country_code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return country_code
      }
      
      return "IN"
    }
    
    func getIPAddress() -> String {
      if let ip = UserDefaults.standard.string(forKey: "ip"), !ip.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return ip
      }
      
      return "0.0.0.0"
    }
  }
