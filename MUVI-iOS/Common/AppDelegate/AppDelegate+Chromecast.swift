//
//  AppDelegate+Chromecast.swift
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

//MARK: - Chromecast
extension AppDelegate: GCKLoggerDelegate {
    func setUpChromecast(receiverID: String) {
        // Set your receiver application ID
        let criteria = GCKDiscoveryCriteria(applicationID: receiverID)
        let options = GCKCastOptions(discoveryCriteria: criteria)
        options.physicalVolumeButtonsWillControlDeviceVolume = true
        options.suspendSessionsWhenBackgrounded = false
        
        // Following code enables Cast Connect
        let launchOptions = GCKLaunchOptions()
        launchOptions.androidReceiverCompatible = true
        options.launchOptions = launchOptions
        
        GCKCastContext.setSharedInstanceWith(options)
        // Enable default expanded controller.
        GCKCastContext.sharedInstance().useDefaultExpandedMediaControls = true
        // Enable logger
        GCKLogger.sharedInstance().delegate = self
        
        // Set logger filter
        let filter = GCKLoggerFilter()
        filter.minimumLevel = .error
        GCKLogger.sharedInstance().filter = filter
        
        self.notificationCenter.delegate = self
    }
    
    func logMessage(_ message: String, at level: GCKLoggerLevel, fromFunction function: String, location: String) {
        if message.debugDescription.contains("Received unexpected error: ERROR") ||
            message.debugDescription.contains("INVALID_MEDIA_SESSION_ID") {
        }
    }
    
    // Timer for background timing check
    @objc func chromecastTime() {
        if app.backgroundTimeRemaining < 20 {
            self.playAudioInBackground()
        }
    }
    
    // Play Sound while app go to background
    func playAudioInBackground() {
        
        guard let bundlePath = Bundle.main.path(forResource: "background", ofType: "mp3") else {
            return
        }
        
        let soundFilePath = URL(fileURLWithPath: bundlePath)
        
        do {
            try AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playback, mode: .default, options: AVAudioSession.CategoryOptions.mixWithOthers)
        } catch _ {
        }
        
        self.audioPlayer = try? AVAudioPlayer(contentsOf: soundFilePath)
        
        self.audioEngine.reset()
        self.audioPlayer.play()
        self.audioPlayer.volume = 0.0
        self.app.endBackgroundTask(self.backgroundTask)
        self.backgroundTask = app.beginBackgroundTask() {
            self.app.endBackgroundTask(self.backgroundTask)
            self.backgroundTask = UIBackgroundTaskIdentifier.invalid
        }
    }
}
