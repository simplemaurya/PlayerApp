//
//  EPGChannelTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 24/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGChannelTableViewCell: UITableViewCell {
    
    @IBOutlet weak var channelLogoImageView: UIImageView!
    @IBOutlet weak var dayTitleLabel: UILabel!
    @IBOutlet weak var innerView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.innerView.backgroundColor = .gray
        self.channelLogoImageView.contentMode = .scaleAspectFit
        self.channelLogoImageView.backgroundColor = .clear
        self.innerView.layer.cornerRadius = 8
        self.innerView.clipsToBounds = true
        self.dayTitleLabel.setLabelDefaultProperty(text: "Today", font: .normalText().withSize(14), textColor: .white, textAlignment: .center)
    }
}
