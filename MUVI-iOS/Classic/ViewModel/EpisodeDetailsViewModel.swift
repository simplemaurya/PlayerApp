//
//  EpisodeDetailsViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 26/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation

class EpisodeDetailsViewModel{
    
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
    
    init(episodeModel: EpisodeDetails){
        self.name = episodeModel.name
        self.permalink = episodeModel.permalink
        self.full_movie = episodeModel.full_movie
        self.episode_title = episodeModel.episode_title
        self.episode_date = episodeModel.episode_date
        self.episode_story = episodeModel.episode_story
        self.video_url = episodeModel.video_url
        self.video_duration = episodeModel.video_duration
        self.poster_url = episodeModel.poster_url
        self.movie_stream_uniq_id = episodeModel.movie_stream_uniq_id
        self.movie_stream_id = episodeModel.movie_stream_id
        self.is_ppv = episodeModel.is_ppv
        self.is_adv = episodeModel.is_adv
        self.series_number = episodeModel.series_number
        self.episode_number = episodeModel.episode_number
        self.is_free = episodeModel.is_free
        self.download_status = episodeModel.download_status
        self.is_converted = episodeModel.is_converted
        self.is_media_published = episodeModel.is_media_published
    }
}
