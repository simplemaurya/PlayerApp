//
//  ProfileViewModel.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 27/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import FirebaseAuth
import FBSDKLoginKit
import AuthenticationServices
import CryptoKit

class ProfileViewModel{
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    /// It is used for no internet connection
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var miniPlayerStatus = false
    var currentPassStatus = false
    var newPassStatus = false
    var confirmPassStatus = false

    //My Plan
    var myPlanViewModels = [MyPlanViewModel]()
    var loginViewModel = LoginViewModel()
    var showAlert: ((UIAlertController) -> ())?
    var showAlertWithMessage: ((String,Bool) -> ())?
    var goToHomePage: ((_ isLoggedIn:Bool) -> ())?
    var logoutSuccess: ((Bool) -> ())?
    var shakeView: ((TextFields) -> ())?
    var makeToast: ((String) -> ())?
    var noInternetView: ((Bool) -> ())?
    var reloadTableView : ((Bool)-> ())?
    var showToastWithMessage: ((String,Bool) -> ())?
    var setNotificationStatus :((Int,String)->())?
    var showTostAndGoBack: ((String,Bool) -> ())?
    var hideAudioStickyPlayerView: ((Bool)-> ())?
    var accountDeleted:((Bool) -> ())?
    var noInternet : ((Bool)-> ())?
    var navigateToEditProfile: ((Bool)-> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var setProfileImage : ((String) -> ())?

    //MARK: - Log Out
    func logOut(){
            let actionSheetController: UIAlertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.SIGN_OUT_WARNING), preferredStyle: .alert)
            
            //Create and add the Cancel action
            let cancelAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel) { action -> Void in
                //Do some stuff
            }
            actionSheetController.addAction(cancelAction)
            
            let nextAction: UIAlertAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.LOGOUT), style: .default) { action -> Void in
                var isInternetAvailable = false
                isInternetAvailable = Reachability.isConnectedToNetwork()
                if isInternetAvailable == true {
                    self.logoutAction()
                }
            }
            let loginManager = LoginManager()
            loginManager.logOut()

            actionSheetController.addAction(nextAction)
            self.showAlert?(actionSheetController)
        
            return
    }
    
    func removeDefaultValue(){
        UserDefaults.standard.removeObject(forKey: UDKey.MOBILE_NO)
        UserDefaults.standard.removeObject(forKey: "Keylogin")
        UserDefaults.standard.removeObject(forKey: "id")
        UserDefaults.standard.removeObject(forKey: "registeredemail")
        UserDefaults.standard.removeObject(forKey: "subscribed")
        UserDefaults.standard.removeObject(forKey: "loginDate")
        UserDefaults.standard.removeObject(forKey: "jwtToken")
        UserDefaults.standard.removeObject(forKey: "refreshToken")
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        UserDefaults.standard.removeObject(forKey: "currentActivePlan")
        UserDefaults.standard.removeObject(forKey: "currentNextBillingDate")
        UserDefaults.standard.removeObject(forKey: "currentPlanStatus")
        UserDefaults.standard.removeObject(forKey: "currentIsFreePlan")
        
        self.appD.subscriptionPlans.removeAll()
        self.appD.subscribedPPVPlans.removeAll()
        self.appD.unsubscribedPPVPlans.removeAll()
        
        UserDefaults.standard.synchronize()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"loginFirstTime"), object: self, userInfo: ["data" : true])
    }
    //MARK: - Logout Action
    func logoutAction(isLogout: Bool = true) {
        ApiGateway.shared.logoutUser { result, error in
            
            // Remove ad policy rule
            UserDefaults.standard.set("", forKey: UDKey.AD_POLICY)
            
            // Stop any currently playing audio and clear the playback queue.
            if AudioPlayerManager.shared.isPlaying() {
                AudioPlayerManager.shared.stop(clearQueue: true)
            }
            
            // Tear down video playback immediately. Waiting for the guest-token
            // request would allow PiP to keep playing after the session is invalid.
            ContentSupport.shared.closeVideoPlayer()

            ContentDetailsEntity.deleteInvalidData()
            self.removeDefaultValue()
            
            SubscriptionService.shared.activePlanInfo = nil

            UDConstant.setStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN, value: "")
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: "")
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: "")
            UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: "")
            if Target.targetName == Target.MUVI_ONYX{
                self.callForOnyxAccessToken()
            }else{
                self.callforAcessToken(isLogout: isLogout)
            }
            self.logoutSSOLogin(false)
            self.logoutSuccess?(true)

        }
    }
    
    func deleteAccount(){
        self.logoutSSOLogin(true)
        self.showActivityIndicator?(true)
        ApiGateway.shared.deleteUser { output, error in
            DispatchQueue.main.async {
                if let output = output {
                  self.showActivityIndicator?(false)
                    ContentDetailsEntity.deleteInvalidData()
                    self.removeDefaultValue()
                    ApiGateway.shared.getTokenDetails() { _, _, error in
                        if error == nil {
                            self.goToHomePage?(true)
                            self.accountDeleted?(true)
                            UIApplication.shared.keyWindow?.makeToast(message: output.message ?? LanguageTranslation.shared.getLangString(key: LanguageKey.ACCOUNT_DELETED), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            CacheData.deleteAll()
                            ContentSupport.shared.getLevelConfig()
                            //Close the Audio Player
                            ContentSupport.shared.closeAudioPlayer()
                            self.hideAudioStickyPlayerView?(true)
                            //Close the Video Player
                            ContentSupport.shared.closeVideoPlayer()
                            UIApplication.shared.endReceivingRemoteControlEvents()
                            SubscriptionService.shared.activePlanInfo = nil
                        }
                    }

                } else if let error = error {
                    self.showActivityIndicator?(false)
                    
                }
            }
        }
    }
    // MARK: - Logout
    func callforAcessToken(isLogout: Bool = true){
        ApiGateway.shared.getTokenDetails() { output, response, error in
            if error == nil {
                self.goToHomePage?(true)
                self.logoutSuccess?(true)
                UIApplication.shared.keyWindow?.makeToast(
                    message: isLogout ? LanguageTranslation.shared.getLangString(key: LanguageKey.LOGOUT_SUCCESS) : "Session ended due to account changes",
                    backgroundColor: nil,
                    messageColor: UIColor.toast_message_Color()
                ) //Your session has expired. Please sign in again.
                CacheData.deleteAll()
                ContentSupport.shared.getLevelConfig()
                //Close the Audio Player
                ContentSupport.shared.closeAudioPlayer()
                self.hideAudioStickyPlayerView?(true)
                //Close the Video Player
                ContentSupport.shared.closeVideoPlayer()
                UIApplication.shared.endReceivingRemoteControlEvents()
            }
        }
    }
    
    func callForOnyxAccessToken() {
                
        var request = URLRequest(url: URL(string: "https://apigateway.muvi.com/getTokenDetail")!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let parameterDict = [
            "product_key": Utility.shared.productKey,
            "access": "ROLE_ENDUSER"
        ] as [String : String]
        
        var jsonData: Data? = nil
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {}
                
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.addValue("Bearer \(UserDefaults.standard.string(forKey: "adminRefreshToken") ?? "")", forHTTPHeaderField: "Authorization")
        
        request.httpBody = jsonData
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {}
            print("getUserTokenDetailsDataTask === \(jsonObject)")
            if jsonObject == nil {
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(UserTokenDetailsFromRefreshTokenOutput.self, from: data)
                        UserDefaults.standard.set(parseData.response?.accessToken, forKey: "jwtToken")
                        UserDefaults.standard.set(parseData.response?.refreshToken, forKey: "refreshToken")
                        UserDefaults.standard.set(parseData.response?.refreshToken, forKey: "adminRefreshToken")
                        UserDefaults.standard.synchronize()

                    } else { }
                } else { }
            } catch let error{ return }
        })
        task.resume()
        
    }
    
    //MARK: - Validate Update Profile Function
    
    func validateProfileUpdate(template:TemplateName,fullNameText:String, email:String, mobileNo:String, currentPassword:String, newPassword:String, confirmPassword:String, profilePictureUrl: String, statusOfChangePassword:Bool){
        let characterset =  CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@# $%^&*()_+-=,./<>?;':[]{}|")
        let fullName = fullNameText as NSString
        if fullNameText.isEmpty {
            shakeView?(.txtFullName)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
            return
        }
        if !(fullName.rangeOfCharacter(from: characterset.inverted).location == NSNotFound){
            shakeView?(.txtFullName)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT))
            return
        }
       /// enter your current password validation
        if  currentPassword.isEmpty && statusOfChangePassword == true{
            shakeView?(.txtPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD))
            return
        }
        //password validation
        if (newPassword.isEmpty && statusOfChangePassword == true){
            shakeView?(.txtNewPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD))
            return
        }
        else if (confirmPassword.isEmpty) && statusOfChangePassword == true{
            shakeView?(.txtConfirmPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.VALID_CONFIRM_PASSWORD))
            return
        } else if (newPassword.isEmpty) && confirmPassword != "" {
            shakeView?(.txtNewPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD))
            return
        }
        else if (confirmPassword.isEmpty) && (newPassword != "")
        {
            shakeView?(.txtConfirmPassword)
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.VALID_CONFIRM_PASSWORD))
            return
        }
        else
        {
            if statusOfChangePassword == true && newPassword.length < 8  {
                shakeView?(.txtNewPassword)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD_ATLEAST_6_CHAR))
                return
            }
             if ((confirmPassword) == (newPassword)) && (statusOfChangePassword == true)
            {
               // self.updateProfileApiCalled()
                 self.changePasswordAPi(currentPassword: currentPassword, newPassword: newPassword, confirmPassword: confirmPassword)
             }else if (confirmPassword) == (newPassword){
                 updateProfile(fullNameText: fullNameText, email: email, mobileNo: mobileNo, profilePicUrl: profilePictureUrl, currentPassword: currentPassword, newPassword: newPassword, confirmPassword: confirmPassword, statusOfChangePassword: statusOfChangePassword)
             }
            else
            {
                shakeView?(.txtNewPassword)
                shakeView?(.txtConfirmPassword)
                makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD_DONOT_MATCH))
            }
            
            return
        }

    }

    /// updateProfileApiCalled : update profie api
    func updateProfile(fullNameText:String, email:String, mobileNo:String, profilePicUrl:String, currentPassword:String, newPassword:String, confirmPassword:String, statusOfChangePassword:Bool)
    {
        ProgressIndicator.shared.show()
        
        let userid = defaults.string(forKey: "id")
        let characterset =  CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@# $%^&*()_+-=,./<>?;':[]{}|")
        let charactersetPassword = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@#$%^&*()_+-=,./<>?;':[]{}|")
        
        let objcString = fullNameText as NSString
        let objcStringnewPassword = newPassword as NSString
        let objcStringconfirmPassword = confirmPassword as NSString
        _ = currentPassword as NSString
        
        if !(objcString.rangeOfCharacter(from: characterset.inverted).location == NSNotFound){
            shakeView?(.txtFullName)
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_HINT)))
            return
        }
        if !(objcStringnewPassword.rangeOfCharacter(from: charactersetPassword.inverted).location == NSNotFound){
            shakeView?(.txtNewPassword)
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD)))
            return
        }
        if !(objcStringconfirmPassword.rangeOfCharacter(from: charactersetPassword.inverted).location == NSNotFound){
            shakeView?(.txtConfirmPassword)
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.VALID_CONFIRM_PASSWORD)))
            return
        }
        
        //=====
        if Reachability.isConnectedToNetwork() == true {
            self.noInternetView?(true)
            ProgressIndicator.shared.show()
            //=========
            ApiGateway.shared.updateUserProfile(userName: fullNameText, address: "", mobileNo: mobileNo, profilePicUrl: profilePicUrl) { (output, error) in
                ProgressIndicator.shared.hide()
                if output != nil {
                    UserDefaults.standard.set(fullNameText, forKey: "display_name")
                    print(fullNameText)
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: fullNameText)
                    UserDefaults.standard.synchronize()
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideActivity"), object: nil)
                    var profile_updated:String = ""
                    if let con = UserDefaults.standard.string(forKey: "profile_updated")
                    {
                        profile_updated = con
                    }else
                    {
                        profile_updated = LanguageTranslation.shared.getLangString(key: LanguageKey.PROFILE_UPDATED_SUCCESSFULLY)
                    }
                    self.showToastWithMessage?(profile_updated,true)
                } else {
                    
                    if error?.errorDescription == "Error" || error?.errorDescription == "Authentication Failure" {
                        
                        self.showToastWithMessage?(LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE_PROFILE_ALERT),false)
                    } else {
                        self.showToastWithMessage?(error?.errorDescription ?? "",false)
                    }
                }
            }
            
        } else {
            ProgressIndicator.shared.hide()
            noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    
    func changePasswordAPi(currentPassword:String, newPassword:String, confirmPassword:String){
      if Reachability.isConnectedToNetwork() == true {
        ProgressIndicator.shared.show()
        ApiGateway.shared.changePasswordWith(currentPassword: currentPassword, newPassword: newPassword, confirmPassword: confirmPassword) { (output, error) in
            ProgressIndicator.shared.hide()
            if let output = output {
                ///self.showTostAndGoBack?(output.message ?? "", true)
                self.navigateToEditProfile?(true)
                self.makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD_HAS_BEEN_UPDATED_SUCCESSFULLY))
            } else {
                ProgressIndicator.shared.hide()
                self.showToastWithMessage?(error?.errorDescription ?? "", false)
            }
        }
      } else {
        ProgressIndicator.shared.hide()
        self.noInternet?(true)
      }
    }
    
    func verifySigninCode(tvCode:String){
      if Reachability.isConnectedToNetwork() == true {
        ProgressIndicator.shared.show()
        ApiGateway.shared.verifySignInCode(tvCode: tvCode) { (output, error) in
            ProgressIndicator.shared.hide()
            if let output = output {
                self.showToastWithMessage?(output.message ?? "", true)
            } else {
                self.showToastWithMessage?(error?.errorDescription ?? "", false)
            }
        }
      } else {
        ProgressIndicator.shared.hide()
        self.noInternet?(true)
      }
    }
    
    //MARK: - Watch History API
    func getMyPlanDetails(){
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getPlanLists() { [weak self] output, error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    if let output = output {
                        let planListArray = output.myPlans?.myPlansList?.map({ return
                            MyPlanViewModel(myPlan: $0)
                        })
                        self.myPlanViewModels.append(contentsOf: planListArray ?? [MyPlanViewModel]())
                        DispatchQueue.main.async {
                            //Reload Data
                            self.myPlanStatus()
                            self.reloadTableView?(true)
                        }
                    } else if let _ = error { }
                }
            }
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
              if let referralCode = output.data?.getUserDetails?.first?.referralCode{
                UserDefaults.standard.set(referralCode, forKey: UDKey.REFERRAL_CODE)
                print(referralCode)
              }
              if let profileImage = output.data?.getUserDetails?.first?.profileImageUrl{
                  if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) != "1") {
                      UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: profileImage.contains("/no-image.") ? "" : profileImage)
                  }
                  self.setProfileImage?(profileImage)
              }
              if self.appD.targetName == "Sigma" {
                  if let mobile = output.data?.getUserDetails?.first?.mobile{
                      UDConstant.defaults.set(mobile, forKey: UDKey.MOBILE_NO)
                      print(mobile)
                  }
              }
            print(output)
              self.reloadTableView?(true)

          } else {
            self.reloadTableView?(true)
            print(error?.localizedDescription ?? "")
          }
        }
      }
    
    //MARK: - Get Policy Details
    func getPolicyRules() {
        // Call API only if Multiple Profile is enabled
        guard UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1" else {
            return
        }
        
        ApiGateway.shared.getPolicyRules { output, error in
            defer {
                self.reloadTableView?(true)
            }
            
            guard let policyRules = output?.data?.userPolicyRules?.policyRuleList else {
                print(error?.localizedDescription ?? "Failed to fetch policy rules")
                return
            }
            
            // Find profile_limit and update UserDefaults
            for rule in policyRules {
                if let adPolicy = rule.policyRuleEntityDTO?.first(where: { $0.labelCode == "ads" }) {
                    UserDefaults.standard.set(adPolicy.labelValue, forKey: UDKey.AD_POLICY)
                    print("Profile AD_POLICY: \(String(describing: adPolicy.labelValue))")
                }
                
                if let profileLimitEntity = rule.policyRuleEntityDTO?.first(where: { $0.labelCode == "profile_limit" }) {
                    UserDefaults.standard.set(profileLimitEntity.labelValue, forKey: UDKey.LIMIT_PROFILE)
                    print("Profile LIMIT_PROFILE: \(String(describing: profileLimitEntity.labelValue))")
                    break
                }
            }
        }
    }
    
    //MARK: - Change Notificacation settings
    func changeNotificationSetting(_ notificationPrefrence : Int){
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            ApiGateway.shared.changeNotificationPrefrence(notificationPrefrence: notificationPrefrence, deviceID: self.getUniqueDeviceIdentifierAsString(), endUserUUid: UserDefaults.standard.object(forKey: "id") as? String ?? "") { success, error in
                ProgressIndicator.shared.hide()
                DispatchQueue.main.async {
                    if success{
                        self.setNotificationStatus?(notificationPrefrence,error?.errorDescription ?? "")
                    }
                    else{
                        self.showToastWithMessage?(error?.errorDescription ?? "", false)
                    }
                }
            }
        }
        else{
                ProgressIndicator.shared.hide()
                noInternetView?(false)
                self.noInternet?(true)
        }
    }
    
    //MARK: - fetch Notificacation Status
    func fetchNotificationStatus(){
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            ApiGateway.shared.fetchNotificationPrefrence(notificationPrefrence: 0, deviceID: "", endUserUUid: UserDefaults.standard.object(forKey: "id") as? String ?? "") { success,prefrence, error  in
                ProgressIndicator.shared.hide()
                DispatchQueue.main.async {
                    if success{
                        self.setNotificationStatus?(prefrence,"")
                    }
                    else{
                        self.showToastWithMessage?(error?.errorDescription ?? "", false)
                    }
                }
            }
        }
        else{
                ProgressIndicator.shared.hide()
                noInternetView?(false)
                self.noInternet?(true)
        }
    }
    
    //MARK: - Config My Plan Status
    func myPlanStatus() -> () {
        for data in self.myPlanViewModels {
            if data.planStatus == 1 {
                UserDefaults.standard.set(data.name, forKey: "currentActivePlan")
                UserDefaults.standard.set(data.nextBillingDate, forKey: "currentNextBillingDate")
                UserDefaults.standard.set(data.isFreePlan, forKey: "currentIsFreePlan")
                UserDefaults.standard.set(data.planStatus, forKey: "currentPlanStatus")
                UserDefaults.standard.synchronize()
            }
            if UserDefaults.standard.string(forKey: "currentActivePlan") == data.name {
                UserDefaults.standard.set(data.isFreePlan, forKey: "currentIsFreePlan")
                UserDefaults.standard.set(data.planStatus, forKey: "currentPlanStatus")
                UserDefaults.standard.synchronize()
            }
        }
    }
    
    //MARK: - Check Mini Player Status
    func getMiniRunningStatus(){
        let def = UserDefaults.standard
        var miniStatus =  def.value(forKey: "showMini") as? String ?? ""
        if miniStatus != ""{
            self.miniPlayerStatus = true
        }
        else { self.miniPlayerStatus = false
        }
    }
    
    // MARK: - getUniqueDeviceIdentifierAsString : function for device mngmnt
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
    
    func logoutSSOLogin(_ delete :Bool){
        if let googleLoggedIn = UserDefaults.standard.value(forKey: "isSSOLoggedIn") as? Bool{
            if delete{
                self.deleteCurrentFirebaseUser()
            }
            else if googleLoggedIn{
                self.logOutFirebase()
                loginViewModel.signOut()
            }
        }
//        if let appleLoggedIn = UserDefaults.standard.value(forKey: "isAppleLoggedIn") as? Bool{
//            if appleLoggedIn{
//                if #available(iOS 13.0, *) {
//                    self.logOutApple()
//                }
//            }
//        }
    }
    
    
    func logOutFirebase(){
        let firebaseAuth = Auth.auth()
        do {
          try firebaseAuth.signOut()
        } catch let signOutError as NSError {
          print("Error signing out: %@", signOutError)
        }
        UserDefaults.standard.removeObject( forKey: "isSSOLoggedIn")
        
    }
    
//    @available(iOS 13.0, *)
//    func logOutApple() {
//        let firebaseAuth = Auth.auth()
//        do {
//          try firebaseAuth.signOut()
//        } catch let signOutError as NSError {
//          print("Error signing out: %@", signOutError)
//        }
//        UserDefaults.standard.removeObject(forKey: "isAppleLoggedIn")
//        
//    }
    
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
