//
//  FavouriteViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation

struct FavouriteViewModel {
    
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
var is_ppv:Int?
var video_duration: String?
var is_episode:String?
var embeddedUrl:String?

  init(favouriteModel: Content) {
     self.movie_stream_uniq_id = favouriteModel.movie_stream_uniq_id
     self.movie_id = favouriteModel.movie_id
     self.movie_stream_id = favouriteModel.movie_stream_id
     self.permalink = favouriteModel.permalink
     self.ppv_plan_id = favouriteModel.ppv_plan_id
     self.name = favouriteModel.name
     self.full_movie = favouriteModel.full_movie
     self.story = favouriteModel.story
     self.genre = favouriteModel.genre
     self.release_date = favouriteModel.release_date
     self.content_types_id = favouriteModel.content_types_id
     self.is_converted = favouriteModel.is_converted
     self.poster_url = favouriteModel.poster_url
     self.is_ppv = favouriteModel.is_ppv
     self.video_duration = favouriteModel.video_duration
     self.is_episode = favouriteModel.is_episode
     self.embeddedUrl = favouriteModel.embeddedUrl
  }
}
