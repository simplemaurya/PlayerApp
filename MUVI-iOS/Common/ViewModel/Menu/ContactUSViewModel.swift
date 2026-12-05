//
//  ContactUSViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 08/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation

class ContactUSViewModel{
    
    var showAlert: ((UIAlertController) -> ())?
    var popViewController: ((Bool) -> ())?
    var makeToast: ((String) -> ())?
    
    
    func sendMessage(firstname:String, lastname:String, email:String, message:String){
        if (firstname.trimmingCharacters(in: .whitespaces).isEmpty){
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_REGISTER_FIELDS_DATA))
        }
        else if (firstname.isEmpty){
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
        }
        else if !firstname.isValidName(){
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.VAILID_NAME_HIT))
        }
        else if !lastname.isEmpty && !lastname.isValidName() {
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.VAILID_NAME_HIT))
        }
        else if email.contains(" "){
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS))
        }
        else if email.validateEmail() == false{
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS))
        }
        else if(message.isEmpty) || message == LanguageTranslation.shared.getLangString(key: LanguageKey.TEXT_MESSAGE) || message.replacingOccurrences(of: " ", with: "") == ""{
            self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.TEXT_MESSAGE))
        }
        else{
            self.submitFunc(firstname: firstname, lastname: lastname, email: email, message: message)
            
        }
    }
    
    /// submitFunc : function for Submit
    /// - Returns: Void
    func submitFunc(firstname:String, lastname:String, email:String, message:String) {
        ProgressIndicator.shared.show()
        ApiGateway.shared.contactUsCall(email: email, firstname: firstname, lastname: lastname, message: message) { (output, error) in
            
            ProgressIndicator.shared.hide()
            if output != nil {
                self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.SUCCESSFULLY_SUBMITTED))
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.popViewController?(true)
                }
            } else {
                self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
            }
        }
    }
}
