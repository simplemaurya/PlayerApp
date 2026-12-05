//
//  LastSeenModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 21/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
open class LastSeenModel
{
    open var code: Int?
    open var status:String?
    open var msg:String?
  
    var series_no:String = ""
    var last_seen_stream_uniq_id: String = ""
    var last_seen_muvi_uniq_id : String = ""
    var completd_status : Int? = 0
    var next_episodes:[StreamUniquId]?
    
    
    public init(code:Int, status:String, msg:String,series_no:String,last_seen_stream_uniq_id:String,last_seen_muvi_uniq_id:String,completd_status:Int,next_episodes:[StreamUniquId])//
    {
        
        self.code = code
        self.status = status
        self.msg = msg
        self.series_no = series_no
        self.last_seen_stream_uniq_id = last_seen_stream_uniq_id
        self.last_seen_muvi_uniq_id = last_seen_muvi_uniq_id
        self.completd_status = completd_status
        self.next_episodes = next_episodes
        
    }
}
