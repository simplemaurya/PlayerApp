//
//  PhoenixMenuTableViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 04/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixMenuTableViewCell: UITableViewCell {

    @IBOutlet weak var lblTitile: UILabel!
    @IBOutlet weak var btnExpand: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        lblTitile.textColor = UIColor.textColor()
        lblTitile.font = UIFont.lblBold().withSize(16)
        if #available(iOS 15.0, *) {
            btnExpand.tintColor = UIColor.textColor()
        } else {
            btnExpand.imageView?.tintColor = UIColor.textColor()
        }
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

}
