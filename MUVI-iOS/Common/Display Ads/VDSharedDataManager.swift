//
//  VDSharedDataManager.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 26/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

final class VDSharedDataManager {

    static let shared = VDSharedDataManager()

    private init() {}

    ///Stored Response
    private(set) var response: VDOutputModel?

    ///Main Data
    var data: VDOutputModel? {
        return response
    }

    /// Banner Dimension
    var bannerDimension: BannerDimension? {
        return data?.bannerDimension
    }

    /// Ads
    var adDetails: VDAdDetails? {
        return data?.adDetails
    }

    var iosAds: [AdDetails] {
        return data?.adDetails?.iosAds ?? []
    }
    
    ///Update
    func update(with response: VDOutputModel) {
        self.response = response
    }

    ///Clear
    func clear() {
        response = nil
    }
}
