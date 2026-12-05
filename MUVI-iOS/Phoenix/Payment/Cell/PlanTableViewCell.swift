//
//  PlanTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 18/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

protocol PlanTableViewCellDelegate: AnyObject {
    func didTapCheckout(_ cell: PlanTableViewCell)
}

class PlanTableViewCell: UITableViewCell {
    
    @IBOutlet weak var planView: UIView!
    @IBOutlet weak var planDetailsView: UIView!
    @IBOutlet weak var checkoutView: UIView!
    @IBOutlet weak var planPriceView: UIView!
    
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var planPrice: UILabel!
    @IBOutlet weak var lessMore: UILabel!
    @IBOutlet weak var freeTrial: UILabel!
    @IBOutlet weak var planDuration: UILabel!
    @IBOutlet weak var planAmount: UILabel!
    @IBOutlet weak var planNextBilling: UILabel!
    @IBOutlet weak var planDurationValue: UILabel!
    @IBOutlet weak var planAmountValue: UILabel!
    @IBOutlet weak var planNextBillingValue: UILabel!
    @IBOutlet weak var active: UILabel!
    
    @IBOutlet weak var checkoutBtn: UIButton!
    
    @IBOutlet weak var planDescription: TappableLabel!
    
    @IBOutlet weak var checkoutWidth: NSLayoutConstraint!
    @IBOutlet weak var freetrialHeight: NSLayoutConstraint!
    @IBOutlet weak var planPriceHeight: NSLayoutConstraint!
    
    weak var delegate: PlanTableViewCellDelegate?
    
    var isExpanded = false

    var onExpandCollapse: (() -> Void)?
    
    var plan: PlanListModel? {
        didSet {
            planName.text = plan?.name
            planPrice.text = "\(plan?.currencySymbol ?? "")\(plan?.subscriptionPlanPrice ?? 0.0) / \(plan?.planInterval ?? 0)\(plan?.planIntervalUnit ?? "")"
            planDurationValue.text = "\(plan?.planInterval ?? 0)\(plan?.planIntervalUnit ?? "")"
            planAmountValue.text = "\(plan?.currencySymbol ?? "")\(plan?.subscriptionPlanPrice ?? 0.0)"
            freeTrial.text = "Try \(plan?.planFreeTrialInterval ?? 0)-\(plan?.planFreeTrialUnit ?? "") Free Trial"
            freeTrial.isHidden = (plan?.planFreeTrialInterval ?? 0 > 0) ? false : true
            freetrialHeight.constant = (freeTrial.isHidden) ? 0 : 25
            
            if plan?.short_desc?.isEmpty == false {
                let description = plan?.short_desc ?? ""
                let less = " Less"
                
                let attributedString = NSMutableAttributedString(
                    string: description + less
                )
                
                attributedString.addAttributes([
                    .font: UIFont.lblNormal().withSize(13),
                    .foregroundColor: UIColor.descriptionTextColor()
                ], range: NSRange(
                    location: 0,
                    length: description.count
                ))
                
                let lessRange = NSRange(
                    location: description.count,
                    length: less.count
                )
                
                attributedString.addAttributes([
                    .font: UIFont.lblNormal().withSize(13),
                    .foregroundColor: UIColor.buttonColor()
                ], range: lessRange)
                
                planDescription.attributedText = attributedString
                planDescription.tappableRange = lessRange
                
                planDescription.onTapRange = { [weak self] in
                    guard let self = self else { return }
                    
                    self.isExpanded = false
                    self.onExpandCollapse?()
                }
            }
            else {
                lessMore.isHidden = true
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        backgroundConfiguration = .clear()
        
        setUI()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()

        isExpanded = false
        onExpandCollapse = nil

        planDetailsView.isHidden = true
        planDescription.isHidden = true
        lessMore.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_)
    }
    
    @IBAction func checkoutButtonTapped(_ sender: UIButton) {
        delegate?.didTapCheckout(self)
    }
}

extension PlanTableViewCell {
    
    private func setUI() {
        planView.layer.cornerRadius = 12
        planView.layer.masksToBounds = true
        planView.backgroundColor = .placeHolderColor()
        
        planDetailsView.layer.cornerRadius = 12
        planDetailsView.layer.masksToBounds = true
        planDetailsView.backgroundColor = .appbackgroundColor()
        planDetailsView.isHidden = true
        planDetailsView.isUserInteractionEnabled = false
        
        planName.font = UIFont.lblNormal().withSize(16)
        planName.textColor = UIColor.textColor()
        
        planPrice.font = UIFont.lblNormal().withSize(13)
        planPrice.textColor = UIColor.descriptionTextColor()
        
        lessMore.font = UIFont.lblNormal().withSize(13)
        lessMore.textColor = UIColor.buttonColor()
        lessMore.isUserInteractionEnabled = true
        lessMore.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(lessMoreAction))
        lessMore.addGestureRecognizer(tapGesture)
        
        freeTrial.font = UIFont.lblNormal().withSize(10)
        freeTrial.textColor = UIColor.textColor()
        freeTrial.backgroundColor = .appbackgroundColor().withAlphaComponent(0.5)
        
        planDuration.font = UIFont.lblNormal().withSize(13)
        planDuration.textColor = UIColor.descriptionTextColor()
        
        planAmount.font = UIFont.lblNormal().withSize(13)
        planAmount.textColor = UIColor.descriptionTextColor()
        
        planNextBilling.font = UIFont.lblNormal().withSize(13)
        planNextBilling.textColor = UIColor.descriptionTextColor()
        
        planDurationValue.font = UIFont.lblNormal().withSize(13)
        planDurationValue.textColor = UIColor.textColor()
        
        planAmountValue.font = UIFont.lblNormal().withSize(13)
        planAmountValue.textColor = UIColor.textColor()
        
        planNextBillingValue.font = UIFont.lblNormal().withSize(13)
        planNextBillingValue.textColor = UIColor.textColor()
        
        planDescription.font = UIFont.lblNormal().withSize(13)
        planDescription.textColor = UIColor.descriptionTextColor()
        planDescription.numberOfLines = 0
        planDescription.lineBreakMode = .byWordWrapping
        planDescription.isUserInteractionEnabled = true
        
        checkoutBtn.tintColor = UIColor.descriptionTextColor()
        
        active.font = UIFont.lblBold().withSize(9)
        active.textColor = .white
        active.backgroundColor = UIColor(red: 0.15, green: 0.35, blue: 0.12, alpha: 1.0)
        active.textAlignment = .center
        active.layer.cornerRadius = active.bounds.height / 2
        active.layer.borderWidth = 1
        active.layer.borderColor = UIColor.systemGreen.cgColor
        active.layer.masksToBounds = true
        active.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVE)
    }
    
    @objc private func lessMoreAction() {
        isExpanded.toggle()
        lessMore.text = isExpanded ? LanguageTranslation.shared.getLangString(key: LanguageKey.LESS) : LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_)
        onExpandCollapse?()
    }
    
    func configureLayout(plan: PlanListModel, activePlan: Bool, isExpanded: Bool) {
        active.isHidden = !activePlan
        self.isExpanded = isExpanded
        
        if activePlan {
            /// Active plan
            planDetailsView.isHidden = !isExpanded
            planDescription.isHidden = true
            lessMore.isHidden = false
            lessMore.text = isExpanded ? LanguageTranslation.shared.getLangString(key: LanguageKey.LESS) : LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_)
            checkoutView.isHidden = true
            checkoutWidth.constant = 0
            planNextBillingValue.text = SubscriptionService.shared.activePlanInfo?.nextBilling
        } else {
            /// Non-Active plan
            planDetailsView.isHidden = true
            planDescription.isHidden = !isExpanded
            
            let hasDescription = !(plan.short_desc?.isEmpty ?? true)
            let isFreePlan = plan.isFreePlan == 1
            
            lessMore.isHidden = !hasDescription || isExpanded
            lessMore.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_)
            
            checkoutView.isHidden = false
            checkoutWidth.constant = 30
            
            planPrice.isHidden = isFreePlan
            
            if isFreePlan {
                planPriceHeight.constant = (hasDescription && !isExpanded) ? 20 : 0
            }
        }
    }
}
