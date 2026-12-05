//
//  NotificationModel.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 23/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

class NotificationModel {
    var sentPushNotificationUuid: String? = nil
    var pushTitle: String? = nil
    var pushContent: String? = nil
    var pushTarget: String? = nil
    var image: String? = nil
    var userTarget: String? = nil
    var createdAt: String? = nil
    var contentUuid: String = ""
    var structureUuid: String = ""
    var contentAssestType : Int = 0
    var isPlaylist: Int = 0
    var playlistUuid: String = ""
    var pushNotificationUuid: String = ""
    var customUrl: String = ""
    var isParent: Int = 0
    var contentLevel: Int = 0
    var rootParentUuid: String = ""
    var contentParentUuid: String = ""
    var maturityRating: Int = 0
    
    init() {}
    
    init(customUrl:String){
        self.customUrl = customUrl
    }
    
    init(contentUuid: String, structureUuid: String, contentAssestType: Int, isParent: Int, contentLevel: Int, contentParentUuid: String, rootParentUuid: String, maturityRating: Int) {
        self.contentUuid = contentUuid
        self.structureUuid = structureUuid
        self.contentAssestType = contentAssestType
        self.isParent = isParent
        self.contentLevel = contentLevel
        self.contentParentUuid = contentParentUuid
        self.rootParentUuid = rootParentUuid
        self.maturityRating = maturityRating
    }
    
    init(isPlaylist: Int, playlistUuid: String, contentAssestType: Int) {
        self.isPlaylist = isPlaylist
        self.playlistUuid = playlistUuid
        self.contentAssestType = contentAssestType
    }
    
    init(sentPushNotificationUuid: String, pushTitle: String, pushContent: String, pushTarget: String, image: String, userTarget: String, createdAt: String, contentUuid: String, structureUuid: String, contentAssestType: Int) {
        self.sentPushNotificationUuid = sentPushNotificationUuid
        self.pushTitle = pushTitle
        self.pushContent = pushContent
        self.pushTarget = pushTarget
        self.image = image
        self.userTarget = userTarget
        self.createdAt = createdAt
        self.contentUuid = contentUuid
        self.structureUuid = structureUuid
        self.contentAssestType = contentAssestType
    }
}
