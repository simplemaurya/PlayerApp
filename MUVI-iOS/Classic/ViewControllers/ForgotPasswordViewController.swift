//
//  ForgotPasswordViewController.swift
//  Lumiere
//
//  Created by Muvi on 27/02/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK

class ForgotPasswordViewController: UIViewController, UITextFieldDelegate,UIGestureRecognizerDelegate
{
    var objectC = Controller()
    
    @IBOutlet weak var viewLum: UIView!
    @IBOutlet weak var lumiereLogo: UIImageView!
    @IBOutlet weak var appLogo: UIImageView!
    
    var activityIndicator:NVActivityIndicatorView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    @IBOutlet weak var emailTextField: UITextField!
    
    @IBOutlet weak var submitButton: UIButton!
    
    var appToken: String = ""
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    var alertUtility = AlertUtility()
    var controler = Muvi6ApiController()
    
    override func viewDidLoad() {
        validateToken()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )

            self.appLogo.isHidden = false
            self.lumiereLogo.isHidden = true
            self.viewLum.isHidden = true
      
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.submitButton.layer.cornerRadius = self.appd.radius
        self.submitButton.clipsToBounds = true
        self.emailTextField.delegate = self
        self.emailTextField.accessibilityIdentifier = "email"
        self.submitButton.accessibilityIdentifier = "submit"
        self.submitButton.backgroundColor = UIColor.buttonColor()
        self.submitButton.titleLabel?.font = UIFont.btnTitleLabel()
        
        if let con = UserDefaults.standard.string(forKey: "btn_submit"){
            self.submitButton.setTitle(con, for: .normal)
            self.submitButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        }else{
            self.submitButton.setTitle("Submit", for: .normal)
            self.submitButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        }
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        
        view.addGestureRecognizer(tap)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        if let con = UserDefaults.standard.string(forKey: "forgot_password")
        {
            self.title = con
        }
        else
        {
            self.title = "Forgot Password"
        }
        
        emailTextField.tintColor = .textColor()
        emailTextField.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        
        emailTextField.font = UIFont.btnTitleLabel()//UIFont.lblHeader()
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(ForgotPasswordViewController.dissmiss(_:)))
        button2.accessibilityIdentifier = "back"
        navigationItem.setLeftBarButton(button2, animated: false)
        
        
        let border = CALayer()
        let width = CGFloat(1.0)
        border.borderColor = UIColor.gray.cgColor
        border.borderColor = UIColor.hintcolor().cgColor

        border.frame = CGRect(x: 0, y: emailTextField.frame.size.height - width, width:  emailTextField.frame.size.width + 800, height: emailTextField.frame.size.height)
        border.borderWidth = width
        emailTextField.layer.addSublayer(border)
        emailTextField.layer.masksToBounds = true
        
        let defaultsLang = UserDefaults.standard
        if let textEmailTranslation = defaultsLang.string(forKey: "text_email") {
            
 
            emailTextField.attributedPlaceholder = NSAttributedString(string:textEmailTranslation, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            print("email placeholder comming here")
            
        }
        else{
            print("coiming to else part login")
            
            emailTextField.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.emailTextField.textColor = UIColor.textColor()
        self.emailTextField.font = UIFont.btnTitleLabel()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)

        
        
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
    }
    func validateToken(){
//        let validateTokenInput = ValidateTokenInput.init()
//        controler.validateTokenfunc(validateTokenInput){ (result ) in
//            DispatchQueue.main.async {
//
//            switch result {
//            case .success(let output, let response):
//                print("success :: \(output)")
//               self.appToken = output.appToken ?? ""
//                UserDefaults.standard.setValue(self.appToken, forKey: "appToken")
//            //postCompleted(true, "Data Received")
//            case.failure(let error):
//                print("ValidateToken error :::: \(error.errorDescription)")
//                self.emailTextField.shakeView()
//                self.forgotPassword.isHidden = false
//
//                if let con = UserDefaults.standard.string(forKey: "email_does_not_exist")
//                {
//                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                }else{
//                    self.view.makeToast(message: "Email does not exist.Please enter correct email.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                }
//                // self.getPurchaseDetailsSubscription()
//                break
//            }
//        }
//    }
    }
    @objc func dismissKeyboard() {
        
        view.endEditing(true)
        
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool // called when 'return' key pressed. return NO to ignore.
    {
        textField.resignFirstResponder()
        return true;
    }
    
    @IBAction func dissmiss(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
        
    }
    
    //Forgot Password Label
    @IBOutlet weak var forgotPassword: UILabel!
    /// forgotFunc : function when forget Password Btn Clicked
    /// - Returns: Void
    @IBAction func forgotFunc(_ sender: Any) {
        
        let defaultsLang = UserDefaults.standard
        emailTextField.resignFirstResponder()
        
        if (self.emailTextField.text?.isEmpty)!
        {
            emailTextField.shakeView()
            if var c = defaultsLang.string(forKey: "text_email") {
                
                let lg = defaultsLang.string(forKey: "text_email")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your email",
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
        } else {
            let trimmedEmail = self.emailTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedEmail.validateEmail() {
                if Reachability.isConnectedToNetwork() == true {
                    //===============
                    ApiGateway.shared.forgotPassword(email: emailTextField.text!) { (output, error) in
                        if let output = output {
                            self.forgotPassword.isHidden = true
                            // let viewController = self.presentingViewController ??
                            self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: output.message ?? "")
                        } else {
                            self.emailTextField.shakeView()
                            self.forgotPassword.isHidden = false
                            
                            if let con = UserDefaults.standard.string(forKey: "email_does_not_exist")
                            {
                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            } else {
                                self.view.makeToast(message: "Email does not exist.Please enter correct email.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            }
                        }
                    }
                    
                }
                else{
                    self.activityIndicator.stopAnimating()
                    var no_internet_connection = "No Internet Connection."
                    var alert = "Alert"
                    
                    if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
                    {
                        no_internet_connection = con
                    }
                    if let con = UserDefaults.standard.string(forKey: "alert")
                    {
                        alert = con
                    }
                    var btnok:String = "Ok"
                    
                    if let con = UserDefaults.standard.string(forKey:"btn_ok")
                    {
                        btnok = con
                    }
                    let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
                    
                    // Create the actions
                    let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                        UIAlertAction in
                        NSLog("OK Pressed")
                        self.dismiss(animated: true, completion: nil)
                    }
                    
                    // Add the actions
                    alertController.addAction(okAction)
                    
                    // Present the controller
                    self.present(alertController, animated: true, completion: nil)
                }
                
            }
            else{
                
                self.view.makeToast(message: UserDefaults.standard.string(forKey: "email_does_not_exist") ?? "Oops! Invalid Email", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
        }
    }
    
    //scrollling
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: emailTextField.frame.size.height - width, width:  emailTextField.frame.size.width + 800, height: emailTextField.frame.size.height)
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
        let width = CGFloat(1.0)
        
//        border.borderColor = UIColor.darkGray.cgColor
        border.borderColor = UIColor.hintcolor().cgColor
        border.frame = CGRect(x: 0, y: emailTextField.frame.size.height - width, width:  emailTextField.frame.size.width + 800, height: emailTextField.frame.size.height)
        
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
       
        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
        {
            animateViewMoving(false, moveValue: 80)
            
        }
        else{
            animateViewMoving(false, moveValue: 100)
        }
        
    }
    /// animateViewMoving : function for Animation of TextField
    /// - Parameter _up: Return Bool
    /// - Parameter moveValue: Return CGFloat
    /// - Returns: Void
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
    
}
