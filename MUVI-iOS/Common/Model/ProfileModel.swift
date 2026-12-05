//
//  ProfileModel.swift
//  MUVI-iOS
//
//  Created by MUVI on 23/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
open class ProfileModel
{
    open var code: Int?
    open var status:String?
    open var msg:String?
    var displayName: String?
    var email: String?
    var image: String?
    var country: String?
    var language: String?
    var birth_date: String?
    var gender: String?
    
    
    public init(code:Int,status:String,msg:String, displayName:String,email:String,image:String,country:String,language:String,birth_date:String,gender:String)
    {
        
        self.code = code
        self.status = status
        self.msg = msg
        self.displayName = displayName
        self.email = email
        self.image = image
        self.country = country
        self.language = language
        self.birth_date = birth_date
        self.gender = gender
    }
}
