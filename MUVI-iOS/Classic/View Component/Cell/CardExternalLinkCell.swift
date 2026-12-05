//
//  CardExternalLinkCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 29/10/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit
class CardExternalLinkCell : UITableViewCell{
    
    @IBOutlet weak var externallinkview: UIView!
    @IBOutlet weak var externallinkName: UILabel!
    @IBOutlet weak var externallinkImage: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        //externallinkview.layer.cornerRadius = 8.0
    }
}
