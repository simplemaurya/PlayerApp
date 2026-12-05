//
//  PhoenixContentPartnerAboutUsCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 07/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixContentPartnerAboutUsCell: UITableViewCell {

    @IBOutlet weak var statusLbl: UILabel!
    @IBOutlet weak var joiningDate: UILabel!
    
    @IBOutlet weak var descriptionHeading: UILabel!
    
    @IBOutlet weak var descriptionText: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        statusLbl.font = .lblBold()
        statusLbl.textColor = .textColor()
        joiningDate.font = .lblNormal()
        joiningDate.textColor = .descriptionTextColor()
        descriptionHeading.font = .lblBold()
        descriptionHeading.textColor = .textColor()
        descriptionText.font = .lblNormal()
        descriptionText.textColor = .descriptionTextColor()
        
        statusLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.STATS)
        descriptionHeading.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DESCRIPTION)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
