//
//  UITextfield+Extension.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 19/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit

extension UITextField{
    func setTextFieldDefaultProperty(font:UIFont = UIFont.normalText(),textColor:UIColor = UIColor.textColor(),textAlignment:NSTextAlignment = .left,clipsToBounds:Bool = true, backgroundColor:UIColor = UIColor.placeHolderColor(), cornerRadius:CGFloat = 6.0,borderColor:UIColor = .clear, borderWidth:CGFloat = 0.0, attributedPlaceholder:NSAttributedString = NSAttributedString(string:"", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])) {
        
        self.font = font
        self.textColor = textColor
        self.textAlignment = textAlignment
        self.clipsToBounds = clipsToBounds
        self.backgroundColor = backgroundColor
        self.layer.borderWidth = CGFloat(1.0)
        self.layer.borderColor = borderColor.cgColor
        self.layer.cornerRadius = cornerRadius
        let paddingView: UIView = UIView(frame: CGRect(x: 0, y: 0, width: 18, height: 100))
        self.leftView = paddingView
        self.leftViewMode = .always
        self.attributedPlaceholder = attributedPlaceholder
        self.tintColor = textColor
    }
    
    /// shakeView : Function for Animating TextField
    /// - Returns: Void
    func shakeView(){
        let shake:CABasicAnimation = CABasicAnimation(keyPath: "position")
        shake.duration = 0.1
        shake.repeatCount = 2
        shake.autoreverses = true
        
        let from_point:CGPoint = CGPoint(x: self.center.x - 5, y: self.center.y)
        let from_value:NSValue = NSValue(cgPoint: from_point)
        
        let to_point:CGPoint = CGPoint(x: self.center.x + 5, y: self.center.y)
        let to_value:NSValue = NSValue(cgPoint: to_point)
        
        shake.fromValue = from_value
        shake.toValue = to_value
        self.layer.add(shake, forKey: "position")
    }
    
    /// Adding a done button on the keyboard
    func addDoneButtonOnKeyboard() {
        let doneToolbar = UIToolbar(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 50))
        doneToolbar.barStyle = .default

        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DONE), style: .done, target: self, action: #selector(self.doneButtonAction))

        let items = [flexSpace, done]
        doneToolbar.items = items
        doneToolbar.sizeToFit()

        self.inputAccessoryView = doneToolbar
    }

    /// Done button callback
    @objc func doneButtonAction() {
        self.resignFirstResponder()
    }
    
    /// Password enable/disable
    func enablePasswordToggle() {
        self.isSecureTextEntry = true
        
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "eye.fill")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.setImage(UIImage(systemName: "eye.slash.fill")?.withRenderingMode(.alwaysTemplate), for: .selected)
        button.tintColor = UIColor.textColor().withAlphaComponent(0.5)
        button.frame = CGRect(x: 0, y: 0, width: 50, height: 50)
        
        button.addTarget(self, action: #selector(togglePasswordView(_:)), for: .touchUpInside)
        
        // 👉 Add padding container
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        button.center = container.center
        container.addSubview(button)
        
        self.rightView = container
        self.rightViewMode = .always
    }
    
    @objc private func togglePasswordView(_ sender: UIButton) {
        sender.isSelected.toggle()
        self.isSecureTextEntry.toggle()
    }

}

