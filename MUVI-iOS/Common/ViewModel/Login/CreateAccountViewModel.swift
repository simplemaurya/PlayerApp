//
//  CreateAccountViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 03/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import Muvi6APISDK
import Alamofire


class CreateAccountViewModel{
    
    var appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var token: String = ""
    var deviceMsg: String = ""
    var getEmail: String = ""
    var getPwd: String = ""
    var getName: String = ""
    var getCountry: String = ""
    var getLang: String = ""
    var getCountryCode: String = ""
    var getMobileno: String = ""
    var referralCode: String = ""
    var mainPageComing = ""
    var timer:Timer?
    var isTokenSend:Bool = false
    var controler = Muvi6ApiController()
    var registerPassword = ""
    
    
    var showAlert: ((UIAlertController) -> ())?
    var shakeView: ((TextFields) -> ())?
    var makeToast: ((String) -> ())?
    var goToHomePage: ((_ isLoggedIn:Bool) -> ())?
    var goToPaymentPage: ((Bool) -> ())?
    var logOut: ((Bool) -> ())?
    var goToOtpPage:((Bool) -> ())?
    var goToOtpEmailPage: ((Bool) -> ())?
    var sendToPaymentViewController: ((String)-> ())?
    
    //MARK: Signin Functions
    
  func checkValidation(fullNameText: String, emailText: String, mobileText: String, passwordText: String, confirmPasswordText: String, referralCode:String = ""){
        let characterset =  CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@# $%^&*()_+-=,./<>?;':[]{}|")
        let fullName = fullNameText as NSString
        if fullNameText.isEmpty || fullNameText.replacingOccurrences(of: " ", with: "") == ""{
            shakeView?(.txtFullName)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
            return
        }
        if !(fullName.rangeOfCharacter(from: characterset.inverted).location == NSNotFound){
            shakeView?(.txtFullName)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
            
            return
        }
        if self.appD.targetName == Target.Sigma{
            if mobileText.isEmpty{
                shakeView?(.txtMobile)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_MOBILE))
                return
            }
        }
        if emailText.isEmpty {
            shakeView?(.txtEmail)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS))
            return
        }
        let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        if self.validateEmail(trimmedEmail) == false
        {
            shakeView?(.txtEmail)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_INVALID_EMAIL))
            return
        }
        if passwordText.isEmpty  {
            shakeView?(.txtPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_PASSWORD))
            return
        }
        if passwordText.length < 8  {
            shakeView?(.txtPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD_ATLEAST_6_CHAR))
            return
        }
        if confirmPasswordText.isEmpty  {
            shakeView?(.txtConfirmPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.VALID_CONFIRM_PASSWORD))
            return
        }
        if(passwordText != confirmPasswordText) {
            shakeView?(.txtPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD_DONOT_MATCH))
            return
        }
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            if let emailVerificationMandatory = UserDefaults.standard.string(forKey: UDKey.MUVI_AUTH_EMAIL_VERIFICATION) {
                if emailVerificationMandatory == "1" || self.appD.targetName == Target.Sigma{
                    self.getName = fullNameText
                    self.getEmail = emailText
                    self.registerPassword = passwordText
                    self.getMobileno = mobileText
                    self.referralCode = referralCode
                    self.sendOtpForEmail(fullName: fullNameText, emailId: emailText)
                } else {
                    self.registerUser(fullName: fullNameText, email: emailText, mobile: mobileText, password: passwordText,referralCode: referralCode)
                }
            } else {
                self.registerUser(fullName: fullNameText, email: emailText, mobile: mobileText, password: passwordText,referralCode: referralCode)
            }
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
    
    //MARK: - Send OTP for Email
    func sendOtpForEmail(fullName: String, emailId: String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.sendOtp(emailId: emailId,username: fullName, mobileNumber: "", requestEventType: "registration") { output, error in
            if let error = error {
                ProgressIndicator.shared.hide()
                self.makeToast?( error.errorDescription)
            } else {
                ProgressIndicator.shared.hide()
                self.goToOtpEmailPage?(true)
            }
        }
    }
    
    func checkValidationforOtp(fullNameText: String, emailText: String,countryCodeText:String, mobileText: String, referralCode:String = ""){
        guard !fullNameText.isEmpty else {
            shakeView?(.txtFullName)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
            return
        }
        
        let characterset = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@#$%^&*()_+-=,./<>?;':[]{}|")
        let fullName = fullNameText as NSString
        guard fullName.rangeOfCharacter(from: characterset.inverted).location == NSNotFound else {
            shakeView?(.txtFullName)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
            return
        }
        
        if !emailText.isEmpty {
            let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard validateEmail(trimmedEmail) else {
                shakeView?(.txtEmail)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_INVALID_EMAIL))
                return
            }
            self.getEmail = emailText
        }
        
        let isEmailEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL) == "1"
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
        let isEmailMobMandatory = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL_MANDATORY) == "1"
        
        if isEmailEnabled || isEmailMobMandatory {
            guard !emailText.isEmpty else {
                shakeView?(.txtEmail)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS))
                return
            }
        }
        
        if isMobileEnabled {
            guard countryCodeText != "+" else {
                shakeView?(.txtCountryCode)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_COUNTRY_CODE))
                return
            }
            guard !mobileText.isEmpty else {
                shakeView?(.txtMobile)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_MOBILE))
                return
            }
            let mobileno = countryCodeText + " " + mobileText
            let trimmedMobile = mobileText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard isValidPhone(phone: trimmedMobile) else {
                shakeView?(.txtMobile)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_INVALID_PHONE))
                return
            }
            
            guard Reachability.isConnectedToNetwork() else {
                showAlertWithMessage(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION))
                return
            }
            ProgressIndicator.shared.show()
            self.getCountryCode = countryCodeText
            self.getMobileno = mobileText
            self.getName = fullNameText
            self.referralCode = referralCode
            self.sendOtp(fullName: fullNameText, mobileNo: self.getCountryCode + self.getMobileno)
            return
        } else {
            guard Reachability.isConnectedToNetwork() else {
                showAlertWithMessage(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION))
                return
            }
            ProgressIndicator.shared.show()
            self.getName = fullNameText
            self.getEmail = emailText
            self.sendOtpForEmail(fullName: fullNameText, emailId: emailText)
        }
    }
    
    func showAlertWithMessage(_ message: String) {
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default) { _ in
            alert.dismiss(animated: true, completion: nil)
        }
        alert.addAction(okAction)
        self.showAlert?(alert)
        ProgressIndicator.shared.hide()
    }
    
    // MARK: For Validating Mobile No
    func isValidPhone(phone: String) -> Bool {
        if phone.count >= 5 && phone.count <= 15{
            return true
        }else{
            return false
        }
//            let phoneRegex = "^[0-9+]{0,1}+[0-9]{11,16}$"
//            let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
//            return phoneTest.evaluate(with: phone)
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
    
    func sendOtp(fullName:String,mobileNo:String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.sendOtp(mobileNumber: mobileNo.trimmingCharacters(in: .whitespacesAndNewlines), requestEventType: "registration") { output, error in
            if let error = error {
                ProgressIndicator.shared.hide()
                self.makeToast?( error.errorDescription)
            }else{
                ProgressIndicator.shared.hide()
                self.goToOtpPage?(true)
            }
        }
    }
    /// registerUser : Function for Registering New User
    /// - Returns: Void
  func registerUser(fullName: String, email: String, mobile: String, password: String, referralCode: String = ""){
        
        self.getEmail = email
        self.getPwd = password
        self.getName = fullName
        self.getCountry = "IN"
        self.getLang = "en"
        self.referralCode = referralCode
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
        
        ProgressIndicator.shared.show()
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        
        ApiGateway.shared.registerUser(fullName: fullName, email: email, mobile: mobile, password: password,referralCode: referralCode) { (output, error) in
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
                if UserDefaults.standard.value(forKey: "biometricEnabled") != nil && BiometricAuthentication.isAvailable{
                    if self.appD.targetName == Target.Sigma{
                        UserDefaults.standard.set(false, forKey: "biometricEnabled")
                        self.afterSignup()
                    }else{
                        self.customUserConsentPopup(password: password)
                    }
                }else{
                    if BiometricAuthentication.isAvailable{
                        self.showBiomtericPopup(password: password)
                    }
                    else{
                        self.afterSignup()
                    }
                }
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
                PushNotification.shared.updateFcmToken()
            }
        }
        
    }
    
    func customUserConsentPopup(password:String){
        let appName = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        let alertTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.DO_YOU_WANT_TO_ALLOW) + " \"" + appName + "\" " + LanguageTranslation.shared.getLangString(key: LanguageKey.TO_USE_FACE_ID)
        let alert = UIAlertController(title: alertTitle, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_APP_NEEDS_FACE_ID), preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
            self.showBiomtericPopup(password: password)
        }
        let cancelAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DONT_ALLLOW), style: .cancel) {
            UIAlertAction in
            self.afterSignup()
            UserDefaults.standard.set(false, forKey: "biometricEnabled")
            alert.dismiss(animated: true, completion: nil)
        }
        alert.addAction(cancelAction)
        alert.addAction(okAction)
        self.showAlert?(alert)
   }
    
    func showBiomtericPopup(password:String){
        if self.appD.pictureInPictureController != nil {
          if self.appD.pictureInPictureController.isPictureInPictureActive {
            self.appD.stopPIP = true
            self.appD.pictureInPictureController.stopPictureInPicture()
          }
        }
        BiometricAuthentication.authenticate(message: LanguageTranslation.shared.getLangString(key: LanguageKey.USE_YOUR_BIOMETRIC_CREDENTIALS_FOR_EASY_AND_QUICK_ACCESS_TO_THE_APPLICATION), fallBackTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTINUE_WITHOUT_ACTIVATION)){ (succeeded, message) in
            DispatchQueue.main.async {
                if succeeded{
                    UserDefaults.standard.set(true, forKey: "biometricEnabled")
                    let email = UserDefaults.standard.string(forKey: "registeredemail") ?? ""
                    let userId = UserDefaults.standard.string(forKey: "id") ?? ""
                    let userMobile = UserDefaults.standard.string(forKey: UDKey.MOBILE_NO) ?? ""
                    let userName = UserDefaults.standard.string(forKey: UDKey.DISPLAY_NAME) ?? ""
                    BiometricAuthentication.saveCredential(userId: userId, userEmail: email,userMobile: userMobile, userName: userName, password: password, biometricStatus: true)
                }else{
                    UserDefaults.standard.set(false, forKey: "biometricEnabled")
                }
                self.afterSignup()
                UserDefaults.standard.synchronize()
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
    
    /// Handles the post-signup flow based on the user's entry point
    /// and the application's subscription/payment configuration.
    func afterSignup() {
        
        // Stop any currently playing audio and clear the playback queue.
        if AudioPlayerManager.shared.isPlaying() {
            AudioPlayerManager.shared.stop(clearQueue: true)
        }
        
        // Stop Picture-in-Picture mode if it is currently active.
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        
        // Get the configured payment integration phase.
        let payment_intigration_phase = UserDefaults.standard.string(
            forKey: "payment_intigration_phase"
        )
        
        // Handle signup initiated from the splash screen or main page.
        if self.mainPageComing == "fromSplash" || self.mainPageComing == "mainPage" {
            
            // Navigate directly to the home page when registration
            // was initiated from the Settings screen.
            if self.appD.fromSettingToRegister == true {
                self.appD.fromSettingToRegister = false
                self.goToHomePage?(true)
            } else {
                // Fetch the user's purchase/subscription details.
                self.getPurchaseDetailsSubscription()
            }
            
        } else {
            
            // Redirect to the payment page for payment integration phase 1.
            if payment_intigration_phase == "1" {
                goToPaymentPage?(true)
            } else {
                
                // Fetch subscription plans when subscriptions are enabled;
                // otherwise, navigate directly to the home page.
                if UDConstant.getBoolFromDefaults(key: UDKey.IS_SUBSCRIPTION_ENABLED) {
                    getSubscriptionDetails()
                } else {
                    goToHomePage?(true)
                }
            }
        }
    }
    
    /// Fetches the available subscription plans for the user's country.
    ///
    /// - Parameter isComingFromRestore: Indicates whether the request is triggered
    ///   from the restore-purchase flow. When `true`, navigation to the payment
    ///   screen is skipped.
    func getSubscriptionDetails(isComingFromRestore: Bool = false) {
        
        // Show loader while fetching subscription plans.
        ProgressIndicator.shared.show()
        
        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
                ProgressIndicator.shared.hide()
                if let output = output {
                    // Clear previously stored subscription plans and external IDs.
                    self.appD.subscriptionPlans.removeAll()
                    SubscriptionService.shared.externalIds.removeAll()
                    
                    // Convert the API response into the application's plan model.
                    let currentPlan = output.subscriptionPlans?
                        .subscriptionPlansList?
                        .map {
                            PlanListModel(planList: $0)
                        }
                    
                    // Store the latest subscription plans.
                    self.appD.subscriptionPlans.append(
                        contentsOf: currentPlan ?? []
                    )
                    
                    // Extract external plan IDs used for subscription processing.
                    let externalIds = output.subscriptionPlans?
                        .subscriptionPlansList?
                        .compactMap {
                            $0.externalPlanId
                        }
                    
                    // Store the available external plan IDs.
                    if externalIds != nil {
                        SubscriptionService.shared.externalIds = externalIds ?? []
                    } else {
                        SubscriptionService.shared.externalIds = []
                    }
                    
                    // Navigate to the payment flow only for a new subscription,
                    // not when restoring an existing purchase.
                    if isComingFromRestore == false {
                        //self.appD.fromMyPlan = true
                        self.sendToPaymentViewController?("registration")
                    }
                    
                } else if let _ = error {
                    self.goToHomePage?(true)
                }
            }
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
    
    
    //title:String, desc:String,code:Int
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription(){
        //self.activityIndicator.startAnimating()
        
        let parameters = ["authToken": (self.appD.authToken),"device_type":"3"]
         let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        Alamofire.request((self.appD.appBaseUrl) + "getStudioPlanLists", method: .get, parameters: parameters)
            
            .responseJSON { response in
                //debugPrint(response)
                //self.writeBBTokenFile()
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as! NSDictionary
                    print("BBMarlin\(dictionary)")
                    self.appD.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                    // self.activityIndicator.stopAnimating()
                    if dictionary["code"] as? Int == 200{
                        ProgressIndicator.shared.hide()
                        print("Status code:200")
                        if let c = dictionary["plans"] as? NSArray{
                            
                            self.appD.price_array = [String]()
                            self.appD.name_array = [String]()
                            self.appD.description_array = [String]()
                            self.appD.planId_array = [String]()
                            self.appD.currency_array = [String]()
                            self.appD.trial_array = [String]()
                            self.appD.subscriptionPlans.removeAll()
                            let myBoard: NSArray = c
                            if myBoard.count > 0{
                                for i in 0..<myBoard.count {
                                    let myResolutions = myBoard.object(at: i) as! NSDictionary
                                    if let c = myResolutions["price"] as? String{
                                        
                                        let currency = myResolutions["currency"] as? NSDictionary ?? NSDictionary()
                                        /*
                                         "currency": {
                                         "id": "68",
                                         "country_code": "IN",
                                         "code": "INR",
                                         "title": "Indian Rupee",
                                         "symbol": "₹",
                                         "iso_num": "356",
                                         "is_zero_decimal": "0"
                                         }
                                         */
                                        self.appD.price_array.append((myResolutions["price"] as? String)!)
                                        self.appD.name_array.append((myResolutions["name"] as? String)!)
                                        self.appD.description_array.append((myResolutions["short_desc"]
                                            as? String)!)
                                        self.appD.planId_array.append((myResolutions["unique_id"] as? String)!)
                                        self.appD.duration_array.append((myResolutions["frequency"] as? String)! + " " + (myResolutions["recurrence"] as? String)!)
                                        let currentPlan = PlanListModel(id: myResolutions["id"] as? String ?? "",price: myResolutions["price"] as? String ?? "", name: myResolutions["name"] as? String ?? "", short_desc: myResolutions["short_desc"] as? String ?? "", unique_id: myResolutions["unique_id"] as? String ?? "", frequency: (myResolutions["frequency"] as? String ?? ""), recurrence: (myResolutions["recurrence"] as? String ?? ""), symbol: (currency["symbol"] as? String ?? ""), trial_recurrence: (myResolutions["trial_recurrence"] as? String ?? ""), trial_period: (myResolutions["trial_period"] as? String ?? ""), isSelected: (myResolutions["id"] as? String ?? "" == myResolutions["default_plan"] as? String ?? ""),externalProductId:myResolutions["external_product_id"] as? String ?? "",currency_id:(currency["id"] as? String ?? ""))
                                        self.appD.subscriptionPlans.append(currentPlan)
                                    }
                                    else{
                                        
                                        
                                    }
                                    
                                }
                                
                                if self.mainPageComing == "fromSplash" || self.mainPageComing == "mainPage" {
                                    if(targetName == "Sapphire" || targetName == "BeisbolPlay" || targetName == "The ON! Channel" || targetName == "Sango TV" || targetName == "Gabe") || targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud"{
                                        self.goToPaymentPage?(true)
                                    }
                                    else{
                                        self.goToHomePage?(true)
                                    }
                                }
                            }
                            
                        }
                        else{
                           self.goToHomePage?(true)
                        }
                    }
                    else{
                        self.appD.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                        self.goToHomePage?(true)
                    }
                    
                }else{
                   self.goToHomePage?(true)
                }
        }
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
