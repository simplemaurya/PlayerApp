//
//  LoginViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 28/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import Firebase
import FirebaseAuth
import FirebaseCore
import GoogleSignIn
//import FirebaseInstanceID
import FirebaseMessaging


class LoginViewModel : NSObject{

    
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var destination = ""
    var token: String = ""
    var deviceMsg: String = ""
    var getCountryCode = ""
    var getMobileno = ""
    var objectC = Controller()
    var currentNonce: String?
    var showAlert: ((UIAlertController) -> ())?
    var shakeView: ((TextFields) -> ())?
    var makeToast: ((String) -> ())?
    var goToHomePage: ((_ isLoggedIn:Bool) -> ())?
    
    var goToOtpPage:((Bool) -> ())?
    
    //MARK: Signin Functions
    
    func checkValidation(emailText:String,passwordText:String){
        if emailText.isEmpty  {
            shakeView?(.txtEmail)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS))
            return
        }
        let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !self.validateEmail(trimmedEmail) {
            shakeView?(.txtEmail)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_INVALID_EMAIL))
            return
        }
        if passwordText.isEmpty  {
            shakeView?(.txtPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD))
            return
        }
        else
        {
            signIn(emailText: emailText, passwordText: passwordText)
        }

    }
    
    func checkValidationForOtp(countryCodeText:String,mobileText:String){
        if countryCodeText == "+"  {
            shakeView?(.txtCountryCode)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_COUNTRY_CODE))
            return
        }
        if mobileText.isEmpty  {
            shakeView?(.txtMobile)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_MOBILE))
            return
        }
        let mobileno = countryCodeText + " " + mobileText
        let trimmedMobile = mobileText.trimmingCharacters(in: .whitespacesAndNewlines)
        if self.isValidPhone(phone: trimmedMobile) == false
        {
            shakeView?(.txtMobile)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_INVALID_PHONE))
            return
        }
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            self.getCountryCode = countryCodeText
            self.getMobileno = mobileText
            self.sendOtp(mobileNo:  self.getCountryCode + self.getMobileno)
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
    
    func sendOtp(mobileNo:String){
        ProgressIndicator.shared.show()
        ApiGateway.shared.sendOtp(mobileNumber: mobileNo.trimmingCharacters(in: .whitespacesAndNewlines), requestEventType: "login") { output, error in
            if let error = error {
                ProgressIndicator.shared.hide()
                self.makeToast?( error.errorDescription)
            }else{
                ProgressIndicator.shared.hide()
                self.goToOtpPage?(true)
            }
        }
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
    
    func customUserConsentPopup(){
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.VERIFY_ITS_YOU), message: LanguageTranslation.shared.getLangString(key: LanguageKey.SCAN_YOUR_FACE_ID), preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
            DispatchQueue.main.async {
                self.destroyAudioVideo()
            }
            self.functionCallForBioMetricAuthentication()
        }
        let cancelAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DONT_ALLLOW), style: .cancel) {
            UIAlertAction in
            alert.dismiss(animated: true, completion: nil)
        }
        alert.addAction(cancelAction)
        alert.addAction(okAction)
        self.showAlert?(alert)
    }
    
    func functionCallForBioMetricAuthentication(){
        let (biometricEmail, biometricId, biometricMobile, biometricName, password, biometricStatus) = BiometricAuthentication.fetchCredential()
        if BiometricAuthentication.isAvailable && biometricStatus && UserDefaults.standard.bool(forKey: "biometricEnabled"){
            BiometricAuthentication.authenticate(message: LanguageTranslation.shared.getLangString(key: LanguageKey.USE_YOUR_BIOMETRIC_CREDENTIALS_FOR_EASY_AND_QUICK_ACCESS_TO_THE_APPLICATION), fallBackTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTINUE_WITHOUT_ACTIVATION)) { (success, message) in
                if success{
                    print("Bio Credential", biometricEmail, biometricId)
                    self.signIn(emailText: biometricEmail, passwordText: password,mobileText: biometricMobile)
//                    UserDefaults.standard.set("YES", forKey: "Keylogin")
//                    UserDefaults.standard.set(biometricEmail, forKey: "registeredemail")
//                    UserDefaults.standard.set(biometricId, forKey: "id")
//                    UserDefaults.standard.set(biometricMobile, forKey: UDKey.MOBILE_NO)
//                    UserDefaults.standard.set(biometricName, forKey: UDKey.DISPLAY_NAME)
//                    UserDefaults.standard.set(true, forKey: "biometricEnabled")
//                    UserDefaults.standard.synchronize()
//                  //  self.makeToast?(message)
//                    self.afterLogin()
//                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
                }
            }
        }
    }
    
    //MARK: API calls - Login
    
    func signIn(emailText:String, passwordText:String,mobileText:String = ""){
            if Reachability.isConnectedToNetwork() == true {
                ProgressIndicator.shared.show()
                let deviceID = getUniqueDeviceIdentifierAsString()
                ApiGateway.shared.loginUser(email: emailText, password: passwordText.replacingOccurrences(of: " ", with: "%20"), mobileNo: mobileText, deviceId: deviceID, fcmToken: token) { (output, error) in
                    if output != nil {
                        ProgressIndicator.shared.hide()
                        self.afterLogin()
                        self.getUserDetails()
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
                        DispatchQueue.main.async {
                            PushNotification.shared.updateFcmToken()
                        }
                    } else {
                        ProgressIndicator.shared.hide()
                        self.makeToast?(error?.errorDescription ?? "")
                    }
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
    
    //MARK: - Get Profile Details
    func getUserDetails(){
        ApiGateway.shared.getUserDetails { output, error in
            if let output = output {
                if let name = output.data?.getUserDetails?.first?.name{
                    UDConstant.defaults.set(name, forKey: UDKey.DISPLAY_NAME)
                    print(name)
                }
                if let profileImage = output.data?.getUserDetails?.first?.profileImageUrl{
                    if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) != "1") {
                        UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: profileImage.contains("/no-image.") ? "" : profileImage)
                    }
                }
            } else {
                print(error?.localizedDescription ?? "")
            }
        }
    }
    
    //MARK: Check Device : device mngmnt
    /// - Returns: Void
    func checkDevice(tokenString:String){
        //var device_info = UIDevice.current.name
        let systemVersion = UIDevice.current.systemVersion
        let modelName = UIDevice.current.name
        
        let defaults = UserDefaults.standard
        let useridnew = defaults.string(forKey: "id")
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        let device_info = modelName + "," + "iOS Version " + systemVersion
        
        print(device_info)
       if let token = Messaging.messaging().fcmToken {
          self.token = token
       }
        
        //========
        let checkDeviceInput = AddDeviceInput.init(token: ":app_token", userUuid: useridnew!, deviceIdentifierNumber: modelName, fcmToken: self.token, deviceType: "2", deviceInfo: device_info, languageCode: LanguageTranslation.shared.getLangCode(), countryCode: "IN", outputString: DataModel.addDevice)
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        ApiGateway.shared.addDevice(input: checkDeviceInput) { output, error in
            if let output = output {
                self.deviceMsg = output.message ?? ""
                
                defaults.setValue("false", forKey: "FacebookLoginSuccess")
                defaults.synchronize()
                UserDefaults.standard.removeObject(forKey: "Keylogin")
                UserDefaults.standard.removeObject(forKey: "id")
                UserDefaults.standard.removeObject(forKey: "registeredemail")
                UserDefaults.standard.removeObject(forKey: "subscribed")
                UserDefaults.standard.removeObject(forKey: "loginDate")
                self.logout()
            } else if let error = error {
                ProgressIndicator.shared.hide()
                if error.errorDescription == "notloggedin"{
                    
                    UserDefaults.standard.removeObject(forKey: "Keylogin")
                    UserDefaults.standard.removeObject(forKey: "id")
                    UserDefaults.standard.removeObject(forKey: "registeredemail")
                    UserDefaults.standard.removeObject(forKey: "subscribed")
                    UserDefaults.standard.removeObject(forKey: "loginDate")
                    self.logout()
                }
            }
        }
        
    }
    
    /// logout : Logout Function
    /// - Returns: Void
    func logout()
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        print("login_history:\(String(describing: login_history_id))")
        
        self.objectC.callLogOut(["authToken": self.appd.authToken,"login_history_id":login_history_id!], url: self.appd.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            ProgressIndicator.shared.hide()
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else
                {
                    ProgressIndicator.shared.hide()
//                    self.alertUtility.showAlertDefault(vc: self, message: self.deviceMsg)
                    
                }
                
            })
        }
        
    }
    
    /// afterLogin : After Login Function
    /// - Returns: Void
    func afterLogin(){
        destroyAudioVideo()
        let signup_step = UserDefaults.standard.string(forKey: "signup_step")
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        
        if self.destination  == "FromHomePage" {
            
            self.appd.comingFromChildContent = true
            
        }else{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        }
        
        self.goToHomePage?(true)
//        self.dismiss(animated: true, completion: nil)
    }
    
    /// Stops any active audio playback and Picture-in-Picture session.
    ///
    /// This method ensures that ongoing audio playback is stopped and the
    /// playback queue is cleared. It also stops Picture-in-Picture mode
    /// if it is currently active.
    func destroyAudioVideo() {
        
        // Stop active audio playback and clear the playback queue.
        if AudioPlayerManager.shared.isPlaying() {
            AudioPlayerManager.shared.stop(clearQueue: true)
        }
        
        // Stop Picture-in-Picture mode if it is currently active.
        if let pictureInPictureController = self.appd.pictureInPictureController,
           pictureInPictureController.isPictureInPictureActive {
            self.appd.stopPIP = true
            pictureInPictureController.stopPictureInPicture()
        }
    }
    
    /// getUniqueDeviceIdentifierAsString : function for device mngmnt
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
    
    
    
  
    
    func signInWithSSOCreadentials(emailText:String,name:String,mobileText:String = "",SSO:String){
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            let deviceID = getUniqueDeviceIdentifierAsString()
            ApiGateway.shared.loginUsingSSO(email: emailText, mobileNo: mobileText, name: name, sso: SSO, deviceId: deviceID, fcmToken:token) { (output, error) in
                if output != nil {
                    ProgressIndicator.shared.hide()
                    self.afterLogin()
                    UserDefaults.standard.setValue(true, forKey: "isSSOLoggedIn")
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
                    DispatchQueue.main.async {
                        PushNotification.shared.updateFcmToken()
                    }
                } else {
                    ProgressIndicator.shared.hide()
                    if name == "" && SSO == "Apple SSO"{
                        self.makeToast?("First delete authorisation from Apple Id as you've deleted you account previously.")
                        self.deleteCurrentFirebaseUser()
                    }
                    else{
                        self.makeToast?(error?.errorDescription ?? "")
                    }
                }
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
    
    func deleteCurrentFirebaseUser(){
        let firebaseAuth = Auth.auth()
        firebaseAuth.currentUser?.delete(completion: { error in
            if let err = error {
                self.makeToast?(err.localizedDescription)
            }
            else{
                print("User deleted Successfully::::::")
            }
        })
        UserDefaults.standard.removeObject( forKey: "isSSOLoggedIn")
    }
    
}
