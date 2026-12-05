//
//  ReferralLinkTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/12/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit

protocol ReferralinkDelegate: AnyObject{
  func btnCopyClicked()
  func btnShareClicked()
}

class ReferralLinkTableViewCell: UITableViewCell {

  @IBOutlet weak var txtReferralLink: UITextField!
  
  @IBOutlet weak var btnCopyLink: UIButton!
  @IBOutlet weak var btnShareLink: UIButton!
  
  weak var delegate: ReferralinkDelegate!
  
  override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        // Initialization code
    }

  func setupUI(){
    txtReferralLink.setTextFieldDefaultProperty(font:UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .center,backgroundColor:.clear,borderColor: UIColor.placeHolderColor())
    txtReferralLink.isUserInteractionEnabled = false
    
    btnCopyLink.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.COPY), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.placeHolderColor())
    
    btnShareLink.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE), font:UIFont.lblBold().withSize(15), textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
  }
  
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

  @IBAction func copyLinkAction(_ sender: UIButton) {
    UIPasteboard.general.string = txtReferralLink.text
    let keyWindow = UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap { $0.windows }
        .first { $0.isKeyWindow }
    keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK_COPIED),
                        backgroundColor: nil,
                        messageColor: UIColor.toast_message_Color())
  }
  
  @IBAction func shareLinkAction(_ sender: UIButton) {
    self.delegate.btnShareClicked()
  }
  
}
