//
//  PhoenixChangePasswordViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 27/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixChangePasswordViewController: UIViewController {
    @IBOutlet weak var imgWrapView: UIView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var lblFullName: UILabel!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var txtCurrentPassword: UITextField!
    @IBOutlet weak var txtNewPassword: UITextField!
    @IBOutlet weak var txtConfirmPassword: UITextField!
    @IBOutlet weak var btnUpdatePassword: UIButton!
    
    let profileViewModel = ProfileViewModel()
    var noInternetView : PhoenixNoInternetView!
    var alertUtility = AlertUtility()
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setCallBacks()
        self.initialSetup()
        self.configureNavbar()
        self.setupTextField()
        self.setupButton()
        self.setUpLabel()
        self.changeStatusBarStyle()
    }
  override var preferredStatusBarStyle: UIStatusBarStyle {
    return appD.statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appD.themeType {
      case 0: appD.statusBarStyle = .lightContent
      case 1: appD.statusBarStyle = .default
      default: break
    }
    setNeedsStatusBarAppearanceUpdate()
}
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        self.tabBarController?.tabBar.isHidden = true
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
//        self.tabBarController?.tabBar.isHidden = true
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
      if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
        tabBarController.updateAudioStricyPlayerPortion(viewController: self)
      }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
    }
    
    func initialSetup(){
        
        self.setBackgroundColor()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
          let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        profileViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        imgWrapView.layer.cornerRadius = imgWrapView.frame.height/2
        imgWrapView.clipsToBounds = true
        imgWrapView.backgroundColor = UIColor.placeHolderColor()
        profileImageView.image = UIImage(named: "avatarProfile")
        profileImageView.tintColor = UIColor.textColor()
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
    }
    
    func setupTextField(){
       
        txtCurrentPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CURRENT_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtCurrentPassword.isSecureTextEntry = true
        txtCurrentPassword.enablePasswordToggle()
        
        txtNewPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.NEW_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtNewPassword.isSecureTextEntry = true
        txtNewPassword.enablePasswordToggle()
        
        txtConfirmPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CONFIRM_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtConfirmPassword.isSecureTextEntry = true
        txtConfirmPassword.enablePasswordToggle()
    }
    func setupButton(){
        btnUpdatePassword.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE_PASSWORD), font:UIFont.lblBold().withSize(16))
    }
    func setUpLabel(){
        lblFullName.setLabelDefaultProperty(text: UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME),font: UIFont.lblHeader().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
        lblEmail.setLabelDefaultProperty(text: UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL),font: UIFont.normalText().withSize(14),textColor: UIColor.textColor().withAlphaComponent(0.5),textAlignment: .left)
        
    }
    
    
    //MARK: - Confugure the Navigation Bar
    func configureNavbar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        self.navigationController?.navigationBar.backgroundColor = .clear
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PASSWORD), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    //MARK: - Back Action
    @objc func backAction(){
       self.navigationController?.popViewController(animated: true)
    }
    
    
    // MARK:- Set Callback Function
    
    func setCallBacks(){
        profileViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        profileViewModel.showAlertWithMessage = { message, dismis in
            if dismis{
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message)
            }else{
                self.alertUtility.showAlertDefault(vc: self, message: message)
            }
        }
        profileViewModel.makeToast = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        profileViewModel.goToHomePage = { success in
            //TODO: Will change if needed in future
        }

      profileViewModel.noInternet = { success in
        if success {
          if self.noInternetView != nil {
            self.noInternetView.isHidden = false
          }
        }
      }
    }
    
    
    //MARK: Button Action
    @IBAction func cameraButtonAction(_ sender: Any) {
    }
    @IBAction func btnUpdatePasswordAction(_ sender: Any) {
        profileViewModel.validateProfileUpdate(template: TemplateName.Phoenix, fullNameText: UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME), email: UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL), mobileNo: UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO), currentPassword: txtCurrentPassword.text!, newPassword: txtNewPassword.text!, confirmPassword: txtConfirmPassword.text!,profilePictureUrl: "", statusOfChangePassword: true)
    }
    

}

extension PhoenixChangePasswordViewController: UITextFieldDelegate{
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    //scrollling
    func textFieldDidBeginEditing(_ textField: UITextField) {
//        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
//        {
//            animateViewMoving(true, moveValue: 80)
//        }
//        else{
//            animateViewMoving(true, moveValue: 100)
//        }
        
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        // animateViewMoving(false, moveValue: 100)
//        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
//        {
//            animateViewMoving(false, moveValue: 80)
//            
//        }
//        else{
//            animateViewMoving(false, moveValue: 100)
//        }
        
    }
    
    /// animateViewMoving : for animation of uiview
    ///
    /// - Parameters:
    ///   - up: Bool
    ///   - moveValue: CGFloat
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
    
    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }
}

extension PhoenixEditProfileViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.profileViewModel.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
//            self.profileViewModel.callForProfileContent()
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.profileViewModel.isInternetAvailable = isInternetAvailable
    }
    
    
}
