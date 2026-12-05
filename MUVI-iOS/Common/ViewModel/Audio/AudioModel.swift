//
//  AudioModel.swift
//  Sapphire
//
//  Created by Anshuman Das on 20/02/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import Alamofire
import UIKit

class AudioViewModel{
    var appD = UIApplication.shared.delegate as! AppDelegate
    var isInternetAvailable: Bool = false
    var showActivityIndicator: ((Bool)-> ())?
    var isAuthorizationStatus: ((String)-> ())?
    var noInternetView : NoInternetConnectionView!
    var audioCurrentIndex = 0
    var getAudioDetails: ((Bool)-> ())?
    
    func getContentAuthorizationStatus(contentUUID: String, autoPlayType: String) {
        isContentAuthorized(contentUUID: contentUUID) { status in
            if status == "true" {
                if autoPlayType == "left" || autoPlayType == "right" {
                    //if self.appD.carasoulViewStatus == true  {
                        self.appD.currentIndex = self.audioCurrentIndex
                        //self.carasoulView.autoScrollToNextImageView()
                        //self.carasoulView.scrollTotheIndexNo = self.appd.currentIndex
                    //}
                    self.updateTracks()
                }

                return
            }

            else if status == "false" {
                

                return
            }

            else if status == "error_data_fetching" {
                

                return
            }
        }
    }
    
    func isContentAuthorized(contentUUID: String, completionHandler: @escaping (String) -> Void) {
        self.showActivityIndicator?(true)
        self.isInternetAvailable = Reachability.isConnectedToNetwork()

        if self.isInternetAvailable {
            var user_id = ""
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            }
            else {
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                }
                else{
                    return
                }
            }
    
            var countryCode = "IN"
            if UserDefaults.standard.value(forKey: "country_code") != nil {
                countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
            }
            
            let contentAuthorizationInput = ContentAuthorizationInput.init(userUuid: user_id, contentUuid: contentUUID, languageCode: "en", countryCode: countryCode)
            let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
            
            MuviAPISDK.controller.getIsContentAuthorizedDataTask(contentAuthorizationInput, token: token){ (result ) in
                DispatchQueue.main.async {
                    switch result {
                        case .success(let output, let response):
                            let isAuthorized = output.data?.isContentAuthorized?.authorized ?? 0
                            if isAuthorized == 1 {
                                completionHandler("true")
                            }
                            else {
                                completionHandler("false")
                            }
                        
                        case.failure(let error):
                            completionHandler("error_data_fetching")
                            break
                    }
                }
            }
        }
        else {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.showActivityIndicator?(false)
        }
    }
    
    func updateTracks(){
        if self.appD.currentIndex <= self.appD.currentQueue.count - 1 {
            if self.appD.isSelectFromQueue || self.appD.playAllPlayList {
                return
            }
            let currentTrack = self.appD.currentQueue[self.appD.currentIndex]
            self.appD.content_uniq_id = currentTrack.uniq_id
            self.appD.stream_uniq_id = currentTrack.movieStreamUniqID
            self.appD.currentAudioPlayingId = currentTrack.movieStreamUniqID ?? ""
            self.appD.isPlaying = false
            AudioPlayerManager.shared.stop()

            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"currentplayingaudio"), object: self, userInfo: ["audioindex" : self.appD.currentIndex, "audiouuid" : currentTrack.movieStreamUniqID])
            
            self.getAudioDetails?(true)
        }
    }
}

extension AudioViewModel {
    
    //MARK: Scroll to left
    func scrollTrack(_ scrollType: String) {
        if scrollType == "left" {
            print("$$$$$$ scroll To Left")
            if self.appD.currentIndex <= self.appD.currentQueue.count - 1 {
                if self.appD.currentIndex == self.appD.currentQueue.count - 1 {
                    audioCurrentIndex = 0
                } else {
                    audioCurrentIndex = self.appD.currentIndex + 1
                }
                
                print("$$$$$$ ", audioCurrentIndex, self.appD.currentQueue[audioCurrentIndex].movieStreamID)
                getContentAuthorizationStatus(contentUUID: self.appD.currentQueue[audioCurrentIndex].movieStreamID, autoPlayType: "right")
            }
        }
        
        else if scrollType == "right" {
            print("$$$$$$ scroll To Right")
            if self.appD.currentIndex >= 1 || self.appD.currentIndex == 0 {
                if self.appD.currentIndex == 0 {
                    audioCurrentIndex = self.appD.currentQueue.count - 1
                } else{
                    audioCurrentIndex = self.appD.currentIndex - 1
                }
                
                print("$$$$$$ ", audioCurrentIndex, self.appD.currentQueue[audioCurrentIndex].movieStreamID)
                getContentAuthorizationStatus(contentUUID: self.appD.currentQueue[audioCurrentIndex].movieStreamID, autoPlayType: "left")
            }
        }
    }
   
}
