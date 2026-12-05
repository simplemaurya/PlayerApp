//
//  ResetPasswordViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 08/07/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
//import ASToast

class ResetPasswordViewController: UIViewController,UITextFieldDelegate {
    
    
    
    // variable for userdefault
    let defaultsLang = UserDefaults.standard
    
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var confirmPasswordTEXT: UITextField!
    @IBOutlet weak var resetPwdTitle: UILabel!
    @IBOutlet weak var newPasswordText: UITextField!
    @IBOutlet weak var submitButton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.confirmPasswordTEXT.delegate = self
        self.newPasswordText.delegate = self
        self.view.backgroundColor = UIColor.appbackgroundColor()
        setUpUI()
        // Do any additional setup after loading the view.
    }
    func setUpUI()
    {
        let border1 = CALayer()
        let border2 = CALayer()
        border1.borderColor = UIColor.gray.cgColor
        border2.borderColor = UIColor.gray.cgColor
        let width = CGFloat(4.0)
        border1.frame = CGRect(x: 0, y: newPasswordText.frame.size.height - width, width:  800, height: newPasswordText.frame.size.height)
        
        border2.frame = CGRect(x: 0, y: confirmPasswordTEXT.frame.size.height - width, width:  800, height: confirmPasswordTEXT.frame.size.height)
        border1.borderWidth = width
        border2.borderWidth = width
        newPasswordText.layer.addSublayer(border1)
        newPasswordText.layer.masksToBounds = true
        
        confirmPasswordTEXT.layer.addSublayer(border2)
        confirmPasswordTEXT.layer.masksToBounds = true
        
        if self.defaultsLang.string(forKey: "new_password") != nil {
            let pw = defaultsLang.string(forKey: "new_password")!
            newPasswordText.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        else{
            newPasswordText.attributedPlaceholder = NSAttributedString(string:"New Password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        if self.defaultsLang.string(forKey: "confirm_password") != nil {
            let pw = defaultsLang.string(forKey: "confirm_password")!
            confirmPasswordTEXT.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        else{
            
            confirmPasswordTEXT.attributedPlaceholder = NSAttributedString(string:"Confirm Password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        self.newPasswordText.font = UIFont.normalText()
        self.confirmPasswordTEXT.font = UIFont.normalText()
        self.newPasswordText.textColor = UIColor.textColor()
        self.confirmPasswordTEXT.textColor = UIColor.textColor()
        self.resetPwdTitle.text = "Reset Password"
        self.resetPwdTitle.textColor = UIColor.textColor()
        self.resetPwdTitle.font = UIFont.regidter_btn()
        
        self.submitButton.backgroundColor = UIColor.buttonColor()
        self.submitButton.titleLabel?.textColor = UIColor.textColor()
        self.submitButton.titleLabel?.font = UIFont.btnTitleLabel()
        self.submitButton.titleLabel?.text = "Submit"
        
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
    }
    
    @IBAction func submitButtonClicked(_ sender: Any) {
        self.newPasswordText.resignFirstResponder()
        self.confirmPasswordTEXT.resignFirstResponder()
        if (self.newPasswordText.text?.isEmpty)! {
            self.newPasswordText.shakeView()
            
            self.view.makeToast(message: UserDefaults.standard.string(forKey: "text_password")!, backgroundColor: nil,messageColor:UIColor.toast_message_Color())
            return
        }
        else if (self.confirmPasswordTEXT.text?.isEmpty)! {
            self.confirmPasswordTEXT.shakeView()
            
            if let con = UserDefaults.standard.string(forKey: "valid_confirm_password")
            {
                self.view.makeToast(message: con, backgroundColor: nil,messageColor:UIColor.red)
            }else{
                self.view.makeToast(message: "Please enter confirm password.", backgroundColor: nil,messageColor:UIColor.red)
            }
            return
        }
        if newPasswordText.text!.length < 6  {
            newPasswordText.shakeView()
            //JLToast.makeText("Password is required.", duration: 1).show()
            if let lg = self.defaultsLang.string(forKey: "password_atleast_6_char") {
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Password must be of at least 6 characters.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            return
        }
        if (self.confirmPasswordTEXT.text) == (self.newPasswordText.text!)
        {
            //self.updateProfileApiCalled()
        }
        else
        {
            self.confirmPasswordTEXT.shakeView()
            self.newPasswordText.shakeView()
            if let con = UserDefaults.standard.string(forKey: "password_donot_match")
            {
                self.view.makeToast(message: con, backgroundColor: nil,messageColor:UIColor.red)
            }else{
                self.view.makeToast(message: "Password does not match with the Confirm Password.", backgroundColor: nil,messageColor:UIColor.red)
            }
        }
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        DispatchQueue.main.async(execute: { () -> Void in
            self.dismiss(animated: false, completion: nil)
        })
    }
    
    ///MARK:-Delegates Of Text field
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        textField.resignFirstResponder()
        return true
        
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
        
    }
    func textFieldDidBeginEditing(_ textField: UITextField) {
        
        let border = CALayer()
        let width = CGFloat(4.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: newPasswordText.frame.size.height - width, width:  newPasswordText.frame.size.width + 800, height: newPasswordText.frame.size.height)
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
        {
            animateViewMoving(true, moveValue: 80)
            
        }
        else{
            animateViewMoving(true, moveValue: 100)
        }
        
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        let border = CALayer()
        let width = CGFloat(4.0)
        
        border.borderColor = UIColor.darkGray.cgColor
        
        border.frame = CGRect(x: 0, y: newPasswordText.frame.size.height - width, width:  newPasswordText.frame.size.width + 800, height: newPasswordText.frame.size.height)
        
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
        // animateViewMoving(false, moveValue: 100)
        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
        {
            animateViewMoving(false, moveValue: 80)
            
        }
        else{
            animateViewMoving(false, moveValue: 100)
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
    
    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }
    
}
