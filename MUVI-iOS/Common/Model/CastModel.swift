//
//  CastModel.swift
//  MUVI-iOS
//
//  Created by MUVI on 23/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation

struct CastData: Codable {
    
    var code: Int?
    var celibrity: [CastModel]?
    
}
struct CastModel: Codable {
    
    var name: String?
    var cast_type: String?
    var celebrity_image: String?
    var permalink: String?
}
/*class CastModel {
    
    var castName: String
    var castType: String
    var celebImage: String
    var permalink: String
    
    init(castName: String, castType: String,celebImage: String,permalink:String) {
        
        self.castName = castName
        self.castType = castType
        self.celebImage = celebImage
        self.permalink = permalink
        
    }
    
}*/
