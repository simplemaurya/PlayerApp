//
//  PhoenixDeleteFooterViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 14/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixDeleteFooterViewCell: UITableViewCell {

    @IBOutlet weak var closeAccountButton: UIButton!
   
    @IBOutlet weak var message2Label: UILabel!
    
    @IBOutlet weak var buttonStackView: UIStackView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setupView() {
        message2Label.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_NOTE_ACCOUNT_CLOSURE),font: UIFont.normalText().withSize(11),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        self.message2Label.setLineSpacing(5)
        self.setupFooterButtons()
    }

    func setupFooterButtons() {
        
        closeAccountButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CLOSE_MY_ACCOUNT), font:UIFont.lblBold().withSize(17), isEnabled: false)
        closeAccountButton.alpha = 0.3
      self.buttonStackView.backgroundColor = .appbackgroundColor()
   
      
    }
}
