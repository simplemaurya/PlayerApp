//
//  NoRatingTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 07/09/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class NoRatingTableViewCell: UITableViewCell {

    @IBOutlet weak var noRatingLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.noRatingLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.NO_RATING),font: UIFont.lblBold().withSize(15),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
