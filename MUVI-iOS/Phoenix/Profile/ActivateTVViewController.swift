//
//  ActivateTVViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 12/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class ActivateTVViewController: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var navTitle: UILabel!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var checkIconView: UIView!
    @IBOutlet weak var enterCodeText: UILabel!
    @IBOutlet weak var firstTF: OTPTextField!
    @IBOutlet weak var secondTF: OTPTextField!
    @IBOutlet weak var thirdTF: OTPTextField!
    @IBOutlet weak var fourthTF: OTPTextField!
    @IBOutlet weak var codeView: UIView!
    //   @IBOutlet weak var codeStackView: UIStackView!
    @IBOutlet weak var descriptionTxt: UILabel!
    @IBOutlet weak var emailLbl: UILabel!
 //   @IBOutlet weak var emailStackView: UIStackView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var btnActivateTV: UIButton!
    @IBOutlet weak var instructionText1: UILabel!
    @IBOutlet weak var instructionText2: UILabel!
 //   @IBOutlet weak var instStackView: UIStackView!
    
 //   @IBOutlet weak var buttonStackView: UIStackView!
    @IBOutlet weak var checkIcon: UIImageView!
 
    @IBOutlet weak var stackTopConst: NSLayoutConstraint!
    @IBOutlet weak var stackBottomConst: NSLayoutConstraint!
    var appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var otpDigitsArray = [String]()
    var showError = false
    var otp = ""
    var profileViewModel = ProfileViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setupLabel()
        setupButton()
        setupTextField()
        setupCallBacks()
        changeStatusBarStyle()
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector:#selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
   
            if stackBottomConst.constant != 20{
                stackBottomConst.constant = 20
            }
            stackTopConst.constant = 50
            stackBottomConst.constant += keyboardSize.height - 40
//            if showError{
//                stackBottomConst.constant += keyboardSize.height - 50
//            }else{
//                stackBottomConst.constant += keyboardSize.height - 40
//            }
            }
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        stackBottomConst.constant = 20
        stackTopConst.constant = 150
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.containerView.removeKeyboard()
        self.updateAudioMiniViewForProfile()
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
        checkIcon.image = UIImage.gifImageWithName("check")
        checkIcon.backgroundColor = .appbackgroundColor()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
 
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.view.window?.backgroundColor = UIColor.appbackgroundColor()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard(_:)))
        gesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(gesture)
        
        
    }
    
    func setupCallBacks(){
    
        self.profileViewModel.showToastWithMessage = { message, success in
          if success {
              self.btnBack.isHidden = true
              self.navTitle.isHidden = true
              self.enterCodeText.isHidden = true
              self.instructionText1.isHidden = true
              self.instructionText2.isHidden = true
              self.codeView.isHidden = true
              self.stackTopConst.constant = 200
              self.checkIconView.isHidden = false
              self.btnActivateTV.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DONE), font:UIFont.lblBold().withSize(17), isEnabled: true)

          }else{
          //  self.btnActivateTV.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_DEVICE), font:UIFont.lblBold().withSize(17), isEnabled: false)
          //  self.btnActivateTV.alpha = 0.3
            self.showError = true
            self.errorTfColor()
          }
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
      //  firstTF.tintColor = UIColor.textColor()
        firstTF.previousTextField = nil
        firstTF.nextTextField = secondTF
        if #available(iOS 12.0, *) {
            firstTF.textContentType = .oneTimeCode
        } else {
            firstTF.textContentType = .none
        }
        
        secondTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
      //  secondTF.tintColor = UIColor.textColor()
        secondTF.previousTextField = firstTF
        secondTF.nextTextField = thirdTF
        secondTF.isUserInteractionEnabled = true
        if #available(iOS 12.0, *) {
            secondTF.textContentType = .oneTimeCode
        } else {
            secondTF.textContentType = .none
        }
        
        thirdTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
       // thirdTF.tintColor = UIColor.textColor()
        thirdTF.previousTextField = secondTF
        thirdTF.nextTextField = fourthTF
        thirdTF.isUserInteractionEnabled = true
        if #available(iOS 12.0, *) {
            thirdTF.textContentType = .oneTimeCode
        } else {
            thirdTF.textContentType = .none
        }
        
        fourthTF.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(20),textColor: .textColor())
      //  fourthTF.tintColor = UIColor.textColor()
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
        navTitle.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_TV),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .center)
        enterCodeText.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.ENTER_TV_CODE),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .center)
        descriptionTxt.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.LOGIN_TV_ACCOUNT_TEXT),font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        emailLbl.setLabelDefaultProperty(text:UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL) != "" ? UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL) : UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO),font: UIFont.normalText().withSize(14),textColor: UIColor.buttonColor(),textAlignment: .center)
        errorLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.INCORRECT_CODE),font: UIFont.normalText().withSize(14),textColor: UIColor.errorColor(),textAlignment: .center)
        instructionText1.setLabelDefaultProperty(text:"\u{2022} \(LanguageTranslation.shared.getLangString(key: LanguageKey.TV_LOGIN_INST1))",font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        instructionText2.setLabelDefaultProperty(text:"\u{2022} \(LanguageTranslation.shared.getLangString(key: LanguageKey.TV_LOGIN_INST2))",font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
    }
    
    func setupButton(){
        
        btnActivateTV.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_DEVICE), font:UIFont.lblBold().withSize(17), isEnabled: false)
        btnActivateTV.alpha = 0.3
        
        btnBack.tintColor = UIColor.textColor()
        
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
    
    //MARK: Keyboard Function
    @objc func dissmissKeyboard(_ gesture: UITapGestureRecognizer)
    {
        let location = gesture.location(in: view)
        let fields = [firstTF!, secondTF!, thirdTF!, fourthTF!]
        guard !fields.contains(where: { $0.bounds.contains($0.convert(location, from: view)) }) else { return }
        view.endEditing(true)
    }
    
    func navigateToHomePage(){
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnCloseAction(_ sender: UIButton) {
        DispatchQueue.main.async{
            self.fourthTF.resignFirstResponder()
            self.otpDigitsArray.removeAll()
            self.normalTfColor()
            self.clearTF()            
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func activateDeviceAction(_ sender: UIButton) {
        if sender.currentTitle == LanguageTranslation.shared.getLangString(key: LanguageKey.DONE){
           // self.tabBarController?.selectedIndex = 0
            self.navigationController?.popViewController(animated: true)
        }else{
            self.profileViewModel.verifySigninCode(tvCode: self.otp)
        }
    }
    
    @IBAction func enterOtpAction(_ sender: UIButton) {
        let fields = [firstTF!, secondTF!, thirdTF!, fourthTF!]
        (fields.first(where: { !$0.hasText }) ?? fourthTF).becomeFirstResponder()
    }
}

extension ActivateTVViewController:UITextFieldDelegate{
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
        guard !codeView.isHidden else { return }
        let fields = [firstTF!, secondTF!, thirdTF!, fourthTF!]
        otpDigitsArray = fields.compactMap { field in
            guard let text = field.text, !text.isEmpty else { return nil }
            return text
        }
        otp = fields.map { $0.text ?? "" }.joined()
        for field in fields {
            field.layer.borderColor = (field.hasText ? UIColor.white : UIColor.clear).cgColor
        }
        let complete = fields.allSatisfy { ($0.text ?? "").count == 1 }
        btnActivateTV.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVATE_DEVICE), font: UIFont.lblBold().withSize(complete ? 16 : 17), isEnabled: complete)
        btnActivateTV.alpha = complete ? 1.0 : 0.3
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        checkOtpFields()
    }
    
}
