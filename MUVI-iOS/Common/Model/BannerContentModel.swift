//
//  BannerContentModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 15/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

class BannerContentModel{
    public var contentUuid : String?
    public var structureUuid: String? = nil
    public var contentName: String? = nil
    public var bannerIsParent : String?
    public var contentParentUuid : String?
    public var rootParentUuid : String?
    public var contentAssetType : Int?
    public var contentLevel : Int?
  
    init(){}
    
    init(contentUuid : String,structureUuid: String,contentName: String,bannerIsParent : String,contentParentUuid : String,rootParentUuid : String,contentAssetType: Int,contentLevel: Int){
        self.contentName = contentName
        self.contentUuid = contentUuid
        self.structureUuid = structureUuid
        self.bannerIsParent = bannerIsParent
        self.contentParentUuid = contentParentUuid
        self.rootParentUuid = rootParentUuid
        self.contentAssetType = contentAssetType
        self.contentLevel = contentLevel
    }
}
