//
//  QueueModel.swift
//  AppStoreCollectionViewLayout-Demo
//
//  Created by admin on 07/06/18.
//  Copyright © 2018 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation

class QueueModel:Equatable
{
    var name: String
    var permalink: String
    var movieStreamID: String
    var movieStreamUniqID: String
    var uniq_id: String
    var posterUrl: String
    
    
    init(name: String, permalink: String, movieStreamID: String, movieStreamUniqID: String, uniq_id: String, posterUrl: String)
    {
        self.name = name
        self.permalink = permalink
        self.movieStreamID = movieStreamID
        self.movieStreamUniqID = movieStreamUniqID
        self.uniq_id = uniq_id
        self.posterUrl = posterUrl
    }
    
    static func ==(lhs: QueueModel, rhs: QueueModel) -> Bool {
        return lhs.name == rhs.name;
    }
}
