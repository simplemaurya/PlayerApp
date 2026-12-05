//
//  EpisodeDetailsModel.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 23/06/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class EpisodeDetailsModel
{
    
    var movie_stream_uniq_id:String = ""
    var movie_stream_id: String = ""
    
    var episode_title:String = ""
    var series_number:String = ""
    var episode_date:String = ""
    var episode_story:String = ""
    var poster_url:String = ""
    var video_duration:String = ""
    
    
    init(movie_stream_uniq_id:String,episode_title:String,series_number:String,episode_date:String,episode_story:String,poster_url:String,video_duration:String, movie_stream_id: String) {
        
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.episode_title = episode_title
        self.series_number = series_number
        self.episode_date = episode_date
        self.episode_story = episode_story
        self.poster_url = poster_url
        self.video_duration = video_duration
        self.movie_stream_id = movie_stream_id
    }
}
