//
//  BulkDownload+Playlist.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 27/07/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

//MARK: - Bulk Download for Vod and Aod Playlists
extension MultipartViewModel {
    func bulkDownloadForPlaylist(adminplaylist: AdminPlayListContentList? = nil, userplaylist: PlaylistItem? = nil, childlist: [ContentList], totalchildcount: Int, page: Int = 1, perpage: Int = 20, contenttype: Int, isAdminPlaylist: Bool = false, isUserPlaylist: Bool = false, userPlaylistPoster: String = "") {
       
        if Reachability.isConnectedToNetwork() {
            if defaults.string(forKey: "Keylogin") != nil  ||  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                
                CoreDataHelper.fetchDownloadModelsForUniqueId(with: adminplaylist?.contentUuid ?? "", parentUuid: adminplaylist?.contentUuid ?? "") { downloaddata in
                    if downloaddata != nil {
                        self.cancelDownloadAction(data: downloaddata!)
                        return
                    }
                    else {
                        self.isUserSubscribed { status  in
                            //Already purchased a subscription plan
                            if status, childlist.count > 0 {
                                if #available(iOS 13.0.0, *) {
                                    if contenttype == 2 {
                                        self.showToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_TRACKES_IN_QUEUE))
                                    }
                                    else if contenttype == 1 {
                                        self.showToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_EPISODES_IN_QUEUE))
                                    }
                                    
                                    //Add all child contents to queue
                                    if isAdminPlaylist == true {
                                        self.addPlaylistChildToQueue(childlist: childlist, adminPlaylist: adminplaylist, userPlaylist: nil, totalchildcount: totalchildcount, isAdminPlaylist: isAdminPlaylist, isUserPlaylist: isUserPlaylist)
                                    }
                                    else if isUserPlaylist == true {
                                        self.addPlaylistChildToQueue(childlist: childlist, adminPlaylist: nil, userPlaylist: userplaylist, totalchildcount: totalchildcount, isAdminPlaylist: isAdminPlaylist, isUserPlaylist: isUserPlaylist, userPlaylistPoster: userPlaylistPoster)
                                    }
                                   
                                    return
                                }
                                
                            }
                            //Navigate to subscription plan page
                            else {
                                UserDefaults.standard.set("false", forKey: "subscribed")
                                self.appD.subscriptionPlans.removeAll()
                                self.appD.subscribedPPVPlans.removeAll()
                                self.appD.unsubscribedPPVPlans.removeAll()
                                self.getAllSubscriptionPlans()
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
    
    //Add child to queue if parent playlist is authorized
    func isUserSubscribed(postCompleted: @escaping(Bool) -> Void) {
        ProgressIndicator.shared.show()
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let output = output {
                    if let subscription = output.data?.isSubscriptionEnabled,
                       let isSubscriptionEnabled = subscription.isSubscriptionEnabled,
                       let isUserSubscribed = subscription.isUserSubscribed {
                        postCompleted(!isSubscriptionEnabled || isUserSubscribed)
                        return
                    }
                    
                    postCompleted(false)
                    return
                    
                } else if let error = error {
                    postCompleted(false)
                    return
                }
            }
        }
    }
    
    func getAllSubscriptionPlans() {
        ProgressIndicator.shared.show()
        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
                ProgressIndicator.shared.hide()
                
                if let output = output {
                    let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return PlanListModel(planList: $0) })
                    self.appD.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                    
                    let externalIds = output.subscriptionPlans?.subscriptionPlansList?.compactMap({ return $0.externalPlanId })
                    SubscriptionService.shared.externalIds.removeAll()
                    if externalIds != nil {
                        SubscriptionService.shared.externalIds = externalIds ?? []
                    } else {
                        SubscriptionService.shared.externalIds = []
                    }
                    
                    self.showPaymentAlert?("", true)
                    
                } else if let error = error {
                    self.showPurchaseAlert(code: error.errorCode)
                }
            }
        }
    }
    
    @available(iOS 13.0, *)
    func addPlaylistChildToQueue(childlist: [ContentList], adminPlaylist: AdminPlayListContentList?, userPlaylist: PlaylistItem?, totalchildcount: Int, isAdminPlaylist: Bool = false, isUserPlaylist: Bool = false, userPlaylistPoster: String = "") {
        
        if isAdminPlaylist == true {
            var downloadContentList: [ContentDetailsEntityModel] = []
            var currentDownloadList: [CurrentDownloadEntityModel] = []
            
            for i in 0..<childlist.count {
                let child = childlist[i]
                
                var downloadContent = ContentDetailsEntityModel()
                downloadContent.contentName = child.contentName
                downloadContent.parentName = adminPlaylist?.contentName
                downloadContent.permalink = child.contentUuid
                downloadContent.contentLevel = 2
                downloadContent.contentParentUuid = adminPlaylist?.contentUuid ?? ""
                downloadContent.movieUniqueId = child.contentUuid
                downloadContent.movieStreamUniqueId = child.contentUuid
                downloadContent.parentPoster = adminPlaylist?.posters?.mobileApps?[0].fileUrl
                downloadContent.isParent = (child.contentLevel?.stringValue == "1") ? "2": "1"
                downloadContent.chromeCastPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.parentBanner = adminPlaylist?.banners?.mobileApps?[0].fileUrl
                downloadContent.parentStory = adminPlaylist?.contentDesc
                downloadContent.childName = child.contentName
                downloadContent.childPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.childStory = child.contentDesc
                downloadContent.contentTypesId = "\(String(describing: child.contentAssetType ?? 0))"
                downloadContent.episodeNumber = adminPlaylist?.contentUuid ?? ""
                downloadContent.contentRootParentUuid = adminPlaylist?.contentUuid ?? ""
                downloadContent.seasonName = adminPlaylist?.contentName ?? ""
                downloadContent.seasonNumber = adminPlaylist?.contentUuid ?? ""
                downloadContent.seasonPoster = adminPlaylist?.posters?.mobileApps?[0].fileUrl
                downloadContent.castDetails = ContentSupport.shared.getSingerName(castDetails: child.castDetails ?? [CastDetails]())
                downloadContent.isAdminPlaylist = isAdminPlaylist
                downloadContent.isUserPlaylist = isUserPlaylist
                downloadContent.isContentParent = child.contentLevel ?? 0
                downloadContent.structureUuid = child.structureUuid ?? ""
                downloadContent.downloadStatus = DownloadStatus.downloading
                downloadContent.userId = UserDefaults.standard.string(forKey: "id")
                downloadContent.bulkDownload = "true"
                downloadContent.addToQueue = true
                downloadContent.isContentParent = child.contentLevel ?? 0
                downloadContent.duration =  child.contentAssetType == 1 ? child.videoDetails?.duration ?? "00:00" : child.audioDetails?.duration ?? "00:00"
                downloadContent.uploadedUserType = child.userType
                downloadContent.contentCreatedBy = child.contentCreatedBy
              
                downloadContentList.append(downloadContent)
                currentDownloadList.append(CurrentDownloadEntityModel(contentDetails: downloadContent, downloadStatus: downloadContent.downloadStatus ?? DownloadStatus.downloading))
                
                self.bulkdownload.insertUpdateModels(status: "1", parentUUID: adminPlaylist?.contentUuid ?? "", contentUUID: child.contentUuid ?? "")
            }
            
            // Save all together in a background thread
            saveAllModels(downloadContentList: downloadContentList, currentDownloadList: currentDownloadList) {
                let downloadContent = downloadContentList
                Task {
                    await self.downloadChildData(parentuuid: adminPlaylist?.contentUuid ?? "", childlist: childlist, totalchildcount: totalchildcount, allowedlevel: 2, downloadcontent: downloadContent, isAdminPlaylist: isAdminPlaylist, isUserPlaylist: isUserPlaylist)
                }
            }
        }
        else if isUserPlaylist == true {
            var downloadContentList: [ContentDetailsEntityModel] = []
            var currentDownloadList: [CurrentDownloadEntityModel] = []
            
            for i in 0..<childlist.count {
                let child = childlist[i]
                
                var downloadContent = ContentDetailsEntityModel()
                downloadContent.contentName = child.contentName
                downloadContent.parentName = userPlaylist?.playlistName
                downloadContent.permalink = child.contentUuid
                downloadContent.contentLevel = 2
                downloadContent.contentParentUuid = userPlaylist?.playlistUuid ?? ""
                downloadContent.movieUniqueId = child.contentUuid
                downloadContent.movieStreamUniqueId = child.contentUuid
                downloadContent.parentPoster = userPlaylistPoster
                downloadContent.isParent = (child.contentLevel?.stringValue == "1") ? "2": "1"
                downloadContent.chromeCastPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.parentBanner = userPlaylistPoster
                downloadContent.parentStory = userPlaylist?.playlistDescription
                downloadContent.childName = child.contentName
                downloadContent.childPoster = child.posters?.mobileApps?[0].fileUrl
                downloadContent.childStory = child.contentDesc
                downloadContent.contentTypesId = "\(String(describing: child.contentAssetType ?? 0))"
                downloadContent.episodeNumber = userPlaylist?.playlistUuid ?? ""
                downloadContent.contentRootParentUuid = userPlaylist?.playlistUuid ?? ""
                downloadContent.seasonName = userPlaylist?.playlistName ?? ""
                downloadContent.seasonNumber = userPlaylist?.playlistUuid ?? ""
                downloadContent.seasonPoster = userPlaylistPoster
                downloadContent.castDetails = ContentSupport.shared.getSingerName(castDetails: child.castDetails ?? [CastDetails]())
                downloadContent.isAdminPlaylist = isAdminPlaylist
                downloadContent.isUserPlaylist = isUserPlaylist
                downloadContent.isContentParent = child.contentLevel ?? 0
                downloadContent.structureUuid = child.structureUuid ?? ""
                downloadContent.downloadStatus = DownloadStatus.downloading
                downloadContent.userId = UserDefaults.standard.string(forKey: "id")
                downloadContent.bulkDownload = "true"
                downloadContent.addToQueue = true
                downloadContent.isContentParent = child.contentLevel ?? 0
                downloadContent.duration =  child.contentAssetType == 1 ? child.videoDetails?.duration ?? "00:00" : child.audioDetails?.duration ?? "00:00"
                downloadContent.uploadedUserType = child.userType
                downloadContent.contentCreatedBy = child.contentCreatedBy
              
                downloadContentList.append(downloadContent)
                currentDownloadList.append(CurrentDownloadEntityModel(contentDetails: downloadContent, downloadStatus: downloadContent.downloadStatus ?? DownloadStatus.downloading))
                
                self.bulkdownload.insertUpdateModels(status: "1", parentUUID: userPlaylist?.playlistUuid ?? "", contentUUID: child.contentUuid ?? "")
            }
            
            // Save all together in a background thread
            saveAllModels(downloadContentList: downloadContentList, currentDownloadList: currentDownloadList) {
                let downloadContent = downloadContentList
                Task {
                    await self.downloadChildData(parentuuid: userPlaylist?.playlistUuid ?? "", childlist: childlist, totalchildcount: totalchildcount, allowedlevel: 2, downloadcontent: downloadContent, isAdminPlaylist: isAdminPlaylist, isUserPlaylist: isUserPlaylist)
                }
            }
        }
    }
}
