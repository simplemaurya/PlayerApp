//
//  MenuShowingBelow.swift
//  MUVI-iOS
//
//  Created by Nikhil air on 7/25/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class MenuShowingBelow: UITableViewCell
{
    
    
    @IBOutlet weak var labelSPec: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.labelSPec.textColor = UIColor.textColor()
        self.labelSPec.font = UIFont.normalText()
        
        //self.labelSPec.font = UIFont.normalText()//self.labelSPec.font.withSize(18)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}
