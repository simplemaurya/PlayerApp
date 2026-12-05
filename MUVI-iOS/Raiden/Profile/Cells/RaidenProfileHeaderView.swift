//
//  RaidenProfileHeaderView.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 07/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenProfileHeaderView: UIView {
  @IBOutlet weak var imgProfile: UIImageView!
  @IBOutlet weak var lblName: UILabel!
  @IBOutlet weak var lblEmail: UILabel!
  @IBOutlet weak var btnLogin: UIButton!
  @IBOutlet weak var clickSignInButton: UIButton!
  //  @IBOutlet weak var accountSettingsLbl: UILabel!
    override func awakeFromNib() {
      super.awakeFromNib()
      self.backgroundColor = UIColor.appbackgroundColor()
      imgProfile.layer.cornerRadius = imgProfile.frame.height/2
      imgProfile.layer.masksToBounds = true
      imgProfile.clipsToBounds = true
      self.clickSignInButton.backgroundColor = UIColor.clear
 //   self.accountSettingsLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.ACCOUNT_SETTINGS),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .left)
  }
}
