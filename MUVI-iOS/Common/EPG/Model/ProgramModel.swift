//
//  ProgramModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 22/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

public struct ChannelResponseModel: Codable {
    var data: ChannelData?
}

public struct ChannelData: Codable {
    public var channel: [Channel]?
}

public struct Channel: Codable {
    public var id: String?
    public var name: String?
    public var logo: String?
    public var schedule: [Program]?
}

public struct Program: Codable {
    public var startDateTime: String?
    public var endDateTime: String?
    public var lang: String?
    public var title: String?
    public var description: String?
    public var start: String?
    public var end: String?
    
    public enum CodingKeys: String, CodingKey {
        case startDateTime = "start_date_time"
        case endDateTime = "end_date_time"
        case lang
        case title
        case description
        case start
        case end
    }
}
