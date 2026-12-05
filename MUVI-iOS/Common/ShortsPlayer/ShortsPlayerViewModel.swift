//
//  ShortsPlayerViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 20/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import MinisPlayer

final class ShortsPlayerViewModel {

    static let shared = ShortsPlayerViewModel()
  
    let appD = UIApplication.shared.delegate as! AppDelegate

    var favoriteViewModel = FavouritesViewModel()
    var playerContentList = [ContentList()]
    var mediaLogged = false
    var showEpisode = false
    var isUserSubscribed: Bool?
    var muvi_uniq_id:String!
    var contentParentId = ""
    var isParent = ""
    var structureUuid = ""
    var shortsContentList = ContentList()
    var currentPlayerPage = 1
    let contentPerpage = 30
    var totalContentCount = 0
    var navigationInput: ShortsInputModel?
    var isLoadingMoreData: Bool = false
    var isAuthCalling: Bool = false
  
    private(set) var loadedPages: Set<Int> = []
    private var isLoadingPages = false
    
    var selectedPageRange: Int = 0
    var selectedEpisodeIndex: Int = 0
    var selectedEpisodePage: Int = 0
    var selectedEpisodeIndexInPage: Int = 0
  
    let pageSize = 30
    var pageRanges: [String] {
        guard !(self.playerContentList.isEmpty) else { return [] }
        
        let totalPages = Int(ceil(Double(self.totalContentCount) / Double(pageSize)))
        
        return (0..<totalPages).map { pageIndex in
            let start = pageIndex * pageSize + 1
            let end = min(start + pageSize - 1, self.totalContentCount)
            return "\(start)-\(end)"
        }
    }
  
    var pagedEpisodes: [ContentList] {
        guard selectedPageRange >= 0 else { return [] }
        
        let start = selectedPageRange * pageSize
        let end = min(start + pageSize, self.playerContentList.count)
        
        guard start < end else { return [] }
        let array = self.playerContentList
        
        print("pagedpisodes set \(start) \(end) \(array.count)")
        return Array(array[start..<end])
    }
  
    var makeToast: ((String) -> ())?
    var noInternet: ((Bool) -> ())?
    var goToLoginPage: ((Bool) -> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var sendToPaymentViewController: ((String)-> ())?
    var showAlert: ((UIAlertController) -> Void)?
    var showDefaultAlert: ((String)-> ())?
    var dismissPlayer: ((Bool) -> ())?
    var openShortsPlayer: (([ContentList],Int) -> ())?

  func validatePlayerNavigation(input: ShortsInputModel,sectionUuid:String) {
    guard UserDefaultsManager.shared.requireRegistration == "1" else { self.prepareForContentList(input: input); return }
      
      // If content is free and no login is required, play directly
      let isFreeContentWithoutLogin = (input.isFreeContent ?? false) && !appD.loginRequiredFreeContent
      guard !isFreeContentWithoutLogin else { self.prepareForContentList(input: input); return }
      
      if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
      {
        self.prepareForContentList(input: input)
      }else{
        self.goToLoginPage?(true)
      }
      
  }
  
  func prepareForContentList(input:ShortsInputModel){
    self.navigationInput = input
    self.currentPlayerPage = 1
    self.totalContentCount = 0
    self.playerContentList.removeAll()
    switch input.screen {
    case .HOME:
      self.filterContents(input: input)
    case .VIEW_ALL:
      self.filterContents(input: input)
    case .WATCH_HISTORY:
        self.showEpisode = false
        self.getContentDetails(contentUuid: input.contentUuid) { contentListArr in
          guard let contentListArray = contentListArr else{
            return
          }
          self.openShortsPlayer?(contentListArray,0)
        }
//      self.showWatchHistory(ugcContentType: 2){contentList in
//        self.filterAndNavigate(input: input,playerList: contentList)
//      }
    case .MY_FAVORITE:
//      self.getContentDetails(contentUuid: input.contentUuid) { contentListArr in
//        guard let contentListArray = contentListArr else{
//          return
//        }
//        self.openShortsPlayer?(contentListArray)
//      }
      self.showEpisode = false
      self.showFavouritesContents(ugcContentType: 2){contentList in
        self.filterAndNavigate(input: input,playerList: contentList)
     }
    case .SEARCH:
      self.filterContents(input: input)
    case .CATEGORY:
      self.filterContents(input: input)
    case .BANNER:
      self.filterContents(input: input)
    default:
        break
    }
    
   
  }
  
  func filterContents(input: ShortsInputModel){
    if input.isParent == 0 && input.contentLevel == 0 {
      self.showEpisode = false
      validateSinglePartContent(input: input)
    }else if input.isParent == 1 && input.contentLevel == 0 {
      self.showEpisode = true
      validateMultiPartContent(contentUuid:input.contentUuid)
    }else{
      self.showEpisode = false
      self.getContentDetails(contentUuid: input.contentUuid) { contentListArr in
        guard let contentListArray = contentListArr else{
          return
        }
        self.openShortsPlayer?(contentListArray,0)
      }
    }
  }
  
  func validateSinglePartContent(input: ShortsInputModel){
    self.currentPlayerPage = 1
    self.totalContentCount = 0
    self.playerContentList.removeAll()
    if input.screen == .HOME || input.screen == .VIEW_ALL{
      self.featureContentDetails(sectionUuid: input.contentParentUuid,contentMetaType:1, ugcContentType: 2){contentList in
        self.filterAndNavigate(input: input,playerList: contentList)
      }
    }else if input.screen == .SEARCH{
      self.getSearchData(input,contentMetaType: 1, ugcContentType: 2){contentList in
        self.filterAndNavigate(input: input,playerList: contentList)
      }
    }else if input.screen == .CATEGORY{
      self.getCategoryWiseContentList(categoryUuid: input.contentParentUuid, contentMetaType: 1, ugcContentType: 2){contentList in
        self.filterAndNavigate(input: input,playerList: contentList)
      }
    }else if input.screen == .BANNER{
         self.getContentDetails(contentUuid: input.contentUuid) { contentListArr in
           guard let contentListArray = contentListArr else{
             return
           }
           self.openShortsPlayer?(contentListArray,0)
      }
    }
  }
  
//  func validateMultiPartContent(contentUuid: String, page: Int = 1, completion: @escaping (Bool) -> Void = {_ in }) {
//    //get multipart playable item
//    self.getChildContent(permalink: contentUuid, page: page) { output in
//          let fullList = output.childList?.childList?.childContent ?? []
//          
//          let filteredList = fullList.filter {
//              $0.videoDetails?.hlsPath != ""  && $0.videoDetails?.hlsPath != nil
//          }
//          
//          guard !filteredList.isEmpty else {
//              // Handle no playable content
//            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND))
//              return
//          }
//          self.totalContentCount = output.childList?.pageInfo?.totalCount ?? 0
//          if page != 1 {
//            self.playerContentList.append(contentsOf: filteredList)
//            var minisDict: [MinisPlayer.MiniPlayerStruct] = []
//            minisDict = filteredList.map { content in
//
//                let posterURL =
//                    content.posters?.mobileApps?.first?.fileUrl ?? ""
//
//                return MinisPlayer.MiniPlayerStruct(
//                    contentUuid: content.contentUuid ?? "",
//                    contentName: content.contentName ?? "",
//                    contentDesc: content.contentDesc ?? "",
//                    contentVideoURL: content.videoDetails?.hlsPath ?? "",
//                    contentPosterImage: posterURL,
//                    totalLikesCount: content.totalLikesCount,
//                    totalDislikesCount: content.totalDislikesCount,
//                    likeStatus: content.likeStatus,
//                    favStatus: content.isFavourite,
//                    avgRating: content.avgRating,
//                    totalEpisode: self.totalContentCount,
//                    authorized: content.authorized,
//                    endUserDetails: MinisPlayer.EndUserStruct(
//                        profileUserName: content.contentName ?? "",
//                        profileImageurl: posterURL
//                    )
//                )
//            }
//            NotificationCenter.default.post(
//                name: NSNotification.Name("ReloadContents"),
//                object: nil,
//                userInfo: ["contentArr": minisDict]
//            )
//            completion(true)
//            return
//          } else {
//            self.playerContentList = filteredList
//          }
//         
//      self.openShortsPlayer?(filteredList,self.totalContentCount)
//      }
//  }
  
  func filterAndNavigate(input: ShortsInputModel,playerList:[ContentList]) {

      let selectedContent = playerList.first(where: { $0.contentUuid == input.contentUuid })
      guard selectedContent?.videoDetails?.hlsPath != ""  && selectedContent?.videoDetails?.hlsPath != nil else {
        self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE))
        return
      }
      
      var filteredList = playerList.filter {
        (input.showChild ? ($0.contentLevel == 0 || $0.contentLevel == 1) : $0.contentLevel == 0) && $0.isParent == 0 && $0.ugcType == 2 && $0.videoDetails?.hlsPath != ""  && $0.videoDetails?.hlsPath != nil
      }
      guard !filteredList.isEmpty else {
        self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND))
          return
      }
      
        if let index = filteredList.firstIndex(where: { $0.contentUuid == input.contentUuid }) {
            let selectedItem = filteredList.remove(at: index)
          //  if input.isSigleContent { filteredList.removeAll() }
            filteredList.insert(selectedItem, at: 0)
        }
         self.openShortsPlayer?(filteredList,0)
  }
  
  func getContentDetails(contentUuid:String,completion:@escaping ([ContentList]?)->Void){
    if Reachability.isConnectedToNetwork() == true {
      
      ApiGateway.shared.getContentDetails(contentUuid) { output, error in
        if let output = output{
         
          let contentListArr = output.contentList?.contentList ?? []
          self.playerContentList.append(contentsOf: contentListArr)
          completion(contentListArr)
        }
        else{
          self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA))
        }
      }
            
    }
    else {
        completion(nil)
        return
    }
  }
  
  //1. MARK: - Get Content List
  func featureContentDetails(sectionUuid:String,contentMetaType:Int,ugcContentType:Int,completion:@escaping ([ContentList]) -> Void) {
    
     if Reachability.isConnectedToNetwork() == true {
       if totalContentCount > 0 && playerContentList.count >= totalContentCount {
           return
       }
         //============
       ApiGateway.shared.getFeatureContents(isMiniFeature: 2, featureSectionUuid: sectionUuid, userUuid: "", page: 1, perPage: contentPerpage, contentCurrentPage: self.currentPlayerPage,contentMetaType: 1, ugcContentType: ugcContentType) { (output, page, error) in
          
            if let output = output {
              let newList: [ContentList] = output.featuredContentList?.featuredContentList?[safe: 0]?.sectionContentList?.contentList ?? []
              self.totalContentCount = output.featuredContentList?.featuredContentList?[safe:0]?.sectionContentList?.pageInfo?.totalCount ?? 0
              let filterList = newList.filter({$0.videoDetails?.hlsPath != nil && $0.videoDetails?.hlsPath != ""})
              if !newList.isEmpty {
                  self.currentPlayerPage += 1
                  self.playerContentList.append(contentsOf: filterList)
              }
              completion(newList)
         } else {
             completion([])
           }
         }
     } else{
         self.noInternet?(true)
         completion([])
     }
 }
  
  //1. MARK: - Get CategoryWise List
  func getCategoryWiseContentList(categoryUuid:String,contentMetaType:Int,ugcContentType:Int,completion:@escaping ([ContentList]) -> Void) {
    
     if Reachability.isConnectedToNetwork() == true {
       if totalContentCount > 0 && playerContentList.count >= totalContentCount {
           return
       }
         //============
       ApiGateway.shared.getCategoryWiseContentList(page: self.currentPlayerPage, perPage: contentPerpage, categoryUuid: categoryUuid, pageContent: 1, perPageContent: contentPerpage,contentMetaType:contentMetaType) { (output, error) in
          
            if let output = output {
              let newList: [ContentList] = output.data?.categoryContentList?.categories?[0].categoryContentList?.contentList ?? []
              
              self.totalContentCount = output.data?.categoryContentList?.categories?[0].categoryContentList?.pageInfo?.totalCount ?? 0
              let filterList = newList.filter({$0.videoDetails?.hlsPath != nil && $0.videoDetails?.hlsPath != ""})
              if !newList.isEmpty {
                  self.currentPlayerPage += 1
                  self.playerContentList.append(contentsOf: filterList)
              }
              completion(newList)
         } else {
             completion([])
           }
         }
     } else{
         self.noInternet?(true)
         completion([])
     }
 }
  
  //MARK: - Get Child Content List
  func getChildContent(permalink: String, page: Int = 1, completion: @escaping (ChildListOutputResponse) -> Void){
      if Reachability.isConnectedToNetwork() == true {
        ApiGateway.shared.getAllChildContentList(parentUuid: permalink, page: page, perPage: self.contentPerpage) { output, response, currentPage, error in
              if let output = output {
                  completion(output)
              } else {
                  if error?.errorDescription == "Invalid Content" {
                      self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_CONTENT_IS_NOT_AVAILABLE_TO_STREAM_IN_YOUR_COUNTRY))
                  } else {
                      self.makeToast?(error?.errorDescription ?? "")
                  }
              }
          }
      } else {
          self.noInternet?(true)
      }
  }
  
  func showFavouritesContents(ugcContentType:Int,completion:@escaping ([ContentList])->Void){
      if Reachability.isConnectedToNetwork() == true {
        if totalContentCount > 0 && playerContentList.count >= totalContentCount {
            return
        }

        ApiGateway.shared.getAllFavouritesContentsList(page: self.currentPlayerPage, perPage: contentPerpage, ugcContentType: ugcContentType) { output, error in
              DispatchQueue.main.async {
                  self.showActivityIndicator?(false)
                  if let output = output {
                      if (output.data?.favouriteContentList?.pageInfo?.totalCount) ?? 0 > 0 {
                        let newList: [ContentList] = output.data?.favouriteContentList?.contentFavouriteList?.compactMap { fav -> ContentList? in
                            guard let details = fav.contentDetails else { return nil }
                            return ContentList(favourite: details)
                        } ?? []
                        
                        self.totalContentCount = output.data?.favouriteContentList?.pageInfo?.totalCount ?? 0
                        
                        if !newList.isEmpty {
                            self.currentPlayerPage += 1
                            self.playerContentList.append(contentsOf: newList)
                        }
                        completion(newList)
                      }
                      else {
                        self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND))
                        completion([])
                      }
                      
                  } else if let _ = error {
                      self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND))
                    completion([])
                  }
              }
          }
      } else {
          print("No Internet --- > ")
          self.noInternet?(true)
          completion([])
      }
  }

  func showWatchHistory(ugcContentType:Int,completion:@escaping ([ContentList])->Void){
      
      if Reachability.isConnectedToNetwork() == true {
        
        if totalContentCount > 0 && playerContentList.count >= totalContentCount {
            return
        }
        
          ApiGateway.shared.getMediaPlayedHistory(page: self.currentPlayerPage, perPage: self.contentPerpage, ugcContentType: ugcContentType) { output, error in
              DispatchQueue.main.async {
                  if let output = output {
                    
                     let newList: [ContentList] = output.mediaPlayedHistory?.contentList?.compactMap {
                        ContentList(media: $0)
                    } ?? []

                    self.totalContentCount = output.mediaPlayedHistory?.pageInfo?.totalCount ?? 0
                    if !newList.isEmpty {
                        self.currentPlayerPage += 1
                        self.playerContentList.append(contentsOf: newList)
                    }
                    completion(newList)
                  } else if let _ = error {
                      self.showDefaultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND))
                    completion([])
                  }
              }
          }
      } else {
          self.noInternet?(true)
          completion([])
      }
  }

  //MARK: - Function to Get Search Data
  func getSearchData(_ input: ShortsInputModel, contentMetaType:Int, ugcContentType:Int, completion:@escaping ([ContentList])->Void){
    if Reachability.isConnectedToNetwork() == true {
      
      if totalContentCount > 0 && playerContentList.count >= totalContentCount {
          return
      }
      
      ApiGateway.shared.getSearchData(query: input.searchQuery, page: currentPlayerPage, ugcContentType:2, contentMetaType: contentMetaType) { (output, page, error) in
         
         if let output = output {
           let newList: [ContentList] = output.contentList?.contentList ?? []
          self.totalContentCount = output.contentList?.pageInfo?.totalCount ?? 0
          if page == 1 {
              self.playerContentList.removeAll()
          }
        if page == self.currentPlayerPage {
          self.currentPlayerPage += 1
          self.playerContentList.append(contentsOf: newList)
        }
           completion(newList)
      } else {
          completion([])
        }
      }
    } else {
      self.noInternet?(true)
      completion([])
    }
  }
  
  func loadContentsForPlayer(input: ShortsInputModel, completion: @escaping ([ContentList]) -> Void) {
    switch input.screen {
    case .HOME,.VIEW_ALL:
      featureContentDetails(sectionUuid:input.contentParentUuid, contentMetaType: 1, ugcContentType: 2) { result in
              completion(result)
          }
          break
      case .SEARCH:
      getSearchData(input,contentMetaType: 1, ugcContentType: 2){ result in
              completion(result)
          }
          break
      case .MY_FAVORITE:
      showFavouritesContents(ugcContentType: 2) { result in
              completion(result)
          }
          break
      case .WATCH_HISTORY:
//      showWatchHistory(ugcContentType: 2) { result in
//              completion(result)
//          }
          break
      default:
          break
      }
  }
  
    func likeAction(contentUuid: String,likeStatus: Int) {
      if Reachability.isConnectedToNetwork() == true {
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
          let inputParameter = LikeMinisInput(content_uuid: contentUuid, like_status: likeStatus)
          ApiGateway.shared.likeMinis(input: inputParameter) { _, _ in }
        }else {
          self.goToLoginPage?(true)
      }
     } else {
      self.noInternet?(true)
       }
    }

  func favouriteAction(favKey: String,contentUuid: String){
      if Reachability.isConnectedToNetwork() == true {
          if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            ApiGateway.shared.addAndRemoveFromFavourite(isFavourite: favKey, contentUuid: contentUuid) { output, error in
                  DispatchQueue.main.async {
                    if let output = output {
                      if let isFav = output.data?.isFavourite {
                          if isFav == 1 {
                              self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ADDED_TO_FAV_TEXT))
                          } else {
                              self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.REMOVE_FROM_FAV))
                          }
                      }
                    } else if let _ = error {
                        self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_SOMETHING_WENT_WRONG))
                    }
                }
              }
          } else {
              self.goToLoginPage?(true)
          }
      } else {
          self.noInternet?(true)
      }
    }
  
  func callMediaLog(contentUuid: String, currentTime: Double, totalTime: Double){
    if currentTime < 6 {
      mediaLogged = false
    }
    if currentTime >= 6 && !mediaLogged {
      mediaLogged = true
      guard let contentData = self.playerContentList.first(where: { $0.contentUuid == contentUuid }) else {
        return
      }
      let timeStamp =  Int64(Date().timeIntervalSince1970*1000)
      ApiGateway.shared.callMediaLog(contentUuid: contentUuid, seasonUUID: "", playedLength: String(currentTime), contentType:"1", mediaType: "1", resumeTime: String(currentTime), watchStatus: "half_play", contentParentUuid: contentData.rootParentUuid ?? "", isPlaylist: 0, isDrm: 0, mediaDuration: totalTime, timeStamp: "\(timeStamp)", maturityRating: contentData.maturityRating ?? 0, customData: MediaLogCustomData())      
    }
  }
  
  func checkAuthAfterPayment(){
    if self.shortsContentList.contentUuid != nil && self.shortsContentList.contentUuid != ""{
      self.appD.loginPlay = false
      self.checkPPVSubscriptionForEndChild(contentUuid: shortsContentList.contentUuid ?? "")
    }
  }
  
  func handleEpisodeAuthorization(_ contentUuid: String, index: Int, page: Int) {
      print("miniDidPlaying handleEpisodeAuthorization call")
      ShortsPlayerManager.shared.disablePlayerInteraction()
      guard let index = self.playerContentList.firstIndex(where: {$0.contentUuid == contentUuid}) else{
        return
      }
      let contentList = self.playerContentList[index]
      self.contentParentId = contentList.contentLevel == 0 ? "" : contentList.contentParentUuid ?? ""
      self.isParent = contentList.contentLevel == 0 ? "0" : "1"
      self.structureUuid = contentList.structureUuid ?? ""
      self.muvi_uniq_id = contentUuid
      self.shortsContentList = contentList
     
      DispatchQueue.main.async { [weak self] in
          guard let self = self else { return }
//          self.selectedEpisodeIndex = index
//          self.selectedEpisodePage = page
          
          switch contentList.authorized {
          case 0:
            
            print("miniDidPlaying handleEpisodeAuthorization pause")
            self.checkPPVSubscriptionForEndChild(contentUuid: contentList.contentUuid ?? "")
              
          case 1:
            ShortsPlayerManager.shared.enablePlayerInteraction()
              print("miniDidPlaying handleEpisodeAuthorization play start\(contentList.contentUuid ?? "")")
              NotificationCenter.default.post(
                  name: NSNotification.Name("PlayContent"),
                  object: nil,
                  userInfo: ["contentUuid": contentList.contentUuid ?? ""]
              )
          default:
             self.checkPPVSubscriptionForEndChild(contentUuid: contentList.contentUuid ?? "")
          }
      }
  }
  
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

        //  self.showActivityIndicator?(true)
          
          ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN") { output, error in
              DispatchQueue.main.async {
                  self.showActivityIndicator?(false)
                  if let output = output {
                      let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                      if isAuthorized == 1 {
                        ShortsPlayerManager.shared.enablePlayerInteraction()
                        self.playerContentList = self.playerContentList.map {
                            var item = $0
                            item.authorized = 1
                            return item
                        }
                          NotificationCenter.default.post(
                              name: NSNotification.Name("PlayContent"),
                              object: nil,
                              userInfo: ["contentUuid":contentUuid])
                              return
                      } else if isAuthorized == 0 || isAuthorized == 2 {
                          let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                          self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                      }
                  } else if let _ = error {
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
      
    //  self.showActivityIndicator?(true)
      ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
          DispatchQueue.main.async {
            if let output = output {
                  self.isUserSubscribed = output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false
                  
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
                        //  self.callppvListApi()
                      }
                      else {
                          self.showActivityIndicator?(false)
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
     //  self.showActivityIndicator?(true)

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
                //   if isPPVEnabled {
                     //  self.callppvListApi()
                 //  }
                 //  else {
                       self.showActivityIndicator?(false)
                       self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_ARE_NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
                 //  }

               } else if let _ = error {
                  self.showActivityIndicator?(false)
               }
           }
       }
   }
  
  //MARK:  - Call PPV API
  func callppvListApi(){
      var countryCode = "IN"
      if UserDefaults.standard.value(forKey: "country_code") != nil {
          countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
      }

      let ppvPlanListInput : PpvPlanListInput!
      
      if self.isParent == "0" || self.isParent == "" {
          ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
      } else{
          ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.contentParentId, contentType: 2, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
      }
              
      self.showActivityIndicator?(true)
      
      ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
          DispatchQueue.main.async {
              if let output = output {
                  self.showActivityIndicator?(false)
                  self.appD.unsubscribedPPVPlans.removeAll()
                  self.appD.subscribedPPVPlans.removeAll()
                  let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                  
                  if self.isParent == "0" || self.isParent == "" {
                      for ppvPlan in ppvPlanList{
                          let unsubscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 0}
                          let subscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 1}
                          var subscribedPlanArr = [PPVPlanListModel]()
                          var unSubscribedPlanArr = [PPVPlanListModel]()
                          
                          if unsubscribePpvPlans!.count > 0{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_unsub"
                              
                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }
                          
                          if subscribePpvPlans!.count > 0{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                              
                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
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
              
                  if self.isParent == "1"{
                      let levelDict = self.callContentSettingsAPI()
                      
                      for ppvPlan in ppvPlanList{
                          let parentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 0}
                          let parentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 1}
                          let childUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 0}
                          let childSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 1}
                         
                          var subscribedPlanArr = [PPVPlanListModel]()
                          var unSubscribedPlanArr = [PPVPlanListModel]()
                          
                          if parentUnsubPpvPlans!.count > 0 && levelDict[0] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_unsub"
                              
                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }
                          
                          if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                              
                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                              subscribedPlanArr.append(subPpvPlan)
                          }
                          
                          if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_unsub"
                            
                              let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                              SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_episode_unsub" : "")
                              unSubscribedPlanArr.append(unSubPpvPlan)
                          }
                          
                          if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                              let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_episode_sub"
                             
                              let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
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
                                      
                  self.sendTopaymentPage(title:LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
      
              } else if let _ = error {
                  self.showActivityIndicator?(false)
              }
          }
      }
  }
  
  //MARK: - Call Content Setting API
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
  
  func sendTopaymentPage(title:String, desc:String){
   
      let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
      let purchaseButtonTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE)
      let btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
      
      let alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
      if targetName != "Starrrt App" && targetName != "EKEflicks" && targetName != Target.Vicaflix{
          alertController.addAction(UIAlertAction(title: purchaseButtonTitle, style: .default, handler: { (alert: UIAlertAction!) in
              self.isAuthCalling = false
              if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                  self.sendToPaymentViewController?("guestUser")
              }
              self.appD.selectedContentUUID = self.muvi_uniq_id
              self.appD.muvi_id = self.muvi_uniq_id
              self.appD.stream_unique_id = ""
              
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

           self.dismissPlayer?(true)
        
      }
      ShortsPlayerManager.shared.enablePlayerInteraction()
      alertController.addAction(cancelAction)
      self.showAlert?(alertController)
      
  }
  
  func navigateToPaymentVC() {
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
      let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
   
      paymentVc.hidesBottomBarWhenPushed = true
      UIApplication.topViewController()?.navigationController?.pushViewController(paymentVc, animated: true)
  }
}

extension ShortsPlayerViewModel{
  private func fetchPage(
      contentUuid: String,
      page: Int,
      completion: @escaping (Bool, [ContentList]) -> Void
  ) {

      getChildContent(
          permalink: contentUuid,
          page: page
      ) { [weak self] output in

          guard let self else {
              completion(false, [])
              return
          }

          let fullList =
              output.childList?
                  .childList?
                  .childContent ?? []

          let filteredList = fullList.filter {
              $0.videoDetails?.hlsPath?.isEmpty == false
          }

          if page == 1 {
              self.totalContentCount =
                  output.childList?.pageInfo?.totalCount ?? 0
          }

          guard !filteredList.isEmpty else {
              completion(false, [])
              return
          }

          completion(true, filteredList)
      }
  }
  
  private func appendPage(
      _ episodes: [ContentList],
      page: Int
  ) {

      guard !loadedPages.contains(page) else {
          print("⚠️ Page \(page) already loaded")
          return
      }

      playerContentList.append(contentsOf: episodes)

      loadedPages.insert(page)

      if page != 1 {

            let minis = self.makeMinis(
                from: episodes
            )

            NotificationCenter.default.post(
                name: NSNotification.Name("ReloadContents"),
                object: nil,
                userInfo: [
                    "contentArr": minis
                ]
            )
        }
      print(
          "✅ Page \(page) loaded. Total local episodes:",
          playerContentList.count
      )
  }
  
  func loadPage(
      contentUuid: String,
      page: Int,
      completion: @escaping (Bool) -> Void
  ) {

      guard page > 0 else {
          completion(false)
          return
      }

      let totalPages = Int(
          ceil(
              Double(totalContentCount) /
              Double(pageSize)
          )
      )

      if totalContentCount > 0 {
          guard page <= totalPages else {
              completion(false)
              return
          }
      }

      // Already loaded
      if loadedPages.contains(page) {
          print("📦 Page \(page) already available locally")
          completion(true)
          return
      }

      fetchPage(
          contentUuid: contentUuid,
          page: page
      ) { [weak self] success, episodes in

          guard let self else {
              completion(false)
              return
          }

          guard success else {
              completion(false)
              return
          }

          self.appendPage(
              episodes,
              page: page
          )

          completion(true)
      }
  }
  
  func selectPage(
      contentUuid: String,
      page: Int,
      completion: @escaping (Bool) -> Void
  ) {

      let targetPage = page

      print("📄 User selected page:", targetPage)

      // Find missing pages from 1 up to target page.
      let missingPages = (1...targetPage).filter {
          !loadedPages.contains($0)
      }

      guard !missingPages.isEmpty else {
          print("✅ All required pages already loaded")
          completion(true)
          return
      }

      loadPagesSequentially(
          contentUuid: contentUuid,
          pages: missingPages,
          completion: completion
      )
  }
  
  private func loadPagesSequentially(
      contentUuid: String,
      pages: [Int],
      index: Int = 0,
      completion: @escaping (Bool) -> Void
  ) {

      guard index < pages.count else {
          completion(true)
          return
      }

      let page = pages[index]

      print("📥 Loading page \(page)")

      fetchPage(
          contentUuid: contentUuid,
          page: page
      ) { [weak self] success, episodes in

          guard let self else {
              completion(false)
              return
          }

          guard success else {
              completion(false)
              return
          }

          self.appendPage(
              episodes,
              page: page
          )

          self.loadPagesSequentially(
              contentUuid: contentUuid,
              pages: pages,
              index: index + 1,
              completion: completion
          )
      }
  }
  
  func validateMultiPartContent(
      contentUuid: String,
      page: Int = 1,
      completion: @escaping (Bool) -> Void = { _ in }
  ) {

      let isFirstPage = page == 1

      // First page is special because it starts a new player session.
      if isFirstPage {

          playerContentList.removeAll()
          loadedPages.removeAll()
          totalContentCount = 0

          fetchPage(
              contentUuid: contentUuid,
              page: 1
          ) { [weak self] success, episodes in

              guard let self else {
                  completion(false)
                  return
              }

              guard success else {
                  completion(false)
                  return
              }

              self.appendPage(
                  episodes,
                  page: 1
              )

               self.openShortsPlayer?(
                   episodes,
                   self.totalContentCount
               )

              completion(true)
          }

          return
      }

      // Page 2, 3, 4...
      selectPage(
          contentUuid: contentUuid,
          page: page
      ) { [weak self] success in

          guard success else {
              completion(false)
              return
          }

          completion(true)
      }
  }
  
  private func makeMinis(
      from contentList: [ContentList]
  ) -> [MinisPlayer.MiniPlayerStruct] {

      return contentList.map { content in

          let posterURL =
              content.posters?.mobileApps?.first?.fileUrl ?? ""

          return MinisPlayer.MiniPlayerStruct(
              contentUuid: content.contentUuid ?? "",
              contentName: content.contentName ?? "",
              contentDesc: content.contentDesc ?? "",
              contentVideoURL: content.videoDetails?.hlsPath ?? "",
              contentPosterImage: posterURL,
              totalLikesCount: content.totalLikesCount,
              totalDislikesCount: content.totalDislikesCount,
              likeStatus: content.likeStatus,
              favStatus: content.isFavourite,
              avgRating: content.avgRating,
              totalEpisode: totalContentCount,
              authorized: content.authorized,
              endUserDetails: MinisPlayer.EndUserStruct(
                  profileUserName: content.contentName ?? "",
                  profileImageurl: posterURL
              )
          )
      }
  }
}
