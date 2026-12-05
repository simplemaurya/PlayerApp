//
//  ContactUsViewController.swift
//  Canal Plus
//
//  Created by Muvi on 11/04/17.
//  Copyright © 2017 MUVI. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import Muvi6APISDK

class ContactUsViewController:UIViewController, UITextFieldDelegate, UITextViewDelegate {
    @IBOutlet weak var filltheBlankLabel: UILabel!
    @IBOutlet weak var contactUsLabel: UILabel!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var messageTextView: UITextView!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var bottomBorderOfMessageTextView: UILabel!
    @IBOutlet weak var heightConstraintofMessageField: NSLayoutConstraint!
   
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var activityIndicator:NVActivityIndicatorView!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    var alertUtility = AlertUtility()
    var keyboardHeight = CGFloat()
    var contentViewHeight = CGFloat()
    var maxMessageTextViewHeight = CGFloat()

    override func viewDidLoad() {
        self.navigationItem.accessibilityLabel = "page_title_contact_us"
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(ContactUsViewController.dissmiss(_:)))
        navigationItem.setLeftBarButton(button2, animated: false)
        
        if let con = UserDefaults.standard.string(forKey: "contact_us")
        {
            self.title = con
        }else
        {
            self.title = "Contact Us"
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        
        self.submitButton.titleLabel?.font = UIFont.btnTitleLabel()
        self.contactUsLabel.font = UIFont.normalText()
        self.filltheBlankLabel.font = UIFont.normalText()
        self.nameTextField.font = UIFont.normalText()
        self.emailTextField.font = UIFont.normalText()
        self.bottomBorderOfMessageTextView.backgroundColor = UIColor.hintcolor()
        self.contactUsLabel.isHidden = true
        
        if let con = UserDefaults.standard.string(forKey: "btn_submit")
        {
            self.submitButton.setTitle(con, for: .normal)
        }
        
        if let con = UserDefaults.standard.string(forKey: "contact_us")
        {
            self.contactUsLabel.text = con
        }else{
            self.contactUsLabel.text = "Contact Us"
        }
        
        if let con = UserDefaults.standard.string(forKey: "fill_form_below")
        {
            self.filltheBlankLabel.text = con
        }else{
            self.filltheBlankLabel.text = "Fill in the form below"
        }
       
        self.view.backgroundColor = UIColor.white
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        self.submitButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.submitButton.backgroundColor = UIColor.buttonColor()
        self.submitButton.layer.cornerRadius = 5.0
        
        let border = CALayer()
        let border1 = CALayer()
        let border2 = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.gray.cgColor
        border1.borderColor = UIColor.gray.cgColor
        border2.borderColor = UIColor.gray.cgColor
        border.frame = CGRect(x: 0, y: nameTextField.frame.size.height - width, width:  800, height: nameTextField.frame.size.height)
        border1.frame = CGRect(x: 0, y: emailTextField.frame.size.height - width, width:  800, height: emailTextField.frame.size.height)
        border.borderWidth = width
        border1.borderWidth = width
        
        nameTextField.layer.addSublayer(border)
        nameTextField.layer.masksToBounds = true
        emailTextField.layer.addSublayer(border1)
        emailTextField.layer.masksToBounds = true
        
        self.nameTextField.tintColor = UIColor.textColor()
        self.emailTextField.tintColor = UIColor.textColor()
        self.messageTextView.tintColor = UIColor.textColor()
        
        nameTextField.attributedPlaceholder = NSAttributedString(string:"Enter your name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
         nameTextField.font = UIFont.btnTitleLabel()
              emailTextField.attributedPlaceholder = NSAttributedString(string:"Enter your email address", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        emailTextField.font = UIFont.btnTitleLabel()
        
        //delegate set here
        nameTextField.delegate = self
        emailTextField.delegate = self
        messageTextView.delegate = self
        
        self.messageTextView.text = UserDefaults.standard.string(forKey: "text_message_placeholder") ?? "Enter your message here"
        self.messageTextView.textColor = UIColor.hintcolor()
        self.messageTextView.font = UIFont.btnTitleLabel()
        self.messageTextView.selectedTextRange = self.messageTextView.textRange(from: self.messageTextView.beginningOfDocument, to: self.messageTextView.beginningOfDocument)
        self.nameTextField.textColor = UIColor.textColor()
        self.emailTextField.textColor = UIColor.textColor()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.filltheBlankLabel.textColor = UIColor.buttonColor()
        self.contactUsLabel.textColor = UIColor.buttonColor()
       
        let gesture = UITapGestureRecognizer(target: self, action: #selector(ContactUsViewController.dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        self.heightConstraintofMessageField.constant = 36.0
    }
    
    //code by debashish
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        if let keyboardFrame: NSValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue {
            let keyboardRectangle = keyboardFrame.cgRectValue
            keyboardHeight = keyboardRectangle.height
            maxMessageTextViewHeight = view.frame.size.height - keyboardHeight
        }
    }
    
    /// subMitButton : Submit Button Function
    /// - Returns: Void
    @IBAction func subMitButton(_ sender: Any)
    {
        self.nameTextField.resignFirstResponder()
        self.emailTextField.resignFirstResponder()
        self.messageTextView.resignFirstResponder()
        
        let trimmedEmail = self.emailTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        if (self.nameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty)!{
            
            if let con = UserDefaults.standard.string(forKey: "enter_register_fields_data"){
                
                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Enter your name", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }else if (self.nameTextField.text?.isEmpty)!{
            
            if let con = UserDefaults.standard.string(forKey: "name_hint") {
                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
            else {
                self.view.makeToast(message: "Enter your name", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        else if self.emailTextField.text!.validateEmail() == false
        {
            if let con = UserDefaults.standard.string(forKey: "text_email") {
                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
            else {
                self.view.makeToast(message: "Oops! Invaild Email", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        else if(self.messageTextView.text?.isEmpty)! || self.messageTextView.text == UserDefaults.standard.string(forKey: "text_message_placeholder") || self.messageTextView.textColor == UIColor.hintcolor() {
            
            if let con = UserDefaults.standard.string(forKey: "text_message") {
                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
            else {
                self.view.makeToast(message: "Enter your message", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        else
        {
            self.submitFunc()
            
        }
    }


    /// submitFunc : function for Submit
    /// - Returns: Void
    func submitFunc()
    {
        self.activityIndicator.startAnimating()
        ApiGateway.shared.contactUsCall(email: self.emailTextField.text!, firstname: self.nameTextField.text!, lastname: "", message: self.messageTextView.text!) { (output, error) in
            
            self.activityIndicator.stopAnimating()
            if output != nil {
                let viewController = self.presentingViewController!
                self.dismiss(animated: false, completion: {

                    let msg = UserDefaults.standard.string(forKey: "thank_u")
                    if msg != nil{
                        self.alertUtility.showAlertDefault(vc: viewController, message: UserDefaults.standard.string(forKey: "thank_u") ?? "")
                    }else{
                        self.alertUtility.showAlertDefault(vc: viewController, message: "Thank you for contacting us. we will respond to u as soon as possible")
                    }
                })
            } else {
                
            }
        }
    }

    /// validateEmail :  This function is used to validate email addresses
    /// - Returns: It returns true if the email address is valid or else it returns false.
    func validateEmail(_ candidate: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,6}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: candidate)
    }

    /// dismiss :  This function is to dismiss the current ViewController.
    /// - Parameter sender: It holds the sender Object.
    /// - Returns: Void
    @IBAction func dismiss(_ sender: Any) {
        
        self.dismiss(animated: false, completion: nil)
        
    }


    /// dissmiss :This function is to dismiss the Current ViewCOntrollelr.
    /// - Parameter sender: It holds the sender Object.
    /// - Returns : Void
    @objc func dissmiss(_ sender: Any)
    {
        
        self.dismiss(animated: false, completion: nil)
       
    }

    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }



    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        self.view.endEditing(true)
        textField.resignFirstResponder()
        return true
        
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: emailTextField.frame.size.height - width, width:  emailTextField.frame.size.width + 800, height: emailTextField.frame.size.height)
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.darkGray.cgColor
            
        border.frame = CGRect(x: 0, y: emailTextField.frame.size.height - width, width:  emailTextField.frame.size.width + 800, height: emailTextField.frame.size.height)
        
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
        
        
    }
    //MARK:- Textview delegates
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        // Combine the textView text and the replacement text to
        // create the updated text string
        let currentText:String = textView.text
        let updatedText = (currentText as NSString).replacingCharacters(in: range, with: text)
        
        // If updated text view will be empty, add the placeholder
        // and set the cursor to the beginning of the text view
        if updatedText.isEmpty {
            let con = UserDefaults.standard.string(forKey: "text_message_placeholder") ?? "Enter your message here"
            textView.text = con
            textView.textColor = UIColor.hintcolor()
            textView.font = UIFont.btnTitleLabel()
            textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
            self.heightConstraintofMessageField.constant = 36.0
            
            return true
        }
            
        // Else if the text view's placeholder is showing and the
        // length of the replacement string is greater than 0, set
        // the text color to black then set its text to the
        // replacement string
        else if textView.textColor == UIColor.hintcolor() && !text.isEmpty {
            textView.textColor = UIColor.textColor()
            textView.font = UIFont.normalText()
            textView.text = ""
            
            return true
        }
            
        // For every other case, the text should change with the usual
        // behavior...
        else {
            return true
        }
        
        // ...otherwise return false since the updates have already
        // been made
        return false
    }


    func textViewDidBeginEditing(_ textView: UITextView) {
        self.bottomBorderOfMessageTextView.backgroundColor = UIColor.indicatorColor()
        if textView == messageTextView {
            //textView.isScrollEnabled = false
            
            if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
            {
                animateViewMoving(true, moveValue: 10)
            }
            
            messageTextView.becomeFirstResponder()
        }
           
           
    }
    func textViewDidEndEditing (_ textView: UITextView) {
        self.bottomBorderOfMessageTextView.backgroundColor = UIColor.darkGray
        if textView == messageTextView {
            if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
            {
                animateViewMoving(false, moveValue: 10)
            }
        }
    }
    //adjust textview height according to the text length.
    func textViewDidChange(_ textView: UITextView) {
        let fixedWidth = textView.frame.size.width
        textView.sizeThatFits(CGSize(width: fixedWidth, height: CGFloat.greatestFiniteMagnitude))
        let newSize = textView.sizeThatFits(CGSize(width: fixedWidth, height: CGFloat.greatestFiniteMagnitude))
        var newFrame = textView.frame
        newFrame.size = CGSize(width: max(newSize.width, fixedWidth), height: newSize.height)
        
        let maxFieldHeight = 190 + newSize.height
        if maxFieldHeight <= maxMessageTextViewHeight {
            self.heightConstraintofMessageField.constant = newSize.height
            textView.frame = newFrame
        }
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        if self.view.window != nil {
            if textView.textColor == UIColor.hintcolor() {
                textView.selectedTextRange = textView.textRange(from: textView.beginningOfDocument, to: textView.beginningOfDocument)
            }
        }
    }

    /// animateViewMoving :This function is used to make the current view move up or down when keyboard appears and disappears.
    /// - Parameters: _up : Returns Bool
    /// - Parameters: moveValue : Returns CGFloat
    /// - Returns : Void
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


extension UITextView {
    func sizeFit(width: CGFloat) -> CGSize {
        let fixedWidth = width
        let newSize = sizeThatFits(CGSize(width: fixedWidth, height: .greatestFiniteMagnitude))
        return CGSize(width: fixedWidth, height: newSize.height)
    }

    func numberOfLine() -> Int {
        let size = self.sizeFit(width: self.bounds.width)
        let numLines = Int(size.height / (self.font?.lineHeight ?? 1.0))
        return numLines
    }
}
