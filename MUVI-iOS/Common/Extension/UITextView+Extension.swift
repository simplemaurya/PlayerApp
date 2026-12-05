//
//  UITextView+Extension.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation


extension UITextView{
    func setTextViewDefaultProperty(font:UIFont = UIFont.normalText(),textColor:UIColor = UIColor.textColor(),textAlignment:NSTextAlignment = .left,clipsToBounds:Bool = true, backgroundColor:UIColor = UIColor.placeHolderColor(), cornerRadius:CGFloat = 6.0,borderColor:UIColor = .clear, borderWidth:CGFloat = 0.0) {
        
        self.font = font
        self.textColor = textColor
        self.textAlignment = textAlignment
        self.clipsToBounds = clipsToBounds
        self.backgroundColor = backgroundColor
        self.layer.borderWidth = CGFloat(1.0)
        self.layer.borderColor = borderColor.cgColor
        self.layer.cornerRadius = cornerRadius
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
    
    func leftSpace() {
        self.textContainerInset = UIEdgeInsets(top: 4, left: 15, bottom: 4, right: 18)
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
}
