//
//  CustomShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 02/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import UIKit

class CustomShimmer: UIView {

    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
     */
    override func draw(_ rect: CGRect) {
        // Drawing code
        self.layer.cornerRadius = 3.5
        self.clipsToBounds = true
    }
    

}
