//
//  VideoDetailsModel.swift
//  MUVI-iOS
//
//  Created by MUVI on 23/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
open class VideoDetailsModel
{
    open var code: Int?
    open var status:String?
    open var msg:String?
    var videoUrl: String?
    var trailerUrl: String?
    var playedLength: String?
    var studio_approved_url:String = ""
    var licenceUrl:String = ""
    var is_offline:Int!
    var download_status:Int!
    var videoResolution:String?
    
    //ad implementation by dipya
    var adActive: String!
    var channel_id:String!
    var ad_network_id:String!
    var midroll_values:String!
    var thirdparty_url:String!
    var startAds:Int = 0
    var midAds:Int = 0
    var endAds:Int = 0
    var video_card_enabled:Int = 0
    
    public init(code:Int, status:String, msg:String, videoUrl:String, trailerUrl:String, playedLength:String,licenceUrl:String,studio_approved_url:String, is_offline:Int, download_status:Int, videoResolution:String,adActive:String, channel_id:String, ad_network_id:String, midroll_values:String, thirdparty_url:String, startAds:Int,midAds:Int,endAds:Int,video_card_enabled:Int)
    {
        
        self.code = code
        self.status = status
        self.msg = msg
        self.licenceUrl = licenceUrl
        self.videoUrl = videoUrl
        self.trailerUrl = trailerUrl
        self.playedLength = playedLength
        self.studio_approved_url = studio_approved_url
        
        //add by durga
        self.is_offline = is_offline
        self.download_status = download_status
        self.videoResolution = videoResolution
        
        //ad implementation by dipya
        self.adActive = adActive
        self.channel_id = channel_id
        self.ad_network_id = ad_network_id
        self.midroll_values = midroll_values
        self.thirdparty_url = thirdparty_url
        self.startAds = startAds
        self.midAds = midAds
        self.endAds = endAds
        self.video_card_enabled = video_card_enabled
        
    }
}
