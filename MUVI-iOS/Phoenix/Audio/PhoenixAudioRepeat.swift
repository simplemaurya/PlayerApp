//
//  PhoenixAudioRepeat.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 05/09/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

//MARK: Repeat Audio (Repeat Off -> Repeat All -> Repeat One -> Repeat Off)

import Foundation

enum RepeatAudio: String {
    case off
    case all
    case one
}

extension PhoenixAudioMiniViewController {
    
    func toggleRepeat(_ repeatmode: RepeatAudio) {
        switch repeatmode {
        case .off:
            self.repeatAll(istoggle: true)
            if self.appd.currentQueue.count == 1 {
                self.shuffleOff(istoggle: true)
            }
            break
        case .all:
            self.repeatOne(istoggle: true)
            self.shuffleOff(istoggle: true)
            break
        case .one:
            self.repeatOff(istoggle: true)
            self.shuffleOff(istoggle: true)
            break
        }
    }
    
    func repeatOff(istoggle: Bool = false) {
        self.currentRepeatMode = .off
        self.btnRepeat?.isHidden = false
        self.btnRepeat?.isEnabled = true
        self.btnRepeat?.setImage(UIImage(named: "repeat"), for: UIControl.State())
        self.btnRepeat?.tintColor = UIColor.textColor()
        self.btnRepeat?.alpha = 1.0
        
        UserDefaults.standard.setValue(self.currentRepeatMode.rawValue, forKey: "repeat_state")
        
        if istoggle {
            if self.appd.currentQueue.count > 1 {
                //Update carasoul image
                self.carasoulView.updateCarasoulImageView(paths: self.posterArray)
                
                //Update prev and next btn
                if self.appd.currentIndex == 0 {
                    self.btnForward?.isEnabled = true
                    self.btnForward?.alpha = 1.0
                    self.btnBackward?.isEnabled = false
                    self.btnBackward?.alpha = 0.6
                }
                else if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
                    self.btnForward?.isEnabled = false
                    self.btnForward?.alpha = 0.6
                    self.btnBackward?.isEnabled = true
                    self.btnBackward?.alpha = 1.0
                }
                else {
                    self.btnForward?.isEnabled = true
                    self.btnForward?.alpha = 1.0
                    self.btnBackward?.isEnabled = true
                    self.btnBackward?.alpha = 1.0
                }
            }
            else {
                self.btnForward?.isEnabled = false
                self.btnForward?.alpha = 0.6
                self.btnBackward?.isEnabled = false
                self.btnBackward?.alpha = 0.6
            }
        }
    }
    
    func repeatAll(istoggle: Bool = false) {
        self.currentRepeatMode = .all
        self.btnRepeat?.isHidden = false
        self.btnRepeat?.isEnabled = true
        self.btnRepeat?.setImage(UIImage(named: "repeat"), for: UIControl.State())
        self.btnRepeat?.tintColor = UIColor.buttonColor()
        self.btnRepeat?.alpha = 1.0
        
        UserDefaults.standard.setValue(self.currentRepeatMode.rawValue, forKey: "repeat_state")
        
        if istoggle {
            if self.appd.currentQueue.count > 1 {
                //Update carasoul image
                self.carasoulView.updateCarasoulImageView(paths: self.posterArray)
                
                //Update prev and next btn
                self.btnForward?.isEnabled = true
                self.btnForward?.alpha = 1.0
                self.btnBackward?.isEnabled = true
                self.btnBackward?.alpha = 1.0
            }
            else {
                self.btnForward?.isEnabled = false
                self.btnForward?.alpha = 0.6
                self.btnBackward?.isEnabled = false
                self.btnBackward?.alpha = 0.6
            }
        }
    }
    
    func repeatOne(istoggle: Bool = false) {
        self.currentRepeatMode = .one
        self.btnRepeat?.isHidden = false
        self.btnRepeat?.isEnabled = true
        self.btnRepeat?.setImage(UIImage(named: "repeatone"), for: UIControl.State())
        self.btnRepeat?.tintColor = UIColor.buttonColor()
        self.btnRepeat?.alpha = 1.0
        
        UserDefaults.standard.setValue(self.currentRepeatMode.rawValue, forKey: "repeat_state")
        
        if istoggle {
            if self.appd.currentQueue.count > 1 {
                //Update carasoul image
                self.carasoulView.updateCarasoulImageView(paths: self.posterArray)
                
                //Update prev and next btn
                if self.appd.currentIndex == 0 {
                    self.btnForward?.isEnabled = true
                    self.btnForward?.alpha = 1.0
                    self.btnBackward?.isEnabled = false
                    self.btnBackward?.alpha = 0.6
                }
                else if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
                    self.btnForward?.isEnabled = false
                    self.btnForward?.alpha = 0.6
                    self.btnBackward?.isEnabled = true
                    self.btnBackward?.alpha = 1.0
                }
                else {
                    self.btnForward?.isEnabled = true
                    self.btnForward?.alpha = 1.0
                    self.btnBackward?.isEnabled = true
                    self.btnBackward?.alpha = 1.0
                }
            }
            else {
                self.btnForward?.isEnabled = false
                self.btnForward?.alpha = 0.6
                self.btnBackward?.isEnabled = false
                self.btnBackward?.alpha = 0.6
            }
        }
    }
    
    func repeatOffTrack(){
        guard UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appd.isAutoPlayEnable else {
            return
        }
        
        if self.appd.currentQueue.count > 1 && self.appd.currentIndex < self.appd.currentQueue.count - 1 {
            self.appd.itemSelected = true
            Audio.shared.itemSelected = true
            guard let savedTimer = UserDefaults.standard.value(forKey: "TimerValue") as? [String:Any] else {
                nextTrack()
                return
            }
            
            if savedTimer["name"] as? String ?? "" == "End Of Track"{
                self.closePlayerInstance()
                return
            }
            
            nextTrack()
        }
    }
    
    func repeatOneTrack(isnexttrack: Bool = false) {
        //When next track btn is tapped, repeat current audio
        if isnexttrack {
            AudioPlayerManager.shared.seek(toTime: .zero)
            AudioPlayerManager.shared.play()
            AudioAd.shared.playerState = .play
            return
        }
        
        //Repeat-One will work automatically when autoplay is enabled
        guard UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appd.isAutoPlayEnable else {
            Audio.shared.repeatone = true
            return
        }
        
        Audio.shared.repeatone = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.appd.isAudioPlaying = true
            self.appd.isPlaying = true
            self.isPlay = true
            self.playPauseBtn?.setImage(UIImage(named: "IconPause"), for: .normal)
            self.playPauseBtn?.accessibilityIdentifier = "IconPause"
            self.playPauseBtn?.tintColor = UIColor.textColor()
            self.appd.timerObj?.invalidate()
            self.appd.timerObj = Timer.scheduledTimer(timeInterval: 30.0, target: self, selector: #selector(self.timerFunctions(sender:)), userInfo: nil, repeats: true)
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"audioMiniPlayStatus"), object: self, userInfo: ["data" : true])
            AudioAd.shared.playerState = .play
            AudioPlayerManager.shared.play()
           
            if self.appd.ambienceSoundIsPlaying{
                self.appd.ambiencePlayer1.play()
            }
            
            self.appd.isChillingAudioPlayingBefore = true
        }
    }
    
    func repeatAllTrack(isNext: Bool = false) {
        //Single-part: Repeat-All will work automatically when autoplay is enabled
        guard UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appd.isAutoPlayEnable else {
            Audio.shared.repeatone = true
            return
        }
        
        Audio.shared.repeatone = false
        
        if self.appd.currentQueue.count == 1 {
            self.repeatOneTrack()
            return
        }
        
        if !isNext {
            //Repeat-All will work automatically when autoplay is enabled
            guard UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appd.isAutoPlayEnable else {
                return
            }
        }
        
        //Multi-part: Play first track as next track
        if self.appd.currentIndex == self.appd.currentQueue.count - 1 {
            self.appd.currentIndex = 0
            self.appd.itemSelected = true
            Audio.shared.itemSelected = true
          
            if self.carasoulView != nil  {
                self.carasoulView.autoScrollToNextImageView()
                self.carasoulView.scrollTotheIndexNo = self.appd.currentIndex
            }
            
            self.updateTracks()
        }
        //Multi-part: Play next track
        else if self.appd.currentQueue.count > 1 && self.appd.currentIndex < self.appd.currentQueue.count - 1 {
            self.appd.itemSelected = true
            Audio.shared.itemSelected = true
            guard let savedTimer = UserDefaults.standard.value(forKey: "TimerValue") as? [String:Any] else {
                nextTrack()
                return
            }
            
            if savedTimer["name"] as? String ?? "" == "End Of Track"{
                self.closePlayerInstance()
                return
            }
            
            nextTrack()
        }
    }
    
    func loopAudio() -> Bool {
        self.currentRepeatMode = RepeatAudio(rawValue: UserDefaults.standard.string(forKey: "repeat_state") ?? "off") ?? .off
      
        //Single-part
        if self.appd.currentQueue.count == 1 && (self.currentRepeatMode == .one || self.currentRepeatMode == .all) {
            if Audio.shared.repeatone == true {
                return false
            }
            return true
        }
        //Multi-part
        else if self.appd.currentQueue.count > 1 && self.currentRepeatMode == .one {
            if Audio.shared.repeatone == true {
                return false
            }
            return true
        }
        
        return false
    }
}
