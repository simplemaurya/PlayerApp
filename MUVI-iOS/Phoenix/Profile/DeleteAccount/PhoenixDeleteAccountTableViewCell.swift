//
//  PhoenixDeleteAccountTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 13/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixDeleteAccountTableViewCell: UITableViewCell {

    @IBOutlet weak var closureLabel: UILabel!
    
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var message1Label: UILabel!
   
    @IBOutlet weak var checkboxSelectionImageView: UIImageView!
    @IBOutlet weak var checkboxButton: UIButton!
    @IBOutlet weak var confirmationMsgLabel: UILabel!
    
    @IBOutlet weak var message2Label: UILabel!
    
    @IBOutlet weak var buttonStackView: UIStackView!
    @IBOutlet weak var closeAccountButton: UIButton!
    var lineSpacing: CGFloat = 7.0
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setupView() {
// change started on 2-Oct-2023 By Shivam For Bug Fixing
        titleLabel.setLabelDefaultProperty(text:"\(LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_READ_THIS_CAREFULLY)):",font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
// change ended
        message1Label.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_YOUR_DATA),font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)

       let closureText = LanguageTranslation.shared.getLangString(key: LanguageKey.ACCOUNT_CLOSURE_IS_A_PERMANENT_ACTION)
       
        let normalTextIndex = closureText.index(closureText.startIndex, offsetBy: 21)
        let normalText = closureText[..<normalTextIndex]
        let boldText = closureText.suffix(16)
       // self.closureLabel.font = UIFont.normalText().withSize(13)
        self.closureLabel.attributedText(withString:String(normalText) , boldString: String(boldText),font: UIFont.normalText().withSize(13))
        
        confirmationMsgLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CLOSE_AND_DELETE_DATA),font: UIFont.normalText().withSize(13),textColor: UIColor.textColor(),textAlignment: .left)
        
      //  self.message2Label.text = UDConstant.getLangString(language: Language.DELETE_ACCOUNT_MESSAGE_2)

      //  self.confirmationMessageLabel.text = UDConstant.getLangString(language: Language.DELETE_ACCOUNT_CONFIRMATION_TEXT)
        
      //  self.titleLabel.textColor = .textColor()
       
     //   self.message1Label.textColor = .textColor().withAlphaComponent(0.6)
      //  self.message2Label.textColor = .textColor().withAlphaComponent(0.6)
      //  self.confirmationMessageLabel.textColor = .textColor()

        self.message1Label.setLineSpacing(lineSpacing)
      //  self.message2Label.setLineSpacing(lineSpacing)
        self.confirmationMsgLabel.setLineSpacing(3.0)
    }

}
