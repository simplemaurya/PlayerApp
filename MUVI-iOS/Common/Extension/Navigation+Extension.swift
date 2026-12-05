//
//  Navigation+Extension.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 15/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import UIKit

extension UINavigationItem {
    func setLeftBarButtonItems(isEnabled:Bool){
        for button in self.leftBarButtonItems ?? [UIBarButtonItem()] {
            button.isEnabled = isEnabled
        }
    }
    
    func removeBarButtonGlass() {
        guard #available(iOS 26.0, *) else { return }
        leftBarButtonItems?.forEach { $0.hidesSharedBackground = true }
        rightBarButtonItems?.forEach { $0.hidesSharedBackground = true }
    }
}
