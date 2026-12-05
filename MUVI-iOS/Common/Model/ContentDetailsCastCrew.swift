//
//  ContentDetailsCastCrew.swift
//  MUVI-iOS
//
//  Created by MUVI on 29/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class ContentDetailsCastCrew: Codable
    
{
    var posterName:String!
    var permalink:String!
    var summary:String!
    var cast_type:String!
    var celebrity_image:String!
    var poster_url:String!
    var story:String!
    var content_types_id:String!
    var genre:String!
    var release_date:String!
    var idForCast:String
    //var isFollowed:Int?
    
    
    init(posterName:String, permalink:String, summary:String, cast_type:String, celebrity_image:String, poster_url:String, story:String, content_types_id:String, genre:String, release_date:String,idForCast:String )
    {
        self.posterName = posterName
        self.permalink = permalink
        self.summary = summary
        self.cast_type = cast_type
        self.celebrity_image = celebrity_image
        self.poster_url = poster_url
        self.story = story
        self.content_types_id = content_types_id
        self.genre = genre
        self.release_date = release_date
        self.idForCast = idForCast
        //self.isFollowed = isFollowed
        
    }
}
