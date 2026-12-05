//
//  RaidenAddOnCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 23/11/24.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenAddOnCollectionViewCell: UICollectionViewCell {

  @IBOutlet weak var backgroundImage: UIImageView!
  @IBOutlet weak var lblContentName: UILabel!
  @IBOutlet weak var addOnIcon: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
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
