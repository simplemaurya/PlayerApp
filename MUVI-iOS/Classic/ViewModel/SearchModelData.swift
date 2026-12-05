//
//  SearchModelData.swift
//  MUVI-iOS
//
//  Created by Muvi on 23/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class SearchModelData {
    var isFreeContent = false
    var movieID = ""
    var movieName = ""
    var posterImage = ""
    var movieGenre = ""
    var contentUuid = ""
    var desc = ""
    var content_types_id = ""
    var displayName = ""
    var videoURL = ""
    var is_episode = ""
    var isPPV = false
    var story = ""
    var embeddedUrl = ""
    var thirdparty_url = ""
    var series_number = ""
    var video_duration = ""
    var release_date = ""
    var season_permalink = ""
    var contentAssetType:Int?
    var bannerImage = ""
    var isParent: Int = 0
    var contentParentUuid: String? = nil
    var audio_duration = ""
    var structure_uuid = ""
    var contentLevel = 0
    var rootParentUuid = ""
    var path = ""
    var castName: [CastDetails]?
    var structureUuid = ""
    var categoryName = ""
    var isPlaylist = 0
    var contentCreatedBy = ""
    var userType = ""
    var maturityRating = 0
  
    var avgRating : Double?
    var authorized: Int?
    var isFavourite : Int?
    var totalLikesCount: Int?
    var totalDislikesCount: Int?
    var likeStatus: Int?
    var ugcType: Int?

    init(searchModel: ContentList){
        self.isFreeContent = searchModel.isFreeContent ?? false
        self.movieID = searchModel.contentUuid ?? ""
        self.movieName = searchModel.contentName ?? ""
        self.isPlaylist = searchModel.isPlaylist ?? 0
        self.posterImage = searchModel.posters?.mobileApps?[0].fileUrl?.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""
        self.movieGenre = searchModel.contentPermalink ?? ""
        self.contentUuid = searchModel.contentUuid ?? ""
        self.desc = searchModel.contentDesc ?? ""
        self.content_types_id = String(searchModel.contentAssetType ?? 0)
        self.contentAssetType = searchModel.contentAssetType
        self.displayName = searchModel.contentName ?? ""
        self.videoURL = searchModel.videoDetails?.hlsPath ?? ""
        self.bannerImage = searchModel.banners?.mobileApps?[0].fileUrl ?? ""
   
        self.story = searchModel.contentDesc ?? ""
        // self.release_date = searchModel.contentCreatedDate ?? ""
        self.thirdparty_url = searchModel.videoDetails?.thirdPartyUrl ?? ""
        self.video_duration = searchModel.videoDetails?.duration ?? ""
        self.audio_duration = searchModel.audioDetails?.duration ?? ""
        // self.release_date = searchModel.contentCreatedBy ?? ""
        self.season_permalink = searchModel.contentPermalink ?? ""
        
        self.isParent = searchModel.isParent ?? 0
        self.contentParentUuid = searchModel.contentParentUuid
        self.structure_uuid = searchModel.structureUuid ?? ""
        self.contentLevel = searchModel.contentLevel ?? 0
        self.rootParentUuid = searchModel.rootParentUuid ?? ""
        self.path = searchModel.path ?? ""
        self.castName = searchModel.castDetails ?? [CastDetails]()
        self.contentLevel = searchModel.contentLevel ?? 0
        self.structureUuid = searchModel.structureUuid ?? ""
        if searchModel.categories?.count ?? 0 > 0 {
          self.categoryName = searchModel.categories?[0].categoryName ?? ""
        }
        
        self.contentCreatedBy = searchModel.contentCreatedBy ?? ""
        self.userType = searchModel.userType ?? ""
        self.maturityRating = searchModel.maturityRating ?? 0
      
        self.avgRating = searchModel.avgRating
        self.authorized = searchModel.authorized
        self.likeStatus = searchModel.likeStatus
        self.isFavourite = searchModel.isFavourite
        self.totalLikesCount = searchModel.totalLikesCount
        self.totalDislikesCount = searchModel.totalDislikesCount
        self.ugcType = searchModel.ugcType
    }
//    init(searchModel: SearchModel){
//        self.movieID = searchModel.movieID
//        self.movieName = searchModel.movieName
//        self.posterImage = searchModel.posterImage
//        self.movieGenre = searchModel.movieGenre
//        self.permaLink = searchModel.permaLink
//        self.desc = searchModel.desc
//        self.content_types_id = searchModel.content_types_id
//        self.displayName = searchModel.displayName
//        self.videoURL = searchModel.videoURL
//        self.is_episode = searchModel.is_episode
//        self.isPPV = searchModel.isPPV
//        self.story = searchModel.story
//        self.embeddedUrl = searchModel.embeddedUrl
//        self.muvi_uniq_id = searchModel.muvi_uniq_id
//        self.movie_stream_uniq_id = searchModel.movie_stream_uniq_id
//        self.thirdparty_url = searchModel.thirdparty_url
//        self.series_number = searchModel.series_number
//        self.video_duration = searchModel.video_duration
//        self.release_date = searchModel.release_date
//        self.season_permalink = searchModel.season_permalink
//    }
}
