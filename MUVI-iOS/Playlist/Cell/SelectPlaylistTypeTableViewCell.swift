//
//  SelectPlaylistTypeTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class SelectPlaylistTypeTableViewCell: UITableViewCell {

    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var selectTypeImageView: UIImageView!
    @IBOutlet weak var selectTypeLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.innerView.backgroundColor = UIColor.clear
        self.selectTypeImageView.image = self.selectTypeImageView.image?.withRenderingMode(.alwaysTemplate)
        self.selectTypeImageView.tintColor = UIColor.textColor()
        self.selectTypeLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(14), textColor: .textColor(), textAlignment: .left)
    }
}
