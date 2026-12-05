//
//  RaidenSeasonListCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 12/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenSeasonListCollectionViewCell: UICollectionViewCell {

  @IBOutlet weak var seasonBottomView: UIView!
  @IBOutlet weak var seasonNameLable: UILabel!

  override func awakeFromNib() {
    super.awakeFromNib()
    self.seasonNameLable.font = UIFont.lblNormal().withSize(14)
    self.seasonBottomView.backgroundColor = UIColor.buttonColor()
    self.seasonBottomView.isHidden = true
  }
}
