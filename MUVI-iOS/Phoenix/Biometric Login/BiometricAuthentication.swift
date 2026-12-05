//
//  BiometricAuthentication.swift
//  Sapphire
//
//  Created by Muvi on 27/07/20.
//  Copyright © 2020 Muvi. All rights reserved.
//
import Security
import Foundation
import LocalAuthentication
class BiometricAuthentication: NSObject {
    
    /// Check whether Biometric is available or not in device
    public class var isAvailable: Bool{
        var authorizationError: NSError?
        let localAuthenticationContext = LAContext()
        return (localAuthenticationContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authorizationError)) && localAuthenticationContext.biometryType != .touchID
    }
    
    public class func isBiometricAvailable(completion: @escaping (_ succeeded:Bool, _ msg:String) -> ()){
        let localAuthenticationContext = LAContext()
        
        var authorizationError: NSError?
        
        
        if localAuthenticationContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authorizationError) && localAuthenticationContext.biometryType != .touchID{
            completion(true,"success")
        }else{
            switch authorizationError?.code{
            case LAError.biometryNotAvailable.rawValue :
                completion(false,LanguageTranslation.shared.getLangString(key: LanguageKey.ENABLE_BIOMETRIC_IN_SETTINGS))
            case LAError.biometryNotEnrolled.rawValue :
                completion(false,LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_SETUP_YOUR_BIOMETRICS))
            case -8:
                let reason = LanguageTranslation.shared.getLangString(key: LanguageKey.FACEID_LOCKED)
                    localAuthenticationContext.evaluatePolicy(LAPolicy.deviceOwnerAuthentication,
                                           localizedReason: reason,
                                           reply: { (success, error) in

                        if success {
                            DispatchQueue.main.async() {
                                completion(true, "success")
                            }
                            
                        } else {
                            // Failed to authenticate
                            print("Authentication Method Fallback")
                            guard let error = error else {
                                return
                            }
                            completion(false, error.localizedDescription)
                        }
                    })
            default:
                if authorizationError == nil {
                    completion(false,"")
                    return
                }
                completion(false,authorizationError!.description)
            }
        
        }
    }
    
    public class func authenticate(message: String, fallBackTitle: String, completion: @escaping (_ succeeded: Bool, _ msg: String) -> ()){
        let localAuthenticationContext = LAContext()
        localAuthenticationContext.localizedFallbackTitle = fallBackTitle
        localAuthenticationContext.localizedCancelTitle = UserDefaults.standard.string(forKey: "btn_cancel") ?? "Cancel"
        
        var authorizationError: NSError?
        let reason = message
        
        
        if localAuthenticationContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authorizationError) {
            
            localAuthenticationContext.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, evaluateError in
                
                if success {
                    DispatchQueue.main.async() {
                        completion(true, LanguageTranslation.shared.getLangString(key: LanguageKey.FACEID_ACTIVATED))
                    }
                    
                } else {
                    // Failed to authenticate
                    print("Authentication Method Fallback")
                    guard let error = evaluateError else {
                        return
                    }
                    completion(false, error.localizedDescription)
                }
            }
        } else {
            print("Authentication Method Fallback")
            
            /**
             No identities are enrolled.
             */
            guard let error = authorizationError else {
                return
            }
            completion(false, error.localizedDescription)
        }
    }
    
    public class func saveCredential(userId: String, userEmail: String, userMobile: String, userName: String, password: String, biometricStatus: Bool){
        let appName = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        SAMKeychain.setPassword(userEmail, forService: "biometric-email", account: appName)
        SAMKeychain.setPassword(userId, forService: "biometric-id", account: appName)
        SAMKeychain.setPassword(userMobile, forService: "biometric-mobile", account: appName)
        SAMKeychain.setPassword(userName, forService: "biometric-name", account: appName)
        SAMKeychain.setPassword(password, forService: "biometric-password", account: appName)
        if biometricStatus{
            SAMKeychain.setPassword("1", forService: "biometric-status", account: appName)
        }else{
            SAMKeychain.setPassword("0", forService: "biometric-status", account: appName)
        }
        
    }
    
    public class func fetchCredential()-> (String, String, String, String, String, Bool){
        let appName = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        let userEmail = SAMKeychain.password(forService: "biometric-email", account: appName) ?? ""
        let userId = SAMKeychain.password(forService: "biometric-id", account: appName) ?? ""
        let userMobile = SAMKeychain.password(forService: "biometric-mobile", account: appName) ?? ""
        let userName = SAMKeychain.password(forService: "biometric-name", account: appName) ?? ""
        let password = SAMKeychain.password(forService: "biometric-password", account: appName) ?? ""
        let biometricStatus = SAMKeychain.password(forService: "biometric-status", account: appName) ?? "0"
        var biometricStatusBool = false
        if biometricStatus == "0"{
            biometricStatusBool = false
        }else{
            biometricStatusBool = true
        }
        return (userEmail, userId, userMobile, userName, password, biometricStatusBool)
    }
}
