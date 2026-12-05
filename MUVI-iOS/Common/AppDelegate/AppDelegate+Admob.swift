//
//  AppDelegate+Admob.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Foundation
import StoreKit
import CoreData
import Muvi6APISDK
import GoogleMobileAds

//MARK: - Admob
extension AppDelegate {
    
    func initializeAdMob() {
        #if DEBUG
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = ["YOUR_TEST_DEVICE_ID"]
        #else
        /// Release build - real ads
        /// No test device configuration
        #endif

        MobileAds.shared.start { initializationStatus in
            #if DEBUG
            for (adapterName, status) in initializationStatus.adapterStatusesByClassName {
                print(
                    "AdMob Adapter: \(adapterName), " +
                    "Status: \(status.description), " +
                    "Latency: \(status.latency)"
                )
            }
            #endif

            print("AdMob initialization completed")
        }
    }
}
