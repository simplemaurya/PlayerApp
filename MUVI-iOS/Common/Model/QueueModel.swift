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
    var bannerUrl: String
    var content_types_id: String
    var cast: String
    var isOffline: Int
    var isFreeContent:Bool
    var categoryUUIDs: [String]
    //var is_played_track = false
    var isLive:Int
    
    init(name: String, permalink: String, movieStreamID: String, movieStreamUniqID: String, uniq_id: String, posterUrl: String,bannerUrl: String, content_types_id: String, cast: String, _ isOffline: Int, isFreeContent:Bool = false, categoryUUIDs: [String] = [], isLive: Int)
    {
        self.name = name
        self.permalink = permalink
        self.movieStreamID = movieStreamID
        self.movieStreamUniqID = movieStreamUniqID
        self.uniq_id = uniq_id
        self.posterUrl = posterUrl
        self.bannerUrl = bannerUrl
        self.content_types_id = content_types_id
        self.cast = cast
        self.isOffline = isOffline
        self.isFreeContent = isFreeContent
        self.categoryUUIDs = categoryUUIDs
        self.isLive = isLive
    }
    
    static func ==(lhs: QueueModel, rhs: QueueModel) -> Bool {
        return lhs.name == rhs.name;
    }
}
