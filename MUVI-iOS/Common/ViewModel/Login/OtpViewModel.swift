//
//  OtpViewModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 13/09/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import Firebase

class OtpViewModel{
    
    var appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var token: String = ""
    var deviceMsg: String = ""
    var getEmail: String = ""
    var getPwd: String = ""
    var getName: String = ""
    var getCountry: String = ""
    var getLang: String = ""
    var getMobileno: String = ""
    var mainPageComing = ""
    var timer:Timer?
    var isTokenSend:Bool = false
    var controler = Muvi6ApiController()
    
    
    var showAlert: ((UIAlertController) -> ())?
    var shakeView: ((TextFields) -> ())?
    var makeToast: ((String) -> ())?
    var goToHomePage: ((_ isLoggedIn:Bool) -> ())?
    var goToPaymentPage: ((Bool) -> ())?
    var logOut: ((Bool) -> ())?
    var resendOtp:((Bool) -> ())?
    var validateOtp:((Bool) -> ())?
    
    func resendOtp(mobileNo:String,eventType:String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.resendOtp(mobileNumber: mobileNo,requestEventType: eventType, emailId: "", username: "") { output, error in
            if let error = error {
                ProgressIndicator.shared.hide()
                self.makeToast?( error.errorDescription)
                self.resendOtp?(false)
            }else{
                ProgressIndicator.shared.hide()
                self.resendOtp?(true)
            }
        }
    }
    
    
    func resendOtpForEmail(email: String, username: String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.resendOtp(mobileNumber: "", requestEventType: "registration", emailId: email, username: username) { (output, error) in
            if let error = error {
                ProgressIndicator.shared.hide()
                self.makeToast?(error.errorDescription)
                self.resendOtp?(false)
            }else{
                ProgressIndicator.shared.hide()
                self.resendOtp?(true)
            }
        }
    }
    
    func validateOtp(mobileNo:String,otp:String,eventType:String, username: String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.validateOtp(mobileNumber: mobileNo, emailId: "", username: username, otp: otp,requestEventType: eventType) { output, error in
            if let error = error {
                ProgressIndicator.shared.hide()
                //self.makeToast?( error.errorDescription)
                self.validateOtp?(false)
            }else{
                ProgressIndicator.shared.hide()
                self.validateOtp?(true)
            }
        }
    }
    
    
    func validateOtpForEmail(emailId: String,otp:String,eventType:String, username: String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.validateOtp(mobileNumber: "", emailId: emailId, username: username, otp: otp,requestEventType: eventType) { output, error in
            if let error = error {
                ProgressIndicator.shared.hide()
                //self.makeToast?( error.errorDescription)
                self.validateOtp?(false)
            }else{
                ProgressIndicator.shared.hide()
                self.validateOtp?(true)
            }
        }
    }
    
    
    /// registerUser : Function for Registering New User
    /// - Returns: Void
    func registerUser(fullName: String, email: String, mobile: String, password: String){
        
        self.getEmail = email
        self.getPwd = password
        self.getName = fullName
        self.getCountry = "IN"
        self.getLang = "en"
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
        
        ProgressIndicator.shared.show()
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        
      ApiGateway.shared.registerUser(fullName: fullName, email: email, mobile: mobile, password: password, referralCode: "") { (output, error) in
            if let error = error {
                if error.errorDescription == "logout" {
                    self.logOut?(true)
                } else if error.errorCode == 422 {
                    //email_exists
                    self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_EXISTS))
                    
                } else if error.errorDescription == "Authentication Failure" {
                    //error_in_registration
                    self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.AUTHENTICATION_FAILURE))
                    
                } else if error.errorCode == 202 {
                    self.showAlertForEmailVerification()
                } else {
                    ProgressIndicator.shared.hide()
                    self.makeToast?( error.errorDescription)
                }
                
            } else { // API success
                ProgressIndicator.shared.hide()
                self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
                self.appD.logout_value = false
                self.afterSignup()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
            }
        }
        
    }
    /// checkFcmToken : for token
    @objc func checkFcmToken(){
        
       if let token = Messaging.messaging().fcmToken {
          self.token = token
       }
            
            if self.isTokenSend == false{
                
                self.timer?.invalidate()
                self.isTokenSend = true
                self.registerFcmDevice()
                
            }
     
    }
    
    func afterSignup(){
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        if self.mainPageComing == "fromSplash" || self.mainPageComing == "mainPage"  {
           // if self.appD.fromSettingToRegister == true && payment_intigration_phase == "1"{
            if self.appD.fromSettingToRegister == true{
                self.appD.fromSettingToRegister = false
                self.goToHomePage?(true)
            }else{
             //   self.getPurchaseDetailsSubscription()
            }
            
        }
            
        else{
            if payment_intigration_phase == "1"{
                goToPaymentPage?(true)
            }else{
                goToHomePage?(true)
            }
           
            
//            let notificationName = Notification.Name("startPlaying")
//            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "addToPlayList"), object: nil)
//            self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)
//            })
            
        }
    }
    
    //API for Notification (register device)
    /// registerFcmDevice : API for Notification (register device)
    @objc func registerFcmDevice() {
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
      
        self.sendFcmToken(params: ["authToken": (appD.authToken),"device_id": deviceID,"device_type":"2","fcm_token":self.token,"user_id":userId], url: (self.appD.appBaseUrl) + "RegisterMyDevice") { (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                
                if(!succeeded){
                    
                    print("error in seding")
                    
                }
                else
                {
                    
                    
                    print("sucessfully sent")
                }
            })
        }
    }
    
    //var token:String = ""
    /// sendFcmToken : post token
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: _succeeded and _msg
    func sendFcmToken( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.setValue("2", forHTTPHeaderField: "device_type")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(self.token, forHTTPHeaderField: "fcm_token")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("ResponseIPP: \(String(describing: response))")
            
            guard let data = data else {
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if json != nil {
                    postCompleted(true, LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_SOMETHING_WENT_WRONG))
                }
                else {
                    postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
                }
            }
            catch {
                postCompleted(false, LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR))
            }
        })
        
        task.resume()
        
    }
    
    @objc func showAlertForEmailVerification(){
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.VERIFY), message: LanguageTranslation.shared.getLangString(key: LanguageKey.VERIFY_FROM_EMAIL), preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style:.cancel) {
            UIAlertAction in
            alertController.dismiss(animated: false, completion: nil)
        }
        alertController.addAction(okAction)
        self.showAlert?(alertController)
        
    }
    
    /// getUniqueDeviceIdentifierAsString : Function for getting DeviceUniqueId (device mngmnt)
    /// - Returns: String
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        var strApplicationUUID = ""
        if let c = SAMKeychain.password(forService: appName, account: "incoding")
        {
            strApplicationUUID = c
            return strApplicationUUID
            
        }
        else{
            strApplicationUUID = (UIDevice.current.identifierForVendor?.uuidString)!
            SAMKeychain.setPassword(strApplicationUUID, forService: appName, account: "incoding")
        }
        return strApplicationUUID
    }
}
