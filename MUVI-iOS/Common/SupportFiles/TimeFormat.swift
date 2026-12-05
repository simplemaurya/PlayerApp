//
//  TimeFormat.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 24/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

class TimeFormat {
    static let shared: TimeFormat = TimeFormat()
    
    func utcToLocal(dateStr: String) -> String? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        if let date = dateFormatter.date(from: dateStr) {
            dateFormatter.timeZone = TimeZone.current
            dateFormatter.dateFormat = "MMM dd, hh:mm a"
        
            return dateFormatter.string(from: date)
        }
        return nil
    }
    
    func getCurrentDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM dd, hh:mm a"
        return dateFormatter.string(from: Date())
    }
    
    func isYesterday(dateStr: String) -> Bool {
        var yesterdayStr = String()
        var utcDateStr = String()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let currentDate = dateFormatter.string(from: Date())
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        if let date = dateFormatter.date(from: currentDate) {
            dateFormatter.timeZone = TimeZone.current
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: date)
            yesterdayStr = dateFormatter.string(from: yesterday!)
        }
        
        let utcDateFormatter = DateFormatter()
        utcDateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        utcDateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        if let date = utcDateFormatter.date(from: dateStr) {
            utcDateFormatter.timeZone = TimeZone.current
            utcDateFormatter.dateFormat = "yyyy-MM-dd"
            utcDateStr = utcDateFormatter.string(from: date)
        }
        
        if utcDateStr == yesterdayStr {
            return true
        }
        
        return false
    }
    
    func updateTimeFormat(_ date: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        let updateDate = dateFormatter.date(from: date)!
        dateFormatter.timeZone = TimeZone.current
        dateFormatter.dateFormat = "hh:mm a"
        return dateFormatter.string(from: updateDate)
    }
    
    func getDate(_ date: String)  -> String {
        let dateFormatterGet = DateFormatter()
        dateFormatterGet.dateFormat = "MMM dd, hh:mm a"
        let dateFormatterPrint = DateFormatter()
        dateFormatterPrint.dateFormat = "MMM dd"
        let date: NSDate? = dateFormatterGet.date(from: date) as NSDate?
        return dateFormatterPrint.string(from: date! as Date)
    }
    
    func diffBtwTime(timefromapi: String) -> CGFloat? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        if let date = dateFormatter.date(from: timefromapi) {
            dateFormatter.timeZone = TimeZone.current
            let timeDiffInSec = Date().timeIntervalSince(date)
            return timeDiffInSec
        }
        
        return nil
    }
    
}
