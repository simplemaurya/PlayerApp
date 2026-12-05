//
//  ContainDetailsP.swift
//  AppLive
//
//  Created by Arun on 14/07/16.
//  Copyright © 2016 Arun. All rights reserved.
//


import Foundation
class ContentDetailsP
{
    var name: String?
    var full_movie: String?
    var video_resolution: String?
    var permalink: String?
    var genre: String?
    var release_date: String?
    var censor_rating: String?
    var story: String?
    var video_duration: String?
    var actor: String?
    var director: String?
    var trailerUrl: String?
    var movieUrlForTv: String?
    var movieUrl: String?
    var resolution: String?
    var banner: String?
    var poster:String?
    
    init(name:String,full_movie:String,video_resolution:String,permalink:String,genre:String,release_date:String,censor_rating:String,story:String,video_duration:String,actor:String,director:String,trailerUrl:String,movieUrlForTv:String,movieUrl:String,resolution:String,banner:String,poster:String)
    {
        
        self.actor = actor
        self.banner = banner
        self.censor_rating = censor_rating
        self.director = director
        self.full_movie = full_movie
        self.genre = genre
        self.movieUrlForTv = movieUrlForTv
        self.name = name
        self.permalink = permalink
        self.poster = poster
        self.release_date = release_date
        self.resolution = resolution
        self.story =  story
        self.trailerUrl = trailerUrl
      
        self.video_duration = video_duration
       
        self.video_resolution = video_resolution
        
        self.movieUrl = movieUrl
    }
}
