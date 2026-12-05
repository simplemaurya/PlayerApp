//
//  MaturityRatingTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 05/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class MaturityRatingTableViewCell: UITableViewCell {

    @IBOutlet weak var maturityName: UILabel!    
    @IBOutlet weak var tickButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.maturityName.textColor = UIColor.descriptionTextColor()
        self.maturityName.font = UIFont.lblBold().withSize(14)
        self.tickButton.layer.cornerRadius = self.tickButton.frame.height/2
        self.tickButton.backgroundColor = .buttonColor()
        self.tickButton.tintColor = .textColor()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

}
