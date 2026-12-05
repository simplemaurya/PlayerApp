//
//  PhoenixAudioShuffle.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 05/09/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

public enum ShuffleAudio: String {
    case off
    case on
}

extension PhoenixAudioMiniViewController {
    
    func toggleShuffle(_ shufflemode: ShuffleAudio) {
        if self.currentRepeatMode != .all {
            self.repeatOff()
        }
        
        switch shufflemode {
        case .off:
            self.shuffleOn(istoggle: true)
            break
        case .on:
            self.shuffleOff(istoggle: true)
            break
        }
    }
    
    func shuffleOff(istoggle: Bool = false) {
        self.currentShuffleMode = .off
        self.btnSuffel?.setImage(UIImage(named: "IconSuffel"), for: UIControl.State())
        self.btnSuffel?.tintColor = UIColor.textColor()
        self.btnSuffel?.alpha = 1.0
        
        Audio.shared.shuffleLoop.removeAll()
        UserDefaults.standard.setValue(self.currentShuffleMode.rawValue, forKey: "shuffle_state")
        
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
    
    
    func shuffleOn(istoggle: Bool = false) {
        self.currentShuffleMode = .on
        self.btnSuffel?.setImage(UIImage(named: "IconSuffel"), for: UIControl.State())
        self.btnSuffel?.tintColor = UIColor.buttonColor()
        self.btnSuffel?.alpha = 1.0
        
        UserDefaults.standard.setValue(self.currentShuffleMode.rawValue, forKey: "shuffle_state")
        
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
    
    func shuffleTrack(isPrev: Bool = false, isNext: Bool = false) {
        //Multi-part
        guard self.appd.currentQueue.count > 1 else {
            return
        }
        
        //Shuffle will work automatically when autoplay is enabled else tap on next/prev btn
        if !isNext && !isPrev {
            guard UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true == true && self.appd.isAutoPlayEnable else {
                return
            }
        }
        
        if !Audio.shared.shuffleLoop.contains(self.appd.currentIndex) {
            Audio.shared.shuffleLoop.append(self.appd.currentIndex)
        }
        
        let shuffledTrackIndex = getShuffledIndex(isPrev, isNext)
        if !Audio.shared.shuffleLoop.contains(shuffledTrackIndex) {
            Audio.shared.shuffleLoop.append(shuffledTrackIndex)
        }
        
        //If prev btn tapped refresh the shuffle array
        if isPrev && Audio.shared.shuffleLoop.count > 1 {
            if let index = Audio.shared.shuffleLoop.firstIndex(of: shuffledTrackIndex) {
                Audio.shared.shuffleLoop = Array(Audio.shared.shuffleLoop.prefix(index + 1))
            }
        }
       
        if shuffledTrackIndex <= self.appd.currentQueue.count - 1 {
            let nextTrackUUID = self.appd.currentQueue[shuffledTrackIndex].movieStreamID
            self.appd.itemSelected = true
            Audio.shared.itemSelected = true
          
            if self.appd.isComingFromOffline{
              self.audioCurrentIndex = shuffledTrackIndex
              
              var autoPlayType = "next"
              if isPrev {
                  autoPlayType = "prev"
              }
              else {
                  autoPlayType = "next"
              }
              self.setCarasoulView(autoPlayType: autoPlayType)
              return
            }
            if appd.isContentAuthComplete {
                appd.isContentAuthComplete = false
                self.audioCurrentIndex = shuffledTrackIndex
                
                var autoPlayType = "next"
                if isPrev {
                    autoPlayType = "prev"
                }
                else {
                    autoPlayType = "next"
                }
                
                self.getContentAuthorizationStatus(content:self.appd.currentQueue[self.audioCurrentIndex],contentUUID: nextTrackUUID, autoPlayType: autoPlayType)
            }
            
            if self.carasoulView != nil  {
                self.isButtonClicked = true
            }
            
            if Audio.shared.nextShuffleSet
                .count == self.appd.currentQueue.count {
                self.btnForward?.isSelected = false
                self.btnBackward?.isSelected = true
            }
            else {
                self.btnForward?.isSelected = true
                self.btnBackward?.isSelected = true
            }
        }
    }
    
    func getNextShuffleIndex() -> Int {
        if Audio.shared.nextShuffleSet.isEmpty && !Audio.shared.nextShuffleSet.contains(self.appd.currentIndex) {
            Audio.shared.nextShuffleSet.append(self.appd.currentIndex)
        }
        
        let queueArrayIndex = arrayFromRange(start: 0, end: self.appd.currentQueue.count - 1)
        let excludedShuffleSet = Set(Audio.shared.nextShuffleSet)
        let randomIndex:Int = getRandomValue(from: queueArrayIndex, excluding: excludedShuffleSet) ?? 0
        
        if !Audio.shared.nextShuffleSet.contains(randomIndex) {
            Audio.shared.nextShuffleSet.append(randomIndex)
        }
        
        return randomIndex
    }
    
    func getShuffledArray() -> [Int] {
        let audioIndexArray: [Int] = arrayFromRange(start: 0, end: self.appd.currentQueue.count - 1)
        let shuffledIndexArray:[Int] = audioIndexArray.shuffled()
        return shuffledIndexArray
    }
    
    func getShuffledIndex(_ isPrev: Bool = false, _ isNext: Bool = false) -> Int {
        let shuffleIndex:Int = indexOfValue(in: Audio.shared.nextShuffleSet, value: self.appd.currentIndex) ?? 0
        let shuffleArrayLoop = loopAround(array: Audio.shared.nextShuffleSet, currentIndex: shuffleIndex)
        var shuffledTrackIndex = 0
        
        if isPrev {
            shuffledTrackIndex = shuffleArrayLoop.prev
        }
        else {
            shuffledTrackIndex = shuffleArrayLoop.next
        }
        
        return shuffledTrackIndex
    }
    
}
