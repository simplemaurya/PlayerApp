//
//  FeaturedContent.swift
//  XibTest
//
//  Created by Muvi on 10/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class FeaturedContent
{
    var movie_stream_uniq_id:String = ""
    var muvi_uniq_id:String = ""
    var permalink:String = ""
    var name:String = ""
    var poster_url:String = ""
    var url:String = ""
    var genre:String = ""
    var content_types_id:String = ""
    var banner:String = ""
    var movie_stream_id:String = ""
    var is_episode:String = ""
    var is_favorite:Int = 0
    
    init(movie_stream_uniq_id:String,muvi_uniq_id:String,permalink:String,name:String,poster_url:String,url:String,genre:String,content_types_id:String,banner:String,movie_stream_id:String,is_episode:String,is_favorite:Int) {
        
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.muvi_uniq_id = muvi_uniq_id
        self.permalink = permalink
        self.name = name
        self.poster_url = poster_url
        self.url = url
        self.genre = genre
        self.content_types_id = content_types_id
        self.banner = banner
        self.movie_stream_id = movie_stream_id
        self.is_episode = is_episode
        self.is_favorite = is_favorite
        
    }
}
