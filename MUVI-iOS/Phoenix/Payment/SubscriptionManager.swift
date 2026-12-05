//
//  SubscriptionManager.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 19/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

//MARK: - Subscription TableView
extension PhoenixChoosePlanViewController {
    
    func configSubscriptionCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PlanTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PLAN_TABLE_VIEW_CELL, for: indexPath) as! PlanTableViewCell
        
        cell.delegate = self
        var isActivePlan = false
        let isExpanded = expandedIndexPaths.contains(indexPath)
        let plans: [PlanListModel]
        
        if !allContentPlans.isEmpty && !specificContentPlans.isEmpty {
            plans = indexPath.section == 0 ? allContentPlans : specificContentPlans
        }
        else if !allContentPlans.isEmpty {
            plans = allContentPlans
        }
        else {
            plans = specificContentPlans
        }
        
        guard indexPath.row < plans.count else {
            return cell
        }
        
        let plan = plans[indexPath.row]
        
        if let activePlan = SubscriptionService.shared.activePlanInfo, plan.subscriptionPlanUuid == activePlan.planUuid {
            isActivePlan = true
        }
        
        if let activePlan = SubscriptionService.shared.activePlanInfo,
           let matchedPlan = self.subscriptionData.first(where: {
               $0.subscriptionPlanUuid == activePlan.planUuid && $0.externalPlanId == activePlan.externalUuid
           }) {
            SubscriptionService.shared.activePlanInfo = PlanInfo(
                planUuid: activePlan.planUuid,
                externalUuid: activePlan.externalUuid,
                pricingUuid: matchedPlan.subscriptionPricingUuid ?? "",
                nextBilling: activePlan.nextBilling
            )
        }
    
        cell.plan = plan
        cell.configureLayout(plan: plan, activePlan: isActivePlan, isExpanded: isExpanded)
        
        cell.onExpandCollapse = { [weak self, weak tableView] in
            guard let self = self,
                  let tableView = tableView else {
                return
            }
            
            if self.expandedIndexPaths.contains(indexPath) {
                self.expandedIndexPaths.remove(indexPath)
            } else {
                self.expandedIndexPaths.insert(indexPath)
            }
            
            let expanded = self.expandedIndexPaths.contains(indexPath)
            cell.configureLayout(plan: plan, activePlan: isActivePlan, isExpanded: expanded)
            
            /// Recalculate cell height
            UIView.animate(withDuration: 0.25) {
                tableView.beginUpdates()
                tableView.endUpdates()
            }
        }
        
        return cell
    }
}

//MARK: - PlanTableViewCellDelegate
extension PhoenixChoosePlanViewController: PlanTableViewCellDelegate {
    
    func didTapCheckout(_ cell: PlanTableViewCell) {
        guard let indexPath = subscriptionTableView.indexPath(for: cell) else {
            return
        }
        
        var index = indexPath.row
        
        /// Section 1 = Specific Content
        /// Add all content count to get the correct index in subscriptionData
        if indexPath.section == 1 {
            index += allContentPlans.count
        }
        
        guard index < subscriptionData.count else {
            return
        }
        
        let plan = self.subscriptionData[index]
        
        let planId = plan.subscriptionPlanUuid ?? ""
        let planPricingId = plan.subscriptionPricingUuid ?? ""
        
        if plan.isFreePlan == 1 {
            self.paymentViewModel.generateSSTToken(planUUID: planId, pricingUUID: planPricingId)
            return
        }
        
        self.appD.selectPaymentType = "Subscription"
        self.subscriptionData[index].isSelected = true
        self.appD.selectedPlan = plan.name ?? ""
        self.selectedPlanID = plan.externalPlanId ?? ""
        self.appD.selectedPlanID = plan.externalPlanId ?? ""
        self.appD.currencyID = plan.currency_id ?? ""
        self.appD.outsourcePlanID = plan.externalPlanId ?? ""
        self.appD.planID = planId
        self.appD.pricingId = planPricingId
        self.appD.check_index = index
        
        /// Active plan
        print("####### Active Plan #######")
        if let activePlan = SubscriptionService.shared.activePlanInfo,
           let matchedPlan = self.subscriptionData.first(where: {
               $0.subscriptionPlanUuid == activePlan.planUuid && $0.externalPlanId == activePlan.externalUuid
           }) {
            SubscriptionService.shared.activePlanInfo = PlanInfo(
                planUuid: activePlan.planUuid,
                externalUuid: activePlan.externalUuid,
                pricingUuid: matchedPlan.subscriptionPricingUuid ?? "",
                nextBilling: activePlan.nextBilling
            )
        }
        print(SubscriptionService.shared.activePlanInfo as Any)
        
        /// New plan
        print("####### New Plan #######")
        SubscriptionService.shared.newPlanInfo = PlanInfo(
            planUuid: planId,
            externalUuid: self.subscriptionData[index].externalPlanId ?? "",
            pricingUuid: planPricingId,
            nextBilling: ""
        )
        print(SubscriptionService.shared.newPlanInfo as Any)
        
        /// If same subscription group proceed for payment
        if let newPlan = SubscriptionService.shared.newPlanInfo,
           SubscriptionService.shared.isSameSubscriptionGroup(forProductId: newPlan.externalUuid) {
            self.buyPlan()
        }
        else {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THE_SELECTED_PLAN_IS_NOT_AVAILABLE_FOR_PURCHASE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
}
