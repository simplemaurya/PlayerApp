//
//  BannerCell.swift
//  TwoDirectionalScroller
//
//  Created by Robert Chen on 7/11/15.
//  Copyright (c) 2015 Thorn Technologies. All rights reserved.
//

import UIKit

class BannerCell : UITableViewCell {
    
    @IBOutlet weak var bannerImageView: AACarousel!
    @IBOutlet weak var bottomView: UIView!
    

override func awakeFromNib() {
       super.awakeFromNib()
       
    self.bottomView.tintColor = UIColor.buttonColor()
       
   }
}
