//
//  AdmobBannerIds.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

struct AdMobTestIDs {
    static let appID                = "ca-app-pub-3940256099942544~1458002511"  /// Google Test App ID
    static let appOpen              = "ca-app-pub-3940256099942544/5575463023"  /// App Open
    static let interstitial         = "ca-app-pub-3940256099942544/4411468910"  /// Interstitial
    static let rewarded             = "ca-app-pub-3940256099942544/1712485313"  /// Rewarded
    static let rewardedInterstitial = "ca-app-pub-3940256099942544/6978759866"  /// Rewarded Interstitial
    
    enum Banner {
        static let fixed            = "ca-app-pub-3940256099942544/2934735716"  /// Fixed Size Banner
        static let anchoredAdaptive = "ca-app-pub-3940256099942544/2435281174"  /// Anchored Adaptive Banner
        static let inlineAdaptive   = "ca-app-pub-3940256099942544/2435281174"  /// Inline Adaptive Banner
    }
    
    enum Native {
        static let standard         = "ca-app-pub-3940256099942544/3986624511"  /// Native
        static let video            = "ca-app-pub-3940256099942544/2521693316"  /// Native Video
    }
}
