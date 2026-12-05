//
//  UITextField.swift
//  Vishwam.tv
//
//  Created by Muvi on 03/04/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
extension UITextField{
    func setTextImage(img: String)
    {
        let leftImageView = UIImageView()
        leftImageView.image = UIImage(named: img)
        
        let leftView = UIView()
        leftView.addSubview(leftImageView)
        
        leftView.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        leftImageView.frame = CGRect(x: 10, y: 10, width: 20, height: 20)
        self.leftViewMode = .always
        self.leftView = leftView
    }
    
    func setBorderCorner(_ border: Float , _ corner: Float, _ color: UIColor)
    {
        //Set the Radius of Text Field
        self.layer.cornerRadius = CGFloat(corner)
        
        //Set the border width
        self.layer.borderWidth = CGFloat(border)
        
        //Set TextBorder Color White
        self.layer.borderColor = UIColor.hintcolor().cgColor
        
    }
}
