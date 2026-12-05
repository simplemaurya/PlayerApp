//
//  HeaderCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 21/03/19.
//  Copyright © 2019 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class HeaderAudioCell: UITableViewCell {
    @IBOutlet weak var headerImage: UIImageView!
    @IBOutlet weak var headerGradientImage: UIImageView!
    @IBOutlet weak var favoriteButton: UIButton!
    @IBOutlet weak var playAllButton: UIButton!
    @IBOutlet weak var numberOfSongs: UILabel!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var titleText: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.numberOfSongs.textColor = UIColor.trackNumber()
        self.numberOfSongs.text = ""
        self.titleText.numberOfLines = 0
        self.titleText.lineBreakMode = .byWordWrapping
        self.titleText.text = ""
        self.titleText.textColor = UIColor.whiteTitleColor()
        self.titleText.font = UIFont.boldSystemFont(ofSize: 15)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
}
