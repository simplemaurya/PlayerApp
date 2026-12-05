//
//  SettingsMenuModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation

class SettingsMenuModel{
    var menuName: String
    var menuPermalink: String
    var menuHintText: String
    //var isHidden: Bool
    var isEnable: Bool
    var cellId: String
    var mainMenuId: String
    var menuHintId: String
    var switchId: String
    
    init(menuName: String,
         menuPermalink: String = "",
         menuHintText: String,
         isEnable: Bool = true,
         cellId: String = "",
         mainMenuId: String = "",
         menuHintId: String = "",
         switchId: String = ""){
        self.menuName = menuName
        self.menuPermalink = (menuPermalink == "") ? menuName : menuPermalink
        self.menuHintText = menuHintText
        self.isEnable = isEnable
        self.cellId = cellId
        self.mainMenuId = mainMenuId
        self.menuHintId = menuHintId
        self.switchId = switchId
    }
}
