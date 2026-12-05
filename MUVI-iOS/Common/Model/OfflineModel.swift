//
//  OfflineModel.swift
//  OfflineDemo
//
//  Created by Muvi on 21/12/16.
//  Copyright © 2016 Muvi. All rights reserved.
//

import Foundation
import UIKit
struct OfflineModel: CSVExporting
{
    var originalData : String
    var encryptedFile : String
    var downloadedTime : String
    var watchTime: String
    
    static func templateString() -> String {
        
        return "originalData, encryptedFile, downloadedTime, watchTime\n"
    }
    
    func exportAsCommaSeparatedString() -> String {
        
        return "\(self.originalData), \(self.encryptedFile), \(self.downloadedTime), \(self.watchTime)\n"
    }
    
}
