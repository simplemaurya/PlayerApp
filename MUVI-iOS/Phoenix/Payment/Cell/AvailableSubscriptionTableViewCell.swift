//
//  AvailableSubscriptionTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 14/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class AvailableSubscriptionTableViewCell: UITableViewCell {

    @IBOutlet weak var planView: UIView!
    @IBOutlet weak var planDetailsView: UIStackView!
    @IBOutlet weak var freeTrialView: UIView!
    
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var planActive: UILabel!
    @IBOutlet weak var planPrice: UILabel!
    @IBOutlet weak var isExpand: UILabel!
    @IBOutlet weak var planDetails: UILabel!
    @IBOutlet weak var freeTrial: UILabel!
    
    @IBOutlet weak var planCheckOut: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
