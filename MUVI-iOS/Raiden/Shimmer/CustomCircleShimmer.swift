//
//  CustomCircleShimmer.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 18/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class CustomCircleShimmer: UIView {

    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
      self.layer.cornerRadius = self.frame.height / 2
      self.clipsToBounds = true
    }
}
