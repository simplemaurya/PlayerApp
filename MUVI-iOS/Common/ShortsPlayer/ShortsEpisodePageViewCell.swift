//
//  ShortsEpisodePageViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 27/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class ShortsEpisodePageViewCell: UICollectionViewCell {
    
  @IBOutlet weak var pageRangeLabel: UILabel!
  
  override func awakeFromNib() {
    super.awakeFromNib()
    
    self.pageRangeLabel.textColor = UIColor.white
    self.pageRangeLabel.font = UIFont.lblBold().withSize(14)
        
  }
}
