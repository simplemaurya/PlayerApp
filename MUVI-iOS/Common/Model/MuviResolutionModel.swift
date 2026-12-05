//
//  MuviResolutionModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 21/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation


class VideoVariant {
    public var resolutionName: String?
    public var averageBitRate: Double?
    public var peakBitRate: Double?
    public var frameRate: Double?
    public var resoultion: CGSize?
    public var streamURL: URL?
    
    init(){}
    
    init(resolutionName: String, averageBitRate: Double? = nil, peakBitRate: Double? = nil, frameRate: Double? = nil,resoultion: CGSize? = nil, streamURL: URL? = nil ){
        self.resolutionName = resolutionName
        self.averageBitRate = averageBitRate
        self.peakBitRate = peakBitRate
        self.frameRate = frameRate
        self.resoultion = resoultion
        self.streamURL = streamURL
    }
}

