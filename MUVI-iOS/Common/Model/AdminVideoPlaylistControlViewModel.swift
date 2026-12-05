//
//  AdminVideoPlaylistControlViewModel.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 08/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
class AdminVideoPlaylistControlViewModel{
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
    
    init(AdminVideoListModel: AdminVideoListModel){
        self.movie_uniqe_id = AdminVideoListModel.movie_uniqe_id
        self.stream_uniq_id = AdminVideoListModel.stream_uniq_id
        self.title = AdminVideoListModel.title
        self.poster = AdminVideoListModel.poster
        self.movie_stream_id = AdminVideoListModel.movie_stream_id
        self.url = AdminVideoListModel.url
        self.cast = AdminVideoListModel.cast
        self.permalink = AdminVideoListModel.permalink
        self.is_episode = AdminVideoListModel.is_episode
        self.playlist_Title = AdminVideoListModel.playlist_Title
        self.playlist_poster = AdminVideoListModel.playlist_poster
        self.playlist_permalink = AdminVideoListModel.playlist_permalink
        self.playlist_type = AdminVideoListModel.playlist_type
        self.total_count = AdminVideoListModel.total_count
    }
}
