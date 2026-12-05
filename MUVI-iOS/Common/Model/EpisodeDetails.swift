//
//  Episode.swift
//  AppLive
//
//  Created by Muvi Entertainment on 12/07/16.
//  Copyright © 2016 Arun. All rights reserved.
//

import Foundation
class EpisodeDetails: Codable
{
    
    var name:String?
    var permalink:String?
    var full_movie:String?
    var episode_title:String?
    var episode_date:String?
    var episode_story:String?
    var video_url:String?
    var video_duration:String?
    var poster_url:String?
    var movie_stream_uniq_id:String!
    var movie_stream_id = ""
    var is_ppv:Bool!
    var is_adv:Bool!
    var series_number:String!
    var episode_number:String!
    var is_free:Int?
    var download_status:Int?
    var is_converted = ""
    var is_media_published:Int?
    
    init(name:String, permalink:String,full_movie:String,episode_title:String,episode_date:String,episode_story:String,video_url:String,video_duration:String,poster_url:String,movie_stream_uniq_id:String,movie_stream_id: String,is_ppv:Bool,is_adv:Bool,series_number:String,episode_number:String,is_free:Int,download_status:Int,is_converted:String,is_media_published:Int)
    {
        
        self.name = name
        self.permalink = permalink
        self.full_movie = full_movie
        self.episode_title = episode_title
        self.episode_date = episode_date
        self.episode_story = episode_story
        self.video_duration = video_duration
        self.video_url = video_url
        self.poster_url = poster_url
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.movie_stream_id = movie_stream_id
        self.is_ppv = is_ppv
        self.is_adv = is_adv
        self.series_number = series_number
        self.episode_number = episode_number
        self.is_free = is_free
        self.download_status = download_status
        self.is_converted = is_converted
        self.is_media_published = is_media_published
        
    }
}
