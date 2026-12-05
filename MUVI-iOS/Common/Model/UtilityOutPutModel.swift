//
//  UtilityOutPutModel.swift
//  MUVI-iOS
//
//  Created by Santanu on 13/11/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
class UtilityOutPutModel
{
    var appBaseUrl = ""
    var appDomainName = ""
    var documentUrl = ""
    var authToken = ""
    var kGCKMediaDefaultReceiverApplicationID = ""
    var googleClientId = ""
    var termsAndConditions = ""
    var privacyPolicy = ""
    
    init(appBaseUrl:String, appDomainName:String, documentUrl:String, authToken:String, kGCKMediaDefaultReceiverApplicationID:String, googleClientId:String, termsAndConditions:String, privacyPolicy:String)
    {
        self.appBaseUrl = appBaseUrl
        self.appDomainName = appDomainName
        self.documentUrl = documentUrl
        self.authToken = authToken
        self.kGCKMediaDefaultReceiverApplicationID = kGCKMediaDefaultReceiverApplicationID
        self.googleClientId = googleClientId
        self.termsAndConditions = termsAndConditions
        self.privacyPolicy = privacyPolicy
    }
}
