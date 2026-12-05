//
//  ContentForRate.swift
//  FirstDigital
//
//  Created by MUVI on 27/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
class ContentForRate: Codable
{
    var display_name: String?
    var created_date: String?
    var rating : String?
    var review: String?
    var statusForCMSPart: String?
    
    
    init(display_name: String, created_date: String,rating : String,review: String, statusForCMSPart: String)
    {
        
        self.display_name = display_name
        
        self.created_date = created_date
        
        self.rating = rating
        
        self.review = review
        
        self.statusForCMSPart = statusForCMSPart
        
    }
}
