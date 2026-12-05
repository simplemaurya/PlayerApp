//
//  PhoenixLoginViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 05/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import GoogleSignIn
import Muvi6APISDK
import CoreTelephony
import AuthenticationServices

class PhoenixLoginViewController: UIViewController, UITabBarControllerDelegate {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var lblWelcome: UILabel!
    @IBOutlet weak var lblSignInMark: UILabel!
    @IBOutlet weak var lblOrSignin: UILabel!
    @IBOutlet weak var lblRememberMe: UILabel!
    @IBOutlet weak var lblNoAccount: UILabel!
    
    @IBOutlet weak var btnApple: UIButton!
    @IBOutlet weak var btnGoogle: UIButton!
    @IBOutlet weak var btnFacebook: UIButton!
    @IBOutlet weak var btnRememberMe: UIButton!
    @IBOutlet weak var btnForgotPassword: UIButton!
    @IBOutlet weak var btnSignIn: UIButton!
    @IBOutlet weak var btnCreateAccount: UIButton!
    @IBOutlet weak var btnBack: UIButton!
    
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var txtCountryCode: UITextField!
    @IBOutlet weak var txtMobileNumber: UITextField!
    
    @IBOutlet weak var btnGetOTP: UIButton!
    @IBOutlet weak var socialStackView: UIStackView!
    @IBOutlet weak var countryCodeView: UIView!
    @IBOutlet weak var countryCodeBTN: UIButton!
    
    
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var window: UIWindow!
    var token: String = ""
    var countryCode = ""
    var country = ""
    let loginViewModel = LoginViewModel()
    
    var goBackToHomePage: ((_ isLoggedIn:Bool,_ isPayment:Bool) -> ())?
    
    
    //MARK: LifeCycle Functions
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupTextField()
        self.setupButton()
        self.setUpLabel()
        self.initialSetup()
        self.setupCallBacks()
        self.resetField()
      self.changeStatusBarStyle()
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }

    func changeStatusBarStyle(){
      switch appd.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
  }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        if UserDefaults.standard.bool(forKey: "biometricEnabled") && BiometricAuthentication.isAvailable{
            self.loginViewModel.customUserConsentPopup()
        }
       // self.containerView.bindToKeyboard()
    }


    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Deeplink.shared.fromDeeplink = false
        
        if let tabBarController = self.tabBarController as? PhoenixLoginCreateAccountTabBarController {
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                if let tabBarController = tabBarController.mainTabbar as? PhoenixTabbarViewController {
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
              }
            }
            else if MuviTemplate.shared.activeTemplate == .Raiden {
              if let tabBarController = tabBarController.mainTabbar as? RaidenTabbarViewController {
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
              }
            }
        }
    }
    
    
    //MARK:Initial Setup
    func initialSetup(){
     //   self.loginViewModel.functionCallForBioMetricAuthentication()
        self.countryCodeView.layer.cornerRadius = 6
        self.countryCodeView.layer.borderColor = UIColor.clear.cgColor
        self.countryCodeView.layer.borderWidth = 1
        self.setBackgroundColor()
        
        if let token = Messaging.messaging().fcmToken {
            self.token = token
            loginViewModel.token = token
        }
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.view.window?.backgroundColor = UIColor.appbackgroundColor()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Starrrt App"  || targetName == "Samuh Bhutan" || targetName == "Red Eye Valley" || targetName == Target.Vicaflix {
            self.lblNoAccount.isHidden = true
            self.btnCreateAccount.isHidden = true
        }
        self.fetchCurrentCountryCode()
        
    }
  

    func setupTextField(){
        txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtEmail.tintColor = UIColor.textColor()
    
        txtPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtPassword.tintColor = UIColor.textColor()
        txtPassword.enablePasswordToggle()
//        txtCountryCode.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CODE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
//        txtCountryCode.delegate = self
//        txtCountryCode.tintColor = UIColor.textColor()
//        if self.appd.targetName == "Dambe Warriors" {
//            txtCountryCode.text = "+234"
//        } else {
//            txtCountryCode.text = "+1"
//        }
        
        txtMobileNumber.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.MOBILE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtMobileNumber.delegate = self
        txtMobileNumber.tintColor = UIColor.textColor()
        
        hideTextfieldAccordingAuthSetting()
    }
    
    func hideTextfieldAccordingAuthSetting(){
        
        let isEmailEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL) == "1"
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
        
        if isEmailEnabled {
            txtEmail.isHidden = false
            txtPassword.isHidden = false
//            txtCountryCode.isHidden = true
            txtMobileNumber.isHidden = true
            btnCreateAccount.isHidden = false
            btnSignIn.isHidden = false
            btnGetOTP.isHidden = true
            countryCodeView.isHidden = true
        }
        
        if isMobileEnabled {
            txtEmail.isHidden = true
            txtPassword.isHidden = true
       //     txtCountryCode.isHidden = true
            txtMobileNumber.isHidden = false
            btnCreateAccount.isHidden = true
            countryCodeView.isHidden = false
            btnSignIn.isHidden = true
            btnGetOTP.isHidden = false
            btnForgotPassword.isHidden = true
            print("Phone Enabled For Login and Register")
            // Check if mobile OTP is enabled
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_OTP) == "1" {
                print("Phone Enabled and OTP Enabled For Login and Register")
            }
            
            // Check if mobile email is optional
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL) == "1" {
                print("Phone Enabled and Email is Optional Enabled For Login and Register")
            }
            
            // Check if mobile email is mandatory
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL_MANDATORY) == "1" {
                print("Phone Enabled and Email is Mandatory Enabled For Login and Register")
            }
        }
    }
    
    /*
     
     switch UDConstant.getStringFromDefaults(key: UDKey.AUTH_SETTING_TYPE){
     case "1":
         txtEmail.isHidden = false
         txtPassword.isHidden = false
         txtCountryCode.isHidden = true
         txtMobileNumber.isHidden = true
         btnCreateAccount.isHidden = false
         btnSignIn.isHidden = false
         btnGetOTP.isHidden = true
     case "12":
         txtEmail.isHidden = false
         txtPassword.isHidden = false
         txtCountryCode.isHidden = true
         txtMobileNumber.isHidden = true
         btnCreateAccount.isHidden = false
         btnSignIn.isHidden = false
         btnGetOTP.isHidden = true
     case "3":
         txtEmail.isHidden = true
         txtPassword.isHidden = true
         txtCountryCode.isHidden = false
         txtMobileNumber.isHidden = false
         btnCreateAccount.isHidden = true
         btnSignIn.isHidden = true
         btnGetOTP.isHidden = false
         btnForgotPassword.isHidden = true
     case "34":
         txtEmail.isHidden = true
         txtPassword.isHidden = true
         txtCountryCode.isHidden = false
         txtMobileNumber.isHidden = false
         btnCreateAccount.isHidden = true
         btnSignIn.isHidden = true
         btnGetOTP.isHidden = false
         btnForgotPassword.isHidden = true
     case "35":
         txtEmail.isHidden = true
         txtPassword.isHidden = true
         txtCountryCode.isHidden = false
         txtMobileNumber.isHidden = false
         btnCreateAccount.isHidden = true
         btnSignIn.isHidden = true
         btnGetOTP.isHidden = false
         btnForgotPassword.isHidden = true
     default: break
     }
     */
    
    func setupButton(){
        
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
              if !isMobileEnabled && self.appd.isGoogleLoginEnabled{
                  btnGoogle.isHidden = false
                  btnApple.isHidden = false
                  socialStackView.isHidden = false
                  lblOrSignin.isHidden = false
                  btnFacebook.isHidden = false
              }
              else{
                  btnFacebook.isHidden = true
                  btnGoogle.isHidden = true
                  btnApple.isHidden = true
                  socialStackView.isHidden = true
                  lblOrSignin.isHidden = true
              }//UserDefaults.standard.string(forKey: UDKey.GOOGLE_STATUS) != "1"
      
        if self.appd.targetName == Target.Chilling || self.appd.targetName == Target.ThanthiOne{
            btnFacebook.isHidden = true
        }
        btnForgotPassword.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.FORGOT_PASSWORD), font:UIFont.lblNormal().withSize(14),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
        
        btnCreateAccount.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_ACCOUNT), font:UIFont.normalText().withSize(16),textColor:UIColor.btnBackgroundColor(),backgroundColor:UIColor.clear)
        btnCreateAccount.isHidden = (UDConstant.getStringFromDefaults(key: UDKey.IS_REGISTRATION_ENABLED) == "0")
        
        btnGetOTP.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.GET_OTP), font:UIFont.btnTitleLabel().withSize(16))
        
        btnSignIn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SIGN_IN), font:UIFont.btnTitleLabel().withSize(16))
        btnBack.tintColor = UIColor.textColor()
        
        btnRememberMe.tintColor = UIColor.buttonColor()
        btnRememberMe.isHidden = true
        
        countryCodeBTN.setButtonDefaultProperty(title: "  ",font : UIFont.normalText().withSize(16),textColor: .textColor(),backgroundColor: .placeHolderColor())
        countryCodeBTN.tintColor = .textColor()
    }
    
    func setUpLabel(){
        lblWelcome.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.WELCOME_BACK),font: UIFont.lblBold().withSize(24),textColor: UIColor.textColor(),textAlignment: .center)
        lblSignInMark.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_SIGN_IN_TO_YOUR_ACCOUNT),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblOrSignin.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.OR_SIGNIN_WITH_EMAIL),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblRememberMe.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.REMEMBER_ME),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor())
        lblNoAccount.setLabelDefaultProperty(text: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.DONT_HAVE_AN_ACCOUNT))?",font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblRememberMe.isHidden = true
    }
    
    //MARK: - Call Backs
    func setupCallBacks(){
        loginViewModel.goToHomePage = { isLoggedIn in
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                let notificationViewModel = NotificationViewModel()
                notificationViewModel.getUnreadNotificationCount { unread_count in
                    DispatchQueue.main.async {
                        PushNotification.shared.unreadCount = unread_count
                        PushNotification.shared.pendingNotification = unread_count
                        UserDefaults.standard.set(true, forKey: "notification_unread_count")
                        UserDefaults.standard.set(true, forKey: "notification_fromlogin")
                        self.goToHomePage(isLoggedIn: isLoggedIn)
                    }
                }
            }
            else {
                self.goToHomePage(isLoggedIn: isLoggedIn)
            }
        }
        loginViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        loginViewModel.shakeView = { textField in
            self.shakeTextField(textField)
        }
        loginViewModel.makeToast = { message in
            self.view.makeToast(message: message,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
        loginViewModel.goToOtpPage = {success in
            DispatchQueue.main.async{
                self.goToOtpPage()
            }
        }
    }
    
    //MARK: Keyboard Dismiss
    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }
    
    func resetField(){
        self.txtEmail.text = ""
//        if self.appd.targetName == "Dambe Warriors" {
//            txtCountryCode.text = "+234"
//        } else {
//            txtCountryCode.text = "+1"
//        }
        self.txtMobileNumber.text = ""
        self.txtPassword.text = ""
    }
    @available(iOS 13.0, *)
    //MARK: Button Actions
    @IBAction func btnSocialLoginAction(_ sender: UIButton) {
        
        switch sender{
        case btnApple:
            self.loginViewModel.signInWithApple()
            break
        case btnGoogle:
            self.loginViewModel.signInUsingGoogle(self)
            break
        case btnFacebook:
            self.loginViewModel.signInWithFacebook(vc: self)
            break
        default:
            break
        }
        
    }
    
    @IBAction func tapOnCountryCodeBTN(_ sender: Any) {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : CountryCodePickerViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.COUNTRY_CODE_PICKER_VIEW_CONTROLLER) as! CountryCodePickerViewController
        viewController.modalPresentationStyle = .overFullScreen
        viewController.selectedCountry = self.country
        viewController.selectedCountryCode = self.countryCode
        viewController.codeCallback = { name,code in
            self.country = name
            self.countryCode =  code
            self.countryCodeBTN.setButtonDefaultProperty(title: "\(code) ",font : UIFont.normalText().withSize(16),textColor: .textColor(),backgroundColor: .placeHolderColor())

        }
        self.present(viewController, animated: true)
    }
    
    @IBAction func btnRememberAction(_ sender: UIButton) {
        btnRememberMe.isSelected = !btnRememberMe.isSelected
    }
    @IBAction func btnForgotPasswordAction(_ sender: UIButton) {
        
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixForgotPasswordViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_FORGOT_PASSWORD_VIEWCONTROLLER) as! PhoenixForgotPasswordViewController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated:  false, completion: nil)
        
    }
    @IBAction func btnGetOTPAction(_ sender: UIButton) {
      //  self.txtCountryCode.resignFirstResponder()
        self.txtMobileNumber.resignFirstResponder()
       
        loginViewModel.checkValidationForOtp(countryCodeText: self.countryCode, mobileText: self.txtMobileNumber.text!)
        
    }
    
    @IBAction func btnSignInAction(_ sender: UIButton) {
        self.txtEmail.resignFirstResponder()
        self.txtPassword.resignFirstResponder()
        loginViewModel.checkValidation(emailText: txtEmail.text!, passwordText: txtPassword.text!)
    }
    @IBAction func btnCreateAccountAction(_ sender: Any) {
        DispatchQueue.main.async{
            self.tabBarController?.selectedIndex = 1
        }
    }
    
    @IBAction func btnCloseAction(_ sender: Any) {
        DispatchQueue.main.async{
            if self.appd.fromMiniTabbar {
                self.goToHomePage()
            }
            else {
                self.appd.comingFromLoginPage = true
                self.appd.comingFromChildVc = false
                self.tabBarController?.dismiss(animated: true, completion: nil)
            }
        }
    }
    
    //MARK: Navigation functions
    
    func goToOtpPage(){
        let viewController = self.tabBarController?.viewControllers![2] as! PhoenixOTPViewController
        viewController.countryCode = self.loginViewModel.getCountryCode
        viewController.mobileNo = self.loginViewModel.getMobileno
        viewController.comingFromPage = "login"
        self.tabBarController?.selectedIndex = 2
    }
    
    func goToHomePage(isLoggedIn:Bool = false, isPayment:Bool = false){
        self.appd.resetHomeTableView = true
        DispatchQueue.main.async {
            if self.appd.fromMiniTabbar {
                self.appd.fromMiniTabbar = false
                // Instantiate and present PhoenixTabbarViewController
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
                let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
                viewController.delegate = self
                viewController.selectedIndex = 0
                viewController.modalPresentationStyle = .fullScreen
                self.present(viewController, animated: false)
                
            } else if self.appd.comingFromChildVc {
                self.appd.comingFromChildVc = false
                if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                    let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
                    let viewController : MultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
                    let navC = UINavigationController(rootViewController: viewController)
                    navC.modalPresentationStyle = .fullScreen
                    self.present(navC, animated: false)
                } else {
                    let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
                    let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
                    viewController.delegate = self
                    viewController.selectedIndex = 0
                    viewController.modalPresentationStyle = .fullScreen
                    self.present(viewController, animated: false)
                }
            } else {
                if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                    let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
                    let viewController : MultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
                    let navC = UINavigationController(rootViewController: viewController)
                    navC.modalPresentationStyle = .fullScreen
                    self.present(navC, animated: false)
                }
                else {
                    self.getAdPolicy {
                        self.navigateToHome()
                    }
                }
            }
        }
    }
    
    func getAdPolicy(completion: @escaping () -> Void = {}) {
        ApiGateway.shared.getPolicyRules { output, error in
            
            if let policyRules = output?.data?.userPolicyRules?.policyRuleList {
                for rule in policyRules {
                    
                    if let adPolicy = rule.policyRuleEntityDTO?.first(where: { $0.labelCode == "ads" }) {
                        UserDefaults.standard.set(adPolicy.labelValue, forKey: UDKey.AD_POLICY)
                    }
                }
            }
            
            completion()
        }
    }
    
    func navigateToHome() {
        DispatchQueue.main.async {
            guard let tabBarController = self.tabBarController as? PhoenixLoginCreateAccountTabBarController else{
                return
            }
            
            tabBarController.mainTabbar?.selectedIndex = 0
            
            if let selectedViewController = tabBarController.mainTabbar?.selectedViewController as? UINavigationController {
                selectedViewController.popToRootViewController(animated: true)
            }
            
            self.tabBarController?.dismiss(animated: true, completion: nil)
        }
    }
    
    func shakeTextField(_ textField:TextFields){
        switch textField{
        case .txtEmail :
            txtEmail.shakeView()
        case .txtPassword :
            txtPassword.shakeView()
        case .txtMobile:
            txtMobileNumber.shakeView()
        default :
            break
        }
    }
    
    //MARK: dissmiss : function for dismiss
    /// - Returns: Void
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async{
            self.tabBarController?.dismiss(animated: true, completion: nil)
        }
        
    }

    func fetchCurrentCountryCode() {
        let countries = Utility.shared.fetchCountries() ?? [Any]()
        let locale = Locale.current
        var countryName = ""
        if let name = (Locale.current as NSLocale).displayName(forKey: .countryCode, value: locale.regionCode!) {
            countryName = name
        }
        for country in countries {
            let _country = country as? [String:Any]
            let code = _country!["code"] as? String
            let name = _country!["name"] as? String
            if (code?.uppercased() == locale.regionCode?.uppercased()) && (countryName.uppercased() == name?.uppercased())  {
                let dialCode = _country!["dial_code"] as? String ?? ""
                let countryName = _country!["name"] as? String ?? ""
                self.countryCode = dialCode
                self.country = countryName
                self.countryCodeBTN.setButtonDefaultProperty(title: "\(countryCode) ",font : UIFont.normalText().withSize(16),textColor: .textColor(),backgroundColor: .placeHolderColor())
                break
            }
        }
    }
    
}

extension PhoenixLoginViewController:UITextFieldDelegate{
    //MARK: UITextField Delegate
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
//        if textField == txtCountryCode{
//            if range.location == 0, range.length == 0, string != "+" {
//                return false
//            }
//            if range.length>0  && range.location == 0 {
//                let changedText = NSString(string: textField.text!).substring(with: range)
//                    if changedText.contains("+") {
//                        return false
//                    }
//            }
//            if range.location == 5 && string == ""{
//                return true
//            }else if textField.text!.count >= 6{
//                return false
//            }
//            else{
//                return true
//            }
//        }
        if textField == txtMobileNumber{
            if range.location == 14 && string == ""{
                return true
            }else if textField.text!.count >= 15{
                return false
            }
        }
        return true
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool{
        textField.resignFirstResponder()
        return true;
    }
    func textFieldDidBeginEditing(_ textField: UITextField) {
        
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        
    }
}
