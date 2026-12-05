//
//  PhoenixContactUSViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import IQKeyboardManager

class PhoenixContactUSViewController: UIViewController {
    
    @IBOutlet weak var lblShortDesc: UILabel!
    @IBOutlet weak var lblContactUs: UILabel!
    @IBOutlet weak var btnSubmit: UIButton!
    @IBOutlet weak var tvMessage: UITextView!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtName: UITextField!
    @IBOutlet weak var txtLastName: UITextField!
    @IBOutlet var bottomView: UIView!
    @IBOutlet var scrollView: UIScrollView!
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var activityIndicator:NVActivityIndicatorView!
    var alertUtility = AlertUtility()
    var contactUSViewModel = ContactUSViewModel()
    var tvMessageBeginEdit = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Set keyboard
        IQKeyboardManager.shared().isEnabled = true
        IQKeyboardManager.shared().isEnableAutoToolbar = false
        
        self.setupUI()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavBar()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.popViewController(animated: true)
    }
    
    override func viewDidAppear(_ animated: Bool) {
      super.viewDidAppear(animated)
      self.updateTabbarStickyPlayerView()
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
    
    func setupUI() {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        self.setupCallBack()
        //self.configureNavBar()
        self.setBackgroundColor()
        self.changeStatusBarStyle()
        
        self.txtName.delegate = self
        self.txtLastName.delegate = self
        self.txtEmail.delegate = self
        self.tvMessage.delegate = self
        
        self.btnSubmit.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.BTN_SEND), font:UIFont.btnTitleLabel(),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
        self.lblContactUs.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.LETS_TALK).uppercased(),font: UIFont.normalText().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        self.lblShortDesc.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTACT_US_DESC),font: UIFont.normalText().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        self.txtEmail.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ID), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        self.txtName.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.FIRST_NAME).capitalized, attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        self.txtLastName.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.LAST_NAME).capitalized, attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        self.tvMessage.setTextViewDefaultProperty(font:UIFont.normalText().withSize(16))
        self.tvMessage.tintColor = UIColor.textColor()
        self.tvMessage.leftSpace()
        self.tvMessage.text = LanguageTranslation.shared.getLangString(key: LanguageKey.TEXT_MESSAGE)
        self.tvMessage.textColor = UIColor.textColor().withAlphaComponent(0.5)
        self.tvMessage.selectedTextRange = self.tvMessage.textRange(from: self.tvMessage.beginningOfDocument, to: self.tvMessage.beginningOfDocument)
       
        let gesture = UITapGestureRecognizer(target: self, action: #selector(self.dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(doneButtonTapped))
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.setItems([flexibleSpace, doneButton], animated: false)
        self.tvMessage.inputAccessoryView = toolbar
    }
    
//    private func configureNavBar(){
//        self.navigationController?.navigationBar.isTranslucent = false
//        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
//        self.navigationController?.setNavigationBarHidden(false, animated: true)
//        
//        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back"), style: .plain,target: self , action: #selector(self.backAction))
//        backButton.tintColor = UIColor.textColor()
//
//        let vcTitleLabelButton = UIButton(type: .custom)
//        vcTitleLabelButton.contentHorizontalAlignment = .left
//        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
//        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTACT_US), for: .normal)
//        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
//        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
//        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
//        
//        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
//        self.navigationItem.removeBarButtonGlass()
//    }
    
    private func configureNavBar() {
        guard let navigationController = self.navigationController else {
            return
        }

        navigationController.setNavigationBarHidden(false, animated: false)

        let navBar = navigationController.navigationBar

        // Configure the navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.navBarColor()
        appearance.backgroundEffect = nil
        appearance.shadowColor = .clear

        navBar.standardAppearance = appearance
        navBar.scrollEdgeAppearance = appearance
        navBar.compactAppearance = appearance

        if #available(iOS 15.0, *) {
            navBar.compactScrollEdgeAppearance = appearance
        }

        navBar.isTranslucent = false
        navBar.tintColor = UIColor.textColor()

        // Back button
        let backButton = UIBarButtonItem(
            image: UIImage(named: "Icon_back"),
            style: .plain,
            target: self,
            action: #selector(backAction)
        )
        backButton.tintColor = UIColor.textColor()

        // Contact Us title
        let titleButton = UIButton(type: .custom)
        titleButton.contentHorizontalAlignment = .left
        titleButton.frame = CGRect(x: 0, y: 0, width: 100, height: 24)

        titleButton.setTitle(
            LanguageTranslation.shared.getLangString(
                key: LanguageKey.CONTACT_US
            ),
            for: .normal
        )
        titleButton.titleLabel?.font = UIFont.lblBold().withSize(18)
        titleButton.setTitleColor(UIColor.navTitleColor(), for: .normal)

        let titleBarButton = UIBarButtonItem(customView: titleButton)

        // Disable Liquid Glass shared backgrounds on iOS 26+
        if #available(iOS 26.0, *) {
            backButton.hidesSharedBackground = true
            titleBarButton.hidesSharedBackground = true
        }

        // Assign navigation items
        navigationItem.leftBarButtonItems = [
            backButton,
            titleBarButton
        ]
    }
    
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
    
    @objc func doneButtonTapped() {
        self.scrollView.setContentOffset(CGPoint.zero, animated: true)
        self.tvMessage.resignFirstResponder()
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }

    /// subMitButton : Submit Button Function
    /// - Returns: Void
    @IBAction func sendButtonAction(_ sender: Any) {
        self.txtName.resignFirstResponder()
        self.txtLastName.resignFirstResponder()
        self.txtEmail.resignFirstResponder()
        self.tvMessage.resignFirstResponder()
        contactUSViewModel.sendMessage(firstname: self.txtName.text ?? "", lastname: self.txtLastName.text ?? "", email: txtEmail.text ?? "", message: tvMessage.text ?? "")
    }
}

//MARK: - Callbacks
extension PhoenixContactUSViewController {
    func setupCallBack(){
        contactUSViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        contactUSViewModel.popViewController = { textField in
            self.tabBarController?.selectedIndex = 0
        }
        
        contactUSViewModel.makeToast = { message in
            self.view.makeToast(message: message,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
    }
}

//MARK: - TextField
extension PhoenixContactUSViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {}
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        textField.resignFirstResponder()
        return true
        
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        self.tvMessageBeginEdit = false
    }
    
    @objc func dissmissKeyboard() {
        view.endEditing(true)
    }
}

//MARK: - TextView
extension PhoenixContactUSViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {}
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText:String = textView.text
        let updatedText = (currentText as NSString).replacingCharacters(in: range, with: text)
        
        if updatedText.isEmpty {
            textView.text = LanguageTranslation.shared.getLangString(key: LanguageKey.TEXT_MESSAGE)
            textView.textColor = UIColor.textColor().withAlphaComponent(0.5)
            //textView.font = UIFont.btnTitleLabel()
            textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
        }
        else if textView.textColor == UIColor.textColor().withAlphaComponent(0.5) && !text.isEmpty {
            textView.textColor = UIColor.textColor()
            textView.font = UIFont.normalText()
            textView.text = text
        }
        else {
            return true
        }
        
        return false
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
       self.tvMessageBeginEdit = true
       
       if textView == tvMessage {
           if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S {
               animateViewMoving(true, moveValue: 10)
           }
       }
    }
   
    func textViewDidEndEditing (_ textView: UITextView) {
        if textView == tvMessage {
            if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S {
                animateViewMoving(false, moveValue: 10)
            }
        }
    }
    
    func textViewDidChangeSelection(_ textView: UITextView) {
        if self.view.window != nil {
            if textView.textColor == UIColor.textColor().withAlphaComponent(0.5) {
                textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
            }
        }
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        guard self.tvMessageBeginEdit == true else {
            return
        }
        
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else {
            // if keyboard size is not available for some reason, dont do anything
            return
        }
        
        if #available(iOS 13.0, *) {
            // self.view.frame.origin.y = 0 - (keyboardSize.height - self.bottomView.frame.size.height) //0 - keyboardSize.height +200
        } 
        else {
            // Fallback on earlier versions
        }
        
        if let window = (UIApplication.shared.delegate?.window)! as UIWindow? {
            window.backgroundColor = UIColor.appbackgroundColor()
        }
    }

    @objc func keyboardWillHide(_ notification: Notification) {
        guard self.tvMessageBeginEdit == true else {
            return
        }
        
        self.tvMessageBeginEdit = false
        
        if #available(iOS 13.0, *) {
            let navigationBarheight = self.navigationController?.navigationBar.frame.size.height ?? 0
            let statusBarHeight = self.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
            // self.view.frame.origin.y = navigationBarheight + statusBarHeight
        } 
        else {
            // Fallback on earlier versions
        }
        
        if let window = (UIApplication.shared.delegate?.window)! as UIWindow? {
            window.backgroundColor = UIColor.appbackgroundColor()
        }
    }
}
