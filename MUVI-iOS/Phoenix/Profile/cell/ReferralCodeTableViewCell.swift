//
//  ReferralCodeTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/12/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit

class ReferralCodeTableViewCell: UITableViewCell {

  @IBOutlet weak var txtReferralCode: UITextField!
  
  @IBOutlet weak var btnCopyCode: UIButton!
  
  override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        setupTextField()
        // Initialization code
    }

  func setupUI(){
    btnCopyCode.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.COPY_CODE), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
  }
  
  func setupTextField(){
    txtReferralCode.setTextFieldDefaultProperty(font:UIFont.headerlable().withSize(40),textColor: UIColor.textColor(),textAlignment: .center,backgroundColor:.clear,borderColor: UIColor.placeHolderColor())
    txtReferralCode.text = UserDefaults.standard.string(forKey: UDKey.REFERRAL_CODE)
    txtReferralCode.isUserInteractionEnabled = false
  }
  
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

  @IBAction func copyCodeAction(_ sender: UIButton) {
    UIPasteboard.general.string = txtReferralCode.text
    let keyWindow = UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap { $0.windows }
        .first { $0.isKeyWindow }
    keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_CODE_COPIED),
                        backgroundColor: nil,
                        messageColor: UIColor.toast_message_Color())
  }
}
