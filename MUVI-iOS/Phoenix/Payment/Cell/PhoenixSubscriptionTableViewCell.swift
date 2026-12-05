//
//  PhoenixSubscriptionTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 13/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixSubscriptionTableViewCell: UITableViewCell {

    @IBOutlet weak var subscriptionView: UIView!
    
    @IBOutlet weak var planPriceLabel: UILabel!
    @IBOutlet weak var planDurationLabel: UILabel!
    @IBOutlet weak var planNameLable: UILabel!
    @IBOutlet weak var freeTrialLabel: UILabel!
    @IBOutlet weak var activeLabel: UILabel!
    
    @IBOutlet weak var iconCheck: UIImageView!
    @IBOutlet weak var iconRightArrow: UIImageView!
    
    @IBOutlet weak var btnMore: UIButton!
    @IBOutlet weak var checkBtn: UIButton!
    
    @IBOutlet weak var rightConstraint: NSLayoutConstraint!
    @IBOutlet weak var leftConstraint: NSLayoutConstraint!
    @IBOutlet weak var freeTrailLabelHeight: NSLayoutConstraint!
    @IBOutlet weak var checkbtnWidth: NSLayoutConstraint!
    @IBOutlet weak var checkiconWidth: NSLayoutConstraint!
    
    var isActivePlan: Bool = false {
        didSet {
            self.activeLabel.isHidden = !isActivePlan
            self.iconCheck.isHidden = isActivePlan
            self.checkBtn.isHidden = isActivePlan
            
            let checkWidth: CGFloat = isActivePlan ? 0 : 30
            checkbtnWidth.constant = checkWidth
            checkiconWidth.constant = checkWidth
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.setSubscriptionView()
        self.setPlanNameLabel()
        self.setMoreBtn()
        self.setCheckBtn()
        self.setActiveLabel()
    }
    
    func setSubscriptionView() {
        self.subscriptionView.layer.cornerRadius = 8
        self.subscriptionView.layer.masksToBounds = true
        self.subscriptionView.backgroundColor = UIColor.placeHolderColor()
    }
    
    func setPlanNameLabel() {
        self.planNameLable.numberOfLines = 1
    }
    
    func setMoreBtn() {
        self.btnMore.setTitleColor(UIColor.buttonColor(), for: .normal)
        self.btnMore.setTitle("   \(LanguageTranslation.shared.getLangString(key: LanguageKey.MORE))...", for: .normal)
        self.btnMore.titleLabel?.font = UIFont.lblNormal().withSize(14)
    }
    
    func setCheckBtn() {
        iconCheck.image = UIImage(named: "Icon_subscriptionRightArrow")
    }
    
    func setActiveLabel() {
        self.activeLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ACTIVE)
        self.activeLabel.textColor = UIColor.white
        self.activeLabel.font = UIFont.normalText().withSize(11)
        self.activeLabel.textAlignment = .center
        
        self.activeLabel.backgroundColor = UIColor.green.withAlphaComponent(0.15)
        self.activeLabel.layer.borderWidth = 1
        self.activeLabel.layer.borderColor = UIColor.green.cgColor
        self.activeLabel.layer.masksToBounds = true
        
        self.activeLabel.setContentHuggingPriority(.required, for: .horizontal)
        self.activeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.activeLabel.layer.cornerRadius = self.activeLabel.bounds.height / 2
    }
}
