//
//  String+Extenssion.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 06/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit

extension String {
    /// Encode uploaded banner filenames for URL parsing on iOS 16 and earlier.
    var percentEncodedBannerURLString: String {
        // Preserve URL separators and existing percent escapes, including signed queries.
        let allowedCharacters = CharacterSet(charactersIn:
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~:/?#[]@!$&'()*+,;=%")
        return addingPercentEncoding(withAllowedCharacters: allowedCharacters) ?? self
    }
}

extension String{
    /// validateEmail : Function for Email Validating
    /// - Returns: Bool
    func validateEmail() -> Bool {
        let textString = self.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,6}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: textString)
    }
    func isValidName() -> Bool {
        let RegEx = "^(?=.{2,100}$)[A-Za-zÀ-ú][A-Za-zÀ-ú.'-]+(?: [A-Za-zÀ-ú.'-]+)* *$"
        let Test = NSPredicate(format:"SELF MATCHES %@", RegEx)
        return Test.evaluate(with: self)
    }
    func condenseWhitespace() -> String {
        let components = self.components(separatedBy: NSCharacterSet.whitespacesAndNewlines)
        return components.filter { !$0.isEmpty }.joined(separator: " ")
    }
    
    func maskedEmail() -> String {
           guard let atIndex = self.firstIndex(of: "@") else {
               // If '@' is not found, return the original string
               return self
           }
           
           let prefix = String(self.prefix(upTo: atIndex)) // Convert Substring to String
           let maskedPrefix = prefix.masked() // Masking the prefix
           let suffix = String(self.suffix(from: atIndex)) // Convert Substring to String
           
           return "\(maskedPrefix)\(suffix)"
       }
       
       func masked() -> String {
           guard self.count > 4 else {
               // If the string has only 4 characters or less, return the original string
               return self
           }
           
           let prefix = String(self.prefix(4))
           let maskedCharacters = String(repeating: "*", count: self.count - 4)
           
           return "\(prefix)\(maskedCharacters)"
       }
    
    func durationInSeconds() -> Double {
        guard !self.isEmpty else {
            return 0
        }
        
        let durationArray = self.components(separatedBy: ":")
        
        if durationArray.count == 3 {
            let hours = Int(durationArray[0]) ?? 0
            let minutes = Int(durationArray[1]) ?? 0
            let seconds = Int(durationArray[2]) ?? 0
            let hoursInSec = hours * 3600
            let minutesInSec = minutes * 60
            let duration = hoursInSec + minutesInSec + seconds
            return Double(duration)
        }
        
        return 0
    }
    
    func encodeData() -> String {
        // Encode the data twice
        let originalData = self.data(using: .utf8)!
        let firstBase64 = originalData.base64EncodedString()
        let secondBase64Data = firstBase64.data(using: .utf8)?.base64EncodedString() ?? ""
        return secondBase64Data
    }
    
    func decodeData() -> String? {
        if let decodedDataFirst = Data(base64Encoded: self), let decodedBase64String = String(data: decodedDataFirst, encoding: .utf8), let decodedOriginalData = Data(base64Encoded: decodedBase64String), let decodedString = String(data: decodedOriginalData, encoding: .utf8) {
            return decodedString
        }
        else {
            return nil
        }
    }
}

extension String {
    var safeDisplay: String {
        // Decode only if string contains escaped unicode
        if self.contains("\\U") || self.contains("\\u") {
            let temp = "\"\(self)\"".data(using: .utf8)!
            return (try? PropertyListSerialization.propertyList(from: temp, options: [], format: nil) as? String) ?? self
        }
        return self
    }
}

extension String {
    var formattedPrice: String {
        guard let dotIndex = firstIndex(of: ".") else {
            return self + ".0"
        }
        
        let decimalStart = index(after: dotIndex)
        let decimalPart = self[decimalStart...]
        
        if decimalPart.isEmpty {
            return self + "0"
        }
        
        if decimalPart.count > 2 {
            let endIndex = index(dotIndex, offsetBy: 3)
            return String(self[..<endIndex])
        }
        
        return self
    }
}

extension Array where Element:Equatable {
    func removeDuplicates() -> [Element] {
        var result = [Element]()
        
        for value in self {
            if result.contains(value) == false {
                result.append(value)
            }
        }
        
        return result
    }
}


extension Array where Element: SKPaymentTransaction {
    func latest() -> SKPaymentTransaction? {
        guard self.count > 0 else {
            return nil
        }
        
        var latestTransaction = self.first
        for transaction in self {
            if transaction.transactionDate?.compare((latestTransaction?.transactionDate)!) == .orderedDescending {
                latestTransaction = transaction
            }
        }
        
        print("$$$ transaction - latestTransaction", latestTransaction?.payment.productIdentifier)
        return latestTransaction
    }
}
