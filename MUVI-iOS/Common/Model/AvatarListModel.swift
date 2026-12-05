//
//  AvatarListModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 06/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class AvatarListModel{
    public var avatarUrl : String?
    public var avatarName: String?
    public var avatarUuid: String?
    public var isSelected: Bool?
    
    init(){}
    
    init(avatarList:AvatarList,isSelected:Bool = false){
        self.avatarUrl = avatarList.avatarUrl
        self.avatarName = avatarList.avatarName
        self.avatarUuid = avatarList.avatarUuid
        self.isSelected = isSelected
    }
}
