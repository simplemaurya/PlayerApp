//
//  SongList.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 15/12/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class SongList
{
    var title:String = ""
    var poster:String = ""
    var banner: String = ""
//    var celeb_name:String = ""
    var movie_uniq_id:String = ""
    var movie_stream_uniq_id: String = ""
    var movie_id: String = ""
    var is_episode:String = ""
    var permalink:String = ""
    var content_types_id:String = ""
    var genre: String = ""
    
    init(title:String,poster:String,movie_uniq_id:String,is_episode:String,permalink:String,content_types_id:String, genre: String, banner: String, movie_stream_uniq_id: String, movie_id: String) {
        
        self.title = title
        self.poster = poster
//        self.celeb_name = celeb_name
        
        self.movie_uniq_id = movie_uniq_id
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.movie_id = movie_id
        
        self.is_episode = is_episode
        self.permalink = permalink
        self.content_types_id = content_types_id
        self.genre = genre
        self.banner = banner
    }
}
