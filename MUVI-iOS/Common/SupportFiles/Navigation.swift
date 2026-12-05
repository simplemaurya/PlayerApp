//
//  Navigation.swift
//  MUVI-iOS
//
//  Created by Dheeraj Kumar Mani on 28/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class Navigation  {
    static let shared = Navigation()
    
    public struct Model {
        public var permalink: String? = ""
        
        public var contentUuid: String? = ""
        
        public var contentName: String? = ""
        
        public var contentDescription: String? = ""
        
        public var contentTypeId: Int? = 0
        
        public var allowedLevel: Int? = 0
        
        public var structureUuid: String? = ""
        
        public var contentParentUuid: String? = ""
        
        public var rootParentUuid: String? = ""
        
        public var mainParentUuid: String? = ""
        
        public var path: String? = ""

        public var videoPosterUrl: String? = ""
        
        public var audioPosterUrl: String? = ""
        
        public var documentUrl: String? = ""

        public var isPlaylist: Int? = 0
        
        public var contentCreatedBy: String? = ""
        
        public var userType: String? = ""
        
        public var isParent: Int? = 0
      
        public var recentlyWatchedContent : Bool = false
        
        init (){}
        
        init(content: ContentList) {
            self.contentUuid = content.contentUuid
            self.contentName = content.contentName
            self.contentDescription = content.contentDesc
            self.contentTypeId = content.contentAssetType
            self.structureUuid = content.structureUuid
            self.contentParentUuid = content.contentParentUuid
            self.rootParentUuid = content.rootParentUuid
            self.path = content.path
            self.videoPosterUrl = content.banners?.mobileApps?[0].fileUrl
            self.audioPosterUrl = content.posters?.mobileApps?[0].fileUrl
            self.isPlaylist = content.isPlaylist
            self.contentCreatedBy = content.contentCreatedBy
            self.userType = content.userType
        }
        
        init(content: SearchModelData) {
            self.contentUuid = content.movieID
            self.contentName = content.movieName
            self.contentDescription = content.desc
            self.contentTypeId = content.contentAssetType
            self.structureUuid = content.structureUuid
            self.contentParentUuid = content.contentParentUuid
            self.rootParentUuid = content.rootParentUuid
            self.path = content.path
            self.videoPosterUrl = content.bannerImage
            self.audioPosterUrl = content.posterImage
            self.isPlaylist = content.isPlaylist
            self.contentCreatedBy = content.contentCreatedBy
            self.userType = content.userType
        }
        
        init(content: ViewAllViewModel) {
            self.contentUuid = content.permalink
            self.contentName = content.name
            self.contentDescription = content.description
            self.contentTypeId = content.contentAssetType
            self.structureUuid = content.structureuuid
            self.contentParentUuid = content.contentParentUuid
            self.rootParentUuid = content.rootParentUuid
            self.path = content.path
            self.videoPosterUrl = content.bannerUrl
            self.audioPosterUrl = content.poster_url
            self.isPlaylist = content.isPlaylist
            self.contentCreatedBy = content.contentCreatedBy
            self.userType = content.userType
        }
    }
    
    func isEndLevelChildToPlay(isParentRoot: Bool, with allowedLevel: Int) -> Bool {
        if (isParentRoot && allowedLevel == 2) || (!isParentRoot && allowedLevel == 3) {
            return true
        } else { return false }
    }
    
    func deviceVideoLisitingVC() -> DeviceVideoListingViewController {
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        // destination.videoURL = selectedVideo
        // let navCon:UINavigationController = UINavigationController(rootViewController: destination)
        // navCon.modalPresentationStyle = .fullScreen
        
        return viewController
    }
    
    func minisVideoTrimmingVC() -> MinisVideoTrimViewController {
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_VIEW_CONTROLLER) as! MinisVideoTrimViewController
        // destination.videoURL = selectedVideo
        viewController.navTitle = "New Mini"
        // let navCon:UINavigationController = UINavigationController(rootViewController: destination)
        // navCon.modalPresentationStyle = .fullScreen
        
        return viewController
    }
    
    /*
    func minisVideoCameraVC() -> MinisVideoCameraViewController {
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.videoCamera) as! MinisVideoCameraViewController
        return viewController

    }*/
}

//MARK: - For Phoenix Template
extension Navigation {
    func documentDetailsVC(for selectedContent: Navigation.Model?) -> PhoenixDocumentDetailsViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixDocumentDetailsViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.name = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.audioPosterUrl
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    func multipartDocumentDetailsVC(for selectedContent: Navigation.Model?) -> PhoenixMultipartDocumentDetailsViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_MULTIPART_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartDocumentDetailsViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.structureUuid = selectedContent?.structureUuid ?? ""
        if selectedContent?.allowedLevel == 2, (selectedContent?.contentParentUuid ?? "" == ""){
            viewController.contentParentUuid = selectedContent?.rootParentUuid ?? ""
        } else {
            viewController.contentParentUuid = selectedContent?.contentParentUuid ?? ""
        }
        viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
        viewController.path = selectedContent?.path ?? ""
        viewController.poster = selectedContent?.videoPosterUrl ?? ""
        
        if selectedContent?.allowedLevel == 2 {
            viewController.mainParentUuid = selectedContent?.contentUuid ?? ""
        }
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    func singlePartVideoDetailsVC(for selectedContent: Navigation.Model?) -> PhoenixDetailsPageViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.name = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.videoPosterUrl ?? ""
        viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
        viewController.contentType = selectedContent?.contentTypeId ?? 1
      
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
        
    }
    
    func multiPartVideoDetailsVC(for selectedContent: Navigation.Model?) -> PhoenixMultipartDetailsViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.structureUuid = selectedContent?.structureUuid ?? ""
        if selectedContent?.allowedLevel == 2, (selectedContent?.contentParentUuid ?? "" == ""){
            viewController.contentParentUuid = selectedContent?.rootParentUuid ?? ""
        } else {
            viewController.contentParentUuid = selectedContent?.contentParentUuid ?? ""
        }
        viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
        viewController.path = selectedContent?.path ?? ""
        viewController.poster = selectedContent?.videoPosterUrl ?? ""
        viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
        
        if selectedContent?.allowedLevel == 2 {
            viewController.mainParentUuid = selectedContent?.contentUuid ?? ""
        }
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    func singlePartAudioDetailsVC(for selectedContent: Navigation.Model?) -> PhoenixAudioDetailsPageViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.name = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.audioPosterUrl
        viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
      
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    func multiPartAudioDetailsVC(for selectedContent: Navigation.Model?) -> PhoenixMultipartAudioDetailsViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.audioPosterUrl ?? ""
        viewController.structureUuid = selectedContent?.structureUuid ?? ""
        viewController.contentParentUuid = selectedContent?.contentParentUuid ?? selectedContent?.rootParentUuid ?? ""
        viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
        viewController.path = selectedContent?.path ?? ""
        
        if selectedContent?.allowedLevel == 3 {
            viewController.isSeason = true
        }
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
   func channelDetailsVC(for selectedContent: Navigation.Model?) -> EPGDetailsPageViewController {
      let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsPageViewController, from: .EPG) as! EPGDetailsPageViewController
      viewController.permalink = selectedContent?.contentUuid ?? ""
      viewController.contentName = selectedContent?.contentName ?? ""
    //  viewController.contentDesc = selectedContent?.contentDescription ?? ""
      viewController.poster = selectedContent?.audioPosterUrl ?? ""
      viewController.banner = selectedContent?.videoPosterUrl ?? ""
      viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
      viewController.hidesBottomBarWhenPushed = true
      
      if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
          viewController.contentCreatedBy = contentCreatedBy
      }
      if let userType = selectedContent?.userType, userType != "" {
          viewController.userType = userType
      }
      
      return viewController
  }
    
    func videoPlaylistVC(for selectedContent: Navigation.Model?) -> PhoenixVideoPlaylistViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_VIDEO_PLAYLIST_VC) as! PhoenixVideoPlaylistViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.contentDesc = selectedContent?.contentDescription ?? ""
        viewController.poster = selectedContent?.videoPosterUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    
    func audioPlaylistVC(for selectedContent: Navigation.Model?) -> PhoenixAudioPlayListViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_AUDIO_PLAYLIST_AUDIO_VC) as! PhoenixAudioPlayListViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.contentDesc = selectedContent?.contentDescription ?? ""
        viewController.poster = selectedContent?.audioPosterUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    func documentPlaylistVC(for selectedContent: Navigation.Model?) -> PhoenixDocumentPlayListViewContoller {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_DOCUMENT_PLAYLIST_VC) as! PhoenixDocumentPlayListViewContoller
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.contentDesc = selectedContent?.contentDescription ?? ""
      //  viewController.poster = selectedContent?.audioPosterUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
}

//MARK: - For Raiden Template
extension Navigation {
    func raidenSinglePartVodVC(for selectedContent: Navigation.Model?) -> RaidenSinglePartVideoViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.name = selectedContent?.contentName ?? ""
        viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
        viewController.contentType = selectedContent?.contentTypeId ?? 1

        if let banner = selectedContent?.videoPosterUrl {
            if banner != "" {
                viewController.poster =  banner
            } else {
                viewController.poster = selectedContent?.audioPosterUrl
            }
        } else {
            viewController.poster = selectedContent?.audioPosterUrl
        }
        
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
    
    func raidenMultiPartVodVC(for selectedContent: Navigation.Model?) -> RaidenMultipartVideoViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.structureUuid = selectedContent?.structureUuid ?? ""
        viewController.path = selectedContent?.path ?? ""
        viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
      
        if selectedContent?.allowedLevel == 2, (selectedContent?.contentParentUuid ?? "" == ""){
            viewController.contentParentUuid = selectedContent?.rootParentUuid ?? ""
        } else {
            viewController.contentParentUuid = selectedContent?.contentParentUuid ?? ""
        }
        viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
       
        if let banner = selectedContent?.videoPosterUrl {
            if banner != "" {
                viewController.poster =  banner
            } else {
                viewController.poster = selectedContent?.audioPosterUrl ?? ""
            }
        } else {
            viewController.poster = selectedContent?.audioPosterUrl ?? ""
        }
        
        viewController.mainParentUuid = viewController.rootParentUuid
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
    
    func raidenSinglePartAodVC(for selectedContent: Navigation.Model?) -> RaidenSinglepartAudioViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.name = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.audioPosterUrl
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
    
    func raidenMultiPartAodVC(for selectedContent: Navigation.Model?) -> RaidenMultipartAudioViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.audioPosterUrl ?? ""
        viewController.structureUuid = selectedContent?.structureUuid ?? ""
        viewController.path = selectedContent?.path ?? ""
       
        if selectedContent?.allowedLevel == 2 {
            viewController.isSeason = false
            viewController.contentParentUuid = ""
            viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
            viewController.mainParentUuid = selectedContent?.contentUuid ?? ""
        }
        else if selectedContent?.allowedLevel == 3 {
            viewController.isSeason = true
            viewController.contentParentUuid = selectedContent?.contentParentUuid ?? ""
            viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
            viewController.mainParentUuid = selectedContent?.contentUuid ?? ""
        }
        
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
    
    
    func raidenSinglePartDocDetailsVC(for selectedContent: Navigation.Model?) -> RaidenSinglePartDocumentViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_DOC_VC) as! RaidenSinglePartDocumentViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.name = selectedContent?.contentName ?? ""
        viewController.poster = selectedContent?.audioPosterUrl
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
    func raidenMultipartDocDetailsVC(for selectedContent: Navigation.Model?) -> RaidenMultiPartDocumentViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_DOC_VC) as! RaidenMultiPartDocumentViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.structureUuid = selectedContent?.structureUuid ?? ""
        if selectedContent?.allowedLevel == 2, (selectedContent?.contentParentUuid ?? "" == ""){
            viewController.contentParentUuid = selectedContent?.rootParentUuid ?? ""
        } else {
            viewController.contentParentUuid = selectedContent?.contentParentUuid ?? ""
        }
        viewController.rootParentUuid = selectedContent?.rootParentUuid ?? ""
        viewController.path = selectedContent?.path ?? ""
        viewController.poster = selectedContent?.videoPosterUrl ?? ""
        
        if selectedContent?.allowedLevel == 2 {
            viewController.mainParentUuid = selectedContent?.contentUuid ?? ""
        }
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = selectedContent?.userType, userType != "" {
            viewController.userType = userType
        }
        
        return viewController
    }
    
  func raidenChannelDetailsVC(for selectedContent: Navigation.Model?) -> EPGDetailsRaidenViewController {
     let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
     viewController.permalink = selectedContent?.contentUuid ?? ""
     viewController.contentName = selectedContent?.contentName ?? ""
  //   viewController.contentDesc = selectedContent?.contentDescription ?? ""
     viewController.poster = selectedContent?.audioPosterUrl ?? ""
     viewController.banner = selectedContent?.videoPosterUrl ?? ""
     viewController.recentlyWatchedContent = selectedContent?.recentlyWatchedContent ?? false
     viewController.hidesBottomBarWhenPushed = true
     
     if let contentCreatedBy = selectedContent?.contentCreatedBy, contentCreatedBy != "" {
         viewController.contentCreatedBy = contentCreatedBy
     }
     if let userType = selectedContent?.userType, userType != "" {
         viewController.userType = userType
     }
     
     return viewController
 }
  
    func raidenVideoPlaylistVC(for selectedContent: Navigation.Model?) -> RaidenVideoPlaylistViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_VIDEOPLAYLIST_VC) as! RaidenVideoPlaylistViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.contentDesc = selectedContent?.contentDescription ?? ""
        viewController.poster = selectedContent?.videoPosterUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
    
    
    func raidenAudioPlaylistVC(for selectedContent: Navigation.Model?) -> RaidenAudioPlaylistViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_AUDIOPLAYLIST_VC) as! RaidenAudioPlaylistViewController
        viewController.permalink = selectedContent?.contentUuid ?? ""
        viewController.contentName = selectedContent?.contentName ?? ""
        viewController.contentDesc = selectedContent?.contentDescription ?? ""
        viewController.poster = selectedContent?.audioPosterUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
  
  func raidenDocumentPlaylistVC(for selectedContent: Navigation.Model?) -> RaidenDocumentPlaylistViewController {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(
        withIdentifier: StoryboardRaiden.RAIDEN_DOCUMENT_PLAYLIST_VC) as! RaidenDocumentPlaylistViewController
      viewController.permalink = selectedContent?.contentUuid ?? ""
      viewController.contentName = selectedContent?.contentName ?? ""
      viewController.contentDesc = selectedContent?.contentDescription ?? ""
      viewController.poster = selectedContent?.audioPosterUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      return viewController
  }
}

//MARK: - Push Notification
extension Navigation {
    
    func phoenixNotificationVC(for selectedContent: Navigation.Model?) -> PhoenixNotificationViewController {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_NOTIFICATION, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_NOTIFICATION_VC) as! PhoenixNotificationViewController
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
    
    func raidenNotificationVC(for selectedContent: Navigation.Model?) -> RaidenNotificationViewController {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_NOTIFICATION, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_NOTIFICATION_VC) as! RaidenNotificationViewController
        viewController.hidesBottomBarWhenPushed = true
        return viewController
    }
}
