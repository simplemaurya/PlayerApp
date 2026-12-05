//
//  GuestUserDetails.swift
//  MUVI-iOS
//
//  Created by Muvi on 15/07/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
//import ASToast
//import NVActivityIndicatorView

class GuestUserDetails: UIViewController,UITextFieldDelegate {
    
    let defaultsLang = UserDefaults.standard
    
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var name: UITextField!
    @IBOutlet weak var guestUserTitle: UILabel!
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var paymentButton: UIButton!
    var activityIndicator : NVActivityIndicatorView!
    let objectC = Controller()
    let appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.name.delegate = self
        self.email.delegate = self
        self.view.backgroundColor = UIColor.appbackgroundColor()
        setUpUI()
        
    }
    func setUpUI()
    {
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
        self.view.addSubview(activityIndicator)
        let border1 = CALayer()
        let border2 = CALayer()
        border1.borderColor = UIColor.gray.cgColor
        border2.borderColor = UIColor.gray.cgColor
        let width = CGFloat(1.0)
        border1.frame = CGRect(x: 0, y: name.frame.size.height - width, width:  800, height: name.frame.size.height)
        
        border2.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  800, height: email.frame.size.height)
        border1.borderWidth = width
        border2.borderWidth = width
        name.layer.addSublayer(border1)
        name.layer.masksToBounds = true
        
        email.layer.addSublayer(border2)
        email.layer.masksToBounds = true
        
        if self.defaultsLang.string(forKey: "name") != nil {
            let name1 = defaultsLang.string(forKey: "name")!
            name.attributedPlaceholder = NSAttributedString(string:name1, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        else{
            name.attributedPlaceholder = NSAttributedString(string:"Name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        if self.defaultsLang.string(forKey: "email") != nil {
            let mail = defaultsLang.string(forKey: "email")!
            email.attributedPlaceholder = NSAttributedString(string:mail, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        else{
            
            email.attributedPlaceholder = NSAttributedString(string:"Email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        self.name.font = UIFont.normalText()
        self.email.font = UIFont.normalText()
        self.name.textColor = UIColor.textColor()
        self.email.textColor = UIColor.textColor()
        self.guestUserTitle.text = "Guest User Details"
        self.guestUserTitle.textColor = UIColor.textColor()
        self.guestUserTitle.font = UIFont.regidter_btn()
        
        self.paymentButton.backgroundColor = UIColor.buttonColor()
        self.paymentButton.titleLabel?.textColor = UIColor.textColor()
        self.paymentButton.titleLabel?.font = UIFont.btnTitleLabel()
        self.paymentButton.setTitle("Proceed to payment", for: .normal)
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        self.closeButton.tintColor = UIColor.buttonColor()
        
    }
    @IBAction func closeButtonClicked(_ sender: Any) {
        DispatchQueue.main.async(execute: { () -> Void in
            self.dismiss(animated: false, completion: nil)
        })
    }
    
    
    @IBAction func proceedToPaymentAction(_ sender: Any)
    {
        let characterset =  CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@# $%^&*()_+-=,./<>?;':[]{}|")
        let objcString = name.text! as NSString
        if name.text!.isEmpty {
            
            name.shakeView()
            if let c = self.defaultsLang.string(forKey: "name_hint") {
                
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            
            return
        }
        if (objcString.rangeOfCharacter(from: characterset.inverted).location == NSNotFound){
            
        }
        else{
            
            name.shakeView()
            if let c = self.defaultsLang.string(forKey: "name_hint") {
                
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            
            return
        }
        let trimmedEmail = self.email.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedEmail.validateEmail() == false
        {
            email.shakeView()
            //JLToast.makeText("Please fill up a valid email address.", duration: 1).show()
            if let c = self.defaultsLang.string(forKey: "text_email") {
                
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your email",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            
            return
        }
        
        self.callAddGuestUserAPI()
    }
    override func viewWillAppear(_ animated: Bool) {
        self.name.text = ""
        self.email.text = ""
    }
    func callAddGuestUserAPI(){
        self.objectC.addGuestUser(["authToken": self.appD.authToken,"name": self.name.text ?? "","email":self.email.text ?? ""], url: self.appD.appBaseUrl + "addGuestUser" ){ (succeeded: Bool, msg: String) -> () in
            
            self.activityIndicator.startAnimating()
            DispatchQueue.main.async(execute: { () -> Void in
                
                //UIApplication.shared.endIgnoringInteractionEvents()
                
                
                
                if (!succeeded)
                {
                    self.activityIndicator.stopAnimating()
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                else{
                    
                    self.activityIndicator.stopAnimating()
                    let notificationName = Notification.Name("startPlaying")
                    
                    self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
                }
            })
        }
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
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: name.frame.size.height - width, width:  name.frame.size.width + 800, height: name.frame.size.height)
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
        
        border.borderColor = UIColor.darkGray.cgColor
        
        border.frame = CGRect(x: 0, y: name.frame.size.height - width, width:  name.frame.size.width + 800, height: name.frame.size.height)
        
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
