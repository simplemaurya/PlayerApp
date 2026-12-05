//
//  AppStoreCollectionViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 02/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit

class AppStoreCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var appIconImageView: UIImageView!
    @IBOutlet weak var appNameLabel: UILabel!
    
    @IBOutlet weak var gradient: UIImageView!
    
    @IBOutlet var viewAllButton: UIButton!
    @IBOutlet weak var playIcon: UIImageView!
    // @IBOutlet weak var play: UIButton!
    // @IBOutlet weak var appPriceLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        appIconImageView.layer.cornerRadius = 8.0
        appIconImageView.layer.masksToBounds = true
        appIconImageView.clipsToBounds = true
//        playIcon.backgroundColor = #colorLiteral(red: 0.3411764801, green: 0.6235294342, blue: 0.1686274558, alpha: 1)
        
        playIcon.setFAIconWithName(icon: .FAPlayCircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
    }
    
}
