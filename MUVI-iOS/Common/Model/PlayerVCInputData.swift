//
//  PlayerVCInputData.swift
//  MUVI-iOS
//
//  Created by admin on 17/11/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation

public class PlayerVCInputData
{
    /// Variable use for differentiate bet Trailer and Movie
    var playTraier:String = ""
    
    /// Variable use for muvi_uniq_id
    var muvi_uniq_id:String = ""
    
    /// variable use for movie_stream_uniq_id
    var movie_stream_uniq_id:String = ""
    
    /// variable use for season_id
    var season_id:String = ""
    
    /// Varibale use user id
    var user_id:String = ""
    
    /// user for ip address
    var ip_address:String = ""
    
    /// variable use for content types id
    var content_types_id:String = ""
    
    /// Variable use for authToken
    var authToken:String = ""
    
    /// Use for water mark enable or disable
    var isWaterMarkEnable:Bool = false
    
    /// use for email id
    var email:String = ""
    
    /// use for date
    var currentDate:String = ""
    
    /// use for video url for play video
    var videoUrl:String = ""
    
    /// content name
    var contentName:String = ""
    
    /// content genre
    var contentGenre:String = ""
    
    /// use for content story
    var contentStory:String = ""
    
    /// use for censor rating for the content
    var contentCensorRating:String = ""
    
    /// use for content video duration
    var contentVideoDuration:String = ""
    
    //use for poster
    var poster:String = ""
    
    //user for content uniw id
    var conmtentUniqId:String = ""
    
    //use for played length
    var played_length:String = ""
    
    //chromecast season
    var chromeSeason: String = ""
    
    //use fort resolution value
    var resolutionData:[videoDetails] = [videoDetails]()
    
    //use for current video resolution
    var videoResolution:String = ""
    
    //use for current video release year
    var releaseYear:String = ""
    
    //use for subtitle
    var subtitleData:[Subtitle] = [Subtitle]()
    //use for Series no
    var series_number = ""
//    //use for complted status
    var completd_status = 0
    //Array for SreamUniqueid
    var stream_unique_id_Array:[StreamUniquId] = [StreamUniquId]()
    //videocard enable
    var video_card_enabled = 0
    
    init(playTraier:String,muvi_uniq_id:String,movie_stream_uniq_id:String,season_id:String,user_id:String,ip_address:String,content_types_id:String,authToken:String,isWaterMarkEnable:Bool,email:String,currentDate:String,videoUrl:String,contentName:String,contentGenre:String,contentStory:String,contentCensorRating:String,contentVideoDuration:String,poster:String,conmtentUniqId:String,played_length:String,chromeSeason:String,resolutionData:[videoDetails],videoResolution:String,subtitleData:[Subtitle], releaseYear: String,series_number:String,completd_status:Int,stream_unique_id_Array:[StreamUniquId],video_card_enabled:Int) {
        
        self.playTraier = playTraier
        self.muvi_uniq_id = muvi_uniq_id
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.season_id = season_id
        self.user_id = user_id
        self.ip_address = ip_address
        self.content_types_id = content_types_id
        self.authToken = authToken
        self.isWaterMarkEnable = isWaterMarkEnable
        self.email = email
        self.currentDate = currentDate
        self.videoUrl = videoUrl
        self.contentName = contentName
        self.contentGenre = contentGenre
        self.contentStory = contentStory
        self.contentCensorRating = contentCensorRating
        self.contentVideoDuration = contentVideoDuration
        self.poster = poster
        self.conmtentUniqId = conmtentUniqId
        self.played_length = played_length
        self.chromeSeason = chromeSeason
        self.resolutionData = resolutionData
        self.videoResolution = videoResolution
        self.subtitleData = subtitleData
        self.releaseYear = releaseYear
        self.series_number = series_number
        self.completd_status = completd_status
        self.stream_unique_id_Array = stream_unique_id_Array
        self.video_card_enabled = video_card_enabled
    }
    
}


class MediaQueueModel: Equatable {
    var content_title: String
    var content_types_id: String
    var content_uniq_id: String
    var stream_uniq_id: String
    var default_poster: String
    var isFreeContent : Bool
    var season_no: String
    var episode_no: String
    var isPurchased: Bool
    var videoUrl: String
    var purchaseMessage: String
    var licenseUrl: String
    var played_length: String
    var description : String
    var videourl_for_casting : String
    //    var videoResolution: String
    var videoResolution:[videoDetails] = [videoDetails]()
    var subTitle :[Subtitle] = [Subtitle]()
    
    var resolutions:[VideoResolutionModel] = [VideoResolutionModel]()
    var muviPlayerData : MuviPlayerModel?
    
    var chromeCastUrl: String
    var video_card_enabled = 0
    var duration: String
    var purchaseCode: Int = 0
    var categories: String = ""

    init(content_title: String = "", content_types_id: String = "", content_uniq_id: String = "", stream_uniq_id: String = "", default_poster: String = "",season_no: String = "",episode_no: String = "", isPurchased: Bool = false, videoUrl: String = "", purchaseMessage: String = "", licenseUrl: String = "", played_length: String = "0",description: String = "" ,videourl_for_casting: String = "",videoResolution: [videoDetails] = [videoDetails](), subTitle :[Subtitle] = [Subtitle](), resolutions: [VideoResolutionModel] = [VideoResolutionModel](), chromeCastUrl: String = "", muviPlayerData: MuviPlayerModel = MuviPlayerModel(), duration: String = "", purchaseCode:Int = 0 ,isFreeContent : Bool = false, categories: String = ""){
        self.content_title = content_title
        self.content_types_id = content_types_id
        self.content_uniq_id = content_uniq_id
        self.stream_uniq_id = stream_uniq_id
        self.default_poster = default_poster
        self.season_no = season_no
        self.episode_no = episode_no
        self.isPurchased = isPurchased
        self.videoUrl = videoUrl
        self.purchaseMessage = purchaseMessage
        self.licenseUrl = licenseUrl
        self.played_length = played_length
        self.description = description
        self.videourl_for_casting = videourl_for_casting
        self.videoResolution = videoResolution
        self.subTitle = subTitle
        self.isFreeContent = isFreeContent
        self.resolutions = resolutions
        self.categories = categories
        self.chromeCastUrl = chromeCastUrl
        self.muviPlayerData = muviPlayerData
        self.duration = duration
        self.purchaseCode = purchaseCode
    }
    
    static func ==(lhs: MediaQueueModel, rhs: MediaQueueModel) -> Bool {
        return lhs.stream_uniq_id == rhs.stream_uniq_id
    }
}



public class DRMPlayerInputModel{
    
    
    var movieUrl: String
    var vediourl_for_casting: String = ""
    var licenceUrl: String = ""
    var SubtitleArray:[Subtitle] = [Subtitle]()
    var movieName: String
    var story: String
    
    var muvi_uniq_id: String
    var played_length : String
    var movie_stream_uniq_id : String
    var season_id: String
    var poster: String
    var isTrailer: Bool
    
    init(movieUrl: String, vediourl_for_casting: String, licenceUrl: String, SubtitleArray: [Subtitle], movieName: String, story: String, muvi_uniq_id: String, played_length: String, movie_stream_uniq_id: String, season_id: String, poster: String, isTrailer: Bool){
        
        self.movieUrl = movieUrl
        self.vediourl_for_casting = vediourl_for_casting
        self.licenceUrl = licenceUrl
        self.SubtitleArray = SubtitleArray
        self.movieName = movieName
        self.story = story
        self.muvi_uniq_id = muvi_uniq_id
        self.played_length = played_length
        self.movie_stream_uniq_id = movie_stream_uniq_id
        self.season_id = season_id
        self.poster = poster
        self.isTrailer = isTrailer
    }
}
