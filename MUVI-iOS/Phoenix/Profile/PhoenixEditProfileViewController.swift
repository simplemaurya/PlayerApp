//
//  PhoenixEditProfileViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 27/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixEditProfileViewController: UIViewController {
    @IBOutlet weak var imgWrapView: UIView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var lblProfilePicture: UILabel!
    @IBOutlet weak var lblFullName: UILabel!
    @IBOutlet weak var txtFullName: UITextField!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var btnUpdateProfile: UIButton!
    @IBOutlet weak var btnChangePassword: UIButton!
    @IBOutlet weak var lblProfileName: UILabel!
    @IBOutlet weak var lblProfileEmail: UILabel!
    @IBOutlet weak var lblProfileMobileNo: UILabel!
    
    @IBOutlet weak var lblMobileNo: UILabel!
    @IBOutlet weak var txtMobileNo: UITextField!
    @IBOutlet weak var editProfileStackView: UIStackView!
    @IBOutlet weak var editProfileBtn: UIStackView!
    @IBOutlet weak var changePasswordStackView: UIStackView!
    @IBOutlet weak var changePasswordBtn: UIStackView!
    
    @IBOutlet weak var nameStackView: UIStackView!
    @IBOutlet weak var emailStackView: UIStackView!
    @IBOutlet weak var mobileStackView: UIStackView!
    @IBOutlet weak var txtCurrentPassword: UITextField!
    @IBOutlet weak var txtNewPassword: UITextField!
    @IBOutlet weak var txtConfirmPassword: UITextField!
    @IBOutlet weak var btnUpdatePassword: UIButton!
    
    @IBOutlet weak var bottomSheetoverlay: UIView!
    
    let profileViewModel = ProfileViewModel()
    var noInternetView : PhoenixNoInternetView!
    var alertUtility = AlertUtility()
    var currentTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT)
    var profileImageUrl = ""
    var profilePicUpdated = false
    var selectedImage:UIImage?
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setCallBacks()
        initialSetup()
        setupTextField()
        setupButton()
        setUpLabel()
        hideFieldsAccordingAuthSetting()
        imgWrapView.layer.cornerRadius = imgWrapView.frame.height/2
       // imgWrapView.clipsToBounds = true
        changeStatusBarStyle()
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        bottomSheetoverlay.isHidden = true

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(getNotificationInfo(notification:)),
            name: Notification.Name(rawValue: "FCM_Content_Info"),
            object: nil
        )

        configureNavbar(currentTitle)

        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        configureNavbar(currentTitle)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
//        self.tabBarController?.tabBar.isHidden = false
        let def = UserDefaults.standard
        if let audioMini = def.string(forKey: "showMini") {
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = false
        }
    }
    
    func initialSetup(){
        //self.navigationBar.isTranslucent = false
        if self.appD.targetName == "Sigma" {
            self.view.bindToKeyboard()
        }
        self.setBackgroundColor()
        self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT))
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
//        profileImageView.image = UIImage(named: "avatarProfile")
//        profileImageView.tintColor = UIColor.textColor()
        
        if self.profileImageUrl != "" && !profileImageUrl.contains("/no-image."){
            profileImageView.kf.setImage(with: URL(string: profileImageUrl), placeholder: nil, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
            profileImageView.contentMode = .scaleAspectFill
        }else{
            profileImageView.backgroundColor = UIColor.placeHolderColor()
            profileImageView.image = UIImage(named: "avatarProfile")
            profileImageView.tintColor = UIColor.textColor()
            profileImageView.contentMode = .center
        }
        
        self.lblProfilePicture.isHidden = true
        self.changePasswordStackView.isHidden = true
        self.changePasswordBtn.isHidden = true
        
        self.txtCurrentPassword.delegate = self
        self.txtNewPassword.delegate = self
        self.txtConfirmPassword.delegate = self
        
        self.txtFullName.delegate = self
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
    }
    
    func setupTextField(){
        txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string: UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor()]))
        txtEmail.isUserInteractionEnabled = false
    
        txtMobileNo.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string: UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor()]))
        if self.appD.targetName == "Sigma" {
//            txtMobileNo.keyboardType = .numberPad
            txtMobileNo.autocorrectionType = .no
            txtMobileNo.spellCheckingType = .no
            txtMobileNo.isUserInteractionEnabled = true
        } else {
            txtMobileNo.isUserInteractionEnabled = false
        }
        //txtFullName.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor()]))
        
        txtFullName.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16))
        txtFullName.text = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
        txtFullName.autocorrectionType = UITextAutocorrectionType.no
        txtFullName.tintColor = UIColor.textColor()
        
        txtCurrentPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CURRENT_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtCurrentPassword.isSecureTextEntry = true
        txtCurrentPassword.tintColor = UIColor.textColor()
        txtCurrentPassword.enablePasswordToggle()

        txtNewPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.NEW_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtNewPassword.isSecureTextEntry = true
        txtNewPassword.tintColor = UIColor.textColor()
        txtNewPassword.enablePasswordToggle()
        
        txtConfirmPassword.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.CONFIRM_PASSWORD), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        txtConfirmPassword.isSecureTextEntry = true
        txtConfirmPassword.tintColor = UIColor.textColor()
        txtConfirmPassword.enablePasswordToggle()

        for textField in [txtCurrentPassword, txtNewPassword, txtConfirmPassword] {
            textField?.addTarget(self, action: #selector(updatePasswordButtonState), for: [.editingChanged, .editingDidEnd])
        }
    }
    func setupButton(){
        cameraButton.layer.cornerRadius = cameraButton.frame.size.height/2
        cameraButton.backgroundColor = UIColor.buttonColor()
        
        btnChangePassword.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PASSWORD), font:UIFont.lblBold().withSize(15),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear)
        
        btnUpdateProfile.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE), font:UIFont.lblBold().withSize(17), isEnabled: false)
        btnUpdateProfile.alpha = 0.3
        
        btnUpdatePassword.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE_PASSWORD), font:UIFont.lblBold().withSize(16))
        btnUpdatePassword.addTarget(self, action: #selector(btnUpdatePasswordAction), for: .touchUpInside)
        updatePasswordButtonState()
    }

    @objc private func updatePasswordButtonState() {
        let hasAllPasswords = [txtCurrentPassword, txtNewPassword, txtConfirmPassword].allSatisfy {
            !($0?.text ?? "").isEmpty
        }
        btnUpdatePassword.isEnabled = hasAllPasswords
        btnUpdatePassword.alpha = hasAllPasswords ? 1.0 : 0.3
    }
    func setUpLabel(){
        lblProfilePicture.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.PROFILE_PICTURE).uppercased(),font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .left)
        lblEmail.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS).uppercased(),font: UIFont.lblNormal().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        lblFullName.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.FULL_NAME).uppercased(),font: UIFont.lblNormal().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        lblProfileName.setLabelDefaultProperty(text: UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME),font: UIFont.lblBold().withSize(17),textColor: UIColor.textColor(),textAlignment: .left)
        lblProfileEmail.setLabelDefaultProperty(text: UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL),font: UIFont.lblNormal().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        lblProfileMobileNo.setLabelDefaultProperty(text: UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO),font: UIFont.lblNormal().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        lblMobileNo.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.MOBILE).uppercased(),font: UIFont.lblNormal().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
    }
    
    func hideFieldsAccordingAuthSetting(){
        
        let isEmailEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_EMAIL) == "1"
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
        let isEmailAvailable = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL) != ""
        let isMobileAvailable = UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO) != ""
        
        if (isEmailEnabled) {
            mobileStackView.isHidden = !isMobileAvailable
            emailStackView.isHidden = !isEmailAvailable
            nameStackView.isHidden = false
            btnChangePassword.isHidden = false
            if (UserDefaults.standard.value(forKey: "isSSOLoggedIn") as? Bool ?? false) == true{
                    btnChangePassword.isEnabled = false
                    btnChangePassword.isUserInteractionEnabled = false
                    btnChangePassword.alpha = 0.3
            }
            else{
                btnChangePassword.isEnabled = true
                btnChangePassword.isUserInteractionEnabled = true
                btnChangePassword.alpha = 1
            }
            lblProfileEmail.isHidden = !isEmailAvailable
            lblProfileMobileNo.isHidden = !isMobileAvailable
        } else if isMobileEnabled {
            emailStackView.isHidden = !isEmailAvailable
            nameStackView.isHidden = false
            btnChangePassword.isHidden = true
            mobileStackView.isHidden = !isMobileAvailable
            lblProfileEmail.isHidden = !isEmailAvailable
            lblProfileMobileNo.isHidden = !isMobileAvailable
            
            // Check if mobile OTP is enabled
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_OTP) == "1" {
                print("Phone Enabled and OTP Enabled For Login and Register")
            }
            
            // Check if mobile email is optional
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL) == "1" {
                emailStackView.isHidden = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL) != "" ? false : true
            }
            
            // Check if mobile email is mandatory
            if UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE_EMAIL_MANDATORY) == "1" {
                print("Phone Enabled and Email is Mandatory Enabled For Login and Register")
                emailStackView.isHidden = !isEmailAvailable
            }
        }
        
        /*
         switch UDConstant.getStringFromDefaults(key: UDKey.AUTH_SETTING_TYPE){
         case "1":
             emailStackView.isHidden = false
             nameStackView.isHidden = false
             btnChangePassword.isHidden = false
             mobileStackView.isHidden = true
             lblProfileEmail.isHidden = false
             lblProfileMobileNo.isHidden = true
         case "12":
             emailStackView.isHidden = false
             nameStackView.isHidden = false
             btnChangePassword.isHidden = false
             mobileStackView.isHidden = false
             lblProfileEmail.isHidden = false
             lblProfileMobileNo.isHidden = true
         case "3":
             emailStackView.isHidden = true
             nameStackView.isHidden = false
             btnChangePassword.isHidden = true
             mobileStackView.isHidden = false
             lblProfileEmail.isHidden = true
             lblProfileMobileNo.isHidden = false
         case "34":
             emailStackView.isHidden = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL) != "" ? false : true
             nameStackView.isHidden = false
             btnChangePassword.isHidden = true
             mobileStackView.isHidden = false
             lblProfileEmail.isHidden = true
             lblProfileMobileNo.isHidden = false
         case "35":
             emailStackView.isHidden = false
             nameStackView.isHidden = false
             btnChangePassword.isHidden = true
             mobileStackView.isHidden = false
             lblProfileEmail.isHidden = true
             lblProfileMobileNo.isHidden = false
         default: break
         }
         */
    }
    // MARK:- Set Callback Function
    
    func setCallBacks(){
        profileViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        profileViewModel.showAlertWithMessage = { message, dismis in
            if dismis {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message, isPushed: true)
            }else{
                self.alertUtility.showAlertDefault(vc: self, message: message)
            }
        }
        profileViewModel.showToastWithMessage = { message, dismis in
            if dismis {
                self.view.makeToast(message: message, duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self.navigationController?.popViewController(animated: true)
                }
            }else{
                self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        profileViewModel.goToHomePage = { success in
            //TODO: Will change if needed in future
        }
        
        profileViewModel.makeToast = { message in
            self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
      profileViewModel.noInternet = { success in
        if success {
          if self.noInternetView != nil {
            self.noInternetView.isHidden = false
          }
        }
      }
        
        profileViewModel.navigateToEditProfile = { success in
            if success {
                //MARK: Hide change password field, show edit field
                self.changePasswordStackView.isHidden = true
                self.changePasswordBtn.isHidden = true
                self.cameraButton.isHidden = false
                self.editProfileStackView.isHidden = false
                self.editProfileBtn.isHidden = false
                self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT))
                self.currentTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT)
            }
        }
    }
    
    func configureNavbar(_ title: String, isenabled: Bool = true) {
        guard let navigationController = self.navigationController else {
            return
        }

        let navigationBar = navigationController.navigationBar

        navigationController.setNavigationBarHidden(false, animated: false)

        let barColor = UIColor.appbackgroundColor()

        // Configure an opaque native navigation bar.
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = barColor
        appearance.backgroundEffect = nil
        appearance.shadowColor = .clear

        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance

        if #available(iOS 15.0, *) {
            navigationBar.compactScrollEdgeAppearance = appearance
        }

        navigationBar.isTranslucent = false
        navigationBar.backgroundColor = barColor
        navigationBar.barTintColor = barColor
        navigationBar.tintColor = UIColor.textColor()

        // Back button.
        let backButton = UIBarButtonItem(
            image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate),
            style: .plain,
            target: self,
            action: #selector(backAction)
        )
        backButton.tintColor = UIColor.textColor()

        // Navigation title.
        let titleButton = UIButton(type: .custom)
        titleButton.frame = CGRect(x: 0, y: 0, width: 200, height: 30)
        titleButton.contentHorizontalAlignment = .left
        titleButton.backgroundColor = .clear
        titleButton.setTitle(title, for: .normal)
        titleButton.titleLabel?.font = UIFont.lblBold().withSize(18)
        titleButton.setTitleColor(UIColor.navTitleColor(), for: .normal)

        let titleItem = UIBarButtonItem(customView: titleButton)

        // Disable the shared Liquid Glass background on iOS 26+.
        if #available(iOS 26.0, *) {
            backButton.hidesSharedBackground = true
            titleItem.hidesSharedBackground = true
        }

        navigationItem.leftBarButtonItems = [
            backButton,
            titleItem
        ]

        if !isenabled {
            navigationItem.setLeftBarButtonItems(isEnabled: false)
            titleButton.setTitleColor(.gray, for: .normal)
        }

        // Apply the existing project-level helper last.
        navigationItem.removeBarButtonGlass()
    }

    //MARK: - Back Action
    @objc func backAction(){
        if currentTitle == LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT) {
            self.navigationController?.popViewController(animated: true)
        }
        else if currentTitle == LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PASSWORD) {
            //MARK: Hide change password field, show edit field
            self.changePasswordStackView.isHidden = true
            self.changePasswordBtn.isHidden = true
            self.cameraButton.isHidden = false
            self.editProfileStackView.isHidden = false
            self.editProfileBtn.isHidden = false
            configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT))
            currentTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT)
            if self.selectedImage != nil{
                self.profileImageView.image = selectedImage
                self.profileImageView.contentMode = .scaleAspectFill
            }
        }
    }
    
    //MARK: Button Action
    @IBAction func cameraButtonAction(_ sender: Any) {
        self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT), isenabled: false)
        
        let viewcontroller = CameraSheetViewController(nibName: "CameraBottomSheetView", bundle: nil)
        self.view.addSubview(viewcontroller.view)
        viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        viewcontroller.delegate = self
        NSLayoutConstraint.activate([
            viewcontroller.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            viewcontroller.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            viewcontroller.view.topAnchor.constraint(equalTo: self.view.topAnchor,constant: 0),
            viewcontroller.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
        viewcontroller.didMove(toParent: self)
        self.bottomSheetoverlay.isHidden = false
       // self.view.addSubview(viewcontroller.view)
        self.addChild(viewcontroller)
        
        /*
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : CameraSheetViewController = storyboard.instantiateViewController(withIdentifier: "CameraSheetViewController") as! CameraSheetViewController
        viewController.modalPresentationStyle = .overFullScreen
        if #available(iOS 13.0, *) {
            viewController.isModalInPresentation = true
        }
        self.present(viewController, animated: false)
        */
    }
    
    @IBAction func btnChangePasswordAction(_ sender: Any) {
        /*
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : PhoenixChangePasswordViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHANGE_PASSWORD_VIEW_CONTROLLER) as! PhoenixChangePasswordViewController
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.navigationController?.pushViewController(viewController, animated: true)
        */
        
        //MARK: Show change password field, hide edit field
        self.txtCurrentPassword.text = ""
        self.txtNewPassword.text = ""
        self.txtConfirmPassword.text = ""
        self.updatePasswordButtonState()
        self.changePasswordStackView.isHidden = false
        self.changePasswordBtn.isHidden = false
        self.cameraButton.isHidden = true
        self.editProfileStackView.isHidden = true
        self.editProfileBtn.isHidden = true
        self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PASSWORD))
        self.currentTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PASSWORD)
        if self.profileImageUrl != "" && !profileImageUrl.contains("/no-image."){
            profileImageView.kf.setImage(with: URL(string: profileImageUrl), placeholder: nil, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
            profileImageView.contentMode = .scaleAspectFill
        }else{
            profileImageView.backgroundColor = UIColor.placeHolderColor()
            profileImageView.image = UIImage(named: "avatarProfile")
            profileImageView.tintColor = UIColor.textColor()
            profileImageView.contentMode = .center
        }
    }
    @IBAction func btnUpdateProfileAction(_ sender: Any) {
        view.endEditing(true)
        if profilePicUpdated{
//            let path = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
//            let documentDirectory = URL(fileURLWithPath: path)
//            var updateImageUrl = path.appending("/image.png")
//            updateImageUrl = "file://\(updateImageUrl)"
          
          let path = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
          let imagePath = path.appending("/image.png")
          let imageURL = URL(fileURLWithPath: imagePath)

          guard let originalImage = UIImage(contentsOfFile: imageURL.path) else {
              print("Failed to load image")
              return
          }
          let resizedImage = resizeImage(originalImage, maxSize: 1024)

          // Convert PNG → JPEG (70% quality)
          guard let compressedData = resizedImage.jpegData(compressionQuality: 0.7) else {
              return
          }
          
          let compressedImagePath = path.appending("/image_compressed.jpg")
          let compressedImageURL = URL(fileURLWithPath: compressedImagePath)
          let updateImageUrl = "file://\(compressedImagePath)"

          do {
              try compressedData.write(to: compressedImageURL)
              print("Compressed image saved at:", compressedImageURL)
          } catch {
              print("Error saving image:", error)
          }
          
            // miniVideoUrl = URL(string: updateVideoUrl)
            if self.appD.targetName == "Sigma" {
                profileViewModel.validateProfileUpdate(template: TemplateName.Phoenix, fullNameText: txtFullName.text!, email: txtEmail.text!, mobileNo: txtMobileNo.text!, currentPassword: "", newPassword: "", confirmPassword: "",profilePictureUrl: updateImageUrl, statusOfChangePassword: false)
            } else {
                profileViewModel.validateProfileUpdate(template: TemplateName.Phoenix, fullNameText: txtFullName.text!, email: txtEmail.text!, mobileNo: "", currentPassword: "", newPassword: "", confirmPassword: "",profilePictureUrl: updateImageUrl, statusOfChangePassword: false)
            }
        }else{
            if self.appD.targetName == "Sigma" {
                profileViewModel.validateProfileUpdate(template: TemplateName.Phoenix, fullNameText: txtFullName.text!, email: txtEmail.text!, mobileNo: txtMobileNo.text!, currentPassword: "", newPassword: "", confirmPassword: "",profilePictureUrl: "", statusOfChangePassword: false)
            } else {
                profileViewModel.validateProfileUpdate(template: TemplateName.Phoenix, fullNameText: txtFullName.text!, email: txtEmail.text!, mobileNo: "", currentPassword: "", newPassword: "", confirmPassword: "",profilePictureUrl: "", statusOfChangePassword: false)
            }
        }
    }
    
 
}

extension PhoenixEditProfileViewController: UITextFieldDelegate{
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == txtMobileNo {
            if let selectedRange = textField.selectedTextRange {

                let cursorPosition = textField.offset(from: textField.beginningOfDocument, to: selectedRange.start)

                print("\(cursorPosition)")
                if let selectedRange = textField.selectedTextRange {

                    if let newPosition = textField.position(from: selectedRange.start, offset: -1) {
                        textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
                    }
                }
                
            }
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == txtFullName || textField == txtMobileNo {
            btnUpdateProfile.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE), font:UIFont.lblBold().withSize(16), isEnabled: true)
            btnUpdateProfile.alpha = 1.0
           
            if range.location == 0 && string.length == 0 {
                txtFullName.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.FULL_NAME), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
//                txtMobileNo.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.MOBILE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
            }
        }
        return true
    }
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        if textField.text == UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME) || textField.text == UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO) {
            btnUpdateProfile.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE), font:UIFont.lblBold().withSize(17), isEnabled: false)
            btnUpdateProfile.alpha = 0.3
        }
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
    
    @objc func dissmissKeyboard(){
        view.endEditing(true)
    }
}

extension PhoenixChangePasswordViewController: NoInternetConnectionViewDelegate {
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


//MARK: - Change Password
extension PhoenixEditProfileViewController {
    @objc func btnUpdatePasswordAction() {
        profileViewModel.validateProfileUpdate(template: TemplateName.Phoenix, fullNameText: UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME), email: UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL), mobileNo: UDConstant.getStringFromDefaults(key: UDKey.MOBILE_NO), currentPassword: txtCurrentPassword.text!, newPassword: txtNewPassword.text!, confirmPassword: txtConfirmPassword.text!, profilePictureUrl: "", statusOfChangePassword: true)
    }
}

extension PhoenixEditProfileViewController:PickerViewDelegate{
    func imagePicked(image: UIImage) {
        DispatchQueue.main.async {
            self.selectedImage = image
            self.profileImageView.image = image
            self.profileImageView.contentMode = .scaleAspectFill
            self.btnUpdateProfile.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE), font:UIFont.lblBold().withSize(16), isEnabled: true)
            self.btnUpdateProfile.alpha = 1.0
            self.profilePicUpdated = true
        }        
    }
    
    func closeButtonTapped() {
        self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_ACCOUNT), isenabled: true)
        self.bottomSheetoverlay.isHidden = true
    }
}
