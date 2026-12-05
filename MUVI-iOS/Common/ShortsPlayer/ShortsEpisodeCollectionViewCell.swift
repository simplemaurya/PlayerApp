//
//  ShortsEpisodeCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 27/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class ShortsEpisodeCollectionViewCell: UICollectionViewCell {
    
  @IBOutlet weak var episodeLabel: UILabel!
  
  @IBOutlet weak var equalizerImageview: UIImageView!
  var activityIndicator:NVActivityIndicatorView!
  
  override func awakeFromNib() {
    super.awakeFromNib()
    
    self.episodeLabel.textColor = UIColor.white
    self.episodeLabel.font = UIFont.lblBold().withSize(14)
    
    self.episodeLabel.backgroundColor = UIColor.defaultEpisodeBGColor()
    
    let rect = CGRect(
        origin: CGPoint(x: 0, y: 0),
        size: CGSize(width: self.equalizerImageview.frame.width,height: self.equalizerImageview.frame.height)
    )
    activityIndicator = NVActivityIndicatorView(frame: rect,  type: .audioEqualizer, color: UIColor.systemYellow)
    self.equalizerImageview.addSubview(activityIndicator)
    
  }
  
  override func prepareForReuse() {
      super.prepareForReuse()

      activityIndicator.stopAnimating()
      activityIndicator.isHidden = true
  }
}

