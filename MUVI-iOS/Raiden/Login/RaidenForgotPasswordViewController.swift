//
//  RaidenForgotPasswordViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 23/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenForgotPasswordViewController: UIViewController {


  @IBOutlet weak var lblPasswordRecovery: UILabel!
  @IBOutlet weak var lblInstruction: UILabel!
  @IBOutlet weak var lblCheckInbox: UILabel!
  @IBOutlet weak var lblCheckInboxDescription: UILabel!
  @IBOutlet weak var btnBack: UIButton!

  @IBOutlet weak var txtEmail: UITextField!

  @IBOutlet weak var btnContinue: UIButton!

  @IBOutlet weak var successView: UIView!
  @IBOutlet weak var imageSuccess: UIImageView!



  var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
  var statusBarStyle: UIStatusBarStyle = .lightContent
  var window: UIWindow!
  var forgotPasswordViewModel = ForgotPasswordViewModel()
  

  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    initialSetup()
    setCallBacks()
    forgotPasswordViewModel.validateToken()
    changeStatusBarStyle()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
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

  //MARK: - Initial Setup
  func initialSetup(){
    self.setBackgroundColor()
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)

    txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText(),attributedPlaceholder: NSAttributedString(string:UDConstant.getLangString(language: Language.TEXT_EMAIL), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
    txtEmail.delegate = self
    txtEmail.tintColor = UIColor.textColor()

    btnContinue.setButtonDefaultProperty(title: UDConstant.getLangString(language: Language.BTN_FORGOT_PASSWORD), font:UIFont.btnTitleLabel())

    self.lblPasswordRecovery.textColor = UIColor.textColor()
    self.lblPasswordRecovery.font = UIFont.lblBold().withSize(24)
    self.lblPasswordRecovery.text = UDConstant.getLangString(language: Language.PASSWORD_RECOVERY).capitalized

    self.lblInstruction.text = UDConstant.getLangString(language: Language.PASSWORD_INSTRUCTION)
    self.lblInstruction.numberOfLines = 2
    self.lblInstruction.textAlignment = .center
    self.lblInstruction.textColor = UIColor.descriptionTextColor()
    self.lblInstruction.font = UIFont.lblNormal().withSize(16)


    self.lblCheckInbox.textColor = UIColor.textColor()
    self.lblCheckInbox.font = UIFont.lblBold().withSize(20)
    self.lblCheckInbox.text = UDConstant.getLangString(language: Language.CHECK_YOUR_INBOX).capitalized

    self.lblCheckInboxDescription.textColor = UIColor.descriptionTextColor()
    self.lblCheckInboxDescription.text = UDConstant.getLangString(language: Language.PASSWORD_SUCCESS_MSG)
    self.lblCheckInboxDescription.font = UIFont.lblNormal().withSize(13)
    self.lblCheckInboxDescription.numberOfLines = 2

    btnBack.tintColor = UIColor.textColor()
    self.successView.backgroundColor = UIColor.clear

    let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
    self.view.addGestureRecognizer(gesture)
  }

  //MARK: - Set Callback Function
  func setCallBacks(){
    forgotPasswordViewModel.showAlert = { alert in
      self.present(alert, animated: true, completion: nil)
    }
    forgotPasswordViewModel.shakeView = { textField in
      self.txtEmail.shakeView()
    }
    forgotPasswordViewModel.makeToast = { message in
      self.view.makeToast(message: message,
                          backgroundColor: nil,
                          messageColor: UIColor.toast_message_Color())
    }

    forgotPasswordViewModel.showSuccess = { success, message in
      if success{
        self.successView.isHidden = false
        self.txtEmail.isHidden = true
        self.lblPasswordRecovery.isHidden = true
        self.lblInstruction.isHidden = true
      }else{
        self.successView.isHidden = true
        self.txtEmail.isHidden = false
        self.lblPasswordRecovery.isHidden = false
        self.lblInstruction.isHidden = false
      }

    }
  }

  //MARK: Button Action
  @IBAction func continueAction(_ sender: UIButton) {
    if successView.isHidden{
      txtEmail.resignFirstResponder()
      self.forgotPasswordViewModel.forgotPassword(emailText: self.txtEmail.text ?? "")
    }else{
      self.dismiss(animated: true, completion: nil)
    }
  }

  //MARK: - Back Action
  @IBAction func btnBackAction(_ sender: Any) {
    self.dismiss(animated: true, completion: nil)
  }

  //MARK: Keyboard Dismiss
  @objc func dissmissKeyboard()
  {
    view.endEditing(true)
  }

}
extension RaidenForgotPasswordViewController:UITextFieldDelegate{
  //MARK: UITextField Delegate
  func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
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
