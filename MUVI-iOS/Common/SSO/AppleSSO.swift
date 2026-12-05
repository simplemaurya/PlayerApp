//
//  AppleSSO.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 18/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import AuthenticationServices
import CryptoKit
import FirebaseAuth


@available(iOS 13.0, *)
extension LoginViewModel : ASAuthorizationControllerDelegate,ASAuthorizationControllerPresentationContextProviding {
    
     func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError(
                "Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)"
            )
        }
        let charset: [Character] =
        Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        
        let nonce = randomBytes.map { byte in
            charset[Int(byte) % charset.count]
        }
        
        return String(nonce)
    }
    
    @available(iOS 13, *)
     func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap {
            String(format: "%02x", $0)
        }.joined()
        
        return hashString
    }
    
    @available(iOS 13, *)
    func signInWithApple() {
        ProgressIndicator.shared.show()
        let nonce = randomNonceString()
        currentNonce = nonce
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return   ASPresentationAnchor()
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            guard let nonce = currentNonce else {
                ProgressIndicator.shared.hide()
                self.makeToast?("Invalid state: A login callback was received, but no login request was sent.")
                return
            }
            guard let appleIDToken = appleIDCredential.identityToken else {
                ProgressIndicator.shared.hide()
                self.makeToast?("Unable to fetch identity token")
                return
            }
            guard let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
                ProgressIndicator.shared.hide()
                self.makeToast?("Unable to serialize token string from data: \(appleIDToken.debugDescription)")
                return
            }
            let credential = OAuthProvider.appleCredential(withIDToken: idTokenString,
                                                           rawNonce: nonce,
                                                           fullName: appleIDCredential.fullName)
            Auth.auth().signIn(with: credential) { (authResult, error) in
                ProgressIndicator.shared.hide()
                if let  err = error {
                    self.makeToast?(err.localizedDescription)
                    return
                }
                else{
                    self.signInWithSSOCreadentials(emailText: authResult?.user.email ?? "", name: authResult?.user.displayName ?? "", mobileText: "", SSO: "Apple SSO")
                }
            }
            
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        ProgressIndicator.shared.hide()
        if let authError = error as? ASAuthorizationError{
        switch authError.code{
        case .canceled :
          print("User canceled the Sign in with Apple request.")
          self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.SIGN_IN_WITH_APPLE_WAS_CLOSED))
        case .unknown:
          print("Unknown error occurred.")
        case .notHandled:
          print("Authorization not handled.")
        case .failed:
          print("Authorization failed.")
        case .invalidResponse:
          print("Invalid response.")
        case .notInteractive:
          print("Not interactive.")
        case .matchedExcludedCredential:
          print("Matched Excluded Credential")
        case .credentialImport:
          print("Credential Import")
        case .credentialExport:
          print("Credential Export")
        @unknown default:
          print("A new error occurred: \(authError.localizedDescription)")
        }
        
      }
    }
    
}
