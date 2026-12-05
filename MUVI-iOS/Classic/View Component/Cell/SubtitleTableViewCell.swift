//
//  SubtitleTableViewCell.swift
//  BMPlayer
//
//  Created by Muvi on 25/07/17.
//  Copyright © 2017 CocoaPods. All rights reserved.
//

import UIKit

class SubtitleTableViewCell: UITableViewCell {

    @IBOutlet weak var subtitleLabewl: UILabel!
    
    @IBOutlet weak var subtitleImage: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
