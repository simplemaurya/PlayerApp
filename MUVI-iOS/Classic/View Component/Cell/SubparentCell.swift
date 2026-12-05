//
//  SubparentCell.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 11/01/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Foundation

class SubparentCell: UITableViewCell{
    
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var showLabel: UILabel!
    @IBOutlet weak var headerImage: UIImageView!
    
    @IBOutlet weak var separatorView: UIView!
    
   var appd = UIApplication.shared.delegate as! AppDelegate 
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.showLabel.textColor = UIColor.textColor()
        self.showLabel.font = UIFont.showLabel()
        self.label.textColor = UIColor.descriptionTextColor()
        self.label.font = UIFont.lblNormal()
        self.headerImage.layer.cornerRadius = CGFloat(self.appd.imageCornorRadioud)
        self.separatorView.backgroundColor = UIColor.bottomviewColor()
        
        //UIColor.hintcolor()
        
        //self.castandcrew.setTitleColor(UIColor.buttonColor(), for: .normal)
        
    }
}
