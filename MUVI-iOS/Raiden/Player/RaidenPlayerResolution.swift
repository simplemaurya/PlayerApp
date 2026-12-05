//
//  RaidenPlayerResolution.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 15/04/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import MuviPlayer
import MediaPlayer


extension RaidenPlayerViewController {
    
    // Fetches available video resolutions (variants) from an HLS (.m3u8) URL
    func getAvailableResolutions(from url: URL, completion: @escaping ([VideoVariant]) -> Void) {
        let videoAsset = AVURLAsset(url: url)
        var resolutions: [VideoVariant] = []
        
        if #available(iOS 15.0, *) {
            let variants = videoAsset.variants
            
            // Add "Auto" resolution as the default
            let autoResolution = VideoVariant(resolutionName: "Auto", averageBitRate: nil, peakBitRate: nil, frameRate: nil, resoultion: CGSize.zero)
            resolutions.append(autoResolution)
            
            for variant in variants {
                let bitrate = variant.averageBitRate
                let videoResolution = variant.videoAttributes?.presentationSize
                let frameRate = variant.videoAttributes?.nominalFrameRate
                let peakBitRate = variant.peakBitRate
                let resolution = variant.videoAttributes?.presentationSize ?? CGSize()
                
                if let videoResolution = videoResolution {
                    let resolutionString = "\(Int(videoResolution.height))p"
                    let videoVariant = VideoVariant(
                        resolutionName: resolutionString,
                        averageBitRate: bitrate,
                        peakBitRate: peakBitRate,
                        frameRate: frameRate,
                        resoultion: resolution
                    )
                    resolutions.append(videoVariant)
                }
            }
            completion(resolutions)
        } else {
            /// Fetch master playlist manually (for broader compatibility across iOS versions)
            fetchMasterPlaylist(url: url) { playlistString in
                guard let playlistString = playlistString else {
                    completion([])
                    return
                }
                
                let variants = self.parseVariants(from: playlistString, baseURL: url)
                resolutions = variants
                completion(resolutions)
            }
        }
    }
    
    // Downloads the master playlist (.m3u8 file) as a string
    func fetchMasterPlaylist(url: URL, completion: @escaping (String?) -> Void) {
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }
            
            let playlistString = String(data: data, encoding: .utf8)
            completion(playlistString)
        }
        task.resume()
    }
    
    // Parses HLS master playlist and extracts video variants (resolution + bitrate)
    func parseVariants(from playlistString: String, baseURL: URL) -> [VideoVariant] {
        var variants: [VideoVariant] = []
        
        // Auto option
        let autoResolution = VideoVariant(
            resolutionName: "Auto",
            averageBitRate: nil,
            peakBitRate: nil,
            frameRate: nil,
            resoultion: CGSize.zero,
            streamURL: nil
        )
        variants.append(autoResolution)
        
        let lines = playlistString.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            
            if line.hasPrefix("#EXT-X-STREAM-INF:") {
                
                let attributes = line.replacingOccurrences(of: "#EXT-X-STREAM-INF:", with: "")
                    .components(separatedBy: ",")
                    .reduce(into: [String: String]()) { dict, attribute in
                        let parts = attribute.components(separatedBy: "=")
                        if parts.count == 2 {
                            dict[parts[0].trimmingCharacters(in: .whitespaces)] =
                            parts[1].trimmingCharacters(in: .whitespaces)
                                .trimmingCharacters(in: .init(charactersIn: "\""))
                        }
                    }
                
                if let resolutionString = attributes["RESOLUTION"],
                   let bitrateString = attributes["BANDWIDTH"],
                   let resolution = CGSize(resolutionString: resolutionString),
                   let bitrate = Double(bitrateString),
                   index + 1 < lines.count {
                    
                    // 👇 NEXT LINE = actual stream URL
                    let urlString = lines[index + 1]
                    let variantURL = URL(string: urlString, relativeTo: baseURL)
                    
                    let resolutionName = "\(Int(resolution.height))p"
                    
                    let videoVariant = VideoVariant(
                        resolutionName: resolutionName,
                        averageBitRate: bitrate,
                        peakBitRate: nil,
                        frameRate: nil,
                        resoultion: resolution,
                        streamURL: variantURL
                    )
                    
                    variants.append(videoVariant)
                }
            }
        }
        
        return variants
    }
}

extension RaidenPlayerViewController {
    
    // Resolution Alert Box
    func resolutionButtonAction(player: MuviVideoPlayer, item: MuviPlayerItem?) {
        let alert = UIAlertController(title: "Video Quality", message: "", preferredStyle: .actionSheet)
        let attributedTitle = NSAttributedString(string: "Video Quality", attributes: [
            NSAttributedString.Key.font: UIFont.lblBold().withSize(16),
            NSAttributedString.Key.foregroundColor: UIColor.black
        ])
        alert.setValue(attributedTitle, forKey: "attributedTitle")
        
        self.playerState = player.handler.isPlaying ? .play : .pause
        self.playerView.player.pause()
       
        for index in 0..<(self.muviPlayerResolution.count) {
            let resolution = self.muviPlayerResolution[index]
            let alertActionStyle = (self.selectedResolutionIndex == index) ? UIAlertAction.Style.destructive : UIAlertAction.Style.default
            let alertAction = UIAlertAction(title: self.muviPlayerResolution[index].resolutionName, style: alertActionStyle) { (alertActions) in
                
                self.selectedResolutionIndex = index
                self.selectedVideoResolutionIndex = index
                let preferredResolution = resolution.resoultion ?? CGSize()
                let preferredBitRate = resolution.averageBitRate ?? 0
                
                if #available(iOS 14.0, *) {
                    self.playerView.player.currentItem?.startsOnFirstEligibleVariant = Int(self.muviPlayerResolution[index].resoultion?.height ?? 0) == 0 ? true : false
                } else {}
               
                if self.muviPlayerData?.isLiveFeed == 1 {
                    DispatchQueue.main.async {
                        guard let player = self.playerView.player,
                              let currentItem = player.currentItem else { return }
                        
                        currentItem.preferredMaximumResolution = preferredResolution
                        currentItem.preferredPeakBitRate = Double(preferredBitRate)
                        
                        // 🔥 Force player to re-evaluate stream
                        let currentTime = player.currentTime()
                        player.seek(to: currentTime, toleranceBefore: .zero, toleranceAfter: .zero)
                    }
                }
                else {
                    DispatchQueue.main.async {
                        self.playerView.player.currentItem?.preferredMaximumResolution = preferredResolution
                        self.playerView.player.currentItem?.preferredPeakBitRate = Double(preferredBitRate)
                    }
                }
                
                self.setResolutionTitleDataOnPopup()
               
                if self.playerState == .play {
                    self.playerView.player.play()
                } else {
                    self.playerView.player.pause()
                }
            }
            alert.addAction(alertAction)
        }
        
        ///alert.popoverPresentationController?.sourceView = self.playerView.controls?.resolutionButton
        if let pop = alert.popoverPresentationController,
           UIDevice.current.userInterfaceIdiom == .pad {
            let source = self.playerView.controls?.resolutionButton
            pop.sourceView = source
            pop.sourceRect = source?.bounds ?? .zero
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            if self.playerState == .play {
                self.playerView.player.play()
            } else {
                self.playerView.player.pause()
            }
        }))
        
        self.present(alert, animated: true, completion: nil)
    }
    
    // Set the Current Resolution Text on PopUp
    func setResolutionTitleDataOnPopup(){
        if self.isPlayerResolutionsAvailable {
            let currentResolution = self.muviPlayerResolution[self.selectedVideoResolutionIndex]
            let currentResolutionText = currentResolution.resolutionName
            playerView.settingsPopup?.currentResolutionLabelText = currentResolutionText ?? "Auto"
        }
    }
}
