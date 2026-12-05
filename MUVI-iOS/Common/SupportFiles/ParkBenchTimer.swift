//
//  ParkBenchTimer.swift
//  MUVI-iOS
//
//  Created by Muvi on 27/11/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import CoreFoundation
class ParkBenchTimer {
    
    let startTime:CFAbsoluteTime
    var endTime:CFAbsoluteTime?
    
    init() {
        startTime = CFAbsoluteTimeGetCurrent()
    }
    
    func stop() -> CFAbsoluteTime {
        endTime = CFAbsoluteTimeGetCurrent()
        
        return duration!
    }
    
    var duration:CFAbsoluteTime? {
        if let endTime = endTime {
            return endTime - startTime
        } else {
            return nil
        }
    }
}
