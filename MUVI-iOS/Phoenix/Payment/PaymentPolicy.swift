//
//  PaymentPolicy.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 19/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

extension PhoenixChoosePlanViewController {
    
    func configPolicyCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PlanSectionTermsAndConditionTableViewCell {
        let cell :  PlanSectionTermsAndConditionTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_PLANSECTION_TERMSANDCONDITION_CELL, for: indexPath) as! PlanSectionTermsAndConditionTableViewCell
        
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.titleLbl.setLabelDefaultProperty(text: "Subscriptions will automatically renew unless cancelled within 24-hours before the end of the current period. You can cancel anytime with your iTunes account settings. Any unused portion of a free trial will be forfeited if you purchase a subscription.", font: UIFont.lblBold().withSize(14), textColor: UIColor.textColor())
        cell.titleLbl.numberOfLines = 0

        cell.btnTermsAndCondition.setTitleColor(UIColor.textColor(), for: .normal)
        cell.btnTermsAndCondition.setTitle("\(LanguageTranslation.shared.getLangString(key: LanguageKey.TERMS_AND_CONDITIONS))", for: .normal)
        cell.btnTermsAndCondition.titleLabel?.font = UIFont.lblNormal().withSize(12)

        cell.btnPrivacyAndPOlicy.setTitleColor(UIColor.textColor(), for: .normal)
        cell.btnPrivacyAndPOlicy.setTitle("\(LanguageTranslation.shared.getLangString(key: LanguageKey.PRIVACY_AND_POLICY))", for: .normal)
        cell.btnPrivacyAndPOlicy.titleLabel?.font = UIFont.lblNormal()
        cell.btnTermsAndCondition.underlineTextNormal(newtext: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.TERMS_AND_CONDITIONS))")
        cell.btnPrivacyAndPOlicy.underlineTextNormal(newtext: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.PRIVACY_AND_POLICY))")

        cell.btnTermsAndCondition.addTarget(self, action: #selector(btnActionTermsAndCondition), for: .touchUpInside)
        cell.btnPrivacyAndPOlicy.addTarget(self, action: #selector(btnActionPrivacyAndPolicy), for: .touchUpInside)

        return cell
    }
    
    // Terms and condition action
    @objc func btnActionTermsAndCondition(){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let termsVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PLAN_SECTION_TERMS_POLICY_VC) as! PlanSectionTermsAndPolicyDetailsViewController
        termsVc.selectionStyle = "terms"
        self.present(termsVc, animated:  false, completion: nil)
    }
    
    // Privacy policy action
    @objc func btnActionPrivacyAndPolicy(){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let termsVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PLAN_SECTION_TERMS_POLICY_VC) as! PlanSectionTermsAndPolicyDetailsViewController
        termsVc.selectionStyle = "privacy"
        self.present(termsVc, animated:  false, completion: nil)
    }
}
