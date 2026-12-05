//
//  UISwitchCustom.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 23/12/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
@IBDesignable
class UISwitchCustom: UISwitch {
    @IBInspectable var OffTint: UIColor? {
        didSet {
            self.tintColor = OffTint
            self.layer.cornerRadius = 16
            self.backgroundColor = OffTint
        }
    }
}
