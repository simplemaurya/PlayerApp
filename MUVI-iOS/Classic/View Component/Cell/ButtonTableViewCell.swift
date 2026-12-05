//
//  ButtonTableViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 16/06/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class ButtonTableViewCell: UITableViewCell {

    @IBOutlet weak var okayButton: UIButton!
    @IBOutlet weak var clearButton: UIButton!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
