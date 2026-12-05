//
//  castDetailsViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 05/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import UIKit

class castDetailsViewModel {
    
    //Cast UUID
    var permalink: String?
    // variable used for cast and crew array
    var CastCrewDetailsArray:[CastCrewDetailsViewModel] = [CastCrewDetailsViewModel]()
    // variable used for posterUrl string
    var posterURL:String = ""
    // variable used for postername string
    var posterName:String = ""
    // variable used for story string
    var story:String = ""
    // variable used for content type string
    var content_types_id:String = ""
    // variable used for genre string
    var genre:String = ""
    // variable used for posterUrl string
    var posterURLString:String = ""
    // variable used for name string
    var name:String = ""
    // variable used for summary string
    var summary:String = ""
    // variable used for cast_image string
    var cast_image:String = ""
    // variable used for release_date string
    var release_date:String = ""
    // Variable used for accessing Controller()
    var objectC = Controller()
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var controler = Muvi6ApiController()
    
    
    //Call Back
    var showActivityIndicator: ((Bool)-> ())?
    var showInternetView: ((Bool)-> ())?
    var reloadTableView: ((Bool)-> ())?
    var showHideTableView: ((Bool)-> ())?
    
    
    
    
    //CastcrewDetails : Function for Api Call
    func getCastRealtedContent(castUuid: String){
       
    }
}
