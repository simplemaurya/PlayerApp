//
//  AppDelegate+AppLink.swift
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

//MARK: - App Linking
extension AppDelegate {
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        ApplicationDelegate.shared.application(
            app,
            open: url,
            sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
            annotation: options[UIApplication.OpenURLOptionsKey.annotation]
        )
        
        return GIDSignIn.sharedInstance.handle(url)
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb, let incomingURL = userActivity.webpageURL else {
            return false
        }
        
        guard let host = incomingURL.host, host == Utility.shared.applink  || host == (UserDefaults.standard.string(forKey: UDKey.DOMAIN) ?? "") else {
            return true
        }
        
        self.showForceUpdateAlert = false
        
        if let components = URLComponents(url: incomingURL, resolvingAgainstBaseURL: false) {
           if let queryItem = components.queryItems, queryItem.contains(where:{$0.name == UDKey.REFER}) {
                let value = queryItem.first(where:{$0.name == UDKey.REFER})?.value
                UserDefaults.standard.setValue(value, forKey: UDKey.REFERRED_CODE)
                Deeplink.shared.fromReferralLink = true
                let appLaunch = UserDefaults.standard.value(forKey: "appLaunch") as? Bool
                if appLaunch != true {
                    UserDefaults.standard.setValue(true, forKey: "referralLink")
                    return true
                }
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"referred_code"), object: value, userInfo: nil)
            }
            else{
                self.fetchLongURL(shortURL: incomingURL) { status, longurl in
                    if status {
                        if let long_url = longurl {
                            if let host = long_url.host, let query = long_url.query {
                                if host == Utility.shared.applink {
                                    Deeplink.shared.fromDeeplink = false
                                    Deeplink.shared.query = query
                                    self.showForceUpdateAlert = false
                                    let appLaunch = UserDefaults.standard.value(forKey: "appLaunch") as? Bool
                                    if appLaunch != true {
                                        UserDefaults.standard.setValue(true, forKey: "deeplink")
                                        return true
                                    }
                                    Deeplink.shared.handleDeeplink(query)
                                    return true
                                }
                            }
                        }
                    }
                    
                    return true
                }
            }
        }
        
        return true
    }

    func fetchLongURL(shortURL: URL, completionHandler: @escaping (Bool, URL?) -> (Bool)) {
        let task = URLSession.shared.dataTask(with: shortURL) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse, let data = data, let htmlContent = String(data: data, encoding: .utf8) {
                    let pattern = "window\\.location\\.href = \"(https[^\"]+)\";"
                    if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                        let nsRange = NSRange(htmlContent.startIndex..<htmlContent.endIndex, in: htmlContent)
                        if let match = regex.firstMatch(in: htmlContent, options: [], range: nsRange) {
                            if let urlRange = Range(match.range(at: 1), in: htmlContent) {
                                let extractedURL = String(htmlContent[urlRange])
                                if let longURL = URL(string: extractedURL) {
                                    completionHandler(true, longURL)
                                    return
                                }
                            }
                        }
                    }
                    completionHandler(false, nil)
                    return
                }
            }
        }
        
        task.resume()
    }
}
