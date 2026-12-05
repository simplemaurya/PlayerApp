//
//  ChromcastOutputModel.swift
//  Sapphire
//
//  Created by sujit on 20/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
class ChromcastOutputModel{
    var castTitle = ""
    var castSeason = ""
    var castPoster = ""
    var castDuration = ""
    
    
    
    init(castTitle:String, castSeason:String, castPoster:String,castDuration:String)
    {
        self.castTitle = castTitle
        self.castSeason = castSeason
        self.castPoster = castPoster
        self.castDuration = castDuration
        
}
}
