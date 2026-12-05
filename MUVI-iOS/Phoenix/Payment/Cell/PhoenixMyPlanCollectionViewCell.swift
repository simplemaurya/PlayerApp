//
//  PhoenixMyPlanCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 31/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixMyPlanCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var planTopView: UIView!
    @IBOutlet weak var planButtonView: UIView!
    @IBOutlet weak var planNameLabel: UILabel!
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var planDetailsView: UIView!
    @IBOutlet weak var btnChange: UIButton!
    
    
    //Plan Duration
    @IBOutlet weak var planDurationStackView: UIStackView!
    @IBOutlet weak var planDurationLabel: UILabel!
    @IBOutlet weak var planDuration: UILabel!
    @IBOutlet weak var canceledLabel: UILabel!
    
    //Plan Amount
    @IBOutlet weak var planAmountStackView: UIStackView!
    @IBOutlet weak var planAmountLabel: UILabel!
    @IBOutlet weak var planAmount: UILabel!
    
    //Next Billing
    @IBOutlet weak var nextBillingStackView: UIStackView!
    @IBOutlet weak var nextBillingLabel: UILabel!
    @IBOutlet weak var nextBilling: UILabel!
    
    private var planButtonViewConstraints: [NSLayoutConstraint] = []
    private var planDetailsViewConstraints: [NSLayoutConstraint] = []
    private var canceledLabelStatusOnlyTopConstraint: NSLayoutConstraint?
    
    var myPlansViewModel: MyPlanViewModel! {
        didSet {
            
            //Plan Label
            self.planNameLabel.font = UIFont.lblBold().withSize(16)
            self.planNameLabel.text = self.myPlansViewModel.name
            self.planNameLabel.textColor = UIColor.textColor()
            
            //Plan Duration
            self.planDurationLabel.textColor = UIColor.descriptionTextColor()
            self.planDurationLabel.font = UIFont.lblNormal().withSize(13)
            self.planDurationLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAN_DURATION)
            self.planDurationLabel.textAlignment = .left
            self.planDuration.textColor = UIColor.textColor()
            self.planDuration.font = UIFont.lblBold().withSize(14)
            self.planDuration.text = self.myPlansViewModel.planDuration
            self.planDuration.textAlignment = .right
            
            //Plan Amount
            self.planAmountLabel.textColor = UIColor.descriptionTextColor()
            self.planAmountLabel.font = UIFont.lblNormal().withSize(13)
            self.planAmountLabel.textAlignment = .left
            self.planAmountLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.AMOUNT)
            self.planAmount.textColor = UIColor.textColor()
            self.planAmount.font = UIFont.lblBold().withSize(14)
            self.planAmount.text = self.myPlansViewModel.planAmount
            self.planAmount.textAlignment = .right
            
            //Next Billing
            self.nextBillingLabel.textColor = UIColor.descriptionTextColor()
            self.nextBillingLabel.font = UIFont.lblNormal().withSize(13)
            self.nextBillingLabel.textAlignment = .left
            self.nextBillingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NEXT_BILLING)
            self.nextBilling.textColor = UIColor.textColor()
            self.nextBilling.font = UIFont.lblBold().withSize(14)
            self.nextBilling.text = self.myPlansViewModel.nextBillingDate
            self.nextBilling.textAlignment = .right
            
            let isFreePlan = myPlansViewModel.isFreePlan == 1
            let shouldShowStatusLabel = !(myPlansViewModel.status == "Active" && myPlansViewModel.isExpired == false)
            self.planDetailsView.isHidden = isFreePlan
            
            self.btnCancel.setTitle(LanguageTranslation.shared.getLangString(key: isFreePlan ? LanguageKey.CANCEL : LanguageKey.MANAGE).uppercased(), for: .normal)
            
            if myPlansViewModel.status == "Active" && myPlansViewModel.isExpired == false {
                self.canceledLabel.isHidden = true
                self.btnCancel.isHidden = false
                self.btnChange.isHidden = false
            } else {
                self.canceledLabel.isHidden = false
                self.btnCancel.isHidden = true
                self.btnChange.isHidden = true
                
                if myPlansViewModel.isExpired == true {
                    self.canceledLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.EXPIRED)
                    self.canceledLabel.font = UIFont.lblNormal().withSize(16)
                    self.canceledLabel.textColor = UIColor(hex: "#EB5757", alpha: 1.0)
                } else {
                    self.canceledLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCELLED)
                    self.canceledLabel.font = UIFont.lblNormal().withSize(16)
                    self.canceledLabel.textColor = UIColor(hex: "#F2994A", alpha: 1.0)
                }
            }
            
            self.configurePlanButtonView(isFreePlan: isFreePlan, shouldShowStatusLabel: shouldShowStatusLabel)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        //Plan Top View
        self.planTopView.backgroundColor = UIColor.buttonColor()
        self.planTopView.layer.cornerRadius = 8
        self.planTopView.layer.masksToBounds = true
        self.planTopView.clipsToBounds = true
        
        //Plan Bottom View
        self.planButtonView.backgroundColor = UIColor.clear
        
        //Cancel Button
        self.btnCancel.backgroundColor = UIColor.textColor().withAlphaComponent(0.3)
        self.btnCancel.layer.cornerRadius = 4
        self.btnCancel.layer.masksToBounds = true
        self.btnCancel.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE).uppercased(), for: .normal)
        self.btnCancel.titleLabel?.font = UIFont.lblNormal().withSize(12)
        self.btnCancel.setTitleColor(UIColor.textColor(), for: .normal)
        
        //Change Button
        self.btnChange.backgroundColor = UIColor.textColor().withAlphaComponent(0.3)
        self.btnChange.layer.cornerRadius = 4
        self.btnChange.layer.masksToBounds = true
        self.btnChange.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE).uppercased(), for: .normal)
        self.btnChange.titleLabel?.font = UIFont.lblNormal().withSize(12)
        self.btnChange.setTitleColor(UIColor.textColor(), for: .normal)
        
        //Plan Details View
        self.planDetailsView.backgroundColor = UIColor.placeHolderColor()
        self.planDetailsView.layer.cornerRadius = 8
        self.planDetailsView.layer.masksToBounds = true
        self.planButtonViewConstraints = self.planButtonView.constraints
        self.planDetailsViewConstraints = self.planButtonView.constraints.filter {
            $0.firstItem === self.planDetailsView || $0.secondItem === self.planDetailsView
        }
        
        self.canceledLabelStatusOnlyTopConstraint = self.canceledLabel.topAnchor.constraint(equalTo: self.planButtonView.topAnchor)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        self.planDetailsView.isHidden = false
        self.configurePlanButtonView(isFreePlan: false, shouldShowStatusLabel: false)
    }
    
    private func configurePlanButtonView(isFreePlan: Bool, shouldShowStatusLabel: Bool) {
        self.canceledLabelStatusOnlyTopConstraint?.isActive = false
        self.planButtonViewConstraints.forEach { $0.isActive = true }
        self.planDetailsViewConstraints.forEach { $0.isActive = true }
        self.planButtonView.isHidden = false
        
        if isFreePlan && !shouldShowStatusLabel {
            self.planButtonView.isHidden = true
            self.planButtonViewConstraints.forEach { $0.isActive = false }
        } else if isFreePlan && shouldShowStatusLabel {
            self.planDetailsViewConstraints.forEach { $0.isActive = false }
            self.canceledLabelStatusOnlyTopConstraint?.isActive = true
        }
    }
}
