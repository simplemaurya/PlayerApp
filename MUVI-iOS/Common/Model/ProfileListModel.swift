//
//  ProfileListModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 26/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ProfileListModel{
    public var enduserProfileUuid : String?
    public var profileName: String?
    public var avatar : String?
    public var avatarUuid : String?
    public var enduserMaturityRatingUuid: String?
    public var enduserMaturityRatingMinAge : Int?
    public var userUuid : String?
    public var userName : String?
    public var userEmail : String?
    public var defaultProfile : Bool?
    
    init(){}
    
    init(profileList:ProfileList){
        self.enduserProfileUuid = profileList.enduserProfileUuid
        self.profileName = profileList.profileName
        self.avatar = profileList.avatar
        self.avatarUuid = profileList.avatarUuid
        self.enduserMaturityRatingUuid = profileList.enduserMaturityRatingUuid
        self.enduserMaturityRatingMinAge = profileList.enduserMaturityRatingMinAge
        self.userUuid = profileList.userUuid
        self.userName = profileList.userName
        self.userEmail = profileList.userEmail
        self.defaultProfile = profileList.defaultProfile
    }
}

