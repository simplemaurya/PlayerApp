//
//  MenusTableViewCellHeader.swift
//  MUVI-iOS
//
//  Created by Nikhil air on 7/13/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class MenusTableViewCellHeader: UITableViewCell
{
    
    @IBOutlet weak var images1: UIImageView!
    
    @IBOutlet weak var label1: UIButton!
    
    @IBOutlet weak var btnforView: UIView!
    
    @IBOutlet weak var btnExpandable: UIButton!
    @IBOutlet weak var myView1: UIView!
    
    @IBOutlet weak var ppvCategoryView: UIView!
    
    @IBOutlet weak var categoryExpandableBtn: UIButton!
    @IBOutlet weak var ppvCategoryTitle: CustomUITextField!
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.label1.titleLabel?.font = UIFont.normalText()
        self.btnExpandable.setFATitleColor(color: UIColor.textColor(), forState: .normal)
        self.btnExpandable.setFATitleColor(color: UIColor.textColor(), forState: .selected)
        self.btnExpandable.setFAIcon(icon: .FAAngleDown, iconSize: 18, forState: .normal)
        self.btnExpandable.setFAIcon(icon: .FAAngleUp, iconSize: 18, forState: .selected)
        self.categoryExpandableBtn.setFATitleColor(color: UIColor.buttonColor(), forState: .normal)
        self.categoryExpandableBtn.setFATitleColor(color: UIColor.buttonColor(), forState: .selected)
        self.categoryExpandableBtn.setFAIcon(icon: .FAAngleDown, iconSize: 18, forState: .normal)
        self.categoryExpandableBtn.setFAIcon(icon: .FAAngleUp, iconSize: 18, forState: .selected)
    }
}
