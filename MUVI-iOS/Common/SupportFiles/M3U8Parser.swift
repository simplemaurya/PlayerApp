//
//  M3U8Parser.swift
//  MUVI-iOS
//
//  Created by Muvi on 02/11/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
class M3U8Parser{
    public class func parse(url: String) -> [videoDetails]{
        guard let contentURL = URL(string: url) else {
            print("\(url) :: Not a valid url")
            return [videoDetails]()
        }
        if contentURL.pathExtension != "m3u8"{
            print("\(url) :: Not a valid M3U8 url")
            return [videoDetails]()
        }
        do{
            let m3u8DataString = try String(contentsOf: contentURL)
            var mediaPlayList = m3u8DataString.slice(from: "# Media Playlists", to: "# I-Frame Playlists")
            mediaPlayList = mediaPlayList?.trimmingCharacters(in: .whitespacesAndNewlines)
            var mediaPlayListArray = mediaPlayList?.components(separatedBy: "\r\n")
            mediaPlayListArray = mediaPlayListArray?.filter({ (currentMedia) -> Bool in
                return !currentMedia.contains("m3u8")
            })
            var currentVideoResolution = [videoDetails]()
            mediaPlayListArray?.forEach({ (str) in
                let avgBand = str.slice(from: "AVERAGE-BANDWIDTH=", to: ",")
//                let bdwdth = str.slice(from: ",BANDWIDTH=", to: ",")
                let resolution = str.components(separatedBy: "RESOLUTION=")
                if resolution.count > 1{
                    let resolutionString = resolution[1]
                    let finalResolution = resolutionString.components(separatedBy: ",").first ?? ""
                    let finalResolutionStrings = finalResolution.components(separatedBy: "x")
                    if finalResolutionStrings.count > 1{
                        let currentResolutionData = videoDetails(resolution: "\(finalResolutionStrings[1])", url: url, videoSize: "", bandWidth: avgBand ?? "")
                        currentVideoResolution.append(currentResolutionData)
                    }
                }
            })
            return currentVideoResolution
        }catch{
            print("Invalid parsing")
            return [videoDetails]()
        }
    }
}
