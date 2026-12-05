//
//  PhoenixShortsBannerIndicatorCVCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 25/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class PhoenixShortsBannerIndicatorCVCell: UICollectionViewCell {
  @IBOutlet weak var bannerIndicatorView: UIView!
  
  override func awakeFromNib() {
      super.awakeFromNib()
      bannerIndicatorView.backgroundColor = UIColor.buttonColor()
  }
  
  override func layoutSubviews() {
      super.layoutSubviews()

      contentView.layoutIfNeeded()
      bannerIndicatorView.layoutIfNeeded()

      print("Cell bounds:", bounds)
      print("ContentView bounds:", contentView.bounds)
      print("Indicator bounds:", bannerIndicatorView.bounds)

      bannerIndicatorView.layer.cornerRadius =
          bannerIndicatorView.bounds.height / 2

      bannerIndicatorView.layer.masksToBounds = true
  }
}
