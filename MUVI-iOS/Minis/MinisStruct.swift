//
//  MinisStruct.swift
//  Sapphire
//
//  Created by Anshuman Das on 13/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

//MARK: - Mini Save Content Details
struct miniMetaDataStruct {
    var content_uuid  = ""
    var content_name = ""
    var content_desc = ""
    var content_category_uuid = ""
    var content_asset_type = 1
    var content_template_uuid = ""
    var file_uuid = ""
    var file_name = ""
    var content_subcategory_uuid = ""
    var content_asset_uuid = ""
    var videourl = ""
}

//MARK: - Mini video upload api response : TODO - Move to apisdk project
public struct UploadMiniVideoOutput : Codable {
    public var code: Int?
    public var data: [MiniVideoInfo?]
    public var message: String? = nil
}

public struct MiniVideoInfo : Codable {
    public var fileName : String? = nil
    public var fileUrl: String? = nil
    public var fileUuid: String? = nil
}

//MARK: - Mini Player Details
struct MiniPlayerStruct {
    var contentUuid  = ""
    var contentName = ""
    var contentDesc = ""
    var contentVideoURL = ""
    var contentPosterImage = ""
    var totalLikesCount: Int? = nil
    var totalDislikesCount: Int? = nil
    var likeStatus: Int? = nil
    var endUserDetails: EndUserDetails?
}
