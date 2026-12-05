//
//  RestorePurchaseCollectionReusableView.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 02/08/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class RestorePurchaseCollectionReusableView: UICollectionReusableView {
    
    //Restore Purchase View
    @IBOutlet weak var restorePurchaseView: UIView!
    @IBOutlet weak var restorePurchaseViewFirstLabel: UILabel!
    @IBOutlet weak var restorePurchaseViewSecondLabel: UILabel!
    @IBOutlet weak var restorePurchaseViewButton: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.restorePurchaseView.backgroundColor = .clear
        //Restore Plan
        self.restorePurchaseViewFirstLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.HAVING_AN_EXISTING_PLAN), font: .lblNormal().withSize(13), textColor: .textColor(), textAlignment: .right)
        self.restorePurchaseViewSecondLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.RESTORE_PURCHASE), font: .lblNormal().withSize(13), textColor: .buttonColor(), textAlignment: .left)
        self.restorePurchaseViewButton.backgroundColor = .clear
    }
}
