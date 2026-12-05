//
//  AdminVideoListModel.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 08/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
class AdminVideoListModel
{
    var movie_uniqe_id:String = ""
    var stream_uniq_id:String = ""
    var title:String = ""
    var poster:String = ""
    var movie_stream_id:String = ""
    var url:String = ""
    var cast:String = ""
    var permalink: String = ""
    var is_episode: String = ""
    var playlist_Title: String = ""
    var playlist_poster: String = ""
    var playlist_permalink: String = ""
    var playlist_type: String = ""
    var total_count: String = ""
    init(movie_uniqe_id:String,stream_uniq_id:String,title:String,poster:String,movie_stream_id:String,url:String,cast:String, permalink: String, is_episode: String,playlist_Title: String,playlist_poster:String,playlist_permalink: String,playlist_type: String,total_count: String) {
        
        self.movie_uniqe_id = movie_uniqe_id
        self.stream_uniq_id = stream_uniq_id
        self.title = title
        self.poster = poster
        self.movie_stream_id = movie_stream_id
        self.url = url
        self.cast = cast
        self.permalink = permalink
        self.is_episode = is_episode
        self.playlist_Title = playlist_Title
        self.playlist_poster = playlist_poster
        self.playlist_permalink = playlist_permalink
        self.playlist_type = playlist_type
        self.total_count = total_count
    }
}
