//
//  ContentDetailsSinglePartViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK
import Dispatch


class ContentDetailsSinglePartViewModel {
    var poster:String!
    var season_id:String! = "0"
    var searchComeing:String! = ""
    var trailerUrl:String!
    var played_length:String = ""
    var parentUniqueId = ""
    var isDownloadClicked = false
    var name = ""
    var story: String?
    var videoDurations:String?
    var content_types_id:String = "1"
    var isResume = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    var dataAarray: [ContentList] = [ContentList]()
    var addOnArray : [AddOnList] = [AddOnList]()
    var videoData: MuviPlayerModel?
    var trailerData: MuviPlayerModel?
    var PPVData: PPVCheckModel?
    var licenseUrl:String!
    var isPPV:Bool = false
    var movieUrl:String!
    var muvi_uniq_id:String!
    var movie_stream_uniq_id:String!
    var movieUrls:String!
    var afterloginDownloadButtonClicked = false
    var downloadButton: MuviDownloadButton!
    var actualUrl:URL!
    var playTraier:String!
    var isComingFromOffline = false
    var is_offline:Int!
    var parentPosterUrls = ""
    var parentName = ""
    var Isparent = ""
    var seasonName = ""
    var seasonPoster = ""
    var seasonNumber = ""
    var structureUuid = ""
    var showPaymentPageAlert = true
    var isUserSubscribed: Bool?
    var video_type:String = ""
    var isAuthorized = 0
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var parentPosterUrl = ""
    var relatedcontent_array_Vod =  [RelatedContentList]()
    var noInternetView : NoInternetConnectionView!
    var isInternetAvailable: Bool = false
    var endChildName:String = ""
    var endChildPoster:String = ""
    var endChildBanner: String = ""
    var allQueueAudioContents: [ContentList] = [ContentList]()
    var isRelatedChildClicked: Bool = false
    var categoryUUIDs: [String] = []
    
    //Audio Content
    var audioCastName : String = ""

    //Cache Data
    var isCachedData : Bool = false
    
    var addOnTapped = false
  
    var isMeetingLive = false
    var isContentLive = false
    var isMeetingAvailable = false
    var showRemindmeButton = false
    var eventStartDateTime = ""
    var eventEndDateTime = ""
    var isReminderSet = false
    var meetingUuid = ""
    
    //Call Back Functions
    var setContentListResponse: ((ContentListOutputResponse)->())?
    var setInvalidContentError: ((Bool)-> ())?
    var setNoDataError: ((Bool) -> ())?
    var isCacheDataShowing: ((Bool)-> ())?
    var reloadTableView: ((Bool)-> ())?
    var tableViewIsHidden: ((Bool)-> ())?
    var setRelatedContentData: ((RelatedContentOutputResponse)-> ())?
    var playAddOnContent: (([AddOnList]) -> ())?
    var setAddOnContentData: ((Bool) -> ())?
    var setRelatedContentCellSize: ((String)-> ())?
    var userInteractionTable: ((Bool)-> ())?
    var showProgressIndicator: ((Bool)-> ())?
    var hideProgressIndicator: ((Bool)-> ())?
    var gotoYoutubePlayer: ((Bool) -> ())?
    var gotoHtmlPlayer: ((Bool) -> ())?
    var gotoPlayerViewController: ((Bool,MuviPlayerModel,Int) -> ())?
    var playerViewControllerForVideo: ((MuviPlayerModel)-> ())?
    var showAlert: ((UIAlertController) -> ())?
    var noInternet: ((Bool) -> ())?
    var showToastMessage: ((String)->())?
    var goToLoginPage: ((Bool) -> ())?
    var showDeafultAlert: ((String)-> ())?
    var sendToPaymentViewController: ((String)-> ())?
    var showPaymentAlertAction: ((UIAlertController)-> ())?
    var goToVideoResolutionController: ((MuviPlayerModel,Bool)-> ())?
    var showShimmerEffict: ((Bool)-> ())?
    var showAudioMiniView: ((Bool, ContentList, AudioPlayerModel?, AudioAdInfo?)-> ())?
    var hideAudioStickyPlayerView: ((Bool)-> ())?
    var chromecastResponse: ((Bool) -> ())?
    var enableNavigationBar: ((Bool) -> ())?
    var setResumeStatus: ((Bool) -> ())?
    var setReminder: ((Bool) -> ())?
    var joinMeeting: ((Bool) -> ())?
    var streamRestriction: (()->())?
    
    var rootParentUuid = ""
    var contentParentUuid = ""
    var selectedContentUuid = ""
    var contentName = ""
    var contentLevel = Int()
    var contentType = 0
    var callFromVc : Int = 0 //0 For Multipart Audio VC 1 for ViewAll Vc
    var showAudioMiniViewForViewAll : ((Bool)-> ())?
    var audioContentDetails = ContentList()
    var documentContentDetails = ContentList()
    var audioIndex = 0
    let contentPerPage = (UIDevice.current.userInterfaceIdiom == .pad) ? 10 : 5
    
    var resumeData : ResumeStatusOutput?
    
    var previewDocument : ((Bool)-> ())?
  
    var recentlyWatchedContent = false
    var joinMeetingTapped = false
    
    // MARK: - Initial API calls
    func actionIfPageNotComingFromOffline(permalink: String) {
        guard Reachability.isConnectedToNetwork() == true else {
            self.noInternet?(true)
            return
        }
        if self.content_types_id == "3"
        {
            if self.searchComeing == "episodeDetailsSingleTrailer"
            {
                self.movieUrls = self.trailerUrl
                self.actualUrl = URL(string: self.trailerUrl)
                self.tableViewIsHidden?(false)
            }
            else
            {
                ProgressIndicator.shared.show()
                if self.isPPV == true
                {
                    self.isPPVSuncsFunc()
                }
                else
                {
                    self.tableViewIsHidden?(true)
                    self.isPPVSuncsFunc()
                }
            }
        }
        else
        {
            //self.getContentDetails(permalink: permalink)
        }
    }
    func actionAfterPayment(){
        if self.dataAarray.count > 0{
            self.appD.loginPlay = false
            self.appD.loginPlaySingle = false
            ProgressIndicator.shared.show()
            self.isPPVSuncsFunc()
            return
        }
    }
    
    /// This function is used to start the player playing automatically after login or register.
    ///
    /// - Parameter sender: It holds the sender Object.
    /// AfterLoginPlay : check wheather already login
    ///
    /// - Parameter sender: Any
//    @objc func AfterLoginPlay(_ sender: Any){
//
//        if isComingFromOffline == false{
//        if Reachability.isConnectedToNetwork() == true {
//                if self.content_types_id == "3"
//                {
//                    if self.searchComeing == "episodeDetailsSingleTrailer"
//                    {
//                        self.movieUrls = self.trailerUrl
//                        self.actualUrl = URL(string: self.trailerUrl)
//                        self.tableViewIsHidden?(false)
//                    }
//                    else
//                    {
//                        ProgressIndicator.shared.show()
//                        if self.isPPV == true
//                        {
//                            self.isPPVSuncsFunc()
//                        }
//                        else
//                        {
//                            self.tableViewIsHidden?(true)
//                            self.isPPVSuncsFunc()
//                        }
//                    }
//                }
//                else
//                {
//                    ProgressIndicator.shared.show()
//                    self.getContentDetails(permalink: self.permalink)
//                }
//            }
//            else{
//
//                let alert = UIAlertController(title: UDConstant.getLangString(language: Language.ALERT), message: UDConstant.getLangString(language: Language.NO_INTERNET_CONNECTION), preferredStyle: .alert)
//                let okAction = UIAlertAction(title: UDConstant.getLangString(language: Language.BTN_OK), style: UIAlertAction.Style.default) {
//                    UIAlertAction in
//                    alert.dismiss(animated: true, completion: nil)
//                }
//                alert.addAction(okAction)
//                self.showAlert?(alert)
//                ProgressIndicator.shared.hide()
//                self.tableViewIsHidden?(true)
//            }
//        }
//        else{
//            self.playTraier = "playTraier"
//        }
//    }
    
    
    //Make the API Call Smoothly
  func loadAllContentDetails(permalink: String,comingFromPIP: Bool = false) {
        let dispatchGroup = DispatchGroup()
        
        self.showShimmerEffict?(true)
        
        // 1. Get Content Details
        dispatchGroup.enter()
        getContentDetails(permalink: permalink) {
            dispatchGroup.leave()
        }
        
        // 2. Get Addon Details
        dispatchGroup.enter()
        getAddonDetails(permalink: permalink) {
            dispatchGroup.leave()
        }
        
        // 3. Get Related Content
        dispatchGroup.enter()
        getRelatedContent(permalink: permalink) {
            dispatchGroup.leave()
        }
        
    if !comingFromPIP && self.contentType != 4 && self.contentType != 8{
        //Resume Status
        dispatchGroup.enter()
        self.getPlayerResumeStatus(permalink, "", 0, 0) { success, message in
          self.setResumeStatus?(success)
          dispatchGroup.leave()
        }
      }
        
        dispatchGroup.notify(queue: DispatchQueue.main) {
            self.reloadTableView?(true)
            self.showShimmerEffict?(false)
            if !self.recentlyWatchedContent{
              self.showProgressIndicator?(false)
            }
            self.tableViewIsHidden?(false)
        }
    }
    
    //MARK: - Get Content Details
    func getContentDetails(permalink: String, completion: @escaping () -> Void){
      if Reachability.isConnectedToNetwork() == true {
        var userId = UserDefaults.standard.string(forKey: "id") ?? ""
        self.showShimmerEffict?(true)
        DispatchQueue.main.async  {
            if let contentListResponse = CacheController.shared.getContentDetailsCacheData(permalink) {
                self.isCacheDataShowing?(true)
                self.reloadingContentDetails(contentDetailsOutput: contentListResponse)
                self.setContentListResponse?(contentListResponse)
            }
        }
        
        //API Call - Start Here
        ApiGateway.shared.getContentDetails(permalink) { (output, error) in
            if let output = output {
                self.isCacheDataShowing?(false)
                self.reloadingContentDetails(contentDetailsOutput: output)
                self.setContentListResponse?(output)
                completion()
            } else {
                if error?.errorDescription == "Invalid Content" {
                    self.setInvalidContentError?(true)
                    completion()
                    return
                } else {
                    self.setNoDataError?(true)
                    completion()
                    return
                }
            }
        }
      } else {
        self.showShimmerEffict?(false)
        self.noInternet?(true)
        completion()
      }
    }

    //MARK: - Reload Tableview and Data
    func reloadingContentDetails(contentDetailsOutput: ContentListOutputResponse, isCache: Bool = false){
        self.dataAarray = contentDetailsOutput.contentList?.contentList ?? [ContentList]()
        self.appD.audioContentData = self.dataAarray
        self.movie_stream_uniq_id = self.dataAarray[0].contentUuid
        self.muvi_uniq_id = self.dataAarray[0].contentUuid
        self.movieUrls = self.dataAarray[0].videoDetails?.fileUrl
        self.reloadTableView?(true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0)  {
            self.tableViewIsHidden?(false)
          //  self.showProgressIndicator?(false)
            self.showShimmerEffict?(false)
        }
    }
    
    func getAddonDetails(permalink:String, completion: @escaping () -> Void){
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getAddOnDetails(permalink) { (output, error) in
                if let output = output{
                    self.addOnArray = output.addons?.addons?.filter{$0.mediaType != 0} ?? [AddOnList]()
                    self.setAddOnContentData?(true)
                }
                else {
                    if error?.errorDescription == "Invalid Content" {
                        self.setInvalidContentError?(true)
                    } else {
                        self.setNoDataError?(true)
                    }
                }
                completion()
            }
        }else{
            self.showShimmerEffict?(false)
            self.noInternet?(true)
            completion()
        }
    }
    
    //MARK: - Get Related Content Data
    func getRelatedContent(permalink: String, completion: @escaping () -> Void){
      if Reachability.isConnectedToNetwork() == true {
        if let relatedContentResponse = CacheController.shared.getRelatedContentListCacheData(permalink) {
            self.isCacheDataShowing?(true)
            self.reloadingrelatedContentData(relatedContentDataOutput: relatedContentResponse)
        }
        ApiGateway.shared.getRelatedContentList(permalink, page: 1, perPage: self.contentPerPage) { (output, page, error) in
            if let output = output {
                self.reloadingrelatedContentData(relatedContentDataOutput: output)
            } else {
                if error?.errorDescription == "Invalid Content"  {
                    self.setInvalidContentError?(true)
                }
            }
            completion()
        }
      } else {
     //   self.showProgressIndicator?(false)
        self.noInternet?(true)
        completion()
      }
    }
    
    //MARK: - Reloading Related Content Table
    func reloadingrelatedContentData(relatedContentDataOutput: RelatedContentOutputResponse){
        self.relatedcontent_array_Vod = (relatedContentDataOutput.relatedContentList?.relatedContentList ?? [RelatedContentList]()).filter{
            $0.contentList.count != 0
        }
        self.setRelatedContentData?(relatedContentDataOutput)
        if self.relatedcontent_array_Vod.count > 0 {
            if self.relatedcontent_array_Vod[0].contentList.count > 0  {
              if MuviTemplate.shared.activeTemplate == .Raiden {
                CellSize.shared.cellSizeRelatedContent = CellSize.shared.getLandscapeCellSize()
              } else {
                CellSize.shared.cellSizeRelatedContent = CellSize.shared.getPortrateCellSize()
              }
                self.setRelatedContentCellSize?(self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
            }
        }
    //    self.showProgressIndicator?(false)
    }
    
    //MARK: - Favourite Action API
    func favouriteAction(favKey: String){
        if Reachability.isConnectedToNetwork() == true {
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                self.showProgressIndicator?(true)
                ApiGateway.shared.addAndRemoveFromFavourite(isFavourite: favKey, contentUuid: self.muvi_uniq_id ?? "") { output, error in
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
            self.noInternet?(true)
        }
    }
    
    
    
    //MARK: - Trailer API Call
    func trailerAPiCalled(_ muviUniqId: String, contentname: String, desc: String){
        if Reachability.isConnectedToNetwork() == true {
        self.userInteractionTable?(false)
        self.showProgressIndicator?(true)
        self.muvi_uniq_id = muviUniqId
        ApiGateway.shared.getTrailerMediaDetails(muviUniqId) { (output, error) in
            if let output = output {
                self.userInteractionTable?(true)
                
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                    self.showProgressIndicator?(false)
                }
                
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
                self.movieUrl = self.videoData?.hls_url
                self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                self.appD.chromeCast_title = self.dataAarray[0].contentName ?? ""
                 self.licenseUrl = self.videoData?.licenseUrl ?? ""
                if UserDefaults.standard.string(forKey: "resume_watch_status") == "1" {
                    self.played_length = (self.videoData?.played_length) ?? ""
                    self.isResume = true
                } else {
                    self.played_length = "0"
                    self.isResume = false
                }
                self.movieUrls = (self.videoData?.videoUrl)!
                let defauls = UserDefaults.standard
                defauls.set(self.videoData?.download_status, forKey: "download_status")
                defauls.synchronize()
                self.is_offline = (self.videoData?.isOffline)!
                if self.isDownloadClicked {
                    self.isDownloadClicked = false
                    if self.videoData?.videoUrl != "" {
                        self.actualUrl = URL(string: (self.videoData?.videoUrl)!)
                        if self.videoData?.isDrm == 1{
                            self.movieUrls = self.videoData?.hls_url ?? ""
                            self.video_type = "mlv"
                        }
                        else{
                            self.movieUrls = self.videoData?.hls_url ?? ""
                            self.video_type = "m3u8"
                        }
                    }
                    self.showProgressIndicator?(false)
                    return
                }
                if self.content_types_id == "3"{
                } else {
                    self.poster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
                }
                self.played_length = (self.videoData?.played_length)!
                
                //MARK: Cast trailer if chromecast already connected
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                   
                    if self.dataAarray[0].banners?.mobileApps?[0].fileUrl != nil && self.dataAarray[0].banners?.mobileApps?[0].fileUrl?.isEmpty == false {
                        Chromecast.shared.videoPoster = self.dataAarray[0].banners?.mobileApps?[0].fileUrl
                    }
                    else if self.dataAarray[0].posters?.mobileApps?[0].fileUrl != nil && self.dataAarray[0].posters?.mobileApps?[0].fileUrl?.isEmpty == false {
                        Chromecast.shared.videoPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
                    }
                    else {
                        Chromecast.shared.videoPoster = "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
                    }
                    
                    let trailerInfo = self.videoData
                    trailerInfo?.title = contentname
                    trailerInfo?.description = desc
                    Chromecast.shared.videoInfo = trailerInfo
                    Chromecast.shared.isTrailer = true
                    Chromecast.shared.castMedia()
                    return
                }
                else {
                    self.chromecastResponse?(true)
                }
                
                self.showProgressIndicator?(false)
                
                if self.videoData?.thirdparty_url != ""  {
                    if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                        self.gotoYoutubePlayer?(true)
                    } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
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
                    playerData?.duration = self.videoDurations ?? ""
                    playerData?.contentStory = self.story ?? ""
                    self.playVideo(with: self.videoData ?? MuviPlayerModel())
                }
            } else {
                self.userInteractionTable?(true)
                self.showProgressIndicator?(false)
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
    
    func getDocumentDetails(){
        self.showProgressIndicator?(false)
        if self.isDownloadClicked{
            self.isDownloadClicked = false
            self.downloadDocument(documentData: self.documentContentDetails)
            return
        }
        self.previewDocument?(true)
    }
    
    //MARK: - Get Video Details
    func getAudioDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false){
        // Keep this action local so playback can start while its download continues.
        let isDownloadRequest = self.isDownloadClicked || isDowloadButtonclicked
        self.isDownloadClicked = false
      if Reachability.isConnectedToNetwork() == true {
          self.enableNavigationBar?(false)
            ApiGateway.shared.getVideoMediaDetails(muvi_uniq_id ) { (output, error) in
                self.enableNavigationBar?(true)
                if let output = output {
                    
                    /// Stream Restriction
                    if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                        self.streamRestriction?()
                        return
                    }
                
                    self.showProgressIndicator?(false)
//                    MuviPIPVideoPlayer.shared.destroy()
//                    AudioPlayerManager.shared.pause()
                    let contentData = output.data?.mediaDetails.map({ return
                        MuviPlayerModel(mediadetails: $0)
                    })
                    contentData?.contentUniqID = self.dataAarray[0].contentUuid!
                    self.videoData = contentData
                    if output.data?.mediaDetails?.contentAssetType == 2 || (output.data?.mediaDetails?.contentAssetType == 7 && output.data?.mediaDetails?.audioDetails?.hlsPath != nil){
                        if isDownloadRequest {
                            let downloadData = self.videoData
                            downloadData?.duration = self.videoData?.duration ?? "00:00"
                            self.downloadAudio(audioChild: self.audioContentDetails)
                            return
                        }
                        
                        //Audio
                        if self.isRelatedChildClicked {
                            self.getAllRelatedAudioContentLists(contentUuid: self.muvi_uniq_id, parentUuid: self.contentParentUuid) { success in
                                let audioModel = output.data?.mediaDetails.map({ return
                                    AudioPlayerModel(mediadetails: $0)
                                })
                                audioModel?.contentUniqID = self.muvi_uniq_id
                                audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                                self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                            }
                        } else {
                            let audioModel = output.data?.mediaDetails.map({ return
                                AudioPlayerModel(mediadetails: $0)
                            })
                            audioModel?.contentUniqID = muvi_uniq_id
                            audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                            //Audio cast Name
                            if let castDetails = self.audioContentDetails.castDetails {
                              self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
                              self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
                            }
                            print("audioModel", audioModel)
                            self.playSingleAudioContent(audioData: audioModel ?? AudioPlayerModel())
                        }
                    }
                }
                else {
                    //ERROR: Unable to fetch audio details
                }
            }
      } else {
        self.noInternet?(true)
      }
    }
        
    func downloadDocument(documentData: ContentList){
        var downloadContent = ContentDetailsEntityModel()
        downloadContent.contentName = documentData.contentName
        downloadContent.parentName = documentData.contentName
        downloadContent.permalink = documentData.contentUuid ?? ""
        downloadContent.contentLevel = documentData.contentLevel
        downloadContent.contentParentUuid = documentData.contentParentUuid ?? ""
        downloadContent.movieUniqueId = documentData.contentUuid
        downloadContent.movieStreamUniqueId = documentData.contentUuid
        downloadContent.parentPoster = documentData.posters?.mobileApps?[0].fileUrl ?? ""
        downloadContent.contentTypesId = "\( documentData.contentAssetType ?? 0)"
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        downloadContent.bulkDownload = "false"
        downloadContent.contentCreatedBy = documentData.contentCreatedBy
        downloadContent.uploadedUserType = documentData.userType
      
        guard let docFileUrl = documentData.documentDetails?.fileUrl,
              let docURL = URL(string: docFileUrl) else{
            print("Invalid URL")
            return
        }
        
        MuviDownloadUtility.fetchContentLength(for: docURL, completionHandler: { contentLength in
            
            let actualFileSize = Int64(contentLength) ?? 0
            if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
                let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
                alertController.addAction(okButton)
                self.showAlert?(alertController)
                return
                
            }

            DispatchQueue.main.async {
                MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: docFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: "0:00", fileSize: contentLength)
                // The queue is saved asynchronously; reloading now would restore the old button state.
                self.downloadButton?.status = .intermediate
            }
            
        })

    }
    
    //MARK: - Get Video Details
    func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false){
        // Keep this action local so playback can start while its download continues.
        let isDownloadRequest = self.isDownloadClicked || isDowloadButtonclicked
        self.isDownloadClicked = false
      if Reachability.isConnectedToNetwork() == true {
           
          ApiGateway.shared.getVideoMediaDetails(muvi_uniq_id ?? "") { (output, error) in
                ProgressIndicator.shared.hide()
                
              if let output = output {
            
                    /// Stream Restriction
                    if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                        self.streamRestriction?()
                        return
                    }
                    
                    if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                        self.showProgressIndicator?(false)
                    }
                    
                    if isDownloadRequest {
                        MuviPIPVideoPlayer.shared.destroy()
                    } else {
                        MuviPIPVideoPlayer.shared.destroy()
                        AudioPlayerManager.shared.pause()
                    }
                    self.contentType = output.data?.mediaDetails?.contentAssetType ?? 0
                    if output.data?.mediaDetails?.contentAssetType == 6 {
                        self.isDownloadClicked = isDownloadRequest
                        self.getDocumentDetails()
                        return
                    }
                    
                  if (output.data?.mediaDetails?.contentAssetType == 7 && output.data?.mediaDetails?.audioDetails?.hlsPath != nil){
                    let audioModel = output.data?.mediaDetails.map({ return
                        AudioPlayerModel(mediadetails: $0)
                    })
                    audioModel?.contentUniqID = self.muvi_uniq_id
                    audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                    self.contentName = output.data?.mediaDetails?.contentName ?? ""
                    self.audioContentDetails = ContentList()
                    self.playSingleAudioContent(audioData: audioModel ?? AudioPlayerModel())
                  }
                   else if output.data?.mediaDetails?.contentAssetType == 2 {
                        
                        //Audio
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        audioModel?.contentUniqID = self.muvi_uniq_id
                        audioModel?.maturityRating = self.dataAarray[0].maturityRating ?? 0
                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    } else {
                        //Video
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        
                        contentData?.contentUniqID = self.dataAarray[0].contentUuid!
                        contentData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                        self.videoData = contentData
                        if self.joinMeetingTapped{
                          self.joinMeeting?(self.isMeetingAvailable)
                          return
                        }
                        if isDownloadRequest { //isDowloadButtonclicked
                            let downloadData = self.videoData
                            downloadData?.duration = self.videoData?.duration ?? "00:00"
                            if self.videoData?.isDrm == 1{
                                self.movieUrls = self.videoData?.hls_url ?? ""
                                self.video_type = "mlv"
                            } else {
                                self.movieUrls = self.videoData?.hls_url ?? ""
                                self.video_type = "m3u8"
                            }
                            self.showProgressIndicator?(false)
                            self.checkDownloadContent(data: downloadData!)
                            return
                        }
                        
                        self.videoData?.duration = self.videoDurations ?? ""
                        self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.dataAarray[0].contentName ?? ""
                        self.played_length = (self.videoData?.played_length) ?? ""
                        self.isResume = true
                        self.movieUrls = (self.videoData?.videoUrl)!
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                        self.is_offline = (self.videoData?.isOffline)!
                        
                        if self.content_types_id == "3"{
                        }
                        else {
                            self.poster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
                        }
                        
                        self.played_length = (self.videoData?.played_length)!
                        
                        //MARK: Cast video if chromecast already connected
                        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                           
                            if self.dataAarray[0].banners?.mobileApps?[0].fileUrl != nil && self.dataAarray[0].banners?.mobileApps?[0].fileUrl?.isEmpty == false {
                                Chromecast.shared.videoPoster = self.dataAarray[0].banners?.mobileApps?[0].fileUrl
                            }
                            else if self.dataAarray[0].posters?.mobileApps?[0].fileUrl != nil && self.dataAarray[0].posters?.mobileApps?[0].fileUrl?.isEmpty == false {
                                Chromecast.shared.videoPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
                            }
                            else {
                                Chromecast.shared.videoPoster = "https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Solid_grey.svg/512px-Solid_grey.svg.png"
                            }
                            
                            Chromecast.shared.videoInfo = self.videoData
                            Chromecast.shared.isTrailer = false
                            Chromecast.shared.castMedia()
                            return
                        }
                        else {
                            self.chromecastResponse?(true)
                        }
                        
                        self.showProgressIndicator?(false)
                        
                        if self.videoData?.thirdparty_url != "" && self.videoData?.thirdparty_url != "0" {
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                                self.gotoYoutubePlayer?(true)
                            }
                            else if(self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                                self.gotoHtmlPlayer?(true)
                            }
                            else {
                                //MARK: 1: Live content ; 0: normal content
                                if self.videoData?.thirdparty_url == "0" || self.videoData?.thirdparty_url == "1" {
                                    let playerData = self.videoData
                                    playerData?.parentContentName = self.name
                                    playerData?.childContentName = self.dataAarray[0].contentName
                                    playerData?.duration = self.videoDurations ?? ""
                                    playerData?.contentStory = self.story ?? ""
                                    playerData?.thirdparty_url = self.videoData?.thirdparty_url
                                    playerData?.userType = self.dataAarray[0].userType ?? ""
                                    playerData?.contentCreatedBy = self.dataAarray[0].contentCreatedBy
                                    playerData?.rootParentUuid = ""
                                    playerData?.maturityRating = self.dataAarray[0].maturityRating
                                    self.playerViewControllerForVideo?(playerData ?? MuviPlayerModel())
                                    
                                    return
                                }
                                
                                //Show the Alert if the Video Not supported or error in playing the 3rd Party Video URL
                                //Show The Alert if No Content Found
                                var noContentText = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_ALL_THIRDPARTY_VIDEO_MSG))!"
                                var alertText = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
                                var btnOkText:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
                                
                                let alertController = self.noContentAlertController(alertText, noContentText, btnOkText)
                                self.showAlert?(alertController)
                            }
                        }
                        else {
                            let playerData = self.videoData
                            playerData?.parentContentName = self.name
                            playerData?.childContentName = self.dataAarray[0].contentName
                            playerData?.duration = self.videoDurations ?? ""
                            playerData?.contentStory = self.story ?? ""
                            playerData?.userType = self.dataAarray[0].userType ?? ""
                            playerData?.contentCreatedBy = self.dataAarray[0].contentCreatedBy
                            playerData?.rootParentUuid = ""
                            playerData?.maturityRating = self.dataAarray[0].maturityRating
                            self.playerViewControllerForVideo?(playerData ?? MuviPlayerModel())
                        }
                    }
                }
                else {
                    self.showProgressIndicator?(false)
                }
            }
      } else {
          ProgressIndicator.shared.hide()
        self.noInternet?(true)
      }
    }
    
    //MARK: - Check before playing a content PPV
    func isPPVSuncsFunc(_ isDownloadClicked: Bool = false){
      if Reachability.isConnectedToNetwork() == true {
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
            
            self.muvi_uniq_id = self.selectedContentUuid != "" ? self.selectedContentUuid : self.appD.selectedContentUUID
            
            var purchaseType = "show"
            
            if self.content_types_id == "3"{
                purchaseType = "episode"
            }

          self.showProgressIndicator?(true)
          self.enableNavigationBar?(false)
          
          //MARK: Check if content authorized or not
          ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.muvi_uniq_id ?? "", languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN") { output, error in
              DispatchQueue.main.async {
                  self.enableNavigationBar?(true)
                  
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
                          if self.content_types_id == "6" {
                              self.getDocumentDetails()
                          }
                          else if self.audioContentDetails.contentAssetType == 2 || (self.content_types_id == "7" && self.audioContentDetails.audioDetails != nil){
                              self.getAudioDetails(self.audioContentDetails.contentUuid ?? "", "", false)
                          }
                          else {
                              self.getVideoDetails(self.muvi_uniq_id, "", false)
                          }
                      }
                      
                      //MARK: If content not authorized get payment details
                      else if self.isAuthorized == 0 || self.isAuthorized == 2 {
                          let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                          self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                          // self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                          // self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code: 0)
                      }
                  } else if let error = error {
                      self.showProgressIndicator?(true)
                      self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                  }
              }
          }
        }
        else {
            self.noInternet?(true)
        }
    }
    
    //MARK: - Checking Current subscription Plan
    func getSubscriptionPlans(){
        let param:[String:Any] = ["authToken": self.appD.authToken,"device_type":"3"]
        Alamofire.request("http://www.muvi.com/rest/getStudioPlanLists", parameters: param)
            .responseJSON { response in
                debugPrint(response)     // prints detailed description of all response properties
                if let JSON = response.result.value  {
                    let parseJSON:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    let code = parseJSON["code"] as? Int
                    if code == 424 {
                        self.showProgressIndicator?(false)
                        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                    }else if code == 457  {
                        self.showProgressIndicator?(false)
                        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                    } else if code == 200 {
                        let myBoard: NSArray = parseJSON["plans"] as! NSArray
                        if myBoard.count > 0 {
                            self.callForProfileContent()
                            self.showProgressIndicator?(false)
                        } else {
                            self.showProgressIndicator?(false)
                            self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                        }
                    }
                }
            }
    }
    
    //MARK: - Profile Contents
    func callForProfileContent(){
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        let id = defaults.string(forKey: "id")
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            self.postForProfile(["authToken": appD.authToken, "email":registeredemail!, "user_id":id!], url: appD.appBaseUrl +  "getProfileDetails") { (succeeded: Bool, msg: String) -> () in
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    self.showProgressIndicator?(false)
                    if(!succeeded) {
                        self.showProgressIndicator?(false)
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                    } else {
                        self.showProgressIndicator?(false)
                        DispatchQueue.main.async(execute: { () -> Void in
                            self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                        })
                    }
                })
            }
        } else {
            var no_internet_connection = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION)
            var alert = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
            var btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
            
            let alertController = self.noContentAlertController(alert, no_internet_connection, btnok)
            self.showAlert?(alertController)
        }
    }
    
    //MARK: - Post methodology for profile validation
    func postForProfile(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()){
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
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.AUTHENTICATION_FAILURE))
                        } else {
                            let defaults = UserDefaults.standard
                            
                            if((parseJSON["isSubscribed"] as! Int) == 1){
                                defaults.set("true", forKey: "subscribed")
                                postCompleted(true, LanguageTranslation.shared.getLangString(key: LanguageKey.DATA_RECEIVED))
                            } else {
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
    
    //MARK: - Play EndLevel Child Content
    func playEndLevelChild(content: ContentList, isChildClicked: Bool = false) {
        self.isDownloadClicked = false
        self.isRelatedChildClicked = isChildClicked
        self.content_types_id = "\(content.contentAssetType ?? 0)"
        self.muvi_uniq_id = content.contentUuid ?? ""
        self.Isparent = "0"
        let contentUuid = content.contentUuid ?? ""
        self.endChildName = content.contentName ?? ""
        self.contentName = content.contentName ?? ""
        self.endChildPoster = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.endChildBanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.appD.currentIndex = 0
        self.getContentParentsDetails([content])
        self.audioContentDetails = content
        self.audioIndex = 0
        
        //Categories
        let combinedCategories: [String] = content.categories?.compactMap { $0.categoryUuid } ?? []
        self.categoryUUIDs = combinedCategories
        
        if let castDetails = content.castDetails {
            self.appD.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
            self.audioCastName = ContentSupport.shared.getSingerName(castDetails: castDetails)
        }
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || (!appD.loginRequiredFreeContent && self.dataAarray[0].isFreeContent ?? false){
            if self.addOnTapped{
                self.addOnTapped = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    ProgressIndicator.shared.hide()
                    self.playAddOnContent?(self.addOnArray)
                }
                return
            }
            self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid )
            return
        }
        ///This will be implement later
        /*
         else if isFreeContent == "1" && UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "0"
         {
         self.objectOfHome.getVideoDetails(muvi_uniq_id ?? "", contentUuid ?? "" )
         return
         }
         */
        else {
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
            {
                if self.dataAarray[0].isFreeContent ?? false{
                    if self.addOnTapped{
                        self.addOnTapped = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                            ProgressIndicator.shared.hide()
                            self.playAddOnContent?(self.addOnArray)
                        }
                        return
                    }
                    self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid)
                    return
                }
                DispatchQueue.main.async {
                    self.showProgressIndicator?(true)
                    self.isPPVSuncsFunc()
                    return
                }
            } else {
                ProgressIndicator.shared.hide()
                Audio.shared.miniPlayerIsLoading = false
                self.goToLoginPage?(true)
            }
        }
    }
    
    //MARK: - This function is used to check for PPV Subscription.
    func checkPPVSubscriptionForEndChild(contentUuid: String){
      if Reachability.isConnectedToNetwork() == true  {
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

          self.showProgressIndicator?(true)
          
          ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN") { output, error in
              DispatchQueue.main.async {
                  self.showProgressIndicator?(false)
                  if let output = output {
                      let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                      if isAuthorized == 1{
                          self.getVideoDetailsForEndChild("", "")
                      } else {
                          self.getPurchaseDetails(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO),code: 0)
                      }
                  } else if let _ = error {
                      self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                  }
              }
          }
      } else {
          self.noInternet?(true)
      }
    }
    
    //MARK: - getVideoDetailsForEndChild for audio content
    func getVideoDetailsForEndChild(_ muvi_uniq_id:String, _ contentUuid: String){
      if Reachability.isConnectedToNetwork() == true {
          self.enableNavigationBar?(false)
        ApiGateway.shared.getVideoMediaDetails(contentUuid) { (output, error) in
            self.enableNavigationBar?(true)
            if let output = output {
                
                self.showProgressIndicator?(false)
                MuviPIPVideoPlayer.shared.destroy()
                AudioPlayerManager.shared.pause()
            
                /// Stream Restriction
                if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                    self.streamRestriction?()
                    return
                }
                
                if output.data?.mediaDetails?.contentAssetType == 2 {
                    if self.isRelatedChildClicked {
                        self.getAllRelatedAudioContentLists(contentUuid: self.muvi_uniq_id, parentUuid: self.contentParentUuid) { success in
                            let audioModel = output.data?.mediaDetails.map({ return
                                AudioPlayerModel(mediadetails: $0)
                            })
                            audioModel?.contentUniqID = self.muvi_uniq_id
                            audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                            self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                        }
                    } else {
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        audioModel?.contentUniqID = self.muvi_uniq_id
                        audioModel?.maturityRating = self.audioContentDetails.maturityRating ?? 0
                        
                        self.playSingleAudioContent(audioData: audioModel ?? AudioPlayerModel())
                    }
                } else {
                    let contentData = output.data?.mediaDetails.map({ return
                        MuviPlayerModel(mediadetails: $0)
                    })
                    contentData?.contentUniqID = contentUuid
                    contentData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                    self.videoData = contentData
                    self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? ""
                    self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                    self.movieUrl = self.videoData?.hls_url
                    self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                    self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                    self.appD.chromeCast_title = self.endChildName ?? ""
                    self.licenseUrl = self.videoData?.licenseUrl ?? ""
                    if UserDefaults.standard.string(forKey: "resume_watch_status") == "1" {
                        self.played_length = (self.videoData?.played_length) ?? ""
                        self.isResume = true
                    } else {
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
                        playerData?.parentContentName = self.endChildName
                        playerData?.childContentName = self.endChildName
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
    
    //MARK:  - Get Purchase Details
    // for getting purchase details
    func getPurchaseDetails(title:String, desc:String,code:Int){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
    }
    
    //MARK: - Get subscription details
    func isSubscriptionEnable(monetizationMethods : [MonetizationMethods]?){
        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
        
        let isSubscriptionEnableInput = SubscriptionEnabledInput.init(userUuid: UserDefaults.standard.string(forKey: "id") ?? "", languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, outputString: DataModel.isSubscriptionEnabled)
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
       
        self.showProgressIndicator?(true)
        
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
                           self.getPurchaseDetailsSubscription(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO), code: 0, isPPVEnabled: isPpvMonetizationEnabled)
                           return
                        }
                        else if isPpvMonetizationEnabled {
                           self.callppvListApi()
                            return
                        }
                        else {
                          self.showProgressIndicator?(false)
                           return
                        }
                    }
                    Audio.shared.miniPlayerIsLoading = false
                    
                } else if let _ = error {
                    Audio.shared.miniPlayerIsLoading = false
                    self.showProgressIndicator?(false)
                }
            }
        }
    }
    
    //MARK:  - getPurchaseDetailsSubscription
    func getPurchaseDetailsSubscription(title:String, desc:String, code:Int, isPPVEnabled: Bool = false){
        self.showProgressIndicator?(true)
        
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
                        self.callppvListApi()
                    }
                    else {
                        Audio.shared.miniPlayerIsLoading = false
                        self.showProgressIndicator?(false)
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
                    self.showProgressIndicator?(false)
                    self.showPurchaseAlert(code: error.errorCode)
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
        
        if self.Isparent == "0" || self.Isparent == "" {
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        } else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.rootParentUuid, contentType: 2, isSubscribed: self.isUserSubscribed ?? false, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
                
        self.showProgressIndicator?(true)
        
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    self.showProgressIndicator?(false)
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
                            }
                            
                            if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_show_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" && ppvPlan.externalPlanUuid != nil ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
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
                                        
                    self.sendTopaymentPage(title:LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), desc: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
        
                } else if let _ = error {
                    self.showProgressIndicator?(false)
                }
            }
        }
    }
    
    //MARK: - Send To Payment Page
    func sendTopaymentPage(title:String, desc:String){
        self.showPaymentPageAlert = false
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        var purchaseButtonTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE)
        var btnok:String = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        var alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
        if self.appD.targetName == Target.Vicaflix{
             alertController = UIAlertController(title: title, message: "Connectez-vous a https://vicaflix.com pour vous inscrire ou/et souscrire une formule d'accès",preferredStyle: .alert)
        }else{
             alertController = UIAlertController(title: title, message: desc,preferredStyle: .alert)
        }
        
        if targetName != "Starrrt App" && targetName != "Samuh Bhutan" && targetName != "EKEflicks" && targetName != Target.Vicaflix{
            alertController.addAction(UIAlertAction(title: purchaseButtonTitle, style: .default, handler: { (alert: UIAlertAction!) in
                
                if self.isDownloadClicked &&  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                    self.sendToPaymentViewController?("afterClickDownload")
                }
                else if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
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
            self.appD.selectedRelatedChildAod = false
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
    
    //MARK:  - Audio Player Controller
    func playSingleAudioContent(audioData: AudioPlayerModel){
        self.appD.currentQueue.removeAll()
        let currentSong = QueueModel(name: self.contentName, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "" , posterUrl: self.endChildPoster, bannerUrl: self.endChildBanner , content_types_id: "2", cast: self.audioCastName,0, categoryUUIDs: self.categoryUUIDs, isLive: audioData.isLive ?? 0)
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
                let audioURL = audioData.getAudioURL()
                
                if let isDrm = audioData.isDrm, isDrm == 1,
                   let license = audioData.licenseURL, !license.isEmpty {
                    // DRM Audio
                    AudioPlayerManager.shared.pallyconFairPlay(urlString: audioURL,
                                                    licenseUrl: license,
                                                    drmToken: nil)
                } else {
                    // Non DRM Audio
                    AudioPlayerManager.shared.play(urlString: audioURL)
                }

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
            self.showAudioMiniView?(true, self.audioContentDetails, audioData, audioAdInfo)
        }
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
            self.showAudioMiniView?(true, self.allQueueAudioContents[index], audioData, audioAdInfo)
        }
    }
    
    
    //MARK: - Get Monetized Details
    //Checking monetization details
    func GetMonetizationDetails(title:String, desc:String,code:Int){
        self.showProgressIndicator?(true)
        _ = UserDefaults.standard
        
        var is_a_guestuser = ""
        var user_id = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            is_a_guestuser = "1"
        } else {
            if let c = UserDefaults.standard.object(forKey: "id"){
                user_id = c as! String
                is_a_guestuser = "0"
            }
            else{
                return
            }
        }
        
        //===
        ApiGateway.shared.getMonetizationDetails("") { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    self.showProgressIndicator?(false)
                } else if let _ = error {
                    self.showProgressIndicator?(false)
                    self.showPurchaseAlert(code: code)
                }
            }
        }
    }
    //MARK: - Show Success Payment Alert
    func showAlertForSuccessPayment(){
        var payment_success = LanguageTranslation.shared.getLangString(key: LanguageKey.THANK_YOU_FOR_YOUR_PAYMENT)
        var payment_msg =  LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_WILL_RECEIVE_AN_EMAIL_WITH_DOWNLOAD_LINK)
        var ok =  LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        let alertController = UIAlertController(title: payment_success, message: payment_msg  , preferredStyle: .alert)
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            alertController.dismiss(animated: true)
        }
        alertController.addAction(okAction)
        self.showAlert?(alertController)
    }
    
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
    
    //***** Button Click event to add/remove fav item ----- *******
    
    @objc func goViewFav(_ sender: UIButton)
    {
        //In future we will implement Fevorite data
   
    }
    
    // for visiting signin Viewcontroller
    @objc func goView(_ sender: UIButton)
    {
        self.isDownloadClicked = false
        self.content_types_id = "\(self.dataAarray[0].contentAssetType ?? 0)"
        //Get selected content details
        self.getContentParentsDetails(dataAarray)
        
      if Reachability.isConnectedToNetwork() == true {
            
            UIView.animate(withDuration: 0.2 ,
                           animations: {
                sender.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
                
            },completion: { finish in
                UIView.animate(withDuration: 0.2, animations: {
                    sender.transform = CGAffineTransform.identity
                })
            })
            
            let defaults = UserDefaults.standard
          
          if UserDefaults.standard.string(forKey: "isLoginAvail") == "0" || UserDefaults.standard.string(forKey: "require_registration") != "1" || (!appD.loginRequiredFreeContent && self.dataAarray[0].isFreeContent ?? false){
              if self.addOnTapped{
                  self.addOnTapped = false
                  DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                      ProgressIndicator.shared.hide()
                      self.playAddOnContent?(self.addOnArray)
                  }
                  
                  return
              }
                self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                return
            }
            else{
                
                if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
                    if self.dataAarray[0].isFreeContent ?? false{
                        if self.addOnTapped{
                            self.addOnTapped = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                ProgressIndicator.shared.hide()
                                self.playAddOnContent?(self.addOnArray)
                            }
                            
                            return
                        }
                        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                        return
                    }
                   // ProgressIndicator.shared.show()
                    self.muvi_uniq_id = self.dataAarray[0].contentUuid
                    self.isPPVSuncsFunc()
                    return
                }
                
                else{
                    ProgressIndicator.shared.hide()
                    self.goToLoginPage?(true)
                }
            }
            
        }else{
          //  ProgressIndicator.shared.hide()
            self.noInternet?(true)
        }
    }
    
    @objc func showAlertForLaterPublish(){
        var video_not_published = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_NOT_PUBLISHED_YET)
        var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: video_not_published, preferredStyle: .alert)
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            alertController.dismiss(animated: true)
        }
        alertController.addAction(okAction)
        self.showAlert?(alertController)
    }
    
    //MARK: - Show Purchase Alert
    func showPurchaseAlert(code: Int){
        if(code == 425){
            self.showDeafultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
        }
        if(self.PPVData?.code == 426){
            self.showDeafultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_SUBSCRIPTION_WATCH_VIDEO))
        }
        if(self.PPVData?.code == 427){
            self.showDeafultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_NOT_AVAILABLE_IN_YOUR_COUNTRY))
        }
        if(self.PPVData?.code == 428){
            
                self.showDeafultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.CROSSED_MAX_LIMIT_OF_WATCHING))
        }
        if(self.PPVData?.code == 431){
        }
        if self.PPVData?.code! == 430 || self.PPVData?.code! == 811 {
                    self.showDeafultAlert?(LanguageTranslation.shared.getLangString(key: LanguageKey.NOT_AUTHORIZED_TO_VIEW_THIS_CONTENT))
        }
    }
    
    //MARK: - Custom Alertcontroller for alert Popup
    func noContentAlertController(_ alertText: String, _ noContentText: String, _ btnOkText: String ) -> UIAlertController {
        let alertController = UIAlertController(title: alertText, message: noContentText, preferredStyle: .alert)
        let okAction = UIAlertAction(title: btnOkText, style: .default)
        alertController.addAction(okAction)
        return alertController
    }
    
    //MARK: Get content parent details
    func getContentParentsDetails(_ contentDetails: [ContentList]) {
        self.rootParentUuid.removeAll()
        self.contentParentUuid.removeAll()
        self.selectedContentUuid.removeAll()
        self.structureUuid.removeAll()
        self.contentName.removeAll()
        self.Isparent.removeAll()
        self.contentLevel = 0
        
        //MARK: For multi part 3 level content
        if contentDetails[0].contentLevel == 2 {
            self.muvi_uniq_id = contentDetails[0].contentUuid ?? ""
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.contentParentUuid = contentDetails[0].contentParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid ?? ""
            self.structureUuid = contentDetails[0].structureUuid ?? ""
            self.contentName = contentDetails[0].contentName ?? ""
            self.Isparent = "1"
            self.contentLevel = 2
        }
        //MARK: For multi part 2 level content
        else if contentDetails[0].contentLevel == 1 
        {
            self.muvi_uniq_id = contentDetails[0].contentUuid ?? ""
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
            self.muvi_uniq_id = contentDetails[0].contentUuid ?? ""
            self.rootParentUuid = contentDetails[0].rootParentUuid ?? ""
            self.selectedContentUuid = contentDetails[0].contentUuid ?? ""
            self.contentName = contentDetails[0].contentName ?? ""
            self.Isparent = "0"
            self.contentLevel = 0
        }
    }
  
  func handleWatchLiveForLiveStream(customFieldData:[CustomFieldData]){
    
    var serverState = ""
    var eventEndTime = ""
    var eventStartTime = ""
    
    for field in customFieldData {
      switch field.customFieldName {
      case PlayoutConstant.Server_State:
        serverState = field.customFieldValue ?? ""
      case PlayoutConstant.EventStartTime:
        eventStartTime = field.customFieldValue ?? ""
        self.eventStartDateTime = eventStartTime
      case PlayoutConstant.EventEndTime:
        eventEndTime = field.customFieldValue ?? ""
        self.eventEndDateTime = eventEndTime
      default:
        break
      }
    }
//      let formatter = DateFormatter()
//      formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
//      formatter.timeZone = TimeZone(abbreviation: "UTC")
//
//      guard let startUtc = formatter.date(from: eventStartTime),let endUtc = formatter.date(from: eventEndTime) else{
//        return
//      }
//    
//      let now = Date()
//
//      let inBetween = now >= startUtc && now <= endUtc

      if serverState == "2"{
        isContentLive = true
      }
    
  }
  
  func handleWatchLiveForMeeting(customFieldData:[CustomFieldData]){
    var serverState = ""
    var meetingIntermediateState = ""
    
    for field in customFieldData {
      switch field.customFieldName {
      case PlayoutConstant.Server_State:
        serverState = field.customFieldValue ?? ""
      case PlayoutConstant.MeetingIntermediateTime:
        meetingIntermediateState = field.customFieldValue ?? ""
      case PlayoutConstant.EventStartTime:
        self.eventStartDateTime = field.customFieldValue ?? ""
      case PlayoutConstant.EventEndTime:
        self.eventEndDateTime = field.customFieldValue ?? ""
      default:
        break
      }
    }
      if serverState == "1" {
        self.isContentLive = true
      }
      if serverState == "1" && Int(meetingIntermediateState) ?? 0 > 0{
        isMeetingLive = true
      }
    
  }


 func handleJoinMeeting(customFieldData:[CustomFieldData]){
  var serverState = ""
  var eventEndTime = ""
  
   for field in customFieldData {
     switch field.customFieldName {
     case PlayoutConstant.Server_State:
       serverState = field.customFieldValue ?? ""
     case PlayoutConstant.EventEndTime:
       eventEndTime = field.customFieldValue ?? ""
     case PlayoutConstant.meetingUuid:
       meetingUuid = field.customFieldValue ?? ""
       
     default:
       break
     }
   }
//    let formatter = DateFormatter()
//    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
//    formatter.timeZone = TimeZone(abbreviation: "UTC")
//
//    guard let endUtc = formatter.date(from: eventEndTime) else{
//      return
//    }
  
    if serverState == "1"{
      isMeetingAvailable = true
    }
  
}

  func handleRemindMeButton(customFieldData:[CustomFieldData]){
   var isRemindMeEnabled = ""
   var eventStartTime = ""
   var remindTime = ""
   
    for field in customFieldData {
      switch field.customFieldName {
      case PlayoutConstant.IsRemindMeEnabled:
        isRemindMeEnabled = field.customFieldValue ?? ""
      case PlayoutConstant.EventStartTime:
        eventStartTime = field.customFieldValue ?? ""
      case PlayoutConstant.RemindMeMinutesTime:
        remindTime = field.customFieldValue ?? ""
        
      default:
        break
      }
    }
     let formatter = DateFormatter()
     formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
     formatter.timeZone = TimeZone(abbreviation: "UTC")
      
      if let startUtc = formatter.date(from: eventStartTime), let minutes = Double(remindTime) {
          let cutoffDate = startUtc.addingTimeInterval(-minutes * 60)
          showRemindmeButton = isRemindMeEnabled == "1" && Date() < cutoffDate
      } else {
          showRemindmeButton = false
      }
   }
}

extension ContentDetailsSinglePartViewModel {
    func getResumeStatus(_ contentID : String, _ parentID: String, _ isParent : Int, _ isPlaylist : Int ){
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            ApiGateway.shared.getResumeStatus(contentID, parentID,isParent, isPlaylist, false) { (output, error) in
                ProgressIndicator.shared.hide()
                if let data = output {
                    self.resumeData = data.data
                    self.reloadTableView?(true)
                }
                else{
                    self.showToastMessage?(error?.localizedDescription ?? "")
                }
            
            }
        }
        else {
          self.noInternet?(true)
        }
    }
    
    func getPlayerResumeStatus( _ contentID: String, _ parentID: String, _ isParent: Int, _ isPlaylist: Int, completion: @escaping (Bool, String?) -> Void){
        if Reachability.isConnectedToNetwork() {
         //   ProgressIndicator.shared.show()
            ApiGateway.shared.getResumeStatus(contentID, parentID, isParent, isPlaylist, false) { (output, error) in
              // ProgressIndicator.shared.hide()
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
}

extension ContentDetailsSinglePartViewModel {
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
}


//
//extension ContentDetailsSinglePartViewModel {
//
//    //MARK: - Get Audio Details
//    func getAudioDetails(content: [ContentList], index: Int, _ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false) {
//        ApiGateway.shared.getVideoMediaDetails(muvi_uniq_id ?? ""){ (output, error) in
//            ProgressIndicator.shared.hide()
//            if let output = output {
//                MuviPIPVideoPlayer.shared.destroy()
//                AudioPlayerManager.shared.pause()
//                if output.data?.mediaDetails?.contentAssetType == 2 {
//                    let audioModel = output.data?.mediaDetails.map({ return
//                        AudioPlayerModel(mediadetails: $0)
//                    })
//                    audioModel?.contentUniqID = muvi_uniq_id
//                    self.playAllAudioContent(audioData: audioModel ?? AudioPlayerModel(), content: content)
//                } else {
//                    print("Not A Audio Content")
//                }
//            }
//        }
//    }
//
//    //MARK: - Audio Play
//    func playAllAudioContent(audioData: AudioPlayerModel, content: [ContentList]) {
//        self.appD.currentQueue.removeAll()
//        for index: Int in 0 ..< content.count {
//            let currentSong = QueueModel(name: content[index].contentName ?? "", permalink: content[index].contentUuid ?? "", movieStreamID: content[index].contentUuid ?? "", movieStreamUniqID: content[index].contentUuid ?? "", uniq_id: content[index].contentUuid ?? "", posterUrl: content[index].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: content[index].banners?.mobileApps?[0].fileUrl ?? "", content_types_id: "", cast: ContentSupport.shared.getCastName(castDetails: content[index].castDetails ?? [CastDetails]()), content[index].audioDetails?.isOffline ?? 0)
//            self.appD.currentQueue.append(currentSong)
//        }
//        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
//        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
//        self.appD.currentAudioPlayingId = audioData.contentUniqID ?? ""
//        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
//        if callFromVc == 0 {
//            self.showAudioMiniView?(true)
//        } else if callFromVc == 1 {
//            self.showAudioMiniViewForViewAll?(true)
//        }
//    }
//
//}

//MARK: - Download
extension ContentDetailsSinglePartViewModel {
    
    func checkDownloadContent(data: MuviPlayerModel){
        // Check if user is logged in as guest user then while clicking download button we will show a alert
        if  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil  {
            self.afterloginDownloadButtonClicked = false
            self.showAlertForSuccessPayment()
        } else {
            //Show Download POP Up Here
            var resolutionvideodata = [videoDetails]()
            if data.licenseUrl != "" {
//                self.appD.videoDetailsModel.removeAll()
//                self.appD.videoDetailsModel = M3U8Parser.parse(url: data.hls_url ?? "")
                resolutionvideodata = M3U8Parser.parse(url: data.hls_url ?? "")
            } else {
//                self.appD.videoDetailsModel.removeAll()
//                self.appD.videoDetailsModel = data.videoResolution?.map({ (resolution) -> videoDetails in
//                    return videoDetails(resolution: resolution.resolution ?? "", url: resolution.url ?? "")
//                }) ?? [videoDetails]()
                resolutionvideodata = data.videoResolution?.map({ (resolution) -> videoDetails in
                    return videoDetails(resolution: resolution.resolution ?? "", url: resolution.url ?? "")
                }) ?? [videoDetails]()
            }

            let downloadQuality = BulkDownloadSingleton.shared.getDownloadQualityForChild(videodetails: resolutionvideodata)
            if downloadQuality.0 == true {
                self.downloadVideo(resolution: downloadQuality.1!, videoData: data)
            }
            else {
                if self.appD.videoDetailsModel.count > 0 {
                    self.goToVideoResolutionController?(data,true)
                }
                else {
                    self.showToastMessage?("No resolution")
                    return
                }
            }
        }
    }
    
    //MARK: Download Video
    func downloadVideo(resolution: videoDetails, videoData: MuviPlayerModel){
        var downloadContent = ContentDetailsEntityModel()
        let allowedLabel = Utility.getContentLevel(structureUuid: self.dataAarray[0].structureUuid ?? "")
        downloadContent.contentName = self.dataAarray[0].contentName
        downloadContent.parentName = self.dataAarray[0].contentName
        downloadContent.permalink = self.dataAarray[0].contentUuid ?? ""
        downloadContent.contentLevel = allowedLabel
        downloadContent.contentParentUuid = self.dataAarray[0].contentParentUuid ?? ""
        downloadContent.movieUniqueId = self.dataAarray[0].contentUuid
        downloadContent.movieStreamUniqueId = self.dataAarray[0].contentUuid
        downloadContent.parentPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
        downloadContent.chromeCastPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
        downloadContent.isParent = (self.dataAarray[0].isParent)?.stringValue
        downloadContent.parentBanner =  self.dataAarray[0].banners?.mobileApps?[0].fileUrl
        downloadContent.parentStory = self.dataAarray[0].contentDesc
        downloadContent.contentTypesId = "\(String(describing: self.dataAarray[0].contentAssetType ?? 0))"
        ///downloadContent.downloadStatus = CurrentDownloadEntity.fetchData().count > 0 ? DownloadStatus.pending : DownloadStatus.downloading
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        downloadContent.bulkDownload = "false"
        downloadContent.duration = videoData.duration ?? "00:00:00"
        downloadContent.uploadedUserType = self.dataAarray[0].userType ?? ""
        downloadContent.contentCreatedBy = self.dataAarray[0].contentCreatedBy ?? ""
      
        let subTitleData = videoData.subtitleData?.map({ (subtitle) -> SubtitleDetailsEntityModel in
            let currentSubtitle = SubtitleDetailsEntityModel(movieStreamUniqueId: self.dataAarray[0].contentUuid ?? "", subtitleName: subtitle.subtitleName ?? "", subtitleLangCode: subtitle.languageCode ?? "", subtitleURL: subtitle.subtitleUrl ?? "", languageType: subtitle.languageType ?? "")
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
        
        self.downloadButton.status = .intermediate
        MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: resolution.url, subtitleData: subTitleData, videoDuration: self.dataAarray[0].videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "", bandwidth: resolution.bandWidth)
    }
    
    //MARK: Download Audio
    func downloadAudio(audioChild: ContentList){
        let contentLavel = Utility.getContentLevel(structureUuid: audioChild.structureUuid ?? "")
        var downloadContent = ContentDetailsEntityModel()
        downloadContent.contentName = self.dataAarray[0].contentName
        downloadContent.parentName = audioChild.contentName
        downloadContent.permalink = audioChild.contentUuid ?? ""
        downloadContent.contentLevel = audioChild.contentLevel
        downloadContent.contentParentUuid = audioChild.contentParentUuid ?? ""
        downloadContent.movieUniqueId = audioChild.contentUuid
        downloadContent.movieStreamUniqueId = audioChild.contentUuid
        downloadContent.parentPoster = audioChild.posters?.mobileApps?[0].fileUrl ?? ""
        downloadContent.contentTypesId = "\( audioChild.contentAssetType ?? 0)"
        downloadContent.downloadStatus = DownloadStatus.downloading
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        downloadContent.castDetails = ContentSupport.shared.getSingerName(castDetails: audioChild.castDetails ?? [CastDetails]())
        downloadContent.maturityRating = "\(audioChild.maturityRating ?? 0)"
        downloadContent.bulkDownload = "false"
        downloadContent.duration = audioChild.audioDetails?.duration ?? "00:00"
        downloadContent.uploadedUserType = self.dataAarray[0].userType ?? ""
        downloadContent.contentCreatedBy = self.dataAarray[0].contentCreatedBy ?? ""
      
        guard let audioFileUrl = audioChild.audioDetails?.fileUrl,
              let audioURL = URL(string: audioFileUrl) else{
            print("Invalid URL")
            return
        }
        
        MuviDownloadUtility.fetchContentLength(for: audioURL, completionHandler: { contentLength in
            let actualFileSize = Int64(contentLength) ?? 0
            if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_FREE_SPACE_AVAILABLE_TO_DOWNLOAD_THIS_CONTENT), preferredStyle: .alert)
                let okButton = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil)
                alertController.addAction(okButton)
                self.showAlert?(alertController)
                return
                
            }
            
            MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: audioFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: audioChild.audioDetails?.duration ?? "0:00", fileSize: contentLength)
            self.reloadTableView?(true)
        })
    }
    
    //MARK: Cancel Download
    func cancelDownloadAction(data: CurrentDownloadEntityModel){
        
        if self.downloadButton.status == .downloaded{ return }
        let yes:String = LanguageTranslation.shared.getLangString(key: LanguageKey.YES)
        let no:String = LanguageTranslation.shared.getLangString(key: LanguageKey.NO)
        var _:String = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL_DOWNLOAD)
        let msg:String = LanguageTranslation.shared.getLangString(key: LanguageKey.DO_YOU_WANT_TO_CANCEL_THE_DOWNLOAD)
        
        let alertController = UIAlertController(title: "", message: msg, preferredStyle: .alert)
        let okAction = UIAlertAction(title: yes, style: .destructive) { (alertAction) in
            
            CurrentDownloadEntity.deleteData(with: data)
            let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
            if let currentVideoIndex = VideoDetailsEntity.fetchData(userId: currentUserId).firstIndex(where: {$0.movieStreamUniqueId == data.contentDetails?.movieStreamUniqueId}) {
                let currentVideo = VideoDetailsEntity.fetchData(userId: currentUserId)[currentVideoIndex]
                VideoDetailsEntity.deleteData(with:currentVideo, userId: currentUserId)
            }
            MuviDownloadManager.shared.cancelDownload()
            self.downloadButton.status = .download
            self.reloadTableView?(true)
        }
        let cancelAction = UIAlertAction(title: no, style: .cancel, handler: nil)
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        self.showAlert?(alertController)
        
    }
}

extension ContentDetailsSinglePartViewModel{
  @objc func remindMeApiCalling(contentUuid:String)
  {
    
    if Reachability.isConnectedToNetwork() == true {
      if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
        self.showProgressIndicator?(true)
        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        ApiGateway.shared.remindMe(contentUuid: contentUuid, userUuid: currentUserId) { output, error in
          self.showProgressIndicator?(false)
          if let output = output {
            self.showToastMessage?(output.message ?? "")
            self.setReminder?(true)
          }
          else{
            self.showToastMessage?(error?.errorDescription ?? "")
            if error?.errorCode == 956{
              self.setReminder?(true)
            }
            
          }
        }
       }
        else{
           self.goToLoginPage?(true)
        }
      }
      else{
        //  ProgressIndicator.shared.hide()
        self.noInternet?(true)
      }
  }
}
