//
//  AudioSleepTimerTableViewCell.swift
//  Sapphire
//
//  Created by Shivam'Muvi Mac on 17/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class AudioSleepTimerTableViewCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel : UILabel!
    @IBOutlet weak var checkImage : UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.contentView.backgroundColor = .appbackgroundColor()
        self.titleLabel.font = UIFont.normalText().withSize(15)
        self.titleLabel.textColor = .textColor()
        checkImage.image = UIImage(named: "icon_check")?.withRenderingMode(.alwaysTemplate)
        checkImage.tintColor = UIColor.buttonColor()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}
