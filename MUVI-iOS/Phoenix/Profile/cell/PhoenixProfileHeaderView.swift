//
//  PhoenixProfileHeaderView.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 25/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixProfileHeaderView: UIView {
    @IBOutlet weak var imgProfile: UIImageView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblMobile: UILabel!
    @IBOutlet weak var btnLogin: UIButton!
    @IBOutlet weak var clickSignInButton: UIButton!
    @IBOutlet weak var lblSignIn: UILabel!
    //@IBOutlet weak var accountSettingsLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.backgroundColor = UIColor.appbackgroundColor()
        imgProfile.layer.cornerRadius = imgProfile.frame.height/2
        imgProfile.layer.masksToBounds = true
        imgProfile.clipsToBounds = true
        self.clickSignInButton.backgroundColor = UIColor.clear
       // self.accountSettingsLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.ACCOUNT_SETTINGS),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .left)
    }
}
