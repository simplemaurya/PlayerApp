//
//  AddToPlaylistActionTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 14/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class AddToPlaylistActionTableViewCell: UITableViewCell {

    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var firstHeadingLabel: UILabel!
    @IBOutlet weak var secondHeadingLabel: UILabel!
    @IBOutlet weak var addButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.innerView.backgroundColor = .clear
        self.contentView.backgroundColor = .clear
        self.firstHeadingLabel.setLabelDefaultProperty(text: "", font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .center)
        self.secondHeadingLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(11), textColor: .descriptionTextColor(), textAlignment: .center)
        self.addButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ADD), font: .lblBold().withSize(14), textColor: .textColor(),backgroundColor: .buttonColor())
        self.addButton.layer.cornerRadius = 8
    }
}
