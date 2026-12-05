//
//  NoReferralActivityTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 11/01/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class NoReferralActivityTableViewCell: UITableViewCell {

  @IBOutlet weak var noReferralActivityLbl: UILabel!
  
    override func awakeFromNib() {
      super.awakeFromNib()
      noReferralActivityLbl.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_REFERRAL_ACTIVITY),font: UIFont.lblNormal().withSize(14),textColor: UIColor.textColor(),textAlignment: .center)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
