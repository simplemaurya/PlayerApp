//
//  TrailerDetailsModel.swift
//  MUVI-iOS
//
//  Created by Sujit on 15/10/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
open class TrailerDetailsModel
{
    open var code: Int?
    open var status:String?
    open var msg:String?
    //var videoUrl: String?
    var trailer_url: String?
    //var playedLength: String?
    var studio_approved_url:String = ""
    var licenceUrl:String = ""
   // var is_offline:Int!
  //  var download_status:Int!
    var trailer_resolution:String?
    //var third_party_url = ""
    
    //ad implementation by dipya
//    var adActive: String!
//    var channel_id:String!
//    var ad_network_id:String!
//    var midroll_values:String!
    var thirdparty_url:String!
    var is_convertedd:Int = 0
//    var midAds:Int = 0
//    var endAds:Int = 0
    
    
    public init(code:Int, status:String, msg:String, trailer_url:String, trailer_resolution:String,   is_convertedd:Int,thirdparty_url: String,licenceUrl: String,studio_approved_url: String)
    {
        
        self.code = code
        self.status = status
        self.msg = msg
       
//        self.videoUrl = videoUrl
        self.trailer_url = trailer_url
//        self.playedLength = playedLength
        
//
        //add by durga
//        self.is_offline = is_offline
//        self.download_status = download_status
        self.trailer_resolution = trailer_resolution
        
        //ad implementation by dipya
//        self.adActive = adActive
//        self.channel_id = channel_id
//        self.ad_network_id = ad_network_id
//        self.midroll_values = midroll_values
      
        self.is_convertedd = is_convertedd
        self.thirdparty_url = thirdparty_url
        self.licenceUrl = licenceUrl
        self.studio_approved_url = studio_approved_url
     //   self.third_party_url = third_party_url
//        self.midAds = midAds
//        self.endAds = endAds
        
    }
}
