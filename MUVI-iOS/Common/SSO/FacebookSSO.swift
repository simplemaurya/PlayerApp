//
//  FacebookSSO.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 22/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import FirebaseAuth
import FBSDKLoginKit


extension LoginViewModel{
  
    
    @available(iOS 13, *)
    func signInWithFacebook(vc : UIViewController, isGuest: Bool = false){
        ProgressIndicator.shared.show()
        self.fetchUserData(vc: vc, isGuest: isGuest)
    }
    
    func signOut(){
        LoginManager().logOut()
    }
    
    func fetchUserData(vc : UIViewController, isGuest: Bool = false) {
        var loginManager = LoginManager()
        loginManager.logOut()
        loginManager.logIn(permissions: ["public_profile", "email"], from: vc) { result,error  in
            ProgressIndicator.shared.hide()
            if let err = error{
                self.makeToast?("Error fetching user data: \(err.localizedDescription)")
            }
            else if let result = result, !result.isCancelled {
                let graphRequest = GraphRequest(graphPath: "me", parameters: ["fields": "name,email"])
                ProgressIndicator.shared.show()
                graphRequest.start { connection, result, error in
                    if let error = error {
                        self.makeToast?("Error fetching user data: \(error.localizedDescription)")
                        return
                    }
                    if let userData = result as? [String: Any] {
                        if let name = userData["name"] as? String, let email = userData["email"] as? String {
                            print("Name: \(name)")
                            print("Email: \(email)")
                            if isGuest {
                                UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: name)
                                UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: email)
                                self.goToHomePage?(true)
                                return
                            }
                            self.signInWithSSOCreadentials(emailText: email, name: name, mobileText: "", SSO: "Facebook SSO")
                        } else {
                            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.FACEBOOK_EMAIL_ERROR))
                        }
                    }
                    else {
                        self.makeToast?("Invalid user data format.")
                    }
                    ProgressIndicator.shared.hide()
                }
                
            }
        }
        
    }
}
