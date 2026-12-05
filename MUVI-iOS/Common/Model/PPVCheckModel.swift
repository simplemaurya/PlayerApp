//
//  PPVCheckModel.swift
//  MUVI-iOS
//
//  Created by MUVI on 23/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
open class PPVCheckModel
{
    open var code: Int?
    open var status:String?
    open var msg:String?
    //    var videoUrl: String?
    //    var trailerUrl: String?
    //    var playedLength: String?
    
    
    public init(code:Int, status:String, msg:String )
    {
        //, videoUrl:String, trailerUrl:String, playedLength:String
        
        self.code = code
        self.status = status
        self.msg = msg
        //        self.videoUrl = videoUrl
        //        self.trailerUrl = trailerUrl
        //        self.playedLength = playedLength
        
        
    }
}

