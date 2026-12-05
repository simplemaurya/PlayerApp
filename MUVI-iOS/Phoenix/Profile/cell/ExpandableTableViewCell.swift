//
//  ExpandableTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 01/03/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit

class ExpandableTableViewCell: UITableViewCell {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var checkImage: UIImageView!
    
    var isSelect: Bool = false {
        didSet {
            self.checkImage.isHidden = !isSelect
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.titleLbl.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(), textAlignment: .left, backgroundColor: .clear)
        self.checkImage.tintColor = .buttonColor()
        self.checkImage.isHidden = true
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
}
