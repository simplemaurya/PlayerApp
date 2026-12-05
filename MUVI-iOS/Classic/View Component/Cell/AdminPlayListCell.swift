//
//  AdminPlayListCell.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 02/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
import UIKit

class AdminPlayListCell: UICollectionViewCell
{
 
    @IBOutlet weak var adminPlayListlabel: UILabel!
    @IBOutlet weak var adminPlayListimage: UIImageView!
    @IBOutlet weak var adminPlayListgradient: UIImageView!
    
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
//        self.adminPlayListlabel.text = ""
        self.adminPlayListlabel.font = UIFont.btnViewAll()
        self.adminPlayListlabel.backgroundColor = .clear
        self.adminPlayListlabel.textColor = UIColor.whiteTitleColor()
        self.adminPlayListlabel.isHidden = true
       // self.gradient.isHidden = true
    }
    
  
}
