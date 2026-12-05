//
//  OfflineViewModel.swift
//  MUVI-iOS
//
//  Created by Monali's Mac on 17/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
class offlineViewModel{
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
    
    init(offlineModel: DownloadDataModel){
        self.filename = offlineModel.filename
        self.story = offlineModel.story
        self.genre = offlineModel.genre
        self.parentContentName = offlineModel.parentContentName
        self.videoDuration = offlineModel.videoDuration
        self.movieurl = offlineModel.movieurl
        self.parentPosterUrl = offlineModel.parentPosterUrl
        self.tokenPath = offlineModel.tokenPath
        self.movie_stream_uniq_id = offlineModel.movie_stream_uniq_id
        self.muvi_uniq_id = offlineModel.muvi_uniq_id
        self.user_id = offlineModel.user_id
        self.type = offlineModel.type
        self.seasonNumber = offlineModel.seasonNumber
        self.childPosterUrl = offlineModel.childPosterUrl
        self.episodeNumber = offlineModel.episodeNumber
        self.childTitle = offlineModel.childTitle
        self.fileSize = offlineModel.fileSize
        self.contentTypeId = offlineModel.contentTypeId
        
    }
}
