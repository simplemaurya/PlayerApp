//
//  PhoenixAudioLiveViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 07/05/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

// MARK: - Configure Audio Main Player UI
extension PhoenixAudioMiniViewController {
    
    // Updates UI for live audio stream
    /// - Hides slider thumb
    /// - Makes slider appear fully filled
    /// - Disables seeking
    /// - Shows LIVE tag
    func configureLiveMainAudioPlayer() {
        
        // Full progress
        self.playerMainSlider.setValue(1.0, animated: false)
        
        // REMOVE thumb completely
        /*let emptyThumb = UIImage()
        self.playerMainSlider.setThumbImage(emptyThumb, for: .normal)
        self.playerMainSlider.setThumbImage(emptyThumb, for: .highlighted)*/
         
        // Show slider thumb
        let thumbImage = makeCircleWith()
        self.playerMainSlider.setThumbImage(thumbImage, for: .normal)
        self.playerMainSlider.setThumbImage(thumbImage, for: .highlighted)
        self.playerMainSlider.thumbTintColor = UIColor.white
        
        // Disable interaction
        self.playerMainSlider.isUserInteractionEnabled = false
        
        // Make track look full
        self.playerMainSlider.minimumTrackTintColor = UIColor.buttonColor()
        self.playerMainSlider.maximumTrackTintColor = UIColor.buttonColor()
        
        // Show LIVE tag
        self.sliderLiveButton.isHidden = false
        
        // Hide track start/end time
        self.playerStartTime.isHidden = true
        self.playerEndTime.isHidden = true
    }
    
    // Updates UI for on-demand audio playback
    /// - Shows slider thumb
    /// - Enables seeking
    /// - Restores slider appearance
    /// - Hides LIVE tag
    func configureOnDemandMainAudioPlayer() {
        
        // Show slider thumb
        let thumbImage = makeCircleWith()
        self.playerMainSlider.setThumbImage(thumbImage, for: .normal)
        self.playerMainSlider.setThumbImage(thumbImage, for: .highlighted)
        self.playerMainSlider.thumbTintColor = UIColor.white
        
        // Enable seeking
        self.playerMainSlider.isUserInteractionEnabled = true
        
        // Restore slider colors
        self.playerMainSlider.minimumTrackTintColor = UIColor.buttonColor()
        self.playerMainSlider.maximumTrackTintColor = UIColor.gray
        
        // Hide LIVE tag
        self.sliderLiveButton.isHidden = true
        
        // Show track start/end time
        self.playerStartTime.isHidden = false
        self.playerEndTime.isHidden = false
    }
    
    // Checks current audio type and updates player UI
    func updateAudioMainPlayerUI() {
        // Replacing the thumb image during tracking interrupts smooth scrubbing.
        guard !seeking, playerMainSlider?.isTracking != true else { return }
        let audioQueue = self.appd.currentQueue
        
        guard !audioQueue.isEmpty else {
            self.configureOnDemandMainAudioPlayer()
            return
        }
        
        let index = audioQueue.count == 1 ? 0 : self.appd.currentIndex
        
        guard audioQueue.indices.contains(index) else {
            self.configureOnDemandMainAudioPlayer()
            return
        }
        
        let isLiveAudio = audioQueue[index].isLive == 1
        
        isLiveAudio
        ? self.configureLiveMainAudioPlayer()
        : self.configureOnDemandMainAudioPlayer()
    }
}

// MARK: - Configure Audio Mini Player UI
extension PhoenixAudioMiniViewController {
    
    // Updates UI for live audio stream
    /// - Hides slider thumb
    /// - Makes slider appear fully filled
    /// - Disables seeking
    /// - Shows LIVE tag
    func configureMiniLiveAudioPlayer() {
        self.playerSlider.setValue(1.0, animated: false)
        self.playerSlider.minimumTrackTintColor = UIColor.buttonColor()
        self.playerSlider.maximumTrackTintColor = UIColor.buttonColor()
        self.playerSlider.thumbTintColor = .clear
        self.playerSlider.isUserInteractionEnabled = false
        self.liveButton.isHidden = false
    }
    
    // Updates UI for on-demand audio playback
    /// - Shows slider thumb
    /// - Enables seeking
    /// - Restores slider appearance
    /// - Hides LIVE tag
    func configureOnDemandMiniAudioPlayer() {
        let progress = AudioPlayerManager.shared.currentTrack?.currentProgress() ?? 0
        self.playerSlider.setValue(progress, animated: false)
        self.playerSlider.minimumTrackTintColor = UIColor.buttonColor()
        self.playerSlider.maximumTrackTintColor = UIColor.descriptionTextColor()
        self.playerSlider.thumbTintColor = .clear
        self.playerSlider.isUserInteractionEnabled = false
        self.liveButton.isHidden = true
    }
    
    // Checks current audio type and updates player UI
    func updateMiniAudioPlayer() {
        let audioQueue = self.appd.currentQueue
        
        guard !audioQueue.isEmpty else {
            self.liveButton.isHidden = true
            return
        }
        
        let index = audioQueue.count == 1 ? 0 : self.appd.currentIndex
        
        guard audioQueue.indices.contains(index) else {
            self.liveButton.isHidden = true
            return
        }
        
        let isLiveAudio = audioQueue[index].isLive == 1
        
        if isLiveAudio {
            self.configureMiniLiveAudioPlayer()
        } else {
            self.configureOnDemandMiniAudioPlayer()
        }
    }
    
    func updateRepeatShuffleForLive() {
        let isLive = self.appd.currentQueue[self.appd.currentIndex].isLive == 1

        btnRepeat?.isEnabled = !isLive
        btnSuffel?.isEnabled = !isLive

        guard !isLive else {
            btnRepeat?.tintColor = .textColor()
            btnSuffel?.tintColor = .textColor()
            return
        }

        btnSuffel?.tintColor = (currentShuffleMode == .on) ? .buttonColor() : .textColor()
        btnRepeat?.tintColor = (currentRepeatMode == .one || currentRepeatMode == .all) ? .buttonColor() : .textColor()
    }
}
