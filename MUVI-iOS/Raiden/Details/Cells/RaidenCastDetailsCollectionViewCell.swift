//
//  RaidenCastDetailsCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenCastDetailsCollectionViewCell: UICollectionViewCell {

  @IBOutlet weak var castImage: UIImageView!
  @IBOutlet weak var castDetails: UILabel!
  @IBOutlet weak var castName: UILabel!

  override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    self.backgroundColor = UIColor.clear
    //self.castImage.layer.cornerRadius = self.castImage.bounds.height / 2
    self.castImage.layer.masksToBounds = true
    self.castImage.contentMode = .scaleAspectFill
    self.backgroundColor = UIColor.clear
    self.castImage.image = UIImage(named: "noimage")

    self.castName.setLabelDefaultProperty(text:"Scarlett Johansson",font: UIFont.headerlable().withSize(14),textColor: UIColor.textColor(),textAlignment: .center)
    self.castDetails.setLabelDefaultProperty(text:"Actor",font: UIFont.headerlable().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
    }
}
