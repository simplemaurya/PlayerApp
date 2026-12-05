//
//  ShortsInputViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 23/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ShortsInputModel {
  public var showChild = false
  
  public var isFreeContent: Bool? = false
  
  public var contentUuid  = ""
  
  /// Property to store content name
  public var contentName = ""
  
  /// Property to store content desc
  public var contentDesc = ""
  
  /// Property to store content video url
  public var contentVideoURL = ""
  
  /// Property to store content Poster Image url
  public var posterUrl = ""
  
  /// Property to store total Likes Count
  public var totalLikesCount: Int? = nil
  
  /// Property to store total dislike Count
  public var totalDislikesCount: Int? = nil
  
  /// Current user's like/dislike status:
  /// 1 = liked, 2 = disliked, nil/0 = neutral
  public var likeStatus: Int? = nil
  
  /// Current user's favorite status:
  /// 1 = favorite, 2 = not favorite, nil/0 = neutral
  public var favStatus: Int? = nil
  
  public var avgRating: Double? = nil
    
  public var authorized: Int? = nil
  
  public var isParent: Int? = nil
  
  public var contentLevel: Int? = nil
  
  public var searchQuery = ""
  
  public var screen : NavigationScreen? = nil
  
  public var contentParentUuid = ""
  
  public init(){}
  
  public init(context: ContentList){
    self.isFreeContent = context.isFreeContent ?? false
    self.contentUuid = context.contentUuid ?? ""
    self.contentName = context.contentName ?? ""
    self.contentDesc = context.contentDesc ?? ""
    self.likeStatus = context.likeStatus ?? 0
    self.favStatus = context.isFavourite ?? 0
    self.totalLikesCount = context.totalLikesCount ?? 0
    self.totalDislikesCount = context.totalDislikesCount ?? 0
    self.posterUrl = context.posters?.mobileApps?.first?.fileUrl ?? ""
    self.contentVideoURL = context.videoDetails?.hlsPath ?? ""
    self.avgRating = context.avgRating ?? 0.0
    self.authorized = context.authorized ?? 0
    self.isParent = context.isParent ?? 0
    self.contentLevel = context.contentLevel ?? 0
  }
  
  public init(context: ViewAllViewModel){
    self.isFreeContent = context.isFreeContent ?? false
    self.contentUuid = context.contentUuid ?? ""
    self.contentName = context.name ?? ""
    self.contentDesc = context.description ?? ""
    self.likeStatus = context.likeStatus ?? 0
    self.favStatus = context.isFavourite ?? 0
    self.totalLikesCount = context.totalLikesCount ?? 0
    self.totalDislikesCount = context.totalDislikesCount ?? 0
    self.posterUrl = context.poster_url ?? ""
    self.contentVideoURL = context.videourl ?? ""
    self.avgRating = context.avgRating ?? 0.0
    self.authorized = context.authorized ?? 0
    self.isParent = context.isParent
    self.contentLevel = context.contentLevel ?? 0
  }
  
  public init(context: WatchHistoryViewModel){
    self.isFreeContent = context.isFreeContent ?? false
    self.contentUuid = context.movie_id ?? ""
    self.contentName = context.name ?? ""
    self.contentDesc = context.story ?? ""
    self.likeStatus = context.likeStatus ?? 0
    self.favStatus = context.isFavourite ?? 0
    self.totalLikesCount = context.totalLikesCount ?? 0
    self.totalDislikesCount = context.totalDislikesCount ?? 0
    self.posterUrl = context.poster_url ?? ""
    self.contentVideoURL = context.videoUrl ?? ""
    self.avgRating = context.avgRating ?? 0.0
    self.authorized = context.authorized ?? 0
    self.isParent = context.isParent
    self.contentLevel = context.contentLevel ?? 0
  }
  
  public init(context: SearchModelData){
    self.isFreeContent = context.isFreeContent
    self.contentUuid = context.contentUuid
    self.contentName = context.movieName
    self.contentDesc = context.desc
    self.likeStatus = context.likeStatus ?? 0
    self.favStatus = context.isFavourite ?? 0
    self.totalLikesCount = context.totalLikesCount ?? 0
    self.totalDislikesCount = context.totalDislikesCount ?? 0
    self.posterUrl = context.posterImage
    self.contentVideoURL = context.videoURL
    self.avgRating = context.avgRating ?? 0.0
    self.authorized = context.authorized ?? 0
    self.isParent = context.isParent
    self.contentLevel = context.contentLevel
  }
  
}
