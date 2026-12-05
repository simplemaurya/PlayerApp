//
//  ViewAllViewModel.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 17/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class ViewAllViewModel {
    var isFreeContent : Bool?
    var userType: String? = nil
    var contentCreatedBy: String? = nil
    var movie_id: String?
    var contentUuid: String?
    var permalink: String?
    var ppv_plan_id: String?
    var name: String?
    var full_movie:String?
    var story:String?
    var release_date:String?
    var content_types_id:String?
    var is_converted:String?
    var poster_url:String?
    var is_ppv:Int?
    var video_duration: String?
    var embeddedUrl:String?
    var description: String?
    var is_play_list:String?
    var list_id:String?
    var play_list_type:String?
    var season_permalink:String?
    var is_episode:String?
    var contentAssetType: Int?
    var contentLevel: Int?
    var isParent: Int = 0
    var contentParentUuid: String?
    var bannerUrl: String? = nil
    var structureuuid: String? = nil
    var path:String?
    var rootParentUuid: String? = nil
    var castDetails : [CastDetails]?
    var cellSize: CGSize = .zero
    var videourl: String? = nil
    var isPlaylist: Int = 0
    var maturityRating: Int = 0
    var watchPercentage: Int?
    var seasonName: String?
    var episodeName: String?
    var totalDuration: Int?
    var playedDuration: Int?
    var episodeNumber: Int?
    var seasonNumber: Int?
    var avgRating : Double?
    var authorized: Int?
    var isFavourite : Int?
    var totalLikesCount: Int?
    var totalDislikesCount: Int?
    var likeStatus: Int?

    
    init(context: ContentList){
        self.isFreeContent = context.isFreeContent
        self.userType = context.userType
        self.contentCreatedBy = context.contentCreatedBy
        self.movie_id = context.contentUuid
        self.contentUuid = context.contentUuid
        self.permalink = context.contentUuid
        self.name = context.contentName
        self.story = context.contentDesc
       // self.release_date = context.contentCreatedDate
        self.content_types_id = String(describing: context.contentAssetType)
        self.contentAssetType = context.contentAssetType
        self.is_converted = context.videoDetails?.encodingStatus ?? ""
        self.poster_url = context.posters?.mobileApps?[0].fileUrl?.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""
        self.video_duration = context.videoDetails?.expectedDuration ?? ""
       // self.embeddedUrl = context.videoDetails.em
        self.description = context.contentDesc
        self.isParent = context.isParent ?? 0
        self.contentParentUuid = context.contentParentUuid
        self.contentLevel = context.contentLevel
        self.bannerUrl = context.banners?.mobileApps?[0].fileUrl ?? ""
        self.structureuuid = context.structureUuid ?? ""
        self.path = context.path ?? ""
        self.rootParentUuid = context.rootParentUuid
       // self.is_episode = context.contentEpisode
        self.castDetails = context.castDetails ?? [CastDetails]()
        self.videourl = context.videoDetails?.fileUrl
        self.isPlaylist = context.isPlaylist ?? 0
        self.maturityRating = context.maturityRating ?? 0
        self.watchPercentage = context.watchPercentage
        self.seasonName = context.seasonName
        self.episodeName = context.episodeName
        self.totalDuration = context.totalDuration
        self.playedDuration = context.playedDuration
        self.episodeNumber = context.episodeNumber
        self.seasonNumber = context.seasonNumber
        self.avgRating = context.avgRating
        self.authorized = context.authorized
        self.likeStatus = context.likeStatus
        self.isFavourite = context.isFavourite
        self.totalLikesCount = context.totalLikesCount
        self.totalDislikesCount = context.totalDislikesCount
    }
   
//    init(content: ParentContentList){
//        self.movie_stream_uniq_id = content.videoDetails?.contentKey
//        self.movie_id = content.contentUuid
//        self.movie_stream_id = content.contentAssetUuid
//        self.permalink = content.contentUuid
//        self.name = content.contentName
//        self.story = content.contentDesc
//       // self.release_date = context.contentCreatedDate
//        self.content_types_id = String(describing: content.contentAssetType)
//        self.contentAssetType = content.contentAssetType
//        self.is_converted = content.videoDetails?.encodingStatus
//        self.poster_url = content.posters?.mobileApps?[0].fileUrl
//        self.video_duration = content.videoDetails?.expectedDuration
//       // self.embeddedUrl = context.videoDetails.em
//        self.description = content.contentDesc
//        self.isParent = content.isParent ?? 0
//        self.contentParentUuid = content.contentParentUuid
//       // self.season_permalink = context.contentSeason
//       // self.is_episode = context.contentEpisode
//    }

}
