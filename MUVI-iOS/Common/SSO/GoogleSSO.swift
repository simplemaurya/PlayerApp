//
//  File.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 18/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Firebase
import FirebaseAuth
import GoogleSignIn

extension LoginViewModel {
    func signInUsingGoogle(_ vc : UIViewController, isGuest: Bool = false){
        if Reachability.isConnectedToNetwork() == true {
            
            guard let clientID = FirebaseApp.app()?.options.clientID else { return }
            let config = GIDConfiguration(clientID: clientID)
         
            ProgressIndicator.shared.show()
            
            GIDSignIn.sharedInstance.signIn(withPresenting: vc) { signInResult, error in
                ProgressIndicator.shared.hide()
                
                if let error = error {
                    self.makeToast?(error.localizedDescription)
                    return
                }
                
                guard let signInResult = signInResult else {
                    self.makeToast?("Google Sign-In failed")
                    return
                }
                
                let user = signInResult.user
                
                guard let idToken = user.idToken?.tokenString else {
                    self.makeToast?("Unable to fetch ID Token")
                    return
                }
                
                let accessToken = user.accessToken.tokenString
                
                let credential = GoogleAuthProvider.credential(
                    withIDToken: idToken,
                    accessToken: accessToken
                )
                
                ProgressIndicator.shared.show()
                
                Auth.auth().signIn(with: credential) { result, error in
                    ProgressIndicator.shared.hide()
                    if let err = error {
                        self.makeToast?(error?.localizedDescription ?? "")
                    }
                    else{
                        let currentUser = Auth.auth().currentUser
                        let name = currentUser?.displayName ?? ""
                        let email = currentUser?.email ?? ""
                        let profileURL = currentUser?.photoURL?.absoluteString ?? ""
                        if isGuest {
                            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: name)
                            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: email)
                            self.goToHomePage?(true)
                            return
                        }
                        UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: profileURL)
                        self.signInWithSSOCreadentials(emailText: email, name: name, mobileText: "", SSO: "Google SSO")
                        
                    }
                }
            }
            
//            GIDSignIn.sharedInstance.signIn(with: config, presenting: vc) { user, error in
//                ProgressIndicator.shared.hide()
//                guard error == nil else {
//                    self.makeToast?(error?.localizedDescription ?? "")
//                    return
//                }
//                guard let user = user
//                else {
//                    self.makeToast?(error?.localizedDescription ?? "")
//                    return
//                }
//              
//              let authentication = user.authentication
//              // Now you can access the idToken and accessToken
//              let idToken = authentication.idToken // Access the idToken
//              let accessToken = authentication.accessToken // Access the accessToken
//
//              // Use the idToken to authenticate with Firebase
//              let credential = GoogleAuthProvider.credential(withIDToken: idToken!, accessToken: accessToken)
//              
//                ProgressIndicator.shared.show()
//                Auth.auth().signIn(with: credential) { result, error in
//                    ProgressIndicator.shared.hide()
//                    if let err = error {
//                        self.makeToast?(error?.localizedDescription ?? "")
//                    }
//                    else{
//                        let currentUser = Auth.auth().currentUser
//                        let name = currentUser?.displayName ?? ""
//                        let email = currentUser?.email ?? ""
//                        self.signInWithSSOCreadentials(emailText: email, name: name, mobileText: "", SSO: "Google SSO")
//                        
//                    }
//                }
//            }
        }
        
        else{
            let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION), preferredStyle: .alert)
            let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
                UIAlertAction in
                alert.dismiss(animated: true, completion: nil)
            }
            alert.addAction(okAction)
            self.showAlert?(alert)
            ProgressIndicator.shared.hide()
        }
    }
}
