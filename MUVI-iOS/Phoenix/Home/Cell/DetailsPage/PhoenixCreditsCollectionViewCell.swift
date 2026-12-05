//
//  PhoenixCreditsCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 15/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixCreditsCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var imgCredits: UIImageView!
    @IBOutlet weak var lblCreditName: UILabel!
    @IBOutlet weak var lblCreditType: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        lblCreditName.setLabelDefaultProperty(text:"Scarlett Johansson",font: UIFont.headerlable().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        lblCreditType.setLabelDefaultProperty(text:"Actor",font: UIFont.headerlable().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        
        imgCredits.clipsToBounds = true
      
        imgCredits.layer.cornerRadius = 4.0
        
    }

}
