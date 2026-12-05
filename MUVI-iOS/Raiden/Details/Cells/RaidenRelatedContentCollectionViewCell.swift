//
//  RaidenRelatedContentCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 05/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenRelatedContentCollectionViewCell: UICollectionViewCell {

  @IBOutlet weak var imgRelatedContent: UIImageView!
  @IBOutlet weak var lblContentName: UILabel!
  @IBOutlet weak var playIcon: UIImageView!
  @IBOutlet weak var freeTag: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
      lblContentName.textColor = UIColor.textColor()
      lblContentName.font = UIFont.lblNormal()
      lblContentName.numberOfLines = 2

      imgRelatedContent.clipsToBounds = true
      imgRelatedContent.layer.cornerRadius = 4.0

        playIcon.backgroundColor = UIColor.appbackgroundColor()
        playIcon.image = UIImage(named: "play_button_icon")
        playIcon.tintColor = UIColor.buttonColor()
        playIcon.layer.cornerRadius = playIcon.frame.height/2
        
    }

}
