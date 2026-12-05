//
//  PhoenixMultiSubtitleAudioViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 03/06/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation
import MuviPlayer
import AVFoundation
import AVKit

//MARK: - Set player setting options - Subtitle & Audio
extension PhoenixPlayerViewController {
    
    func updatePlayerUI(videourl: URL, player: MuviVideoPlayer) {
        self.setSubtitleAudioTracks(videoURL: videourl, subtitleCount: muviPlayerData?.subtitleData?.count ?? 0) {
            //Set default subtitle
            self.subtitleLanguageCode = ""
            player.setMediaSelectionCriteria(nil, forMediaCharacteristic: .legible)
            
            if let currentItem = player.currentItem {
                // Deselect any selected subtitle
                currentItem.select(nil, in: self.currentSubtitleGroup ?? AVMediaSelectionGroup())
                self.updatePlayerControls(subtitlecount: self.muviPlayerData?.subtitleData?.count ?? 0, isLive: self.muviPlayerData?.isLiveFeed ?? 0)
            }
        }
    }
    
    func reinitailaizeSubtitle(item: MuviPlayerItem) {
        self.subtitleLanguageCode = ""
        self.selectedSubtitleIndex = 0
        self.currentSubtitleGroup = nil

        // Load subtitle group properly
        item.asset.loadValuesAsynchronously(forKeys: ["availableMediaCharacteristicsWithMediaSelectionOptions"]) {
            DispatchQueue.main.async {
                if let group = item.asset.mediaSelectionGroup(forMediaCharacteristic: .legible) {
                    self.currentSubtitleGroup = group
                    item.select(nil, in: group) // Deselect subtitle
                }
            }
        }
    }
    
    func updatePlayerControls(subtitlecount: Int, isLive: Int) {
        if isLive == 1 {
            self.updateLiveFeedUI { resolution in
                //Set subtitle and audio UI
                self.updateSettingsUI(subtitlecount: subtitlecount, isLive: isLive, resolutionCount: resolution)
            }
        }
        else {
            //Set subtitle and audio UI
            self.updateSettingsUI(subtitlecount: subtitlecount, isLive: isLive, resolutionCount: 0)
        }
        
        //Set audio data
        if self.audioTracks.options.count > 0 {
            self.setAudioTracks()
        }
        
        //Set subtitle data
        if (subtitlecount == 0 && self.subtitleTracks.options.count > 0) {
            self.setFeedSubtitle()
        }
    }
    
    func updateSettingsUI(subtitlecount: Int, isLive: Int, resolutionCount: Int) {
        // Trailers expose subtitles and playback speed without enabling other settings.
        if self.isTrailer {
            let hasSubtitles = self.muviPlayerData?.subtitleData?.contains(where: { $0.languageType != "Off" && !($0.subtitleUrl ?? "").isEmpty }) == true
                || self.subtitleTracks.options.count > 0
            self.playerView.settingsPopup?.subtitleView.isHidden = !hasSubtitles
            self.playerView.settingsPopup?.audioView.isHidden = true
            self.playerView.settingsPopup?.resolutionView.isHidden = true
            self.playerView.settingsPopup?.playbackspeedView.isHidden = !self.appD.isExpPlaybackSpeedEnable
            self.playerView.settingsPopup?.setInnerViewHeightConstraint = 120 + (hasSubtitles ? 40 : 0)
            self.showGearIconForTrailer()
            return
        }

        // Update visibility
        let isSubtitleAvailable = subtitlecount > 0 || self.subtitleTracks.options.count > 0
        let isAudioAvailable = self.audioTracks.options.count > 1
        let isResolutionAvailable = self.muviPlayerResolution.count > 0
        let isSpeedEnabled = self.appD.isExpPlaybackSpeedEnable
        
        self.playerView.settingsPopup?.subtitleView.isHidden = !isSubtitleAvailable
        self.playerView.settingsPopup?.audioView.isHidden = !isAudioAvailable
        self.playerView.controls?.gearButton?.isHidden = false
        
        // Determine height
        var height: CGFloat = isSpeedEnabled ? 170 : 130
        
        if isSubtitleAvailable && isAudioAvailable {
            height = isSpeedEnabled ? 250 : 210
        } else if isSubtitleAvailable || isAudioAvailable {
            height = isSpeedEnabled ? 210 : 170
        } else if isResolutionAvailable {
            height = isSpeedEnabled ? 170 : 130
        } else if isSpeedEnabled {
            height = 170
        } else {
            self.playerView.controls?.gearButton?.isHidden = true
        }
        
        self.playerView.settingsPopup?.setInnerViewHeightConstraint = height
        
        // Handle Live content case
        if isLive == 1 {
            playerView.settingsPopup?.playbackspeedView.isHidden = true
            
            if resolutionCount > 0 {
                playerView.controls?.gearButton?.isHidden = false
                playerView.controls?.gearStackViewTailing.constant = 60
            }
            
            let currentHeight = self.playerView.settingsPopup?.setInnerViewHeightConstraint ?? 40
            self.playerView.settingsPopup?.setInnerViewHeightConstraint = currentHeight - 40
        }
        else {
            playerView.controls?.gearStackViewTailing.constant = 6
        }
    }
    
    func updateLiveFeedUI(completion: @escaping (Int) -> Void) {
        self.playerView.settingsPopup?.playbackspeedView.isHidden = true
        self.playerView.settingsPopup?.setInnerViewHeightConstraint = (self.playerView.settingsPopup?.setInnerViewHeightConstraint ?? 40) - 40
        self.playerView.controls?.airplayContainer?.isHidden = true
        
        if self.muviPlayerResolution.count == 0 {
            self.playerView.settingsPopup?.setInnerViewHeightConstraint = (self.playerView.settingsPopup?.setInnerViewHeightConstraint ?? 40) - 40
        }
        
        completion(self.muviPlayerResolution.count)
    }
    
    func setAudioTracks() {
        if let audioGroup = self.playerView.player.currentItem?.asset.mediaSelectionGroup(forMediaCharacteristic: .audible) {
            if self.audioTracks.options.count > 0 {
                self.selectedAudioIndex = 0
            }
            else {
                return
            }
            
            if self.audioTracks.options.count > self.selectedAudioIndex {
                let audioOptions = audioGroup.options
            
                // If there's only one audio track, select it by default
//                if audioOptions.count == 1 {
//                    self.selectedAudioIndex = 0
//                }

                if audioOptions.indices.contains(self.selectedAudioIndex) {
                    let selectedOption = audioOptions[self.selectedAudioIndex]

                    // Optional: print or use locale info
                    let selectedLocale = selectedOption.locale?.identifier ?? "Unknown"
                    print("🎧 Selected Audio Locale: \(selectedLocale)")
                    
                    self.playerView.settingsPopup?.setSelectedAudioText = "\(selectedOption.displayName)"
                    
                    // Apply the audio track
                    self.playerView.player.currentItem?.select(selectedOption, in: audioGroup)
                    
                    // Wait for Chromecast icon to appear, then remove it
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        self.removeAllAVRoutePickerViews()
                    }
                    
                    // If you're updating UI with the selected audio language
                    self.playerView.settingsPopup?.setSelectedAudioText = selectedOption.displayName
                }
            }
        }
    }
    
    func setFeedSubtitle() {
        self.playerView.muviSubtitleData.removeAll()
        self.selectedSubtitleIndex = self.fetchSubtitleIndex()

        if let subtitleGroup = self.playerView.player.currentItem?.asset.mediaSelectionGroup(forMediaCharacteristic: .legible) {
            if self.selectedSubtitleIndex == -1 {
                self.playerView.settingsPopup?.setSelectedSubTitleText = "Off"
                self.subtitleLanguageCode = "Off"
                
                if let item = self.playerView.player.currentItem {
                    self.playerView.removeEmbeddedSubtitles(item: item, group: subtitleGroup)
                }
            }
            else {
                if self.subtitleTracks.options.count == 1 {
                    self.selectedSubtitleIndex = 0
                }
                
                if self.subtitleTracks.options.count > self.selectedSubtitleIndex {
                    // 🔁 Always use the option from the freshly fetched group, not from a cached one
                    let selectedLocaleCode = self.subtitleTracks.options[self.selectedSubtitleIndex].locale?.languageCode
                    
                    // Find the matching option in the fresh group
                    if let matchingOption = subtitleGroup.options.first(where: { $0.locale?.languageCode == selectedLocaleCode }) {
                        
                        let subtitleName = "\(cleanedSubtitleTitle(from: matchingOption))"
                        self.playerView.settingsPopup?.setSelectedSubTitleText = subtitleName
                        self.subtitleLanguageCode = selectedLocaleCode ?? "en"
                        
                        // ✅ Apply the option from correct group
                        if let item = self.playerView.player.currentItem {
                            self.playerView.addSubtitles(fromEmbedded: matchingOption, in: subtitleGroup, item: item, self.isFullScreen)
                        }
                    } else {
                        print("⚠️ No matching subtitle option found in the current group.")
                    }
                }
            }
        }
    }
    
    func fetchSubtitleIndex() -> Int {
        if let requireRegistration = UserDefaults.standard.string(forKey: "require_registration"), requireRegistration == "1",
           let subtitleRememberPref = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_REMEMBER_PREFERENCES), subtitleRememberPref == "1",
           let preferredSubtitle = self.muviPlayerData?.preferredSubtitle {
            
            if preferredSubtitle.langCode == nil {
                if self.subtitleLanguageCode.isEmpty {
                    if let subtitleOnAsDefaultValue = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_NODE), subtitleOnAsDefaultValue != "1" {
                        return -1
                    }
                }
            }
            
            if preferredSubtitle.langCode == nil {
                if !self.subtitleLanguageCode.isEmpty {
                    if self.subtitleLanguageCode == "Off" {
                        return -1
                    }
                    if let index = self.subtitleTracks.options.firstIndex(where: { $0.locale?.languageCode == subtitleLanguageCode }) {
                        return index
                    }
                }
                if let index = self.subtitleTracks.options.firstIndex(where: { $0.locale?.languageCode == "en" }) {
                    return index
                } else {
                    return 1
                }
            }
            
            else if let index = self.subtitleTracks.options.firstIndex(where: { $0.locale?.languageCode == preferredSubtitle.langCode }) {
                return index
            }
        }
        
        else if let subtitleOnAsDefaultValue = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_NODE), subtitleOnAsDefaultValue == "1" {
            if !self.subtitleLanguageCode.isEmpty {
                if self.subtitleLanguageCode == "Off" {
                    return -1
                }
                if let index = self.subtitleTracks.options.firstIndex(where: { $0.locale?.languageCode == subtitleLanguageCode }) {
                    return index
                }
            }
            
            if let index = self.subtitleTracks.options.firstIndex(where: { $0.locale?.languageCode == "en" }) {
                return index
            } else {
                return 1
            }
        }
        else {
            if !self.subtitleLanguageCode.isEmpty {
                if self.subtitleLanguageCode == "Off" {
                    return -1
                }
                
                if let index = self.subtitleTracks.options.firstIndex(where: { $0.locale?.languageCode == subtitleLanguageCode }) {
                    return index
                }
            }
            
            return -1
        }
       
        return 0
    }
    
    func setSubtitleAudioTracks(videoURL: URL, subtitleCount: Int, completion: @escaping () -> Void) {
        self.fetchSubtitleAudioTracks(with: videoURL, subtitleCount: subtitleCount) { subtitletracks, audiotracks in
            self.subtitleTracks = subtitletracks ?? AVMediaSelectionGroup()
            self.audioTracks = audiotracks ?? AVMediaSelectionGroup()
            completion()
        }
    }
    
    func fetchSubtitleAudioTracks(with url: URL, subtitleCount: Int, completion: @escaping (AVMediaSelectionGroup?, AVMediaSelectionGroup?) -> Void) {
        let asset = AVURLAsset(url: url)
        
        asset.loadValuesAsynchronously(forKeys: ["availableMediaCharacteristicsWithMediaSelectionOptions"]) {
            var error: NSError?
            let status = asset.statusOfValue(forKey: "availableMediaCharacteristicsWithMediaSelectionOptions", error: &error)
            
            if status == .loaded {
                var subtitleGroup = AVMediaSelectionGroup()
                var audioGroup: AVMediaSelectionGroup?
                let mediaCharacteristics = asset.availableMediaCharacteristicsWithMediaSelectionOptions
                
                if subtitleCount == 0 {
                    // 📝 Fetch subtitle track
                    if mediaCharacteristics.contains(AVMediaCharacteristic.legible) {
                        if let group = asset.mediaSelectionGroup(forMediaCharacteristic: .legible) {
                            let validSubtitleOptions = group.options.filter { option in
                                // Check if the option has a locale or a display name (indicating it’s a usable subtitle)
                                return option.locale != nil && !option.displayName.isEmpty
                            }
                            
                            self.currentSubtitleGroup = nil
                            
                            if !validSubtitleOptions.isEmpty {
                                // Now you have filtered subtitle options
                                ///subtitleGroup = group
                                self.currentSubtitleGroup = group
                                // Use `validSubtitleOptions` as needed
                            }
                        }
                    }
                }
                
                // 🔊 Fetch audio track
                if mediaCharacteristics.contains(AVMediaCharacteristic.audible) {
                    if let group = asset.mediaSelectionGroup(forMediaCharacteristic: .audible) {
                        let validAudioOptions = group.options.filter { option in
                            // Check if the option has a locale or a display name (indicating it’s a usable subtitle)
                            return option.locale != nil && !option.displayName.isEmpty
                        }
                        
                        audioGroup = nil
                        
                        if !validAudioOptions.isEmpty {
                            audioGroup = group
                        }
                            
                    }
                    ///audioGroup = asset.mediaSelectionGroup(forMediaCharacteristic: .audible) ?? AVMediaSelectionGroup()
                }
                
                DispatchQueue.main.async {
                    ///completion(subtitleGroup, audioGroup)
                    completion(self.currentSubtitleGroup, audioGroup)
                }
            } else {
                print("Failed to load asset media characteristics: \(error?.localizedDescription ?? "unknown error")")
                DispatchQueue.main.async {
                    completion(nil, nil)
                }
            }
        }
    }
    
    func audioButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        guard let item = player.currentItem,
              let audioGroup = item.asset.mediaSelectionGroup(forMediaCharacteristic: .audible) else {
            return
        }
        
        self.audioTracks = audioGroup
        
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO), message: "", preferredStyle: .actionSheet)
        let attributedTitle = NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO), attributes: [
            NSAttributedString.Key.font: UIFont.lblBold().withSize(16),
            NSAttributedString.Key.foregroundColor: UIColor.black
        ])
        alert.setValue(attributedTitle, forKey: "attributedTitle")
        self.playerState = player.handler.isPlaying ? .play : .pause
        
        for index in 0 ..< (self.audioTracks.options.count) {
            let audioOption = self.audioTracks.options[index]
            let alertActionStyle = (self.selectedAudioIndex == index) ? UIAlertAction.Style.destructive : UIAlertAction.Style.default
            let alertAction = UIAlertAction(title: "\(audioOption.displayName)", style: alertActionStyle) { (alertActions) in
                self.selectedAudioIndex = index
                self.playerView.settingsPopup?.setSelectedAudioText = "\(audioOption.displayName)"
                player.currentItem?.select(audioOption, in: audioGroup)
                
                // Wait for Chromecast icon to appear, then remove it
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    self.removeAllAVRoutePickerViews()
                }
            }
            
            alert.addAction(alertAction)
        }
        
        alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel, handler: { _ in
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        }))
        
        self.present(alert, animated: true, completion: nil)
    }
    
    func subtitleButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        if self.playerView.muviSubtitleData.count > 0 {
            self.updateSubtitleFromAPI(player: player, item: item)
        }
        else {
            self.updateSubtitleFromPlayer(player: player, item: item)
        }
    }
    
    
    //Set the Current Subtitle Text on PopUp
    func setSubTitleDataOnPopup(){
        if self.playerView.muviSubtitleData.count > 0 {
            let currentSubtitleText = self.playerView.muviSubtitleData[self.selectedSubtitleIndex].languageType ?? ""
            playerView.settingsPopup?.setSelectedSubTitleText = currentSubtitleText
        }
    }
    
    func updateSubtitleFromAPI(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBTITLES), message: "", preferredStyle: .actionSheet)
        let attributedTitle = NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBTITLES), attributes: [
            NSAttributedString.Key.font: UIFont.lblBold().withSize(16),
            NSAttributedString.Key.foregroundColor: UIColor.black
        ])
        alert.setValue(attributedTitle, forKey: "attributedTitle")
        self.playerState = player.handler.isPlaying ? .play : .pause
        
        for index in 0 ..< (self.playerView.muviSubtitleData.count) {
            let alertActionStyle = (self.selectedSubtitleIndex == index) ? UIAlertAction.Style.destructive : UIAlertAction.Style.default
            let alertAction = UIAlertAction(title: self.playerView.muviSubtitleData[index].languageType, style: alertActionStyle) { (alertActions) in
                
                if let subtitleOnAsDefaultValue = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_REMEMBER_PREFERENCES),
                   subtitleOnAsDefaultValue == "1" {
                    ApiGateway.shared.saveSubtitlePreference(languageCode: self.playerView.muviSubtitleData[index].languageCode ?? "")
                }
               
                if index == 0 {
                    self.playerView.removeSubtitles()
                    self.selectedSubtitleIndex = 0
                } else {
                    self.selectedSubtitleIndex = index
                    
                    if self.isComingFromOffline{
                        if self.playerView.muviSubtitleData[index].subtitleUrl != "" {
                            self.playerView.addSubtitles(fileFromLocal: URL(fileURLWithPath: self.playerView.muviSubtitleData[index].subtitleUrl ?? ""), encoding: .ascii, self.isFullScreen)
                        }
                    } else {
                        let subtitleString = (self.playerView.muviSubtitleData[index].subtitleUrl)!
                        self.playerView.addSubtitles(fileFromRemote: URL(string: subtitleString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!)!, self.isFullScreen)
                        
                    }
                }
               
                self.setSubTitleDataOnPopup()
                
                if self.playerState == .play {
                    player.play()
                } else {
                    player.pause()
                }
            }
            
            alert.addAction(alertAction)
        }
        
        ///alert.popoverPresentationController?.sourceView = self.playerView.controls?.subtitleButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.playerView.controls?.subtitleButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
        alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel, handler: { _ in
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    func updateSubtitleFromPlayer(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        guard let item = player.currentItem,
              let subtitleGroup = item.asset.mediaSelectionGroup(forMediaCharacteristic: .legible) else {
            return
        }
        
        // Always use the current subtitle group
        self.currentSubtitleGroup = subtitleGroup
        self.subtitleTracks = subtitleGroup
        self.selectedSubtitleIndex = fetchSubtitleIndex()
        
        if self.selectedSubtitleIndex == -1 { // Off
            self.selectedSubtitleIndex = 0
        }
        else if self.subtitleTracks.options.count == 1 {
            self.selectedSubtitleIndex = 1
        }
        else if self.subtitleTracks.options.count > 1 {
            self.selectedSubtitleIndex += 1
        }
        
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBTITLES), message: "", preferredStyle: .actionSheet)
        let attributedTitle = NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBTITLES), attributes: [
            NSAttributedString.Key.font: UIFont.lblBold().withSize(16),
            NSAttributedString.Key.foregroundColor: UIColor.black
        ])
        alert.setValue(attributedTitle, forKey: "attributedTitle")
        self.playerState = player.handler.isPlaying ? .play : .pause
        
        // Add "Off" option
        let offActionStyle: UIAlertAction.Style = (self.selectedSubtitleIndex == 0) ? .destructive : .default
        let offAction = UIAlertAction(title: "Off", style: offActionStyle) { _ in
            self.playerView.removeEmbeddedSubtitles(item: item, group: subtitleGroup)
            self.selectedSubtitleIndex = 0
            self.playerView.settingsPopup?.setSelectedSubTitleText = "Off"
            self.subtitleLanguageCode = "Off"
            
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        }
        alert.addAction(offAction)
        
        for index in 0..<subtitleGroup.options.count {
            let optionFromGroup = subtitleGroup.options[index]
            let subtitleName = cleanedSubtitleTitle(from: optionFromGroup)
            
            let displayIndex = index + 1 // Account for "Off" at index 0
            let alertActionStyle: UIAlertAction.Style = (self.selectedSubtitleIndex == displayIndex) ? .destructive : .default
            let alertAction = UIAlertAction(title: subtitleName, style: alertActionStyle) { _ in
                
                self.selectedSubtitleIndex = displayIndex
                self.subtitleLanguageCode = optionFromGroup.locale?.languageCode ?? "en"
                self.playerView.settingsPopup?.setSelectedSubTitleText = subtitleName
                self.currentSubtitleGroup = subtitleGroup
                
                // Select the correct subtitle
                self.playerView.addSubtitles(fromEmbedded: optionFromGroup, in: subtitleGroup, item: item, self.isFullScreen)
                
                // Save subtitle preference if required
                if let subtitlePrefEnabled = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_REMEMBER_PREFERENCES),
                   subtitlePrefEnabled == "1" {
                    ApiGateway.shared.saveSubtitlePreference(languageCode: self.subtitleLanguageCode)
                }
                
                if self.playerState == .play {
                    player.play()
                } else {
                    player.pause()
                }
            }
            
            alert.addAction(alertAction)
        }
        
        ///alert.popoverPresentationController?.sourceView = self.playerView.controls?.subtitleButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.playerView.controls?.subtitleButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
        alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel) { _ in
            if self.playerState == .play {
                player.play()
            } else {
                player.pause()
            }
        })
        
        self.present(alert, animated: true, completion: nil)
    }
    
    func cleanedSubtitleTitle(from option: AVMediaSelectionOption) -> String {
        var title = option.displayName

        // Remove "Private-Use: autogen" or similar suffixes
        if let range = title.range(of: " (Private-Use:") {
            title = String(title[..<range.lowerBound])
        }

        // Fallback to locale language if title is still generic
        if title.isEmpty, let languageCode = option.locale?.localizedString(forLanguageCode: option.locale?.languageCode ?? "") {
            title = languageCode
        }

        return title
    }
    
    func removeAllAVRoutePickerViews() {
        for window in UIApplication.shared.windows {
            removeChromecastIcon(in: window)
        }
    }

    func removeChromecastIcon(in view: UIView) {
        for subview in view.subviews {
            print("NSStringFromClass0", NSStringFromClass(type(of: subview)))
            if NSStringFromClass(type(of: subview)).contains("GCKUICastButton") {
                subview.removeFromSuperview()
            } else {
                removeChromecastIcon(in: subview)
            }
        }
    }
}

