//
//  BulkDownload.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 23/04/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation

class BulkDownloadSingleton {
    
    static let shared = BulkDownloadSingleton()
    private init() { }
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    //MARK: Child resolution
    func getDownloadQualityForChild(videodetails: [videoDetails]) -> (Bool,videoDetails?) {
        var resolutionType = videodetails.first
        
            // By default select highest resolution
        if let isEnableddownloadQuality = UserDefaults.standard.value(forKey: "downloadQuality") as? Bool, isEnableddownloadQuality == true {
            let downloadQuality: String = UserDefaults.standard.value(forKey: "downloadResolution") as? String ?? LanguageTranslation.shared.getLangString(key: LanguageKey.HIGH)
            
            if downloadQuality == LanguageTranslation.shared.getLangString(key: LanguageKey.HIGH) {
                resolutionType = videodetails.first
            }
            else if downloadQuality == LanguageTranslation.shared.getLangString(key: LanguageKey.MEDIUM) {
                let resolutionIndex = videodetails.count/2
                resolutionType = videodetails[resolutionIndex]
            }
            else if downloadQuality == LanguageTranslation.shared.getLangString(key: LanguageKey.LOW) {
                resolutionType = videodetails.last
            }
        }
        
        return (true,resolutionType)
    }
    
    //MARK: Parent resolution
    func getDownloadQualityForParent() -> (Bool,videoDetails?) {
        var resolutionType = appD.videoDetailsModel.first
        let downloadQuality: String = UserDefaults.standard.value(forKey: "downloadResolution") as? String ?? LanguageTranslation.shared.getLangString(key: LanguageKey.HIGH)
                
        if downloadQuality == LanguageTranslation.shared.getLangString(key: LanguageKey.HIGH) {
            resolutionType = appD.videoDetailsModel.first
        }
        else if downloadQuality == LanguageTranslation.shared.getLangString(key: LanguageKey.MEDIUM) {
            let resolutionIndex = appD.videoDetailsModel.count/2
            resolutionType = appD.videoDetailsModel[resolutionIndex]
        }
        else if downloadQuality == LanguageTranslation.shared.getLangString(key: LanguageKey.LOW) {
            resolutionType = appD.videoDetailsModel.last
        }
        
        return (true,resolutionType)
    }
}
