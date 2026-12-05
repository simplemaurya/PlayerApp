//
//  PhoenixProfileTableviewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 25/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixProfileTableviewCell: UITableViewCell {

    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblPlan: UILabel!
    @IBOutlet weak var lblShortDesc: UILabel!
    @IBOutlet weak var lblBilling: UILabel!
    @IBOutlet weak var lblBillingDate: UILabel!
    @IBOutlet weak var btnExpand: UIButton!
    @IBOutlet weak var btnSwitch: UISwitch!
    @IBOutlet weak var billingStackView: UIStackView!

    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var menuTitle: String! {
        didSet {
            if menuTitle == LanguageTranslation.shared.getLangString(key: LanguageKey.BIOMETRICS) {
                btnSwitch.isHidden = false
                btnExpand.isHidden = true
                updateBiometricStatus()
            }
            else{
                btnSwitch.isHidden = true
                btnExpand.isHidden = false
            }
            if menuTitle == LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_ACCOUNT){
                self.lblTitle.setLabelDefaultProperty(text: self.menuTitle ?? "",font: UIFont.lblBold().withSize(16),textColor: UIColor(red: 255.0/255.0, green: 80.0/255.0, blue: 80.0/255.0, alpha: 1.0),textAlignment: .left)
                self.btnExpand.tintColor = UIColor(red: 255.0/255.0, green: 80.0/255.0, blue: 80.0/255.0, alpha: 1.0)
            }else{
                self.lblTitle.setLabelDefaultProperty(text: self.menuTitle ?? "",font: UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
                self.btnExpand.tintColor = UIColor.textColor()
            }
        }
    }
    
    var menuDescription: String! {
        didSet {
            if menuDescription == LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_ACCOUNT_SUBTEXT){
                self.lblShortDesc.setLabelDefaultProperty(text: self.menuDescription ?? "",font: UIFont.normalText().withSize(13),textColor: UIColor(red: 255.0/255.0, green: 80.0/255.0, blue: 80.0/255.0, alpha:0.6),textAlignment: .left)
            }else{
                self.lblShortDesc.setLabelDefaultProperty(text: self.menuDescription ?? "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
            }
            
            lblBilling.setLabelDefaultProperty(text:"\(LanguageTranslation.shared.getLangString(key: LanguageKey.NEXT_BILL_DATE))",font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.backgroundColor = UIColor.appbackgroundColor()
        
        //Lbl Title
        lblTitle.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION)
        lblTitle.font = UIFont.lblBold().withSize(16)
        lblTitle.textColor = UIColor.textColor()
        lblTitle.textAlignment = .left
       
        lblPlan.font = UIFont.lblBold().withSize(10)
        lblPlan.textColor = UIColor.textColor()
        lblPlan.backgroundColor = UIColor.buttonColor()
        lblPlan.textAlignment = .left
        
        lblPlan.layer.masksToBounds = true
        
        lblShortDesc.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_YOUR_SUBSCRIPTION),font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        
        lblBilling.setLabelDefaultProperty(text:"\(LanguageTranslation.shared.getLangString(key: LanguageKey.NEXT_BILL_DATE))",font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        
        lblBillingDate.font = UIFont.lblBold().withSize(12)
        lblBillingDate.textColor = UIColor.buttonColor()
        lblBillingDate.textAlignment = .left
        
        btnExpand.tintColor = UIColor.textColor()
        btnSwitch.onTintColor = UIColor.buttonColor()
        btnSwitch.tintColor = UIColor.descriptionTextColor()
        btnSwitch.thumbTintColor = UIColor.textColor()
        
        NotificationCenter.default.addObserver(self, selector: #selector(updateBiometricStatus), name:Notification.Name(rawValue: "updateBiometric"), object: nil)
        
    }

    @objc func updateBiometricStatus(){
        BiometricAuthentication.isBiometricAvailable { succeeded, msg in
            if succeeded{
                if UserDefaults.standard.bool(forKey: "biometricEnabled"){
                    self.btnSwitch.isOn = true
                }else{
                    UserDefaults.standard.set(false, forKey: "biometricEnabled")
                    self.btnSwitch.isOn = false
                }
            }else{
                UserDefaults.standard.set(false, forKey: "biometricEnabled")
                self.btnSwitch.isOn = false
            }
        }
    }
    
    @IBAction func switchTapped(_ sender: UISwitch) {
        if menuTitle == LanguageTranslation.shared.getLangString(key: LanguageKey.BIOMETRICS){
            BiometricAuthentication.isBiometricAvailable { succeeded, msg in
                if succeeded{
                    BiometricAuthentication.authenticate(message: LanguageTranslation.shared.getLangString(key: LanguageKey.USE_YOUR_BIOMETRIC_CREDENTIALS_FOR_EASY_AND_QUICK_ACCESS_TO_THE_APPLICATION), fallBackTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTINUE_WITHOUT_ACTIVATION)){ (succeeded, message) in
                        DispatchQueue.main.async {
                            if succeeded{
                                if sender.isOn{
                                    UserDefaults.standard.set(true, forKey: "biometricEnabled")
                                    let email = UserDefaults.standard.string(forKey: "registeredemail") ?? ""
                                    let userId = UserDefaults.standard.string(forKey: "id") ?? ""
                                    let userMobile = UserDefaults.standard.string(forKey: UDKey.MOBILE_NO) ?? ""
                                    let userName = UserDefaults.standard.string(forKey: UDKey.DISPLAY_NAME) ?? ""
                                    let password = UserDefaults.standard.string(forKey: UDKey.PASSWORD) ?? ""
                                    BiometricAuthentication.saveCredential(userId: userId, userEmail: email,userMobile: userMobile, userName: userName, password: password, biometricStatus: true)
                                }else{
                                    UserDefaults.standard.set(false, forKey: "biometricEnabled")
                                }
                            }else{
                                sender.isOn = !sender.isOn
                            }
                            UserDefaults.standard.synchronize()
                        }
                    }
                }else{
                    sender.isOn = !sender.isOn
                    UserDefaults.standard.set(false, forKey: "biometricEnabled")
                    self.appd.window?.makeToast(message: msg , backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
            }
            //        if sender.isOn{
            //
            //        }else{
            //            UserDefaults.standard.set(false, forKey: "biometricEnabled")
            //        }
        }
    }
    
}
