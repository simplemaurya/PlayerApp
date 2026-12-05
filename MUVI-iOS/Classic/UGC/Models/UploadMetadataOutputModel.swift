//
//  UploadMetadataOutputModel.swift
//  MUVI-iOS
//
//  Created by Santanu on 20/09/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
class UploadMetadataOutputModel
{
  
    var feedUrl: String
    var streamUrl: String
    var streamKey: String
    var movieId: String
    var uniqId: String
    var movieStreamUniqId: String
    var uploadVideoPath: String
   
    
    init(feedUrl: String, streamUrl: String, streamKey: String, movieId: String, uniqId:String,movieStreamUniqId: String, uploadVideoPath: String)
    {
        self.feedUrl = feedUrl
        self.streamUrl = streamUrl
        self.streamKey = streamKey
        self.movieId = movieId
        self.uniqId = uniqId
        self.movieStreamUniqId = movieStreamUniqId
        self.uploadVideoPath = uploadVideoPath
    }
}

