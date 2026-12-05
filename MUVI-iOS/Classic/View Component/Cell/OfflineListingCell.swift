//
//  OfflineListingCell.swift
//  MUVI-iOS
//
//  Created by Monali's Mac on 10/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class OfflineListingCell: UITableViewCell {

     @IBOutlet weak var deleteButton: UIButton!
     @IBOutlet weak var cardView: UIView!
     @IBOutlet weak var playEpisode: UIButton!
     
     @IBOutlet weak var childTitle: UILabel!
     @IBOutlet weak var fileSize: UILabel!
     @IBOutlet weak var pravachanImage: UIImageView!
     
     @IBOutlet weak var episodeDetailsView: UIView!
    
     
     @IBOutlet weak var widthImage: NSLayoutConstraint!
     @IBOutlet weak var widthEpisode: NSLayoutConstraint!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
