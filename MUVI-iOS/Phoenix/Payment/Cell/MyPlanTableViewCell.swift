//
//  MyPlanTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 10/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

//MARK: - MyPlanTableViewCellDelegate
protocol MyPlanTableViewCellDelegate: AnyObject {
    func didTapChange(_ cell: MyPlanTableViewCell)
    func didTapCancel(_ cell: MyPlanTableViewCell)
    func didTapManage(_ cell: MyPlanTableViewCell)
}

class MyPlanTableViewCell: UITableViewCell {
    
    @IBOutlet weak var planView: UIView!
    @IBOutlet weak var planPriceView: UIView!
    @IBOutlet weak var planDetailsView: UIView!
    @IBOutlet weak var btnView: UIView!
    @IBOutlet weak var infoView: UIView!
    
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var planPrice: UILabel!
    @IBOutlet weak var planDuration: UILabel!
    @IBOutlet weak var planDurationValue: UILabel!
    @IBOutlet weak var planAmount: UILabel!
    @IBOutlet weak var planAmountValue: UILabel!
    @IBOutlet weak var planNextBilling: UILabel!
    @IBOutlet weak var planNextBillingValue: UILabel!
    @IBOutlet weak var lessMore: UILabel!
    @IBOutlet weak var planUpcoming: UILabel!
    @IBOutlet weak var active: UILabel!
    
    @IBOutlet weak var cancelBtn: UIButton!
    @IBOutlet weak var changeBtn: UIButton!
    @IBOutlet weak var manageBtn: UIButton!
    
    @IBOutlet weak var infoImage: UIImageView!
    
    @IBOutlet weak var btnStackView: UIStackView!
    
    @IBOutlet weak var btnViewHeight: NSLayoutConstraint!
    @IBOutlet weak var planPriceHeight: NSLayoutConstraint!
    @IBOutlet weak var infoViewWidth: NSLayoutConstraint!
    
    weak var delegate: MyPlanTableViewCellDelegate?
    
    var hasUpcomingPlan: Bool = false
    
    var plan: MyPlanViewModel? {
        didSet {
            /// Plan status codes:
            /// - 0: plan expired
            /// - 1: plan active
            /// - 2: plan cancelled, queued for expiry
            /// - 3: plan renewal pending
            /// - 4: upcoming plan
            
            let isActivePlan = plan?.planStatus == 1
            let isPaidPlan = plan?.isFreePlan == 0
            let isUpcomingPlan = plan?.planStatus == 4
            let isFreePlan = plan?.isFreePlan == 1
            let isSpecificPlan = plan?.isSpecificPlan == 1
            
            active.isHidden = !isActivePlan

            /// View button is shown for active/upcoming plans.
            /// Specific plans that are active always show it, regardless of hasUpcomingPlan.
            let shouldShowViewButton = isUpcomingPlan || (isActivePlan && (isSpecificPlan || !hasUpcomingPlan))

            btnView.isHidden = !shouldShowViewButton
            btnViewHeight.constant = shouldShowViewButton ? 50 : 0
            
            /// Specific plan
            if isSpecificPlan {
                changeBtn.isHidden = true
                manageBtn.isHidden = !isActivePlan
                
                if isPaidPlan {
                    /// Active + Paid
                    cancelBtn.isHidden = true
                } else {
                    /// Active + Free
                    cancelBtn.isHidden = false
                }
            } else if isActivePlan {
                if isPaidPlan {
                    /// Active + Paid
                    cancelBtn.isHidden = true
                    changeBtn.isHidden = hasUpcomingPlan
                    manageBtn.isHidden = hasUpcomingPlan
                } else {
                    /// Active + Free
                    cancelBtn.isHidden = false
                    changeBtn.isHidden = false
                    manageBtn.isHidden = true
                }
            } else {
                /// Non-active
                cancelBtn.isHidden = true
                changeBtn.isHidden = true
                manageBtn.isHidden = true
            }
            
            /// Upcoming plan
            planUpcoming.isHidden = (isUpcomingPlan ) ? false : true
            infoView.isHidden = (isUpcomingPlan ) ? false : true
            infoViewWidth.constant = (isUpcomingPlan ) ? 35 : 0
            btnStackView.spacing = (isUpcomingPlan ) ? 0 : 15
            
            /// Free plan
            planPriceHeight.constant = isFreePlan ? 0 : 20
            
            /// Plan information
            planName.text = plan?.name ?? ""
            planPrice.text = "\(plan?.planAmount ?? "") / \(plan?.planDuration ?? "")"
            planDurationValue.text = isFreePlan ? "NA" : plan?.planDuration ?? ""
            planAmountValue.text = isFreePlan ? "0" : plan?.planAmount ?? ""
            planNextBillingValue.text = isFreePlan ? "NA" : plan?.nextBillingDate ?? ""
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        backgroundConfiguration = .clear()
        
        setupUI()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
    }
    
    @IBAction func cancelBtnAction(_ sender: UIButton) {
        delegate?.didTapCancel(self)
    }
    
    @IBAction func manageBtnAction(_ sender: UIButton) {
        delegate?.didTapManage(self)
    }
    
    @IBAction func changeBtnAction(_ sender: UIButton) {
        delegate?.didTapChange(self)
    }
}

extension MyPlanTableViewCell {
    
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
        
        cancelBtn.backgroundColor = UIColor.appbackgroundColor()
        cancelBtn.layer.cornerRadius = 12
        cancelBtn.layer.masksToBounds = true
        cancelBtn.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), for: .normal)
        cancelBtn.titleLabel?.font = UIFont.lblNormal().withSize(12)
        cancelBtn.setTitleColor(UIColor.descriptionTextColor(), for: .normal)
        
        changeBtn.backgroundColor = UIColor.buttonColor()
        changeBtn.layer.cornerRadius = 12
        changeBtn.layer.masksToBounds = true
        changeBtn.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PLAN), for: .normal)
        changeBtn.titleLabel?.font = UIFont.lblNormal().withSize(12)
        changeBtn.setTitleColor(UIColor.textColor(), for: .normal)
        
        manageBtn.backgroundColor = UIColor.appbackgroundColor()
        manageBtn.layer.cornerRadius = 12
        manageBtn.layer.masksToBounds = true
        manageBtn.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE), for: .normal)
        manageBtn.titleLabel?.font = UIFont.lblNormal().withSize(12)
        manageBtn.setTitleColor(UIColor.descriptionTextColor(), for: .normal)
        
        planName.font = UIFont.lblNormal().withSize(16)
        planName.textColor = UIColor.textColor()
        
        planPrice.font = UIFont.lblNormal().withSize(13)
        planPrice.textColor = UIColor.descriptionTextColor()
        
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
        
        lessMore.font = UIFont.lblNormal().withSize(13)
        lessMore.textColor = UIColor.buttonColor()
        lessMore.isUserInteractionEnabled = true
        lessMore.text = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_)
        lessMore.isHidden = true
        
        planUpcoming.font = UIFont.lblNormal().withSize(13)
        planUpcoming.text = LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_DOWNGRADE_WILL_TAKE_EFFECT_IN_NEXT_BILLING)
        planUpcoming.textColor = UIColor.textColor()
        
        infoImage.image = UIImage(named: "infoicon")?.withRenderingMode(.alwaysTemplate)
        infoImage.tintColor = UIColor.buttonColor()
        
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
}
