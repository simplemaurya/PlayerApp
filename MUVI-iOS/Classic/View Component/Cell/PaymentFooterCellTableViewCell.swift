//
//  PaymentFooterCellTableViewCell.swift
//  MUVI-iOS
//
//  Created by Monali's Mac on 07/07/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class PaymentFooterCellTableViewCell: UITableViewCell {

    @IBOutlet weak var subscriptionDetailsText: UILabel!
    
    @IBOutlet weak var privacyPolicyBtn: UIButton!
    @IBOutlet weak var termsCondition: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        subscriptionDetailsText.textColor = .textColor()
        subscriptionDetailsText.font = UIFont.lblNormal()
        
        privacyPolicyBtn.backgroundColor = .clear
        termsCondition.backgroundColor = .clear
        
        privacyPolicyBtn.setTitleColor(.buttonColor(), for: .normal)
        termsCondition.setTitleColor(.buttonColor(), for: .normal)
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
