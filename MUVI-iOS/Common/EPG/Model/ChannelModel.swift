//
//  ChannelModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 22/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

public class ChannelModel {
    var channelUuid = ""
    var channelName = ""
    var channelDescription = ""
    var channelLogo = ""
    var channelBanner = ""
    var channelType = ""
    var isFreeChannel = false
    var categoryName = ""
    var channelPermalink = ""
    var videoUrl = ""
    var thirdPartyUrl = ""
    var hlsPath = ""
    var channelDuration = ""
    var maturityRating = 0
    var createdBy = ""
    var userType = ""
    var structureUuid = ""
    var rootParentUuid = ""
    var isParent = 0
    var contentParentUuid: String? = nil
    var path = ""
    var contentLevel = 0
    var epgJsonUrl = ""
    var channelData: ChannelData?
    var schedule: [Program]?
    var groupedSchedule: [String: [Program]] = [:]
    
    //Initialize from ContentList
    init(content: ContentList) {
        self.channelUuid = content.contentUuid ?? ""
        self.channelName = content.contentName ?? ""
        self.channelDescription = content.contentDesc ?? ""
        self.channelBanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.channelType = String(content.contentAssetType ?? 0)
        self.isFreeChannel = content.isFreeContent ?? false
        self.categoryName = content.categories?.first?.categoryName ?? ""
        self.channelPermalink = content.contentPermalink ?? ""
        self.videoUrl = content.videoDetails?.fileUrl ?? ""
        self.thirdPartyUrl = content.videoDetails?.thirdPartyUrl ?? ""
        self.hlsPath = content.videoDetails?.hlsPath ?? ""
        self.channelDuration = content.videoDetails?.duration ?? ""
        self.maturityRating = content.maturityRating ?? 0
        self.createdBy = content.contentCreatedBy ?? ""
        self.userType = content.userType ?? ""
        self.structureUuid = content.structureUuid ?? ""
        self.rootParentUuid = content.rootParentUuid ?? ""
        self.isParent = content.isParent ?? 0
        self.contentParentUuid = content.contentParentUuid
        self.path = content.path ?? ""
        self.contentLevel = content.contentLevel ?? 0
        
        /**********************************************OLD****************************************/
        ///self.epgJsonUrl = content.contentEpgDetails?.epgUrlJson ?? ""
        ///self.channelLogo = content.posters?.mobileApps?[0].fileUrl ?? ""
        /********************************************************************************************/
        
        /**********************************************NEW****************************************/
        let jsonField = content.customFieldData?.first {
            return $0.customFieldName?.lowercased() == "json"
        }
        self.epgJsonUrl = jsonField?.customFieldValue ?? ""
        
        
        if let jsonUrl = jsonField?.customFieldValue, !jsonUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            self.epgJsonUrl = jsonUrl
        } else {
            self.fetchDummyEPG(completion: { dummyJsonUrl in
                self.epgJsonUrl = dummyJsonUrl ?? ""
            })
        }
        
        let logoField = content.customFieldData?.first {
            return $0.customFieldName?.lowercased() == "channel logo"
        }
        
        self.channelLogo = logoField?.customFieldValue ?? ""
        /********************************************************************************************/
    }
    
    // Fetch dummy epg json data
    func fetchDummyEPG(completion: @escaping (String?) -> Void) {
        guard let url = URL(string: "\(Utility.shared.baseUrl)v2/playout/getdummyepgjson") else {
            completion(nil)
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard error == nil,
                  let data = data else {
                completion(nil)
                return
            }

            completion(String(data: data, encoding: .utf8))
        }.resume()
    }
}
