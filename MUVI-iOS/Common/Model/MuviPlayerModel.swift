//
//  MuviPlayerModel.swift
//  MUVI-iOS
//
//  Created by Apple on 12/11/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import MuviPlayer

class MuviPlayerModel {
    
    var videoUrl                : String?
    var hls_url                 : String?
    var played_length           : String
    var waterMark               : WaterMarkModel?
    var videoResolution         : [OfflineUrl]?
    var defaultVideoResolution  : String
//    var subtitleData            : [SubtitleDetails]?
    var thirdparty_url          : String?
    var isLiveFeed              : Int?
    var licenseUrl              : String?
    var download_status         : Int?
    var isDrm                   : Int?
    var contentUniqID           : String?
    var streamUniqID            : String?
    var seasonID                : String?
    var contentTypesID          : String?
    
    var studioApprovedUrl       : String?
    var isOffline               : Int = 0
    
    var chromecastLicenseUrl    : String?
    var parentContentName       : String?
    var childContentName        : String?
    var episodeNumber           : String?
    var duration                : String?
    var contentStory            : String?
    var drmTokenForOffline      : String?
    var hasVideoCard            : Int = 0
    
    var contentAssetType : Int = 0
    
    var contentLevel: Int? = 0
    var contentParentUuid: String?
    var rootParentUuid: String?
    
    var subtitleData : [SubtitleInfoModel]?
    var preferredSubtitle: PreferredSubtitle?
    var ad : AdDetailsInfo?
    var adServerCode : String?
    var adPreRoll      : AdRoll?
    var adMidRoll      : [AdRoll]?
    var adPostRoll     : AdRoll?
    
    var title : String?
    var description : String?
    var userType         :String?
    var contentCreatedBy :String?
   
    var maturityRating          : Int?
    var structureuuid : String?
    
    init(mediadetails: MediaDetails){
        self.ad = mediadetails.ad
        self.adServerCode = mediadetails.ad?.adServerCode
        self.adPreRoll = mediadetails.ad?.preRoll
        self.adMidRoll = mediadetails.ad?.midRoll
        self.adPostRoll = mediadetails.ad?.postRoll
        self.videoUrl = mediadetails.videoDetails?.mpegPath ?? ""
        self.hls_url                = mediadetails.videoDetails?.hlsPath ?? ""
        self.played_length          = "\(mediadetails.videoDetails?.resumeTime)"
       // self.waterMark              = "waterMark"
        self.videoResolution        = mediadetails.videoDetails?.offlineUrl
//        self.subtitleData           = mediadetails.videoDetails?.subtitle
        self.licenseUrl             = mediadetails.license?.fairPlay
       // self.download_status        = download_status
        self.isDrm                  = mediadetails.videoDetails?.isDrm ?? 0
        self.contentUniqID          = ""
        self.streamUniqID           = ""
        
        self.seasonID               = ""
        self.contentTypesID         = "\(mediadetails.contentAssetType)"
        self.studioApprovedUrl      = ""//studioApprovedUrl
        self.thirdparty_url         = mediadetails.videoDetails?.thirdPartyUrl ?? ""
        self.chromecastLicenseUrl   = mediadetails.license?.wideVine ?? ""
        
        self.parentContentName      = ""
        self.childContentName       = ""
        self.episodeNumber          = ""
        self.duration               = mediadetails.videoDetails?.duration ?? ""
        self.contentStory           = ""
        self.defaultVideoResolution = ""
        self.drmTokenForOffline     = mediadetails.license?.fairPlay ?? ""
        self.hasVideoCard           = 0
        
        self.contentAssetType = mediadetails.contentAssetType ?? 1
        
        self.contentLevel = 0
        self.contentParentUuid = ""
        
        self.isLiveFeed = mediadetails.videoDetails?.isLiveFeed
        
        self.title = mediadetails.contentName
        self.description = mediadetails.contentDesc
        self.isDrm  = mediadetails.videoDetails?.isDrm
        self.subtitleData = mediadetails.videoDetails?.subtitle?.map({
            return SubtitleInfoModel(languageCode: $0.languageCode, subtitleUrl: $0.subtitleUrl, languageType: $0.languageType, subtitleName: $0.subtitleName)
        })
        
    }
    
    init(mediadetails: MediaDetailsTrailer){
           self.videoUrl = mediadetails.trailerDetails?.fileUrl ?? ""
           self.hls_url                = mediadetails.trailerDetails?.fileUrl ?? ""
           self.played_length          = ""
          // self.waterMark              = "waterMark"
          // self.videoResolution        = mediadetails.trailerDetails?.offlineUrl
//           self.subtitleData           = mediadetails.trailerDetails?.subtitle
           self.licenseUrl             = mediadetails.license?.fairPlay
          // self.download_status        = download_status
           
           self.contentUniqID          = ""
           self.streamUniqID           = ""
           
           self.seasonID               = ""
          // self.contentTypesID         = "\(mediadetails.contentAssetType)"
           self.studioApprovedUrl      = ""//studioApprovedUrl
           self.thirdparty_url         =  ""//mediadetails.trailerDetails?.thirdPartyUrl ?? ""
           self.chromecastLicenseUrl   = mediadetails.license?.wideVine ?? ""
           
           self.parentContentName      = ""
           self.childContentName       = ""
           self.episodeNumber          = ""
           self.duration               = mediadetails.trailerDetails?.duration ?? ""
           self.contentStory           = ""
           self.defaultVideoResolution = ""
           self.drmTokenForOffline     = ""
           self.hasVideoCard           = 0
        
        self.subtitleData = mediadetails.trailerDetails?.subtitle?.map({
            return SubtitleInfoModel(languageCode: $0.languageCode, subtitleUrl: $0.subtitleUrl, languageType: $0.languageType, subtitleName: $0.subtitleName)
        })
           
       }
    
    init(videoURL: String = "", hls_url: String = "", played_length: String = "", waterMark: WaterMarkModel = WaterMarkModel(), videoResolution: [VideoResolutionModel] = [VideoResolutionModel](), subtitleData: [SubtitleInfoModel] = [SubtitleInfoModel](), thirdparty_url: String = "", licenseUrl: String = "", chromecastLicenseUrl: String = "", download_status: Int = 0, contentUniqID: String = "", streamUniqID: String = "", seasonID: String = "", contentTypesID: String = "", studioApprovedUrl: String = "", parentContentName: String = "", childContentName: String = "", episodeNumber: String = "", duration: String = "", contentStory: String = "", defaultVideoResolution: String = "", drmTokenForOffline: String = "", hasVideoCard: Int = 0, contentLevel: Int = 0, contentParentUuid: String = "", maturityRating: Int = 0, structureuuid: String = ""){
        self.videoUrl               = videoURL
        self.hls_url                = hls_url
        self.played_length          = played_length
        self.waterMark              = waterMark
        //self.videoResolution        = videoResolution
        self.subtitleData           = subtitleData
        self.licenseUrl             = licenseUrl
        self.download_status        = download_status
        
        self.contentUniqID          = contentUniqID
        self.streamUniqID           = streamUniqID
        
        self.seasonID               = seasonID
        self.contentTypesID         = contentTypesID
        self.studioApprovedUrl      = studioApprovedUrl
        self.thirdparty_url         = thirdparty_url
        self.chromecastLicenseUrl   = chromecastLicenseUrl
        
        self.parentContentName      = parentContentName
        self.childContentName       = childContentName
        self.episodeNumber          = episodeNumber
        self.duration               = duration
        self.contentStory           = contentStory
        self.defaultVideoResolution = defaultVideoResolution
        self.drmTokenForOffline     = drmTokenForOffline
        self.hasVideoCard           = hasVideoCard
        
        self.contentLevel = contentLevel
        self.contentParentUuid = contentParentUuid
        
        self.maturityRating = maturityRating
        self.structureuuid = structureuuid
    }
}

class WaterMarkModel
{
    var status: Int?
    var email: Int?
    var ip: Int?
    var date: Int?
    var phoneNumber : Int?
    var opacity : Int?
    var behaviour : Int?
    var time : Int?
    var timeConstant : Int?
    var position : MuviWaterMarkPosition = .dynamic
    
    init(status: Int = 0, email: Int = 0, ip: Int = 0, date: Int = 0, phoneNumber: Int = 0,opacity : Int = 0, behaviour : Int = 0, position : MuviWaterMarkPosition = .dynamic, time : Int = 0, timeConstant : Int = 0){
        self.status = status
        self.email = email
        self.ip = ip
        self.date = date
        self.phoneNumber = phoneNumber
        self.behaviour = behaviour
        self.opacity = opacity
        self.position = position
        self.time = time
        self.timeConstant = timeConstant
    }
}

class VideoResolutionModel
{
    var resolution:String = ""
    var url:String = ""
    init(mediaresolution: OfflineUrl){
        self.resolution = mediaresolution.resolution ?? ""
        self.url = mediaresolution.url ?? ""
        
    }
    init(resolution:String = "" ,url:String = "") {
        self.resolution = resolution
        self.url = url
    }
    
}

struct SubtitleInfoModel : Codable{
    
    /// language_code
    public var languageCode: String?
    
    /// subtitle_url
    public var subtitleUrl: String?
    
    /// language_type
    public var languageType: String?
    
    /// subtitle_name
    public var subtitleName: String?
}

class AudioPlayerModel {
    var audioUrl                : String?
    var download_status         : Int?
    var contentUniqID           : String?
    var streamUniqID            : String?
    var contentTypesID          : String?
    var studioApprovedUrl       : String?
    var isOffline               : Int = 0
    var parentContentName       : String?
    var childContentName        : String?
    var duration                : String?
    var contentStory            : String?
    var resumeTime              : Float?
    var contentAssetType        : Int = 0
    var ad                      : AdDetailsInfo?
    var userType                = ""
    var contentCreatedBy        = ""
    var maturityRating          : Int = 0
    var castName                : String?
    var isLive                  : Int?
    var hlsPath                 : String?
    var licenseURL              : String?
    var isDrm                   : Int?
    
    init(){}
    init(mediadetails: MediaDetails){
        self.audioUrl               = mediadetails.audioDetails?.fileUrl ?? ""
        self.contentUniqID          = ""
        self.streamUniqID           = ""
        self.contentTypesID         = "\(mediadetails.contentAssetType)"
        self.studioApprovedUrl      = ""//studioApprovedUrl
        self.parentContentName      = ""
        self.childContentName       = ""
        self.duration               = mediadetails.audioDetails?.duration ?? ""
        self.contentStory           = ""
        self.resumeTime             = mediadetails.audioDetails?.resumeTime
        self.contentAssetType       = mediadetails.contentAssetType ?? 2
        self.ad                     = mediadetails.ad
        self.castName               = ""
        self.isLive                 = mediadetails.audioDetails?.isLiveFeed
        self.hlsPath                = mediadetails.audioDetails?.hlsPath ?? ""
        self.licenseURL             = mediadetails.license?.fairPlay
        self.isDrm                  = mediadetails.audioDetails?.isDrm
    }
    
    // Audio URL Helper
    func getAudioURL() -> String {
        if self.isLive == 1, let hlsPath = self.hlsPath, !hlsPath.isEmpty {
            return hlsPath
        }
        
        return self.audioUrl ?? ""
    }
}

struct OfflineLicenseTokenModel{
    var offlineLicenseUrl = ""
    var offlineLicenseToken = ""
}

public struct MediaAdRoll {
    var rolltype: Int = 0
    var adTag: String = ""
    var isSkippable: Int = 0
    var rollTime: Int = 0
    var durationType: Int = 0
    
    init(adTag: String = "", isSkippable: Int = 0, rolltype: Int = 0, rollTime: Int = 0, durationType: Int = 0) {
        self.adTag = adTag
        self.isSkippable = isSkippable
        self.rolltype = rolltype
        self.rollTime = rollTime
    }
}
