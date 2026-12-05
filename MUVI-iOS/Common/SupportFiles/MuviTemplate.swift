//
//  MuviTemplate.swift
//  MUVI-iOS
//
//  Created by Manoranjan on 17/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import UIKit

class MuviTemplate: NSObject {
    
    static let shared = MuviTemplate()
    private override init() {}
    
    var activeTemplate : TemplateName = .Phoenix

    func updateTemplateFromAPI(themeID: String) {
      if let template = TemplateName(rawValue: themeID.capitalized) {
        activeTemplate = template
      }
    }
}
public enum TemplateName: String {
    case Classic
    case Revo
    case Phoenix
    case Raiden
}
