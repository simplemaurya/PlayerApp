//
//  RaidenHomeBannerTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 26/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenHomeBannerTableViewCell: UITableViewCell {
  //Page Indicator
  @IBOutlet weak var homeBannerView: AACarousel!
  @IBOutlet var bannerTopView: UIView!
    
  override func awakeFromNib() {
    super.awakeFromNib()
    // Initialization code
    self.homeBannerView.backgroundColor = UIColor.clear
    self.homeBannerView.layer.cornerRadius = 8
    self.homeBannerView.layer.masksToBounds = true
  }
}
