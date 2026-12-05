//
//  PhoenixAddOnCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by  Simple Maurya on 20/11/24.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixAddOnCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var backgroundImage: UIImageView!
    @IBOutlet weak var lblContentName: UILabel!
    @IBOutlet weak var addOnIcon: UIImageView!

    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        lblContentName.textColor = UIColor.textColor()
        lblContentName.font = UIFont.lblNormal()
        lblContentName.numberOfLines = 2
        
        backgroundImage.clipsToBounds = true
        backgroundImage.layer.cornerRadius = 4.0
        backgroundImage.backgroundColor = UIColor.gray
        addOnIcon.backgroundColor = UIColor.clear
        addOnIcon.image = UIImage(named: "default_audio")
        addOnIcon.contentMode = .scaleAspectFill
    }
}
