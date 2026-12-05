//
//  ImageHeader.swift
//  MUVI-iOS
//
//  Created by Muvi on 28/11/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class ImageHeader: UIView {

    @IBOutlet weak var profileImage : UIImageView!
    @IBOutlet weak var backgroundImage : UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.backgroundColor = UIColor.navBarColor()
        //self.backgroundImage.frame = CGRect(x: 0, y: 0, width: self.frame.width - 50, height: 100.0)
    }

}
