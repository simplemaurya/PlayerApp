//
//  EPGTimeCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 24/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGTimeCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var rightBorderview: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.rightBorderview.backgroundColor = .placeHolderColor()
        self.timeLabel.setLabelDefaultProperty(text: "", font: .normalText().withSize(14), textColor: .textColor(), textAlignment: .left)
    }

}
