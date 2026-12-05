//
//  videoDetails.swift
//  iOn Sport
//
//  Created by Muvi on 26/07/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
class videoDetails
{
    var resolution:String = ""
    var url:String = ""
    var videoSize: String  =  ""
    var bandWidth: String = ""
    
    init(resolution:String = "" ,url:String = "", videoSize: String =  "", bandWidth: String = "") {
        
        self.resolution = resolution
        self.url = url
        self.videoSize = videoSize
        self.bandWidth = bandWidth
    }
    
}
