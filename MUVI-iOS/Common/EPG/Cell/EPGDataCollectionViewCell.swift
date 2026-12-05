//
//  EPGDataCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 24/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGDataCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var innerView: UIView!
    
    var rowIndex = 0
    var columnIndex = 0
    var cellFrame = CGRect()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.innerView.clipsToBounds = true
        self.innerView.layer.cornerRadius = 4
        self.contentView.backgroundColor = .white.withAlphaComponent(0.1)
        self.titleLabel.setLabelDefaultProperty(text: "No Program", font: .lblNormal().withSize(14), textColor: .textColor(), textAlignment: .left)
      
       innerView.frame = contentView.bounds.insetBy(dx: 1, dy: 0)
    }
}
