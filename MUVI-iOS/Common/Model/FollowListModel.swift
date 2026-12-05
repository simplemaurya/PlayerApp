//
//  FollowListModel.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 08/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation

class FollowListModel
{
    var id: String
    var poster: String
    var title: String
    var no_of_followings: String
    var is_followed: String
    
    init(id: String, poster: String, title: String, no_of_followings: String , is_followed:String)
    {
        self.id = id
        self.poster = poster
        self.title = title
        self.no_of_followings = no_of_followings
        self.is_followed = is_followed
    }
    
}

