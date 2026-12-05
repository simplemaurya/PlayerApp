//
//  ForgotPasswordViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 04/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ForgotPasswordViewModel{
    
    var appToken: String = ""
    var alertUtility = AlertUtility()
    var controler = Muvi6ApiController()
    
    var showAlert: ((UIAlertController) -> ())?
    var shakeView: ((TextFields) -> ())?
    var makeToast: ((String) -> ())?
    var showSuccess: ((Bool,String) -> ())?
    
    func forgotPassword(emailText:String){
        let defaultsLang = UserDefaults.standard
        if (emailText.isEmpty)
        {
            shakeView?(.txtEmail)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_EMPTY_TEXT))
        } else {
            let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
            if self.validateEmail(trimmedEmail) {
                if Reachability.isConnectedToNetwork() == true {
                    //===============
                    ProgressIndicator.shared.show()
                    ApiGateway.shared.forgotPassword(email: emailText) { (output, message) in
                        ProgressIndicator.shared.hide()
                        if let output = output {
                            self.showSuccess?(true, message ?? "")
                        } else {
                            ///self.shakeView?(.txtEmail)
                            self.showSuccess?(false, "")
                            self.makeToast?(message ?? "")
                        }
                    }
                    
                }
                else{
                    ProgressIndicator.shared.hide()
                    let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION), preferredStyle: .alert)
                    let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
                        UIAlertAction in
                        alert.dismiss(animated: true, completion: nil)
                    }
                    alert.addAction(okAction)
                    self.showAlert?(alert)
                }
                
            }
            else{
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_DOES_NOT_EXIST))
                return
            }
        }

    }
    
    // MARK: For Validating Email
    /// - Parameter _ enteredEmail: Allows String
    /// - Returns: Bool
    func validateEmail(_ enteredEmail:String) -> Bool
    {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        return emailPredicate.evaluate(with: enteredEmail)
    }
    
    func validateToken(){
        ApiGateway.shared.validateToken { output, error in
            if let output = output {
                self.appToken = output.appToken ?? ""
                UserDefaults.standard.setValue(self.appToken, forKey: "app_token")
            }
        }
    }
    
}
