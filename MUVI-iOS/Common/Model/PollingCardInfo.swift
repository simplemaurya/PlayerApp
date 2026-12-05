//
//  PollingCardInfo.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/11/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
class PollingCardInfo {
    
    static let shared = PollingCardInfo()
    var pollingCardData: [PollInfoModel]!
    
    
    func getValue() -> [PollInfoModel]{
        return pollingCardData
    }
}
