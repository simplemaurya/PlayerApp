//
//  PhoenixAudioAdViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 14/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//


import UIKit
import MediaPlayer
import Alamofire
import Muvi6APISDK

//Roll type: 1->preroll, 2->midroll, 4->postroll

//MARK: - AudioAdDelegate
protocol AudioAdDelegate: AnyObject {
    //Fetch audio ad data
    func setAudioAdInfo(preroll: MediaAdRoll?, midroll: [Int: [MediaAdRoll]]?, postroll: MediaAdRoll?)
    func getAudioAdInfo(completion: (MediaAdRoll?, [Int: [MediaAdRoll]]?, MediaAdRoll?) -> Void)
    
    //Get audio ad data for each rolltype
    func getCurrentMidRoll(_ currentTrackTime: Int) -> MediaAdRoll?
    func playMidRoll(_currentTrackTime: Int)
    func playPostRoll()
    
    //Play audio ad using IMA SDK
    func requestAds(_ trackUrl: String?, _ ad: MediaAdRoll?)
    func setAudioAdPlayer()
    func updateAdUIElements()
    func hideAdUIElements()
    func showAdPlayer()
    func hideAdplayer()
    func playAudioAfterAdEnds(adinfo: MediaAdRoll?, currenttracktime: Int?)
}

//MARK: - Fetch audio ad data
extension PhoenixAudioMiniViewController {
    
    public func setAudioAdInfo(preroll: MediaAdRoll?, midroll: [Int: [MediaAdRoll]]?, postroll: MediaAdRoll?) {
        AudioAd.shared.preRoll = nil
        AudioAd.shared.midRoll = nil
        AudioAd.shared.postRoll = nil
        AudioAd.shared.preRoll = preroll
        AudioAd.shared.midRoll = midroll
        AudioAd.shared.postRoll = postroll
        AudioAd.shared.currentAdStartTime = nil
        AudioAd.shared.currentAdEndTime = nil
        AudioAd.shared.closePlayer = false
    }
    
    public func getAudioAdInfo(completion: (MediaAdRoll?, [Int: [MediaAdRoll]]?, MediaAdRoll?) -> Void) {
        return completion(AudioAd.shared.preRoll, AudioAd.shared.midRoll, AudioAd.shared.postRoll)
    }
}
    
//MARK: - Get audio ad data for each rolltype
extension PhoenixAudioMiniViewController {
    
    func getNearestLeftAd(seekstarttime: Int = 0, seekendtime: Int = 0, currenttracktime: Int = 0) {
        let midrollTimeArray = AudioAd.shared.midRoll?.filter({$0.key >= seekstarttime && $0.key <= seekendtime}).keys.sorted()
        if let leftRollTime = midrollTimeArray?.last, leftRollTime > 0 {
            if AudioAd.shared.midRoll?[leftRollTime]?.count ?? 0 > 0 {
                AudioAd.shared.isAudioAdPlaying = true
                self.playMidRoll(leftRollTime)
            }
        }
    }
    
    func getCurrentMidRoll(_ currentTrackTime: Int) -> MediaAdRoll? {
        guard AudioAd.shared.midRoll?[currentTrackTime]?.count ?? 0 > 0 else {
            return nil
        }
        
        let currentMidRoll = AudioAd.shared.midRoll?[currentTrackTime]?.first
        AudioAd.shared.midRoll?[currentTrackTime]?.remove(at: 0)
        
        if AudioAd.shared.midRoll?[currentTrackTime]?.count == 0 {
            AudioAd.shared.midRoll?.removeValue(forKey: currentTrackTime)
        }
        
        return currentMidRoll
    }
    
    func getNextTrackAdData(adinfo: AdDetailsInfo?, audioinfo: AudioDetails?) {
        let audioDuration:Double = audioinfo?.duration?.durationInSeconds() ?? 0
        
        //Fetch audio ad details
        AudioAd.shared.isAudioAdExist(adinfo, audioDuration) { preroll, midroll, postroll in
            self.setAudioAdInfo(preroll: preroll, midroll: midroll, postroll: postroll)
            
            //self.currentAdPlayer = "PhoenixAudioMiniViewController"
            AudioAd.shared.isAudioAdPlaying = false
            AudioAd.shared.currentTrackInfo = nil
            AudioAd.shared.isSliderSeeking = false
            AudioAd.shared.currentAudioURL = audioinfo?.fileUrl
            AudioAd.shared.currentAudioResumeTime = audioinfo?.resumeTime ?? 0.0
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
            self.appd.isAudioPostRollPlaying = false
            
            //If preroll ad is nil, then play audio content, else play preroll ad
            if preroll == nil {
                AudioPlayerManager.shared.play(urlString: audioinfo?.fileUrl ?? "")
                if audioinfo?.resumeTime ?? 0.0 > 0 && UserDefaults.standard.string(forKey: "Keylogin") != nil{
                    let time = CMTimeMake(value: Int64((audioinfo?.resumeTime!)!), timescale: 1)
                    self.appd.resumePlay = true
                    AudioPlayerManager.shared.seek(toTime: time)
                }
            }
            else {
                AudioPlayerManager.shared.play(urlString: audioinfo?.fileUrl ?? "")
                AudioPlayerManager.shared.pause()
                AudioPlayerManager.shared.player?.volume = 0
                NotificationCenter.default.addObserver(self, selector: #selector(self.audioAdEnded(_:)), name: NSNotification.Name(rawValue: "audio_ad_ended"), object: nil)
                AudioAd.shared.isAudioAdPlaying = true
                self.requestAds(nil, preroll)                
                
            }
        }
    }
    
    func playMidRoll(_ currentTrackTime: Int) {
        let currentMidRoll = self.getCurrentMidRoll(currentTrackTime)
        
        if currentMidRoll != nil {
            if AudioPlayerManager.shared.isPlaying() {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniPlayStatus"), object: self, userInfo: ["data" : false])
                AudioPlayerManager.shared.pause()
                self.requestAds("", currentMidRoll)
            }
            else {
                self.requestAds("", currentMidRoll)
            }
        }
    }
    
    func playPostRoll() {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"play_audio_ad"), object: self, userInfo: nil)
    }
}
    
//MARK: - Get audio ad data for each rolltype
extension PhoenixAudioMiniViewController {
    
    func setAudioAdPlayer() {
        if self.adsManager == nil {
            self.adsViewController.view.frame = CGRect(x: 0, y: UIApplication.shared.windows.first!.frame.size.height-1, width: UIApplication.shared.windows.first!.frame.width, height: 1)
            UIApplication.shared.windows.first?.addSubview((self.adsViewController.view)!)
            UIApplication.shared.windows.first?.bringSubviewToFront(self.adsViewController.view)
            self.adsViewController.view.backgroundColor = .clear
            adsPlayerLayer = AVPlayerLayer(player: adsPlayer)
            adsPlayerLayer.frame = self.adsViewController.view.frame
            self.adsViewController.view.layer.addSublayer(adsPlayerLayer)
        }
    }
    
    func updateAdUIElements() {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_uielements"), object: self, userInfo: nil)
    }
    
    func hideAdUIElements(_ rolltype: Int = 0) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_ad_uielements"), object: self, userInfo: ["rolltype": rolltype])
    }
    
    func showAdPlayer() {
        AudioAd.shared.isAudioAdPlaying = true
        self.adsManager?.start()
        
        NotificationCenter.default.post(name: .audioAdDidHidePoll, object: nil, userInfo: ["isAdShowing": true])
        self.pollButton?.isHidden = true
        print("Audio Ads is Poll Showing Audio Ads Playing :::::::: ============")
    }
    
    func hideAdplayer(_ closeplayer: Bool = false) {
        //Hide ad player
        AudioAd.shared.isAudioAdPlaying = false
        self.adsPlayer.replaceCurrentItem(with: nil)
        self.adsPlayerLayer.removeFromSuperlayer()
        self.adsViewController.removeFromParent()
        self.adsManager?.destroy()
        self.adsManager = nil
        self.adsLoader?.contentComplete()
        
        
        NotificationCenter.default.post(name: .audioAdDidHidePoll, object: nil, userInfo: ["isAdShowing": false])
        self.showHidePollButton()
        
        print("Audio Ads is Poll Showing Audio Ads Hide :::::::: ============")
        if !closeplayer {
            //Hide ad UI
            self.hideAdUIElements()
        }
    }
    
    func playAudioAfterAdEnds(adinfo: MediaAdRoll?, currenttracktime: Double?) {
        guard adinfo != nil else {
            return
        }
        
        let notificationData = ["adinfo": adinfo!, "tracktime": currenttracktime ?? 0] as [String : Any]
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audio_ad_ended"), object: self, userInfo: notificationData)
    }
    
    func isAdAVPlayerEnd() -> Bool {
        let audioTrackCurrentTime:Int = Int(AudioPlayerManager.shared.currentTrack?.currentTimeInSeconds() ?? 0)
        let audioTrackTotalDuration:Int = Int(AudioPlayerManager.shared.currentTrack?.durationInSeconds() ?? 0)
        
        //Play postroll
        if AudioAd.shared.postRoll != nil && !AudioAd.shared.isAudioAdPlaying && (audioTrackCurrentTime == audioTrackTotalDuration) && audioTrackCurrentTime > Int(0.0) {
            AudioAd.shared.isAudioAdPlaying = false
            self.playPostRoll()
            return true
        }
        //Postroll is playing
        else if self.appd.isAudioPostRollPlaying  {
            return true
        }
        //Ad is playing but not postroll
        else if AudioAd.shared.isAudioAdPlaying && !self.appd.isAudioPostRollPlaying {
            return true
        }
        else {
            return false
        }
    }
    
    func updateAdPlayerBtnState(_ playertype: String) -> Bool {
        if AudioAd.shared.isAudioAdPlaying {
            switch playertype {
            case "PhoenixAudioMiniViewController":
                self.playPauseBtn?.tintColor = UIColor.textColor()
                
                if AudioAd.shared.playerState == .pause {
                    self.playPauseBtn?.setImage(UIImage(named: "IconPause"), for: .normal)
                    self.playPauseBtn?.accessibilityIdentifier = "IconPause"
                    AudioAd.shared.playerState = .play
                    self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_player"), object: self, userInfo: ["status":"resume"])
                    return true
                }
                else if AudioAd.shared.playerState == .play {
                    self.playPauseBtn?.setImage(UIImage(named: "IconPlay"), for: .normal)
                    self.playPauseBtn?.accessibilityIdentifier = "IconPlay"
                    AudioAd.shared.playerState = .pause
                    self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_player"), object: self, userInfo: ["status":"pause"])
                    return true
                }
                
            case "PhoenixExpandedAudioPlayer":
                if AudioAd.shared.playerState == .pause {
                    self.btnPlayPause?.setImage(UIImage(named: "PauseCircle"), for: .normal)
                    self.btnPlayPause?.accessibilityIdentifier = "PauseCircle"
                    AudioAd.shared.playerState = .play
                    self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_player"), object: self, userInfo: ["status":"resume"])
                    return true
                }
                else if AudioAd.shared.playerState == .play {
                    self.btnPlayPause?.setImage(UIImage(named: "PlayCircle"), for: .normal)
                    self.btnPlayPause?.accessibilityIdentifier = "PlayCircle"
                    AudioAd.shared.playerState = .pause
                    self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_ad_player"), object: self, userInfo: ["status":"pause"])
                    return true
                }
            
            default:
                return false
            }
        }
        
        return false
    }
    
    func audioAdCompleted(_ adinfo: MediaAdRoll) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
        AudioAd.shared.isAudioAdPlaying = false
        self.hideAdplayer()
        self.hideAdUIElements(adinfo.rolltype)
        
        if adLoadedData != nil {
            self.playAudioAfterAdEnds(adinfo: adLoadedData.userContext as? MediaAdRoll, currenttracktime: self.currentAudioTrackTime)
        }
        else if let adData = adManagerData {
            self.playAudioAfterAdEnds(adinfo: adData, currenttracktime: self.currentAudioTrackTime)
        }
    }
}

//MARK: - Audio ad observer
extension PhoenixAudioMiniViewController {
    
    @objc open func updateAdSlider(_ notification : Notification) {
        if let data = notification.userInfo as? [String: TimeInterval]{
            let mediaTime:TimeInterval = data["mediaTime"] ?? 0
            let totalTime:TimeInterval = data["totalTime"] ?? 0
            
            self.adSlider?.value = Float(mediaTime)
            self.adSlider?.maximumValue = Float(totalTime)
            self.mainAdSlider?.value = Float(mediaTime)
            self.mainAdSlider?.maximumValue = Float(totalTime)
            self.playerStartTime?.text = "\(stringFromTimeInterval(mediaTime))"
            self.playerEndTime?.text = "\(stringFromTimeInterval(totalTime))"
            
            AudioAd.shared.currentAdStartTime = "\(stringFromTimeInterval(mediaTime))"
            AudioAd.shared.currentAdEndTime = "\(stringFromTimeInterval(totalTime))"
        }
    }
    
    @objc open func hideAudioAdUIElements(_ notification : Notification) {
        AudioAd.shared.isAudioAdPlaying = false
        
        self.adSlider?.isHidden = true
        //self.playPauseBtn?.setImage(UIImage(named: "IconPause"), for: .normal)
        self.playPauseBtn?.isUserInteractionEnabled = true
   
        self.mainAdSlider?.isHidden = true
        self.playerMainSlider?.isHidden = false
        self.btnBackward?.isEnabled = true
        self.btnForward?.isEnabled = true
        self.menuButttonMainPlayer?.isEnabled = true
        self.audioNameLabel?.isHidden = false
        self.audioSingerNameLabel?.isHidden = false
        self.adImage?.isHidden = true
        self.carasoulView?.isHidden = false
        
        self.btnSuffel?.isEnabled = true
        self.btnRepeat?.isEnabled = true
        self.updateRepeatShuffleBtn(isenabled: true)
        
        //Check Polls
        self.checkAudioPolls(contentUUID: self.appd.currentQueue[safe: self.appd.currentIndex]?.movieStreamUniqID ?? "", CategoryUUIDs: self.appd.currentQueue[safe: self.appd.currentIndex]?.categoryUUIDs ?? [])
        
        //After postroll completes, pause player if autoplay disabled for nested content
        if let data = notification.userInfo as? [String: Int]{
            let rolltype:Int = data["rolltype"] ?? 0
            
            if rolltype == 4 {
                let enduser_autoplayState: Bool = UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? false
                let cms_autoplayState: Bool = self.appd.isAutoPlayEnable
                    
                if !enduser_autoplayState || !cms_autoplayState {
                    if !AudioPlayerManager.shared.isPlaying() {
                        self.btnPlayPause?.setImage(UIImage(named: "PlayCircle"), for: .normal)
                        
                        self.playPauseBtn?.isUserInteractionEnabled = true
                        self.playPauseBtn?.setImage(UIImage(named: "IconPlay"), for: .normal)
                        self.playPauseBtn?.accessibilityIdentifier = "IconPlay"
                        AudioAd.shared.playerState = .pause
                        self.setupAudioImageView()
                        self.audioContentName?.text = AudioAd.shared.currentTrackInfo?.songName
                        self.updateMiniPlayerCredits(AudioAd.shared.currentTrackInfo?.singerName)
                        self.playerEndTime?.text = AudioAd.shared.currentTrackInfo?.duration
                    }
                }
            }
        }
    }
    
    @objc open func updateAudioAdUIElements(_ notification : Notification) {
        AudioAd.shared.isAudioAdPlaying = true
       
        self.adSlider?.value = 0.0
        self.adSlider?.maximumValue = 1.0
        self.adSlider?.isContinuous = true
        self.adSlider?.minimumTrackTintColor = UIColor.buttonColor()
        self.adSlider?.maximumTrackTintColor = UIColor.descriptionTextColor()
        self.adSlider?.thumbTintColor = UIColor.clear
        self.adSlider?.tintColor = UIColor.textColor()
        
        self.playPauseBtn?.isUserInteractionEnabled = true
        ///self.playPauseBtn?.setImage(UIImage(named: "IconPlay"), for: .normal)
        self.audioContentName?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADVERTISEMENT)
        self.updateMiniPlayerCredits("")
        self.playerHeaderImage?.image = UIImage(named: "miniAudioAd")
        self.playerHeaderImage?.backgroundColor = .clear
        self.playerHeaderImage?.contentMode = UIView.ContentMode.scaleAspectFill
        self.playerHeaderImage?.layer.cornerRadius = 10
        self.playerHeaderImage?.layer.masksToBounds = true
        self.adSlider?.isHidden = false
       
        self.mainAdSlider?.value = 0.0
        self.mainAdSlider?.maximumValue = 1.0
        self.mainAdSlider?.isContinuous = true
        self.mainAdSlider?.minimumTrackTintColor = UIColor.buttonColor()
        self.mainAdSlider?.maximumTrackTintColor = UIColor.gray
        self.mainAdSlider?.thumbTintColor = UIColor.clear
        self.mainAdSlider?.tintColor = UIColor.textColor()
        
        self.adImage?.image = UIImage(named: "mainAudioAd")
        self.adImage?.backgroundColor = .clear
        self.adImage?.contentMode = UIView.ContentMode.scaleAspectFill
        self.adImage?.layer.cornerRadius = 10
        self.adImage?.layer.masksToBounds = true
        
        self.audioNameLabel?.isHidden = true
        self.audioSingerNameLabel?.isHidden = true
        self.adImage?.isHidden = false
      
        self.btnBackward?.isEnabled = false
        self.btnForward?.isEnabled = false
        self.menuButttonMainPlayer?.isEnabled = false
        self.mainAdSlider?.isHidden = false
        self.playerMainSlider?.isHidden = true
        self.carasoulView?.isHidden = true
        
        self.btnSuffel?.isEnabled = false
        self.btnRepeat?.isEnabled = false
        self.updateRepeatShuffleBtn(isenabled: false)
        
        self.playerStartTime?.text = "-:-"
        self.playerEndTime?.text = "-:-"
        AudioAd.shared.currentAdStartTime = "-:-"
        AudioAd.shared.currentAdEndTime = "-:-"
        
        self.playPauseBtn?.setImage(UIImage(named: "IconPause"), for: .normal)
        self.playPauseBtn?.accessibilityIdentifier = "IconPause"
        self.btnPlayPause?.setImage(UIImage(named: "PauseCircle"), for: .normal)
        self.btnPlayPause?.accessibilityIdentifier = "PauseCircle"
        
        
        self.showLoader()
    }
    
    @objc open func playAudioAd(_ notification : Notification) {
        if !self.appd.isAudioPostRollPlaying {
            self.appd.isAudioPostRollPlaying = true
            AudioAd.shared.isAudioAdPlaying = true
            AudioAd.shared.currentTrackInfo = CurrentTrackInfo(songName: self.audioContentName?.text, singerName: self.audioContentSingerName?.text, duration: self.playerEndTime?.text)
            self.requestAds("", AudioAd.shared.postRoll)
        }
    }
    
    @objc open func hideAudioAdPlayer(_ notification : Notification) {
        //close_player
        if let data = notification.userInfo as? [String: Bool], let closePlayerStatus:Bool = data["close_player"], closePlayerStatus == true {
            AudioAd.shared.closePlayer = true
            self.hideAdplayer(true)
            return
        }
        
        self.hideAdplayer()
    }
    
    @objc open func audioAdEnded(_ notification : Notification) {
        guard let data = notification.userInfo as? [String: Any] else {
            return
        }
        
        let adinfo:MediaAdRoll? = data["adinfo"] as? MediaAdRoll
        let adRollType = adinfo?.rolltype
        let adRollTime = adinfo?.rollTime
        let currentTrackRollTime:Double? = data["tracktime"] as? Double
        
        switch adRollType {
        case 1:
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"ad_loader"), object: self, userInfo: ["hideloader":true])
            AudioAd.shared.preRoll = nil
            AudioPlayerManager.shared.player?.volume = 1
            AudioPlayerManager.shared.play()//(url: URL(string: AudioAd.shared.currentAudioURL ?? ""))
            if (AudioAd.shared.currentAudioResumeTime ?? 0.0 > 0 && UserDefaults.standard.string(forKey: "Keylogin") != nil){
                let time = CMTimeMake(value: Int64((AudioAd.shared.currentAudioResumeTime)!), timescale: 1)
                self.appd.resumePlay = true
                AudioPlayerManager.shared.seek(toTime: time)
            }
            break
            
        case 2:
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniPlayStatus"), object: self, userInfo: ["data" : true])
            let ad_RollTime: Double = currentTrackRollTime ?? 0///Double(adRollTime ?? 0)
            let cmTime = CMTime(seconds: ad_RollTime, preferredTimescale: 1000)
            AudioPlayerManager.shared.seek(toTime: cmTime)
            AudioPlayerManager.shared.play()
            break
            
        case 4:
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "audio_ad_ended"), object: nil)
            
            if self.appd.isAudioPostRollPlaying {
                AudioAd.shared.postRoll = nil
                self.appd.isAudioPostRollPlaying = false
                AudioAd.shared.isAudioAdPlaying = false
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTime"), object: nil)
                
                self.playPauseBtn?.isUserInteractionEnabled = true
                self.playPauseBtn?.setImage(UIImage(named: "IconPlay"), for: .normal)
                self.playPauseBtn?.accessibilityIdentifier = "IconPlay"
                self.setupAudioImageView()
                self.audioContentName?.text = AudioAd.shared.currentTrackInfo?.songName
                self.updateMiniPlayerCredits(AudioAd.shared.currentTrackInfo?.singerName)
                self.playerEndTime?.text = AudioAd.shared.currentTrackInfo?.duration
                
                self.mainAdSlider?.isHidden = true
                self.playerMainSlider?.isHidden = false
                self.btnBackward?.isEnabled = true
                self.btnForward?.isEnabled = true

                self.menuButttonMainPlayer?.isEnabled = true
                self.audioNameLabel?.isHidden = false
                self.audioSingerNameLabel?.isHidden = false
                self.adImage?.isHidden = true
                self.btnPlayPause?.isEnabled = true
                self.btnPlayPause?.setImage(UIImage(named: "PlayCircle"), for: .normal)
               
                self.btnSuffel?.isEnabled = true
                self.btnRepeat?.isEnabled = true
                self.updateRepeatShuffleBtn(isenabled: true)
                
                AudioAd.shared.playerState = .pause
                
                //If Audio or ad is playing, equalizer should show
                if AudioPlayerManager.shared.isPlaying() || AudioAd.shared.isAudioAdPlaying {
                    self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
                    self.appd.isAudioPlaying = true
                } else {
                    self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
                    self.appd.isAudioPlaying = false
                }
            }
            break
            
        default:
            break
        }
    }
    
    @objc open func updateAdBtnState(_ notification : Notification) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "update_ad_btn_state"), object: nil)
        
        guard let data = notification.userInfo as? [String: String] else {
            return
        }
        
        let playerState:String = data["playerstate"] ?? ""
        print("setupPlayerButtonControl", playerState)
        
        switch playerState {
        case "IconPause":
            self.btnPlayPause?.setImage(UIImage(named: "PauseCircle"), for: .normal)
            AudioAd.shared.playerState = .play
            break
            
        case "IconPlay":
            self.btnPlayPause?.setImage(UIImage(named: "PlayCircle"), for: .normal)
            AudioAd.shared.playerState = .pause
            break
            
        default:
            break
        }
    }
    
    @objc open func updateAdPlayerState(_ notification : Notification) {
        guard let data = notification.userInfo as? [String: String] else {
            return
        }
        
        let playerState:String = data["status"] ?? ""
        
        switch playerState {
        case "resume":
            self.adsManager?.resume()
            self.playPauseBtn?.setImage(UIImage(named: "IconPause"), for: .normal)
            self.playPauseBtn?.accessibilityIdentifier = "IconPause"
            self.btnPlayPause?.setImage(UIImage(named: "PauseCircle"), for: .normal)
            self.btnPlayPause?.accessibilityIdentifier = "PauseCircle"
            AudioAd.shared.playerState = .play
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: true)
            break
            
        case "pause":
            self.adsManager?.pause()
            self.playPauseBtn?.setImage(UIImage(named: "IconPlay"), for: .normal)
            self.playPauseBtn?.accessibilityIdentifier = "IconPlay"
            self.btnPlayPause?.setImage(UIImage(named: "PlayCircle"), for: .normal)
            self.btnPlayPause?.accessibilityIdentifier = "PlayCircle"
            AudioAd.shared.playerState = .pause
            self.phoenixAudioPlayerDelegate?.isAudioPlaying(status: false)
            break
            
        default:
            break
        }
    }
    
    @objc open func updateAdLoader(_ notification : Notification) {
        guard let data = notification.userInfo as? [String: Bool] else {
            return
        }
        
        let isHideLoader:Bool = data["hideloader"] ?? true
        
        switch isHideLoader {
        case true:
            self.hideLoader()
            break
        case false:
            self.showLoader()
            break
        }
    }
    
    func updateRepeatShuffleBtn(isenabled: Bool) {
        self.currentShuffleMode = ShuffleAudio(rawValue: UserDefaults.standard.string(forKey: "shuffle_state") ?? "off") ?? .off
        self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
      
        if isenabled {
            if self.currentShuffleMode == .on {
                self.shuffleOn()
            }
            else if self.currentShuffleMode == .off {
                if self.appd.currentQueue.count > 1 {
                    self.shuffleOff()
                }
            }
            
            if self.currentRepeatMode == .off {
                self.repeatOff()
            }
            else if self.currentRepeatMode == .all {
                self.repeatAll()
            }
            else if self.currentRepeatMode == .one {
                self.repeatOne()
            }
        }
        else {
            self.btnSuffel?.setImage(UIImage(named: "IconSuffel"), for: UIControl.State())
            self.btnSuffel?.tintColor = UIColor.textColor()
            self.btnSuffel?.alpha = 0.6
            self.btnRepeat?.setImage(UIImage(named: "repeat"), for: UIControl.State())
            self.btnRepeat?.tintColor = UIColor.textColor()
            self.btnRepeat?.alpha = 0.6
        }
    }
}

extension Notification.Name {
    static let audioAdDidHidePoll = Notification.Name("audioAdDidHidePoll")
    static let audioPlaybackEnd = Notification.Name("audioPlaybackEnd")
}
