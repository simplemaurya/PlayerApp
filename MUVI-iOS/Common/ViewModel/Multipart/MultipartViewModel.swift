//
//  MultipartViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 29/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK

class MultipartViewModel {
    //VARIABLES
    var video_type:String = ""
    var movieUrl:String!
    var actualUrl:URL!
    var is_offline:Int!
    //Shimmer view
//    var shimmer: VodMultiPartShimmer!
    var relatedcontent_array_Vod =  [RelatedContentList]()
    var relatedcontent_total_count =  0
    private(set) var relatedContentSourceUuid = ""
    private var relatedContentRequestID = UUID()
    let contentPerPage = (UIDevice.current.userInterfaceIdiom == .pad) ? 10 : 5
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var isCacheDataShowing = false
    var isAuthorized = 0
    var isUserSubscribed = false
    var contentUuid = ""
    var objectC = Controller()
    var story: String?
    var videoDurations:String?
    var content_types_id:String?
    let appD = UIApplication.shared.delegate as! AppDelegate
    //var dataAarray: [ContentList] = [ContentList]()
    var ParentContentList: ParentContentList?
    var episodeContentList : ParentContentList?
    var childForDownload : ContentList?
    var resumeData : ResumeStatusOutput?
    var selectedContentIndex : Int = -1
    var muvi_uniq_id:String = ""
    var movie_stream_id: String = ""
    var aodContentIndex = 0
    var aodDownloadStatus = false
    var aodRootParentUUID = ""
    var seasonName = ""
    var seasonPoster = ""
    var seasonNumber = ""
    var active_track_index:String = "0"
    var posterUrl:String = ""
    var parentPosterUrls = ""
    var parentName = ""
    var downloadButton: MuviDownloadButton!
    var parentUniqueId = ""
    var season_id = "0"
    var poster = ""
    var ParentContentListForDownload: ParentContentList?
    var isInternetAvailable: Bool = false
    var video_card_enabled = 0
    var name = ""
    var endLevelChildName:String = ""
    var endLevelChildPoster:String = ""
    var endLevelChildBanner:String = ""
    var parentUuid = ""
    var selectedSeasonUUID = ""
    var castDetails: [CastDetails] = [CastDetails]()
    var videoData:MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    var isDownloadClicked = false
    var PPVData: PPVCheckModel?
    var allowedLevel = 0
    var isRootParent:Bool = false
    var currentConnectivityType : ConnectivityType?
    
    var allTypesAudioChildList = [ContentList]()
    var allTypesDocumentChildList = [ContentList]()
    var offsetNumber = 1;
    var limitNo = 20
    var playListArray : [ContentList] = [ContentList]()
    var playListDetails : [AdminPlayListContentList] = [AdminPlayListContentList]()
    var isPlayList : Int?
    var playlistUuid: String = ""

    var currentMediaDetails:ContentList?
    var contentType = 0
    var audioContentDetails = [ContentList]()
    var audioIndex = 0
    var contentDetails: [ContentList] = [ContentList]()
    var addOnArray : [AddOnList] = [AddOnList]()
    var rootParentUuid = ""
    var contentParentUuid = ""
    var selectedContentUuid = ""
    var contentName = ""
    var structureUuid = ""
    var Isparent = ""
    var noInternetView : NoInternetConnectionView!
    var showPaymentPageAlert = true
    var contentLevel = Int()
    var afterloginDownloadButtonClicked = false
    //Audio Cast Details
    var audioCastName : String = ""
    var callFromVc : Int = 0 //0 For Multipart Audio VC 1 for ViewAll Vc
    
    //Call Backs For the Multipart VC
    var hideTableView: ((Bool)-> ())?
    var showInvalidContentAlert: ((Bool)-> ())?
    var showNoDataAlert: ((Bool, String)-> ())?
//    var reloadTableViewRows: ((Int, Int)-> ())?
//    var reloadTableViewSection: ((Int)-> ())?
    var setChildContentResponse: ((ParentContentList)-> ())?
    var setAllChildContentResponse: (([ContentList])-> ())?
    var setEpisodeContentResponse : ((ParentContentList,Int,Int,Bool,Bool)-> ())?
    var setRelatedContentArray: (([RelatedContentList])-> ())?
    var showToastMessage: ((String)-> ())?
    var showNoInternetView: ((Bool)-> ())?
    var hideNoInternetView: ((Bool)-> ())?
    var gotoYoutubePlayer: ((Bool) -> ())?
    var gotoHtmlPlayer: ((Bool) -> ())?
    var gotoPlayerViewController: ((Bool,MuviPlayerModel,Int) -> ())?
    var playerViewControllerForVideo: ((MuviPlayerModel)-> ())?
    var showAlertUtility: ((String)-> ())?
    var showAlert: ((UIAlertController)-> ())?
    var noInternet: ((Bool)-> ())?
//    var userInteractionTable: ((Bool)-> ())?
    var goToLoginPage: ((Bool)-> ())?
    var sendToPaymentViewController: ((String, Bool)-> ())?
    var showPaymentAlertAction: ((UIAlertController)-> ())?
    var showHideShimmerEffect: ((Bool)-> ())?
    var updateDownloadButton: ((Int)-> ())?
    var updateDownloadBtn: ((Bool)-> ())?
    var updatePlayerControls: ((MediaQueueModel?, MediaQueueModel?)-> ())?
    var setupFavouriteContent: ((Bool)-> ())?
    //Audio
    var showAudioMiniView: ((Bool, ContentList?, AudioPlayerModel?, AudioAdInfo?)-> ())?
    var showAudioMiniViewForViewAll : ((Bool, ContentList?, AudioPlayerModel?, AudioAdInfo?)-> ())?
    var reloadTableView: ((Bool)-> ())?
    var reloadDownloadUI: ((Bool)-> ())?
    var goToVideoResolutionController: ((MuviPlayerModel,Bool)-> ())?
    var showToast: ((String) -> ())?
    var showProgressIndicator : ((Bool)-> ())?
    var hideAudioStickyPlayerView: ((Bool)-> ())?
    var setPlayListParentContent : (([ContentList])-> ())?
    var setPlayListDetails: (([AdminPlayListContentList])-> ())?
    var chromecastResponse: ((Bool) -> ())?
    var relatedContentData = ContentList()
    var reloadSelectedCell: ((String) -> ())?
    var stopVideoPlayer: ((Bool, Bool) -> ())?
    var hideAirPlayPlayer: ((Bool) -> ())?
    var pauseVideoPlayer: ((Bool, Bool) -> ())?
    var isPurchased: ((Bool) -> ())?
    var finishInfinteScroll : ((Bool) -> ())?
    var streamRestriction: (()-> ())?
    
    var isAutoPlay = false
    var isResumeShowing = false
    
    var maturityRating = 0
    var addOnTapped = false
    var playAddOnContent: (([AddOnList]) -> ())?
    var setAddOnContentData: ((Bool) -> ())?
    
    var AodParentUuid: String = ""
    var allQueueAudioContents: [ContentList] = [ContentList]()
    var fromParentAudioContent: Bool = false
    var setResumeDetails: ((Bool) -> ())?
    var watchHistoryChildDetailsLoaded: ((ContentList) -> Void)?
    
    //For Selected Child
    var selectedChildData: ContentList = ContentList()
    
    var previewDocument : ((Bool)-> ())?
    var bulkdownload = BulkDownload()
    var isDownloading = false
    var pendingDownloadRequest = false
    // Keep track of total fetched items
    var allFetchedChildContents: [ContentList] = []
    var setAllChildResponse : ((String, [ContentList],Int,Int,Bool,Bool,Int)-> ())?
    var aodChildParentName: String = ""
    let downloadQueue = DispatchQueue(label: "com.gianttest.downloadQueue")
    
    var currentDownloadContent = ContentDetailsEntityModel()
    var downloadButtons: [String: MuviDownloadButton] = [:]
    var updateDownloadUI : ((String, Bool) -> ())?
    var showPaymentAlert : ((String, Bool) -> ())?
    
    //MARK: - Get Child Content List
  func getChildContent(permalink: String, isFromDocViewAll: Bool = false, perPage: Int = 50){
      if Reachability.isConnectedToNetwork() == true {
        // Getting data from cache
        self.showHideShimmerEffect?(true)
        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + (permalink)) {
            if let chldListResponse = CacheController.shared.getAllChildContentListCacheData(parentUuid: permalink) {
                self.isCacheDataShowing = true
                self.reloadingChildDetails(allChildOutput: chldListResponse, isFromDocViewAll:isFromDocViewAll, isFromCache: true)
            }
        }
        if isFromDocViewAll {
            ProgressIndicator.shared.show()
        }
          //API Call for Parent Content
        ApiGateway.shared.getAllChildContentList(parentUuid: permalink, page: 1, perPage: perPage) { output, response, currentPage, error in
              if let output = output {
                  self.isCacheDataShowing = false
                  let seasons = output.childList?.childList?.childContent ?? []
                  if let matchingSeason = seasons.first(where: {
                      (!self.contentParentUuid.isEmpty && $0.contentUuid == self.contentParentUuid) ||
                      (!self.selectedSeasonUUID.isEmpty && $0.contentUuid == self.selectedSeasonUUID)
                  }) {
                      self.parentUuid = matchingSeason.contentUuid ?? ""
                      self.selectedSeasonUUID = matchingSeason.contentUuid ?? ""
                  } else {
                      self.parentUuid = !self.isRootParent || seasons.count == 0 ? self.parentUuid : seasons[0].contentUuid ?? ""
                  }
                  self.isRootParent = false
                  self.reloadingChildDetails(allChildOutput: output,isFromDocViewAll:isFromDocViewAll,perPage: perPage, isFromCache: false)
                  if output.childList?.pageInfo?.totalCount == 0 {
                      self.showNoDataAlert?(true, error?.errorDescription ?? "")
                  }
              } else {
                  if error?.errorDescription == "Invalid Content" {
                      self.hideTableView?(true)
                      self.showInvalidContentAlert?(true)
                  } else {
                      self.showNoDataAlert?(true, error?.errorDescription ?? "")
                    //self.showHideShimmerEffect?(false)
                  }
              }
          }
      } else {
        self.showHideShimmerEffect?(false)
        self.noInternet?(true)
      }
    }
    
    //MARK: - Function for Reloading the Child Table Content
  func reloadingChildDetails(allChildOutput: ChildListOutputResponse, isFromDocViewAll: Bool = false, perPage: Int = 50, isFromCache : Bool, isParent: Bool = false){
        if isParent {
            self.ParentContentList = allChildOutput.childList?.childList ?? self.ParentContentList
            return
        }
        
        self.ParentContentList = allChildOutput.childList?.childList ?? self.ParentContentList
        if let data = allChildOutput.childList?.childList {
            self.castDetails = data.castDetails ?? [CastDetails]()
            self.setChildContentResponse?(data)

            // A 2-level structure returns its playable children in this response.
            // Treating those children as seasons triggers another child request and
            // can leave the Episodes section empty for the actual parent content.
            if self.allowedLevel == 2 {
                self.parentUuid = data.contentUuid ?? self.parentUuid
                self.reloadingEpisodeData(
                    allChildOutput: allChildOutput,
                    page: 1,
                    isFromCache: isFromCache
                )
                return
            }

            // Commenting the code as arising new issue ER 104898
//            if let seasonArray = data.childContent, let firstSeasonUuid = seasonArray[0].contentUuid {
//                if self.allowedLabel == 3 {// 3 level vod content
//                    self.parentUuid = firstSeasonUuid
//                    self.getLavel1Data(parentUuid: self.parentUuid)
//                    return
//                }
//            }
        }
        let seasons = allChildOutput.childList?.childList?.childContent ?? []
        if let matchingSeason = seasons.first(where: {
            (!self.contentParentUuid.isEmpty && $0.contentUuid == self.contentParentUuid) ||
            (!self.selectedSeasonUUID.isEmpty && $0.contentUuid == self.selectedSeasonUUID)
        }) {
            self.parentUuid = matchingSeason.contentUuid ?? ""
            self.selectedSeasonUUID = matchingSeason.contentUuid ?? ""
        } else if self.parentUuid.isEmpty || self.isRootParent {
            self.parentUuid = seasons.first?.contentUuid ?? ""
        }
        self.maturityRating = allChildOutput.childList?.childList?.maturityRating ?? 0
        self.parentUuid = ((self.parentUuid != "") ? self.parentUuid : allChildOutput.childList?.childList?.childContent?[0].contentUuid) ?? ""
    self.getLavel1Data(parentUuid: self.parentUuid, isFromViewAll: isFromDocViewAll, perPage: perPage, isFromCache: isFromCache, fromDocViewAll: isFromDocViewAll)
    }
    
    //MARK: - Get Episode Details for Child Content
    func getLavel1Data(parentUuid: String, isFromViewAll : Bool = false, page : Int = 1, perPage : Int = 50, isFromCache : Bool = false, fromAudioViewAll : Bool = false, fromDocViewAll : Bool = false, fromBulkDownload: Bool = false){
      if Reachability.isConnectedToNetwork() == true {
        // Getting data from cache
        self.showHideShimmerEffect?(true)
          if page == 1{
              if !fromBulkDownload {
                  self.showHideShimmerEffect?(true)
                  
                  if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + parentUuid) {
                      self.showHideShimmerEffect?(false)
                  }
                  if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + (parentUuid)) {
                      if let chldListResponse = CacheController.shared.getAllChildContentListCacheData(parentUuid: parentUuid) {
                          self.isCacheDataShowing = true
                          if !isFromViewAll{
                              self.reloadingEpisodeData(allChildOutput: chldListResponse,page: page,isFromCache: true, fromBulkDownload: fromBulkDownload)
                          }
                      }
                  }
              }
          }
        //API Call For Episode
          if !isFromCache{
              if fromAudioViewAll {
                  ProgressIndicator.shared.show()
              }
              ApiGateway.shared.getAllChildContentList(parentUuid: parentUuid, page: page ,perPage: perPage) { output, response, currentPage, error in
                  ProgressIndicator.shared.hide()
                  if let output = output {
                      self.isCacheDataShowing = false
                      self.finishInfinteScroll?(true)
                      self.showHideShimmerEffect?(false)
                      self.reloadingEpisodeData(allChildOutput: output,page: page,isFromCache: false, fromBulkDownload: fromBulkDownload)
                  } else {
                      if error?.errorDescription == "Invalid Content" {
                          self.hideTableView?(true)
                          self.showInvalidContentAlert?(true)
                      }
                      self.showHideShimmerEffect?(false)
                      self.finishInfinteScroll?(true)
                  }
              }
          }
      } else {
        self.showHideShimmerEffect?(false)
        self.noInternet?(true)
      }
    }
    
    
//    MARK: - Get Episode Details for Child Content
    func getLavel2Data(contentUUid: String){
      if Reachability.isConnectedToNetwork() == true {
        self.showHideShimmerEffect?(true)
        //API Call For Episode
        ApiGateway.shared.getAllChildContentList(parentUuid: contentUUid, page: 1) { output, response, currentPage, error in
            self.showHideShimmerEffect?(false)
            if let output = output {
                self.reloadingChildDetailsForLavel2(allChildOutput: output)
            } else {
                if error?.errorDescription == "Invalid Content" {
                    self.hideTableView?(true)
                    self.showInvalidContentAlert?(true)
                }
            }
        }
      } else {
        self.showHideShimmerEffect?(false)
        self.noInternet?(true)
      }
    }
    
    //MARK: - Function for Reloading the Child Table Content
    func reloadingChildDetailsForLavel2(allChildOutput: ChildListOutputResponse){
        self.ParentContentList = allChildOutput.childList?.childList ?? self.ParentContentList
        if let data = allChildOutput.childList?.childList {
            self.castDetails = data.castDetails ?? [CastDetails]()
            self.reloadTableView?(true)
        }
        self.parentUuid = ((parentUuid != "") ? parentUuid : allChildOutput.childList?.childList?.childContent?[0].contentUuid) ?? ""
        self.showHideShimmerEffect?(false)
    }
    
    //MARK: - Reloading Episode Data
    func reloadingEpisodeData(allChildOutput: ChildListOutputResponse,page : Int, isFromCache : Bool, fromBulkDownload: Bool = false){
        if page == 1{
            self.episodeContentList = nil
            self.episodeContentList = allChildOutput.childList?.childList ?? self.episodeContentList
        }else{
            if let episodes = allChildOutput.childList?.childList?.childContent
            {
                for episode in episodes{
                    self.episodeContentList?.childContent?.append(episode)
                }
            }
        }
      self.maturityRating = allChildOutput.childList?.childList?.maturityRating ?? 0
      if let data = allChildOutput.childList?.childList,data.childContent?.count ?? 0 > 0 {
            if let imageUrl = data.childContent?[0].posters?.mobileApps?[0].fileUrl, imageUrl != "" {
                CellSize.shared.cellSizeEpisodeVideo = MuviTemplate.shared.activeTemplate == .Raiden
                ? CellSize.shared.getLandscapeCellSize()
                : CellSize.shared.getPortrateCellSize()
                //CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:imageUrl)
            }
            self.setEpisodeContentResponse?(data,allChildOutput.childList?.pageInfo?.totalCount ?? 0,page,isFromCache,fromBulkDownload)
        }
      //  self.reloadTableView?(true)
        self.showHideShimmerEffect?(false)
    }
    
    //MARK: - RELATED CONTENT FOR MULTIPART
    func getRelatedContent(contentUuid: String){
        let requestID = UUID()
        relatedContentRequestID = requestID
        relatedContentSourceUuid = contentUuid

        // Remove recommendations belonging to the previously selected child.
        updateRelatedContent([], totalCount: 0, requestID: requestID)

        guard Reachability.isConnectedToNetwork() else {
            self.showHideShimmerEffect?(false)
            self.noInternet?(true)
            return
        }

        let parentContentUuid = rootParentUuid.isEmpty
            ? (selectedChildData.rootParentUuid ?? "")
            : rootParentUuid
        requestRelatedContent(contentUuid: contentUuid,
                              parentContentUuid: parentContentUuid,
                              canFallbackToParent: !parentContentUuid.isEmpty && parentContentUuid != contentUuid,
                              requestID: requestID)
    }

    private func requestRelatedContent(contentUuid: String,
                                       parentContentUuid: String,
                                       canFallbackToParent: Bool,
                                       requestID: UUID) {
        guard relatedContentRequestID == requestID else { return }

        if let cachedResponse = CacheController.shared.getRelatedContentListCacheData(contentUuid) {
            let cachedList = validRelatedContent(
                cachedResponse.relatedContentList?.relatedContentList ?? []
            )
            if hasRelatedContent(cachedList) {
                self.isCacheDataShowing = true
                self.relatedContentSourceUuid = contentUuid
                updateRelatedContent(Array(cachedList.prefix(contentPerPage)),
                                     totalCount: max(cachedResponse.relatedContentList?.pageInfo?.totalCount ?? 0,
                                                     cachedList.count),
                                     requestID: requestID)
            }
        }

        // Request one extra item so we can detect that View All is needed even
        // when the API does not return a reliable total count.
        ApiGateway.shared.getRelatedContentList(contentUuid, page: 1, perPage: self.contentPerPage + 1) { (output, _, error) in
            guard self.relatedContentRequestID == requestID else { return }

            if let output = output {
                let relatedContentList = self.validRelatedContent(
                    output.relatedContentList?.relatedContentList ?? []
                )
                let totalCount = max(output.relatedContentList?.pageInfo?.totalCount ?? 0,
                                     relatedContentList.count)

                if !self.hasRelatedContent(relatedContentList), canFallbackToParent {
                    self.updateRelatedContent([], totalCount: 0, requestID: requestID)
                    self.requestRelatedContent(contentUuid: parentContentUuid,
                                               parentContentUuid: parentContentUuid,
                                               canFallbackToParent: false,
                                               requestID: requestID)
                    return
                }

                self.isCacheDataShowing = false
                self.relatedContentSourceUuid = contentUuid
                self.updateRelatedContent(Array(relatedContentList.prefix(self.contentPerPage)),
                                          totalCount: totalCount,
                                          requestID: requestID)
            } else if error?.errorDescription == "Invalid Content" {
                self.showInvalidContentAlert?(true)
            } else if error?.errorDescription == "The content you’re looking for is no longer available." {
                self.updateRelatedContent([], totalCount: 0, requestID: requestID)
                self.requestRelatedContent(contentUuid: parentContentUuid,
                                           parentContentUuid: parentContentUuid,
                                           canFallbackToParent: false,
                                           requestID: requestID)
            }
        }
    }

    private func hasRelatedContent(_ relatedContentList: [RelatedContentList]) -> Bool {
        return relatedContentList.contains { !$0.contentList.isEmpty }
    }

    private func validRelatedContent(_ relatedContentList: [RelatedContentList]) -> [RelatedContentList] {
        return relatedContentList.filter { !$0.contentList.isEmpty }
    }

    private func updateRelatedContent(_ relatedContentList: [RelatedContentList],
                                      totalCount: Int,
                                      requestID: UUID) {
        guard relatedContentRequestID == requestID else { return }
        self.relatedcontent_total_count = totalCount
        self.appD.relatedContentCount = totalCount
        self.reloadingrelatedContentData(relatedContentList: relatedContentList, requestID: requestID)
    }

    func getAddonDetails(contentUuid:String){
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getAddOnDetails(contentUuid) { (output, error) in
                if let output = output{
                    self.addOnArray = output.addons?.addons?.filter{$0.mediaType != 0} ?? [AddOnList]()
                    self.appD.addOnArray = self.addOnArray
                  //  self.setAddOnData?(output)
                    self.setAddOnContentData?(true)
                }
                else {
                    if error?.errorDescription == "Invalid Content" {
                        self.showInvalidContentAlert?(true)
                    } else {
                        self.showNoDataAlert?(true,error?.errorDescription ?? "")
                    }
                }
            }
        }else{
            self.showHideShimmerEffect?(false)
            self.noInternet?(true)
        }
    }
    
  //MARK: - Get PlayList Data
    func getPlayListData(contentUuid: String, isAdminPalylist: Bool = true, isResumeCalled: Bool = false, postCompleted : @escaping (_ succeeded: Bool) -> ()){
        if Reachability.isConnectedToNetwork() == true {
            self.showHideShimmerEffect?(true)
            ApiGateway.shared.getPlayListContentsList(playListUuid: contentUuid, page: self.offsetNumber, perPage: self.limitNo, accountType: isAdminPalylist ? 1 : 2) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if let output = output.data?.contentList?.contentList?[0].playlistContentList {
                            self.playListArray = output
                            self.setPlayListParentContent?(output)
                        }
                        if let contentListData = output.data?.contentList?.contentList {
                            self.playListDetails = contentListData
                            self.setPlayListDetails?(self.playListDetails)
                            self.playlistUuid = self.playListDetails[0].contentUuid ?? ""
                        }
                        if self.playListArray.count > 0 {
                            if let _ = self.playListArray[0].posters?.mobileApps?[0].fileUrl {
                                CellSize.shared.cellSizeEpisodeVideo = MuviTemplate.shared.activeTemplate == .Raiden
                                ? CellSize.shared.getLandscapeCellSize()
                                : CellSize.shared.getPortrateCellSize()
                            }
                        }
                        if !isResumeCalled {
                            if isAdminPalylist{
                                self.getPlayerResumeStatus("", contentUuid, 0, 1) { success, message in
                                    if success {
                                        let haseResume = (self.resumeData?.isResume == 1)
                                        self.setResumeDetails?(haseResume)
                                    }
                                }
                            } else {
                                if self.playListArray.count > 0 {
                                    self.getResumeStatus("", contentUuid, 0, 1,true)
                                }
                            }
                        }
                        self.showHideShimmerEffect?(false)
                        self.reloadTableView?(true)
                        postCompleted(true)
                    } else if let error = error {
                        self.showHideShimmerEffect?(false)
                        self.showNoDataAlert?(false, error.errorDescription)
                        postCompleted(false)
                    }
                }
            }
        }else {
            self.showHideShimmerEffect?(false)
            self.noInternet?(true)
        }
    }

    //MARK: - RELOAD RELATED CONTENT
    func reloadingrelatedContentData(relatedContentList: [RelatedContentList], requestID: UUID? = nil){
        DispatchQueue.main.async {
            if let requestID = requestID, self.relatedContentRequestID != requestID {
                return
            }
            if relatedContentList.count > 0 {
              if MuviTemplate.shared.activeTemplate == .Raiden {
                CellSize.shared.cellSizeRelatedContent = CellSize.shared.getLandscapeCellSize()
              } else {
                  CellSize.shared.cellSizeRelatedContent = CellSize.shared.getPortrateCellSize()
              }
            }
            self.relatedcontent_array_Vod = relatedContentList
            self.appD.relatedContent = self.relatedcontent_array_Vod
            self.reloadTableView?(true)
        }
    }
    
    func getMediaQueue(stream_uniq_id: String,
                       completion: @escaping(_ succeeded: Bool, _ msg: String,
                                             _ prevMedia: MediaQueueModel?, _ nextMedia: MediaQueueModel?) -> ()){
        
        ApiGateway.shared.getMediaQueue(stream_uniq_id) { (success, message, output, error) in
            
            guard let outputData = output?.data, let mediaQueue = outputData.getMediaQueue else {
                return
            }
            var prevMedia = mediaQueue.previousContent
            var nextMedia = mediaQueue.nextContent
            
            var prevMediaQueue = MediaQueueModel(content_title: prevMedia?.contentName ?? "", content_uniq_id: prevMedia?.contentUuid ?? "")
            var nextMediaQueue = MediaQueueModel(content_title: nextMedia?.contentName ?? "", content_uniq_id: nextMedia?.contentUuid ?? "")

            completion(true, output?.message ?? "",
                       (prevMediaQueue.content_uniq_id == "" ? nil : prevMediaQueue),
                       (nextMediaQueue.content_uniq_id == "" ? nil : nextMediaQueue))
        }

//        self.objectC.getmediaqueueWebService(["authToken": self.appD.authToken,"stream_uniq_id": stream_uniq_id, "lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getmediaqueue") { (succeeded: Bool, msg: String, prevMedia: MediaQueueModel, nextMedia: MediaQueueModel)  -> () in
//
//            DispatchQueue.main.async(execute: { () -> Void in
                
//                if(!succeeded){
////                    self.playerView.controls?.rewindButton?.isEnabled = false
////                    self.playerView.controls?.forwardButton?.isEnabled = false
//                }else{
//
//                    if prevMedia.stream_uniq_id != ""{
////                        self.prevMedia = prevMedia
//                        self.isContentAuthorized(muvi_uniq_id: prevMedia.content_uniq_id, muvi_stream_uniq_id: prevMedia.stream_uniq_id, isPrev: true)
//                        self.playerView.controls?.rewindButton?.isEnabled = true
//                    }
//                    else{
//                        self.playerView.controls?.rewindButton?.isEnabled = false
//                        self.prevMedia = MediaQueueModel()
//                    }
//
//                    if nextMedia.stream_uniq_id != ""{
////                        self.nextMedia = nextMedia
//                        self.isContentAuthorized(muvi_uniq_id: nextMedia.content_uniq_id, muvi_stream_uniq_id: nextMedia.stream_uniq_id, isPrev: false)
//                        self.playerView.controls?.forwardButton?.isEnabled = true
//                    }
//                    else{
//                        self.playerView.controls?.forwardButton?.isEnabled = false
//                        self.nextMedia = MediaQueueModel()
//                    }
//                }
//            })
//        }
    }
    
    
    //MARK: - Get Video Details
    /// This function is used to get the details of a Particular Video Content.
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false, downloadContent: ContentDetailsEntityModel? = nil, isPlaylist: Bool = false, playlistContentUuid: String = "", fromPaymentVC: Bool = false){
      self.showProgressIndicator?(true)
      DispatchQueue.global().async {
       
//            self.multigetMediaQueue(stream_uniq_id: self.muvi_uniq_id) { succeeded, msg,  prevMedia, nextMedia in
//                DispatchQueue.main.async(execute: { () -> Void in
//                    self.updatePlayerControls?(prevMedia, nextMedia)
//                })
//            }
          
      }
      
      if self.contentUuid.isEmpty {
          self.contentUuid = muvi_uniq_id
      }
      
      if isPlaylist && isDowloadButtonclicked && !playlistContentUuid.isEmpty {
          self.contentUuid = playlistContentUuid
      }
      
      let mediaContentUuid = self.contentUuid
      
      ApiGateway.shared.getVideoMediaDetails(mediaContentUuid){ (output, error) in
          if let output = output {
              self.showProgressIndicator?(false)
        
              if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                  self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                  self.streamRestriction?()
                  return
              }
              
              if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                  ProgressIndicator.shared.hide()
                  self.showProgressIndicator?(false)
              }
              
              if isDowloadButtonclicked {
                  MuviPIPVideoPlayer.shared.destroy()
              } else {
                  MuviPIPVideoPlayer.shared.destroy()
                  AudioPlayerManager.shared.pause()
              }
              if output.data?.mediaDetails?.contentAssetType == 6 {
                if self.isDownloadClicked{
                  if let docIndex = self.allTypesDocumentChildList.firstIndex(where: { $0.contentUuid == self.childForDownload?.contentUuid }) {
                      self.getDocumentDetails(index:docIndex)
                    return
                  }
                }else{
                  self.previewDocument?(true)
                }
                  return
              }
              if output.data?.mediaDetails?.contentAssetType == 2 {
                  self.getAllRelatedAudioContentLists(contentUuid: self.muvi_uniq_id, parentUuid: self.contentParentUuid) { success in
                      let audioModel = output.data?.mediaDetails.map({ return
                          AudioPlayerModel(mediadetails: $0)
                      })
                      audioModel?.contentUniqID = self.contentUuid
                      audioModel?.maturityRating = self.relatedContentData.maturityRating ?? 0
                      self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                  }
              }
              else {
                  let contentData = output.data?.mediaDetails.map({ return
                      MuviPlayerModel(mediadetails: $0)
                  })
                  contentData?.contentUniqID = self.contentUuid
                  contentData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                  self.videoData = contentData
                  //var downloadData = output.data?.mediaDetails?.videoDetails
                  self.videoData?.duration = self.videoDurations ?? ""
                  //self.checkDownloadContent(data: self.videoData ?? MuviPlayerModel())
                  //return self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                  
                  print("MYVIDEODATA:-(self.videoData)")
                  self.movieUrl = self.videoData?.hls_url
                  self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                  self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                  self.appD.chromeCast_title = self.ParentContentList?.contentName ?? ""
                  self.played_length = (self.videoData?.played_length) ?? ""
                  self.isResume = true
                  self.movieUrls = (self.videoData?.videoUrl)!
                  let defauls = UserDefaults.standard
                  defauls.set(self.videoData?.download_status, forKey: "download_status")
                  defauls.synchronize()
                  self.is_offline = (self.videoData?.isOffline)!
                  
                  if self.isDownloadClicked {
                      self.showProgressIndicator?(false)
                      self.isDownloadClicked = false
                     
                      if self.videoData?.videoUrl != "" {
                          self.actualUrl = URL(string: (self.videoData?.videoUrl)!)
                         
                          if self.videoData?.studioApprovedUrl != ""{
                              self.movieUrls = self.videoData?.studioApprovedUrl ?? ""
                              self.video_type = "mlv"
                          }
                          else{
                              self.movieUrls = self.videoData?.videoUrl ?? ""
                              self.video_type = "mp4"
                          }
                      }
                  
                      let resolutiondata = self.getResolutionData(data: self.videoData)
                      let selectedchildForDownload = self.childForDownload
                      let selectedParentData = self.ParentContentList
                      var downloadSeasonName = self.seasonName
                      var downloadSeasonUUID = self.seasonNumber
                      var downloadSeasonPoster = self.seasonPoster
                      
                      if let match = selectedParentData?.childContent?.first(where: { $0.contentUuid == selectedchildForDownload?.contentParentUuid }) {
                          downloadSeasonName = match.contentName ?? ""
                          downloadSeasonUUID = match.contentUuid ?? ""
                          downloadSeasonPoster = match.posters?.mobileApps?[0].fileUrl ?? ""
                      }
                      
                      if isPlaylist && isDowloadButtonclicked {
                          self.downloadPlaylistVideo(resolution: resolutiondata ?? videoDetails(), videoData: self.videoData ?? MuviPlayerModel(), isBulkDownload: false, index: 0, downloaddata: downloadContent, childdownloaddata: selectedchildForDownload, parentdata: nil, videotype: "", fromPaymentVC: fromPaymentVC)
                          return
                      }
                      
                      self.downloadVideo(resolution: resolutiondata ?? videoDetails(), videoData: self.videoData ?? MuviPlayerModel(), isBulkDownload: false, index: 0, downloaddata: nil, childdownloaddata: selectedchildForDownload, parentdata: selectedParentData, seasonName: downloadSeasonName, seasonNumber: downloadSeasonUUID, seasonPoster: downloadSeasonPoster, videotype: "")
                      return
                  }
                  
                  if self.content_types_id == "3" {
                  }
                  else {
                      self.poster = self.episodeContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                  }
                  
                  self.played_length = (self.videoData?.played_length)!
                  
                  //MARK: Cast video if chromecast already connected
                  if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                      
                      if self.episodeContentList?.childContent?.count ?? 0 > 0 {
                          for i in 0...(self.episodeContentList?.childContent?.count ?? 0)-1 {
                              let selected_content = self.episodeContentList?.childContent?[i]
                              
                              if selected_content?.contentUuid == self.contentUuid {
                                  if selected_content?.banners?.mobileApps?[0].fileUrl != nil && selected_content?.banners?.mobileApps?[0].fileUrl?.isEmpty == false {
                                      Chromecast.shared.videoPoster = selected_content?.banners?.mobileApps?[0].fileUrl
                                  }
                                  else if selected_content?.posters?.mobileApps?[0].fileUrl != nil && selected_content?.posters?.mobileApps?[0].fileUrl?.isEmpty == false {
                                      Chromecast.shared.videoPoster = selected_content?.posters?.mobileApps?[0].fileUrl
                                  }
                                  else {
                                      Chromecast.shared.videoPoster = "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
                                  }
                              }
                          }
                      }
                      
                      Chromecast.shared.videoInfo = self.videoData
                      Chromecast.shared.isTrailer = false
                      Chromecast.shared.castMedia()
                      
                      self.reloadSelectedCell?(self.contentUuid)
                      return
                  }
                  else {
                      self.chromecastResponse?(true)
                  }
                  
                  ProgressIndicator.shared.hide()
                  print("Third Party URL ::: \(self.videoData?.thirdparty_url)")
                  if self.videoData?.thirdparty_url != "" {
                      if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                          self.gotoYoutubePlayer?(true)
                      }
                      else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                          self.gotoHtmlPlayer?(true)
                      }
                      //MARK: 1: Live content ; 0: normal content
                      else if self.videoData?.thirdparty_url == "0" || self.videoData?.thirdparty_url == "1" {
                          let selectedContentDetails = self.episodeContentList?.childContent?.first(where: {
                              $0.contentUuid == muvi_uniq_id
                          }) ?? (self.selectedChildData.contentUuid == muvi_uniq_id ? self.selectedChildData : nil)
                          let userType = selectedContentDetails?.userType
                          let contentCreatedBy = selectedContentDetails?.contentCreatedBy
                          let contentRootParentUuid = selectedContentDetails?.rootParentUuid
                          
                          let playerData = self.videoData
                          playerData?.parentContentName = self.name
                          playerData?.childContentName = selectedContentDetails?.contentName
                          playerData?.duration = self.videoDurations ?? ""
                          playerData?.contentStory = self.story ?? ""
                          playerData?.thirdparty_url = self.videoData?.thirdparty_url
                          playerData?.userType = userType
                          playerData?.contentCreatedBy = contentCreatedBy
                          playerData?.seasonID = selectedContentDetails?.contentParentUuid ?? ""
                          playerData?.rootParentUuid = contentRootParentUuid
                          if playerData?.streamUniqID == "" { playerData?.streamUniqID = playerData?.contentUniqID }
                          playerData?.maturityRating = self.maturityRating
                          playerData?.videoUrl = (self.videoData?.thirdparty_url == "1") ? self.videoData?.hls_url : self.videoData?.videoUrl ?? ""
                          self.playerViewControllerForVideo?(playerData ?? MuviPlayerModel())
                      }
                      else {
                          self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))
                      }
                  }
                  else {
                      print("Movie UUID ::::: \(muvi_uniq_id) && Child Content First :::: \(self.episodeContentList?.childContent?.first?.contentName ?? "")")
                      let selectedContentDetails = self.episodeContentList?.childContent?.first(where: {
                          $0.contentUuid == muvi_uniq_id
                      }) ?? (self.selectedChildData.contentUuid == muvi_uniq_id ? self.selectedChildData : nil)
                      print("Movie UUID ::::: Selected \(String(describing: selectedContentDetails))")
                      let userType = selectedContentDetails?.userType
                      let contentCreatedBy = selectedContentDetails?.contentCreatedBy
                      let contentRootParentUuid = selectedContentDetails?.rootParentUuid
                      
                      let playerData = self.videoData
                      playerData?.parentContentName = self.name
                      playerData?.childContentName = selectedContentDetails?.contentName
                      playerData?.duration = self.videoDurations ?? ""
                      playerData?.contentStory = self.story ?? ""
                      playerData?.userType = userType
                      playerData?.contentCreatedBy = contentCreatedBy
                      playerData?.seasonID = selectedContentDetails?.contentParentUuid ?? ""
                      playerData?.rootParentUuid = contentRootParentUuid
                      if playerData?.streamUniqID == "" { playerData?.streamUniqID = playerData?.contentUniqID }
                      playerData?.maturityRating = self.maturityRating
                      self.playerViewControllerForVideo?(playerData ?? MuviPlayerModel())
                     // self.playVideo(with: self.videoData ?? MuviPlayerModel())
                  }
              }
          }
          else {
              ProgressIndicator.shared.hide()
          }
      }
  }
    
    
    func getResumeStatus(_ contentID : String, _ parentID: String, _ isParent : Int, _ isPlaylist : Int, _ isEndUserPlaylist : Bool ){
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            if !self.isResumeShowing{
                ApiGateway.shared.getResumeStatus(contentID, parentID,  isParent, isPlaylist, isEndUserPlaylist) { (output, error) in
                    ProgressIndicator.shared.hide()
                    if let data = output {
                        self.resumeData = data.data
                        self.reloadTableView?(true)
                    }
                    else{
                        self.showToast?(error?.localizedDescription ?? "")
                    }
                    self.isResumeShowing = false
                }
            }
            self.isResumeShowing = true
        }
        else {
          self.noInternet?(true)
        }
    }
    
    //MARK: - Play Video
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        self.gotoPlayerViewController?(true, data, self.PPVData?.code ?? 0)
    }
    
    //MARK: - GET VIDEO DETAILS AUTOPLAY
    func getVideoDetailsAutoPlay(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        ProgressIndicator.shared.show()
        self.objectC.getVideoDetailsApi(["authToken": appD.authToken,"content_uniq_id": muvi_uniq_id, "stream_uniq_id": muvi_stream_uniq_id,"internet_speed":UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0","lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String,_ data:VideoDetailsModel, _ resolutionData: [videoDetails]) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                ProgressIndicator.shared.hide()
                if(!succeeded){
                    
                }
                    
                else
                {
                    print("MYVIDEODATA:-\(data)")
                    var videoUrl = data.videoUrl
                    self.video_card_enabled = data.video_card_enabled
                    _ = data.licenceUrl
                    _ =  UserDefaults.standard.string(forKey: "resume_watch_status") == "1" ? (data.playedLength) : "0"
                    _ = data.videoResolution
                    if data.studio_approved_url != ""{
                        videoUrl = data.studio_approved_url
                    }
                    if let indexPrev = self.appD.prevMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                        self.appD.prevMedia[indexPrev].videoUrl = videoUrl ?? ""
                        self.appD.prevMedia[indexPrev].video_card_enabled = self.video_card_enabled
                        self.appD.prevMedia[indexPrev].videoResolution = resolutionData
                    }
                    if let indexNext = self.appD.nextMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                        self.appD.nextMedia[indexNext].videoUrl = videoUrl ?? ""
                        self.appD.nextMedia[indexNext].video_card_enabled = self.video_card_enabled
                        self.appD.nextMedia[indexNext].videoResolution = resolutionData
                    }
                }
                
            })
        }
        
    }
    
    //MARK: - Get Content Details
    func getContentDetails(permalink: String){
        ApiGateway.shared.getContentDetails(permalink) { (output, error) in
            if let output = output {
                self.contentDetails = output.contentList?.contentList ?? [ContentList]()
                self.setupFavouriteContent?(true)
                if let child = self.contentDetails.first(where: { $0.contentUuid == permalink }) {
                    self.watchHistoryChildDetailsLoaded?(child)
                }
            } else {
              print("Error: \(error)")
            }
        }
    }

    //MARK: - Favourite Action API
    func favouriteAction(favKey: String, permalink: String){
        if Reachability.isConnectedToNetwork() == true {
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                self.showProgressIndicator?(true)
                ApiGateway.shared.addAndRemoveFromFavourite(isFavourite: favKey, contentUuid: permalink) { output, error in
                    DispatchQueue.main.async {
                        if let output = output {
                            self.showProgressIndicator?(false)
                            if let isFav = output.data?.isFavourite {
                                if isFav == 1 {
                                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ADDED_TO_FAV_TEXT))
                                } else {
                                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.REMOVE_FROM_FAV))
                                }
                            }
                            self.reloadTableView?(true)
                        } else if let _ = error {
                            self.showProgressIndicator?(false)
                        }
                    }
                }
            } else {
                self.goToLoginPage?(true)
            }
        } else {
            self.showProgressIndicator?(false)
            print("No Internet")
        }
    }
    
    
    //MARK: - Show ALert For Later Publish
    @objc func showAlertForLaterPublish(){
        var video_not_published = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_NOT_PUBLISHED_YET)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: video_not_published, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            NSLog("OK Pressed")
        }
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.showAlert?(alertController)
    }
    
    //MARK: - Show Alert For No Monetiastion
    func showAlertForNoMonetisation(){
        var no_monetisation = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_MONETIZATION_INVOLVED_WITH_YOUR_ACCOUNT_PLEASE_ACTIVATE)
        
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: no_monetisation, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.showAlert?(alertController)
        
    }
    
    
    //MARK: - Trailer API Called
    func trailerAPiCalled(_ muvi_uniq_id:String, fromParent: Bool, poster: String, contentname: String, desc: String) {
        ProgressIndicator.shared.show()
//        self.userInteractionTable?(false)
        ApiGateway.shared.getTrailerMediaDetails(muvi_uniq_id) { (output, error) in
            if let output = output {
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                    ProgressIndicator.shared.hide()
                }
                
//                self.userInteractionTable?(true)
                MuviPIPVideoPlayer.shared.destroy()
                if AudioPlayerManager.shared.isPlaying() == true{
                    AudioPlayerManager.shared.pause()
                }
                let contentData = output.data?.mediaDetails.map({ return
                    MuviPlayerModel(mediadetails: $0)
                })
                contentData?.preferredSubtitle = output.data?.mediaDetails?.trailerDetails?.preferredSubtitle
                self.videoData = contentData
                
                self.videoData?.duration = self.videoDurations ?? ""
                //  self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleDetails]()
                
                print("MYVIDEODATA:-(self.videoData)")
                self.movieUrl = self.videoData?.hls_url
                self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
               // self.appD.chromeCast_title = self.videoData?.contentName ?? ""
                // self.licenseUrl = self.videoData?.licenseUrl!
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
                
                self.is_offline = (self.videoData?.isOffline)!
                // self.download_status = (self.videoData?.download_status)!
                
                if self.isDownloadClicked {
                    self.showProgressIndicator?(false)
                    self.isDownloadClicked = false
                    if self.videoData?.videoUrl != ""
                    {
                        self.actualUrl = URL(string: (self.videoData?.videoUrl)!)
                        if self.videoData?.studioApprovedUrl != ""{
                            self.movieUrls = self.videoData?.studioApprovedUrl ?? ""
                            self.video_type = "mlv"
                        }
                        else{
                            self.movieUrls = self.videoData?.videoUrl ?? ""
                            self.video_type = "mp4"
                            
                        }
                    }
                    return
                }
                
                if self.content_types_id == "3" {
                    
                } else{
                    self.poster = self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? ""
                }
                
                self.played_length = (self.videoData?.played_length)!
                
                //MARK: Cast trailer if chromecast already connected
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                    
                    if fromParent {
                        let trailerInfo = self.videoData
                        trailerInfo?.title = self.ParentContentList?.contentName
                        trailerInfo?.description = self.ParentContentList?.contentDesc
                        Chromecast.shared.videoInfo = trailerInfo
                        
                        if self.ParentContentList?.banners?.mobileApps?[0].fileUrl != nil && self.ParentContentList?.banners?.mobileApps?[0].fileUrl?.isEmpty == false {
                            Chromecast.shared.videoPoster = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
                        }
                        else if self.ParentContentList?.posters?.mobileApps?[0].fileUrl != nil && self.ParentContentList?.posters?.mobileApps?[0].fileUrl?.isEmpty == false {
                            Chromecast.shared.videoPoster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl
                        }
                        else {
                            Chromecast.shared.videoPoster = "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
                        }
                            
                        Chromecast.shared.isTrailer = true
                        Chromecast.shared.castMedia()
                    }
                    else {
                        let trailerInfo = self.videoData
                        trailerInfo?.title = contentname
                        trailerInfo?.description = desc
                        Chromecast.shared.videoInfo = trailerInfo
                        
                        if poster.isEmpty {
                            Chromecast.shared.videoPoster = "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
                        }
                        else {
                            Chromecast.shared.videoPoster = poster
                        }
                        
                        Chromecast.shared.isTrailer = true
                        Chromecast.shared.castMedia()
                    }
        
                    return
                }
                else {
                    self.chromecastResponse?(true)
                }
                
                ProgressIndicator.shared.hide()
                
                if self.videoData?.thirdparty_url != "" {
                    
                    if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                        
                        self.gotoYoutubePlayer?(true)
                        
                    } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                        
                        self.gotoHtmlPlayer?(true)
                        
                    } else {
                        self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))
                    }
                }
                else {
                    let playerData = self.videoData
                    playerData?.parentContentName = self.name
                    playerData?.childContentName = self.name
                    playerData?.duration = output.data?.mediaDetails?.trailerDetails?.duration//self.videoDurations ?? ""
                    playerData?.contentStory = self.story ?? ""
                    playerData?.contentUniqID = self.contentUuid
                    self.playVideo(with: playerData ?? MuviPlayerModel())
                }
            } else {
                ProgressIndicator.shared.hide()
            }
        }
    }
    
    //MARK: - getSubscriptionPlans : This function is used to get the list of plans for the studio.
    func getSubscriptionPlans(){
        
        
        let param:[String:Any] = ["authToken": self.appD.authToken,"device_type":"3"]
        
        
        Alamofire.request("http://www.muvi.com/rest/getStudioPlanLists", parameters: param)
            .responseJSON { response in
                debugPrint(response)     // prints detailed description of all response properties
                
                
                
                if let JSON = response.result.value {
                    print("VDJSON: \(JSON)")
                    let parseJSON:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    let code = parseJSON["code"] as? Int
                    
                    
                    if code == 424 {
                        ProgressIndicator.shared.hide()
                        //  self.playButton()
                        
                    }
                    if code == 457 {
                        ProgressIndicator.shared.hide()
                        //  self.playButton()
                    }
                    if code == 200 {
                        
                        let myBoard: NSArray = parseJSON["plans"] as! NSArray
                        
                        if myBoard.count > 0{
                            
                            //self.callForProfileContent()
                            ProgressIndicator.shared.hide()
                        }
                        else{
                            
                            ProgressIndicator.shared.hide()
                            //  self.playButton()
                        }
                    }
                }
        }
    }
    
    //MARK: -  callForProfileContent : This function is used to get the profile details of an user.
    func callForProfileContent(){
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        let id = defaults.string(forKey: "id")
        
        
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            //            self.registerUser()
            self.postForProfile(["authToken": appD.authToken, "email":registeredemail!, "user_id":id!], url: appD.appBaseUrl +  "getProfileDetails") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    ProgressIndicator.shared.hide()
                    
                    if(!succeeded){
                        ProgressIndicator.shared.hide()
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                    }
                    else
                    {
                        ProgressIndicator.shared.hide()
                        
                        //self.playButton()
                        
                        
                        // JLToast.makeText("User data retrieved successfully", duration: 2.5).show()
                        DispatchQueue.main.async(execute: { () -> Void in
                            // Show the alert
                            
                            
                            
                        })
                    }
                    
                })
            }
            
            
        }
        else{
            var no_internet_connection = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION)
            var alert = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
            var btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
            
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                
            }
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.showAlert?(alertController)
            // Connect to internet and and choose any sorting option to reload.
            
            // self.view.makeToast("No internet connection. Please try again.", backgroundColor: nil, messageColor: nil)
            ProgressIndicator.shared.hide()
            
        }
    }
    
    //MARK: - postForProfile : webservice calld call for getting whether the user is subsrcibed or not
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Getting response as _ succeeded and _msg
    func postForProfile(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["email"], forHTTPHeaderField: "email")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                return
            }
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            NSLog("3")
                            postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.AUTHENTICATION_FAILURE))
                        }
                        else
                        {
                            let defaults = UserDefaults.standard
                            
                            if((parseJSON["isSubscribed"] as! Int) == 1){
                                defaults.set("true", forKey: "subscribed")
                                postCompleted(true, LanguageTranslation.shared.getLangString(key: LanguageKey.DATA_RECEIVED))
                            }
                            else{
                                defaults.set("false", forKey: "subscribed")
                                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.DATA_RECEIVED))
                            }
                            
                            //postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                }
            }
            catch {
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
            }
        })
        task.resume()
    }
    

    func getDocumentDetails(index:Int){
        self.showProgressIndicator?(false)
        if self.isDownloadClicked{
            self.isDownloadClicked = false
            self.downloadDocument(index: index)
            return
        }
        self.previewDocument?(true)
        
    }
    
    func checkAuthorizationForRootParent(contentList:ParentContentList){
        if UserDefaults.standard.string(forKey: "require_registration") != "1" || !appD.loginRequiredFreeContent && contentList.isFreeContent ?? false{
            if self.addOnTapped{
                self.addOnTapped = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    ProgressIndicator.shared.hide()
                    self.playAddOnContent?(self.addOnArray)
                }
                return
            }
        }
        
        if UserDefaults.standard.string(forKey: "Keylogin") != nil {
            if contentList.isFreeContent ?? false{
                if self.addOnTapped{
                    self.addOnTapped = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        ProgressIndicator.shared.hide()
                        self.playAddOnContent?(self.addOnArray)
                    }
                    return
                }
            }
            DispatchQueue.main.async {
                ProgressIndicator.shared.show()
               
                self.isPPVSuncsFunc(contentUuid: contentList.contentUuid ?? "")
                return
            }
        } else {
            Audio.shared.miniPlayerIsLoading = false
            self.goToLoginPage?(true)
        }

    }
    
    //Playe End Level Audio Content Child
    func playEndLevelAudioContent(content: [ContentList], index: Int) {
        self.content_types_id = "\(content[index].contentAssetType ?? 0)"
        self.contentUuid = content[index].contentUuid ?? ""
        self.selectedContentUuid = self.contentUuid
        self.endLevelChildName = content[index].contentName ?? ""
        self.endLevelChildPoster = content[index].posters?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = content[index].banners?.mobileApps?[0].fileUrl ?? ""
        self.endLevelChildBanner = content[index].banners?.mobileApps?[0].fileUrl ?? ""
        self.audioContentDetails = content
        self.audioIndex = index
        
        if let castDetails = content[index].castDetails {
            self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
            self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
        }
        
        if UserDefaults.standard.string(forKey: "require_registration") != "1" || !appD.loginRequiredFreeContent && self.childForDownload?.isFreeContent ?? false{
            if let audioIndex = self.allTypesAudioChildList.firstIndex(where: { $0.contentUuid == self.childForDownload?.contentUuid }) {
                self.getAudioDetails(content: self.childForDownload ?? ContentList(), index: audioIndex)
                return
            }
        }
        
        if UserDefaults.standard.string(forKey: "Keylogin") != nil {
            if self.childForDownload?.isFreeContent ?? false{
                if let audioIndex = self.allTypesAudioChildList.firstIndex(where: { $0.contentUuid == self.childForDownload?.contentUuid }) {
                    self.getAudioDetails(content: self.childForDownload ?? ContentList(), index: audioIndex)
                    return
                }
            }
            DispatchQueue.main.async {
                ProgressIndicator.shared.show()
                //self.getAudioDetails(content: content, index: index, "", "")
                self.isPPVSuncsFunc(contentUuid: self.contentUuid)
                return
            }
        } else {
            Audio.shared.miniPlayerIsLoading = false
            self.goToLoginPage?(true)
        }
    }
    
    //MARK: - Get Audio Details
    func getAudioDetails(content: ContentList, index: Int, isPlaylist: Bool = false, downloadContent: ContentDetailsEntityModel? = nil) {
        self.showProgressIndicator?(true)
        ApiGateway.shared.getVideoMediaDetails(content.contentUuid ?? ""){ (output, error) in
            self.showProgressIndicator?(false)
            if let output = output {
                
                if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                    return
                }
                
                if output.data?.mediaDetails?.contentAssetType == 2 {
                    if self.addOnTapped{
                        self.addOnTapped = false
                        self.showProgressIndicator?(false)
                        self.playAddOnContent?(self.addOnArray)
                        return
                    }
                    if self.isDownloadClicked{
                        self.isDownloadClicked = false
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        
                        if isPlaylist {
                            self.downloadPlaylistAudio(index: index, frombulkdownload: false, downloaddata: downloadContent, childdownloaddata: content, parentdata: nil, audioDetails: audioModel)
                            return
                        }
                        
                        self.downloadAudio(index: index, frombulkdownload: false, downloaddata: nil, childdownloaddata: content, parentdata: self.ParentContentList, audioDetails: audioModel)
                        return
                    }
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause() 
                    let audioModel = output.data?.mediaDetails.map({ return
                        AudioPlayerModel(mediadetails: $0)
                    })
                    audioModel?.contentUniqID = self.contentUuid
                    audioModel?.maturityRating = self.maturityRating
                    self.playAllAudioContent(audioData: audioModel ?? AudioPlayerModel(), index: index, content: self.allTypesAudioChildList)
                } else {
                    print("Not A Audio Content")
                }
            }
        }
    }
        
    //MARK: - Audio Play
    func playAllAudioContent(audioData: AudioPlayerModel, index: Int, content: [ContentList]) {
        self.appD.currentQueue.removeAll()
        self.appD.audioContentData.removeAll()
        
        let filteredContent = content.filter { $0.audioDetails?.fileUrl?.isEmpty == false }
        
        self.appD.currentQueue = filteredContent.map { content in
            let combinedCategories: [String] = content.categories?.compactMap { $0.categoryUuid } ?? []
            let isLiveFeed: Int = (content.audioDetails?.isFeed as? Bool == true) ? 1 : 0
           
            return QueueModel(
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
                isLive: isLiveFeed
            )
        }

      if self.isPlayList == 1{
        self.appD.audioContentData = self.playListArray.map({ contentList in
          return contentList
        })
      }
      else{
        self.appD.audioContentData = filteredContent.map {
          var audioContentData = $0
          audioContentData.maturityRating = audioData.maturityRating
          return audioContentData
        }
      }
        
        if let currentIndex = self.appD.currentQueue.firstIndex(where: { $0.permalink == audioData.contentUniqID }) {
            self.appD.currentIndex = currentIndex
        } else {
            self.appD.currentIndex = 0
        }
        
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
        self.appD.isAudioPlaying = true
        
        if self.appD.startOverAOD {
            audioData.resumeTime = 0.0
        }
        
        print("Called Once ....")
        
        AudioAd.shared.isAudioAdExist(audioData.ad, audioData.duration?.durationInSeconds() ?? 0) { preroll, midroll, postroll in
            if preroll == nil {
                
                //Audio live
                let audioURL = audioData.getAudioURL()
                AudioPlayerManager.shared.play(urlString: audioURL)
                
                if self.appD.startOverAOD {
                    self.appD.resumePlay = false
                    AudioPlayerManager.shared.seek(toTime: .zero)
                } else if let resumeTime = audioData.resumeTime, resumeTime > 0,
                          UserDefaults.standard.string(forKey: "Keylogin") != nil {
                    let time = CMTimeMake(value: Int64(resumeTime), timescale: 1)
                    self.appD.resumePlay = true
                    AudioPlayerManager.shared.seek(toTime: time)
                }
            }
            
            if Bundle.main.infoDictionary?["CFBundleName"] as? String == "Chilling", !self.appD.defaultAmbienceSelectedFileurl.isEmpty {
                self.appD.ambiencePlayer1.playForChillingAmbience(urlString: self.appD.defaultAmbienceSelectedFileurl)
                self.appD.ambiencePlayer1.player?.volume = defaults.float(forKey: "ambience_volume_value")
                self.appD.ambienceSoundIsPlaying = true
            }
            
            Audio.shared.miniPlayerIsLoading = false
            let audioAdInfo = AudioAdInfo(preRoll: preroll, midRoll: midroll, postRoll: postroll)
            
            if callFromVc == 0 {
                self.showAudioMiniView?(true, content[index], audioData, audioAdInfo)
            } else if callFromVc == 1 {
                self.showAudioMiniViewForViewAll?(true, content[index], audioData, audioAdInfo)
            }
        }
    }
    
    /*
     self.appD.currentQueue.removeAll()
     self.appD.audioContentData.removeAll()
     if content.count > 1 {
         for index: Int in 0 ..< content.count {
             if content[index].audioDetails?.fileUrl? != nil && content[index].audioDetails?.fileUrl?.isEmpty == false {
                 let currentSong = QueueModel(name: content[index].contentName ?? "", permalink: content[index].contentUuid ?? "", movieStreamID: content[index].contentUuid ?? "", movieStreamUniqID: content[index].contentUuid ?? "", uniq_id: content[index].contentUuid ?? "", posterUrl: content[index].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: content[index].banners?.mobileApps?[0].fileUrl ?? "", content_types_id: "", cast: ContentSupport.shared.getSingerName(castDetails: content[index].castDetails ?? [CastDetails]()), content[index].audioDetails?.isOffline ?? 0,isFreeContent: content[index].isFreeContent ?? false)
                 self.appD.currentQueue.append(currentSong)
                 
                 let aodContent = content[index]
                 var audioContentData = ContentList()
                 audioContentData.contentName = aodContent.contentName
                 audioContentData.userType = aodContent.userType
                 audioContentData.contentCreatedBy = aodContent.contentCreatedBy
                 audioContentData.rootParentUuid = aodContent.rootParentUuid
                 audioContentData.maturityRating = audioData.maturityRating
                 audioContentData.contentUuid =  aodContent.contentUuid
                 audioContentData.contentParentUuid = aodContent.contentParentUuid
                 audioContentData.structureUuid = aodContent.structureUuid
                 audioContentData.isParent = aodContent.isParent
                 audioContentData.contentLevel = aodContent.contentLevel
                 self.appD.audioContentData.append(audioContentData)
             }
         }
         
         self.appD.currentQueue.enumerated().compactMap { (index, element) -> Int? in
             if audioData.contentUniqID == element.permalink {
                 self.appD.currentIndex = index
                 return index
             }
             
             return nil
         }

     }
     else {
         self.appD.currentIndex = 0
         let currentSong = QueueModel(name: content[index].contentName ?? "", permalink: content[index].contentUuid ?? "", movieStreamID: content[index].contentUuid ?? "", movieStreamUniqID: content[index].contentUuid ?? "", uniq_id: content[index].contentUuid ?? "", posterUrl: content[index].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: content[index].banners?.mobileApps?[0].fileUrl ?? "", content_types_id: "", cast: ContentSupport.shared.getSingerName(castDetails: content[index].castDetails ?? [CastDetails]()), content[index].audioDetails?.isOffline ?? 0,isFreeContent: content[index].isFreeContent ?? false)
         self.appD.currentQueue.append(currentSong)
         
         let aodContent = content[index]
         var audioContentData = ContentList()
         audioContentData.contentName = aodContent.contentName
         audioContentData.userType = aodContent.userType
         audioContentData.contentCreatedBy = aodContent.contentCreatedBy
         audioContentData.rootParentUuid = aodContent.rootParentUuid
         audioContentData.maturityRating = audioData.maturityRating
         audioContentData.contentUuid =  aodContent.contentUuid
         audioContentData.contentParentUuid = aodContent.contentParentUuid
         audioContentData.structureUuid = aodContent.structureUuid
         audioContentData.isParent = aodContent.isParent
         audioContentData.contentLevel = aodContent.contentLevel
         self.appD.audioContentData.removeAll()
         self.appD.audioContentData.append(audioContentData)
     }
     
     self.appD.content_uniq_id = audioData.contentUniqID ?? ""
     self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
     self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
     self.appD.isAudioPlaying = true
     
     if self.appD.startOverAOD {
         audioData.resumeTime = 0.0
     }
     print("Called Once ....")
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
         if callFromVc == 0 {
             self.showAudioMiniView?(true, content[index], audioData, audioAdInfo)
         }
         else if callFromVc == 1 {
             self.showAudioMiniViewForViewAll?(true, content[index], audioData, audioAdInfo)
         }
     }
     */
    
        
    //MARK:  - Playing end child from related content
    func playEndLevelChild(content: ContentList,isAutoPlay:Bool = false){
        self.content_types_id = "\(content.contentAssetType ?? 0)"
        self.contentUuid = content.contentUuid ?? ""
        self.endLevelChildName = content.contentName ?? ""
        self.endLevelChildPoster = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.endLevelChildBanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        
        if content.contentAssetType == 2 {
            self.getAudioChildDetails([content])
        }
        
        if let castDetails = content.castDetails {
            self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
            self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
        }
       
//            if UserDefaults.standard.string(forKey: "Keylogin") != nil {
//                DispatchQueue.main.async {
//                    ProgressIndicator.shared.show()
//                    self.getVideoDetails("", "")
//                    self.checkPPVSubscriptionForEndChild(contentUuid: self.contentUuid)
//                    return
//                }
//            }
//            else
//            {
//                self.goToLoginPage?(true)
//            }
        
        self.relatedContentData = content
        let movie_stream_uniq_id = content.videoDetails?.contentKey ?? ""//self.dataAarray[0].videoDetails?.contentKey
        self.muvi_uniq_id = content.contentUuid ?? ""
        
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.isAutoPlay = isAutoPlay
        
        if self.isInternetAvailable{
            let defaults = UserDefaults.standard
            
            if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || (!appD.loginRequiredFreeContent && content.isFreeContent ?? false) {
                if self.addOnTapped{
                    self.addOnTapped = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        self.showProgressIndicator?(false)
                        ProgressIndicator.shared.hide()
                        self.playAddOnContent?(self.addOnArray)
                    }
                    return
                }
                self.getVideoDetails(self.muvi_uniq_id, movie_stream_uniq_id)
                return
            }
            else{
                if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
                    if content.isFreeContent ?? false{
                        if self.addOnTapped{
                            self.addOnTapped = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                ProgressIndicator.shared.hide()
                                self.playAddOnContent?(self.addOnArray)
                            }
                            return
                        }
                        self.getVideoDetails(self.muvi_uniq_id, movie_stream_uniq_id)
                        return
                    }
                    self.muvi_uniq_id = content.contentUuid ?? self.rootParentUuid
                    self.isPPVSuncsFunc(contentUuid: self.muvi_uniq_id)
                    return
                }
                else{
                    if isAutoPlay{
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_LOGIN_TO_PLAY_THE_CONTENT))
                        if self.appD.pictureInPictureController != nil {
                            if self.appD.pictureInPictureController.isPictureInPictureActive {
                                self.appD.comingFromMultiDetails = false
                                self.appD.pictureInPictureController.stopPictureInPicture()
                                
                                // Stop player when next content is not free
                               
                            }
                        }
                        ProgressIndicator.shared.hide()
                        self.stopVideoPlayer?(true, true)
                    }else{
                        ProgressIndicator.shared.hide()
                        self.goToLoginPage?(true)
                    }
                }
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            ProgressIndicator.shared.hide()
        }
    }
    
    //MARK: -  This function is used to check for PPV Subscription.
    func checkPPVSubscriptionForEndChild(contentUuid: String) {
      if Reachability.isConnectedToNetwork() == true {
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
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.contentUuid) { (output, error) in
                ProgressIndicator.shared.hide()
                if let output = output {
                    let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                    // isAuthorized = true
                     if isAuthorized == 1{
                         self.getVideoDetails(self.contentUuid, "")
                     }else{
                         self.getPurchaseDetails(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO),code: 0)
                     }
                } else {
                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                }
            }
        } else {
          self.noInternet?(true)
        }
    }
    
    
    //MARK: -  This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - contentUuid: It identifies the stream uniq id for the video.
    
    open func getVideoDetailsForEndChild(_ muvi_uniq_id:String, _ contentUuid: String){
      if Reachability.isConnectedToNetwork() == true {
        ApiGateway.shared.getVideoMediaDetails(contentUuid) { (output, error) in
            ProgressIndicator.shared.hide()
            if let output = output {
                MuviPIPVideoPlayer.shared.destroy()
                AudioPlayerManager.shared.pause()
                
                /// Stream Restriction
                if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                    self.streamRestriction?()
                    return
                }
                
                if output.data?.mediaDetails?.contentAssetType == 2 {

                    let audioModel = output.data?.mediaDetails.map({ return
                        AudioPlayerModel(mediadetails: $0)
                    })
                    audioModel?.contentUniqID = contentUuid
//                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                } else {
                    let contentData = output.data?.mediaDetails.map({ return
                        MuviPlayerModel(mediadetails: $0)
                    })
                    contentData?.contentUniqID = contentUuid
                    contentData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                    self.videoData = contentData
                    //                        self.videoData?.duration = self.videoDurations ?? "00:00"
                    self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? ""
                    //self.videoData = contentData
                    self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()

                    print("MYVIDEODATA:-(self.videoData)")
                    self.movieUrl = self.videoData?.hls_url
                    self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                    self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                    self.appD.chromeCast_title = self.endLevelChildName ?? ""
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

                        if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {

                            self.gotoYoutubePlayer?(true)

                        } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                            self.gotoHtmlPlayer?(true)
                        } else {
                            self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))
                        }
                    }
                    else {
                        let playerData = self.videoData
                        playerData?.parentContentName = self.endLevelChildName
                        playerData?.childContentName = self.endLevelChildName
                        //                            playerData?.duration = self.videoData?.duration ?? ""
                        playerData?.contentStory = self.story ?? ""
                        self.playVideo(with: self.videoData ?? MuviPlayerModel())
                    }
                }
            } else {
                print("Error")
            }
        }
      } else {
        self.noInternet?(true)
      }
    }
    
    
    //MARK: - This function is used to get the Purchase Details.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the Description for Alert.
    ///   - code: It is used to set the Code.
    func getPurchaseDetails(title:String, desc:String,code:Int){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
        
    }
    
    // checking monetization details
    func GetMonetizationDetails(title:String, desc:String,code:Int) {
        ProgressIndicator.shared.show()
        
        _ = UserDefaults.standard
        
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
        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            ProgressIndicator.shared.hide()
            if let output = output {
                self.isSubscriptionEnable(title: title, desc: desc, code: code)
             //   self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)

            } else {
                self.showPurchaseAlert(code: code)
            }
        }
   
    }
    
    //MARK: - Subscription Enable
    func isSubscriptionEnable(title:String, desc:String,code:Int) {
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let output = output {
                    ProgressIndicator.shared.show()
                    self.isUserSubscribed = output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false
                    if self.isUserSubscribed == true{
                        defaults.set("true", forKey: "subscribed")
                    }else{
                        defaults.set("false", forKey: "subscribed")
                    }
                    if (output.data?.isSubscriptionEnabled?.isSubscriptionEnabled ?? true) && !(output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false) {
                        self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
                        self.callppvListApi()
                    }
                    else if (output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false){
                        self.callppvListApi()
                    }else{
                        self.callppvListApi()
                    }
                } else if let error = error {
                    print("MonetizationDetails error :::: \(error.errorDescription)")
                    ProgressIndicator.shared.hide()
                    
                }
            }
        }
    }
 
    //Seconds To Hours Minutes
    func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    
    func resume_Time_Value(currentTime: Double) -> String{
        
        let (h,m,s) = secondsToHoursMinutesSeconds(seconds: Int(currentTime))
        
        return (String(format:"%02i:%02i:%02i", h, m, s))
    }
    
    func showPurchaseAlert(code: Int) {
        if(code == 425){
            self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
        }
        if(self.PPVData?.code == 426){
            self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
        }
        if(self.PPVData?.code == 427){
            self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_AVAILABLE_IN_YOUR_COUNTRY))
        }
        
        if(self.PPVData?.code == 428){
            self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.CROSSED_MAX_LIMIT_OF_WATCHING))
        }
        if(self.PPVData?.code == 431){
                  
        }
        if self.PPVData?.code! == 430 || self.PPVData?.code! == 811{
            self.showAlertUtility?(LanguageTranslation.shared.getLangString(key: LanguageKey.NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
    }
}

extension MultipartViewModel {
   
    //MARK: Get content parent details
  func getContentParentsDetails(_ contentDetails: ParentContentList?, selectedContentIndex: Int, isPlayList: Int) {
        self.rootParentUuid.removeAll()
        self.contentParentUuid.removeAll()
        self.selectedContentUuid.removeAll()
        self.structureUuid.removeAll()
        self.contentName.removeAll()
        self.Isparent.removeAll()
        
        self.childForDownload = contentDetails?.childContent?[selectedContentIndex]
        self.childForDownload?.maturityRating = self.episodeContentList?.maturityRating
        self.selectedContentIndex = selectedContentIndex
        
        //MARK: For multi part 3 level content
        if self.episodeContentList?.childContent?[selectedContentIndex].contentLevel == 2 {
            self.rootParentUuid = self.episodeContentList?.rootParentUuid ?? ""
            self.contentParentUuid = self.episodeContentList?.childContent?[selectedContentIndex].contentParentUuid ?? ""
            self.selectedContentUuid = self.episodeContentList?.childContent?[selectedContentIndex].contentUuid ?? ""
            self.structureUuid = self.episodeContentList?.structureUuid ?? ""
            self.contentName = self.episodeContentList?.childContent?[selectedContentIndex].contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = self.episodeContentList?.childContent?[selectedContentIndex].contentLevel ?? 0
        }
        //MARK: For multi part 2 level content
        else if self.episodeContentList?.childContent?[selectedContentIndex].contentLevel == 1 {
            self.rootParentUuid = self.episodeContentList?.rootParentUuid ?? ""
            self.selectedContentUuid = self.episodeContentList?.childContent?[selectedContentIndex].contentUuid ?? ""
            self.structureUuid = self.episodeContentList?.structureUuid ?? ""
            self.contentName = self.episodeContentList?.childContent?[selectedContentIndex].contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = self.episodeContentList?.childContent?[selectedContentIndex].contentLevel ?? 0
        }

        if isPlayList == 1 {
        let playlistRootParentUuid = contentDetails?.childContent?[selectedContentIndex].rootParentUuid ?? ""
        let playlistParentUuid = contentDetails?.childContent?[selectedContentIndex].contentParentUuid ?? ""
        let playlistContentUuid = contentDetails?.childContent?[selectedContentIndex].contentUuid ?? ""

        let contentLevel = contentDetails?.childContent?[selectedContentIndex].contentLevel ?? 0

        let playlistStructureUuid = contentDetails?.childContent?[selectedContentIndex].structureUuid ?? ""

        let playlistContentName = contentDetails?.childContent?[selectedContentIndex].contentName ?? ""
        self.allowedLevel = Utility.getContentLevel(structureUuid: playlistStructureUuid)
          
          //MARK: For multi part 3 level content
          if contentLevel == 2 {
            self.rootParentUuid = playlistRootParentUuid
            self.contentParentUuid = playlistParentUuid
            self.selectedContentUuid = playlistContentUuid
            self.structureUuid = playlistStructureUuid
            self.contentName = playlistContentName
            self.Isparent = "1"
            self.contentLevel = 2
          }
          //MARK: For multi part 2 level content
          else if contentLevel == 1 {
            self.rootParentUuid = playlistRootParentUuid
            self.contentParentUuid = playlistParentUuid
            self.selectedContentUuid = playlistContentUuid
            self.structureUuid = playlistStructureUuid
            self.contentName = playlistContentName
            self.Isparent = "1"
            self.contentLevel = 1
          } else if contentLevel == 0 {
            self.rootParentUuid = playlistRootParentUuid
            self.selectedContentUuid = playlistContentUuid
            self.contentName = playlistContentName
            self.Isparent = "0"
            self.contentLevel = 0
          }
      }
    }
    
    //MARK: Get content parent details
    func getAudioChildDetails(_ contentDetails: [ContentList]) {
        self.rootParentUuid.removeAll()
        self.contentParentUuid.removeAll()
        self.selectedContentUuid.removeAll()
        self.structureUuid.removeAll()
        self.contentName.removeAll()
        self.Isparent.removeAll()
        self.contentLevel = 0
        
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
        }
        //MARK: For single part content
        else if contentDetails[0].contentLevel == 0 {
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid ?? ""
            self.contentName = contentDetails[0].contentName ?? ""
            self.Isparent = "0"
            self.contentLevel = 0
        }
        
    }
}

extension MultipartViewModel {
    //MARK: Check is content authorized
    func isPPVSuncsFunc(contentUuid: String, _ isDownloadClicked: Bool = false , isNext : Bool = false, downloadContent: ContentDetailsEntityModel? = nil, isPlaylist: Bool = false, fromPaymentVC: Bool = false){
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        if self.isInternetAvailable {
            var user_id = ""
            
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            }
            else {
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                }
                else{
                    return
                }
            }
           
            self.muvi_uniq_id = self.selectedContentUuid != "" ? self.selectedContentUuid : self.rootParentUuid
            if (self.rootParentUuid != "" && self.selectedContentUuid == ""){
                self.Isparent = "1"
            }

            self.showProgressIndicator?(true)
            //MARK: Check if content authorized or not
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN") { output, error in
                DispatchQueue.main.async {
                    self.showProgressIndicator?(false)
                    if let output = output {
                        self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                        
                        //MARK: If conetnt authorized, get details of the content
                        if self.isAuthorized == 1{
                            if self.addOnTapped{
                                self.addOnTapped = false
                                self.showProgressIndicator?(false)
                                self.playAddOnContent?(self.addOnArray)
                                return
                            }
                            if isNext
                            {
                                self.isPurchased?(true)
                            }
                            else{
                                if self.content_types_id == "6" {
                                  if self.isDownloadClicked{
                                    if let docIndex = self.allTypesDocumentChildList.firstIndex(where: { $0.contentUuid == self.childForDownload?.contentUuid }) {
                                        self.getDocumentDetails(index:docIndex)
                                      return
                                    }
                                  }else{
                                    self.showProgressIndicator?(false)
                                    self.previewDocument?(true)
                                  }
                                  return
                                }
                                if self.content_types_id == "2" {
                                    if let audioIndex = self.allTypesAudioChildList.firstIndex(where: { $0.contentUuid == self.childForDownload?.contentUuid }) {
                                        let _childForDownload = self.childForDownload
                                        self.getAudioDetails(content: _childForDownload ?? ContentList(), index: audioIndex, isPlaylist: isPlaylist, downloadContent: downloadContent)
                                    }

                                }
                                else {
                                    self.getVideoDetails(contentUuid, "", isDownloadClicked, downloadContent: downloadContent, isPlaylist: isPlaylist, playlistContentUuid: contentUuid, fromPaymentVC: fromPaymentVC)
                                }
                            }
                        }
                        
                        //MARK: If content not authorized get payment details
                        else if self.isAuthorized == 0 || self.isAuthorized == 2 {
                            if isNext{
                                self.isPurchased?(false)
                            }
                            else{
                                if isDownloadClicked && isPlaylist {
                                    self.rootParentUuid = self.childForDownload?.rootParentUuid ?? ""
                                    self.Isparent = (downloadContent?.isContentParent == 0) ? "0" : "1"
                                    self.contentName = downloadContent?.childName ?? ""
                                    self.muvi_uniq_id = downloadContent?.movieUniqueId ?? ""
                                    self.currentDownloadContent = downloadContent ?? ContentDetailsEntityModel()
                                }
                                
                                let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                                self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                            }
                        }
                    } else if let error = error {
                        ProgressIndicator.shared.hide()
                        self.isPurchased?(false)
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                    }
                }
            }
        }
        else {
            ProgressIndicator.shared.hide()
            self.noInternet?(true)
        }
    }
    
    //MARK: Get monetization details
    func isSubscriptionEnable(allowedlevel: Int = 0, monetizationMethods : [MonetizationMethods]?, bulkDownload: Bool = false, contentUuid: String = "", isPlaylistBulkDownload: Bool = false){
       
        ProgressIndicator.shared.show()
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let output = output {
                    ProgressIndicator.shared.hide()
                    self.isUserSubscribed = output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false
                    
                    if self.isUserSubscribed {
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
                            self.getPurchaseDetailsSubscription(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO), code: 0, isPPVEnabled: isPpvMonetizationEnabled, bulkDownload: bulkDownload, contentUuid: contentUuid, allowedLevel: allowedlevel)
                            return
                        }
                        else if isPpvMonetizationEnabled {
                            // For 3-level content to get ppv for season we should pass childuuid, as season is not mapped with ppv plans
                            if bulkDownload && allowedlevel == 3 {
                                self.callppvListApi(bulkDownload: bulkDownload, contentUuid: self.episodeContentList?.childContent?[0].rootParentUuid ?? contentUuid, allowedLevel: allowedlevel)
                            }
                            else {
                                self.callppvListApi(bulkDownload: bulkDownload, contentUuid: contentUuid)
                            }
                            return
                        }
                        else {
                            ProgressIndicator.shared.hide()
                            return
                        }
                    }
                    
                    Audio.shared.miniPlayerIsLoading = false
                } else if let _ = error {
                    Audio.shared.miniPlayerIsLoading = false
                    ProgressIndicator.shared.hide()
                }
            }
        }
    }
    
    //MARK: Get subscription data
    func getPurchaseDetailsSubscription(title:String, desc:String, code:Int, isPPVEnabled: Bool = false, bulkDownload: Bool = false, contentUuid: String = "", allowedLevel: Int = 0){

        ProgressIndicator.shared.show()
        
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
                    }
                    else {
                        SubscriptionService.shared.externalIds = []
                    }
                    
                    //MARK: Get ppv list
                    if isPPVEnabled {
                        // For 3-level content to get ppv for season we should pass childuuid, as season is not mapped with ppv plans
                        if bulkDownload && allowedLevel == 3 {
                            self.callppvListApi(bulkDownload: bulkDownload, contentUuid: self.episodeContentList?.childContent?[0].rootParentUuid ?? contentUuid, allowedLevel: allowedLevel)
                        }
                        else {
                            self.callppvListApi(bulkDownload: bulkDownload, contentUuid: contentUuid)
                        }
                    }
                    else {
                        ProgressIndicator.shared.hide()
                        Audio.shared.miniPlayerIsLoading = false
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
                    ProgressIndicator.shared.hide()
                    self.showPurchaseAlert(code: error.errorCode)
                }
            }
        }
    }
    
    //MARK: Get ppv data
    func callppvListApi(bulkDownload: Bool = false, contentUuid: String = "", allowedLevel: Int = 0) {
        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }

        let ppvPlanListInput : PpvPlanListInput!
        
        if bulkDownload {
            self.structureUuid = self.episodeContentList?.structureUuid ?? ""
            self.Isparent = (allowedLevel == 3) ? "1" : "1"
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: contentUuid, contentType: 1, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        else {
            if self.Isparent == "0" || self.Isparent == "" {
                ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
            } else{
                ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.rootParentUuid != "" ? self.rootParentUuid : self.childForDownload?.contentParentUuid ?? "", contentType: 2, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
            }
        }
        
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        
        ProgressIndicator.shared.show()
        
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                Audio.shared.miniPlayerIsLoading = false
                
                if let output = output {
                    ProgressIndicator.shared.hide()
                    
                    self.appD.unsubscribedPPVPlans.removeAll()
                    self.appD.subscribedPPVPlans.removeAll()
                    let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                    
                    if self.Isparent == "0" || self.Isparent == "" {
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
                
                    if self.Isparent == "1"{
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
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }else if parentUnsubPpvPlans!.count > 0 && self.structureUuid == ""{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: self.contentName, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }else if parentSubPpvPlans!.count > 0 && self.structureUuid == ""{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: self.contentName, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_show_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                            }
                            
                            if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_season_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                            }
                            
                            if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_season_sub"
                               
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! + "_season_sub" : "")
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
                                        
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    if targetName == "Samuh Bhutan" || targetName == "EKEflicks" || targetName == Target.Vicaflix{
                        
                        if self.appD.targetName == Target.Vicaflix{
                            
                            self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION_UNAVAILAVLE_TO_WATCH_VIDEO_VICAFLIX))
                            
                        }else{
                            
                            self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION_UNAVAILAVLE_TO_WATCH_VIDEO))
                            
                        }
                    }else{
                        self.sendTopaymentPage(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO), bulkdownload: bulkDownload)
                    }
        
                } else if let _ = error {
                    ProgressIndicator.shared.hide()
                }
            }
        }
    }
    
    //MARK: - Send To Payment Page
    func sendTopaymentPage(title:String, desc:String, bulkdownload: Bool = false){
        ProgressIndicator.shared.hide()
        self.showPaymentPageAlert = false
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        var purchaseButtonTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE)
        var btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
        
        if targetName != "Starrrt App" && targetName != "EKEflicks" && targetName != Target.Vicaflix{
            alertController.addAction(UIAlertAction(title: purchaseButtonTitle, style: .default, handler: { (alert: UIAlertAction!) in
                
                if self.isDownloadClicked &&  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                    self.sendToPaymentViewController?("afterClickDownload", bulkdownload)
                }
                else if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                    self.sendToPaymentViewController?("guestUser", bulkdownload)
                }
                
                self.appD.muvi_id = self.muvi_uniq_id
                self.appD.season_id = self.season_id
                self.appD.stream_unique_id = ""
                self.appD.contentName = self.contentName
                print("$$$ bulk payment 3")
                self.sendToPaymentViewController?("", bulkdownload)
            }))
        }
       
        let cancelAction = UIAlertAction(title: btnok, style: .cancel) {  UIAlertAction in
            NSLog("Cancel Pressed")
            self.showPaymentPageAlert = true
        }
        
        alertController.addAction(cancelAction)
        self.showPaymentAlertAction?(alertController)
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
    
    func actionAfterPayment(){
        if episodeContentList?.childContent?.count ?? 0 > 0 {
            self.appD.loginPlay = false
            ProgressIndicator.shared.show()
            self.isPPVSuncsFunc(contentUuid: self.muvi_uniq_id)
            return
        }
    }
}

extension MultipartViewModel {
    
    //MARK: Cancle Download Button
    func downloadContentVideo(allTypesChildList: ContentList, index: Int){
        
        self.isDownloadClicked = true
        self.appD.contentDownloadStatus = true
        self.appD.stream_uniq_id = allTypesChildList.contentUuid ?? ""
        self.appD.content_uniq_id = allTypesChildList.contentUuid ?? ""
        self.movie_stream_id = allTypesChildList.contentUuid ?? ""
        
        if allTypesChildList.contentAssetType == 2{
            self.childForDownload = allTypesChildList
            self.content_types_id = "\(allTypesChildList.contentAssetType ?? 0)"
        }
        else if allTypesChildList.contentAssetType == 6{
            self.childForDownload = allTypesChildList
            self.content_types_id = "\(allTypesChildList.contentAssetType ?? 0)"
        }
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        if self.isInternetAvailable{
            if defaults.string(forKey: "Keylogin") != nil  ||  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                
                if UserDefaults.standard.bool(forKey: "download_only_wifi") {
                    if self.currentConnectivityType == ConnectivityType.wifi {
                        afterCheckWifiDownload(allTypesChildList: allTypesChildList, index: index)
                    }
                    else{
                        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.WIFI_NOT_AVAILABLE), preferredStyle: .alert)
                        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default, handler: nil)
                        alertController.addAction(okAction)
                        self.showAlert?(alertController)
                    }
                }
                else{
                    afterCheckWifiDownload(allTypesChildList: allTypesChildList, index: index)
                }
            }
            else{
            //TODO: Need to navigate to login screen
                self.goToLoginPage?(true)
            }
        }
        else{
          self.noInternet?(true)
        }
        
    }
    
    func afterCheckWifiDownload(allTypesChildList: ContentList, index: Int){
        self.appD.stream_uniq_id = allTypesChildList.contentUuid ?? ""
        self.appD.content_uniq_id = allTypesChildList.contentUuid ?? ""
        self.movie_stream_id = allTypesChildList.contentUuid ?? ""
        
        CoreDataHelper.fetchDownloadModelsForUniqueId(with: self.movie_stream_id, parentUuid:  allTypesChildList.contentParentUuid ?? "") { downloaddata in
            if let currentDownloadData = downloaddata {
                self.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                if self.allTypesAudioChildList.count > 0 {
                    if allTypesChildList.contentUuid == allTypesChildList.rootParentUuid{
                        if self.appD.multipartUUIDDict.count >= 2{
                            self.appD.multipartUUIDDict[2] = allTypesChildList.contentUuid ?? ""
                        }else if self.appD.multipartUUIDDict.count == 1{
                            self.appD.multipartUUIDDict[1] = allTypesChildList.contentUuid ?? ""
                        }
                    }
                }
                
                self.muvi_uniq_id = allTypesChildList.contentUuid ?? ""
                self.movie_stream_id = allTypesChildList.contentUuid ?? ""
                
                self.aodContentIndex = index
                self.aodDownloadStatus = true
                self.getcontentDetailsDict(contentData: allTypesChildList)
                self.isPPVSuncsFunc(contentUuid: self.muvi_uniq_id, true)
            }
        }
        
//        if let currentDownloadData = CurrentDownloadEntity.fetchData(with: self.movie_stream_id){
//            cancelDownloadAction(data: currentDownloadData)
//        }
//        else{
//            if self.allTypesAudioChildList.count > 0 {
//                if allTypesChildList.contentUuid == allTypesChildList.rootParentUuid{
//                    if self.appD.multipartUUIDDict.count >= 2{
//                        self.appD.multipartUUIDDict[2] = allTypesChildList.contentUuid ?? ""
//                    }else if self.appD.multipartUUIDDict.count == 1{
//                        self.appD.multipartUUIDDict[1] = allTypesChildList.contentUuid ?? ""
//                    }
//                }
//            }
//            
//            self.muvi_uniq_id = allTypesChildList.contentUuid ?? ""
//            self.movie_stream_id = allTypesChildList.contentUuid ?? ""
//            
//            aodContentIndex = index
//            aodDownloadStatus = true
//            getcontentDetailsDict(contentData: allTypesChildList)
//            self.isPPVSuncsFunc(contentUuid: self.muvi_uniq_id, true)
//        }
    }
    
    func getcontentDetailsDict(contentData: ContentList) {
        //MARK: 3-level content
        if contentData.contentLevel == 2 {
            self.appD.multipartUUIDDict.removeAll()
            self.rootParentUuid = contentData.rootParentUuid ?? ""
            self.contentParentUuid = contentData.contentParentUuid ?? ""
            self.selectedContentUuid = contentData.contentUuid ?? ""
            self.structureUuid = contentData.structureUuid ?? ""
            self.Isparent = "1"
            self.contentLevel = 2
        }
        //MARK: 2-level content
        else if contentData.contentLevel == 1 {
            self.appD.multipartUUIDDict.removeAll()
            if contentData.rootParentUuid != nil {
                self.rootParentUuid = contentData.rootParentUuid ?? ""
            }
            else {
                self.rootParentUuid = contentData.contentParentUuid ?? ""
            }
            self.selectedContentUuid = contentData.contentUuid ?? ""
            self.structureUuid = contentData.structureUuid ?? ""
            self.Isparent = "1"
            self.contentLevel = 1
        }
        //MARK: Single part content
        else if contentData.contentLevel == 0 {
            self.appD.multipartUUIDDict.removeAll()
            self.selectedContentUuid = contentData.contentUuid ?? ""
            self.structureUuid = contentData.structureUuid ?? ""
            self.Isparent = "0"
            self.contentLevel = 0
        }
    }
    
    //MARK: Custom Alertcontroller for alert Popup
    func noContentAlertController(_ alertText: String, _ noContentText: String, _ btnOkText: String ) -> UIAlertController {
        let alertController = UIAlertController(title: alertText, message: noContentText, preferredStyle: .alert)
        let okAction = UIAlertAction(title: btnOkText, style: .default)
        alertController.addAction(okAction)
        return alertController
    }
    
    //MARK: - Check Download Content
    func checkDownloadContent(data: MuviPlayerModel){
        // Check if user is logged in as guest user then while clicking download button we will show a alert
        if  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil  {
            self.afterloginDownloadButtonClicked = false
            self.showAlertForSuccessPayment()
        } else {
            //Show Download POP Up Here
            if data.licenseUrl != "" && data.licenseUrl != nil {
                self.appD.videoDetailsModel.removeAll()
                self.appD.videoDetailsModel = M3U8Parser.parse(url: data.hls_url ?? "")
            } else {
                self.appD.videoDetailsModel.removeAll()
                self.appD.videoDetailsModel = data.videoResolution?.map({ (resolution) -> videoDetails in
                  return videoDetails(resolution: resolution.resolution ?? "", url: resolution.url ?? "")
                }) ?? [videoDetails]()
            }
            if self.appD.videoDetailsModel.count == 0{
                print("No resolutions found !!!")
                self.showToast?("No resolution")
                return
            }
            if self.appD.videoDetailsModel.count > 0 {
                //MARK: - Go Video Resolution Controller
                self.goToVideoResolutionController?(data,true)
            }
        }
    }
    
    //MARK: - Show Success Payment Alert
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
    
    //MARK:  - Audio Player Controller
    func playRelatedContentAudio(audioData: AudioPlayerModel){
        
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
        
        // ✅ Step 6: Set up current playing metadata
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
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
                let audioURL = audioData.getAudioURL()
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
 //               AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
 //               AudioPlayerManager.shared.pause()
            }
            
            Audio.shared.miniPlayerIsLoading = false
            let audioAdInfo = AudioAdInfo(preRoll: preroll, midRoll: midroll, postRoll: postroll)
            self.showAudioMiniView?(true, self.allQueueAudioContents[index], audioData, audioAdInfo)
        }
    }
    
    func downloadAudio(index: Int){
        let contentLavel = Utility.getContentLevel(structureUuid: self.childForDownload?.structureUuid ?? "")
        var downloadContent = ContentDetailsEntityModel()
        //3 - level content
        if contentLavel == 3{
            downloadContent.contentName = self.childForDownload?.contentName ?? ""
            downloadContent.parentName = ParentContentList?.contentName
            downloadContent.permalink = self.childForDownload?.contentUuid ?? ""
            downloadContent.contentLevel = contentLavel
            downloadContent.contentParentUuid = self.childForDownload?.contentParentUuid
            downloadContent.movieUniqueId = self.childForDownload?.contentUuid
            downloadContent.movieStreamUniqueId = self.childForDownload?.contentUuid
            downloadContent.parentPoster = self.parentPosterUrls != "" ? self.parentPosterUrls : self.ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.isParent = (self.childForDownload?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = ParentContentList?.contentDesc
            downloadContent.seasonName = self.seasonName
            downloadContent.childName = self.childForDownload?.contentName
            downloadContent.childPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.childForDownload?.contentDesc
            downloadContent.contentTypesId = "\(String(describing: self.childForDownload?.contentAssetType ?? 0))"
            downloadContent.seasonNumber = self.seasonNumber
            downloadContent.seasonPoster = self.seasonPoster
            downloadContent.episodeNumber = self.childForDownload?.contentUuid
            downloadContent.contentRootParentUuid = self.childForDownload?.rootParentUuid ?? ""
            downloadContent.structureUuid = self.childForDownload?.structureUuid
            downloadContent.maturityRating = "\(self.childForDownload?.maturityRating ?? 0)"
        }else{
            downloadContent.contentName = self.childForDownload?.contentName ?? ""
            downloadContent.parentName = ParentContentList?.contentName
            downloadContent.permalink = self.childForDownload?.contentUuid ?? ""
            downloadContent.contentLevel = contentLavel
            downloadContent.contentParentUuid = self.childForDownload?.contentParentUuid
            downloadContent.movieUniqueId = self.childForDownload?.contentUuid
            downloadContent.movieStreamUniqueId = self.childForDownload?.contentUuid
            downloadContent.parentPoster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.isParent = (self.childForDownload?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = ParentContentList?.contentDesc
            downloadContent.seasonName = ParentContentList?.contentName ?? ""
            downloadContent.childName = self.childForDownload?.contentName
            downloadContent.childPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.childForDownload?.contentDesc
            downloadContent.contentTypesId = "\(String(describing: self.childForDownload?.contentAssetType ?? 0))"
            downloadContent.seasonNumber = ParentContentList?.contentUuid ?? ""
            downloadContent.seasonPoster = ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.episodeNumber = self.childForDownload?.contentUuid
            downloadContent.contentRootParentUuid = self.childForDownload?.rootParentUuid ?? ""
            downloadContent.structureUuid = self.childForDownload?.structureUuid
            downloadContent.maturityRating = "\(self.childForDownload?.maturityRating ?? 0)"
        }
      
        downloadContent.uploadedUserType = self.childForDownload?.userType ?? ""
        downloadContent.contentCreatedBy = self.childForDownload?.contentCreatedBy ?? ""
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")

        guard let audioFileUrl = self.allTypesAudioChildList[index].audioDetails?.fileUrl,
              let audioURL = URL(string: audioFileUrl) else{
            print("Invalid URL")
            return
        }
        
        let size_txt = LanguageTranslation.shared.getLangString(key: LanguageKey.FILE_SIZE)
        let msg  = LanguageTranslation.shared.getLangString(key: LanguageKey.WANT_TO_DOWNLOAD)
        let yes = LanguageTranslation.shared.getLangString(key: LanguageKey.SAVE)
        let no = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL)
        
        MuviDownloadUtility.fetchContentLength(for: audioURL, completionHandler: { contentLength in
            
            let actualFileSize = Int64(contentLength) ?? 0
            if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message:  LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
                let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
                alertController.addAction(okButton)
                self.showAlert?(alertController)
                return
                
            }
            
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: audioFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: self.childForDownload?.audioDetails?.duration ?? "0:00", fileSize: contentLength)
            self.reloadTableView?(true)
            
        })

    }
    
    func downloadDocument(index: Int){
        let contentLavel = Utility.getContentLevel(structureUuid: self.childForDownload?.structureUuid ?? "")
        var downloadContent = ContentDetailsEntityModel()
        //3 - level content
        if contentLavel == 3{
            downloadContent.contentName = self.childForDownload?.contentName ?? ""
            downloadContent.parentName = ParentContentList?.contentName
            downloadContent.contentName = self.childForDownload?.contentName
            downloadContent.permalink = self.childForDownload?.contentUuid ?? ""
            downloadContent.contentLevel = contentLavel
            downloadContent.contentParentUuid = self.childForDownload?.contentParentUuid
            downloadContent.movieUniqueId = self.childForDownload?.contentUuid
            downloadContent.movieStreamUniqueId = self.childForDownload?.contentUuid
            downloadContent.parentPoster = self.parentPosterUrls != "" ? self.parentPosterUrls : self.ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.isParent = (self.childForDownload?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = ParentContentList?.contentDesc
            downloadContent.seasonName = self.seasonName
            downloadContent.childName = self.childForDownload?.contentName
            downloadContent.childPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.childForDownload?.contentDesc
            downloadContent.contentTypesId = "\(String(describing: self.childForDownload?.contentAssetType ?? 0))"
            downloadContent.seasonNumber = self.seasonNumber
            downloadContent.seasonPoster = self.seasonPoster
            downloadContent.episodeNumber = self.childForDownload?.contentUuid
            downloadContent.contentRootParentUuid = self.childForDownload?.rootParentUuid ?? ""
            downloadContent.addToQueue = true
            downloadContent.bulkDownload = "false"
            downloadContent.uploadedUserType = self.childForDownload?.userType ?? ""
            downloadContent.contentCreatedBy = self.childForDownload?.contentCreatedBy ?? ""
        }else{
            downloadContent.contentName = self.childForDownload?.contentName ?? ""
            downloadContent.parentName = ParentContentList?.contentName
            downloadContent.contentName = self.childForDownload?.contentName
            downloadContent.permalink = self.childForDownload?.contentUuid ?? ""
            downloadContent.contentLevel = contentLavel
            downloadContent.contentParentUuid = self.childForDownload?.contentParentUuid
            downloadContent.movieUniqueId = self.childForDownload?.contentUuid
            downloadContent.movieStreamUniqueId = self.childForDownload?.contentUuid
            downloadContent.parentPoster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.isParent = (self.childForDownload?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = ParentContentList?.contentDesc
            downloadContent.seasonName = ParentContentList?.contentName ?? ""
            downloadContent.childName = self.childForDownload?.contentName
            downloadContent.childPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.childForDownload?.contentDesc
            downloadContent.contentTypesId = "\(String(describing: self.childForDownload?.contentAssetType ?? 0))"
            downloadContent.seasonNumber = ParentContentList?.contentUuid ?? ""
            downloadContent.seasonPoster = ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.episodeNumber = self.childForDownload?.contentUuid
            downloadContent.contentRootParentUuid = self.childForDownload?.rootParentUuid ?? ""
            downloadContent.addToQueue = true
            downloadContent.bulkDownload = "false"
            downloadContent.uploadedUserType = self.childForDownload?.userType ?? ""
            downloadContent.contentCreatedBy = self.childForDownload?.contentCreatedBy ?? ""
        }
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")

        guard let docFileUrl = self.allTypesDocumentChildList[index].documentDetails?.fileUrl,
              let docUrl = URL(string: docFileUrl) else{
            print("Invalid URL")
            return
        }
        
        MuviDownloadUtility.fetchContentLength(for: docUrl, completionHandler: { contentLength in
            
            let actualFileSize = Int64(contentLength) ?? 0
            if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message:  LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
                let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
                alertController.addAction(okButton)
                self.showAlert?(alertController)
                return
                
            }

            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: docFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: "0:00", fileSize: contentLength)
            self.reloadTableView?(true)
            
        })

    }

}

extension MultipartViewModel {
    func getPlayerResumeStatus( _ contentID: String, _ parentID: String, _ isParent: Int, _ isPlaylist: Int, completion: @escaping (Bool, String?) -> Void){
        if Reachability.isConnectedToNetwork() {
            ProgressIndicator.shared.show()
            ApiGateway.shared.getResumeStatus(contentID, parentID, isParent, isPlaylist, false) { (output, error) in
                ProgressIndicator.shared.hide()
                if let data = output {
                    self.resumeData = data.data
                    completion(true, nil)
                } else {
                    let errorMessage = error?.localizedDescription ?? "Unknown error"
                    self.showToastMessage?(errorMessage)
                    completion(false, errorMessage)
                }
            }
        } else {
            self.noInternet?(true)
            completion(false, "No internet connection")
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
        
        self.showProgressIndicator?(true)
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
            self.showProgressIndicator?(false)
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
    
    func getAllSeasonChildListDataTask(parentUuid: String, completion: @escaping (Bool, [ContentList]) -> Void){
        guard !parentUuid.isEmpty else {
            completion(false, [])
            return
        }
        
        guard Reachability.isConnectedToNetwork() else {
            self.noInternet?(true)
            completion(false, [])
            return
        }
        
        self.showProgressIndicator?(true)
        var allChildContent: [ContentList] = []
        let dispatchGroup = DispatchGroup()
        var totalCount = 0
        var fetchedPages = Set<Int>()
        
        func fetchPage(page: Int) {
            guard !fetchedPages.contains(page) else {
                return
            }
            fetchedPages.insert(page)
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
                } else {
                    print("⚠️ Page \(page) returned empty child list")
                }
                
                if totalCount == 0, let fetchedTotalCount = output?.childList?.pageInfo?.totalCount {
                    totalCount = fetchedTotalCount
                }
                // Fetch next page only if needed
                if allChildContent.count < totalCount {
                    fetchPage(page: page + 1)
                }
            }
        }
        
        // Start fetching from page 1
        fetchPage(page: 1)
        
        dispatchGroup.notify(queue: .main) {
            self.showProgressIndicator?(false)
            print("✅ Successfully fetched \(allChildContent.count) contents.")
            completion(true, allChildContent)
        }
    }
    
    
    func getAllSeasonEpisodesListDataTask(parentUuid: String, completion: @escaping (Bool, [ContentList], ParentContentList?) -> Void){
        guard !parentUuid.isEmpty else {
            completion(false, [], nil)
            return
        }
        
        guard Reachability.isConnectedToNetwork() else {
            self.noInternet?(true)
            completion(false, [], nil)
            return
        }
        
        self.showProgressIndicator?(true)
        var seasonDetailsList: ParentContentList?
        var allChildContent: [ContentList] = []
        let dispatchGroup = DispatchGroup()
        var totalCount = 0
        var fetchedPages = Set<Int>()
        
        func fetchPage(page: Int) {
            guard !fetchedPages.contains(page) else {
                return
            }
            fetchedPages.insert(page)
            dispatchGroup.enter()
            ApiGateway.shared.getAllChildContentList(parentUuid: parentUuid, page: page) { output, response, currentPage, error in
                
                defer { dispatchGroup.leave() }
                if let error = error {
                    print("❌ API Error on page \(page): \(error.localizedDescription)")
                    return
                }
                
                if let output = output, let seasonList =  output.childList?.childList, let childList = output.childList?.childList?.childContent {
                    print("✅ Page \(page) fetched with \(childList.count) contents")
                    seasonDetailsList = seasonList
                    allChildContent.append(contentsOf: childList)
                } else {
                    print("⚠️ Page \(page) returned empty child list")
                }
                
                if totalCount == 0, let fetchedTotalCount = output?.childList?.pageInfo?.totalCount {
                    totalCount = fetchedTotalCount
                }
                // Fetch next page only if needed
                if allChildContent.count < totalCount {
                    fetchPage(page: page + 1)
                }
            }
        }
        
        // Start fetching from page 1
        fetchPage(page: 1)
        
        dispatchGroup.notify(queue: .main) {
            self.showProgressIndicator?(false)
            print("✅ Successfully fetched \(allChildContent.count) contents.")
            completion(true, allChildContent, seasonDetailsList)
        }
    }
    
    
    
    func getAllPlaylistDataTask(playlistUuid: String, completion: @escaping (Bool, [ContentList]) -> Void){
        guard !playlistUuid.isEmpty else {
            completion(false, [])
            return
        }
        guard Reachability.isConnectedToNetwork() else {
            self.noInternet?(true)
            completion(false, [])
            return
        }
        self.showProgressIndicator?(true)
        ApiGateway.shared.getPlayListContentsList(playListUuid: playlistUuid, page: 1, perPage: 50, accountType: 1) { output, error in
            DispatchQueue.main.async {
                self.showProgressIndicator?(false)
                if let output = output {
                    if let playlistData = output.data?.contentList?.contentList?.first?.playlistContentList {
                        self.playListArray = playlistData
                        print("Playlist Data Count :::::::: \(playlistData.count)")
                        if let contentListData = output.data?.contentList?.contentList {
                          self.playListDetails = contentListData
                          self.playlistUuid = self.playListDetails[0].contentUuid ?? ""
                        }
                        completion(true, playlistData)
                        return
                    }
                    completion(false, [])
                } else if let _ = error {
                    completion(false, [])
                }
            }
        }
    }
    
    //MARK: Get Parent Details
    func getParentDetails(permalink: String){
        if Reachability.isConnectedToNetwork() == true {
            if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + (permalink)) {
                if let chldListResponse = CacheController.shared.getAllChildContentListCacheData(parentUuid: permalink) {
                    self.reloadingChildDetails(allChildOutput: chldListResponse, isFromCache: true, isParent: true)
                }
            }
            
            ApiGateway.shared.getAllChildContentList(parentUuid: permalink, page: 1) { output, response, currentPage, error in
                if let output = output {
                    self.reloadingChildDetails(allChildOutput: output, isFromCache: false, isParent: true)
                }
            }
        }
    }
    
    // For Search VC
    func setChildDataForDownload(data: ContentList) {
        self.childForDownload = data
    }
}

//MARK: - Download
extension MultipartViewModel {
    
    func checkDownloadContent(data: MuviPlayerModel, isBulkDownload: Bool = false, index: Int = 0, childdata: ContentDetailsEntityModel? = nil) {
        // Check if user is logged in as guest user then while clicking download button we will show a alert
        if  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil  {
            self.afterloginDownloadButtonClicked = false
            self.showAlertForSuccessPayment()
        }
        else {
            var resolutionvideodata = [videoDetails]()
        
            if data.licenseUrl != "" {
                resolutionvideodata = M3U8Parser.parse(url: data.hls_url ?? "")
            } else {
                resolutionvideodata = data.videoResolution?.map({ (resolution) -> videoDetails in
                    return videoDetails(resolution: resolution.resolution ?? "", url: resolution.url ?? "")
                }) ?? [videoDetails]()
            }
            
            //MARK: Get download quality from setting & preference
            if isBulkDownload {
                let downloadQuality = BulkDownloadSingleton.shared.getDownloadQualityForChild(videodetails: resolutionvideodata)
                if (downloadQuality.1 != nil) {
                    self.downloadVideo(resolution: downloadQuality.1!, videoData: data, isBulkDownload: isBulkDownload, index: index, downloaddata: childdata, videotype: "" )
                    return
                }
            }
            else {
                let downloadQuality = BulkDownloadSingleton.shared.getDownloadQualityForChild(videodetails: resolutionvideodata)
                if downloadQuality.0 == true {
                    self.downloadVideo(resolution: downloadQuality.1!, videoData: data, isBulkDownload: isBulkDownload, index: index, videotype: "")
                }
                else {
                    if self.appD.videoDetailsModel.count > 0 {
                        DispatchQueue.main.async {
                            //Go Video Resolution Controller
                            self.goToVideoResolutionController?(data,true)
                        }
                    }
                    else {
                        DispatchQueue.main.async {
                            self.showToast?("No resolution")
                        }
                        return
                    }
                }
            }
        }
    }
    
    //MARK: Download Video
    func downloadVideo(resolution: videoDetails, videoData: MuviPlayerModel, isBulkDownload: Bool = false, index: Int = 0, downloaddata: ContentDetailsEntityModel? = nil, childdownloaddata: ContentList? = nil, parentdata: ParentContentList? = nil, seasonName: String? = "", seasonNumber: String? = "", seasonPoster: String? = "", videotype: String = "") {
       
        let contentLavel = Utility.getContentLevel(structureUuid: childdownloaddata?.structureUuid ?? "")
        var downloadContent = ContentDetailsEntityModel()
        
        // From bulk download async task
        if isBulkDownload && downloaddata != nil {
            downloadContent.contentName = downloaddata?.contentName ?? ""
            downloadContent.parentName = downloaddata?.parentName
            downloadContent.permalink = downloaddata?.permalink
            downloadContent.contentLevel = downloaddata?.contentLevel
            downloadContent.contentParentUuid = downloaddata?.contentParentUuid
            downloadContent.movieUniqueId = downloaddata?.movieUniqueId
            downloadContent.movieStreamUniqueId = downloaddata?.movieUniqueId
            downloadContent.parentPoster = downloaddata?.parentPoster
            downloadContent.isParent = (downloaddata?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = downloaddata?.chromeCastPoster
            downloadContent.parentBanner = downloaddata?.parentBanner
            downloadContent.parentStory = downloaddata?.parentStory
            downloadContent.seasonName = downloaddata?.seasonName
            downloadContent.childName = downloaddata?.childName
            downloadContent.childPoster = downloaddata?.childPoster
            downloadContent.childStory = downloaddata?.childStory
            downloadContent.contentTypesId = downloaddata?.contentTypesId
            downloadContent.seasonNumber = downloaddata?.seasonNumber
            downloadContent.seasonPoster = downloaddata?.seasonPoster
            downloadContent.episodeNumber = downloaddata?.episodeNumber
            downloadContent.contentRootParentUuid = downloaddata?.contentRootParentUuid
            downloadContent.structureUuid = downloaddata?.structureUuid
            downloadContent.maturityRating = downloaddata?.maturityRating
            downloadContent.addToQueue = true
            downloadContent.bulkDownload = "false"
            downloadContent.duration = self.childForDownload?.videoDetails?.duration ?? "0:00"
            downloadContent.uploadedUserType = downloaddata?.uploadedUserType ?? ""
            downloadContent.contentCreatedBy = downloaddata?.contentCreatedBy ?? ""
        }
        else {
            downloadContent.contentName = childdownloaddata?.contentName ?? ""
            downloadContent.parentName = parentdata?.contentName
            downloadContent.permalink = childdownloaddata?.contentUuid
            downloadContent.contentLevel = contentLavel
            downloadContent.contentParentUuid = childdownloaddata?.contentParentUuid
            downloadContent.movieUniqueId = childdownloaddata?.contentUuid
            downloadContent.movieStreamUniqueId = childdownloaddata?.contentUuid
            downloadContent.parentPoster = parentdata?.posters?.mobileApps?[0].fileUrl
            downloadContent.isParent = (childdownloaddata?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = childdownloaddata?.posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = parentdata?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = parentdata?.contentDesc
            downloadContent.childName = childdownloaddata?.contentName
            downloadContent.childPoster = childdownloaddata?.posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = childdownloaddata?.contentDesc
            downloadContent.contentTypesId = "\(String(describing: childdownloaddata?.contentAssetType ?? 0))"
            downloadContent.episodeNumber = childdownloaddata?.contentUuid
            downloadContent.contentRootParentUuid = childdownloaddata?.rootParentUuid ?? ""
            downloadContent.bulkDownload = "false"
            downloadContent.addToQueue = true
            downloadContent.duration = self.childForDownload?.videoDetails?.duration ?? "0:00"
            downloadContent.uploadedUserType = childdownloaddata?.userType ?? ""
            downloadContent.contentCreatedBy = childdownloaddata?.contentCreatedBy ?? ""
          
            if contentLavel == 3{
                downloadContent.seasonName = seasonName
                downloadContent.seasonNumber = seasonNumber
                downloadContent.seasonPoster = seasonPoster
            }
            else {
                downloadContent.seasonName = parentdata?.contentName ?? ""
                downloadContent.seasonNumber = parentdata?.contentUuid ?? ""
                downloadContent.seasonPoster = parentdata?.posters?.mobileApps?[0].fileUrl
            }
        }
        
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        
        self.bulkdownload.insertUpdateModels(status: "1", parentUUID: downloadContent.contentParentUuid ?? "", contentUUID: downloadContent.movieStreamUniqueId ?? "")
        
        let subTitleData = videoData.subtitleData?.map({ (subtitle) -> SubtitleDetailsEntityModel in
            let currentSubtitle = SubtitleDetailsEntityModel(movieStreamUniqueId: childdownloaddata?.contentUuid ?? "", subtitleName: subtitle.subtitleName ?? "", subtitleLangCode: subtitle.languageCode ?? "", subtitleURL: subtitle.subtitleUrl ?? "", languageType: subtitle.languageType ?? "")
            return currentSubtitle
        }) ?? [SubtitleDetailsEntityModel]()
        
        let actualFileSize = Int64(resolution.videoSize) ?? 0
        if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
            let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
            let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
            alertController.addAction(okButton)
            self.showAlert?(alertController)
            return
            
        }
        
        if !isBulkDownload {
             self.downloadButton.status = .intermediate
        }
        
        if videotype == "hls" {
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: videoData.hls_url ?? "", subtitleData: subTitleData, videoDuration: childdownloaddata?.videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "", bandwidth: resolution.bandWidth)
        }
        else {
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: resolution.url, subtitleData: subTitleData, videoDuration: childdownloaddata?.videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "", bandwidth: resolution.bandWidth)
        }
    }
    
    //MARK: Download Audio
    func downloadAudio(index: Int, frombulkdownload: Bool = false, childIndex: Int = 0, downloaddata: ContentDetailsEntityModel? = nil, childdownloaddata: ContentList? = nil, parentdata: ParentContentList? = nil, seasonName: String? = "", seasonNumber: String? = "", seasonPoster: String? = "", contentLevel: Int = 0, audioDetails: AudioPlayerModel? = nil) {
        
        let contentLavel = Utility.getContentLevel(structureUuid: childdownloaddata?.structureUuid ?? "")
        var downloadContent = ContentDetailsEntityModel()
        let downloadAudioUrl = audioDetails?.audioUrl ?? ""
       
        // From bulk download async task
        if frombulkdownload {
            downloadContent.contentName = downloaddata?.contentName ?? ""
            downloadContent.parentName = downloaddata?.parentName
            downloadContent.permalink = downloaddata?.permalink
            downloadContent.contentLevel = downloaddata?.contentLevel
            downloadContent.contentParentUuid = downloaddata?.contentParentUuid ?? ""
            downloadContent.movieUniqueId = downloaddata?.movieUniqueId
            downloadContent.movieStreamUniqueId = downloaddata?.movieStreamUniqueId
            downloadContent.parentPoster = downloaddata?.parentPoster
            downloadContent.isParent = (downloaddata?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = downloaddata?.chromeCastPoster
            downloadContent.parentBanner = downloaddata?.parentBanner
            downloadContent.parentStory = downloaddata?.parentStory
            downloadContent.seasonName = downloaddata?.seasonName
            downloadContent.childName = downloaddata?.childName
            downloadContent.childPoster = downloaddata?.childPoster
            downloadContent.childStory = downloaddata?.childStory
            downloadContent.contentTypesId = downloaddata?.contentTypesId
            downloadContent.seasonNumber = downloaddata?.seasonNumber
            downloadContent.seasonPoster = downloaddata?.seasonPoster
            downloadContent.episodeNumber = downloaddata?.episodeNumber
            downloadContent.contentRootParentUuid = downloaddata?.contentRootParentUuid
            downloadContent.bulkDownload = "false"
            downloadContent.structureUuid = downloaddata?.structureUuid
            downloadContent.maturityRating = downloaddata?.maturityRating
            downloadContent.addToQueue = true
            downloadContent.duration = self.childForDownload?.audioDetails?.duration ?? "0:00"
            downloadContent.uploadedUserType = downloaddata?.uploadedUserType ?? ""
            downloadContent.contentCreatedBy = downloaddata?.contentCreatedBy ?? ""
        }
        else {
            downloadContent.contentName = childdownloaddata?.contentName ?? ""
            downloadContent.permalink = childdownloaddata?.contentUuid ?? ""
            downloadContent.contentLevel = contentLavel
            downloadContent.contentParentUuid = childdownloaddata?.contentParentUuid ?? ""
            downloadContent.movieUniqueId = childdownloaddata?.contentUuid
            downloadContent.movieStreamUniqueId = childdownloaddata?.contentUuid
            downloadContent.isParent = (childdownloaddata?.contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = childdownloaddata?.posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = parentdata?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = parentdata?.contentDesc
            downloadContent.childName = childdownloaddata?.contentName
            downloadContent.childPoster = childdownloaddata?.posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = childdownloaddata?.contentDesc
            downloadContent.contentTypesId = "\(String(describing: childdownloaddata?.contentAssetType ?? 0))"
            downloadContent.episodeNumber = childdownloaddata?.contentUuid
            downloadContent.contentRootParentUuid = childdownloaddata?.rootParentUuid ?? ""
            downloadContent.structureUuid = childdownloaddata?.structureUuid
            downloadContent.maturityRating = "\(childdownloaddata?.maturityRating ?? 0)"
            downloadContent.addToQueue = true
            downloadContent.bulkDownload = "false"
            downloadContent.duration = self.childForDownload?.audioDetails?.duration ?? "0:00"
            downloadContent.uploadedUserType = childdownloaddata?.userType ?? ""
            downloadContent.contentCreatedBy = childdownloaddata?.contentCreatedBy ?? ""
          
            if contentLavel == 3{
                let downloadParentUUID = childdownloaddata?.contentParentUuid
                var downloadSeasonName = self.seasonName
                var downloadSeasonPoster = self.seasonPoster
                
                if let match = parentdata?.childContent?.first(where: { $0.contentUuid == downloadParentUUID }) {
                    downloadSeasonName = match.contentName ?? ""
                    downloadSeasonPoster = match.posters?.mobileApps?[0].fileUrl ?? ""
                }
                
                downloadContent.parentName = (childdownloaddata?.contentAssetType == 2) ? self.aodChildParentName : parentdata?.contentName
                downloadContent.parentPoster = self.parentPosterUrls != "" ? self.parentPosterUrls : parentdata?.posters?.mobileApps?[0].fileUrl
                downloadContent.seasonName = downloadSeasonName
                downloadContent.seasonNumber = downloadParentUUID
                downloadContent.seasonPoster = downloadSeasonPoster
            }
            else {
                downloadContent.parentName = parentdata?.contentName
                downloadContent.parentPoster = parentdata?.posters?.mobileApps?[0].fileUrl
                downloadContent.seasonName = parentdata?.contentName ?? ""
                downloadContent.seasonNumber = parentdata?.contentUuid ?? ""
                downloadContent.seasonPoster = parentdata?.posters?.mobileApps?[0].fileUrl
            }
        }
        
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        
        self.bulkdownload.insertUpdateModels(status: "1", parentUUID: downloadContent.contentParentUuid ?? "", contentUUID: downloadContent.movieUniqueId ?? "")

        var audioFileUrl = ""
        audioFileUrl = downloadAudioUrl
    
        guard let audioURL = URL(string: audioFileUrl) else{
             print("Invalid URL")
             return
        }
            
        if !frombulkdownload {
            self.downloadButton.status = .intermediate
        }
        
        MuviDownloadUtility.fetchContentLength(for: audioURL, completionHandler: { contentLength in
            let actualFileSize = Int64(contentLength) ?? 0
            if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message:  LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
                let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
                alertController.addAction(okButton)
                self.showAlert?(alertController)
                return
            }
            
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: audioFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: self.childForDownload?.audioDetails?.duration ?? "0:00", fileSize: contentLength)
            
            if !frombulkdownload {
                self.reloadTableView?(true)
            }
        })
    }
    
    //MARK: Download Playlist Video
    func downloadPlaylistVideo(resolution: videoDetails, videoData: MuviPlayerModel, isBulkDownload: Bool = false, index: Int = 0, downloaddata: ContentDetailsEntityModel? = nil, childdownloaddata: ContentList? = nil, parentdata: ParentContentList? = nil, videotype: String = "", fromPaymentVC: Bool = false) {
       
        var downloadContent = ContentDetailsEntityModel()
        downloadContent.contentName = downloaddata?.contentName
        downloadContent.parentName = downloaddata?.parentName
        downloadContent.permalink = downloaddata?.permalink
        downloadContent.contentLevel = downloaddata?.contentLevel
        downloadContent.contentParentUuid = downloaddata?.contentParentUuid
        downloadContent.movieUniqueId = downloaddata?.movieUniqueId
        downloadContent.movieStreamUniqueId = downloaddata?.movieUniqueId
        downloadContent.parentPoster = downloaddata?.parentPoster
        downloadContent.isParent = (downloaddata?.contentLevel?.stringValue == "1") ? "2": "1"
        downloadContent.chromeCastPoster = downloaddata?.chromeCastPoster
        downloadContent.parentBanner = downloaddata?.parentBanner
        downloadContent.parentStory = downloaddata?.parentStory
        downloadContent.seasonName = downloaddata?.seasonName
        downloadContent.childName = downloaddata?.childName
        downloadContent.childPoster = downloaddata?.childPoster
        downloadContent.childStory = downloaddata?.childStory
        downloadContent.contentTypesId = downloaddata?.contentTypesId
        downloadContent.seasonNumber = downloaddata?.seasonNumber
        downloadContent.seasonPoster = downloaddata?.seasonPoster
        downloadContent.episodeNumber = downloaddata?.episodeNumber
        downloadContent.contentRootParentUuid = downloaddata?.contentRootParentUuid
        downloadContent.structureUuid = downloaddata?.structureUuid
        downloadContent.maturityRating = downloaddata?.maturityRating
        downloadContent.addToQueue = true
        downloadContent.bulkDownload = "false"
        downloadContent.isAdminPlaylist = downloaddata?.isAdminPlaylist
        downloadContent.isUserPlaylist = downloaddata?.isUserPlaylist
        downloadContent.duration =  childdownloaddata?.videoDetails?.duration ?? "00:00"
        downloadContent.uploadedUserType = downloaddata?.uploadedUserType
        downloadContent.contentCreatedBy = downloaddata?.contentCreatedBy
      
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        
      self.bulkdownload.insertUpdateModels(status: "1", parentUUID: downloadContent.contentParentUuid ?? "", contentUUID: downloadContent.movieUniqueId ?? "")
      
        let subTitleData = videoData.subtitleData?.map({ (subtitle) -> SubtitleDetailsEntityModel in
            let currentSubtitle = SubtitleDetailsEntityModel(movieStreamUniqueId: childdownloaddata?.contentUuid ?? "", subtitleName: subtitle.subtitleName ?? "", subtitleLangCode: subtitle.languageCode ?? "", subtitleURL: subtitle.subtitleUrl ?? "", languageType: subtitle.languageType ?? "")
            return currentSubtitle
        }) ?? [SubtitleDetailsEntityModel]()
        
        let actualFileSize = Int64(resolution.videoSize) ?? 0
        if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
            let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
            let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
            alertController.addAction(okButton)
            self.showAlert?(alertController)
            return
            
        }
        
        if !isBulkDownload {
            if downloadContent.isAdminPlaylist == true {
                self.downloadButton.status = .intermediate
                if fromPaymentVC {
                    self.updateDownloadUI?( downloadContent.movieUniqueId ?? "", true)
                }
            }
            else {
                DispatchQueue.main.async {
                    self.downloadButtons[downloadContent.movieUniqueId ?? ""]?.status = .intermediate
                }
            }
        }
        else {
            DispatchQueue.main.async {
                //self.downloadButtons[downloadContent.movieUniqueId ?? ""]?.status = .intermediate
            }
        }
          
        if videotype == "hls" {
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: videoData.hls_url ?? "", subtitleData: subTitleData, videoDuration: childdownloaddata?.videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "", bandwidth: resolution.bandWidth)
        }
        else {
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: resolution.url, subtitleData: subTitleData, videoDuration: childdownloaddata?.videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "", bandwidth: resolution.bandWidth)
        }
    }
    
    //MARK: Download Playlist Audio
    func downloadPlaylistAudio(index: Int, frombulkdownload: Bool = false, childIndex: Int = 0, downloaddata: ContentDetailsEntityModel? = nil, childdownloaddata: ContentList? = nil, parentdata: ParentContentList? = nil, seasonName: String? = "", seasonNumber: String? = "", seasonPoster: String? = "", contentLevel: Int = 0, audioDetails: AudioPlayerModel? = nil) {
        
        var downloadContent = ContentDetailsEntityModel()
        downloadContent.contentName = downloaddata?.contentName
        downloadContent.parentName = downloaddata?.parentName
        downloadContent.permalink = downloaddata?.permalink
        downloadContent.contentLevel = downloaddata?.contentLevel
        downloadContent.contentParentUuid = downloaddata?.contentParentUuid
        downloadContent.movieUniqueId = downloaddata?.movieUniqueId
        downloadContent.movieStreamUniqueId = downloaddata?.movieUniqueId
        downloadContent.parentPoster = downloaddata?.parentPoster
        downloadContent.isParent = (downloaddata?.contentLevel?.stringValue == "1") ? "2": "1"
        downloadContent.chromeCastPoster = downloaddata?.chromeCastPoster
        downloadContent.parentBanner = downloaddata?.parentBanner
        downloadContent.parentStory = downloaddata?.parentStory
        downloadContent.seasonName = downloaddata?.seasonName
        downloadContent.childName = downloaddata?.childName
        downloadContent.childPoster = downloaddata?.childPoster
        downloadContent.childStory = downloaddata?.childStory
        downloadContent.contentTypesId = downloaddata?.contentTypesId
        downloadContent.seasonNumber = downloaddata?.seasonNumber
        downloadContent.seasonPoster = downloaddata?.seasonPoster
        downloadContent.episodeNumber = downloaddata?.episodeNumber
        downloadContent.contentRootParentUuid = downloaddata?.contentRootParentUuid
        downloadContent.structureUuid = downloaddata?.structureUuid
        downloadContent.maturityRating = downloaddata?.maturityRating
        downloadContent.castDetails = downloaddata?.castDetails
        downloadContent.addToQueue = true
        downloadContent.bulkDownload = "false"
        downloadContent.isAdminPlaylist = downloaddata?.isAdminPlaylist
        downloadContent.isUserPlaylist = downloaddata?.isUserPlaylist
        downloadContent.duration =  childdownloaddata?.audioDetails?.duration ?? "00:00"
        downloadContent.uploadedUserType = downloaddata?.uploadedUserType
        downloadContent.contentCreatedBy = downloaddata?.contentCreatedBy
      
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        
        self.bulkdownload.insertUpdateModels(status: "1", parentUUID: downloadContent.contentParentUuid ?? "", contentUUID: downloadContent.movieUniqueId ?? "")
        let audioFileUrl = audioDetails?.audioUrl ?? ""
    
        guard let audioURL = URL(string: audioFileUrl) else{
             print("Invalid URL")
             return
        }
            
        if !frombulkdownload {
            DispatchQueue.main.async {
                ///self.downloadButton.status = .intermediate
                self.downloadButtons[downloadContent.movieUniqueId ?? ""]?.status = .intermediate
            }
        }
        else {
            DispatchQueue.main.async {
                self.downloadButtons[downloadContent.movieUniqueId ?? ""]?.status = .intermediate
            }
        }
        
        MuviDownloadUtility.fetchContentLength(for: audioURL, completionHandler: { contentLength in
            let actualFileSize = Int64(contentLength) ?? 0
            if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message:  LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
                let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
                alertController.addAction(okButton)
                self.showAlert?(alertController)
                return
            }
         
          MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: audioFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: childdownloaddata?.audioDetails?.duration ?? "0:00", fileSize: contentLength)
            
            if !frombulkdownload {
                //self.reloadTableView?(true)
            }
        })
    }
    
    //MARK: Cancel Download
    func cancelDownloadAction(data: CurrentDownloadEntityModel){
        let currentDownloadStatus = data.downloadStatus ?? DownloadStatus.pending
        if currentDownloadStatus == DownloadStatus.downloading{
            MuviDownloadManager.shared.cancelDownload()
        }
        
        CoreDataHelper.deleteDownloadModel(data) {
            CoreDataHelper.fetchVideoForUniqueId(with: data.contentDetails?.movieStreamUniqueId ?? "", parentUuid: data.contentDetails?.contentParentUuid ?? "") { videodata in
                if let currentVideoEntity = videodata {
                    CoreDataHelper.deleteVideoModel(currentVideoEntity) {
                        self.reloadTableView?(true)
                    }
                }
            }
        }
    }
}
