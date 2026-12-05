//
//  PhoenixSelectedAudioDetailsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 13/02/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixSelectedAudioDetailsTableViewCell: UITableViewCell {

    @IBOutlet weak var imageview: UIImageView!
    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var btn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setUp()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func setUp() {
        imageview.tintColor = UIColor.textColor()
        lbl.font = UIFont.lblNormal().withSize(15)
        lbl.textColor = UIColor.textColor()
    }
    
}
