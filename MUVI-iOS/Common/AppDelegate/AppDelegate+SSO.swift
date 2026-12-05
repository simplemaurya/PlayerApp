//
//  AppDelegate+SSO.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Foundation
import UserNotifications
import Firebase
import FirebaseMessaging
import FBSDKCoreKit
import FBSDKLoginKit
import StoreKit
import CoreData
import Muvi6APISDK
import MediaPlayer
import AVKit
import MuviPlayer
import GoogleInteractiveMediaAds
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseCrashlytics
import FirebaseCore
import GoogleSignIn

//MARK: - SSO
extension AppDelegate {
    func checkGoogleLoginInfo(){
        
        if targetName == "Chilling" || targetName == "ThanthiOne"{
            self.isGoogleLoginEnabled = true
            return
        }
        
        let plistName: String?
        
        switch targetName {
        case "MuviOnyx":
            plistName = "Onyx-Info"
        case "Sapphire":
            plistName = "Sapphire-Info"
        default:
            plistName = nil
        }
        
        guard
            let plist = plistName,
            let path = Bundle.main.path(forResource: plist, ofType: "plist"),
            let dict = NSDictionary(contentsOfFile: path) as? [String: Any],
            let value = dict["Google_SSO"] as? Bool
        else {
            print("Google_SSO not found for target \(targetName)")
            self.isGoogleLoginEnabled = false
            return
        }
        
        self.isGoogleLoginEnabled = value
    }
}
