//
//  CustomUITextfield.swift
//  MUVI-iOS
//
//  Created by Manoranjan on 03/05/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit

class CustomUITextField: UITextField {
   override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(UIResponderStandardEditActions.paste(_:)) || action == #selector(UIResponderStandardEditActions.select(_:)) || action == #selector(UIResponderStandardEditActions.cut(_:)) || action == #selector(UIResponderStandardEditActions.copy(_:)) || action == #selector(UIResponderStandardEditActions.selectAll(_:)){
            return false
        }
        return super.canPerformAction(action, withSender: sender)
   }
    
}
