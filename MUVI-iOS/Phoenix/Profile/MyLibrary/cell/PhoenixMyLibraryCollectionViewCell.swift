//
//  PhoenixMyLibraryCollectionViewCell.swift
//  Vishwam.tv
//
//  Created by Muvi on 09/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixMyLibraryCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var contentDurationLabel: UILabel!
    @IBOutlet weak var contentTitleLabel: UILabel!
    @IBOutlet weak var contentPosterImage: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.contentTitleLabel.textColor = UIColor.textColor()
        self.contentTitleLabel.font = UIFont.lblNormal()
        
        self.contentDurationLabel.textColor = UIColor.gray
        self.contentDurationLabel.font = UIFont.lblNormal()
        
        self.contentPosterImage.image = UIImage(named: "posterImage")
        self.contentPosterImage.contentMode = .scaleAspectFill
        self.contentPosterImage.layer.cornerRadius = 4.0
        self.layer.masksToBounds = true
        
        self.playIcon.setFAIconWithName(icon: .FAPlaycircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        //self.playIcon.isHidden = true
        self.playIcon.backgroundColor = .clear
    }
    
}
