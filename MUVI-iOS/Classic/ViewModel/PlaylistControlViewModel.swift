//
//  PlaylistControlViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 26/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
class PlaylistControlViewModel{
    var movie_uniq_id:String = ""
    var stream_uniq_id:String = ""
    var title:String = ""
    var poster:String = ""
    var movie_stream_id:String = ""
    var url:String = ""
    var cast:String = ""
    var permalink: String = ""
    var is_episode: String = ""
    
    init(listModel: listsModel){
        self.movie_uniq_id = listModel.movie_uniq_id
        self.stream_uniq_id = listModel.stream_uniq_id
        self.title = listModel.title
        self.poster = listModel.poster
        self.movie_stream_id = listModel.movie_stream_id
        self.url = listModel.url
        self.cast = listModel.cast
        self.permalink = listModel.permalink
        self.is_episode = listModel.is_episode
        
    }
}
