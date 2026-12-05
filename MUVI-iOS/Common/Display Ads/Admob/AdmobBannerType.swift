////
////  AdmobBannerType.swift
////  MUVI-iOS
////
////  Created by Anshuman Das on 31/08/26.
////  Copyright © 2026 Muvi. All rights reserved.
////
//
//import Foundation
//
///// Mirrors the backend's ad_type values across all supported ad formats.
//enum AdType: Int {
//    case fixed = 1
//    case inlineAdaptive = 2
//    case anchoredAdaptive = 3
//    case appOpen = 4
//    case interstitial = 5
//    case rewarded = 6
//    case rewardedInterstitial = 7
//    case standard = 8   // native
//    case video = 9      // native video
//
//    /// Banner-family types are the only ones that can render inside a
//    /// UITableView section footer. Everything else is either a full-screen
//    /// presentation (appOpen/interstitial/rewarded/rewardedInterstitial)
//    /// or needs its own table view cell (standard/video native), and is
//    /// handled outside PhoenixHomeViewController+BannerAd.swift.
//    var isBannerFamily: Bool {
//        switch self {
//        case .fixed, .inlineAdaptive, .anchoredAdaptive:
//            return true
//        case .appOpen, .interstitial, .rewarded, .rewardedInterstitial, .standard, .video:
//            return false
//        }
//    }
//}
//
///// Convenience alias so existing banner-dispatch code reads clearly.
///// Only ever constructed from a value where `isBannerFamily == true`.
//enum BannerAdType {
//    case fixed
//    case inlineAdaptive
//    case anchoredAdaptive
//
//    init?(_ type: AdType) {
//        switch type {
//        case .fixed: self = .fixed
//        case .inlineAdaptive: self = .inlineAdaptive
//        case .anchoredAdaptive: self = .anchoredAdaptive
//        default: return nil
//        }
//    }
//}

//
//  AdmobBannerType.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

/// Mirrors the backend's ad_type values across all supported ad formats.
enum AdType: Int {
    case fixed                = 1
    case inlineAdaptive       = 2
    case anchoredAdaptive     = 3
    case appOpen              = 4
    case interstitial         = 5
    case rewarded             = 6
    case rewardedInterstitial = 7
    case standard             = 8   /// native
    case video                = 9   /// native video
}
