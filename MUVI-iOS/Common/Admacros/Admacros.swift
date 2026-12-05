//
//  Admacros.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 13/07/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK

final class AdMacros {
    
    static let shared = AdMacros()
    
    private init() { }
    
    func getAdMacrosParams() -> AdmacroInput {
        return AdmacroInput(
            playerWidth: getScreenResolution().width,
            playerHeight: getScreenResolution().height,
            deviceUniqueId: getDeviceID(),
            appBundle: getAppBundle(),
            appStoreURL: Utility.shared.appstoreUrl,
            appName: getAppName(),
            appDomain: Utility.shared.appDomainName,
            deviceMake: getDeviceMake(),
            deviceModel: getDeviceModel(),
            deviceOS: getDeviceOS(),
            userAgent: getUserAgent(),
            ipAddress: UserDefaults.standard.string(forKey: "ip") ?? ""
        )
    }
    
    func getScreenResolution() -> (width: CFloat, height: CFloat) {
        let screen = UIScreen.main

        return (
            width: CFloat(screen.bounds.width * screen.scale),
            height: CFloat(screen.bounds.height * screen.scale)
        )
    }
    
    func getUserAgent() -> String {
        let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "App"
        let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let systemVersion = UIDevice.current.systemVersion
        let deviceModel = UIDevice.current.model
        return "\(appName)/\(appVersion) (\(deviceModel); iOS \(systemVersion))"
    }

    func getDeviceMake() -> String {
        return "Apple"
    }
    
    func getDeviceModel() -> String {
        return UIDevice.current.model
    }
    
    func getAppBundle() -> String {
        return Bundle.main.bundleIdentifier ?? ""
    }
    
    func getAppName() -> String {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? ""
    }
    
    func getDeviceOS() -> String {
        return "\(UIDevice.current.systemVersion)"
    }
    
    func getDeviceID() -> String {
        return UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    }
}
