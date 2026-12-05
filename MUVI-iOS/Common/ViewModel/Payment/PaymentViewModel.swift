//
//  PaymentViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 14/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import Alamofire
import UIKit

class PaymentViewModel {
    
    //Variables
    var appD = UIApplication.shared.delegate as! AppDelegate
    var outsourcePlanID = ""
    var selectedIndex: Int = 0
    var isMultipartContent = Bool()
    var singlePartUUID: String?
    var page = ""
    var ppvCategoryTitle = ""
    
    //My Plan
    var myPlanViewModels = [MyPlanViewModel]()
    
    //Purchase History
    // language choose
    var langChoose:String!
    var purchaseViewModels = [PurchaseHisViewModel]()
   
    
    
    //Call Backs
    var reloadMyPlanCollectionView : ((Bool, [MyPlanViewModel])-> ())?
    var reloadMyPlanAPI : ((Bool)-> ())?
    var showalert : ((Bool)-> ())?
    var showalertWithMessage : ((String)-> ())?
    var showActivityIndicator : ((Bool)->())?
    var showNoInternetAlert : ((Bool)-> ())?
    var setSubscriptionData: (([PlanListModel])-> ())?
    var reloadTableView: ((Bool)-> ())?
    var setPpvData: (([String:[PPVPlanListModel]])-> ())?
    var showNoPlanView : ((Bool)-> ())?
    var sendToPaymentViewController: ((String)-> ())?
    var restorePurchaseActionStart: ((Bool)-> ())?
    var goToHome: ((Bool)-> ())?

    private func runOnMain(_ work: @escaping () -> Void) {
        if Thread.isMainThread {
            work()
        } else {
            DispatchQueue.main.async {
                work()
            }
        }
    }
    
    func setupPayments(paymentType: String) {
        //MARK: Subscription plan exist and subscription not enabled
        //MARK: PPV plan exist and subscription enabled
        //MARK: PPV plan exist and subscription not present
                
        print("$$$$$ isMultipartContent", isMultipartContent)
        
        if self.appD.subscriptionPlans.count > 0 && paymentType == "Subscription"{
            self.appD.selectedPlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
            self.appD.outsourcePlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
            self.appD.planID = self.appD.subscriptionPlans[0].subscriptionPlanUuid ?? ""
            self.appD.pricingId = self.appD.subscriptionPlans[0].subscriptionPricingUuid ?? ""
            self.appD.subscriptionPlans[0].isSelected = true
            self.appD.selectedPlan = self.appD.subscriptionPlans[0].name ?? ""
            self.appD.currencyID = self.appD.subscriptionPlans[0].currency_id ?? ""
            self.appD.selectPaymentType = "Subscription"
            
            for i in 0...self.appD.subscriptionPlans.count-1 {
                if i > 0 {
                    self.appD.subscriptionPlans[i].isSelected = false
                }
            }
            
            self.setSubscriptionData?(self.appD.subscriptionPlans)
        }
        
        else if self.appD.subscribedPPVPlans.count > 0 && UserDefaults.standard.string(forKey: "subscribed") == "true"{
            let subInd = self.appD.subscribedPPVPlans.index(self.appD.subscribedPPVPlans.startIndex, offsetBy: 0)
            self.appD.selectedPlanID = self.appD.subscribedPPVPlans.values[subInd][0].externalProductId
            self.appD.outsourcePlanID = self.appD.subscribedPPVPlans.values[subInd][0].outSourcePlanId
            self.appD.planID = self.appD.subscribedPPVPlans.values[subInd][0].id
            self.appD.pricingId = self.appD.subscribedPPVPlans.values[subInd][0].pricing_id
            self.appD.selectedPlan = self.appD.subscribedPPVPlans.values[subInd][0].title
            self.appD.currencyID = self.appD.subscribedPPVPlans.values[subInd][0].currency_symbol
            self.appD.contentPrice = self.appD.subscribedPPVPlans.values[subInd][0].price_for_content
            self.appD.subscribedPPVPlans.values[subInd][0].isSelected = true
            self.appD.selectPaymentType = "PPV"
            
            self.setPpvData?(self.appD.subscribedPPVPlans)
        }
        
        else if self.appD.unsubscribedPPVPlans.count > 0 && paymentType == "PPV"{
            let unsubInd = self.appD.unsubscribedPPVPlans.index(self.appD.unsubscribedPPVPlans.startIndex, offsetBy: 0)
            self.appD.selectedPlanID = self.appD.unsubscribedPPVPlans.values[unsubInd][0].externalProductId
            self.appD.outsourcePlanID = self.appD.unsubscribedPPVPlans.values[unsubInd][0].outSourcePlanId
            self.appD.planID = self.appD.unsubscribedPPVPlans.values[unsubInd][0].id
            self.appD.pricingId = self.appD.unsubscribedPPVPlans.values[unsubInd][0].pricing_id
            self.appD.selectedPlan = self.appD.unsubscribedPPVPlans.values[unsubInd][0].title
            self.appD.currencyID = self.appD.unsubscribedPPVPlans.values[unsubInd][0].currency_symbol
            self.appD.contentPrice = self.appD.unsubscribedPPVPlans.values[unsubInd][0].price_for_content
            self.appD.unsubscribedPPVPlans.values[unsubInd][0].isSelected = true
            self.appD.selectPaymentType = "PPV"
            
            self.setPpvData?(self.appD.unsubscribedPPVPlans)
        }
        
        if page == "guestUser" || page == "afterClickDownload"{
            self.selectedIndex = 1
        }
    }
    
    //MY Plan View Model APIS
    //getMyPlanList : for getting list of all plans
    func getMyPlanList(){
        self.runOnMain {
            self.showActivityIndicator?(true)
        }
        if Reachability.isConnectedToNetwork() == true {
            ApiGateway.shared.getPlanLists() { [weak self] output, error in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    if ApiGateway.shared.isInvalidSessionError(error) {
                        self.showActivityIndicator?(false)
                        return
                    }
                    if let output = output {
                        self.runOnMain {
                            self.showActivityIndicator?(false)
                            let planListArray = output.myPlans?.myPlansList?
                                .map { MyPlanViewModel(myPlan: $0) }
                            self.myPlanViewModels.removeAll()
                            self.myPlanViewModels.append(contentsOf: planListArray ?? [MyPlanViewModel]())
                            
                            self.showNoPlanView?(self.myPlanViewModels.isEmpty)
                            self.reloadMyPlanCollectionView?(true, self.myPlanViewModels)
                        }
                    } else if error != nil {
                        self.runOnMain {
                            self.showActivityIndicator?(false)
                            self.myPlanViewModels.removeAll()
                            self.reloadMyPlanCollectionView?(true, [])
                            self.showNoPlanView?(true)
                        }
                    }
                }
            }
        } else {
            self.runOnMain {
                self.showActivityIndicator?(false)
                self.showNoInternetAlert?(true)
            }
        }
    }
    
    
    //Get Purchase History
    //Get all Purchase History of the User
    func getPurchaseHistory(){
        if Reachability.isConnectedToNetwork() == true {
            self.runOnMain {
                ProgressIndicator.shared.show()
            }
            if let c = UserDefaults.standard.string(forKey: "LangChoose")
            {
                self.langChoose = c
            }
            ApiGateway.shared.paymentHistory { (output, error) in
                self.runOnMain {
                    ProgressIndicator.shared.hide()
                    if let output = output {
                        print("Purchase History: \(output)")
                        if output.paymentHistory?.paymentHistoryList?.count == 0 {
                            self.showalert?(true)
                        } else {
                            self.purchaseViewModels = output.paymentHistory?.paymentHistoryList?.map({ return PurchaseHisViewModel(purchaseModel: $0)

                            }) ?? [PurchaseHisViewModel]()
                            self.reloadTableView?(true)
                        }
                    } else if !ApiGateway.shared.isInvalidSessionError(error) {
                        self.showalert?(true)
                    }
                }
            }
        } else {
            self.runOnMain {
                self.showActivityIndicator?(false)
            }
        }
    }
    
    func generateSSTToken(planUUID: String, pricingUUID: String) {
        if Reachability.isConnectedToNetwork() == true {
            self.runOnMain {
                ProgressIndicator.shared.show()
            }
            ApiGateway.shared.generateSST(planUUID: planUUID, pricingUUID: pricingUUID) { [weak self] (output, error) in
                self?.runOnMain {
                    ProgressIndicator.shared.hide()
                    if let output = output, let sstToken = output.data?.sstToken {
                        self?.confirmCheckOut(sstToken: sstToken)
                    } else if !ApiGateway.shared.isInvalidSessionError(error) {
                        self?.showalert?(true)
                    }
                }
            }
        } else {
            self.runOnMain {
                self.showActivityIndicator?(false)
            }
        }
    }
    
    func cancelSubscription(subscriptionUUID: String = "") {
        if Reachability.isConnectedToNetwork() == true {
            self.runOnMain {
                ProgressIndicator.shared.show()
            }
            ApiGateway.shared.cancelSubscription(subscriptionUUID: subscriptionUUID) { [weak self] (output, error) in
                self?.runOnMain {
                    ProgressIndicator.shared.hide()
                    if output != nil {
                        self?.showalertWithMessage?(output?.message ?? "")
                        UserDefaults.standard.set("false", forKey: "subscribed")
                        self?.reloadMyPlanAPI?(true)
                    } else if !ApiGateway.shared.isInvalidSessionError(error) {
                        if case let .invalidResponseError(_, message)? = error {
                            self?.showalertWithMessage?(message)
                        } else {
                            self?.showalertWithMessage?(output?.message ?? "")
                        }
                    }
                }
            }
        } else{
            self.runOnMain {
                self.showActivityIndicator?(false)
            }
        }
    }
    
    func confirmCheckOut(sstToken: String) {
        if Reachability.isConnectedToNetwork() == true {
            self.runOnMain {
                ProgressIndicator.shared.show()
            }
            ApiGateway.shared.confirmCheckout(sstToken: sstToken) { [weak self] (output, error) in
                self?.runOnMain {
                    ProgressIndicator.shared.hide()
                    if output != nil {
                        /// Set user ad policy
                        self?.getAdPolicy {
                            UserDefaults.standard.set("true", forKey: "subscribed")
                            self?.goToHome?(true)
                        }
                    } else if !ApiGateway.shared.isInvalidSessionError(error) {
                        self?.showalert?(true)
                    }
                }
            }
        } else {
            self.runOnMain {
                self.showActivityIndicator?(false)
            }
        }
    }
    
    //MARK: - Set Subscription for Payments
    func setSubscription(receipt data: Data, completion: @escaping UploadReceiptCompletionNew){
        UserDefaults.standard.set(data.base64EncodedString(), forKey: "SourceID")
        
        if self.appD.selectPaymentType == "Subscription"{
            let activePlan = SubscriptionService.shared.activePlanInfo
            let newPlan = SubscriptionService.shared.newPlanInfo
            
            let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token",
                                                           planId: newPlan?.planUuid ?? "",
                                                           deviceType: "3",
                                                           outSourceUserId: data.base64EncodedString(),
                                                           outSourcePlanId: newPlan?.externalUuid ?? "",
                                                           pricingId: newPlan?.pricingUuid ?? "",
                                                           monetizationType: "1",
                                                           contentUuid: "",
                                                           externalPlanUuid: newPlan?.externalUuid ?? "",
                                                           activePlanUuid: activePlan?.planUuid ?? "",
                                                           activePlanPricingUuid: activePlan?.pricingUuid ?? "")
            print("Subscription setSubscription", setSubscriptionActivationInput)
            
            ApiGateway.shared.setSubscriptionActivation(input: setSubscriptionActivationInput) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if output.code == 200{
                            UserDefaults.standard.set("true", forKey: "subscribed")
                           
                            /// Set user ad policy
                            self.getAdPolicy {
                                completion(.succ(("Success", "")))
                            }
                            
                        }
                    } else if let error = error {
                        guard !ApiGateway.shared.isInvalidSessionError(error) else { return }
                        
                        //For Restore - If You have already a subscription Plan.
                         if error.errorCode == 644 {
                             completion(.restore(("Restore", "")))
                             return
                         }
                        
                        completion(.fail(("Fail", "\(error.errorDescription)")))
                    }
                }
            }
        }
        
        //For PPV
        else if self.appD.selectPaymentType == "PPV"{
            let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token", planId: self.appD.planID, deviceType: "3", outSourceUserId: data.base64EncodedString(), outSourcePlanId: self.appD.outsourcePlanID, pricingId: self.appD.pricingId, monetizationType: "2", contentUuid: self.appD.selectedContentUUID, externalPlanUuid: self.appD.selectedPlanID, activePlanUuid: "", activePlanPricingUuid: "")
            print("ppv setSubscription", setSubscriptionActivationInput)
           
            let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
            
            ApiGateway.shared.setSubscriptionActivation(input: setSubscriptionActivationInput) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if output.code == 200{
                            
                            /// Set user ad policy
                            self.getAdPolicy {
                                completion(.succ(("Success", "")))
                            }
                            
                        }
                
                    } else if let error = error {
                        guard !ApiGateway.shared.isInvalidSessionError(error) else { return }
                        completion(.fail(("Fail", "\(error.errorDescription)")))
                    }
                }
            }
        }
    }
    
    /// Fetches the available subscription plans for the user's country.
    ///
    /// - Parameter isComingFromRestore: Indicates whether the request is triggered
    ///   from the restore-purchase flow. When `true`, navigation to the payment
    ///   screen is skipped.
    func getSubscriptionDetails(isComingFromRestore: Bool = false, page: String = "") {
                
        guard page == "myPlan" || page == "choosePlan" else {
            ProgressIndicator.shared.hide()
            return
        }
        
        // Show loader while fetching subscription plans.
        ProgressIndicator.shared.show()
        
        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
            ProgressIndicator.shared.hide()
            
                if let output = output {

                    // Clear previously stored subscription plans and external IDs.
                    self.appD.subscriptionPlans.removeAll()
                    SubscriptionService.shared.externalIds.removeAll()
                    
                    // Convert the API response into the application's plan model.
                    let currentPlan = output.subscriptionPlans?
                        .subscriptionPlansList?
                        .map {
                            PlanListModel(planList: $0)
                        }
                    
                    // Store the latest subscription plans.
                    self.appD.subscriptionPlans.append(
                        contentsOf: currentPlan ?? []
                    )
                    
                    // Extract external plan IDs used for subscription processing.
                    let externalIds = output.subscriptionPlans?
                        .subscriptionPlansList?
                        .compactMap {
                            $0.externalPlanId
                        }
                    
                    // Store the available external plan IDs.
                    if externalIds != nil {
                        SubscriptionService.shared.externalIds = externalIds ?? []
                    } else {
                        SubscriptionService.shared.externalIds = []
                    }
                                        
                    // Navigate to the payment flow only for a new subscription,
                    // not when restoring an existing purchase.
                    if isComingFromRestore == false {
                        self.appD.fromMyPlan = (page == "myPlan") ? true : false
                        self.sendToPaymentViewController?(page)
                    } else {
                        self.showalertWithMessage?("There is no plan to be restored")
                    }
                    
                } else if let _ = error { }
            }
        }
    }
}

extension PaymentViewModel {
    
    func getAdPolicy(completion: @escaping () -> Void = {}) {
        ApiGateway.shared.getPolicyRules { output, error in
            
            if let policyRules = output?.data?.userPolicyRules?.policyRuleList {
                for rule in policyRules {
                    
                    if let adPolicy = rule.policyRuleEntityDTO?.first(where: { $0.labelCode == "ads" }) {
                        UserDefaults.standard.set(adPolicy.labelValue, forKey: UDKey.AD_POLICY)
                    }
                }
            }
            
            completion()
        }
    }
}
