//
//  ContentPartnerModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 03/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation

class ContentPartnerModel{
    var name : String? = nil
    var mobile: String? = nil
    var email: String? = nil
    var companyName: String? = nil
    var userUuid: String? = nil
    var profileImageUrl: String? = nil
    var about: String? = nil
    var coverImageUrl: String? = nil
    var createdDate: String? = nil
    
    init(){}
    
    init(name: String, mobile: String, email: String, companyName: String , coverImageUrl:String, userUuid: String, profileImageUrl: String, about: String, createdDate: String)
    {
        self.name = name
        self.mobile = mobile
        self.email = email
        self.companyName = companyName
        self.coverImageUrl = coverImageUrl
        self.userUuid = userUuid
        self.profileImageUrl = profileImageUrl
        self.about = about
        self.createdDate = createdDate
    }
}
