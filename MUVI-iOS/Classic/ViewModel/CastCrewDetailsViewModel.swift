//
//  CastCrewDetailsViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 26/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class CastCrewDetailsViewModel:Codable {
    
    var castName:String?
    var posterName:String?
    var permalink:String?
    var summary:String?
    var cast_type:String?
    var celebrity_image:String?
    var poster_url:String?
    var story:String?
    var content_types_id:String?
    var genre:String?
    var release_date:String?
    var idForCast:String?
    
    init(castCrewModel: CastList){
        self.posterName = castCrewModel.castImageDetails?.fileName
         self.permalink = castCrewModel.castUuid
         self.summary = castCrewModel.castBio
         self.cast_type = ""
        self.celebrity_image = castCrewModel.castImageDetails?.fileName
         self.poster_url = castCrewModel.castImageDetails?.fileUrl
         self.story = castCrewModel.castBio
        self.castName = castCrewModel.castName
        // self.content_types_id = castCrewModel.content_types_id
        // self.release_date = castCrewModel.release_date
         self.idForCast = castCrewModel.castUuid
    }
}
