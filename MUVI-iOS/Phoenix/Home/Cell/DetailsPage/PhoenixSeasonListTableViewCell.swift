//
//  SeasonListTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 02/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixSeasonListTableViewCell: UITableViewCell {
    
    //Table View Data Set
    
    @IBOutlet weak var seasonTitleLable: UILabel!
    @IBOutlet weak var seasonIconCheck: UIImageView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.seasonTitleLable.textColor = UIColor.textColor()
        self.seasonTitleLable.font = UIFont.lblNormal().withSize(14)
    }
}
