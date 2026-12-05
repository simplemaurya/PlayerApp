//
//  ContentDetails.swift
//  ControllerEvent
//
//  Created by Muvi Entertainment on 19/03/1938 Saka.
//  Copyright © 1938 Saka Muvi Entertainment. All rights reserved.
//

import Foundation
class ContentDetails: Codable
{
    var name: String?
    var full_movie:String?
    var video_resolution: String?
    var permalink:String?
    var genre: String?
    var release_date: String?
    var censor_rating: String?
    var story: String?
    var video_duration: String?
    var actor: String?
    var director: String?
    var cast_detail: [String]
    var trailerUrl: String?
    var movieUrlForTv: String?
    var movieUrl: String?
    var resolution: String?
    var banner: String?
    var poster:String?
    var content_types_id:String?
    var seasons:[String]?
    var isPPV:Bool?
    var isADV:Bool?
    var muvi_uniq_id:String!
    var freecontent:Int!
    var movie_stream_uniq_id:String!
    
    var is_episode:String!
    var favourite_status:Int!
    
    var rating:String!
    var reviews:String!
    var id:String!
    
    var is_converted: String!
    var trailer_status:Int!
    var download_status:Int?
    var is_media_published:Int?
    var isFollowStatus:Int!
    var subscribedPPVPlans = [PPVPlanListModel]()
    var unsubscribedPPVPlans = [PPVPlanListModel]()
    var movie_stream_id:String = ""
    init(name:String,full_movie:String?,video_resolution:String,permalink:String,genre:String,release_date:String,censor_rating:String,story:String,video_duration:String?,actor:String,director:String,cast_detail:[String],trailerUrl:String,movieUrlForTv:String,movieUrl:String?,resolution:String,banner:String,poster:String, content_types_id:String,seasons:[String],isPPV:Bool,isADV:Bool,muvi_uniq_id:String,freecontent:Int,movie_stream_uniq_id:String,is_episode:String,favourite_status:Int,rating:String,reviews:String,id:String, is_converted: String,trailer_status:Int,download_status:Int,isFollowStatus:Int,subscribedPPVPlans: [PPVPlanListModel], unsubscribedPPVPlans:[PPVPlanListModel],movie_stream_id:String,is_media_published:Int)
    {
        self.content_types_id = content_types_id
        self.actor = actor
        self.banner = banner
        self.cast_detail = cast_detail
        self.censor_rating = censor_rating
        self.director = director
        
        if let full_movie = full_movie
        {
            self.full_movie = full_movie
        }
        else
        {
            self.full_movie = ""
        }
        self.genre = genre
        self.movieUrlForTv = movieUrlForTv
        self.name = name
        self.permalink = permalink
        self.poster = poster
        self.release_date = release_date
        self.resolution = resolution
        self.story =  story
        self.trailerUrl = trailerUrl
        if let video_duration = video_duration
        {
            self.video_duration = video_duration
        }
        else
            
        {
            self.video_duration = ""
        }
        self.video_resolution = video_resolution
        if let movieUrl = movieUrl
        {
            self.movieUrl = movieUrl
        }
        else
        {
            self.movieUrl = ""
        }
        self.seasons = seasons
        self.isPPV = isPPV
        self.isADV = isADV
        self.muvi_uniq_id = muvi_uniq_id
        self.freecontent = freecontent
        self.movie_stream_uniq_id = movie_stream_uniq_id
        
        self.is_episode = is_episode
        
        self.favourite_status = favourite_status
        
        self.rating = rating
        self.reviews = reviews
        self.id = id
        
        self.is_converted = is_converted
        self.trailer_status = trailer_status
        self.download_status = download_status
        self.isFollowStatus = isFollowStatus
        self.subscribedPPVPlans = subscribedPPVPlans
        self.unsubscribedPPVPlans = unsubscribedPPVPlans
        self.movie_stream_id = movie_stream_id
        self.is_media_published = is_media_published
    }
}

