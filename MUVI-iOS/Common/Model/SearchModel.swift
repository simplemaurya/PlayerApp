//
//  SearchModel.swift
//  MuviStudio
//
//  Created by Arun on 21/07/15.
//  Copyright (c) 2015 Muvi. All rights reserved.
//

import Foundation
class SearchModel {
    
    var movieID: String
    var movieName: String
    var posterImage:String
    var movieGenre:String
    var permaLink:String
    var desc:String
    var content_types_id:String
    var displayName:String
    var videoURL:String
    var is_episode:String!
    var isPPV:Bool
    var story:String!
    var embeddedUrl:String!
    var muvi_uniq_id:String!
    var movie_stream_uniq_id:String!
    var thirdparty_url:String!
    var series_number:String!
    var video_duration:String!
    var release_date:String!
    var season_permalink = ""
    init(movieID: String, movieName: String,posterImage:String,movieGenre:String , permaLink:String, desc:String, content_types_id:String, displayName:String,videoURL:String, is_episode:String,isPPV:Bool,story:String,embeddedUrl:String,muvi_uniq_id:String,movie_stream_uniq_id:String,thirdparty_url:String,series_number:String,video_duration:String,release_date:String,season_permalink:String)
    {
        self.movieID = movieID
        self.movieName = movieName
        self.posterImage = posterImage
        self.movieGenre = movieGenre
        self.permaLink = permaLink
        self.desc = desc
        self.content_types_id = content_types_id
        self.displayName = displayName
        self.videoURL = videoURL
        self.is_episode = is_episode
        self.isPPV = isPPV
        self.story = story
        self.is_episode = is_episode
        self.embeddedUrl = embeddedUrl
        self.muvi_uniq_id = muvi_uniq_id
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.thirdparty_url = thirdparty_url
        self.series_number = series_number
        self.video_duration = video_duration
        self.release_date = release_date
        self.season_permalink = season_permalink
    }
    
}
