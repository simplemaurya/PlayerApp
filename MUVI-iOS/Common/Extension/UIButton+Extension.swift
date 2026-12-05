//
//  UIButton+Extension.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 19/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

extension UIButton{
    func setButtonDefaultProperty(title:String ,font:UIFont = UIFont.normalText(),textColor:UIColor = UIColor.textColor(), clipsToBounds:Bool = true, backgroundColor:UIColor = UIColor.buttonColor(), cornerRadius:CGFloat = 6.0,borderColor:UIColor = .clear, borderWidth:CGFloat = 0.0,isEnabled:Bool = true){
        
        self.clipsToBounds = clipsToBounds
        self.setTitle(title, for: .normal)
        self.titleLabel?.font = font
        self.setTitleColor(textColor, for: .normal)
        self.clipsToBounds = clipsToBounds
        self.backgroundColor = backgroundColor
        self.layer.cornerRadius = cornerRadius
        self.layer.borderColor = borderColor.cgColor
        self.layer.borderWidth = borderWidth
        self.isEnabled = isEnabled
        self.tintColor = textColor
    }
}

extension UIButton {
    func setupTopButton(buttonText: String){
        self.setTitle(buttonText.uppercased(), for: .normal)
        self.titleLabel?.font = UIFont.normalText().withSize(15)
        self.setTitleColor(UIColor.textColor(), for: .normal)
        self.layer.cornerRadius = 16
        self.layer.masksToBounds = true
    }
}
