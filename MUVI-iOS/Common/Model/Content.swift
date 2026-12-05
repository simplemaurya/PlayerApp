//
//  Content.swift
//  AppLive
//
//  Created by Arun on 27/06/16.
//  Copyright © 2016 Arun. All rights reserved.
//

import Foundation
struct MainData: Codable {
    var code: Int?
    var status: String?
    var section: [ContentX]?
}
struct ContentListData: Codable {
    var code: Int?
    var status: Int?
    var item_count: String?
    var isFollowed:Int?
    var category_id:String?
    var movieList: [ContentX]?
}
struct ContentX: Codable {
    var movie_stream_uniq_id: String?
    var movie_id: String?
    var movie_stream_id : String?
    var muvi_uniq_id: String?
    var permalink: String?
    var ppv_plan_id: String?
    var name: String?
    var full_movie:String?
    var story:String?
    //var genre:[String]?
    var release_date:String?
    var content_types_id:String?
    var is_converted:String?
    var poster_url:String?
    var is_ppv:Int?
    var video_duration: String?
    //var is_episode:String?
    var embeddedUrl:String?
    var description: String?
    var is_play_list:String?
    var list_id:String?
    var play_list_type:String?
    var season_permalink:String?
    var is_episode:String?
}

class Content: Codable
{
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
    var is_play_list:String?
    var list_id:String?
    
    init(movie_stream_uniq_id: String, movie_id: String,movie_stream_id : String,muvi_uniq_id: String,
         permalink: String, ppv_plan_id: String, name: String, full_movie:String, story:String, genre:String, release_date:String, content_types_id:String, is_converted:String, poster_url:String, is_ppv:Int, video_duration: String, is_episode: String, embeddedUrl:String,is_play_list:String,list_id:String)
    {
        let video_duration = video_duration
        self.is_episode = is_episode
        
        self.video_duration = video_duration
        
        self.muvi_uniq_id = muvi_uniq_id
        
        self.content_types_id = content_types_id
        
        self.full_movie = full_movie
        
        self.genre = genre
        
        self.is_converted = is_converted
        self.is_ppv = is_ppv
        self.movie_id = movie_id
        self.movie_stream_id = movie_stream_id
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.name = name
        
        self.permalink = permalink
        
        
        self.poster_url = poster_url
        self.ppv_plan_id = ppv_plan_id
        self.release_date = release_date
        
        
        self.story = story
        
        self.embeddedUrl = embeddedUrl
        self.is_play_list = is_play_list
        self.list_id = list_id
    }
}
