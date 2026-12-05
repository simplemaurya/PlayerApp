//
//  VideoAds.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 23/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK

protocol AdsDelegate: AnyObject {
    func adsPlayPause()
    func adsMuteUnmute()
}

class VideoAds {
    static let shared: VideoAds = VideoAds()
    private init(){}
    
    weak var adsDelegate: AdsDelegate?
    let adsPlayPauseBtn = UIButton()
    var adsMuteUnMuteBtn = UIButton()
    var adRollTime = [String : [Int]]()
    
    enum AdsType {
        case preroll
        case midroll
        case postroll
    }
    
    var isPlaying = true {
        didSet {
            if isPlaying {
                self.adsPlayPauseBtn.setImage(UIImage(named: "player_pause")?.withRenderingMode(.alwaysTemplate), for: .normal)
            }
            else {
                self.adsPlayPauseBtn.setImage(UIImage(named: "player_play")?.withRenderingMode(.alwaysTemplate), for: .normal)
            }
        }
    }
    
    var isMute = false {
        didSet {
            if isMute {
                self.adsMuteUnMuteBtn.setImage(UIImage(named: "minis_volume_off")?.withRenderingMode(.alwaysTemplate), for: .normal)
            }
            else {
                self.adsMuteUnMuteBtn.setImage(UIImage(named: "minis_volume_on")?.withRenderingMode(.alwaysTemplate), for: .normal)
            }
        } 
    }
    
    struct AdUserContext {
        var adType: String = ""
        var rollTime: Int = 0
    }
    
    func setAdsControls(_ headerCell: PhoenixDetailsPageHeaderCell) {
        //Set Play/Pause Button for Ads UI
        self.adsPlayPauseBtn.backgroundColor = .clear
        self.adsPlayPauseBtn.setImage(UIImage(named: "player_pause")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.adsPlayPauseBtn.tintColor = .darkGray
        self.adsPlayPauseBtn.addTarget(self, action: #selector(self.adsPlayPauseAction), for: .touchUpInside)
        headerCell.addSubview(self.adsPlayPauseBtn)
        headerCell.insertSubview(self.adsPlayPauseBtn, aboveSubview: headerCell)
        
        self.adsPlayPauseBtn.translatesAutoresizingMaskIntoConstraints = false
        let leadingConstraint = self.adsPlayPauseBtn.leadingAnchor.constraint(equalTo: headerCell.leadingAnchor, constant: 20)
        let bottomConstraint = self.adsPlayPauseBtn.bottomAnchor.constraint(equalTo: headerCell.bottomAnchor, constant: -5)
        let heightConstraint = self.adsPlayPauseBtn.heightAnchor.constraint(equalToConstant: 20)
        let widthConstraint = self.adsPlayPauseBtn.widthAnchor.constraint(equalToConstant: 20)
        headerCell.addConstraints([leadingConstraint, bottomConstraint, heightConstraint, widthConstraint])
        
        //Set Mute/Unmute Button for Ads UI
        self.adsMuteUnMuteBtn.backgroundColor = .clear
        self.adsMuteUnMuteBtn.setImage(UIImage(named: "minis_volume_on")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.adsMuteUnMuteBtn.tintColor = .darkGray
        self.adsMuteUnMuteBtn.tag = 0
        self.adsMuteUnMuteBtn.addTarget(self, action: #selector(self.adsMuteUnmuteAction), for: .touchUpInside)
        headerCell.addSubview(self.adsMuteUnMuteBtn)
        headerCell.insertSubview(self.adsMuteUnMuteBtn, aboveSubview: headerCell)
        
        self.adsMuteUnMuteBtn.translatesAutoresizingMaskIntoConstraints = false
        let leadingConstraint1 = self.adsMuteUnMuteBtn.leadingAnchor.constraint(equalTo: self.adsPlayPauseBtn.trailingAnchor, constant: 20)
        let bottomConstraint1 = self.adsMuteUnMuteBtn.bottomAnchor.constraint(equalTo: headerCell.bottomAnchor, constant: -5)
        let heightConstraint1 = self.adsMuteUnMuteBtn.heightAnchor.constraint(equalToConstant: 20)
        let widthConstraint1 = self.adsMuteUnMuteBtn.widthAnchor.constraint(equalToConstant: 20)
        headerCell.addConstraints([leadingConstraint1, bottomConstraint1, heightConstraint1, widthConstraint1])
        
        self.useAdsControls(false)
    }
    
    func setAdsControlsForView(_ muviPlayerView: UIView) {
        //Set Play/Pause Button for Ads UI
        self.adsPlayPauseBtn.backgroundColor = .clear
        self.adsPlayPauseBtn.setImage(UIImage(named: "player_pause")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.adsPlayPauseBtn.tintColor = .darkGray
        self.adsPlayPauseBtn.addTarget(self, action: #selector(self.adsPlayPauseAction), for: .touchUpInside)

        muviPlayerView.addSubview(self.adsPlayPauseBtn)
        muviPlayerView.insertSubview(self.adsPlayPauseBtn, aboveSubview: muviPlayerView)
        
        self.adsPlayPauseBtn.translatesAutoresizingMaskIntoConstraints = false
        let viewleadingConstraint = self.adsPlayPauseBtn.leadingAnchor.constraint(equalTo: muviPlayerView.leadingAnchor, constant: 20)
        let viewbottomConstraint = self.adsPlayPauseBtn.bottomAnchor.constraint(equalTo: muviPlayerView.bottomAnchor, constant: -5)
        let viewheightConstraint = self.adsPlayPauseBtn.heightAnchor.constraint(equalToConstant: 20)
        let viewwidthConstraint = self.adsPlayPauseBtn.widthAnchor.constraint(equalToConstant: 20)
        muviPlayerView.addConstraints([viewleadingConstraint, viewbottomConstraint, viewheightConstraint, viewwidthConstraint])
        
        //Set Mute/Unmute Button for Ads UI
        self.adsMuteUnMuteBtn.backgroundColor = .clear
        self.adsMuteUnMuteBtn.setImage(UIImage(named: "minis_volume_on")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.adsMuteUnMuteBtn.tintColor = .darkGray
        self.adsMuteUnMuteBtn.tag = 0
        self.adsMuteUnMuteBtn.addTarget(self, action: #selector(self.adsMuteUnmuteAction), for: .touchUpInside)
    
        muviPlayerView.addSubview(self.adsMuteUnMuteBtn)
        muviPlayerView.insertSubview(self.adsMuteUnMuteBtn, aboveSubview: muviPlayerView)
        
        self.adsMuteUnMuteBtn.translatesAutoresizingMaskIntoConstraints = false
        let viewleadingConstraint1 = self.adsMuteUnMuteBtn.leadingAnchor.constraint(equalTo: self.adsPlayPauseBtn.trailingAnchor, constant: 20)
        let viewbottomConstraint1 = self.adsMuteUnMuteBtn.bottomAnchor.constraint(equalTo: muviPlayerView.bottomAnchor, constant: -5)
        let viewheightConstraint1 = self.adsMuteUnMuteBtn.heightAnchor.constraint(equalToConstant: 20)
        let viewwidthConstraint1 = self.adsMuteUnMuteBtn.widthAnchor.constraint(equalToConstant: 20)
        muviPlayerView.addConstraints([viewleadingConstraint1, viewbottomConstraint1, viewheightConstraint1, viewwidthConstraint1])
        
        self.useAdsControls(false)
    }
    
    //Hide/Show Ads Button Controls
    func useAdsControls(_ isHidden: Bool) {
        self.adsPlayPauseBtn.isHidden = !isHidden
        self.adsMuteUnMuteBtn.isHidden = !isHidden
    }
    
    @objc func adsPlayPauseAction(_ sender: UIButton) {
        self.adsDelegate?.adsPlayPause()
    }
    
    @objc func adsMuteUnmuteAction(_ sender: UIButton) {
        self.adsDelegate?.adsMuteUnmute()
    }
    
    func getAds(_ ad: AdDetailsInfo, _ duration: Double, completion: (_ preRoll: MediaAdRoll?, _ midRoll: [Int: [MediaAdRoll]]?, _ postRoll: MediaAdRoll?) -> Void) {
        var preRoll:MediaAdRoll?
        var postRoll:MediaAdRoll?
        var midRoll:[Int: [MediaAdRoll]]?
        var midRollTimeList = [Int]()
        self.adRollTime.removeAll()
        
        //MARK: Roll type: 1->pre, 2->mid, 4->post
        if ad.preRoll != nil && ad.preRoll?.roll == 1 && ad.preRoll?.adTag?.isEmpty == false && !hasUnresolvedMacros(ad.preRoll?.adTag ?? "") {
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
                if midRollData?.roll == 2 && midRollData?.adTag?.isEmpty == false && !hasUnresolvedMacros(midRollData?.adTag ?? "") {
                    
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
        
        if ad.postRoll != nil && ad.postRoll?.roll == 4 && ad.postRoll?.adTag?.isEmpty == false && !hasUnresolvedMacros(ad.postRoll?.adTag ?? "") {
            postRoll = MediaAdRoll()
            postRoll = MediaAdRoll(adTag: ad.postRoll?.adTag ?? "",
                                   isSkippable: ad.postRoll?.isSkippable ?? 0,
                                   rolltype: ad.postRoll?.roll ?? 0)
            self.adRollTime.updateValue([Int(duration)], forKey: "Postroll")
        }
        
        completion(preRoll, midRoll, postRoll)
    }
       
    func hasUnresolvedMacros(_ adTag: String) -> Bool {
        let regex = #"\{\{[^}]+\}\}"#
        return adTag.range(of: regex, options: .regularExpression) != nil
    }
}
