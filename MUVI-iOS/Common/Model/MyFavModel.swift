//
//  MyFavModel.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 20/09/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class MyFavModel
{
    var title:String = ""
    var poster:String = ""
    var celeb_name:String = ""
    var movie_uniq_id:String = ""
    var is_episode:String = ""
    var permalink:String = ""
    var content_types_id:String = ""
    
    init(title:String,poster:String,celeb_name:String,movie_uniq_id:String,is_episode:String,permalink:String,content_types_id:String) {
        
        self.title = title
        self.poster = poster
        self.celeb_name = celeb_name
        self.movie_uniq_id = movie_uniq_id
        self.is_episode = is_episode
        self.permalink = permalink
        self.content_types_id = content_types_id
        
    }
}
