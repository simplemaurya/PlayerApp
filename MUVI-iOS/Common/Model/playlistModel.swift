//
//  playlistModel.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 30/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class playlistModel
{
    var list_name:String = ""
    var list_id:String = ""
    var playlist_poster:String = ""
    var total_content:String = ""
    
    init(list_name:String,list_id:String,playlist_poster:String,total_content:String) {
        
        self.list_name = list_name
        self.list_id = list_id
        self.playlist_poster = playlist_poster
        self.total_content = total_content
        
    }
}
