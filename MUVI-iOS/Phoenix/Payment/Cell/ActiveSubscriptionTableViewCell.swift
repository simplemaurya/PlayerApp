//
//  SubscriptionTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 12/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class ActiveSubscriptionTableViewCell: UITableViewCell {
    
    @IBOutlet weak var planView: UIView!
    @IBOutlet weak var planDetailsView: UIView!
    @IBOutlet weak var freeTrialView: UIView!
    
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var planActive: UILabel!
    @IBOutlet weak var planPrice: UILabel!
    @IBOutlet weak var isExpand: UILabel!
    @IBOutlet weak var planDuration: UILabel!
    @IBOutlet weak var planDurationValue: UILabel!
    @IBOutlet weak var planAmount: UILabel!
    @IBOutlet weak var planAmountValue: UILabel!
    @IBOutlet weak var planNextBilling: UILabel!
    @IBOutlet weak var planNextBillingValue: UILabel!
    @IBOutlet weak var freeTrial: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setupUI()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    // Static UI Setup (colors, fonts, corner radius etc — set once)
    private func setupUI() {
        contentView.backgroundColor = UIColor.appbackgroundColor()
        contentView.clipsToBounds = true
        
        backgroundColor = .clear
        selectionStyle = .none
        clipsToBounds = true
        
        planView.backgroundColor = UIColor.placeHolderColor()
        planView.layer.cornerRadius = 12
        planView.clipsToBounds = true
        
        planDetailsView.backgroundColor = UIColor.appbackgroundColor()
        planDetailsView.layer.cornerRadius = 12
        planDetailsView.clipsToBounds = true
   
        planName.font = UIFont.lblBold().withSize(16)
        planName.textColor = UIColor.textColor()
        
        planActive.font = UIFont.lblNormal().withSize(13)
        planActive.text = "Active"
        planActive.textColor = UIColor.green
        
        planPrice.font = UIFont.lblNormal().withSize(13)
        planPrice.textColor = UIColor.descriptionTextColor()
        
        isExpand.font = UIFont.lblNormal().withSize(13)
        isExpand.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LESS)
        isExpand.textColor = UIColor.buttonColor()
        
        planDuration.font = UIFont.lblNormal().withSize(13)
        planDuration.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAN_DURATION)
        planDuration.textColor = UIColor.descriptionTextColor()
        
        planAmount.font = UIFont.lblNormal().withSize(13)
        planAmount.text = LanguageTranslation.shared.getLangString(key: LanguageKey.AMOUNT)
        planAmount.textColor = UIColor.descriptionTextColor()
        
        planNextBilling.font = UIFont.lblNormal().withSize(13)
        planNextBilling.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NEXT_BILLING)
        planNextBilling.textColor = UIColor.descriptionTextColor()
        
        planDurationValue.font = UIFont.lblNormal().withSize(13)
        planDurationValue.textColor = UIColor.textColor()
        
        planAmountValue.font = UIFont.lblNormal().withSize(13)
        planAmountValue.textColor = UIColor.textColor()
        
        planNextBillingValue.font = UIFont.lblNormal().withSize(13)
        planNextBillingValue.textColor = UIColor.textColor()
        
        freeTrialView.backgroundColor = UIColor.appbackgroundColor().withAlphaComponent(0.5)
        freeTrialView.layer.cornerRadius = 12
        freeTrialView.clipsToBounds = true
        
        freeTrial.font = UIFont.lblNormal().withSize(10)
        freeTrial.textColor = UIColor.textColor()
        freeTrial.textAlignment = .center
        
    }
}
