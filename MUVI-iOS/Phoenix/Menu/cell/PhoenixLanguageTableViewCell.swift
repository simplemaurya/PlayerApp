//
//  PhoenixLanguageTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 26/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixLanguageTableViewCell: UITableViewCell {

    @IBOutlet var languageText: UILabel!
    @IBOutlet var tickImage: UIImageView!
    @IBOutlet var languageView: UIStackView!
    @IBOutlet var cellBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.languageText.setLabelDefaultProperty(text:"English (US)",font: UIFont.normalText().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.tickImage.image = UIImage(named: "icon_check")?.withRenderingMode(.alwaysTemplate)
        self.tickImage.tintColor = UIColor.buttonColor()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
