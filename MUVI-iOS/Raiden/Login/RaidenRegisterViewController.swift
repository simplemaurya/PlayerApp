//
//  RaidenRegisterViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import Muvi6APISDK
import Alamofire
import SafariServices

class RaidenRegisterViewController: UIViewController , SFSafariViewControllerDelegate, UITabBarControllerDelegate {

  //MARK: - IBOutlets and Variables
  @IBOutlet weak var containerView: UIView!
  @IBOutlet weak var lblCreateAccount: UILabel!
  @IBOutlet weak var lblOrSignin: UILabel!
  @IBOutlet weak var lblTermsAndCondition: UILabel!
  @IBOutlet weak var lblAlreadyHaveAccount: UILabel!

  @IBOutlet weak var btnApple: UIButton!
  @IBOutlet weak var btnGoogle: UIButton!
  @IBOutlet weak var btnFacebook: UIButton!
  @IBOutlet weak var btnSignIn: UIButton!
  @IBOutlet weak var btnCreateAccount: UIButton!
  @IBOutlet weak var btnBack: UIButton!
  @IBOutlet weak var btnGetOTP: UIButton!
  @IBOutlet weak var txtName: UITextField!
  @IBOutlet weak var txtEmail: UITextField!
  @IBOutlet weak var txtCountryCode: UITextField!
  @IBOutlet weak var txtMobilenumber: UITextField!
  @IBOutlet weak var mobileStackView: UIStackView!
  @IBOutlet weak var txtPassword: UITextField!
  @IBOutlet weak var txtConfirmPassword: UITextField!

  @IBOutlet weak var txtReferralCode: UITextField!
  @IBOutlet weak var socialStackView: UIStackView!
    
    @IBOutlet weak var countryCodeView: UIView!
    @IBOutlet weak var countryCodeBTN: UIButton!

  var appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
  var statusBarStyle: UIStatusBarStyle = .lightContent
  var window: UIWindow!
  var token: String = ""
  let defaultsLang = UserDefaults.standard
  let createAccount = CreateAccountViewModel()
  let loginViewModel = LoginViewModel()
  let termasCondUrl : String = Utility.shared.termsAndConditions
    var country = ""
    var countryCode =  ""

  var goBackToHomePage: ((_ isLoggedIn:Bool,_ isPayment:Bool) -> ())?

  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    setupTextField()
    setupButton()
    setUpLabel()
    initialSetup()
    changeStatusBarStyle()
    self.clearTextFileds()
  }
    
    func resetTextFields() {
        self.txtName.text?.removeAll()
        self.txtEmail.text?.removeAll()
        self.txtPassword.text?.removeAll()
        //self.txtCountryCode.text = "+1"
        self.txtMobilenumber.text = ""
        self.txtConfirmPassword.text?.removeAll()
    }
    
  override var preferredStatusBarStyle: UIStatusBarStyle {
    return statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appD.themeType {
    case 0: statusBarStyle = .lightContent
    case 1: statusBarStyle = .default
    default: break
    }
    setNeedsStatusBarAppearanceUpdate()
  }
  override func viewWillAppear(_ animated: Bool) {
      super.viewWillAppear(animated)
      self.containerView.bindToKeyboard()
      
      NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    
      if Deeplink.shared.fromReferralLink {
         txtReferralCode.text = UDConstant.getStringFromDefaults(key: UDKey.REFERRED_CODE)
      } else {
         txtReferralCode.text = ""
      }
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    self.containerView.removeKeyboard()
    Deeplink.shared.fromReferralLink = false
  }
  //MARK:Initial Setup
  func initialSetup(){
    self.setBackgroundColor()
      self.countryCodeView.layer.cornerRadius = 6
      self.countryCodeView.layer.borderColor = UIColor.clear.cgColor
      self.countryCodeView.layer.borderWidth = 1
      self.fetchCurrentCountryCode()
    self.setupCallBacks()
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)

    if let token = Messaging.messaging().fcmToken {
      self.token = token
    }
    let value = UIInterfaceOrientation.portrait.rawValue
    UIDevice.current.setValue(value, forKey: "orientation")

    self.view.window?.backgroundColor = UIColor.appbackgroundColor()
    let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
    self.view.addGestureRecognizer(gesture)
    
    NotificationCenter.default.addObserver(self, selector: #selector(self.autoFillReferralCode(_:)), name:Notification.Name(rawValue: "referred_code"), object: nil)
  }
    func setupTextField(){
        let emailOptional = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL) == "1"
        let emailMandatory = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL_MANDATORY) == "1"
        if emailOptional && !emailMandatory {
            txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS_OPTIONAL), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        } else {
            txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        }
        txtEmail.delegate = self
        txtEmail.tintColor = UIColor.textColor()
        
        txtPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:UDConstant.getLangString(language: Language.TEXT_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtPassword.isSecureTextEntry = true
        txtPassword.delegate = self
        txtPassword.tintColor = UIColor.textColor()
        txtPassword.enablePasswordToggle()
        
        txtName.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.FULL_NAME), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtName.delegate = self
        txtName.tintColor = UIColor.textColor()
        
//        txtCountryCode.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CODE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
//        txtCountryCode.delegate = self
//        txtCountryCode.tintColor = UIColor.textColor()
//        txtCountryCode.text = "+1"
//        if self.appD.targetName == "Dambe Warriors" {
//            txtCountryCode.text = "+234"
//        } else {
//            txtCountryCode.text = "+1"
//        }
        
        
        txtMobilenumber.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.MOBILE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtMobilenumber.delegate = self
        txtMobilenumber.tintColor = UIColor.textColor()
        
        txtConfirmPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string: LanguageTranslation.shared.getLangString(key: LanguageKey.CONFIRM_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtConfirmPassword.isSecureTextEntry = true
        txtConfirmPassword.delegate = self
        txtConfirmPassword.tintColor = UIColor.textColor()
        txtConfirmPassword.enablePasswordToggle()
        
      let referralCodeText = LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_CODE) + " (" + LanguageTranslation.shared.getLangString(key: LanguageKey.OPTIONAL) + ")"
      txtReferralCode.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:referralCodeText, attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
//     if Deeplink.shared.fromReferralLink{
//      print("autofill Referral \(Deeplink.shared.fromReferralLink) \(UDConstant.getStringFromDefaults(key: UDKey.REFERRED_CODE))")
//      txtReferralCode.text = UDConstant.getStringFromDefaults(key: UDKey.REFERRED_CODE)
//      Deeplink.shared.fromReferralLink = false
//     }
      
        self.hideTextfieldAccordingAuthSetting()
    }
    
    func hideTextfieldAccordingAuthSetting(){
        let isEmailEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL) == "1"
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"

        txtReferralCode.isHidden = !(UDConstant.getStringFromDefaults(key: UDKey.REFERRAL_PROGRAM) == "1")
        if isEmailEnabled {
            txtName.isHidden = false
            txtEmail.isHidden = false
            txtPassword.isHidden = false
            txtConfirmPassword.isHidden = false
            mobileStackView.isHidden = true
            countryCodeView.isHidden = true
            // Check if email verification is mandatory
            let isEmailVerificationMandatory = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL_VERIFICATION) == "1"
            btnCreateAccount.isHidden = isEmailVerificationMandatory
            btnGetOTP.isHidden = !isEmailVerificationMandatory
        }
        
        if isMobileEnabled {
            txtName.isHidden = false
            txtEmail.isHidden = true
            txtPassword.isHidden = true
            txtConfirmPassword.isHidden = true
            mobileStackView.isHidden = false
            countryCodeView.isHidden = false
         //   txtCountryCode.isHidden = true
            btnCreateAccount.isHidden = true
            btnGetOTP.isHidden = false
            print("Phone Enabled For Login and Register")
            
            // Check if mobile OTP is enabled
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_OTP) == "1" {
                print("Phone Enabled and OTP Enabled For Login and Register")
            }
            
            // Check if mobile email is optional
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL) == "1" {
                print("Phone Enabled and Email is Optional Enabled For Login and Register")
                txtEmail.isHidden = false
            }
            
            // Check if mobile email is mandatory
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL_MANDATORY) == "1" {
                print("Phone Enabled and Email is Mandatory Enabled For Login and Register")
                txtEmail.isHidden = false
            }
        }
    }
    
  @objc func autoFillReferralCode(_ notification:Notification){
    
    guard let code = notification.object as? String else { return }
      print("autofill Referral \(Deeplink.shared.fromReferralLink) \(UDConstant.getStringFromDefaults(key: UDKey.REFERRED_CODE))\(code)")
    DispatchQueue.main.async {
       self.txtReferralCode.text = code
    }
  }

  func setupCallBacks(){
    createAccount.goToHomePage = { isLoggedIn in
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            print("unreadCount -- after reg in")
            let notificationViewModel = NotificationViewModel()
            notificationViewModel.getUnreadNotificationCount { unread_count in
                DispatchQueue.main.async {
                    PushNotification.shared.pendingNotification = 0
                    PushNotification.shared.unreadCount = 0
                    UserDefaults.standard.set(true, forKey: "notification_fromReg")
                    UserDefaults.standard.set(true, forKey: "notification_unread_count")
                   
                    self.goToHomePage(isLoggedIn: isLoggedIn)
                }
            }
        }
        else {
            self.goToHomePage(isLoggedIn: isLoggedIn)
        }
    }
    createAccount.showAlert = { alert in
      self.present(alert, animated: true, completion: nil)
    }
    createAccount.goToPaymentPage = { isPayment in
      self.goToHomePage(isLoggedIn: isPayment)
    }
    createAccount.shakeView = { textField in
      self.shakeTextField(textField)
    }
    createAccount.makeToast = { message in
      let keyWindow = UIApplication.shared.connectedScenes
          .compactMap { $0 as? UIWindowScene }
          .flatMap { $0.windows }
          .first { $0.isKeyWindow }
      keyWindow?.makeToast(message: message,
                          backgroundColor: nil,
                          messageColor: UIColor.toast_message_Color())
    }
    createAccount.logOut = { logout in
      //Need to write the logout function here
    }
      
      createAccount.goToOtpPage = {success in
          DispatchQueue.main.async{
              self.goToOtpPage()
          }
      }
      
      createAccount.goToOtpEmailPage = { sucessn in
          DispatchQueue.main.async {
              self.goToCheckInboxPage()
          }
      }
      loginViewModel.goToHomePage = { isLoggedIn in
                self.goToHomePage(isLoggedIn: isLoggedIn)
            }
      
      createAccount.sendToPaymentViewController = { output in
          self.pushPhoenixChoosePlanViewController(page: output)
      }
            
            loginViewModel.makeToast = { message in
                self.view.makeToast(message: message,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            loginViewModel.showAlert = { alert in
                self.present(alert, animated: true, completion: nil)
            }
  }
    
    func clearTextFileds(){
        self.txtName.text = ""
        self.txtEmail.text = ""
        self.txtPassword.text = ""
        self.txtConfirmPassword.text = ""
        self.txtMobilenumber.text = ""
//       / self.txtCountryCode.text = "+1"
    }

    func setupButton(){
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
              if !isMobileEnabled && self.appD.isGoogleLoginEnabled{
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
        
        btnCreateAccount.setButtonDefaultProperty(title: UDConstant.getLangString(language: Language.BTN_REGISTER), font:UIFont.btnTitleLabel().withSize(16), isEnabled: true)
        btnCreateAccount.alpha = 1.0
        // Check if email verification is mandatory
        let isEmailVerificationMandatory = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL_VERIFICATION) == "1"
        
        if isEmailVerificationMandatory {
            btnGetOTP.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_ACCOUNT), font:UIFont.btnTitleLabel().withSize(16))
        } else {
            btnGetOTP.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.GET_OTP), font:UIFont.btnTitleLabel().withSize(16))
        }
        
        btnSignIn.setButtonDefaultProperty(title: UDConstant.getLangString(language: Language.LOGIN), font: UIFont.normalText().withSize(16) ,textColor: UIColor.buttonColor(),backgroundColor:UIColor.clear)
        btnBack.tintColor = UIColor.textColor()
        
        countryCodeBTN.setButtonDefaultProperty(title: "  ",font : UIFont.normalText().withSize(16),textColor: .textColor(),backgroundColor: .placeHolderColor())
        countryCodeBTN.tintColor = .textColor()
    }

  func setUpLabel(){
    lblCreateAccount.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_YOUR_ACCOUNT),font: UIFont.lblBold().withSize(24),textColor: UIColor.textColor(),textAlignment: .center)
    lblOrSignin.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.OR_SIGNUP_WITH_EMAIL),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
    lblAlreadyHaveAccount.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.ALREADY_HAVE_AN_ACCOUNT),font: UIFont.normalText().withSize(16),textColor: UIColor.textColor(),textAlignment: .center)


    //Set Up terms and Conditions UILabel
    var textArray = [String]()
    var fontArray = [UIFont]()
    var colorArray = [UIColor]()

    textArray.append(UDConstant.getLangString(language: Language.TERMS_AND_CONDITION_NORMAL_TXT))
    textArray.append(UDConstant.getLangString(language: Language.TERMS_AND_CONDITION_URL_TXT))

    fontArray.append(UIFont.lblNormal().withSize(16))
    fontArray.append(UIFont.lblNormal().withSize(16))

    colorArray.append(UIColor.descriptionTextColor())
    colorArray.append(UIColor.buttonColor())

    self.lblTermsAndCondition.attributedText = self.getAttributedString(arrayText: textArray, arrayColors: colorArray, arrayFonts: fontArray)
    self.lblTermsAndCondition.isUserInteractionEnabled = true

    let tapgesture = UITapGestureRecognizer(target: self, action: #selector(tappedOnLabel(_ :)))
    tapgesture.numberOfTapsRequired = 1
    self.lblTermsAndCondition.addGestureRecognizer(tapgesture)
  }

  //MARK: - Get Attributed String UILabel
  func getAttributedString(arrayText:[String]?, arrayColors:[UIColor]?, arrayFonts:[UIFont]?) -> NSMutableAttributedString {
    let finalAttributedString = NSMutableAttributedString()
    for i in 0 ..< (arrayText?.count)!{
      let attributes = [NSAttributedString.Key.foregroundColor: arrayColors?[i], NSAttributedString.Key.font: arrayFonts?[i]]
      let attributedStr = (NSAttributedString.init(string: arrayText?[i] ?? "", attributes: attributes as [NSAttributedString.Key : Any]))
      if i != 0 {
        finalAttributedString.append(NSAttributedString.init(string: " "))
      }
      finalAttributedString.append(attributedStr)
    }
    return finalAttributedString
  }

  //MARK: - Tap Getsture on the UILabel
  @objc func tappedOnLabel(_ gesture: UITapGestureRecognizer) {
    guard let text = self.lblTermsAndCondition.text else { return }
    let conditionsRange = (text as NSString).range(of: UDConstant.getLangString(language: Language.TERMS_AND_CONDITION_URL_TXT))
    if gesture.didTapAttributedTextInLabel(label: self.lblTermsAndCondition, inRange: conditionsRange){
      //Go To the Privacy Terms and Condition
      let safariVC = SFSafariViewController(url: NSURL(string: termasCondUrl)! as URL)
      self.present(safariVC, animated: true, completion: nil)
    }
  }

  //MARK: Keyboard Function
  @objc func dissmissKeyboard()
  {
    view.endEditing(true)
  }

  //MARK: Button Action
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
  @IBAction func btnSignInAction(_ sender: UIButton) {
    self.tabBarController?.selectedIndex = 0
      self.resetTextFields()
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
    

  @IBAction func btnCreateAccountAction(_ sender: Any) {
      txtName.resignFirstResponder()
      txtEmail.resignFirstResponder()
      txtPassword.resignFirstResponder()
//      txtCountryCode.resignFirstResponder()
      txtMobilenumber.resignFirstResponder()
      txtConfirmPassword.resignFirstResponder()
      txtReferralCode.resignFirstResponder()

    createAccount.checkValidation(fullNameText: txtName.text ?? "", emailText: txtEmail.text ?? "", mobileText: txtMobilenumber.text ?? "", passwordText: txtPassword.text ?? "", confirmPasswordText: txtConfirmPassword.text ?? "",referralCode: txtReferralCode.text ?? "")
  }
    
    @IBAction func btnGetOTPAction(_ sender: UIButton) {
        
        let isEmailEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL) == "1"
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
        
        if isEmailEnabled {
            txtName.resignFirstResponder()
            txtEmail.resignFirstResponder()
            txtPassword.resignFirstResponder()
      //      txtCountryCode.resignFirstResponder()
            txtMobilenumber.resignFirstResponder()
            txtConfirmPassword.resignFirstResponder()
            txtReferralCode.resignFirstResponder()
          
            createAccount.checkValidation(fullNameText: txtName.text ?? "", emailText: txtEmail.text ?? "", mobileText: txtMobilenumber.text ?? "", passwordText: txtPassword.text ?? "", confirmPasswordText: txtConfirmPassword.text ?? "",referralCode: txtReferralCode.text ?? "")
        }
        
        if isMobileEnabled {
            txtName.resignFirstResponder()
            txtEmail.resignFirstResponder()
//            txtCountryCode.resignFirstResponder()
            txtMobilenumber.resignFirstResponder()
            txtReferralCode.resignFirstResponder()
            
            createAccount.checkValidationforOtp(fullNameText: txtName.text ?? "", emailText: txtEmail.text ?? "",countryCodeText: self.countryCode , mobileText: txtMobilenumber.text ?? "",referralCode: txtReferralCode.text ?? "")
        }
    }
    

  @IBAction func btnCloseAction(_ sender: Any) {
    self.view.endEditing(true)
    DispatchQueue.main.async{
      self.tabBarController?.selectedIndex = 0
        self.resetTextFields()
    }
  }
    
    //MARK: - Otp Page navigattion
    
    func goToOtpPage(){
        let viewController = self.tabBarController?.viewControllers![2] as! RaidenMobileOTPVerifyViewController
        viewController.countryCode = self.createAccount.getCountryCode
        viewController.mobileNo = self.createAccount.getMobileno
        viewController.fullName = self.createAccount.getName
        viewController.email = self.createAccount.getEmail
        viewController.referralCode = self.createAccount.referralCode
        viewController.comingFromPage = "registration"
        self.tabBarController?.selectedIndex = 2
    }
    
    func goToEmailOtpPage(){
        print("Go to Email OTP Page::::")
        let viewController = self.tabBarController?.viewControllers![3] as! RaidenEmailOTPVerifyViewController
        viewController.fullName = self.createAccount.getName
        viewController.email = self.createAccount.getEmail
        viewController.referralCode = self.createAccount.referralCode
        viewController.comingFromPage = "registration"
        self.tabBarController?.selectedIndex = 3
    }
    
    func goToCheckInboxPage(){
        print("Go to Email OTP Page::::")
        let viewController = self.tabBarController?.viewControllers![4] as! RaidenEmailCheckOTPViewController
        viewController.countryCode = self.createAccount.getCountryCode
        viewController.mobileNo = self.createAccount.getMobileno
        viewController.fullName = self.createAccount.getName
        viewController.email = self.createAccount.getEmail
        viewController.password = self.createAccount.registerPassword
        viewController.referralCode = self.createAccount.referralCode
        viewController.comingFromPage = "registration"
        self.tabBarController?.selectedIndex = 4
    }



  // MARK:- This function is used to present Home Page
  //MARK: Page Navigation function
  func goToHomePage(isLoggedIn:Bool = false, isPayment:Bool = false){
    
    self.appD.resetHomeTableView = true
    DispatchQueue.main.async{
      if self.appD.fromMiniTabbar {
        self.appD.fromMiniTabbar = false
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
        let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
        viewController.delegate = self
        viewController.selectedIndex = 0
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false)
      } else if self.appD.comingFromChildVc {
          self.appD.comingFromChildVc = false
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
              self.appD.resetHomeTableView = true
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
            }else{
                guard let tabBarController = self.tabBarController as? RaidenLoginTabBarViewController else{
                    return
                }
                tabBarController.mainTabbar?.selectedIndex = 0
                if let selectedViewController = tabBarController.mainTabbar?.selectedViewController as? UINavigationController {
                    selectedViewController.popToRootViewController(animated: true)
                }
                self.tabBarController?.dismiss(animated: true, completion: nil)
            }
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

  func shakeTextField(_ textField:TextFields){
    switch textField{
    case .txtFullName:
      txtName.shakeView()
    case .txtEmail:
      txtEmail.shakeView()
    case .txtMobile:
      txtMobilenumber.shakeView()
    case .txtPassword:
      txtPassword.shakeView()
    case .txtConfirmPassword:
      txtConfirmPassword.shakeView()
    default:
      break
    }
  }
}

extension RaidenRegisterViewController:UITextFieldDelegate{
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
        if textField == txtMobilenumber{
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
