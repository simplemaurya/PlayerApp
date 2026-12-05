//
//  ContentSupport.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK

class ContentSupport {
    
    static let shared = ContentSupport()
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
  
    //Get The Video Duartion Time
    //MARK: - Function to convert video duration  or Audio Duration to String
    func convertTimeDuration(_ inputDuration: String?)-> String {
        if let duration = inputDuration?.split(separator: ":"), duration.count > 0{
            if duration[0] != "00" {
                return "\(Int(duration[0]) ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.HOUR)) \(Int(duration[1]) ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.MINUTE))"
            }
            else if duration[1] != "00" {
                return "\(Int(duration[1]) ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.MINUTE))"
            }
            else {
                if duration.count > 2 {
                    if duration[2] != "00" {
                        return "\(Int(duration[2]) ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.SECOND))"
                    }
                }
                
                return ""
            }
        }
        else {
            return " "
        }
    }
    
    //MARK: - Get Audio cast Name
    func getCastName(castDetails: [CastDetails])-> String {
        var castNameString = ""
        _ = castDetails.map({
            if castNameString == ""{
                castNameString = castNameString + ($0.castName ?? "")
            }else{
                castNameString = castNameString + ", " + ($0.castName ?? "")
            }
            
        })
        return castNameString
    }
    
    //MARK: Get Director Info
    func getDirectorName(castDetails:[CastDetails]) -> String{
        let castNameArray = castDetails.filter{
                return $0.castTypeDetails?.castTypeName == "Director"
        }
        
        var castNameString = ""
        _ = castNameArray.map({
            if castNameString == ""{
                castNameString = castNameString + ($0.castName ?? "")
            }else{
                castNameString = castNameString + ", " + ($0.castName ?? "")
            }
            
        })
        return castNameString
    }
    
    //MARK: Get Singer Info
    func getSingerName(castDetails:[CastDetails]) -> String{
        let castNameArray = castDetails.filter{
                return $0.castTypeDetails?.castTypeName == "Singer"
        }
        
        var castNameString = ""
        _ = castNameArray.map({
            if castNameString == ""{
                castNameString = castNameString + ($0.castName ?? "")
            }else{
                castNameString = castNameString + ", " + ($0.castName ?? "")
            }
            
        })
        return castNameString
    }

  //MARK: - Get Content Level
  func getLevelConfig(){
      ApiGateway.shared.getLevelConfig() { output, response, error in
          DispatchQueue.main.async {
              if var output = output {
                  CacheData.saveCacheData(with: CacheOperation.cacheAPIName.levelConfig.value, cacheJson: response ?? [:])
                if let isFavEnable = output.data?.contentSettings?.contentFavouriteSettings?.isEnabled {
                  self.appd.favouriteContentEnabled = isFavEnable
                }
                if let isPlayList = output.data?.contentSettings?.playlistSettings?.isEnabled {
                  self.appd.isPlaylistEnable = isPlayList
                }
              } else if let _ = error { }
          }
      }
  }

  //MARK: - Close the Audio Player
  func closeAudioPlayer(){
    let def = UserDefaults.standard
    def.removeObject(forKey: "showMini")
    def.synchronize()
    self.appd.isRepeatAll = false
    self.appd.isRepeatone = false
    self.appd.isSuffle = false
    self.appd.currentQueue.removeAll()
    self.appd.videoUrl.removeAll()
    self.appd.currentList.removeAll()
    self.appd.currentListTitles.removeAll()
    self.appd.myPlayListName.removeAll()
    self.appd.listsModelArray.removeAll()
    self.appd.timerObj?.invalidate()
    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniClose"), object: self, userInfo: ["data" : true])
    AudioPlayerManager.shared.stop()
    AudioPlayerManager.shared.stop(clearQueue: true)
    self.appd.playRestartedAfterClearQueue = true
    self.appd.isAudioPlaying = false
    self.appd.currentAudioPlayingId = ""
    self.appd.currentIndex = 0
     
    //MARK: Audio Ad
    self.appd.isAudioPostRollPlaying = false
    AudioAd.shared.currentTrackInfo = nil
    AudioAd.shared.isSliderSeeking = false
    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: ["close_player": true])
    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
      
    let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
    viewcontroller.view.removeFromSuperview()
  }

  //MARK: - Close Video Player
  func closeVideoPlayer(){
    PhoenixPlayerViewController.shared.destroyAdsPlayer()
    MuviPIPVideoPlayer.shared.destroy()

    if let pictureInPictureController = self.appd.pictureInPictureController {
      // Stopping PiP is asynchronous. Stop the underlying player first so
      // protected content cannot continue playing while PiP is closing.
      let player = pictureInPictureController.playerLayer.player
      player?.pause()
      player?.cancelPendingPrerolls()

      if pictureInPictureController.isPictureInPictureActive {
        self.appd.stopPIP = true
        pictureInPictureController.stopPictureInPicture()
      }

      player?.replaceCurrentItem(with: nil)
    }
  }

    func removeDefaultValue(){
        UserDefaults.standard.removeObject(forKey: UDKey.MOBILE_NO)
        UserDefaults.standard.removeObject(forKey: "Keylogin")
        UserDefaults.standard.removeObject(forKey: "id")
        UserDefaults.standard.removeObject(forKey: "registeredemail")
        UserDefaults.standard.removeObject(forKey: "subscribed")
        UserDefaults.standard.removeObject(forKey: "loginDate")
        UserDefaults.standard.removeObject(forKey: "jwtToken")
        UserDefaults.standard.removeObject(forKey: "refreshToken")
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        UserDefaults.standard.removeObject(forKey: "currentActivePlan")
        UserDefaults.standard.removeObject(forKey: "currentNextBillingDate")
        UserDefaults.standard.removeObject(forKey: "accessTokenTimeStamp")
        UserDefaults.standard.removeObject(forKey: "currentIsFreePlan")
        UserDefaults.standard.removeObject(forKey: "currentPlanStatus")
        
        self.appd.subscriptionPlans.removeAll()
        self.appd.subscribedPPVPlans.removeAll()
        self.appd.unsubscribedPPVPlans.removeAll()
        
        UserDefaults.standard.synchronize()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
    }
    
    
    func formattedDateString(from dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSSSSS"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = inputFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "d MMM yyyy"
            outputFormatter.locale = Locale.current
            
            let formattedDate = outputFormatter.string(from: date)
            let day = Calendar.current.component(.day, from: date)
            let ordinalSuffix = daySuffix(from: day)
            
            // Append ordinal suffix to day
            let dayString = "\(day)\(ordinalSuffix)"
            let dayRange = formattedDate.range(of: "\(day)")
            
            if let dayRange = dayRange {
                var updatedFormattedDate = formattedDate.replacingCharacters(in: dayRange, with: dayString)
                
                // Insert the comma and space after the month
                if let monthEndRange = updatedFormattedDate.range(of: " ", options: .backwards) {
                    let endOfMonthIndex = updatedFormattedDate.index(before: monthEndRange.upperBound)
                    let finalFormattedDate = updatedFormattedDate[..<endOfMonthIndex] + ", " + updatedFormattedDate[monthEndRange.upperBound...]
                    return String(finalFormattedDate)
                }
                return updatedFormattedDate
            }
            
            return formattedDate
        }
        
        return dateString
    }
    
    func daySuffix(from day: Int) -> String {
        switch day {
        case 11, 12, 13:
            return "th"
        default:
            switch day % 10 {
            case 1:
                return "st"
            case 2:
                return "nd"
            case 3:
                return "rd"
            default:
                return "th"
            }
        }
    }
    
    func checkAppVersion(completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.async {
            guard let latestVersion = UserDefaults.standard.string(forKey: UDKey.IOS_APP_VERSION),
                  let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String else {
                completion(false)
                return
            }
            
            let latestNormalized = self.normalizeVersion(latestVersion)
            let currentNormalized = self.normalizeVersion(currentVersion)
            
            print("Latest Version: \(latestVersion) (\(latestNormalized)), Current Version: \(currentVersion) (\(currentNormalized))")
            if latestNormalized > currentNormalized {
                print("Force Update Required!")
                completion(true)
            } else {
                print("App is up-to-date")
                completion(false)
            }
        }
    }
    
    private func normalizeVersion(_ version: String) -> Int {
        var components = version.split(separator: ".").map { String($0) }
        while components.count < 3 {
            components.append("0")
        }
        let trimmed = components.prefix(3)
        return Int(trimmed.joined()) ?? 0
    }
}
