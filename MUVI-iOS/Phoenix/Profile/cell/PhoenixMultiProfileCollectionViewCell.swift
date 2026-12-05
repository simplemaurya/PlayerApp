//
//  PhoenixMultiProfileCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 12/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PhoenixMultiProfileCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var checkButtton: UIButton!
    @IBOutlet weak var avatarImage: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.checkButtton.setImage(UIImage(named: "cell_tick"), for: .normal)
        checkButtton.tintColor = UIColor.textColor()
        checkButtton.backgroundColor = UIColor.buttonColor()
        self.checkButtton.layer.cornerRadius = self.checkButtton.bounds.height/2
    }
}
