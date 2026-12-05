//
//  KeyChainService.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 17/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Security

class KeyChainService : NSObject {
    
    public class func saveCredential(userId: String, userEmail: String, userName: String){
        let appName = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        SAMKeychain.setPassword(userEmail, forService: "apple-email", account: appName)
        SAMKeychain.setPassword(userId, forService: "apple-id", account: appName)
        SAMKeychain.setPassword(userName, forService: "apple-name", account: appName)
   
        
    }
    
    public class func fetchCredential()-> (email: String, id : String, name: String){
        let appName = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        let userEmail = SAMKeychain.password(forService: "apple-email", account: appName) ?? ""
        let userId = SAMKeychain.password(forService: "apple-id", account: appName) ?? ""
        let userName = SAMKeychain.password(forService: "apple-name", account: appName) ?? ""
        return (userEmail, userId, userName)
    }
    
    public class func deleteCredentials(){
        let appName = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        let userEmail = SAMKeychain.deletePassword(forService: "apple-email", account: appName)
        let userId = SAMKeychain.deletePassword(forService: "apple-id", account: appName)
        let userName = SAMKeychain.deletePassword(forService: "apple-name", account: appName)
    }
    
}


