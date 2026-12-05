//
//  listsModel.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 05/09/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class listsModel
{
    var movie_uniq_id:String = ""
    var stream_uniq_id:String = ""
    var title:String = ""
    var poster:String = ""
    var movie_stream_id:String = ""
    var url:String = ""
    var cast:String = ""
    var permalink: String = ""
    var is_episode: String = ""
    //var is_converted: String = ""
    
    init(movie_uniq_id:String,stream_uniq_id:String,title:String,poster:String,movie_stream_id:String,url:String,cast:String, permalink: String, is_episode: String) {
        
        self.movie_uniq_id = movie_uniq_id
        self.stream_uniq_id = stream_uniq_id
        self.title = title
        self.poster = poster
        self.movie_stream_id = movie_stream_id
        self.url = url
        self.cast = cast
        self.permalink = permalink
        self.is_episode = is_episode
       // self.is_converted = is_converted
    }
}
