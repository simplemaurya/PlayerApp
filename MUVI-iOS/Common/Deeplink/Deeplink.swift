//
//  Deeplink.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 11/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK
import MinisPlayer

class Deeplink: NSObject {
    static let shared: Deeplink = Deeplink()
    override init() {}
    
    var window = UIApplication.shared.keyWindow!
    let appd = UIApplication.shared.delegate as! AppDelegate
    let shortsViewModel = ShortsPlayerViewModel()
    var alertUtility = AlertUtility()
    var viewController = UIViewController()

    var fromDeeplink: Bool = false
    var fromPlaylist: Bool = false
    var fromReferralLink : Bool = false
  
    var stopPip:Bool = false
    var query = ""
    var fromLogin: Bool = false
    var baseURL: String = ""
    var contentName: String = ""
    var contentDesc: String = ""
    var contentPoster: String = ""
    var contentUuid: String = ""
    var contentAssetType: String = "0"
    var contentFormat: String = ""
    var structureUuid: String = ""
    var rootParentUuid: String = ""
    var isParent: String = "0"
    var contentLevel: String = ""
    var contentCreatedBy: String = ""
    var maturityRating: String = ""
    var userType: String = ""
    var seasonUuid: String = ""
    var isPlaylist: String = ""
    var deviceId: String = "3"
    
    var page = 1
    var perPageCount = 0
    var childContent = [ContentList]()
    let pollsViewModel = PollsViewModel.shared
  
    let homePageViewModel = HomePageViewModel()
    
    init(contentUuid: String? = "", rootParentUuid: String? = "", seasonUuid: String? = "", structureUuid: String? = "", isParent: String? = "0", contentLevel: String? = "0", contentAssetType: String? = "0", contentFormat: String? = "", isPlaylist: String? = "", contentCreatedBy: String? = "", maturityRating: String? = "", userType: String? = "", contentName: String? = "", contentPoster: String? = "", baseURL: String? = nil, deviceId: String? = "3") {
        self.baseURL = baseURL ?? ""
        self.contentName = contentName ?? ""
        self.contentPoster = contentPoster ?? ""
        self.contentUuid = contentUuid ?? ""
        self.contentAssetType = contentAssetType ?? "0"
        self.contentFormat = contentFormat ?? ""
        self.structureUuid = structureUuid ?? ""
        self.rootParentUuid = rootParentUuid ?? ""
        self.isParent = isParent ?? "0"
        self.contentLevel = contentLevel ?? ""
        self.contentCreatedBy = contentCreatedBy ?? ""
        self.maturityRating = maturityRating ?? ""
        self.userType = userType ?? ""
        self.seasonUuid = seasonUuid ?? ""
        self.isPlaylist = isPlaylist ?? ""
        self.deviceId = deviceId ?? "3"
    }
    
    enum CodingKeys: String {
        case contentUUID = "content_uuid"
        case contentAssetType = "content_asset_type"
        case contentFormat = "content_format"
        case structureUUID = "structure_uuid"
        case rootParentUUID = "root_parent_uuid"
        case isParent = "is_parent"
        case contentLevel = "content_level"
        case contentCreatedBy = "content_created_by"
        case userType = "user_type"
        case maturityRating = "maturity_rating"
        case seasonUUID = "season_uuid"
        case isPlaylist = "is_playlist"
        case deviceID = "device_id"
    }
    
    func shareContent(from viewController: UIViewController) {
        self.viewController = viewController
        
        let appAssociatedLink = Utility.shared.applink
        let appToken:String = UserDefaults.standard.value(forKey: "app_token") as? String ?? ""
        let storeKey:String = UserDefaults.standard.value(forKey: "store_key") as? String ?? ""
        
        let path = "https://\(appAssociatedLink)/sharecontent?data="
        var query = ""
        query.append("app_token=\(appToken)&")
        query.append("store_key=\(storeKey)&")
        query.append("\(CodingKeys.contentUUID.rawValue)=\(self.contentUuid)&")
        query.append("\(CodingKeys.contentAssetType.rawValue)=\(self.contentAssetType)&")
        query.append("\(CodingKeys.contentFormat.rawValue)=\(self.contentFormat)&")
        query.append("\(CodingKeys.structureUUID.rawValue)=\(self.structureUuid)&")
        query.append("\(CodingKeys.rootParentUUID.rawValue)=\(self.rootParentUuid)&")
        query.append("\(CodingKeys.isParent.rawValue)=\(self.isParent)&")
        query.append("\(CodingKeys.contentLevel.rawValue)=\(self.contentLevel)&")
        query.append("\(CodingKeys.contentCreatedBy.rawValue)=\(self.contentCreatedBy)&")
        query.append("\(CodingKeys.userType.rawValue)=\(self.userType)&")
        query.append("\(CodingKeys.maturityRating.rawValue)=\(self.maturityRating)&")
        query.append("\(CodingKeys.seasonUUID.rawValue)=\(self.seasonUuid)&")
        query.append("\(CodingKeys.isPlaylist.rawValue)=\(self.isPlaylist)&")
        query.append("\(CodingKeys.deviceID.rawValue)=3")
        print("$$$ deeplink - query", query)
        
        let encodeQuery = query.encodeData()
        // Construct the deep link URL for the video
        let shareURL = path + encodeQuery
        print("$$$ longURL: \(shareURL)")
        let targetDomain = "https://\(appAssociatedLink)/"
        let croppedDescription = String(self.contentDesc.prefix(200))
        self.getShortenURL(longURL: shareURL, targetDomain: targetDomain, posterURL: self.contentPoster, siteURL: targetDomain, description: croppedDescription, title: self.contentName) { shortURL in
            guard let shortURL = shortURL else {
                print("Failed to generate a short URL.")
                return
            }
            
            print("$$$ shortURL: \(shortURL)")
            
            let appName = Bundle.main.infoDictionary?["CFBundleName"]
            let text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.HEY_IM_WATCHING)) \(self.contentName) \(LanguageTranslation.shared.getLangString(key: LanguageKey.SMALL_ON)) \(appName ?? ""). \(LanguageTranslation.shared.getLangString(key: LanguageKey.CHECK_IT_OUT_ON))"
            
            let items = [text, URL(string: shortURL)!] as [Any]
            
            print("$$$ share URL: \(shortURL)")
            
            DispatchQueue.main.async {
                PlayerLoader.hide()
                ProgressIndicator.shared.hide()
                let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)
                activityViewController.popoverPresentationController?.sourceView = viewController.view
                activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop ]
                activityViewController.completionWithItemsHandler = { (activityType, completed, returnedItems, error) in
                 
                  NotificationCenter.default.post(
                      name: NSNotification.Name("PlayContent"),
                      object: nil,
                      userInfo: ["contentUuid": self.contentUuid]
                  )
                }
              
                viewController.present(activityViewController, animated: true, completion: nil)
            }
        }
    }
    
    func handleDeeplink(_ query: String) {
        let queryStr = query.replacingOccurrences(of: "data=", with: "")
        if let decodedQuery = queryStr.decodeData() {
            print("$$$ deeplink - decode", decodedQuery)
            if let deeplink = self.parseQueryString(decodedQuery) {
              DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                let topVC = UIApplication.topViewController()
                   let isPlayerOpen = topVC is MinisPlayerViewController || (topVC as? UINavigationController)?.topViewController is MinisPlayerViewController
                   
                   if isPlayerOpen {
                       // ✅ 2. Dismiss it first, and wait until it's completely gone
                       topVC?.dismiss(animated: false, completion: { [weak self] in
                           // Execute the code recursively on the main thread now that the window is clear
                           DispatchQueue.main.async {
                             self?.navigateFromDeeplink(deeplink: deeplink)
                           }
                       })
                       return
                   }else{
                     self.navigateFromDeeplink(deeplink: deeplink)
                   }
              }
            }
        }
    }
    
    func parseQueryString(_ queryString: String) -> Deeplink? {
        var parameters = [String: String]()
        let pairs = queryString.split(separator: "&")
        
        for pair in pairs {
            let keyValue = pair.split(separator: "=")
            if keyValue.count == 2, let key = keyValue.first, let value = keyValue.last {
                parameters[String(key)] = String(value)
            }
        }
    
        let parsedData = Deeplink(contentUuid: parameters[CodingKeys.contentUUID.rawValue],
                                  rootParentUuid: parameters[CodingKeys.rootParentUUID.rawValue],
                                  seasonUuid: parameters[CodingKeys.seasonUUID.rawValue],
                                  structureUuid: parameters[CodingKeys.structureUUID.rawValue],
                                  isParent: parameters[CodingKeys.isParent.rawValue],
                                  contentLevel: parameters[CodingKeys.contentLevel.rawValue],
                                  contentAssetType: parameters[CodingKeys.contentAssetType.rawValue],
                                  contentFormat: parameters[CodingKeys.contentFormat.rawValue],
                                  isPlaylist: parameters[CodingKeys.isPlaylist.rawValue],
                                  contentCreatedBy: parameters[CodingKeys.contentCreatedBy.rawValue],
                                  maturityRating: parameters[CodingKeys.maturityRating.rawValue],
                                  userType: parameters[CodingKeys.userType.rawValue])
       
        //Check content maturity for not playlist content
 //       if parsedData.isPlaylist != "1" {
            let AgeAsInt:Int = Int(parsedData.maturityRating) ?? 0
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.value(forKey: UDKey.MULTIPLE_PROFILE) as? String == "1" && AgeAsInt > 0 {
                if self.appd.userMaturityAge != 0 && self.appd.userMaturityAge < AgeAsInt {
                    UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_LOAD_THIS_CONTENT), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return nil
                }
            }
 //       }
        
        return parsedData
    }
    
    func navigateFromDeeplink(deeplink: Deeplink) {
        switch (deeplink.contentAssetType, deeplink.isPlaylist) {
        case ("1", "0"),("8", "0"),("4", "0"):
        if deeplink.contentFormat == "shorts"{
          self.shortsViewModel.getContentDetails(contentUuid: deeplink.contentUuid) { output in
              self.validatePlayerNavigation(input: output ?? [ContentList()])
            }
          return
          }
            if deeplink.isParent == "0"  && deeplink.contentLevel == "0" {
                deeplink.rootParentUuid = deeplink.contentUuid
                self.navigateToDetailsVC(.VOD_SINGLE, contentdata: deeplink)
            }
            else {
                self.navigateToDetailsVC(.VOD_MULTI, contentdata: deeplink)
            }
            break
            
        case ("2", "0"):
            if deeplink.isParent == "0"  && deeplink.contentLevel == "0" {
                deeplink.rootParentUuid = deeplink.contentUuid
                self.navigateToDetailsVC(.AOD_SINGLE, contentdata: deeplink)
            }
            else {
                if deeplink.contentUuid == deeplink.rootParentUuid {
                    self.navigateToDetailsVC(.AOD_MULTI, contentdata: deeplink)
                }
                else {
                    if UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" ||
                        UIApplication.topViewController()?.nibName == "PhoenixAudioMiniViewController" {
                        self.appd.aodDeeplink = true
                        UIApplication.topViewController()?.navigationController?.popViewController(animated: true, completion: {
                            UIApplication.topViewController()?.navigationController?.setNavigationBarHidden(false, animated: false)
                        })
        
                        AudioAd.shared.preRoll = nil
                        AudioAd.shared.midRoll = nil
                        AudioAd.shared.postRoll = nil
                        AudioAd.shared.isAudioAdPlaying = false
                        AudioAd.shared.currentTrackInfo = nil
                        AudioAd.shared.isSliderSeeking = false
                        AudioAd.shared.currentAdPlayer = ""
                        ContentSupport.shared.closeAudioPlayer()
                
                        self.navigateToDetailsVC(.AOD_CHILD, contentdata: deeplink)
                    }
                    else {
                        self.navigateToDetailsVC(.AOD_CHILD, contentdata: deeplink)
                    }
                }
            }
            
            break
          
        case ("6", "0"):
            if deeplink.isParent == "0"  && deeplink.contentLevel == "0" {
                deeplink.rootParentUuid = deeplink.contentUuid
              self.navigateToDetailsVC(.DOC_SINGLE, contentdata: deeplink)
            }
            else {
              self.navigateToDetailsVC(.DOC_MULTI, contentdata: deeplink)
            }
            break
          
        case ("1", "1"):
            self.navigateToDetailsVC(.VOD_PLAYLIST, contentdata: deeplink)
            break
            
        case ("2", "1"):
            if deeplink.rootParentUuid != deeplink.contentUuid {
                if UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" ||
                    UIApplication.topViewController()?.nibName == "PhoenixAudioMiniViewController" {
                   
                    self.appd.aodDeeplink = true
                    UIApplication.topViewController()?.navigationController?.popViewController(animated: true, completion: {
                        UIApplication.topViewController()?.navigationController?.setNavigationBarHidden(false, animated: false)
                    })
                    
                    AudioAd.shared.preRoll = nil
                    AudioAd.shared.midRoll = nil
                    AudioAd.shared.postRoll = nil
                    AudioAd.shared.isAudioAdPlaying = false
                    AudioAd.shared.currentTrackInfo = nil
                    AudioAd.shared.isSliderSeeking = false
                    AudioAd.shared.currentAdPlayer = ""
                    ContentSupport.shared.closeAudioPlayer()
            
                  self.navigateToDetailsVC(.AOD_CHILD, contentdata: deeplink,isPlaylist: true)
                }
                else {
                  self.navigateToDetailsVC(.AOD_CHILD, contentdata: deeplink,isPlaylist: true)
                }
            }
            else {
                self.navigateToDetailsVC(.AOD_PLAYLIST, contentdata: deeplink)
            }
            break
          
        case ("6", "1"):
          self.navigateToDetailsVC(.DOC_PLAYLIST, contentdata: deeplink)
            break
          
        case (_, _):
            break
        }
    }

  
  func getChildData(contentData:ContentList,parentUuid:String,contentLevel:Int,isPlaylist:Bool = false){
    self.getChildContent(rootparentuuid: parentUuid, contentuuid: contentData.contentUuid ?? "", contentlevel: contentLevel, page: self.page,isPlaylist:isPlaylist, completion: { sharedcontent in
            if sharedcontent != nil {
                var contentData = ContentList()
    
                    if (contentLevel == 1 || contentLevel == 2){
                        contentData.contentUuid = sharedcontent?[0].contentUuid
                        contentData.contentAssetType = 2
                        print("sharedcontent", sharedcontent?[0])
                        contentData.contentName = sharedcontent?[0].contentName
                        contentData.isFreeContent = sharedcontent?[0].isFreeContent
                        contentData.castDetails = sharedcontent?[0].castDetails
                        contentData.contentLevel = contentLevel
                        contentData.rootParentUuid = sharedcontent?[0].rootParentUuid
                        contentData.contentParentUuid = sharedcontent?[0].contentParentUuid
                        contentData.structureUuid = sharedcontent?[0].structureUuid
                        
                        self.fromDeeplink = true
                        self.fromPlaylist = isPlaylist
                        let homeViewModel = HomePageViewModel()
                        homeViewModel.playEndLevelChild(content: contentData, fromdeeplink: true)
                        return
                    }
            }
        })
    }
    
    func navigateToDetailsVC(_ type: ScreenType, contentdata: Deeplink, isPlaylist: Bool = false) {
        if type == .AOD_CHILD {
            let currentTemplate = MuviTemplate.shared.activeTemplate
            switch currentTemplate {
                
            case .Phoenix:
                self.appd.navigateToHome(storyboard: Storyboard.PHOENIX_MAIN, rootstoryboard: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER)
                break
                
            case .Raiden:
                self.appd.navigateToHome(storyboard: StoryboardRaiden.RAIDEN_MAIN, rootstoryboard: StoryboardRaiden.RAIDEN_MAIN_TABBAR)
                break
                
            default:
                break
            }
            var contentData = ContentList()
            contentData.contentUuid = contentdata.contentUuid
            contentData.rootParentUuid = contentdata.rootParentUuid
            contentData.contentParentUuid = contentdata.seasonUuid
            contentData.contentAssetType = 2
            contentData.contentLevel = viewController.getContentLevel(structureUuid: contentdata.structureUuid)
            
            var parentUuid = ""
            var contentlevel = 0
            
            if contentdata.contentLevel == "1" {
                parentUuid = contentdata.rootParentUuid
                contentlevel = 1
            }
            else if contentdata.contentLevel == "2" {
                parentUuid = contentdata.seasonUuid
                contentlevel = 2
            }
            
            DispatchQueue.main.async {
                showOverlay()
                self.stopPip = true
                self.page = 1
                self.perPageCount = 0
                self.childContent.removeAll()
                self.getChildData(contentData: contentData, parentUuid: parentUuid, contentLevel: Int(contentlevel),isPlaylist: isPlaylist)
                
                return
            }
        }
        
        var navigationData = Navigation.Model()
        navigationData.contentTypeId = Int(contentdata.contentAssetType)
        navigationData.permalink = contentdata.contentUuid
        navigationData.contentUuid = contentdata.contentUuid
        navigationData.contentName = contentdata.contentName
        navigationData.structureUuid = contentdata.structureUuid
        navigationData.path = ""
        navigationData.mainParentUuid = contentdata.contentUuid
        navigationData.contentCreatedBy = contentdata.contentCreatedBy
        navigationData.userType = contentdata.userType
        navigationData.isPlaylist = Int(contentdata.isPlaylist)
        navigationData.allowedLevel = viewController.getContentLevel(structureUuid: contentdata.structureUuid)
        var isSeason = false
        
        if navigationData.allowedLevel == 1 {
            navigationData.contentParentUuid = ""
            navigationData.rootParentUuid = contentdata.rootParentUuid
        }
        else if navigationData.allowedLevel == 2 {
            navigationData.contentParentUuid = ""
            navigationData.rootParentUuid = contentdata.rootParentUuid
            isSeason = false
            
        }
        else if navigationData.allowedLevel == 3 {
            navigationData.contentParentUuid = contentdata.seasonUuid
            navigationData.rootParentUuid = contentdata.rootParentUuid
            isSeason = true
        }
        
        ProgressIndicator.shared.hide()
        
        let currentTemplate = MuviTemplate.shared.activeTemplate
        switch currentTemplate {
            
        case .Phoenix:
            viewController.navigateToPhoenixDetailsScreens(type, isSeason, navigationData: navigationData)
            break
            
        case .Raiden:
            viewController.navigateToRaidenDetailsScreen(type, isSeason, navigationData: navigationData)
            break
        default:
            break
        }
    }
}

extension Deeplink {
    func getnextChildContent(contentUuid:String,rootParentUuid:String,contentLevel:Int,isPlaylist:Bool = false){
      self.getChildContent(rootparentuuid: rootParentUuid, contentuuid: contentUuid, contentlevel: contentLevel,page:page,isPlaylist: isPlaylist) { sharedcontent in
            if sharedcontent != nil {
                var contentData = ContentList()
//                let sharedContent: [ContentList] = self.childContent.filter({$0.contentUuid == contentUuid})
                    if (contentLevel == 1 || contentLevel == 2){
                        contentData.contentUuid = sharedcontent?[0].contentUuid
                        contentData.contentAssetType = 2
                        
                        contentData.contentName = sharedcontent?[0].contentName
                        contentData.isFreeContent = sharedcontent?[0].isFreeContent
                        contentData.castDetails = sharedcontent?[0].castDetails
                        contentData.contentLevel = contentLevel
                        contentData.rootParentUuid = sharedcontent?[0].rootParentUuid
                        contentData.contentParentUuid = sharedcontent?[0].contentParentUuid
                        contentData.structureUuid = sharedcontent?[0].structureUuid
                        
                        self.fromDeeplink = true
                        self.fromPlaylist = isPlaylist
                        let homeViewModel = HomePageViewModel()
                        homeViewModel.playEndLevelChild(content: contentData, fromdeeplink: true)
                        return
                    }
            }
        }
    }
    
    func getChildContent(rootparentuuid: String, contentuuid: String, contentlevel: Int,page: Int = 1,isPlaylist:Bool = false, completion: @escaping ([ContentList]?) -> Void) {
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getAllChildForDeeplink(parentUuid: rootparentuuid, page: self.page) { (output, page, error) in
                if let output = output, let childContent = output.childList?.childList?.childContent, childContent.count > 0 {

                    self.perPageCount = self.perPageCount + childContent.count
                    self.childContent = childContent.filter({$0.contentUuid == contentuuid})
                    if !self.childContent.isEmpty{
                        completion(self.childContent)
                        return
                    }else{
                        self.page = self.page + 1
                        if self.perPageCount < output.childList?.pageInfo?.totalCount ?? 0{
                          self.getnextChildContent(contentUuid: contentuuid, rootParentUuid: rootparentuuid, contentLevel: contentlevel,isPlaylist:isPlaylist)
                        }else{
                            DispatchQueue.main.async {
                                let currentTemplate = MuviTemplate.shared.activeTemplate
                                switch currentTemplate {
                                case .Phoenix:
                                    PhoenixHomeViewController.shared.showactivityIndicator(show: false)
                                    break
                                case .Raiden:
                                    RaidenHomeViewController.shared.showactivityIndicator(show: false)
                                    break
                                case .Classic:
                                    break
                                case .Revo:
                                    break
                                }
                                self.alertUtility.showAlertDefault(vc: self.appd.topViewController() ?? UIViewController(), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA))
                            }
                        }
                    }
                }
                else{
                    DispatchQueue.main.async {
                        let currentTemplate = MuviTemplate.shared.activeTemplate
                        switch currentTemplate {
                        case .Phoenix:
                            PhoenixHomeViewController.shared.showactivityIndicator(show: false)
                            break
                        case .Raiden:
                            RaidenHomeViewController.shared.showactivityIndicator(show: false)
                            break
                        case .Classic:
                            break
                        case .Revo:
                            break
                        }
                        self.alertUtility.showAlertDefault(vc: self.appd.topViewController() ?? UIViewController(), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA))
                    }
                }

                }
                
        }
        else {
            completion(nil)
            return
        }
    }
}

extension Deeplink: PhoenixAudioPlayerDelegate {
    func playAudioChild(contentdata: ContentList?, audiodata: AudioPlayerModel?, audioaddata: AudioAdInfo?, mediadetails: MediaDetails?) {
        self.appd.homeAodData = contentdata ?? nil
        
        let viewcontroller =  PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
        ///viewcontroller.posterUrl = self.homePageViewModel.endChildPoster
        ///viewcontroller.name = self.homePageViewModel.endChildName
        viewcontroller.rootParentUuid = contentdata?.rootParentUuid
        viewcontroller.maturityRatingMinAge = audiodata?.maturityRating ?? 0
        
        //Analytics
        viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
        viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
        ///viewcontroller.customData.contentName = self.homePageViewModel.endChildName
        viewcontroller.customData.contentCreatedBy = contentdata?.contentCreatedBy ?? ""
        viewcontroller.customData.userType = contentdata?.userType ?? ""
        self.appd.mediaCustomData = viewcontroller.customData
        
        //Audio ad
        viewcontroller.setAudioAdInfo(preroll: audioaddata?.preRoll, midroll: audioaddata?.midRoll, postroll: audioaddata?.postRoll)
        viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
        AudioAd.shared.isAudioAdPlaying = false
        AudioAd.shared.currentTrackInfo = nil
        AudioAd.shared.isSliderSeeking = false
        AudioAd.shared.currentAudioURL = audiodata?.audioUrl
        AudioAd.shared.currentAudioResumeTime = audiodata?.resumeTime ?? 0.0
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
        self.appd.isAudioPostRollPlaying = false
        
        //Repeat & shuffle
        Audio.shared.nextShuffleSet.removeAll()
        Audio.shared.shuffleLoop.removeAll()
        
      /*  self.appd.currentQueue.removeAll()
        let sharedSong = QueueModel(name: contentdata?.contentName ?? "", permalink: contentdata?.contentPermalink ?? "", movieStreamID: contentdata?.contentUuid ?? "", movieStreamUniqID: contentdata?.contentUuid ?? "", uniq_id: contentdata?.contentUuid ?? "", posterUrl: mediadetails?.posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: mediadetails?.posters?.mobileApps?[0].fileUrl ?? "", content_types_id: "2", cast: audiodata?.castName ?? "", (contentdata?.isFreeContent ?? false ? 1 : 0))
        self.appd.currentQueue.append(sharedSong)
       */
        
        self.appd.isComingFromOffline = false
        
        //Check Polls
        if let contentList = contentdata {
            self.fetchCategorySubPolls(contentData: contentList)
        }
        
        let def = UserDefaults.standard
        def.setValue("Yes", forKey: "showMini")
        def.synchronize()
       
        ProgressIndicator.shared.hide()
        
        let currentTemplate = MuviTemplate.shared.activeTemplate
        switch currentTemplate {
        case .Phoenix:
            guard let tabBarController = UIApplication.topViewController()?.tabBarController as? PhoenixTabbarViewController else{
                return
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
                    viewcontroller.didMove(toParent: self.viewController)
                }
            } else {
                if AudioAd.shared.currentAdPlayer == "PhoenixExpandedAudioPlayer" {
                    tabBarController.audioStickyPlayer.isHidden = true
                }
                else {
                    tabBarController.audioStickyPlayer.isHidden = false
                }
                
                tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                    viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                    viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                    viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                ])
                viewcontroller.didMove(toParent: self.viewController)
            }
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniOpen"), object: self, userInfo: ["data" : true])
            break
            
        case .Raiden:
            guard let tabBarController = UIApplication.topViewController()?.tabBarController as? RaidenTabbarViewController else{
                return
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
                    viewcontroller.didMove(toParent: self.viewController)
                }
            } else {
                if AudioAd.shared.currentAdPlayer == "PhoenixExpandedAudioPlayer" {
                    tabBarController.audioStickyPlayer.isHidden = true
                }
                else {
                    tabBarController.audioStickyPlayer.isHidden = false
                }
                
                tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                    viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                    viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                    viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                ])
                viewcontroller.didMove(toParent: self.viewController)
            }
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniOpen"), object: self, userInfo: ["data" : true])
            break
        case .Classic:
            break
        case .Revo:
            break
        }
    }
    
    func popTopVC(completion: @escaping () -> Void) {
        if UIApplication.topViewController()?.nibName == "PhoenixExpandedAudioPlayer" ||
            UIApplication.topViewController()?.nibName == "PhoenixAudioMiniViewController" {
            print("$$ pop")
            UIApplication.topViewController()?.navigationController?.popViewController(animated: true, completion: {
                if UIApplication.topViewController()?.restorationIdentifier == "PhoenixAudioViewAllViewController" ||
                    UIApplication.topViewController()?.restorationIdentifier == "PhoenixEpisodeViewAllViewController" {
                    
                    if let navigationController = UIApplication.topViewController()?.navigationController {
                        let viewControllers = navigationController.viewControllers
                        let popCount = 3
                        if viewControllers.count >= popCount-1 {
                            print("$$ pop popCount", popCount)
                            for _ in 0..<popCount {
                                self.appd.aodDeeplink = true
                                navigationController.popViewController(animated: true)
                            }
                            
                            completion()
                            return
                        }
                    }
                }
            })
        }
        else if UIApplication.topViewController()?.restorationIdentifier == "PhoenixAudioViewAllViewController" ||
                UIApplication.topViewController()?.restorationIdentifier == "PhoenixEpisodeViewAllViewController" {
            
            if let navigationController = UIApplication.topViewController()?.navigationController {
                let viewControllers = navigationController.viewControllers
                let popCount = 3
                if viewControllers.count >= popCount-1 {
                    for _ in 0..<popCount {
                        self.appd.aodDeeplink = true
                        navigationController.popViewController(animated: true)
                    }
                    
                    completion()
                    return
                }
            }
        }
        else {
            completion()
            return
        }
        
    }
    
    func audioMiniClosed(playerStatus: Bool) {}
    
    func isAudioPlaying(status: Bool) {}
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {}
}

extension Deeplink {
    func getShortenURL(longURL: String, targetDomain: String, posterURL: String, siteURL: String, description: String, title: String, completion: @escaping (String?) -> Void) {
        let token = UserDefaults.standard.string(forKey:"jwtToken")
        let shortenURLInput = ShortenURLInputForDeepLink(targetDomain: targetDomain, longUrl: longURL, poster: posterURL, siteUrl: siteURL, description: description, title: title)
        ApiGateway.shared.getShortenURLForDeeplink(targetDomain: targetDomain, longUrl: longURL, poster: posterURL, siteUrl: siteURL, description: description, title: title) { shortUrl, error in
            DispatchQueue.main.async {
                if let shortUrl = shortUrl {
                    completion(shortUrl)
                } else if let error = error {
                    completion(nil)
                }
            }
        }
    }
    
    func fetchCategorySubPolls(contentData: ContentList){
        //Polls Check
        self.pollsViewModel.newPollData.removeAll()
        print("Sub Categories::: \(String(describing: contentData.contentSubCategoryUuid))")
        print("Categories::: \(String(describing: contentData.contentCategoryUuid))")
        
        var combinedCategories: [String] = []
        if let categories = contentData.categories {
            combinedCategories = categories.compactMap { $0.categoryUuid }
            print("Categories Array::: \(combinedCategories)")
        }
        
        self.pollsViewModel.category = combinedCategories
        self.pollsViewModel.contentUuid = contentData.contentUuid ?? ""
        self.pollsViewModel.currentContentList = contentData
    }
}

/*
 if currentAodPlayer == "PhoenixExpandedAudioPlayer" {
     let playerVC = PhoenixAudioMiniViewController(nibName: "PhoenixExpandedAudioPlayer", bundle: nil)
     guard let tabBarController = UIApplication.topViewController()?.tabBarController as? PhoenixTabbarViewController else{
         return
     }
     tabBarController.audioStickyPlayer.isHidden = true
     if let selectedViewController = tabBarController.selectedViewController as? UINavigationController{
         playerVC.hidesBottomBarWhenPushed = true
         playerVC.isComingFromOffline = false
         playerVC.fromDeeplink = true
         selectedViewController.pushViewController(playerVC, animated: true)
     }
 }
 
 */

extension Deeplink{
  func validatePlayerNavigation(input: [ContentList]) {
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    guard UserDefaultsManager.shared.requireRegistration == "1" else { self.openShortsPlayerFromDeeplink(contentList: input); return }
    
    // If content is free and no login is required, play directly
    let isFreeContentWithoutLogin = (input[0].isFreeContent ?? false) && !appD.loginRequiredFreeContent
    guard !isFreeContentWithoutLogin else { self.openShortsPlayerFromDeeplink(contentList: input); return }
    
    if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
    {
      self.openShortsPlayerFromDeeplink(contentList: input)
    }else{
      self.gotoLoginPage()
    }
    
  }
  
  func gotoLoginPage(){
    let currentTemplate = MuviTemplate.shared.activeTemplate
    switch currentTemplate {
      
    case .Phoenix:
      viewController.openPhoenixLoginPage()
      break
      
    case .Raiden:
      viewController.openRaidenLoginPage()
      break
      
    default:
        break
    }
  }
  
  func openShortsPlayerFromDeeplink(contentList:[ContentList]){
    ShortsPlayerManager.shared.presentShortsPlayer(
    from: UIApplication.topViewController(),
    contentList: contentList,
    totalEpisode: 0,
    showEpisode: false
   )
  }
}
