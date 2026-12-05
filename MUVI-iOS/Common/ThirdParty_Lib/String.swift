//
//  StringExtension.swift
//  SlideMenuControllerSwift
//
//  Created by Yuji Hato on 1/22/15.
//  Copyright (c) 2015 Yuji Hato. All rights reserved.
//

import Foundation

extension String {
    static func className(_ aClass: AnyClass) -> String {
        return NSStringFromClass(aClass).components(separatedBy: ".").last!
    }
    
    func substring(_ from: Int) -> String {
        return self.substring(from: self.index(self.startIndex, offsetBy: from))
    }
    
    var length: Int {
        return self.count
    }
    func toSeconds() -> Double
    {
        var totalSeconds: Double = 0.0
        let timeinString = (self != "" ? self : "0:00")
        
        
        let time: [String] = timeinString.components(separatedBy: ":")
        
        switch time.count {
        case 3:
            totalSeconds = ((Double(time[0])! * 3600) + (Double(time[1])! * 60) + Double(time[2])!)
            break
        case 2:
            totalSeconds = ((Double(time[0])! * 60) + Double(time[1])!)
            break
        case 1:
            totalSeconds = (Double(time[0])!)
        default:
            totalSeconds = (Double(timeinString)!)
            break
        }
        
        
        return totalSeconds
    }
    func formatStringToSecond() -> Int {
        let time = self
        let components = time.split { $0 == ":" } .map { (x) -> Int in return Int(String(x))! }
        
        let hours = components[0]
        let minutes = components[1]
        let second = components[2]
        let totalTime = (hours * 3600) + (minutes * 60) + second
        return totalTime
    }
    /// This method is used to get the substring in between two endpoints just like substring.
        /// - Parameters:
        ///   - from: Slicing Start Point
        ///   - to: Slicing End Point
        /// - Returns: Slices string between start point and end point
    func slice(from: String, to: String) -> String? {
        return (range(of: from)?.upperBound).flatMap { substringFrom in
            (range(of: to, range: substringFrom..<endIndex)?.lowerBound).map { substringTo in
                String(self[substringFrom..<substringTo])
            }
        }
    }
}

extension String {
    func capitalizingFirstLetter() -> String {
      return prefix(1).uppercased() + self.lowercased().dropFirst()
    }

    var capitalizeFirstLetterOnly: String {
        prefix(1).uppercased() + dropFirst()
    }

    mutating func capitalizeFirstLetter() {
      self = self.capitalizingFirstLetter()
    }
}

extension String {
    func ensureURLHasWWW() -> String {
        var url = self
        
        guard url.isEmpty == false else {
            return ""
        }
        
        // If the URL doesn't start with "http://" or "https://", prepend "https://"
        if !url.hasPrefix("http://") && !url.hasPrefix("https://") {
            url = "https://" + url
        }
        
        // If the URL doesn't already contain "www.", add it after the scheme
        if let range = url.range(of: "://") {
            let baseUrl = url[url.startIndex..<range.upperBound] // e.g., "https://"
            let domain = url[range.upperBound...] // e.g., "example.com"
            
            // Check if the domain part already contains "www."
            if !domain.hasPrefix("www.") {
                // Add "www." to the domain part
                url = baseUrl + "www." + domain
            }
        }
        
        return url
    }
    
    // Function to truncate each line
    func truncateLines(maxLength: Int) -> String {
        let str = self
        let lines = str.split(separator: "\n")
        let truncatedLines = lines.map { line -> String in
            let truncatedStr = String(line.prefix(maxLength))
            return "\(truncatedStr)..."
        }
        return truncatedLines.joined(separator: "\n")
    }
}

extension String {
    func stringToBool() -> Bool? {
        let str = self
        switch str.lowercased() {
        case "true", "yes", "1":
            return true
        case "false", "no", "0":
            return false
        default:
            return nil
        }
    }
}
