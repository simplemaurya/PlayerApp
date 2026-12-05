//
//  DetailsCell.swift
//  Sapphire
//
//  Created by Sujit MacBook on 21/07/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
class DetailsCell: UITableViewCell{
    
    @IBOutlet weak var castandcrewstackview: UIStackView!
    @IBOutlet weak var label: ExpandableLabel!
    @IBOutlet weak var viewLabel: UIButton!
    @IBOutlet weak var castandcrew: UIButton!
    @IBOutlet weak var expandableViewHeight: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
       
        self.label.textColor = UIColor.descriptionTextColor()//UIColor.hintcolor()
        self.viewLabel.setTitleColor(UIColor.buttonColor(), for: .normal)
        self.castandcrew.setTitleColor(UIColor.buttonColor(), for: .normal)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        //label.collapsed = true
        label.text = nil
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
       
}
