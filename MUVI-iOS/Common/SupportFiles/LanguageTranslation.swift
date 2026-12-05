//
//  LanguageTranslation.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 12/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class LanguageTranslation {
    static let shared: LanguageTranslation = LanguageTranslation()
    
    private init(){}
    
    var languageList = [languageData]()
    var translationList = [String : String]()
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    func getLangString(key: String) -> String {
        let langString:String = self.translationList[key] ?? key
        
        if langString.isEmpty == true {
            return key
        }
       
        return langString
    }
    
    //Add default language
    func addDefaultLanguage(keywords: [String], category: String, sub_category: String, tag: String) {
        ApiGateway.shared.addDefaultLanguageTranslation(keywords: keywords, category: category, subCategory: sub_category, tag: tag) { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    if output.code == 200 {
                        self.appd.window?.makeToast(message: output.message ?? LanguageTranslation.shared.getLangString(key: LanguageKey.SUCCESS), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                }
            }
        }
    }
    
    //Get current language code
    func getLangCode() -> String {
        if let langCode = UserDefaults.standard.value(forKey: "language_code") as? String, langCode.isEmpty == false {
            return langCode
        }
        return "en"
    }
}
