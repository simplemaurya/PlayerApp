//
//  SplashScreenViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 08/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
//import FirebaseInstanceID
//import FirebaseMessaging

enum LoginStatus {
    case loggedin, notLoggedin
}
class SplashScreenViewModel{
    
    // token send status
    var isTokenSend:Bool = false
    var token: String = ""
    var new_version_available = ""
    var new_version_available_update_latest_version = ""
    var update = ""
    var later  = ""
    var labelText = ""
    var retryButtonTitle = ""
    var timer:Timer?
    
    var appD = UIApplication.shared.delegate as? AppDelegate
    var objectC = Controller()
    let apiQueue = OperationQueue()
    let group = DispatchGroup()
    var mainArray = [[ContentX]]()
    var noInternetView : NoInternetConnectionView!
    var isInternetAvailable: Bool = false
    let ipArray = ["111.93.166.194", "111.93.165.17", "111.93.165.18", "111.93.165.19", "111.93.165.20", "111.93.165.22", "182.74.0.134" ]
    
    //forced update
    var currentVersion = ""
    var upgradeAvailable = false
    var UpdateLinkUrl = ""
    let controller = Muvi6ApiController()
    
    var goToHomePage: ((_ isLoggedIn:Bool) -> ())?
    var showAlert: ((UIAlertController) -> ())?
    var goToPaymentPage: ((Bool) -> ())?

    var moveToHomePage:Bool = false
    var noPartnerCacheData: Bool = false
    var noGetConfigCacheData: Bool = false
    var multipleProfileDataUpdated: Bool = false
    
    var languageResponse: ((Bool) -> ())?
    var makeToast: ((String) -> ())?


    //MARK: - VD API
    func callAPIForMobileVD(
        loadSupportingConfiguration: Bool = true,
        postCompleted : @escaping (_ succeeded: Bool) -> ()
    ) {
        ApiGateway.shared.getVDData { output, apppagesData, error in
            DispatchQueue.main.async {
                if let output = output {
                    ColorConstant.shared.setVDColor(output: output)
                    FontConstant.shared.setVDFont(fontId: output.font?.fontid ?? "2")
                    self.appD?.setupNavigationBarColor()
                    self.appD?.isVdPass = true
                    self.appD?.themeType = output.theme?.themeType ?? 0

                    //Template Set - Raiden or Phoenix
                    if let templateId = output.themeid {
                        let chillingTemplateId : String = "phoenix"
                        if self.appD?.targetName == Target.Chilling{
                            
                            self.appD?.templateId = chillingTemplateId
                            UserDefaults.standard.set(chillingTemplateId, forKey: "templateId")
                            MuviTemplate.shared.updateTemplateFromAPI(themeID: chillingTemplateId)
                            
                        }else{
                            self.appD?.templateId = templateId
                            UserDefaults.standard.set(templateId, forKey: "templateId")
                            MuviTemplate.shared.updateTemplateFromAPI(themeID: templateId)
                        }
                        
                    } else {
                      MuviTemplate.shared.activeTemplate = .Phoenix
                    }
                    
                    //Menu
                    if let menu = output.menu {
                        self.appD?.manipulateVDForMenu(menu: menu)
                    }
                    
                    //Banner
                    self.appD?.parseVDForPages(json: apppagesData ?? [:])
                    
                    //Parse all vd data
                    self.parseVDOutputResponse(output)
                    
                    postCompleted(true)
                    if loadSupportingConfiguration {
                        let op2 = BlockOperation {
                            self.levelConfig()
                        }
                        self.apiQueue.addOperation(op2)
                        let op3 = BlockOperation {
                            self.privacyPolicy()
                        }
                        self.apiQueue.addOperation(op3)
                    }
                    
                } else if let _ = error {
                    postCompleted(false)
                    self.appD?.isVdPass = false
                }
            }
        }
    }
  
   //1. MARK: - Shorts VD API
  func getShortsVDAPI(completion: @escaping (_ succeeded : Bool) -> Void) {
    
    if Reachability.isConnectedToNetwork() == true {
      
      ApiGateway.shared.getShortsVDData(){ (output,appPagesData, error) in
        
        if let appPagesData = appPagesData {
          self.parseVDForPages(json: appPagesData)
          completion(true)
        }else{
          completion(false)
        }
      }
    } else{
    
      completion(false)
    }
  }
  
  func parseVDForPages(json: NSDictionary) {
    let bannerDimensionDict = json.value(forKey: "bannerdimension") as! NSDictionary
    VDHomePageData.shared.shortsBannerAspectRatio = Double(bannerDimensionDict["width"] as! String)! / Double(bannerDimensionDict["height"] as! String)!
    let appPagesArr = json.value(forKey: "apppages") as! NSArray
    
    for i in 0..<appPagesArr.count {
      let appPageObj = appPagesArr[i] as! NSDictionary
      
      if let shortsPage = appPageObj["shortspage"] {
        let shortsPageJson = shortsPage as! NSDictionary
        let childElementArr = shortsPageJson["childelements"] as! NSArray
        
        for j in 0..<childElementArr.count {
          let shortsPageChildObj = childElementArr[j] as! NSDictionary
          
          switch shortsPageChildObj["widgetid"] as! String {
          case "header":
            VDHomePageData.shared.shortsPageTitle = shortsPageChildObj["title"] as! String
          case "banner":
            self.parseBannerWidget(bannerObj: shortsPageChildObj)
          default:
            print("default")
          }
        }
      }
     
    }
  }
  
  func parseBannerWidget(bannerObj: NSDictionary) {
    guard let bannerContent = bannerObj["content"] as? [[String: Any]] else {
      return
    }
    
    let bannerArr: [String] = bannerContent.compactMap { $0["file_url"] as? String }
    let bannerModel = VDHomePageBannerModel(widgetid: "banner", bannerArray: bannerArr)
    VDHomePageData.shared.shortsBannerModel = bannerModel
    
    guard bannerContent.count > 0 else { return }
    
    var bannerDetailsModelArr = [VDBannerDetailsModel]()
    
    for obj in bannerContent {
      let bannerDetailsModel = VDBannerDetailsModel(
        file_url: obj["file_url"] as? String ?? "",
        file_name: obj["file_name"] as? String ?? "",
        file_uuid: obj["file_uuid"] as? String ?? "",
        banner_is_parent: "\(obj["banner_is_parent"] ?? "")",
        banner_text: obj["banner_text"] as? String ?? "",
        banner_link_type: obj["banner_link_type"] as? String ?? "",
        banner_link_url: obj["banner_link_url"] as? String ?? "",
        banner_link_content_parent_uuid: obj["banner_link_content_parent_uuid"] as? String ?? "",
        banner_link_root_parent_uuid: obj["banner_link_root_parent_uuid"] as? String ?? "",
        banner_link_content_level: obj["banner_link_content_level"] as? Int ?? 0,
        banner_link_category_uuid: obj["banner_link_category_uuid"] as? String ?? "",
        banner_link_content_uuid: obj["banner_link_content_uuid"] as? String ?? "",
        banner_link_content_asset_type: "\(obj["banner_link_content_asset_type"] ?? "")",
        banner_link_structure_uuid: obj["banner_link_structure_uuid"] as? String ?? "",
        btn_text: obj["btn_text"] as? String ?? "",
        btn_is_parent: "\(obj["btn_is_parent"] ?? "")",
        btn_link_type: obj["btn_link_type"] as? String ?? "",
        btn_link_url: obj["btn_link_url"] as? String ?? "",
        btn_link_category_uuid: obj["btn_link_category_uuid"] as? String ?? "",
        btn_link_content_parent_uuid: obj["btn_link_content_parent_uuid"] as? String ?? "",
        btn_link_root_parent_uuid: obj["btn_link_root_parent_uuid"] as? String ?? "",
        btn_link_content_uuid: obj["btn_link_content_uuid"] as? String ?? "",
        btn_link_content_asset_type: "\(obj["btn_link_content_asset_type"] ?? "")",
        btn_link_structure_uuid: obj["btn_link_structure_uuid"] as? String ?? ""
      )
      
      bannerDetailsModelArr.append(bannerDetailsModel)
    }
    
    VDHomePageData.shared.shortsBannerDataModel = bannerDetailsModelArr
  }
    
    func getUserDetailsApi()
    {
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getUserDetails { (output, error) in
                if let output = output {
                    if output.data?.getUserDetails?.count ?? 0 > 0 {
                        UserDefaults.standard.set(output.data?.getUserDetails?[0].name, forKey: "display_name")
                        UserDefaults.standard.set(output.data?.getUserDetails?[0].muviAuthSettingType ?? "1", forKey: UDKey.AUTH_SETTING_TYPE)
                    }
                } else { }
            }
        }
        else{ }
    }

    //MARK: - Level Config
    func levelConfig(){
        ApiGateway.shared.getLevelConfig() { output, response, error in
            DispatchQueue.main.async {
                if let output = output {
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.levelConfig.value, cacheJson: response ?? [:])
                  if let isFavEnable = output.data?.contentSettings?.contentFavouriteSettings?.isEnabled {
                    self.appD?.favouriteContentEnabled = isFavEnable
                  }
                    if let isPlayList = output.data?.contentSettings?.playlistSettings?.isEnabled {
                      self.appD?.isPlaylistEnable  = isPlayList
                    }
                    let ratingEnabled = output.data?.contentSettings?.contentLikeAndReviewSettings?.isRatingEnabled ?? false
                    let commentEnabled = output.data?.contentSettings?.contentLikeAndReviewSettings?.isCommentEnabled ?? false
                    self.appD?.isRatingEnabled = ratingEnabled
                    self.appD?.isReviewEnabled = commentEnabled
                    self.appD?.isLikeEnabled = output.data?.contentSettings?.contentLikeAndReviewSettings?.isLikeEnabled ?? false
                    self.appD?.isDislikeEnabled = output.data?.contentSettings?.contentLikeAndReviewSettings?.isDislikeEnabled ?? false
                    self.appD?.isLikeCountEnabled = output.data?.contentSettings?.contentLikeAndReviewSettings?.isLikeCountEnabled ?? false
                    self.appD?.isDislikeCountEnabled = output.data?.contentSettings?.contentLikeAndReviewSettings?.isDislikeCountEnabled ?? false
                } else if let _ = error { }
            }
        }
    }


    //MARK: - Privacy Policy
    func privacyPolicy(){
        ApiGateway.shared.getPrivacyPolicyURL()
    }
    
    //MARK: - CheckForlogin : login check
    func checkForlogin(postCompleted : @escaping (_ succeeded: Bool) -> ()) {
        ApiGateway.shared.getAllConfig(){ output, error in
            DispatchQueue.main.async {
                if let output = output {
                    let defaults = UserDefaults.standard
                    //ENABLE OR DISABLE API DATA CACHING
                    defaults.set(true, forKey: "APIDataCaching")
                    defaults.set(60 * 60000, forKey: "APIDataCachingExpireTime")
                    self.setAllConfigData(configData: output.data!, fromapi: true)
                    postCompleted(true)
                    if !(UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil){
                        self.getUserDetailsApi()
                    }
                } else if let _ = error {
                    postCompleted(false)
                }
            }
        }
    }
    
    func getPartnerDetail(postCompleted : @escaping (_ succeeded: Bool) -> ()) {

        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        let apiName = "\(CacheOperation.cacheAPIName.getPartners.value)"
        if CacheData.hasCacheData(with: apiName){
            if let partnerListResp = CacheController.shared.getPartnersData() {
                self.reloadingPartnerData(partnerData: partnerListResp, isCache: true){succeed in
                   postCompleted(true)
                }
            }else{
                noPartnerCacheData = true
            }
        }else{
            noPartnerCacheData = true
        }
        ApiGateway.shared.getContentPartners { output, response, error in
            if let output = output, let response = response {
                self.appD?.partnerDetailArr.removeAll()
                guard let userArr = output.data?.getPartners?.usersList else{return}
                for i in 0..<userArr.count{
                    let dict = userArr[i] as ContentUserDetails
                    let partnerModel = ContentPartnerModel(name: dict.name ?? "", mobile: dict.mobile ?? "", email: dict.email ?? "", companyName: dict.companyName ?? "", coverImageUrl: dict.coverImageUrl ?? "", userUuid: dict.userUuid ?? "", profileImageUrl: dict.profileImageUrl ?? "", about: dict.about ?? "", createdDate: dict.createdDate ?? "")
                    self.appD?.partnerDetailArr.append(partnerModel)
                }
                CacheData.saveCacheData(with: CacheOperation.cacheAPIName.getPartners.value, cacheJson: response)
                if self.noPartnerCacheData{
                    postCompleted(true)
                }
            } else if let _ = error {
                postCompleted(false)
            }
        }
        
    }
    
    func reloadingPartnerData(partnerData:ContentPartnerOutput,isCache:Bool,postCompleted : @escaping (_ succeeded: Bool) -> ()){
        self.appD?.partnerDetailArr.removeAll()
        guard let userArr = partnerData.getPartners?.usersList else{return}
        for i in 0..<userArr.count{
            let dict = userArr[i] as ContentUserDetails
            let partnerModel = ContentPartnerModel(name: dict.name ?? "", mobile: dict.mobile ?? "", email: dict.email ?? "", companyName: dict.companyName ?? "", coverImageUrl: dict.coverImageUrl ?? "", userUuid: dict.userUuid ?? "", profileImageUrl: dict.profileImageUrl ?? "", about: dict.about ?? "", createdDate: dict.createdDate ?? "")
            self.appD?.partnerDetailArr.append(partnerModel)
        }
        postCompleted(true)
    }
    
    func callMandatoryApisParallel(){
            var callLanguageApiInitially = false
                  
            //Fetch language translation list from cache
            if let languageCode = UserDefaults.standard.string(forKey: "language_code"), languageCode.isEmpty == false {
            
                //Fetch language list from cache
                if self.getLanguageListFromCache().count > 0 {
                    LanguageTranslation.shared.languageList.removeAll()
                    LanguageTranslation.shared.languageList = self.getLanguageListFromCache() //Variable that store language list
                }
                else {
                    callLanguageApiInitially = true
                }

                //Fetch translation list from cache
                if self.getTranslationListFromCache().count > 0 {
                    LanguageTranslation.shared.translationList.removeAll()
                    LanguageTranslation.shared.translationList = self.getTranslationListFromCache() //Variable that store translation list
               
                    //Call language translation api in background and update cache data
                    DispatchQueue.global(qos: .userInitiated).async {
                        self.getLangTranslationList { succeeded in
                        }
                    }
                }
            }

            else {
                //Call translation api before home screen loads
                callLanguageApiInitially = true
            }

            let dispatchGroup = DispatchGroup()
            
            func makeDispatchGroupLeave() -> () -> Void {
                dispatchGroup.enter()
                
                let lock = NSLock()
                var didLeave = false
                
                return {
                    lock.lock()
                    if didLeave {
                        lock.unlock()
                        return
                    }
                    
                    didLeave = true
                    lock.unlock()
                    
                    dispatchGroup.leave()
                }
            }

            if callLanguageApiInitially {
                let leaveDispatchGroup = makeDispatchGroupLeave()
                
                self.getLangTranslationList { _ in
                    leaveDispatchGroup()
                }
            }
            
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                let leaveDispatchGroup = makeDispatchGroupLeave()
                let notificationViewModel = NotificationViewModel()
                notificationViewModel.getUnreadNotificationCount { unread_count in
                    DispatchQueue.main.async {
                        PushNotification.shared.unreadCount = unread_count
                        UserDefaults.standard.set(true, forKey: "notification_unread_count")
                        leaveDispatchGroup()
                    }
                }
            }
                   
            let leaveLoginDispatchGroup = makeDispatchGroupLeave()
            self.checkForlogin { _ in
                leaveLoginDispatchGroup()
            }
            
            let leaveMobileVDDispatchGroup = makeDispatchGroupLeave()
            self.callAPIForMobileVD { _ in
                leaveMobileVDDispatchGroup()
            }

            let leaveSubscriptionDispatchGroup = makeDispatchGroupLeave()
            self.isOnlySubscriptionEnabled { succeeded in
                UserDefaults.standard.set(succeeded, forKey: "isOnlySubscriptionEnabled")
                leaveSubscriptionDispatchGroup()
            }
            
            let templateUuid: String = UserDefaults.standard.string(forKey: "templateUuid") ?? ""
            if templateUuid.isEmpty{
                let leaveDispatchGroup = makeDispatchGroupLeave()
                self.getTemplateUuid { templateUuid in
                    UserDefaults.standard.set(templateUuid, forKey: "templateUuid")
                    leaveDispatchGroup()
                }
            } else { }
            
            let leaveGeoBlockDispatchGroup = makeDispatchGroupLeave()
            self.callForCheckGeoBlock { _ in
                leaveGeoBlockDispatchGroup()
            }
            
            dispatchGroup.notify(queue: .main) {
                self.appD?.initialLaunchNotify = true
                self.goToHomePage?(false)
            }
            
            self.getIPAddress()
      
         if UserDefaultsManager.shared.isShortsEnabled{
          self.getShortsVDAPI { succeeded in
            
          }
         }
            
        }
    
    //MARK: - Refresh Token
    func callforRefreshToken(){
        if Date().timeIntervalSince1970 - UserDefaults.standard.double(forKey: "refreshTokenTimeStamp") > 82800{
            ApiGateway.shared.refreshToken() { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        UserDefaults.standard.set(Date().timeIntervalSince1970,forKey: "refreshTokenTimeStamp")
                        UserDefaults.standard.set(output.response?.accessToken, forKey: "jwtToken")
                        UserDefaults.standard.set(output.response?.refreshToken, forKey: "refreshToken")
                        NotificationCenter.default.addObserver(self, selector: #selector(self.applicationDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
                        self.callMandatoryApisParallel()
                    } else if let error = error {
                        if error.errorCode == 202{
                            ContentSupport.shared.removeDefaultValue()
                        }
                        self.appD?.isrefreshTokenPass = false
                        self.callforAcessToken()
                    }
                }
            }
        }else{
            self.callMandatoryApisParallel()
        }
    }
    //MARK: - Access Token
    func callforAcessToken(){
        if Date().timeIntervalSince1970 - UserDefaults.standard.double(forKey: "accessTokenTimeStamp") > 82800{
            ApiGateway.shared.getTokenDetails() { output, response, error in
                DispatchQueue.main.async {
                    if let output = output, let response = response {
                        let data = response.value(forKey: "data") as? NSDictionary
                        if let app_token = data?["app_token"] as? String, !app_token.isEmpty {
                            UserDefaults.standard.setValue(app_token, forKey: "app_token")
                        }
                        if let store_key = data?["store_key"] as? String, !store_key.isEmpty {
                            UserDefaults.standard.setValue(store_key, forKey: "store_key")
                        }
                        if let product_key = data?["product_key"] as? String, !product_key.isEmpty {
                            UserDefaults.standard.setValue(product_key, forKey: "product_key")
                        }
                        if let cms_email = data?["email"] as? String, !cms_email.isEmpty {
                            UserDefaults.standard.setValue(cms_email, forKey: "email")
                        }
                        if let cms_name = data?["name"] as? String, !cms_name.isEmpty {
                            UDConstant.setStringFromDefaults(key: UDKey.ADMIN_NAME, value: cms_name)
                        }
                        UserDefaults.standard.set(Date().timeIntervalSince1970,forKey: "accessTokenTimeStamp")
                        UserDefaults.standard.set(output.data?.domain, forKey: UDKey.DOMAIN)
                        if data?["email"] != nil {
                            UserDefaults.standard.setValue(data?["email"], forKey: "store_email")
                        }
                        self.callMandatoryApisParallel()
                    } else if let _ = error { }
                   
                }
            }
        }else{
            self.callMandatoryApisParallel()
        }
    }
    
    func callForOnyxAccessToken() {
                
        var request = URLRequest(url: URL(string: "https://apigateway.muvi.com/getTokenDetail")!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let parameterDict = [
            "product_key": Utility.shared.productKey,
            "access": "ROLE_ENDUSER"
        ] as [String : String]
        
        var jsonData: Data? = nil
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {}
                
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.addValue("Bearer \(UserDefaults.standard.string(forKey: "adminRefreshToken") ?? "")", forHTTPHeaderField: "Authorization")
        
        request.httpBody = jsonData
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {}
            if jsonObject == nil {
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(UserTokenDetailsFromRefreshTokenOutput.self, from: data)
                        UserDefaults.standard.set(parseData.response?.accessToken, forKey: "jwtToken")
                        UserDefaults.standard.set(parseData.response?.refreshToken, forKey: "refreshToken")
                        UserDefaults.standard.set(parseData.response?.refreshToken, forKey: "adminRefreshToken")
                        UserDefaults.standard.synchronize()

                    } else { }
                } else { }
            } catch let error{ return }
        })
        task.resume()
        
    }

    //MARK: - Get IP Address
    func getIPAddress() {
        ApiGateway.shared.getIPAddress { ip, error in
            if let ip = ip {
                UserDefaults.standard.set(ip, forKey: "ip")
            }
        }
    }

    //MARK: - Geo Block Check Here
    func callForCheckGeoBlock(completion: @escaping (Bool) -> Void) {
        ApiGateway.shared.checkGeoBlock { status in
            completion(status)
        }
    }
    
    func showGeoBlockAlert(msg: String) {
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil))
        self.showAlert?(alert)
    }
    
    
    //    fileprivate func doActionsAccordingToInternetStatus() {
    //        if self.isInternetAvailable == true{
    //            appUpdateAvailable()
    //            self.imgBackground.isHidden = false
    //            self.retryButton.isHidden = true
    //            self.myLabel.isHidden = true
    //        }
    //        else
    //        {
    ////            if let name = UserDefaults.standard.string(forKey: "Keylogin")
    ////            {
    ////                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
    ////                    let destination = storyboard.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
    ////                    let navigationController = ActionBarNavController(rootViewController: destination)
    ////                    navigationController.modalPresentationStyle = .fullScreen
    ////                    present(navigationController, animated: false, completion: nil)
    ////
    ////            }else{
    //                self.imgBackground.isHidden = true
    //                self.retryButton.isHidden = true
    //                self.myLabel.isHidden = true
    //
    //                if self.noInternetView != nil{
    //                    self.noInternetView.isHidden = false
    //                }
    //
    //                retryButton.titleLabel?.font = UIFont.btnTitleLabel()
    //
    //                retryButton.setTitleColor(UIColor.buttonColor(), for: .normal)
    //                myLabel.textColor = UIColor.buttonColor()
    //
    //                myLabel.font = UIFont.btnTitleLabel()
    //
    //                if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
    //                {
    //                    myLabel.text = con
    //                }
    //                else{
    //                    myLabel.text = "No Internet Connection."
    //                }
    //                if let con = UserDefaults.standard.string(forKey: "try_again")
    //                {
    //                    retryButton.setTitle(con, for: .normal)
    //                }
    //                else{
    //                    retryButton.setTitle("Retry", for: .normal)
    //                }
    //
    //            //}
    //
    //
    //        }
    //        self.retryButton.isHidden = true
    //        self.myLabel.isHidden = true
    //    }
    ///forced updated version
    func appUpdateAvailable()
    {
        let bundleid = Bundle.main.bundleIdentifier
        let storeInfoURL: String = "http://itunes.apple.com/tr/lookup?bundleId=" + bundleid!
        // let storeInfoURL: String = "http://itunes.apple.com/lookup?bundleId=" + "com.release.Lumiere"
        print(storeInfoURL)
        // Get the main bundle of the app so that we can determine the app's version number
        let bundle = Bundle.main
        if let infoDictionary = bundle.infoDictionary {
            // The URL for this app on the iTunes store uses the Apple ID for the  This never changes, so it is a constant
            let urlOnAppStore = NSURL(string: storeInfoURL)
            if let dataInJSON = NSData(contentsOf:urlOnAppStore! as URL) {
                // Try to deserialize the JSON that we got
                if let dict: NSDictionary = try? JSONSerialization.jsonObject(with: dataInJSON as Data, options: JSONSerialization.ReadingOptions.allowFragments) as! [String: AnyObject] as NSDictionary {
                    if let results:NSArray = dict["results"] as? NSArray {
                        if results.count == 0{
                            self.retrycalled()
                        }else{
                            for index:Int in 0  ..< results.count {
                                
                                let json = results[index] as? NSDictionary ?? NSDictionary()
                                let version = json["version"] as? String ?? ""
                                UpdateLinkUrl = json["trackViewUrl"] as? String ?? ""
                                //trackViewUrl
                                currentVersion = infoDictionary["CFBundleShortVersionString"] as? String ?? ""
                                if version > self.currentVersion {
                                    self.popupUpdateDialogue()
                                    self.upgradeAvailable = true
                                }else{
                                    self.retrycalled()
                                }
                            }
                        }
                    }
                    else {
                        self.retrycalled()
                    }
                }
                else {
                    self.retrycalled()
                }
            }
            else {
                self.retrycalled()
            }
        }
        else {
            self.retrycalled()
        }
    }
    
    @objc func applicationDidBecomeActive(notification: NSNotification) {
        // Application is back in the foreground
        if self.upgradeAvailable == true{
            self.popupUpdateDialogue()
        }
    }
    
    //for Geo-block code
    //*************************************************************************************
    
    //******************************************
    func popupUpdateDialogue(){
        
        self.new_version_available = UserDefaults.standard.string(forKey: "new_version_available") ?? "New Version Available!"
        self.new_version_available_update_latest_version = UserDefaults.standard.string(forKey: "new_version_available_update_latest_version") ?? "A new version of your app is available,Please update to latest version."
        self.update = UserDefaults.standard.string(forKey: "update") ?? "Update"
        self.later = UserDefaults.standard.string(forKey: "later") ?? "Later"
        
        let alert = UIAlertController(title: self.new_version_available, message: self.new_version_available_update_latest_version, preferredStyle: UIAlertController.Style.alert)
        
        let noBtn = UIAlertAction(title:self.later , style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            self.retrycalled()
        })
        let okBtn = UIAlertAction(title: self.update, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            //give the itunes link for your responding application
            if let url = URL(string: self.UpdateLinkUrl),
               UIApplication.shared.canOpenURL(url){
                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                } else {
                    UIApplication.shared.openURL(url)
                }
            }
        })
        alert.addAction(noBtn)
        alert.addAction(okBtn)//okBtn
        
        self.showAlert?(alert)
        
    }
    
    
    
    /// callForCountry : Used for Fetching all Country Details
    func callForCountry(fName: String = #function)
    {
        self.objectC.postForCountry(params: ["authToken": (self.appD?.authToken)!], url: "https://api.ipify.org/?format=json") { (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                
                if(!succeeded){
                    
                    
                    let date = NSDate()
                    
                    let formatter: DateFormatter = DateFormatter()
                    formatter.dateFormat = "MM-dd-yyyy"
                    //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                    
                    let defaults = UserDefaults.standard
                    defaults.set("active", forKey: "countryRestrictionTest")
                    defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                    if let c = self.appD?.country{
                        defaults.set(c, forKey: "countryRestrictionValue")
                    }
                    else
                    {
                        //FRPadichi
                        defaults.set("UK", forKey: "countryRestrictionValue")
                    }
                    
                    defaults.synchronize()
                    
                }
                else
                {
                    let defaults = UserDefaults.standard
                    if self.ipArray.contains((self.appD?.ip)!) {
                        
                        let date = NSDate()
                        let formatter: DateFormatter = DateFormatter()
                        formatter.dateFormat = "MM-dd-yyyy"
                        //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                        
                        defaults.set("active", forKey: "countryRestrictionTest")
                        defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                        defaults.set("IN", forKey: "countryRestrictionValue")
                        
                        defaults.synchronize()
                        
                        if UserDefaults.standard.object(forKey: "internetSpeedCheckStatus") != nil{
                            //========================  //change for languagelist call date 7.08.2020====================
                            let op6 = BlockOperation {
                                self.checkForlogin { _ in }
                            }
                            self.apiQueue.addOperation(op6)
                            DispatchQueue.main.async {
                                // self.goToHomePage?(false)
                            }
                            //============************ =========================
                            let op3 = BlockOperation {
                                // self.language()
                                self.levelConfig()
                            }
                            self.apiQueue.addOperation(op3)
                        }
                        else
                        {
                            let op2 = BlockOperation {
                                self.callforImageDownload()
                            }
                            self.apiQueue.addOperation(op2)
                        }
                        
                    }
                    else {
                        // let op4 = BlockOperation {
                        //========================  //change for languagelist call date 7.08.2020====================
                        let op6 = BlockOperation {
                            self.checkForlogin { _ in }
                        }
                        self.apiQueue.addOperation(op6)
                        DispatchQueue.main.async {
                            // self.goToHomePage?(false)
                        }
                        //============************ =========================
                        // self.language()
                        //self.checkForCountryRestriction()
                        // }
                        //self.apiQueue.addOperation(op4)
                    }
                    //                    self.navigationController?.navigationBar.isHidden = false
                }
            })
        }
    }
    
    
    /// checkForCountryRestriction : Used for Checking all the Restricted Countries
    func checkForCountryRestriction()
    {
        
        /*  let checkGeoblocking = CheckGeoBlockInput.init(appToken: "", productKey: "", storeKey: "", countryCode: "", ip: "", languageCode: "", outputString: DataModel.checkGeoBlock)
         
         
         controller.checkGeoBlock(input: checkGeoblocking) { (result ) in
         switch result {
         case .success(let output, let response):
         print("success :: \(output.country)")
         self.appD?.country = output.country ?? "US"
         UserDefaults.standard.setValue(output.country, forKey: "countryRestrictionValue")
         
         
         case .failure(let msg):
         print("msffff :::: \(msg.errorDescription)")
         if msg.errorDescription == "failure"{
         if let con = UserDefaults.standard.string(forKey: "app_expired")
         {
         print(con)
         self.myLabel.text = con
         }
         else
         {
         self.myLabel.text = "Sorry, This app is no longer active."
         }
         }
         else
         {
         if let con = UserDefaults.standard.string(forKey: "geo_blocked_alert")
         {
         self.myLabel.text = con
         }
         else
         {
         self.myLabel.text = "Sorry, this app is not available in your country."
         }
         }
         break
         }
         }*/
        
        self.objectC.postrestrictForCountry(params: ["authToken": self.appD!.authToken], url: (self.appD?.appBaseUrl)! + "checkGeoBlock") { (succeeded: Bool, msg: String) -> () in
            
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                if(!succeeded){
                    ProgressIndicator.shared.hide()
                }
                else {
                    let date = NSDate()
                    let formatter: DateFormatter = DateFormatter()
                    formatter.dateFormat = "MM-dd-yyyy"
                    //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                    
                    let defaults = UserDefaults.standard
                    defaults.set("active", forKey: "countryRestrictionTest")
                    defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                    if let c = self.appD?.country{
                        defaults.set(self.appD?.country, forKey: "countryRestrictionValue")
                    }
                    else
                    {
                        defaults.set("US", forKey: "countryRestrictionValue")
                    }
                    defaults.synchronize()
                    if UserDefaults.standard.object(forKey: "internetSpeedCheckStatus") != nil{
                        //========================  //change for languagelist call date 7.08.2020====================
                        let op6 = BlockOperation {
                            self.checkForlogin { _ in }
                        }
                        self.apiQueue.addOperation(op6)
                        DispatchQueue.main.async {
                            self.goToHomePage?(false)
                        }
                        //============************ =========================
                        let op3 = BlockOperation {
                            // self.language()
                        }
                        self.apiQueue.addOperation(op3)
                    }
                    else
                    {
                        let op2 = BlockOperation {
                            // self.callforImageDownload()
                        }
                        self.apiQueue.addOperation(op2)
                    }
                    
                }
                
                
            })
        }
    }
    
    
    
    /// switchToDataTab : switching to data
    func switchToDataTab(){
        
        
        //*************GetMenuList*******************
        //========================  //change for languagelist call date 7.08.2020====================
        let op6 = BlockOperation {
            self.checkForlogin { _ in }
        }
        self.apiQueue.addOperation(op6)
        DispatchQueue.main.async {
            self.goToHomePage?(false)
        }
        //============************ =========================
        let op3 = BlockOperation {
            //self.language()
        }
        apiQueue.addOperation(op3)
        
    }
    
    
    /// callforImageDownload : for image downloading
    func callforImageDownload()
    {
        UserDefaults.standard.set("continue", forKey: "internetSpeedCheckStatus")
        UserDefaults.standard.synchronize()
        
        //////////////////////////////////////
        self.objectC.postForImage(params: ["authToken": self.appD!.authToken], url: (self.appD?.appBaseUrl)! + "GetImageForDownload") { (succeeded: Bool, msg: String) -> () in
            let alert = UIAlertView(title: "Success!", message: msg, delegate: nil, cancelButtonTitle: "Okay.")
            
            if(succeeded) {
                alert.title = "Success!"
                alert.message = msg
                
            }
            else {
                alert.title = "Invalid Credentials : ("
                alert.message = msg
            }
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                // MBProgressHUD.hideAllHUDsForView(self.view, animated: true)
                
                if(!succeeded){
                    
                    UserDefaults.standard.set("0.0", forKey: "InternetSpeed")
                    UserDefaults.standard.set("true", forKey: "internetSpeedCheckStatus")
                    UserDefaults.standard.synchronize()
                    // self.tableView.hidden = false
                    self.switchToDataTab()
                    
                    
                }
                else
                {
                    
                    self.testDownloadSpeed(urlx: msg)
                    self.switchToDataTab()
                }
            })
        }
    }
    
    func beginBackgroundUpdateTask() -> UIBackgroundTaskIdentifier {
        return UIApplication.shared.beginBackgroundTask(expirationHandler: {})
    }
    func endBackgroundUpdateTask(taskID: UIBackgroundTaskIdentifier) {
        UIApplication.shared.endBackgroundTask(taskID)
    }
    
    /// testDownloadSpeed : download speed test
    ///
    /// - Parameter urlx: String
    func testDownloadSpeed(urlx:String) {
        
        self.appD?.startTime = NSDate() as NSDate?
        self.appD?.length = 0
        self.appD?.taskID = beginBackgroundUpdateTask().rawValue
        let url = URL(string: urlx)
        let request = URLRequest(url: url!)
        
        let session = URLSession.shared
        
        let startTime = Date()
        
        let task =  session.dataTask(with: request) { (data, resp, error) in
            
            guard error == nil && data != nil else{
                
                print("connection error or data is nill")
                
                return
            }
            
            guard resp != nil else{
                
                print("respons is nill")
                return
            }
            
            
            let length  = CGFloat( (resp?.expectedContentLength)!) / 1000000.0
            
            print(length)
            
            
            
            let elapsed = CGFloat( Date().timeIntervalSince(startTime))
            
            print("elapsed: \(elapsed)")
            let speed = length/elapsed
            print("Speed: \(length/elapsed) Mb/sec")
            UserDefaults.standard.set(speed, forKey: "InternetSpeed")
            UserDefaults.standard.set("true", forKey: "internetSpeedCheckStatus")
            UserDefaults.standard.synchronize()
            
            
        }
        
        
        task.resume()
        
    }

    //MARK: - Retry Button Clicked
    func retryButtonClicked(){
//      self.checkForlogin()
//      self.callAPIForMobileVD()
//      self.callForCountry()
//      self.getnoofunreadNotification()
    }
    
    func retrycalled(){
        //  Commenting now to prevent multiple calling , need to uncomment
//        self.checkForlogin()
//        let op2 = BlockOperation {
//            self.callAPIForMobileVD()
//        }
//        if self.appD?.isVdPass == false {
//            callAPIForMobileVD()
//        }
//        apiQueue.addOperation(op2)
//        let op1 = BlockOperation {
//            self.callForCountry()
//        }
//        apiQueue.addOperation(op1)
//
//        let opX = BlockOperation {
//            self.checkForlogin()
//        }
//        let op6 = BlockOperation {
//            self.getnoofunreadNotification()
//        }
//        self.apiQueue.addOperation(opX)
//        self.apiQueue.addOperation(op6)
//
//        self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
        
    }
    
    //GetnoofunreadNotification : Unread notification
    func getnoofunreadNotification(){
        ApiGateway.shared.getUnreadNotification { output, error in
            if let output = output {
                defaults.set(output.data?.count, forKey: "countt") //Int
                
                let con = UserDefaults.standard.integer(forKey: "countt")
                //count = count + con
                if con == 0{
                    let notify = "Notification"
                    defaults.setValue(notify, forKey: "notify")
                }else{
                    let notify = "Notification (\(con))"
                    defaults.setValue(notify, forKey: "notify")
                }
            } else if let _ = error { }
        }
    }
    
    
    /// noticount : GetNoOfUnreadNotification
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: _succeeded and _msg
    func noticount(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        //Data set
        request.setValue(self.appD?.authToken, forHTTPHeaderField: "authToken")
        
        let deviceID = getUniqueDeviceIdentifierAsString()//UIDevice.current.identifierForVendor?.uuidString
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else{
                postCompleted(false, "No Data")
                return
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["status"] as? String {
                        if success == "Success"{
                            let defaults = UserDefaults.standard
                            defaults.set(parseJSON["count"] as? String ?? "", forKey: "countt") //Int
                            
                            let con = UserDefaults.standard.integer(forKey: "countt")
                            //count = count + con
                            if con == 0{
                                let notify = "Notification"
                                defaults.setValue(notify, forKey: "notify")
                            }else{
                                let notify = "Notification (\(con))"
                                defaults.setValue(notify, forKey: "notify")
                            }
                            defaults.synchronize()
                            postCompleted(true, "Data Received")
                            return
                        }else{
                            postCompleted(false, "Data Received")
                            return
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        
        task.resume()
    }
    
    //new API implementation by DIpya
    /// getSectionList : get section list
    func getSectionList(){
        var user_id = UserDefaults.standard.string(forKey: "id") ?? ""
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        ProgressIndicator.shared.hide()
        //        if (UserDefaults.standard.string(forKey: "plan_SpecificContent_Restriction_enabled") == "1") && targetName == "Discipleship Central"{
        //            self.goToHomePage?(false)
        //        }else{
        
        let signup_step = UserDefaults.standard.string(forKey: "signup_step")
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        
        if ( signup_step == "1" && payment_intigration_phase == "0" ) || ( signup_step == "2" && payment_intigration_phase == "0" ){
            
            if let con = UserDefaults.standard.string(forKey: "Keylogin"){
                
                if UserDefaults.standard.string(forKey: "isFree") == "1"{
                    self.goToHomePage?(false)
                }
                else
                {
                    self.callForProfileContent()
                }
            }
            else{
                self.goToHomePage?(true)
                
            }
            
            
        }
        else if ( signup_step == "1" && payment_intigration_phase == "1" ) || ( signup_step == "2" && payment_intigration_phase == "1" ){
            
            self.goToHomePage?(false)
            
        }
        else{
            if let _ = UserDefaults.standard.string(forKey: "Keylogin"){
                self.goToHomePage?(false)
            }else{
                self.goToHomePage?(true)
            }
        }
    }
    //}
    //    func preSignINSetup(){
    //
    //
    //
    //        if UIDevice.current.userInterfaceIdiom == .pad {
    //
    //            let yourImage: UIImage = UIImage(named: "BackgroundImageI") ?? UIImage()
    //            self.imgBackground.image = yourImage
    //        }
    //        else if (Device.IS_IPHONE_X){
    //            self.imgBackground.image = UIImage(named: "Default-Portrait_iphoneX_1.png") ?? UIImage(named: "BackgroundImageIphone")
    //        }
    //        else{
    //            if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 {
    //                self.imgBackground.image = UIImage(named: "Default-iPhone6_1.png") ?? UIImage(named: "BackgroundImageIphone")
    //            }
    //            else if UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus {
    //                self.imgBackground.image = UIImage(named: "Default-iPhone6Plus_1.png") ?? UIImage(named: "BackgroundImageIphone")
    //            }
    //            else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
    //            {
    //                self.imgBackground.image = UIImage(named: "Default-568h@2x-1_1.png") ?? UIImage(named: "BackgroundImageIphone")
    //            }
    //            else{
    //                self.imgBackground.image = UIImage(named: "Default-iPhone6Plus_1.png") ?? UIImage(named: "BackgroundImageIphone")
    //            }
    //
    //
    //        }
    //
    //        self.preSignInButton.isHidden = false
    //        self.preSignInButton.backgroundColor = UIColor.buttonColor()
    //        self.preSignInButton.layer.cornerRadius = self.appD?.cornerRadius ?? 5.0
    //        self.preSignInButton.clipsToBounds = true
    //        self.preSignInButton.titleLabel?.font = UIFont.btnTitleLabel()
    //
    //        if let c = UserDefaults.standard.string(forKey:"login") {
    //
    //            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
    //            print("loginbutton comming here ")
    //            print(c)
    //            self.preSignInButton.setTitle(UserDefaults.standard.string(forKey: "login")!, for: .normal)
    //            self.preSignInButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
    //
    //        }
    //        else{
    //            print("loginbutton comming here else")
    //            self.preSignInButton.setTitle("Login", for: .normal)
    //            self.preSignInButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
    //        }
    //
    //    }
    
    // Getting profile details
    func callForProfileContent()
    {
        let defaults = UserDefaults.standard
        
        if Reachability.isConnectedToNetwork() == true {
            //===========
            ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if((output.data?.isSubscriptionEnabled?.isSubscriptionEnabled) == true && (output.data?.isSubscriptionEnabled?.isUserSubscribed) == true){
                            defaults.set("true", forKey: "subscribed")
                        }
                        else{
                            defaults.set("false", forKey: "subscribed")
                        }
                    } else if let _ = error {
                        self.getPurchaseDetailsSubscription()
                    }
                }
            }
        }
        else{
            let no_internet_connection = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION)
            let alert = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
            let btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
            
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                alertController.dismiss(animated: true, completion: nil)
            }
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            self.showAlert?(alertController)
            ProgressIndicator.shared.hide()
            
        }
    }
    
    // Post methodology for profile validation
    func postForProfile(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["email"], forHTTPHeaderField: "email")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            let defaults = UserDefaults.standard
                            
                            if((parseJSON["isSubscribed"] as! Int) == 1){
                                defaults.set("true", forKey: "subscribed")
                                postCompleted(true, "Data Received")
                            }
                            else{
                                defaults.set("false", forKey: "subscribed")
                                postCompleted(false, "Data Received")
                            }
                            
                            //postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
            
        })
        
        task.resume()
        
    }

//MARK: Getting Purchase details for subscription
    func getPurchaseDetailsSubscription() {
        
        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
                ProgressIndicator.shared.show()

                if let output = output {
                    self.appD?.subscriptionPlans.removeAll()
                    let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                        PlanListModel(planList: $0)
                    })
                    self.appD?.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                    SubscriptionService.shared.externalIds = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                        $0.externalPlanId
                    }) as! [String]
                    ProgressIndicator.shared.hide()
                    self.goToPaymentPage?(true)
                } else if let error = error {
                    ProgressIndicator.shared.hide()
                    self.goToHomePage?(false)
                }
            }
        }
    }
    
    
    /// getMenuList : getting menu list
    func getMenuList() {
        self.objectC.getmenulist(["authToken": (self.appD?.authToken)!,"lang_code": (self.appD?.lang)!], url: (self.appD?.appBaseUrl)! + "getAppMenu") {
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                ProgressIndicator.shared.hide()
                if(!succeeded){
                    self.goToHomePage?(false)
                }
                else
                {
                    self.goToHomePage?(false)
                }
                
            })
        }
        
    }
    /// getUniqueDeviceIdentifierAsString : device identifier
    ///
    /// - Returns: String
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        var strApplicationUUID = ""
        if let c = SAMKeychain.password(forService: appName, account: "incoding")
        {
            strApplicationUUID = c
            return strApplicationUUID
            
        }
        else{
            strApplicationUUID = (UIDevice.current.identifierForVendor?.uuidString)!
            SAMKeychain.setPassword(strApplicationUUID, forService: appName, account: "incoding")
        }
        return strApplicationUUID
    }
    
    
    
    
    func setAllConfigData(configData: AllConfigDataOutput, fromapi: Bool = false) {
        if configData.sections!.count > 0 {
            for sectionData in configData.sections! {

                switch sectionData.code! {
                case "contactus":
                    break
                case "billing":
                    self.setAllConfigForBilling(groupData: sectionData.groups ?? [GroupsData]())
                case "login":
                    break
                case "register":
                    break
                case "forgot-password":
                    break
                case "player":
                    self.setAllConfigForPlayer(groupData: sectionData.groups ?? [GroupsData]())
                case "content_one":
                    self.setAllConfigForPlaylist(groupData: sectionData.groups ?? [GroupsData]())
                    self.setAllConfigForPartnerPortal(groupData: sectionData.groups ?? [GroupsData]())
                    self.checkUGCAccess(groupData: sectionData.groups ?? [GroupsData]())
                    self.setConfigForFreeContent(groupData: sectionData.groups ?? [GroupsData]())
                    self.setConfigForMaturityRatingAndOfflineDownload(groupData: sectionData.groups ?? [GroupsData]())
                    self.setAllConfigForChannel(groupData: sectionData.groups ?? [GroupsData]())
                case "user_management":
                    self.getUserSettings(groupData: sectionData.groups ?? [GroupsData]())
                case "elearning":
                    self.setAllConfigForPoll(groupData: sectionData.groups ?? [GroupsData]())
                case "app_dashboard":
                    self.setConfigForAppVesrion(groupData: sectionData.groups ?? [GroupsData]())
                default:
                    UserDefaults.standard.setValue("Clear Queue", forKey: "clear_queue")
                    self.setAllConfigForDefault()
                }
            }
        }
        
        MuviDownloadManager.shared.restoreInterruptedDownloads()

        if fromapi && self.appD!.homeViewLoaded {
            NotificationCenter.default.post(name: Notification.Name("tabbaritem"), object: nil)
        }
    }
    
    //App Vesrion
    func setConfigForAppVesrion(groupData : [GroupsData]){
        for group in groupData {
            if group.code == "app_dashboard_setting" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "/form/ios-app" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.IOS_APP_VERSION)
                    }
                }
            }
        }
    }
    
    func checkAppVersion(completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.async {
            guard let latestVersion = UserDefaults.standard.string(forKey: UDKey.IOS_APP_VERSION),
                  let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String else {
                completion(false)
                return
            }
            if latestVersion.compare(currentVersion, options: .numeric) == .orderedDescending {
                completion(true)
            } else {
                completion(false)
            }
        }
    }
    
    func setConfigForFreeContent(groupData : [GroupsData]){
        for group in groupData {
            if group.code == "free_content_setting" {
                
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "user_regis_login" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.LOGIN_REUIRED_FOR_FREE_CONTENT)
                        appD?.loginRequiredFreeContent = eachNode.nodeValue == "1" ? true : false
                    }
                    
                }
            }
        }
    }
    
    func setAllConfigForPartnerPortal(groupData : [GroupsData]){
            for group in groupData {
                
                if group.code == "content_one_setting" {
                    
                    for eachNode in group.nodes! {
                        if eachNode.nodeCode == "partner_portal" {
                            UserDefaults.standard.set(eachNode.nodeValue, forKey: "partner_portal")
                            appD?.partnerPortalEnabled = eachNode.nodeValue == "1" ? true : false
                        }
                        
                    }
                }
            }
    }
    
    
    func setAllConfigForPlaylist(groupData:[GroupsData]){
        for group in groupData {
            if group.code == "enduser_playlist_settings" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "is_enduser_playlist_enabled" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED)
                        if eachNode.nodeValue == "1" {
                            self.appD?.endUserPlayListEnable = true
                        } else {
                            self.appD?.endUserPlayListEnable = false
                        }
                    }
                    
                }
            }
        }
    }
    
    func setAllConfigForChannel(groupData:[GroupsData]){
        for group in groupData {
            if group.code == "channel_content_settings" {
                for eachNode in group.nodes! {
                    
                    /**********OLD********
                    if eachNode.nodeCode == "is_channel_content_type_enabled" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.IS_CHANNEL_CONTENT_TYPE_ENABLED)
                        if eachNode.nodeValue == "1" {
                            self.appD?.isChannelEnabled = true
                        } else {
                            self.appD?.isChannelEnabled = false
                        }
                    }*/
                    
                    /**********NEW**********/
                    if eachNode.nodeCode == "is_display_epg_details_enabled" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.IS_DISPLAY_EPG_DETAILS_ENABLED)
                        if eachNode.nodeValue == "1" {
                            self.appD?.isChannelEnabled = true
                        } else {
                            self.appD?.isChannelEnabled = false
                        }
                    }
                }
            }
        }
    }
    
    func setAllConfigForPoll(groupData:[GroupsData]){
        for group in groupData {
            if group.code == "poll" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "is_poll_active" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.IS_POLL_ENABLED)
                        if eachNode.nodeValue == "1" {
                            self.appD?.isPollFeatureEnabled = true
                        } else {
                            self.appD?.isPollFeatureEnabled = false
                        }
                    }
                    
                }
            }
        }
    }
    
    func setConfigForMaturityRatingAndOfflineDownload(groupData:[GroupsData]){
        for group in groupData {
            if group.code == "maturity_rating_setting" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "maturity_rating" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MATURIY_RATING)
                    }
                }
            }
            else if group.code == "offline_download_settings"{
                for eachnode in group.nodes!{
                    if eachnode.nodeCode == "is_offline_download_enabled"{
                        appD?.isOfflineDownloadEnabled = (eachnode.nodeValue == "1") ? true : false
                    }
                  if eachnode.nodeCode == "access_period"{
                    UserDefaults.standard.set(eachnode.nodeValue, forKey: UDKey.ACCESS_PERIOD)
                  }
                }
            }
           
        }
    }
    
    func setAllConfigForPlayer(groupData : [GroupsData]) {
        
        for group in groupData {
            
            if group.code == "security" {
                
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "watch_history" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "watch_status")
                    } else if eachNode.nodeCode == "add_water_mark" {
                        appD?.muviPlayerWaterMark.waterMark?.status = Int(eachNode.nodeValue ?? "0")
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "water_mark_status")
                    } else if eachNode.nodeCode == "security_user_email" {
                        appD?.muviPlayerWaterMark.waterMark?.email = Int(eachNode.nodeValue ?? "0")
                    } else if eachNode.nodeCode == "security_phone_no" {
                        appD?.muviPlayerWaterMark.waterMark?.phoneNumber = Int(eachNode.nodeValue ?? "0")
                    } else if eachNode.nodeCode == "security_ip_address" {
                        appD?.muviPlayerWaterMark.waterMark?.ip = Int(eachNode.nodeValue ?? "0")
                    } else if eachNode.nodeCode == "current_date" {
                        appD?.muviPlayerWaterMark.waterMark?.date = Int(eachNode.nodeValue ?? "0")
                    }
                    else if eachNode.nodeCode == "security_watermark_behaviour" {
                        appD?.muviPlayerWaterMark.waterMark?.behaviour = Int(eachNode.nodeValue ?? "")
                    }
                    else if eachNode.nodeCode == "security_watermark_position" {
                        switch Int(eachNode.nodeValue ?? "") {
                        case 1:
                            appD?.muviPlayerWaterMark.waterMark?.position = .bottomRight
                        case 2:
                            appD?.muviPlayerWaterMark.waterMark?.position = .bottomLeft
                        case 4:
                            appD?.muviPlayerWaterMark.waterMark?.position = .topRight
                        case 8:
                            appD?.muviPlayerWaterMark.waterMark?.position = .topLeft
                        default:
                            appD?.muviPlayerWaterMark.waterMark?.position = .dynamic
                        }
                    }
                    
                    else if eachNode.nodeCode == "security_opacity" {
                        appD?.muviPlayerWaterMark.waterMark?.opacity = Int(eachNode.nodeValue ?? "0")
                    }
                    else if eachNode.nodeCode == "security_watermark_number" {
                        appD?.muviPlayerWaterMark.waterMark?.time = Int(eachNode.nodeValue ?? "0")
                    }
                    else if eachNode.nodeCode == "security_watermark_time" {
                        if  Int(eachNode.nodeValue ?? "0") == 1{
                            appD?.muviPlayerWaterMark.waterMark?.timeConstant = 1
                        }
                        else if Int(eachNode.nodeValue ?? "0") == 2{
                            appD?.muviPlayerWaterMark.waterMark?.timeConstant = 60
                        }
                    }
                }
            }
            
            //CMS Subtitle Settings
            else if group.code == "subtitle" {

                for subtitle in group.nodes! {
                    switch subtitle.nodeCode {
                        
                    case UDKey.SUBTITLE_SETTING_NODE:
                        UserDefaults.standard.set(
                            subtitle.nodeValue == "1" ? subtitle.nodeValue : "",
                            forKey: UDKey.SUBTITLE_SETTING_NODE
                        )
                        
                    case UDKey.SUBTITLE_REMEMBER_PREFERENCES:
                        UserDefaults.standard.set(
                            subtitle.nodeValue == "1" ? subtitle.nodeValue : "",
                            forKey: UDKey.SUBTITLE_REMEMBER_PREFERENCES
                        )
                        
                    case UDKey.SUBTITLE_SETTING_FONT:
                        UserDefaults.standard.set(
                            subtitle.nodeValue ?? "",
                            forKey: UDKey.SUBTITLE_SETTING_FONT
                        )
                        
                    case UDKey.SUBTITLE_SETTING_SIZE:
                        UserDefaults.standard.set(
                            subtitle.nodeValue ?? "",
                            forKey: UDKey.SUBTITLE_SETTING_SIZE
                        )
                        
                    case UDKey.SUBTITLE_SETTING_FCOLOR:
                        UserDefaults.standard.set(
                            subtitle.nodeValue ?? "",
                            forKey: UDKey.SUBTITLE_SETTING_FCOLOR
                        )
                        
                    case UDKey.SUBTITLE_SETTING_BCOLOR:
                        UserDefaults.standard.set(
                            subtitle.nodeValue ?? "",
                            forKey: UDKey.SUBTITLE_SETTING_BCOLOR
                        )
                        
                    case UDKey.SUBTITLE_SETTING_OPACITY:
                        UserDefaults.standard.set(
                            subtitle.nodeValue ?? "",
                            forKey: UDKey.SUBTITLE_SETTING_OPACITY
                        )
                        
                    default:
                        break
                    }
                }

            } else if group.code == "experience" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "player_watch_history" {
                        appD?.watchHistoryEnabled = Int(eachNode.nodeValue ?? "0") ?? 0
                    }else if eachNode.nodeCode == "player_queue_autoplay_next_episode" {
                        appD?.isAutoPlayEnable = (eachNode.nodeValue == "1") ? true : false
                      if appD?.isAutoPlayEnable == false{
                        UserDefaults.standard.setValue(false, forKey: "autoPlayEnabled")
                      }
                    }else if eachNode.nodeCode == "show_logo" {
                        appD?.showPlayerLogo = (eachNode.nodeValue == "1") ? true : false
                    }else if eachNode.nodeCode == "upload_player_logo" {
                        appD?.playerLogoUrl = eachNode.nodeValue ?? ""
                    }else if eachNode.nodeCode == "muvi_one_chat" {
                        UDConstant.setBoolFromDefaults(key: UDKey.ENABLE_LIVE_CHAT, value: (eachNode.nodeValue == "1") ? true : false)
                    }else if eachNode.nodeCode == "audio_sleep_timer" {
                        let playerSleepTimer = (eachNode.nodeValue == "1") ? true : false
                        appD?.isSleepTimerEnable = playerSleepTimer
                        UserDefaults.standard.set(playerSleepTimer, forKey: "audioSleepTimer")
                    } else if eachNode.nodeCode == "exp_playback_speed_control" {
                        appD?.isExpPlaybackSpeedEnable = (eachNode.nodeValue == "1") ? true : false
                    } else if eachNode.nodeCode == "exp_picture_in_picture" {
                        appD?.isExpPictureInPicture = (eachNode.nodeValue == "1") ? true : false
                    } else if eachNode.nodeCode == "player_fast_foreward" {
                        let playerFastForward = (eachNode.nodeValue == "1") ? true : false
                        appD?.isExpFastForward = playerFastForward
                        UserDefaults.standard.set(playerFastForward, forKey: "playerFastForward")
                    } else if eachNode.nodeCode == "experience_skip_intro" {
                        let isSkipIntro = (eachNode.nodeValue == "1") ? true : false
                        appD?.isExpSkipIntro = isSkipIntro
                        UserDefaults.standard.set(isSkipIntro, forKey: "isExpSkipIntro")
                    } else if eachNode.nodeCode == "exp_duration_fast_foreward" {
                        let fastForwardDuration = eachNode.nodeValue ?? ""
                        appD?.isExpFastForwardSecond = fastForwardDuration
                        UserDefaults.standard.set(fastForwardDuration, forKey: "expDurationFastForward")
                    }
                }
                
            }
        }
    }
    
    func setAllConfigForBilling(groupData : [GroupsData]) {
        
        for group in groupData {
            
            if group.code == "monetization" {
                
                if let nodes = group.nodes {
                    for eachNode in nodes {
                        if eachNode.nodeCode == "monetization_mod_prio" {
                            guard let nodeValue = eachNode.nodeValue else {
                                return
                            }
                            do {
                                if let jsonDict = try JSONSerialization.jsonObject(with: (nodeValue.data(using: .utf8))!, options : .allowFragments) as? Dictionary<String,Any>
                                {
                                    let sortOrderDataArr = jsonDict["sort_order_data"] as! NSArray
                                    for i in 0..<sortOrderDataArr.count{
                                        let sortOrderDict = sortOrderDataArr[i] as! Dictionary<String, String>
                                        if sortOrderDict["label"] == "Subscription" { }
                                    }
                                    
                                } else {
                                    print("bad json")
                                }
                            } catch let error as NSError {
                                print(error)
                            }
                        }
                    }
                }
            }
        }
    }
    
    func setAllConfigForDefault() {
        
        let defaults = UserDefaults.standard
        
        //check if seasonpage enable from cms
        
        // is_season_available
        //        defaults.set(parseJSON["is_season_available"] as? Int ?? 0, forKey: "is_season_available")
        
        //let is_login_required_for_freecontent = 1
        //rating enable from CMS
        //        defaults.set(parseJSON["isRating"] as? Int, forKey: "isRatingEnable")
        
        // is_login_required_for_freecontent from CMS
        //        var is_login_required_for_freecontent = parseJSON["is_login_required_for_freecontent"] as? Int ?? 0
        //        if is_login_required_for_freecontent == 1{
        //            defaults.set("1", forKey: "is_login_required_for_freecontent")
        //        } else{
        //            defaults.set("0", forKey: "is_login_required_for_freecontent")
        //        }
        
        //favourite enable from CMS
        // defaults.set(parseJSON["has_favourite"] as? String, forKey: "isFavEnable")
        
        
        //chromecast enable from CMS
        //        defaults.set(parseJSON["chromecast"] as? Int, forKey: "isChromecastEnable")
        
        
        //offline enable from CMS
        //  defaults.set(parseJSON["is_offline"] as? Int, forKey: "isOfflineEnable")
        
        
        let login_avail = 1//parseJSON["is_login"] as? Int ?? 0
        //        let lib = parseJSON["isMylibrary"] as? Int
        //
        //        let deviceRestrict = parseJSON["isRestrictDevice"] as? Int
        //        let streamRestrict = parseJSON["is_streaming_restriction"] as? Int
        //        let watch_history = parseJSON["watch_history"] as? Int
        //        let resume_watch_status = parseJSON["resume_watch_status"] as? Int ?? 1
        //        let resume_watch_last_seen_status = parseJSON["resume_watch_last_seen_status"] as? Int ?? 0
        //        let is_autoplay_enabled = parseJSON["is_autoplay_enabled"] as? Int
        //        let playout = parseJSON["playout"] as? Int
        //        let favourite = parseJSON["has_favourite"] as? Int
        //        let isOfflineEnable = parseJSON["is_offline"] as? Int
        //
        //        let fb_dic = parseJSON["facebook"] as? NSDictionary
        //        let google_dic = parseJSON["google"] as? NSDictionary
        //
        //        let fb_status = fb_dic!["status"] as? Int
        //        let google_status = google_dic!["status"] as? Int
        //        let isChromecastEnable = parseJSON["chromecast"] as? Int
        //        let chromecast_splash_image_url = parseJSON["chromecast_splash_image_url"] as? String
        //
        //
        //
        //        //is_ugc_enabled
        //
        //        let is_ugc_enabled = parseJSON["is_ugc_enabled"] as? Int
        //
        //        //is_a_guestuser
        //        let is_a_guestuser = parseJSON["is_a_guestuser"] as? Int ?? 0
        //        defaults.set(is_a_guestuser, forKey: "is_a_guestuser")
        //
        //        self.appD?.posterWidth = parseJSON["vertical_poster_width"] as? Int ?? 0
        //
        //        self.appD?.posterHeight = parseJSON["vertical_poster_height"] as? Int ?? 0
        //
        //        self.appD?.bannerWidth = parseJSON["banner_width"] as? Int ?? 0
        //
        //        self.appD?.bannerHeight = parseJSON["banner_height"] as? Int ?? 0
        //
        //        // will be removed later
        //
        //        var signUpStep = 0
        //        //1-srtep/2-step
        //        if login_avail == 1{
        //            signUpStep = parseJSON["signup_step"] as? Int ?? 1
        //            if signUpStep == 1{
        //                if targetName == "The ON! Channel"{
        //                    let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
        //                    defaults.set(String(val), forKey: "payment_intigration_phase")
        //                    defaults.set("1", forKey: "signup_step")
        //                }else{
        //                    let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
        //                    defaults.set(String(val), forKey: "payment_intigration_phase")
        //                    defaults.set("1", forKey: "signup_step")
        //                }
        //
        //            }
        //            else if signUpStep == 2 || signUpStep == 0 {
        //                let val = parseJSON["payment_intigration_phase"] as? Int ?? 1 //1
        //                defaults.set(String(val), forKey: "payment_intigration_phase")
        //                defaults.set("2", forKey: "signup_step")
        //            }
        //            else{
        //                // defaults.set("0", forKey: "signup_step")
        //                let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
        //                defaults.set(String(val), forKey: "payment_intigration_phase")
        //                defaults.set("0", forKey: "signup_step")
        //            }
        //
        //        }
        //
        //        else{
        //            signUpStep = 0
        //            defaults.set("0", forKey: "signup_step")
        //        }
        //
        //        if is_ugc_enabled == 1 {
        //
        //            defaults.set("1", forKey: "is_ugc_enabled")
        //
        //        }
        //
        //        else{
        //
        //            defaults.set("0", forKey: "is_ugc_enabled")
        //
        //        }
        //
        //        // is_notifiactionEnabled
        //        let is_notification_enabled = parseJSON["is_notification_enabled"] as? Int
        //        if is_notification_enabled == 1{
        //            defaults.set("1", forKey: "is_notification_enabled")
        //        }
        //        else{
        //            defaults.set("0", forKey: "is_notification_enabled")
        //        }
        //        //plan restricted contents
        //        let plan_SpecificContent_Restrict = parseJSON["plan_SpecificContent_Restrict"] as? Int ?? 1
        //        if plan_SpecificContent_Restrict == 1{
        //            defaults.set("1", forKey: "plan_SpecificContent_Restriction_enabled")
        //        }else{
        //            defaults.set("0", forKey: "plan_SpecificContent_Restriction_enabled")
        //        }
        //
        //is_registration_enabled
        //        let is_registration_enabled = parseJSON["is_registration_enabled"] as? Int ?? 1
        let is_registration_enabled = 1
        
        if is_registration_enabled == 1{
            defaults.set("1", forKey: "is_registration_enabled")
        }
        else{
            defaults.set("1", forKey: "is_registration_enabled")
        }
        
        ///is Purchase History Enabled
        let purchase_History = 1//parseJSON["purchase_history_status"] as? Int ?? 1
        
        if purchase_History == 1{
            defaults.set("1", forKey: "purchase_history_status")
        }
        else{
            defaults.set("0", forKey: "purchase_history_status")
        }
        //        if let con = parseJSON["isPlayList"] as? Int
        //        {
        //            defaults.setValue(con, forKey: "isPlayList")
        //        }else
        //        {
        //            defaults.setValue("0", forKey: "isPlayList")
        //        }
        //
        //        if let con = parseJSON["isQueue"] as? Int
        //        {
        //            defaults.setValue(con, forKey: "isQueue")
        //        }else
        //        {
        //            defaults.setValue("0", forKey: "isQueue")
        //        }
        //
        //        ///is My Plans Enabled
        //        let my_Plans = parseJSON["my_plan_status"] as? Int ?? 1
        //
        //        if my_Plans == 1{
        //            defaults.set("1", forKey: "my_plan_status")
        //        }
        //        else{
        //            defaults.set("0", forKey: "my_plan_status")
        //        }
        //        ///is follow enable
        //        let isFollow = parseJSON["isFollow"] as? Int ?? 0
        //        let can_follow_cast = parseJSON["can_follow_cast"] as? Int ?? 0
        //        let can_follow_mpp = parseJSON["can_follow_mpp"] as? Int ?? 0
        //        let can_follow_category = parseJSON["can_follow_category"] as? Int ?? 0
        //        if isFollow == 1{
        //            defaults.set("1", forKey: "isFollow")
        //        }
        //        else{
        //            defaults.set("0", forKey: "isFollow")
        //        }
        //        if can_follow_cast == 1{
        //            defaults.set("1", forKey: "can_follow_cast")
        //        }
        //        else{
        //            defaults.set("0", forKey: "can_follow_cast")
        //        }
        //        if can_follow_mpp == 1{
        //            defaults.set("1", forKey: "can_follow_mpp")
        //        }
        //        else{
        //            defaults.set("0", forKey: "can_follow_mpp")
        //        }
        //        if can_follow_category == 1{
        //            defaults.set("1", forKey: "can_follow_category")
        //        }
        //        else{
        //            defaults.set("0", forKey: "can_follow_category")
        //        }
        //        if isChromecastEnable == 1{
        //            defaults.set(chromecast_splash_image_url, forKey: "chromecast_splash_image_url")
        //        }
        //        else{
        //            defaults.set("", forKey: "chromecast_splash_image_url")
        //        }
        //
        if login_avail == 1{
            defaults.set("1", forKey: "isLoginAvail")
        }
        else{
            defaults.set("1", forKey: "isLoginAvail")
        }
        //        if isOfflineEnable == 1{
        //            defaults.set("1", forKey: "isOfflineEnable")
        //        }
        //        else{
        //            defaults.set("0", forKey: "isOfflineEnable")
        //        }
        
    }
    
    /// makeThumbnailFromText : thumb nail from text
    ///
    /// - Parameter text: String
    /// - Returns: Uiimage
    func makeThumbnailFromText(_ text: String) -> UIImage {
        // some variables that control the size of the image we create, what font to use, etc.
        
        struct LineOfText {
            var string: String
            var size: CGSize
        }
        
        let imageSize = CGSize(width: 80, height: 80)
        let fontSize: CGFloat = 13.0
        let fontName = "OpenSans"
        let font = UIFont(name: fontName, size: fontSize)!
        let lineSpacing = fontSize * 1.2
        
        // set up the context and the font
        
        UIGraphicsBeginImageContextWithOptions(imageSize, false, 0)
        let attributes = [NSAttributedString.Key.font: font]
        
        // some variables we use for figuring out the words in the string and how to arrange them on lines of text
        
        let words = text.components(separatedBy: " ")
        var lines = [LineOfText]()
        var lineThusFar: LineOfText?
        
        // let's figure out the lines by examining the size of the rendered text and seeing whether it fits or not and
        // figure out where we should break our lines (as well as using that to figure out how to center the text)
        
        for word in words {
            let currentLine = lineThusFar?.string == nil ? word : "\(lineThusFar!.string) \(word)"
            let size = currentLine.size(withAttributes: attributes)
            if size.width > imageSize.width && lineThusFar != nil {
                lines.append(lineThusFar!)
                lineThusFar = LineOfText(string: word, size: word.size(withAttributes: attributes))
            } else {
                lineThusFar = LineOfText(string: currentLine, size: size)
            }
        }
        if lineThusFar != nil { lines.append(lineThusFar!) }
        
        // now write the lines of text we figured out above
        
        let totalSize = CGFloat(lines.count - 1) * lineSpacing + fontSize
        let topMargin = (imageSize.height - totalSize) / 2.0
        
        for (index, line) in lines.enumerated() {
            let x = (imageSize.width - line.size.width) / 2.0
            let y = topMargin + CGFloat(index) * lineSpacing
            line.string.draw(at: CGPoint(x: x, y: y), withAttributes: attributes)
        }
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
    }
    
    
}

//MARK: - For UGC (Minis)
extension SplashScreenViewModel {
    func checkUGCAccess(groupData : [GroupsData]) {
        for group in groupData {
            
            if group.code == "content_one_setting" {
                for eachNode in group.nodes! {
                    
                    //MARK: UGC Access
                    if eachNode.nodeCode == "ugc" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "ugc_status")
                    }
                }
            }
            
            if group.code == "ugc_setting" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "vod_access" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "vod_status")
                    }
                    //MARK: Shorts Access
                    else if eachNode.nodeCode == "mini_access" {
                      UserDefaultsManager.shared.isShortsEnabled = (eachNode.nodeValue == "1") ? true : false
                        
                    }
                    //MARK: Mini Length
                    else if eachNode.nodeCode == "max_length" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "mini_max_length")
                    }
                    //MARK: Mini Review Available
                    else if eachNode.nodeCode == "review_workflow" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "mini_review")
                    }
                }
            }
            if  group.code == "maturity_rating_setting"{
                for node in group.nodes!{
                    if node.nodeCode == "maturity_rating" {
                        appD?.isMaturityRatingEnabled = (node.nodeValue == "1") ? true : false
                    }
                }
            }
        }
    }
}

//MARK: - Language Translation
extension SplashScreenViewModel {
    
    //Call language translation api; Call geoblock api -> language api -> translation api
    func getLangTranslationList(postCompleted : @escaping (_ succeeded: Bool) -> ()) {
        
        //Get country code
        self.geoBlockApiForLanguage { succeeded, country_code in
            if succeeded && !country_code.isEmpty {
                
                //Get language list
                self.getLanguageList(country_code) { succeeded, languageList in
                    if succeeded && languageList.count > 0 {
                        LanguageTranslation.shared.languageList.removeAll()
                        LanguageTranslation.shared.languageList = languageList

                        var langCode = ""
                        //Get selected language code
                        
                        if let selectedLanguageCode = UserDefaults.standard.value(forKey: "language_code") as? String, selectedLanguageCode.isEmpty == false {
                            languageList.compactMap { languageData in
                            
                                //Check selected language code present in language list
                                 if languageData.languageCode == selectedLanguageCode {
                                     langCode = selectedLanguageCode
                                 }
                             }
                         }
                        
                         //Get primary language code if selected language code not present in language list
                         if let primaryLanguage = UserDefaults.standard.dictionary(forKey: "primary_language"), langCode.isEmpty == true {
                             langCode = primaryLanguage["language_code"] as? String ?? ""
                         }
 
                         UserDefaults.standard.setValue(langCode, forKey: "language_code")
 
                        //Get language translation list
                        self.getLanguageTranslation(langCode) { succeeded, translationDict in
                            if succeeded && translationDict.count > 0 {
                                let filtered = translationDict.compactMapValues { value -> String? in
                                    return value as? String
                                }
                                LanguageTranslation.shared.translationList.removeAll()
                                LanguageTranslation.shared.translationList = filtered
                                postCompleted(true)
                            }
                            else {
                                postCompleted(true)
                                ///self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.TRANSLATION_LIST_ERROR))
                            }
                        }
                    }
                    else {
                        postCompleted(true)
                        ///self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.LANGUAGE_LIST_ERROR))
                    }
                }
            }
            else {
                postCompleted(true)
                ///self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.GEOBLOCK_ERROR))
            }
        }
    }
    
    //Call geoblock api to get country code for language list api. The ip address is set as ":ip"
    func geoBlockApiForLanguage(postCompleted : @escaping (_ succeeded: Bool, _ country_code: String) -> ()) {
        ApiGateway.shared.checkGeoBlock { status in
            postCompleted(status, UDConstant.getStringFromDefaults(key: "country_code"))
        }
    }
    
    //MARK: Get Available Languages
    func getLanguageList(_ countryCode: String = "IN", postCompleted : @escaping (_ succeeded: Bool, _ languageList: [languageData]) -> ()) {
        
        ApiGateway.shared.getAllLanguageList(countryCode: countryCode) { output, response, error in
            DispatchQueue.main.async {
                if let output = output, let response = response {
                    if output.data?.languageList?.count ?? 0 > 0 {
                        
                        //Save language list to cache
                        CacheData.saveCacheData(with: "Language_List", cacheJson: response)
                        
                        var languageData = [languageData]()
                        let _ = output.data?.languageList?.compactMap({ languageList in
                            if languageList.isPrimary == 1 {
                                //Save primary language info in userdefaults
                                var primaryLanguageData: [String:String] = UserDefaults.standard.object(forKey: "primary_language") as? [String:String] ?? [:]
                                primaryLanguageData.updateValue(languageList.name ?? "", forKey: "language_name")
                                primaryLanguageData.updateValue(languageList.languageCode ?? "", forKey: "language_code")
                                primaryLanguageData.updateValue(languageList.storeLanguageUuid ?? "", forKey: "store_language_uuid")
                                primaryLanguageData.updateValue(languageList.languageUuid ?? "", forKey: "language_uuid")
                                UserDefaults.standard.set(primaryLanguageData, forKey: "primary_language")
                            }
                            languageData.append(languageList)
                        })
                        postCompleted(true, languageData)
                        return
                    }
                    
                    postCompleted(false, [])
                    
                } else if let _ = error {
                    postCompleted(false, [])
                }
            }
        }
    }
    
    //MARK: Get Translation List
    func getLanguageTranslation(_ lang_code: String = "en", postCompleted : @escaping (_ succeeded: Bool, _ translationDict: [String:Any]) -> ()) {
        
        ApiGateway.shared.getLanguageTranslation(languageCode: lang_code) { response, error in
            DispatchQueue.main.async { [self] in
                if let response = response {
                    //Save language translation list to cache
                    CacheData.saveCacheData(with: "Language_Translation", cacheJson: response)
                    self.languageResponse?(true)
                    postCompleted(true, response as? [String : Any] ?? [:])
                } else if let _ = error {
                    self.languageResponse?(false)
                    postCompleted(false, [:])
                }
            }
        }
    }
    
    
    func getLanguageListFromCache() -> [languageData] {
        var languageDict = [languageData]()
        
        if CacheData.hasCacheData(with: "Language_List") {
            let cacheData = CacheData.getCacheData(with: "Language_List")
            
            if let languageCacheData = cacheData {
                do {
                    let decoder = JSONDecoder()
                    decoder.keyDecodingStrategy = .convertFromSnakeCase
                    let languageData = try decoder.decode(AllLanguageOutput.self, from: languageCacheData)
                    let languageList = languageData.data?.languageList
                    
                    if languageList?.count ?? 0 > 0 {
                        languageList?.compactMap({ languageData in
                            languageDict.append(languageData)
                        })
                    }
                } catch let myJSONError {
                    print(myJSONError)
                }
            }
        }
        
        return languageDict
    }
    
    func getTranslationListFromCache() -> [String : String] {
        var translationDict = [String : String]()
        
        if CacheData.hasCacheData(with: "Language_Translation") {
            let cacheData = CacheData.getCacheData(with: "Language_Translation")
            
            if let translationCacheData = cacheData {
                do {
                    let dict = try JSONSerialization.jsonObject(with: translationCacheData, options: [])
                    translationDict = dict as? [String : String] ?? [:]
                } catch let myJSONError {
                    print(myJSONError)
                }
            }
        }
        
        return translationDict
    }
}

//MARK: - CMS Driven Login & Registration
extension SplashScreenViewModel {
    
    func getUserSettings(groupData : [GroupsData]) {
        for group in groupData {
            if group.code == "user_settings" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "require_registration" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "require_registration")
                      if eachNode.nodeCode == ""{
                        UserDefaults.standard.removeObject(forKey: UDKey.KEYLOGIN)
                      }
                    }
                    if eachNode.nodeCode == "multiple_profile" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MULTIPLE_PROFILE)
                        self.multipleProfileDataUpdated = true
                    }
                    if eachNode.nodeCode == "limit_profile" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.LIMIT_PROFILE)
                    }
                    if eachNode.nodeCode == UDKey.REFERRAL_PROGRAM {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.REFERRAL_PROGRAM)
                    }
                    if eachNode.nodeCode == UDKey.REFERRAL_DISCOUNT {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.REFERRAL_DISCOUNT)
                    }
                }
            }
            else if group.code == "muvi_auth" {
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "muvi_auth_email" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MUVI_AUTH_EMAIL)
                    } else if eachNode.nodeCode == "muvi_auth_email_verification"  {
                      UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MUVI_AUTH_EMAIL_VERIFICATION)
                    } else if eachNode.nodeCode == "muvi_auth_mobile" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MUVI_AUTH_MOBILE)
                    } else if eachNode.nodeCode == "muvi_auth_mobile_otp" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MUVI_AUTH_MOBILE_OTP)
                    } else if eachNode.nodeCode == "muvi_auth_mobile_email" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MUVI_AUTH_MOBILE_EMAIL)
                    } else if eachNode.nodeCode == "muvi_auth_mobile_email_mandatory" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: UDKey.MUVI_AUTH_MOBILE_EMAIL_MANDATORY)
                    }
                }
            }
        }
    }
}

//MARK: - Manage Mobile Config for Subcription if app is not live
extension SplashScreenViewModel {
   
    func getMobileConfig() {        
        ApiGateway.shared.getMobileConfig { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    if output.code == 200 {
                        if let mobileData = output.data?.filter({$0.appName == "iOS App"}), mobileData.count > 0 {
                            let _ = mobileData.map { data in
                                if data.receiptVerificationUrl != Utility.shared.getMobileConfig() {
                                    self.manageMobileConfig()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    func manageMobileConfig() {
        ApiGateway.shared.manageMobileConfig { _, _ in }
    }
}

//MARK: - Push Notification
extension SplashScreenViewModel {
    
    func saveDeviceDetails(postCompleted : @escaping (_ succeeded: Bool) -> ()) {
        let appToken = UserDefaults.standard.string(forKey: "app_token") ?? ""
        let userUuid = UserDefaults.standard.string(forKey: "id") ?? ""
        let deviceUUID: String = UserDefaults.standard.value(forKey: "DeviceUUID") as? String ?? ""  //PushNotification.shared.getDeviceUniqueID() ?? ""
        let fcmToken: String = UserDefaults.standard.value(forKey: "FCMToken") as? String ?? "" //PushNotification.shared.fcmToken
  
        ApiGateway.shared.saveDeviceDetails(appToken: appToken, deviceUUID: deviceUUID, fcmToken: fcmToken, userUuid: userUuid) { status, error in
            postCompleted(true)
        }
    }
    
    // Not required
    func getDeviceDetails() {            
        ApiGateway.shared.getDeviceData { output, error in
            DispatchQueue.main.async {
                if let output = output { }
                else if let error = error {
                    self.makeToast?(error.errorDescription)
                }
            }
        }
    }
}

//MARK: - Monetization details api - To fetch store pricing status
extension SplashScreenViewModel {
    func isOnlySubscriptionEnabled(completion: @escaping (Bool) -> Void) {
        ApiGateway.shared.getMonetizationData { response in
            guard let methods = response?.data?.monetizationMethods else {
                completion(false)
                UDConstant.setBoolFromDefaults(key: UDKey.IS_PPV_ENABLED, value: false)
                UDConstant.setBoolFromDefaults(key: UDKey.IS_SUBSCRIPTION_ENABLED, value: false)
                return
            }

            let isSubscriptionEnabled = methods.contains {
                $0.monetizationCode == "subscription"
            }

            let isPPVEnabled = methods.contains {
                $0.monetizationCode == "payperview"
            }
            
            UDConstant.setBoolFromDefaults(key: UDKey.IS_PPV_ENABLED, value: isPPVEnabled)
            UDConstant.setBoolFromDefaults(key: UDKey.IS_SUBSCRIPTION_ENABLED, value: isSubscriptionEnabled)
            
            // true if subscription is enabled AND ppv is NOT enabled
            // OR if both subscription and ppv are NOT present
            if (isSubscriptionEnabled && !isPPVEnabled) || (!isSubscriptionEnabled && !isPPVEnabled) {
                completion(true)
            } else {
                completion(false)
            }
        }
    }
}

//MARK: - EPG: Template List API
extension SplashScreenViewModel {
    
    func getTemplateUuid(completion: @escaping (String) -> Void) {
        ApiGateway.shared.getEPGTemplateList(templateName: "Default", contentType: 7) { output, error in
            
            guard output != nil else {
                completion("")
                return
            }
            
            guard let templateList = output?.data?.templateList,
                  let firstTemplate = templateList.first,
                  let templateTrans = firstTemplate.templateTrans else {
                completion("")
                return
            }
                   
            if let addToEPGField = templateTrans.first(where: {
                $0.templateTransFieldAlias == UDKey.ADD_TO_EPG_FLAG
            }) {
                completion(addToEPGField.templateTransFieldUuid ?? "")
                return
            }
            
            completion("")
            return
        }
    }
}

//MARK: - Banner Ad
extension SplashScreenViewModel {
    
    func parseVDOutputResponse(_ vdOutput: VDOutputModel?) {
        print(vdOutput)
        if let data = vdOutput {
            VDSharedDataManager.shared.update(with: data)
        }
    }
}
