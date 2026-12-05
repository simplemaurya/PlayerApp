//
//  LibModel.swift
//  Lumiere
//
//  Created by MUVI on 04/04/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
class LibModel: Codable {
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
    var is_media_published:Int
    
    init(movie_stream_uniq_id: String, movie_id: String,movie_stream_id : String,muvi_uniq_id: String,
         permalink: String, ppv_plan_id: String, name: String, full_movie:String, story:String, genre:String, release_date:String, content_types_id:String, is_converted:String, poster_url:String, is_ppv:Bool,is_adv:Bool, video_duration: String, is_episode: String, embeddedUrl:String, season:String,censor_rating:String,seasonlistArray:[String],is_media_published:Int)
    {
        let video_duration = video_duration
        self.is_episode = is_episode
        
        self.video_duration = video_duration
        
        
        self.content_types_id = content_types_id
        
        self.full_movie = full_movie
        
        self.genre = genre
        
        self.is_converted = is_converted
        self.is_ppv = is_ppv
        self.is_adv = is_adv
        self.movie_id = movie_id
        self.movie_stream_id = movie_stream_id
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.name = name
        self.muvi_uniq_id = muvi_uniq_id
        self.permalink = permalink
        
        
        self.poster_url = poster_url
        self.ppv_plan_id = ppv_plan_id
        self.release_date = release_date
        
        
        self.story = story
        
        self.embeddedUrl = embeddedUrl
        self.season = season
        self.censor_rating = censor_rating
        self.seasonlistArray = seasonlistArray
        self.is_media_published = is_media_published
    }
}
