//
//  DownloadDataModel.swift
//  MUVI-iOS
//
//  Created by Monali's Mac on 08/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation

class DownloadDataModel{
    var filename = ""
    var story = ""
    var genre = ""
    var parentContentName = ""
    var videoDuration = ""
    var movieurl = ""
    var parentPosterUrl = ""
    var tokenPath = ""
    var movie_stream_uniq_id = ""
    var muvi_uniq_id = ""
    var user_id = ""
    var type  = ""
    var seasonNumber  = ""
    var childPosterUrl = ""
    var episodeNumber = ""
    var childTitle = ""
    var fileSize = 0.0
    var contentTypeId = ""
    
    init(filename:String,story:String,genre:String,parentContentName:String,videoDuration:String,movieurl:String,parentPosterUrl:String,tokenPath:String,movie_stream_uniq_id:String,muvi_uniq_id:String,user_id:String,type:String,seasonNumber:String,childPosterUrl:String,episodeNumber:String,childTitle:String,fileSize:Double,contentTypeId:String){
        
        self.filename = filename
        self.story = story
        self.genre = genre
        self.parentContentName = parentContentName
        self.videoDuration = videoDuration
        self.movieurl = movieurl
        self.parentPosterUrl = parentPosterUrl
        self.tokenPath = tokenPath
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.muvi_uniq_id = muvi_uniq_id
        self.user_id = user_id
        self.type = type
        self.seasonNumber = seasonNumber
        self.childPosterUrl = childPosterUrl
        self.episodeNumber = episodeNumber
        self.childTitle = childTitle
        self.fileSize = fileSize
        self.contentTypeId = contentTypeId
        
    }
}


struct OfflineDataModel{
    var playerData        : MuviPlayerModel
    var posterImage       : String
    var parentPoster      : String
    var fileSize          : String
    var videoDuration     : String
    var seasonData        : [OfflineSeasonData]?
    var seasonName        : String
    var numberOfEpisodes  : Int?
    var isParent          : String?
    var status            : String?
    var contentlavel      : Int?
    var castDetails       : String?
    var expiryDate        : Date?
    var isPlaylist        : Bool?
    var contentParentUuid : String?
}


struct OfflineSeasonData{
    var seasonNumber    : String
    var seasonName      : String
    var seasonPoster    : String
    var episodes        : OfflineEpisodeData?
    var isPlaylist      : Bool
}

struct OfflineEpisodeData{
    var playerData      : MuviPlayerModel
    var posterImage     : String
    var fileSize        : String
    var videoDuration   : String
    var status          : String
    var castDetails     : String
    var expiryDate      : Date?
}
