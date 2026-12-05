//
//  WatchHistoryViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 18/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//


import Foundation
import Muvi6APISDK

struct WatchHistoryViewModel {
    
    var movie_stream_uniq_id: String?
    var movie_id: String?
    var movie_stream_id : String?
    var muvi_uniq_id: String?
    var permalink: String?
    var ppv_plan_id: String?
    var name: String?
    var full_movie:String?
    var story:String?
    var genre:String?
    var release_date:String?
    var content_types_id:String?
    var is_converted:String?
    var poster_url:String?
    var seasonlistArray:[String]?
    var is_ppv:Bool!
    var is_adv:Bool!
    var video_duration: String?
    var is_episode:String?
    var embeddedUrl:String?
    var season:String?
    var censor_rating:String?
    var is_media_published:Int?
    var contentAssetType:Int?
    var isParent: Int?
    var contentParentUuid: String?
    var structureUuid: String?
    var contentLevel: Int?
    var rootParentUuid: String?
    var isFreeContent : Bool?
    var path : String?
    var videoUrl: String? = nil
    var avgRating : Double?
    var authorized: Int?
    var isFavourite : Int?
    var totalLikesCount: Int?
    var totalDislikesCount: Int?
    var likeStatus: Int?
    var ugcType: Int?

    
    init(watchHistoryModel: MediaPlayHistoryContentList) {
          self.movie_stream_uniq_id = watchHistoryModel.contentUuid
           self.movie_id = watchHistoryModel.contentUuid
           self.movie_stream_id = watchHistoryModel.contentUuid
           self.muvi_uniq_id = watchHistoryModel.contentUuid
           self.permalink = watchHistoryModel.contentUuid
           //self.ppv_plan_id = watchHistoryModel.ppv_plan_id
           self.name = watchHistoryModel.contentName
          // self.full_movie = watchHistoryModel.full_movie
           self.story = watchHistoryModel.contentDesc
          // self.genre = watchHistoryModel.genre
          // self.release_date = watchHistoryModel.release_date
          // self.content_types_id = watchHistoryModel.content_types_id
           self.contentAssetType = watchHistoryModel.contentAssetType
           self.poster_url = watchHistoryModel.posters?.mobileApps?[0].fileUrl?.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed)
           self.path = watchHistoryModel.path
        
          self.videoUrl = watchHistoryModel.videoDetails?.hlsPath ?? ""
          self.video_duration = watchHistoryModel.videoDetails?.duration ?? ""
        
          self.structureUuid = watchHistoryModel.structureUuid ?? ""
          self.contentLevel = watchHistoryModel.contentLevel ?? 0
          self.isParent = watchHistoryModel.isParent ?? 0
          self.contentParentUuid = watchHistoryModel.contentParentUuid ?? ""
          self.rootParentUuid = watchHistoryModel.rootParentUuid ?? ""
      
          self.contentLevel = watchHistoryModel.contentLevel ?? 0
          self.isParent = watchHistoryModel.isParent ?? 0
          self.avgRating = watchHistoryModel.avgRating ?? 0
          self.authorized = watchHistoryModel.authorized ?? 0
          self.likeStatus = watchHistoryModel.likeStatus ?? 0
          self.isFavourite = watchHistoryModel.isFavourite ?? 0
          self.totalLikesCount = watchHistoryModel.totalLikesCount ?? 0
          self.totalDislikesCount = watchHistoryModel.totalDislikesCount ?? 0
          self.ugcType = watchHistoryModel.ugcType ?? 0
    }

}
