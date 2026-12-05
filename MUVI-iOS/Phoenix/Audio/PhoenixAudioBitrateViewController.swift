//
//  PhoenixAudioBitrateViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 20/04/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

//MARK: - Audio Bitrate
extension PhoenixAudioMiniViewController {
    
    func getAvailableBitrates(completion: @escaping ([Int], String) -> Void) {
        let getCurrentUrl: String = AudioPlayerManager.shared.currentPlayingURL() ?? ""
      
        // Audio M3U8
        if getCurrentUrl.contains(".m3u8") == true {
            self.getM3U8AudioBitrates(from: getCurrentUrl, completion: { bitrate in
                completion(bitrate, getCurrentUrl)
            })
            
            return
        }
        
        // Audio MP3
        else if getCurrentUrl.contains(".mp3") == true {
           
            // Audio MP3 Live
            if  let currentAudioData = getCurrentAudioData(), currentAudioData.isLive == 1 {
                getMP3LiveAudioBitrate(url: getCurrentUrl, completion: { bitrate in
                    completion(bitrate.map { [$0] } ?? [], getCurrentUrl)
                })
                
                return
            }
            
            // Audio MP3 OnDemand
            else {
                getMP3AudioBitrate(from: getCurrentUrl, completion: { bitrate in
                    completion(bitrate.map { [$0] } ?? [], getCurrentUrl)
                })
                
                return
            }
        }
        
        // Other Audio
        else {
            completion([], getCurrentUrl)
            return
        }
    }
    
    //MARK: M3U8 AUDIO BITRATE
    func getM3U8AudioBitrates(from url: String, completion: @escaping ([Int]) -> Void) {
        guard let playlistURL = URL(string: url) else {
            completion([])
            return
        }
        
        let task = URLSession.shared.dataTask(with: playlistURL) {
            data, response, error in
            
            guard let data = data else {
                completion([])
                return
            }
            
            guard let content = String(data: data, encoding: .utf8) else {
                completion([])
                return
            }
            
            var bitrates: [Int] = []
            let lines = content.components(separatedBy: "\n")
            print("aod file", content)
            
            let isMasterPlaylist = content.contains("#EXT-X-STREAM-INF")
            
            // MASTER PLAYLIST
            if isMasterPlaylist {
                for line in lines {
                    if line.contains("#EXT-X-STREAM-INF"),
                       let range = line.range(of: "BANDWIDTH=") {
                        
                        let value = line[range.upperBound...]
                            .split(separator: ",")
                            .first ?? ""
                        
                        if let bw = Int(value), bw > 0 {
                            bitrates.append(bw / 1000)
                        }
                    }
                }
            }
            // MEDIA PLAYLIST
            else {
                
                // Try extracting from URL
                let pattern = #"(\d+)k"#
                
                if let regex = try? NSRegularExpression(pattern: pattern),
                   let match = regex.firstMatch(in: url,
                                                range: NSRange(url.startIndex..., in: url)),
                   let range = Range(match.range(at: 1), in: url) {
                    
                    let bitrateString = String(url[range])
                    
                    if let bitrate = Int(bitrateString) {
                        bitrates = [bitrate]
                    }
                }
            }
            
            DispatchQueue.main.async {
                let uniqueBitrates = Array(Set(bitrates)).sorted(by: >)
                completion(uniqueBitrates)
            }
        }
        
        task.resume()
    }
    
    //MARK: MP3 ON-DEMAND AUDIO BITRATE
    func getMP3AudioBitrate(from urlString: String, completion: @escaping (Int?) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("bytes=0-200000", forHTTPHeaderField: "Range")
        
        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard let data = data else {
                completion(nil)
                return
            }
            
            let bytes = [UInt8](data)
            var start = 0
            
            // Skip ID3 tag
            if bytes.count > 10,
               String(bytes: bytes[0...2], encoding: .utf8) == "ID3" {
                
                let size =
                (Int(bytes[6] & 0x7F) << 21) |
                (Int(bytes[7] & 0x7F) << 14) |
                (Int(bytes[8] & 0x7F) << 7)  |
                Int(bytes[9] & 0x7F)
                
                start = size + 10
            }
            
            let table = [
                0, 32, 40, 48, 56, 64, 80, 96,
                112, 128, 160, 192, 224, 256, 320, 0
            ]
            
            let limit = bytes.count - 4
            if start >= limit {
                completion(nil)
                return
            }
            
            for i in start..<(bytes.count - 4) {
                // MP3 sync word
                if bytes[i] == 0xFF,
                   (bytes[i + 1] & 0xE0) == 0xE0 {
                    
                    let bitrateIndex = Int((bytes[i + 2] >> 4) & 0x0F)
                    let bitrate = table[bitrateIndex]
                    
                    if bitrate > 0 {
                        DispatchQueue.main.async {
                            completion(bitrate)
                        }
                        
                        return
                    }
                }
            }
            
            DispatchQueue.main.async {
                completion(nil)
            }
            
        }.resume()
    }
    
    //MARK: MP3 LIVE AUDIO BITRATE
    func getMP3LiveAudioBitrate(url: String, completion: @escaping (Int?) -> Void) {
        let fetcher = MP3BitrateFetcher()
        fetcher.getMP3Bitrate(from: url) { bitrate in
            if bitrate == 0 || bitrate == nil {
                completion(nil)
            } else {
                completion(bitrate)
            }
        }
    }
    
    func getCurrentBitrate() -> Double? {
        guard let accessLog = AudioPlayerManager.shared.player?.currentItem?.accessLog(),
              let event = accessLog.events.last else {
            return nil
        }
        
        let bitrate = event.indicatedBitrate // bits per second
        return bitrate / 1000 // convert to kbps
    }
    
    func getCurrentAudioData() -> QueueModel? {
        let audioQueue = self.appd.currentQueue
        
        guard !audioQueue.isEmpty else {
            return nil
        }
        
        let index = audioQueue.count == 1 ? 0 : self.appd.currentIndex
        
        guard audioQueue.indices.contains(index) else {
            return nil
        }
        
        return audioQueue[index]
    }
}

//MARK: - AudioSleepCustomTimerDelegate
extension PhoenixAudioMiniViewController: AudioSleepCustomTimerDelegate {
    
    func didSelectAudioBitrate(bitrate: Int) {
        self.selectedBitrate = bitrate
    }
}
