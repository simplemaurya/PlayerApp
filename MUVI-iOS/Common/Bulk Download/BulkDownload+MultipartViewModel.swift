//
//  BulkDownload+MultipartViewModel.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 26/04/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

//MARK: - Bulk Download for Vod and Aod Nested Content
extension MultipartViewModel {
    
    func bulkDownloadForParent(allowedlevel: Int, parentuuid: String, childlist: [ContentList], totalchildcount: Int, seasonList: [ContentList]?, page: Int = 1, perpage: Int = 20, contenttype: Int) {
       
        if Reachability.isConnectedToNetwork() {
            if defaults.string(forKey: "Keylogin") != nil  ||  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                
                CoreDataHelper.fetchDownloadModelsForUniqueId(with: parentuuid, parentUuid: parentuuid) { downloaddata in
                    if downloaddata != nil {
                        self.cancelDownloadAction(data: downloaddata!)
                        return
                    }
                    else {
                        self.isParentAuthorized(allowedlevel: allowedlevel, parentuuid: parentuuid) { status  in
                            if status, childlist.count > 0 {
                                if #available(iOS 13.0.0, *) {
                                    if contenttype == 2 {
                                        self.showToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKES_IN_QUEUE))
                                    }
                                    else if contenttype == 1 {
                                        self.showToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_IN_QUEUE))
                                    }
                                    
                                    if allowedlevel == 3 {
                                        if let selectedSeason = seasonList?.filter({$0.contentUuid == parentuuid}) {
                                            self.seasonName = selectedSeason[0].contentName ?? ""
                                            self.seasonNumber = selectedSeason[0].contentUuid ?? ""
                                            self.seasonPoster = selectedSeason[0].posters?.mobileApps?[0].fileUrl ?? ""
                                        }
                                    }
                                    
                                    //Add all child contents to queue
                                    self.addChildToQueue(allowedlevel: allowedlevel, childlist: childlist, parentuuid: parentuuid, totalchildcount: totalchildcount, seasonName: self.seasonName, seasonNumber: self.seasonNumber, seasonPoster: self.seasonPoster)
                                    
                                    return
                                }
                                
                            }
                            return
                        }
                    }
                }
            }
            else {
                self.goToLoginPage?(true)
            }
        }
        else {
          self.noInternet?(true)
        }
    }
    
    //Add child to queue if parent is authorized
    func isParentAuthorized(allowedlevel: Int, parentuuid: String, postCompleted: @escaping(Bool) -> Void) {
        if Reachability.isConnectedToNetwork() {
            ProgressIndicator.shared.show()
            
            var user_id = ""
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            } else {
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                } else {
                    ProgressIndicator.shared.hide()
                    postCompleted(false)
                    return
                }
            }
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: parentuuid) { response, error in
                if let response = response {
                    ProgressIndicator.shared.hide()
                    
                    let isAuthorized = response.data?.isAuthorized?.authorized ?? 0
                   
                    if isAuthorized == 1{
                        postCompleted(true)
                        return
                    }
                    else if isAuthorized == 0 || isAuthorized == 2 {
                        let monetizationMethods = response.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                         self.isSubscriptionEnable(allowedlevel: allowedlevel, monetizationMethods: monetizationMethods, bulkDownload: true, contentUuid: parentuuid)
                        postCompleted(false)
                        return
                    }
                   
                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                    postCompleted(false)
                    return
                    
                }
                else {
                    self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
                    postCompleted(false)
                    return
                    
                }
            }
        }
        else {
            self.noInternet?(true)
        }
    }
}

//MARK: - Add all child to queue
extension MultipartViewModel {
    @available(iOS 13.0, *)
    func addChildToQueue(allowedlevel: Int = 0, childlist: [ContentList], parentuuid: String, totalchildcount: Int, seasonName: String, seasonNumber: String, seasonPoster: String) {
        if allowedlevel == 2 {
            var downloadContentList: [ContentDetailsEntityModel] = []
            var currentDownloadList: [CurrentDownloadEntityModel] = []
            
            for i in 0..<childlist.count {
                let child = childlist[i]
                let contentLevel = Utility.getContentLevel(structureUuid: child.structureUuid ?? "")
                var downloadContent = ContentDetailsEntityModel()
                
                print("$$$ episodeContentList", self.episodeContentList)
                print("$$$ child", child)
                
                downloadContent.contentName = child.contentName
                downloadContent.parentName = self.episodeContentList?.contentName
                downloadContent.permalink = child.contentUuid
                downloadContent.contentLevel = contentLevel
                downloadContent.contentParentUuid = child.contentParentUuid
                downloadContent.movieUniqueId = child.contentUuid
                downloadContent.movieStreamUniqueId = child.contentUuid
                downloadContent.parentPoster = self.episodeContentList?.posters?.mobileApps?[0].fileUrl
                downloadContent.isParent = (child.contentLevel?.stringValue == "1") ? "2": "1"
                downloadContent.chromeCastPoster = self.childForDownload?.posters?.mobileApps?[0].fileUrl
                downloadContent.parentBanner = self.episodeContentList?.banners?.mobileApps?[0].fileUrl
                downloadContent.parentStory = self.episodeContentList?.contentDesc
                downloadContent.seasonName = self.episodeContentList?.contentName
                downloadContent.childName = child.contentName
                downloadContent.childPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.childStory = child.contentDesc
                downloadContent.contentTypesId = "\(String(describing: child.contentAssetType ?? 0))"
                downloadContent.seasonNumber = self.episodeContentList?.contentUuid ?? ""
                downloadContent.seasonPoster = self.episodeContentList?.posters?.mobileApps?[0].fileUrl
                downloadContent.episodeNumber = child.contentUuid
                downloadContent.contentRootParentUuid = child.rootParentUuid ?? ""
                downloadContent.structureUuid = child.structureUuid ?? ""
                downloadContent.downloadStatus = DownloadStatus.downloading
                downloadContent.userId = UserDefaults.standard.string(forKey: "id")
                downloadContent.bulkDownload = "true"
                downloadContent.duration =  child.contentAssetType == 1 ? child.videoDetails?.duration ?? "00:00" : child.audioDetails?.duration ?? "00:00"
                downloadContent.uploadedUserType = child.userType ?? ""
                downloadContent.contentCreatedBy = child.contentCreatedBy ?? ""
              
                downloadContentList.append(downloadContent)
                currentDownloadList.append(CurrentDownloadEntityModel(contentDetails: downloadContent, downloadStatus: downloadContent.downloadStatus ?? DownloadStatus.downloading))
                
                self.bulkdownload.insertUpdateModels(status: "1", parentUUID: parentuuid, contentUUID: child.contentUuid ?? "")
            }
            
            // Save all together in a background thread
            saveAllModels(downloadContentList: downloadContentList, currentDownloadList: currentDownloadList) {
              let downloadContent = downloadContentList
                Task {
                    await self.downloadChildData(parentuuid: parentuuid, childlist: childlist, totalchildcount: totalchildcount, allowedlevel: allowedlevel, downloadcontent: downloadContent)
                }
            }
        }
        else if allowedlevel == 3 {
            var downloadContentList: [ContentDetailsEntityModel] = []
            var currentDownloadList: [CurrentDownloadEntityModel] = []
            
            for i in 0..<childlist.count {
                let child = childlist[i]
                let contentLevel = Utility.getContentLevel(structureUuid: child.structureUuid ?? "")
                var downloadContent = ContentDetailsEntityModel()
                downloadContent.contentName = child.contentName
                downloadContent.parentName = self.ParentContentList?.contentName
                downloadContent.permalink = child.contentUuid ?? ""
                downloadContent.contentLevel = contentLevel
                downloadContent.contentParentUuid = child.contentParentUuid
                downloadContent.movieUniqueId = child.contentUuid
                downloadContent.movieStreamUniqueId = child.contentUuid
                downloadContent.parentPoster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl
                downloadContent.isParent = (child.contentLevel?.stringValue == "1") ? "2": "1"
                downloadContent.chromeCastPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.parentBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
                downloadContent.parentStory = self.episodeContentList?.contentDesc
                downloadContent.seasonName = seasonName
                downloadContent.childName = child.contentName
                downloadContent.childPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.childStory = child.contentDesc
                downloadContent.contentTypesId = "\(String(describing: child.contentAssetType ?? 0))"
                downloadContent.seasonNumber = seasonNumber
                downloadContent.seasonPoster = seasonPoster
                downloadContent.episodeNumber = child.contentUuid
                downloadContent.contentRootParentUuid = child.rootParentUuid ?? ""
                downloadContent.structureUuid = child.structureUuid ?? ""
                downloadContent.downloadStatus = DownloadStatus.downloading
                downloadContent.userId = UserDefaults.standard.string(forKey: "id")
                downloadContent.bulkDownload = "true"
                downloadContent.duration =  child.contentAssetType == 1 ? child.videoDetails?.duration ?? "00:00" : child.audioDetails?.duration ?? "00:00"
                downloadContent.uploadedUserType = child.userType ?? ""
                downloadContent.contentCreatedBy = child.contentCreatedBy ?? ""
              
                downloadContentList.append(downloadContent)
                currentDownloadList.append(CurrentDownloadEntityModel(contentDetails: downloadContent, downloadStatus: downloadContent.downloadStatus ?? DownloadStatus.downloading))
                
                self.bulkdownload.insertUpdateModels(status: "1", parentUUID: parentuuid, contentUUID: child.contentUuid ?? "")
            }
            
            // Save all together in a background thread
            saveAllModels(downloadContentList: downloadContentList, currentDownloadList: currentDownloadList) {
              let downloadContent = downloadContentList
                Task {
                    await self.downloadChildData(parentuuid: parentuuid, childlist: childlist, totalchildcount: totalchildcount, allowedlevel: allowedlevel, downloadcontent: downloadContent)
                }
            }
        }
    }

    func saveAllModels(downloadContentList: [ContentDetailsEntityModel], currentDownloadList: [CurrentDownloadEntityModel], completion: @escaping () -> Void) {
        CoreDataHelper.saveAllModels(downloadContentList) {
            completion()
        }
    }

    @available(iOS 13.0.0, *)
    func downloadChildData(parentuuid: String, childlist: [ContentList], totalchildcount: Int, allowedlevel: Int, downloadcontent: [ContentDetailsEntityModel], isAdminPlaylist: Bool = false, isUserPlaylist: Bool = false) async {
        for (index, eachChild) in childlist.enumerated() {
            
            var currentDownloadContent = ContentDetailsEntityModel()
            if index < downloadcontent.count {
                currentDownloadContent = downloadcontent[index]
            }
            
            // Check if content already exists in coredata or deleted
            if let content = await CoreDataHelper.fetchModelsForUniqueIdAsync(with: currentDownloadContent.movieStreamUniqueId ?? "", parentUuid: currentDownloadContent.contentParentUuid ?? "") {
            } else {
                continue
            }
            
            //After saving all child to queue, start calling media details api for each child content
            let (videodata, audiodata, status, resolution, downloadcontent, videotype) = await self.getMediaDetailsAsync(parentuuid: parentuuid, contentuuid: eachChild.contentUuid ?? "", childdata: eachChild, totalchildcount: totalchildcount, index: index, downloadcontent: currentDownloadContent)
            
            //Download video/audio playlist
            if isAdminPlaylist == true || isUserPlaylist == true {
                if videodata != nil && audiodata == nil {
                    self.downloadPlaylistVideo(resolution: resolution ?? videoDetails(), videoData: videodata ?? MuviPlayerModel(), isBulkDownload: true, index: index, downloaddata: currentDownloadContent, childdownloaddata: childlist[index], videotype: videotype)
                } else if videodata == nil && audiodata != nil {
                    self.downloadPlaylistAudio(index: 0, frombulkdownload: true, downloaddata: currentDownloadContent, childdownloaddata: childlist[index], parentdata: nil, audioDetails: audiodata)
                }
            }
            else { //Download video/audio child
                if videodata != nil && audiodata == nil {
                    self.downloadVideo(resolution: resolution ?? videoDetails(), videoData: videodata ?? MuviPlayerModel(), isBulkDownload: true, index: index, downloaddata: currentDownloadContent, videotype: videotype)
                } else if videodata == nil && audiodata != nil {
                    self.downloadAudio(index: 0, frombulkdownload: true, childIndex: index, downloaddata: currentDownloadContent, contentLevel: allowedlevel, audioDetails: audiodata)
                }
            }
            //Delay for 2 seconds in downloading each content for better execution
            try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
        }
    }
    
    // This function wraps the original getMediaDetails method and converts it to use async/await
    @available(iOS 13.0.0, *)
    func getMediaDetailsAsync(parentuuid: String, contentuuid: String, childdata: ContentList, totalchildcount: Int, index: Int = 0, downloadcontent: ContentDetailsEntityModel?) async -> (MuviPlayerModel?, AudioPlayerModel?, Bool, videoDetails?, ContentList?, String) {
        await withCheckedContinuation { continuation in
            var isResumed = false
            
            self.getMediaDetails(contentuuid: contentuuid, childdata: childdata) { videodata, audiodata, status, resolution, downloadcontent, videotype  in
                guard !isResumed else { return }
                isResumed = true
                
                continuation.resume(returning: (videodata, audiodata, status, resolution, downloadcontent, videotype))
            }
        }
    }
    
    // Fetch media details for download
    func getMediaDetails(contentuuid: String, childdata: ContentList, postCompleted: @escaping(MuviPlayerModel?, AudioPlayerModel?, Bool, videoDetails?, ContentList?, String) -> Void) {
        if Reachability.isConnectedToNetwork() {
            ApiGateway.shared.getVideoMediaDetails(contentuuid){ (output, error) in
                if let output = output {
                    
                    if output.data?.mediaDetails?.noOfActiveDevice ?? 0 >= output.data?.mediaDetails?.totalStreamingDevices ?? 0 {
                        self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.STREAM_RESTRICTION))
                        return
                    }
                    
                    let contentType = output.data?.mediaDetails?.contentAssetType
                    
                    // For Video
                    if contentType == 1 {
                        let videoData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        
                        videoData?.contentUniqID = contentuuid
                        videoData?.preferredSubtitle = output.data?.mediaDetails?.videoDetails?.preferredSubtitle
                        UserDefaults.standard.set(videoData?.download_status, forKey: "download_status")
                        UserDefaults.standard.synchronize()
                        
                        if videoData?.videoUrl != "" {
                            self.actualUrl = URL(string: (videoData?.videoUrl)!)
                            
                            if videoData?.studioApprovedUrl != ""{
                                self.movieUrls = videoData?.studioApprovedUrl ?? ""
                                self.video_type = "mlv"
                            } else {
                                self.movieUrls = videoData?.videoUrl ?? ""
                                self.video_type = "mp4"
                            }
                           
                            let resolutiondata = self.getResolutionData(data: videoData, isBulkDownload: true)
                            postCompleted(videoData ?? MuviPlayerModel(), nil, true, resolutiondata, childdata, "")
                            return
                        }
                        
                        else if videoData?.hls_url != "" {
                            self.actualUrl = URL(string: (videoData?.hls_url)!)
                            self.movieUrls = videoData?.hls_url ?? ""
                            self.video_type = "hls"
                            let resolutiondata = self.getResolutionData(data: videoData, isBulkDownload: true)
                            postCompleted(videoData ?? MuviPlayerModel(), nil, true, resolutiondata, childdata, self.video_type)
                            return
                        }
                    }
                    // Audio
                    else if contentType == 2 {
                        let audioData = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        
                        audioData?.contentUniqID = contentuuid
                       
                        postCompleted(nil, audioData ?? AudioPlayerModel(), true, nil, childdata, "")
                        return
                    }
                    
                    postCompleted(nil, nil, true, nil, nil, "")
                    return
                }
                
                self.showToastMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.UNABLE_TO_DOWNLOAD))
                postCompleted(nil, nil, false, nil, nil, "")
                return
            }
        }
        else {
            self.noInternet?(true)
        }
    }
    
    //Fetch all child contents
    func getAllChildData(parentUuid: String, page: Int = 1, perPage: Int = 50, fromBulkDownload: Bool = false, allowedlevel: Int) {
        guard Reachability.isConnectedToNetwork() else { return }

        ProgressIndicator.shared.show()
        ApiGateway.shared.getAllChildContentList(parentUuid: parentUuid, page: page, perPage: perPage) { output, response, currentPage, error in
            if let output = output {
                if let childList = output.childList?.childList?.childContent {
                    self.allFetchedChildContents.append(contentsOf: childList)
                    
                    let totalCount = output.childList?.pageInfo?.totalCount ?? 0
                    
                    // If more data to fetch, call recursively
                    if self.allFetchedChildContents.count < totalCount {
                        self.getAllChildData(parentUuid: parentUuid, page: page + 1, perPage: perPage, fromBulkDownload: fromBulkDownload, allowedlevel: allowedlevel)
                    } else {
                        print("✅ All \(totalCount) items fetched.")
                        ProgressIndicator.shared.hide()
                        self.reloadingAllChildData(parentUuid: parentUuid, allChildOutput: self.allFetchedChildContents, totalChild: totalCount, page: page, isFromCache: false, fromBulkDownload: fromBulkDownload, allowedlevel: allowedlevel)
                    }
                }
                else {
                    ProgressIndicator.shared.hide()
                }
            } else {
                ProgressIndicator.shared.hide()
                self.showToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING))
            }
        }
    }

    
    //Reloading Episode Data
    func reloadingAllChildData(parentUuid: String, allChildOutput: [ContentList], totalChild: Int, page : Int, isFromCache : Bool, fromBulkDownload: Bool = false, allowedlevel: Int) {
        self.allFetchedChildContents.removeAll()
        self.setAllChildResponse?(parentUuid, allChildOutput, totalChild, page, false, fromBulkDownload, allowedlevel)
    }
    
    //Fetch Video Resolution Data
    func getResolutionData(data: MuviPlayerModel?, isBulkDownload: Bool = false) -> videoDetails? {
        var resolutionvideodata = [videoDetails]()
        
        if data?.licenseUrl != "" {
            resolutionvideodata = M3U8Parser.parse(url: data?.hls_url ?? "")
        } else {
            resolutionvideodata = data?.videoResolution?.map({ (resolution) -> videoDetails in
                return videoDetails(resolution: resolution.resolution ?? "", url: resolution.url ?? "")
            }) ?? [videoDetails]()

        }
        
        // Get download quality from setting & preference
        if isBulkDownload {
            let downloadQuality = BulkDownloadSingleton.shared.getDownloadQualityForChild(videodetails: resolutionvideodata)
            if (downloadQuality.1 != nil) {
                return downloadQuality.1
            }
            else {
                return downloadQuality.1
            }
        }
        else {
            let downloadQuality = BulkDownloadSingleton.shared.getDownloadQualityForChild(videodetails: resolutionvideodata)
            if downloadQuality.0 == true {
                return downloadQuality.1
            }
            
            return downloadQuality.1
        }
    }
}
