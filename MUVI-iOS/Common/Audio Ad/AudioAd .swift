//
//  AudioAd.swift
//  Sapphire
//
//  Created by Anshuman Das on 08/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK

public enum AudioAdType: String {
    case preroll = "Preroll"
    case midroll = "Midroll"
    case postroll = "Postroll"
}

public struct AudioAdInfo {
    var preRoll: MediaAdRoll?
    var midRoll: [Int: [MediaAdRoll]]?
    var postRoll: MediaAdRoll?
    
    init(preRoll: MediaAdRoll?, midRoll: [Int: [MediaAdRoll]]?, postRoll: MediaAdRoll?) {
        self.preRoll = preRoll
        self.midRoll = midRoll
        self.postRoll = postRoll
    }
}

public struct CurrentTrackInfo {
    var songName: String?
    var singerName: String?
    var duration: String?
}

class AudioAd {
    static let shared: AudioAd = AudioAd()
    init() {}
    
    enum AudioAdState: String {
        case play = "Play"
        case pause = "Pause"
        case none = "None"
    }
    
    var preRoll: MediaAdRoll?
    var midRoll: [Int: [MediaAdRoll]]?
    var postRoll: MediaAdRoll?
    var adRollTime = [String : [Int]]()
    var audioAdInfo: [String: Any]?
    var isAudioAdPlaying = false
    var currentTrackInfo: CurrentTrackInfo?
    var currentAudioURL: String?
    var currentAudioResumeTime : Float?
    var isSliderSeeking = false
    var currentAdPlayer: String?
    var playerState: AudioAdState = .none
    var currentAdStartTime: String?
    var currentAdEndTime: String?
    var closePlayer = false
    
    public func isAudioAdExist(_ adDetails: AdDetailsInfo?, _ duration: Double, completion: (MediaAdRoll?, [Int: [MediaAdRoll]]?, MediaAdRoll?) -> Void) {
        if adDetails != nil && adDetails?.adServerCode == "VastTag" && (adDetails?.preRoll != nil || adDetails?.midRoll != nil || adDetails?.postRoll != nil) {
            self.getAds(adDetails!, duration) { preRoll, midRoll, postRoll in
                completion(preRoll, midRoll, postRoll)
                return
            }
        }
        else {
            completion(nil, nil, nil)
            return
        }
    }
    
    func getAds(_ ad: AdDetailsInfo, _ duration: Double, completion: (_ preRoll: MediaAdRoll?, _ midRoll: [Int: [MediaAdRoll]]?, _ postRoll: MediaAdRoll?) -> Void) {
        var preRoll:MediaAdRoll?
        var postRoll:MediaAdRoll?
        var midRoll:[Int: [MediaAdRoll]]?
        var midRollTimeList = [Int]()
        self.adRollTime.removeAll()
        
        //MARK: Roll type: 1->pre, 2->mid, 4->post
        if ad.preRoll != nil && ad.preRoll?.roll == 1 && ad.preRoll?.adTag?.isEmpty == false {
            preRoll = MediaAdRoll()
            preRoll = MediaAdRoll(adTag: ad.preRoll?.adTag ?? "",
                                  isSkippable: ad.preRoll?.isSkippable ?? 0,
                                  rolltype: ad.preRoll?.roll ?? 0)
            self.adRollTime.updateValue([0], forKey: "Preroll")
        }
        
        if ad.midRoll != nil && ad.midRoll?.count ?? 0 > 0 {
            midRoll = [Int: [MediaAdRoll]]()
            for i in 0...(ad.midRoll?.count ?? 0) - 1 {
                
                let midRollData = ad.midRoll?[i]
                if midRollData?.roll == 2 && midRollData?.adTag?.isEmpty == false {
                    
                    var rollTime:Int = 0
                    
                    //MARK: Duration type: 1->in percent, 2->in seconds
                    if midRollData?.durationType == 1 {
                        rollTime = Int((((midRollData?.rollTime as? NSString)?.doubleValue ?? 0) * duration) / 100)
                    }
                    else {
                        rollTime = (midRollData?.rollTime as? NSString)?.integerValue ?? 0
                    }

                    let midRollAd = MediaAdRoll(adTag: midRollData?.adTag ?? "",
                                                isSkippable: midRollData?.isSkippable ?? 0,
                                                rolltype: midRollData?.roll ?? 0,
                                                rollTime: rollTime,
                                                durationType: midRollData?.durationType ?? 0)
                    
                    midRollTimeList.append(Int(midRollAd.rollTime))
                    
                    if midRoll?[rollTime] != nil {
                        midRoll?[rollTime]?.append(midRollAd)
                    }
                    else {
                        midRoll?[rollTime] = [midRollAd]
                    }
                }
            }
            
            midRollTimeList.sort()
            self.adRollTime.updateValue(midRollTimeList, forKey: "Midroll")
        }
        
        if ad.postRoll != nil && ad.postRoll?.roll == 4 && ad.postRoll?.adTag?.isEmpty == false {
            postRoll = MediaAdRoll()
            postRoll = MediaAdRoll(adTag: ad.postRoll?.adTag ?? "",
                                   isSkippable: ad.postRoll?.isSkippable ?? 0,
                                   rolltype: ad.postRoll?.roll ?? 0)
            self.adRollTime.updateValue([Int(duration)], forKey: "Postroll")
        }
        
        completion(preRoll, midRoll, postRoll)
    }
}
