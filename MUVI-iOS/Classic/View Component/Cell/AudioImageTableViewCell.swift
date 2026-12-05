//
//  AudioImageTableViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 20/06/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
//import AudioPlayerManager
class AudioImageTableViewCell: UITableViewCell {

    @IBOutlet weak var headerImage: UIImageView!
    @IBOutlet weak var headerBackgroundImage: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
       // headerImage.layer.cornerRadius = 70.0
       // headerImage.layer.masksToBounds = true
        
        headerImage.layer.cornerRadius = headerImage.frame.height/2
        headerImage.clipsToBounds = true
        
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
