//
//  DescriptionCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 27/11/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit

class DescriptionCell: UITableViewCell {
    
    @IBOutlet weak var castDescription: ExpandableLabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.castDescription.textColor = UIColor.descriptionTextColor()
        self.castDescription.font = UIFont.lblNormal()
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        // label.collapsed = true
        self.castDescription.text = nil
    }
    
    
}
