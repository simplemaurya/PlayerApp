//
//  AlertUtility.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 19/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit

class AlertUtility
{
    
   //var constant = Constant()
    
    func showAlertDefault(vc: UIViewController, message: String){
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
            
           // vc.dismiss(animated: true, completion: nil)
        }
        // Add the actions
        alertController.addAction(okAction)
        // Present the controller
        vc.present(alertController, animated: true, completion: nil)
    }
    
    func showAlertForDownload(vc: UIViewController, message: String){
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
            
           // vc.dismiss(animated: true, completion: nil)
        }
        // Add the actions
        alertController.addAction(okAction)
        // Present the controller
        vc.present(alertController, animated: true, completion: nil)
    }
    
    func showAlertDefaultWithDismiss(vc: UIViewController, message: String, isPushed: Bool = false){
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
            
            if isPushed {
                vc.navigationController?.popViewController(animated: true)
            } else {
                vc.dismiss(animated: true, completion: nil)
            }
        }
        // Add the actions
        alertController.addAction(okAction)
        // Present the controller
        vc.present(alertController, animated: true, completion: nil)
    }
    
    func noContentToDisplay(vc: UIViewController){
        
    }
}
