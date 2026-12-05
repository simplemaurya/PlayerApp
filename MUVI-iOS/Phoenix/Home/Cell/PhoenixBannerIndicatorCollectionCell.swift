//
//  PhoenixBannerIndicatorCollectionCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 03/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixBannerIndicatorCollectionCell: UICollectionViewCell {
    @IBOutlet weak var bannerIndicatorView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        bannerIndicatorView.backgroundColor = UIColor.buttonColor()
        bannerIndicatorView.layer.cornerRadius = bannerIndicatorView.frame.height/2 - 2
        bannerIndicatorView.layer.masksToBounds = true
        bannerIndicatorView.clipsToBounds = true
    }
    
}
