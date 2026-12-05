//
//  RaidenLoginViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Firebase
import FirebaseMessaging
import Muvi6APISDK

class RaidenLoginViewController: UIViewController, UITabBarControllerDelegate{

  //MARK: - IBOutlets and Variables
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
    var country = ""
    var countryCode =  ""

  //MARK: - View Model
  let loginViewModel = LoginViewModel()

  var goBackToHomePage: ((_ isLoggedIn:Bool,_ isPayment:Bool) -> ())?

  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    self.setupTextField()
    self.setupButton()
    self.setUpLabel()
    self.initialSetup()
    self.setupCallBacks()
    self.changeStatusBarStyle()
    self.resetField()
  }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if UserDefaults.standard.bool(forKey: "biometricEnabled") && BiometricAuthentication.isAvailable{
            self.loginViewModel.customUserConsentPopup()
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    func resetTextFields() {
        self.txtEmail.text?.removeAll()
        self.txtPassword.text?.removeAll()
    }
    // change ended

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

  //MARK:Initial Setup
  func initialSetup(){
  //  self.loginViewModel.functionCallForBioMetricAuthentication()
      self.countryCodeView.layer.cornerRadius = 6
      self.countryCodeView.layer.borderColor = UIColor.clear.cgColor
      self.countryCodeView.layer.borderWidth = 1
      self.fetchCurrentCountryCode()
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
      if  targetName == "EKEflicks" {
          self.lblNoAccount.isHidden = true
          self.btnCreateAccount.isHidden = true
      }
  }

  func setupTextField(){
    txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:UDConstant.getLangString(language: Language.TEXT_EMAIL), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
    txtEmail.tintColor = UIColor.textColor()

    txtPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:UDConstant.getLangString(language: Language.TEXT_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
    txtPassword.tintColor = UIColor.textColor()
    txtPassword.enablePasswordToggle()
//      txtCountryCode.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CODE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
//      txtCountryCode.delegate = self
//      txtCountryCode.tintColor = UIColor.textColor()
//      txtCountryCode.text = "+1"
      
      txtMobileNumber.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.MOBILE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
      txtMobileNumber.delegate = self
      txtMobileNumber.tintColor = UIColor.textColor()
      
    hideTextfieldAccordingAuthSetting()
  }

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
               socialStackView.isHidden = true
               btnApple.isHidden = true
               lblOrSignin.isHidden = true
           }//UserDefaults.standard.string(forKey: UDKey.GOOGLE_STATUS) != "1"
    btnForgotPassword.setButtonDefaultProperty(title:UDConstant.getLangString(language: Language.FORGOT_PASSWORD), font:UIFont.lblNormal().withSize(14),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
    btnCreateAccount.setButtonDefaultProperty(title: UDConstant.getLangString(language: Language.BTN_REGISTER), font:UIFont.normalText().withSize(16),textColor:UIColor.btnBackgroundColor(),backgroundColor:UIColor.clear)
    btnCreateAccount.isHidden = (UDConstant.getStringFromDefaults(key: UDKey.IS_REGISTRATION_ENABLED) == "0")
    btnGetOTP.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.GET_OTP), font:UIFont.btnTitleLabel().withSize(16))
    btnSignIn.setButtonDefaultProperty(title: UDConstant.getLangString(language: Language.LOGIN), font:UIFont.btnTitleLabel().withSize(16))
    btnBack.tintColor = UIColor.textColor()
    btnRememberMe.tintColor = UIColor.buttonColor()
    btnRememberMe.isHidden = true
    countryCodeBTN.setButtonDefaultProperty(title: "  ",font : UIFont.normalText().withSize(16),textColor: .textColor(),backgroundColor: .placeHolderColor())
    countryCodeBTN.tintColor = .textColor()
  }
    
    
    func hideTextfieldAccordingAuthSetting(){
        
        let isEmailEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL) == "1"
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
        
        if isEmailEnabled {
            txtEmail.isHidden = false
            txtPassword.isHidden = false
        //    txtCountryCode.isHidden = true
            txtMobileNumber.isHidden = true
            countryCodeView.isHidden = true
            btnCreateAccount.isHidden = false
            btnSignIn.isHidden = false
            btnGetOTP.isHidden = true
        }
        
        if isMobileEnabled {
            txtEmail.isHidden = true
            txtPassword.isHidden = true
            countryCodeView.isHidden = false
//            txtCountryCode.isHidden = true
            txtMobileNumber.isHidden = false
            btnCreateAccount.isHidden = true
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

  func setUpLabel(){
    lblWelcome.setLabelDefaultProperty(text:UDConstant.getLangString(language: Language.WELCOME_BACK),font: UIFont.lblBold().withSize(24),textColor: UIColor.textColor(),textAlignment: .center)
    lblSignInMark.setLabelDefaultProperty(text: UDConstant.getLangString(language: Language.PLEASE_SIGN_IN_TO_YOUR_ACCOUNT),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
    lblOrSignin.setLabelDefaultProperty(text: UDConstant.getLangString(language: Language.OR_SIGNIN_WITH_EMAIL),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
    lblRememberMe.setLabelDefaultProperty(text: UDConstant.getLangString(language: Language.REMEMBER_ME),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor())
    lblNoAccount.setLabelDefaultProperty(text: UDConstant.getLangString(language: Language.DO_NOT_HAVE_AN_ACCOUNT),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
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

  //MARK: Keyboard Dismiss
  @objc func dissmissKeyboard()
  {
    view.endEditing(true)
  }
    
    func resetField(){
        self.txtEmail.text = ""
    //    self.txtCountryCode.text = "+1"
        self.txtMobileNumber.text = ""
        self.txtPassword.text = ""
    }

  //MARK: Button Actions
    @available(iOS 13, *)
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


  @IBAction func btnRememberAction(_ sender: UIButton) {
    btnRememberMe.isSelected = !btnRememberMe.isSelected
  }

  @IBAction func btnForgotPasswordAction(_ sender: UIButton) {
      self.resetTextFields()
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
    let viewController : RaidenForgotPasswordViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_FORGOTPASSWORD_VC) as! RaidenForgotPasswordViewController
    viewController.modalPresentationStyle = .fullScreen
    self.present(viewController, animated:  false, completion: nil)
  }

  @IBAction func btnSignInAction(_ sender: UIButton) {
    self.txtEmail.resignFirstResponder()
    self.txtPassword.resignFirstResponder()
    loginViewModel.checkValidation(emailText: txtEmail.text!, passwordText: txtPassword.text!)
  }
  @IBAction func btnCreateAccountAction(_ sender: Any) {
    DispatchQueue.main.async{
      self.tabBarController?.selectedIndex = 1
        self.resetTextFields()
    }
  }

  @IBAction func btnCloseAction(_ sender: Any) {
    DispatchQueue.main.async{
        Deeplink.shared.fromDeeplink = false
        if self.appd.fromMiniTabbar {
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
        let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
        viewController.delegate = self
        viewController.selectedIndex = 0
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false)
      }
      else {
        self.appd.comingFromLoginPage = true
        self.appd.comingFromChildVc = false
        self.tabBarController?.dismiss(animated: true, completion: nil)
      }
    }
  }
    
    @IBAction func btnGetOTPAction(_ sender: UIButton) {
 //       self.txtCountryCode.resignFirstResponder()
        self.txtMobileNumber.resignFirstResponder()
       
        loginViewModel.checkValidationForOtp(countryCodeText: self.countryCode, mobileText: self.txtMobileNumber.text!)
        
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
    
    //MARK: Navigation functions
    
    func goToOtpPage(){
        let viewController = self.tabBarController?.viewControllers![2] as! RaidenMobileOTPVerifyViewController
        viewController.countryCode = self.loginViewModel.getCountryCode
        viewController.mobileNo = self.loginViewModel.getMobileno
        viewController.comingFromPage = "login"
        self.tabBarController?.selectedIndex = 2
    }
    

  //MARK: Navigation functions

  func goToHomePage(isLoggedIn:Bool = false, isPayment:Bool = false){
    self.appd.resetHomeTableView = true
      DispatchQueue.main.async {
          if self.appd.fromMiniTabbar {
              self.appd.fromMiniTabbar = false
              let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
              let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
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
                  let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
                  let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
                  viewController.delegate = self
                  viewController.isPayment = isPayment
                  viewController.isLoggedIn = isLoggedIn
                  self.appd.resetHomeTableView = true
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
      guard let tabBarController = self.tabBarController as? RaidenLoginTabBarViewController else{
          return
      }
      
      tabBarController.mainTabbar?.selectedIndex = 0
      
      if let selectedViewController = tabBarController.mainTabbar?.selectedViewController as? UINavigationController {
          selectedViewController.popToRootViewController(animated: true)
      }
      
      self.tabBarController?.dismiss(animated: true, completion: nil)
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
  
}

extension RaidenLoginViewController:UITextFieldDelegate{
    //MARK: UITextField Delegate
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
//        if textField == txtCountryCode{
//            if range.location == 0, range.length == 0, string != "+" {
//                return false
//            }
//            if range.length>0  && range.location == 0 {
//                let changedText = NSString(string: textField.text!).substring(with: range)
//                if changedText.contains("+") {
//                    return false
//                }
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

