//
//  PhoenixOTPViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 06/09/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixOTPViewController: UIViewController,UITabBarControllerDelegate {
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var btnBack: UIButton!
    
    @IBOutlet weak var timerLbl: UILabel!
    @IBOutlet weak var mobileNumber: UILabel!
    
    @IBOutlet weak var lblVerifyTxt: UILabel!
    @IBOutlet weak var lblVerifyOtp: UILabel!
    
    @IBOutlet weak var btnResendOtp: UIButton!
    @IBOutlet weak var noOtpReceiveLbl: UILabel!
    
    @IBOutlet weak var firstTF: OTPTextField!
    @IBOutlet weak var secondTF: OTPTextField!
    @IBOutlet weak var thirdTF: OTPTextField!
    @IBOutlet weak var fourthTF: OTPTextField!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var btnVerifySignUp: UIButton!
    var appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var countryCode = ""
    var mobileNo:String = ""
    var fullName:String = ""
    var email:String = ""
    var referralCode:String = ""
    var otpViewModel = OtpViewModel()
    var createAccountViewModel = CreateAccountViewModel()
    var loginViewModel = LoginViewModel()
    var comingFromPage = ""
    var otp = ""
    var timer: Timer?
    var totalTime : Int = 0
    var showError = false
    var otpDigitsArray = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTextField()
        initialSetup()
        changeStatusBarStyle()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.totalTime = 179
        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: true)
        setupButton()
        setupLabel()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        // Clear OTP text fields and set cursor to the first text field
        clearTF()
        firstTF.becomeFirstResponder()
        secondTF.resignFirstResponder()
        thirdTF.resignFirstResponder()
        fourthTF.resignFirstResponder()
        otpDigitsArray.removeAll()
        normalTfColor()
    }
    override func viewWillDisappear(_ animated: Bool) {
        if let timer = self.timer {
            timer.invalidate()
            self.timer = nil
        }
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
    
    //MARK:Initial Setup
    func initialSetup(){
        self.setBackgroundColor()
        self.setupCallBacks()
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
 
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.view.window?.backgroundColor = UIColor.appbackgroundColor()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard(_:)))
        gesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(gesture)
        
        
    }
    
    func setupCallBacks(){
        otpViewModel.validateOtp = {success in
            if success{
                if self.comingFromPage == "login"{
                    self.loginViewModel.signIn(emailText: "", passwordText: "",mobileText: self.countryCode + self.mobileNo)
                }else if self.comingFromPage == "registration"{
                  self.createAccountViewModel.registerUser(fullName: self.fullName, email: self.email, mobile: self.countryCode + self.mobileNo, password: "", referralCode: self.referralCode)
                }
            }else{
                self.showError = true
                self.errorTfColor()
            }
        }
        
        otpViewModel.resendOtp = {success in
            if success{
                self.totalTime = 179
                self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateTimer), userInfo: nil, repeats: true)
                self.btnResendOtp.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.RESEND_OTP), font:UIFont.normalText().withSize(14),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear, isEnabled: false)
                self.btnResendOtp.alpha = 0.3
            }else{
              //  self.errorTfColor()
            }
        }
        createAccountViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        createAccountViewModel.goToHomePage = { isLoggedIn in
            DispatchQueue.main.async {
                PushNotification.shared.pendingNotification = 0
                PushNotification.shared.unreadCount = 0
                UserDefaults.standard.set(true, forKey: "notification_fromReg")
                UserDefaults.standard.set(true, forKey: "notification_unread_count")
                
                self.goToHomePage(isLoggedIn: isLoggedIn)
            }
        }
        createAccountViewModel.sendToPaymentViewController = { output in
            self.pushPhoenixChoosePlanViewController(page: output)
        }

        loginViewModel.goToHomePage = { isLoggedIn in
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                print("unreadCount -- after reg in")
                let notificationViewModel = NotificationViewModel()
                notificationViewModel.getUnreadNotificationCount { unread_count in
                    DispatchQueue.main.async {
                        PushNotification.shared.unreadCount = unread_count
                        PushNotification.shared.pendingNotification = unread_count
                        UserDefaults.standard.set(true, forKey: "notification_unread_count")
                        
                        self.goToHomePage(isLoggedIn: isLoggedIn)
                    }
                }
            }
        }
        
        otpViewModel.makeToast = { msg in
          let keyWindow = UIApplication.shared.connectedScenes
              .compactMap { $0 as? UIWindowScene }
              .flatMap { $0.windows }
              .first { $0.isKeyWindow }
          keyWindow?.makeToast(message: msg,
                              backgroundColor: nil,
                              messageColor: UIColor.toast_message_Color())
        }
      
        createAccountViewModel.makeToast = { msg in
           let keyWindow = UIApplication.shared.connectedScenes
               .compactMap { $0 as? UIWindowScene }
               .flatMap { $0.windows }
               .first { $0.isKeyWindow }
           keyWindow?.makeToast(message: msg,
                               backgroundColor: nil,
                               messageColor: UIColor.toast_message_Color())
         }
    }
    
    func setupTextField(){
        for field in [firstTF!, secondTF!, thirdTF!, fourthTF!] {
            field.codeDidChange = { [weak self] in
                guard let self = self else { return }
                self.showError = false
                self.errorLabel.isHidden = true
                self.checkOtpFields()
            }
        }

        firstTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
        firstTF.keyboardType = .numberPad
        firstTF.tintColor = UIColor.textColor()
        firstTF.previousTextField = nil
        firstTF.nextTextField = secondTF
        if #available(iOS 12.0, *) {
            firstTF.textContentType = .oneTimeCode
        } else {
            firstTF.textContentType = .none
        }
        
        secondTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
        secondTF.keyboardType = .numberPad
        secondTF.tintColor = UIColor.textColor()
        secondTF.previousTextField = firstTF
        secondTF.nextTextField = thirdTF
        secondTF.isUserInteractionEnabled = true
        if #available(iOS 12.0, *) {
            secondTF.textContentType = .oneTimeCode
        } else {
            secondTF.textContentType = .none
        }
        
        thirdTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
        thirdTF.keyboardType = .numberPad
        thirdTF.tintColor = UIColor.textColor()
        thirdTF.previousTextField = secondTF
        thirdTF.nextTextField = fourthTF
        thirdTF.isUserInteractionEnabled = true
        if #available(iOS 12.0, *) {
            thirdTF.textContentType = .oneTimeCode
        } else {
            thirdTF.textContentType = .none
        }
        
        fourthTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
        fourthTF.keyboardType = .numberPad
        fourthTF.tintColor = UIColor.textColor()
        fourthTF.previousTextField = thirdTF
        fourthTF.nextTextField = nil
        fourthTF.isUserInteractionEnabled = true
        if #available(iOS 12.0, *) {
            fourthTF.textContentType = .oneTimeCode
        } else {
            fourthTF.textContentType = .none
        }
        
    }
    
    func setupLabel(){
        lblVerifyOtp.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.VERIFY_OTP),font: UIFont.lblBold().withSize(24),textColor: UIColor.textColor(),textAlignment: .center)
        lblVerifyTxt.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.VERIFY_OTP_TEXT),font: UIFont.normalText().withSize(16),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        timerLbl.setLabelDefaultProperty(text:"",font: UIFont.normalText().withSize(16),textColor: UIColor.textColor(),textAlignment: .center)
        errorLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.INCORRECT_OTP),font: UIFont.normalText().withSize(16),textColor: UIColor.errorColor(),textAlignment: .center)
        noOtpReceiveLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.DIDNT_RECEIVE_OTP),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        mobileNumber.setLabelDefaultProperty(text:self.countryCode + " " + self.mobileNo,font: UIFont.normalText().withSize(16),textColor: UIColor.buttonColor())
    }
    
    func setupButton(){
        

        btnResendOtp.setImage(UIImage(named: "Icon-rotate")?.withRenderingMode(.alwaysTemplate), for: .normal)
        btnResendOtp.tintColor = .buttonColor()
        btnResendOtp.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.RESEND_OTP), font:UIFont.normalText().withSize(14),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear, isEnabled: false)
        btnResendOtp.titleEdgeInsets.left = 5
        btnResendOtp.alpha = 0.3
        
        btnVerifySignUp.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: self.comingFromPage == "login" ?  LanguageKey.VERIFY_SIGNIN : LanguageKey.VERIFY_SIGNUP), font:UIFont.lblBold().withSize(17), isEnabled: false)
        btnVerifySignUp.alpha = 0.3
        
        btnBack.tintColor = UIColor.textColor()
        
      //  btnResendOtp.tintColor = UIColor.buttonColor()
    }
    
    func errorTfColor(){
        firstTF.layer.borderColor = UIColor.errorColor().cgColor
        secondTF.layer.borderColor = UIColor.errorColor().cgColor
        thirdTF.layer.borderColor = UIColor.errorColor().cgColor
        fourthTF.layer.borderColor = UIColor.errorColor().cgColor
        errorLabel.isHidden = false
    }
    
    func normalTfColor(){
        firstTF.layer.borderColor = UIColor.clear.cgColor
        secondTF.layer.borderColor = UIColor.clear.cgColor
        thirdTF.layer.borderColor = UIColor.clear.cgColor
        fourthTF.layer.borderColor = UIColor.clear.cgColor
        errorLabel.isHidden = true
    }
    
    func filledTfColor(){
        firstTF.layer.borderColor = UIColor.textColor().cgColor
        secondTF.layer.borderColor = UIColor.textColor().cgColor
        thirdTF.layer.borderColor = UIColor.textColor().cgColor
        fourthTF.layer.borderColor = UIColor.textColor().cgColor
        errorLabel.isHidden = true
    }
    
    func clearTF(){
        firstTF.text = ""
        secondTF.text = ""
        thirdTF.text = ""
        fourthTF.text = ""
    }
    
    func invalidateTimer(){
        if let timer = self.timer {
            timer.invalidate()
            self.timer = nil
        }
        self.timerLbl.text = ""
    }
    
    //MARK: Keyboard Function
    @objc func dissmissKeyboard(_ gesture: UITapGestureRecognizer)
    {
        let location = gesture.location(in: view)
        let fields = [firstTF!, secondTF!, thirdTF!, fourthTF!]
        guard !fields.contains(where: { $0.bounds.contains($0.convert(location, from: view)) }) else { return }
        view.endEditing(true)
    }
    
    @objc func updateTimer(){
        print(self.totalTime)
        self.timerLbl.text = self.timeFormatted(self.totalTime) // will show timer
        if totalTime != 0 {
            totalTime -= 1  // decrease counter timer
        } else {
            invalidateTimer()
        }
        if self.totalTime == 119{
            btnResendOtp.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.RESEND_OTP), font:UIFont.normalText().withSize(16),textColor:UIColor.btnBackgroundColor(),backgroundColor:UIColor.clear, isEnabled: true)
            btnResendOtp.alpha = 1.0
        }
    }
    
    func timeFormatted(_ totalSeconds: Int) -> String {
            let seconds: Int = totalSeconds % 60
            let minutes: Int = (totalSeconds / 60) % 60
            return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func goToHomePage(isLoggedIn:Bool = false, isPayment:Bool = false){
        //Set true when signup successful
        //        self.appd.loginPlay = true
        DispatchQueue.main.async{
            if self.appD.fromMiniTabbar {
                self.appD.fromMiniTabbar = false
                self.appD.comingFromChildVc = false
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
                let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
                viewController.delegate = self
                //viewController.isLoggedIn = isLoggedIn
                //viewController.isPayment = isPayment
                viewController.selectedIndex = 0
                viewController.modalPresentationStyle = .fullScreen
                self.appD.resetHomeTableView = true
                self.present(viewController, animated: false)
            }  else if self.appD.comingFromChildVc {
                self.appD.comingFromChildVc = false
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
                }else{
                    guard let tabBarController = self.tabBarController as? PhoenixLoginCreateAccountTabBarController else{
                        return
                    }
                    tabBarController.mainTabbar?.selectedIndex = 0
                    if let selectedViewController = tabBarController.mainTabbar?.selectedViewController as? UINavigationController {
                        selectedViewController.popToRootViewController(animated: true)
                    }
                    self.tabBarController?.dismiss(animated: true, completion: nil)
                }
                /*
                 guard let tabBarController = self.tabBarController as? PhoenixLoginCreateAccountTabBarController else{
                     return
                 }
                 tabBarController.mainTabbar?.selectedIndex = 0
                 if let selectedViewController = tabBarController.mainTabbar?.selectedViewController as? UINavigationController {
                     selectedViewController.popToRootViewController(animated: true)
                 }
                 self.tabBarController?.dismiss(animated: true, completion: nil)
                 */
            }
        }
    }
    
    @IBAction func resendOtpAction(_ sender: UIButton) {
        self.normalTfColor()
        clearTF()
        invalidateTimer()
        self.otpDigitsArray.removeAll()
        self.checkOtpFields()
        self.otpViewModel.resendOtp(mobileNo:self.countryCode + self.mobileNo, eventType: comingFromPage)
    }
    
    @IBAction func btnCloseAction(_ sender: UIButton) {
        DispatchQueue.main.async{
            self.fourthTF.resignFirstResponder()
            self.otpDigitsArray.removeAll()
            self.normalTfColor()
            self.clearTF()
            self.invalidateTimer()
            if self.comingFromPage == "login"{
                self.tabBarController?.selectedIndex = 0
            }else{
                self.tabBarController?.selectedIndex = 1
            }
        }
    }
    
    @IBAction func enterOtpAction(_ sender: UIButton) {
        let fields = [firstTF!, secondTF!, thirdTF!, fourthTF!]
        (fields.first(where: { !$0.hasText }) ?? fourthTF).becomeFirstResponder()
    }
    
    @IBAction func verifySignupAction(_ sender: UIButton) {
        self.otpViewModel.validateOtp(mobileNo: self.countryCode + self.mobileNo, otp: self.otp, eventType: comingFromPage, username: self.fullName)
    }

}

extension PhoenixOTPViewController:UITextFieldDelegate{
    //MARK: UITextField Delegate
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        (textField as? OTPTextField)?.replaceCode(with: string)
        return false
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool{
        textField.resignFirstResponder()
        return true;
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        checkOtpFields()
    }
    
    func checkOtpFields(){
        let fields = [firstTF!, secondTF!, thirdTF!, fourthTF!]
        otpDigitsArray = fields.compactMap { field in
            guard let text = field.text, !text.isEmpty else { return nil }
            return text
        }
        otp = fields.map { $0.text ?? "" }.joined()
        for field in fields {
            field.layer.borderColor = (field.hasText ? UIColor.white : UIColor.clear).cgColor
        }

        if otpDigitsArray.count < 4 {
            btnVerifySignUp.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: self.comingFromPage == "login" ?  LanguageKey.VERIFY_SIGNIN : LanguageKey.VERIFY_SIGNUP), font:UIFont.lblBold().withSize(17), isEnabled: false)
            btnVerifySignUp.alpha = 0.3
        } else {
            btnVerifySignUp.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: self.comingFromPage == "login" ?  LanguageKey.VERIFY_SIGNIN : LanguageKey.VERIFY_SIGNUP), font:UIFont.lblBold().withSize(16), isEnabled: true)
            btnVerifySignUp.alpha = 1.0
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        checkOtpFields()
    }
    
}

class OTPTextField: UITextField {
    weak var previousTextField: OTPTextField?
    weak var nextTextField: OTPTextField?
    var codeDidChange: (() -> Void)?

    private var codeFields: [OTPTextField] {
        var first = self
        while let previous = first.previousTextField { first = previous }
        var fields = [first]
        while let next = fields.last?.nextTextField { fields.append(next) }
        return fields
    }

    // A box always replaces its character, regardless of the caret position.
    func replaceCode(with replacement: String) {
        guard !replacement.isEmpty else {
            deleteBackward()
            return
        }
        let allowed = keyboardType == .numberPad
            ? CharacterSet(charactersIn: "0123456789")
            : CharacterSet.alphanumerics
        guard replacement.unicodeScalars.allSatisfy({ allowed.contains($0) }) else { return }

        let fields = codeFields
        let characters = Array(replacement).map(String.init)
        // AutoFill can deliver the entire code to whichever box has focus.
        let start = characters.count == fields.count ? 0 : fields.firstIndex(of: self) ?? 0
        let targets = Array(fields.dropFirst(start))
        guard characters.count <= targets.count else { return }
        for (field, character) in zip(targets, characters) { field.text = character }
        codeDidChange?()
        sendActions(for: .editingChanged)
        let nextIndex = start + characters.count
        if nextIndex < fields.count {
            fields[nextIndex].becomeFirstResponder()
        } else if let empty = fields.first(where: { !$0.hasText }) {
            empty.becomeFirstResponder()
        } else {
            resignFirstResponder()
        }
    }

    override public func deleteBackward() {
        let target = hasText ? self : previousTextField ?? self
        target.text = ""
        target.codeDidChange?()
        target.sendActions(for: .editingChanged)
        target.becomeFirstResponder()
    }

    @discardableResult
    override func becomeFirstResponder() -> Bool {
        let result = super.becomeFirstResponder()
        if result { selectCharacter() }
        return result
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        selectCharacter()
    }

    private func selectCharacter() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.isFirstResponder else { return }
            self.selectedTextRange = self.textRange(from: self.beginningOfDocument, to: self.endOfDocument)
        }
    }
}
