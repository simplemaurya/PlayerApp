//
//  PaymentManager.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 19/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

extension PhoenixChoosePlanViewController {
    
    func setupPlan() {
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            paymentViewModel.getSubscriptionDetails(page: self.page)
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
        }
        SubscriptionService.shared.loadSubscriptionOptions()
        self.appD.options = SubscriptionService.shared.options ?? [Subscription]()
        
        /// Update UI based on monetization type
        let hasSubscriptionPlans = !self.appD.subscriptionPlans.isEmpty
        let hasPPVPlans = !self.appD.subscribedPPVPlans.isEmpty || !self.appD.unsubscribedPPVPlans.isEmpty
        let isUnsubscribed = UserDefaults.standard.string(forKey: "subscribed") == "false"
        
        if hasSubscriptionPlans {
            self.btnSubscription.backgroundColor = UIColor.buttonColor()
            
            if hasPPVPlans {
                self.btnSubscription.isHidden = false
                self.btnPayPerView.isHidden = false
                self.topButtonStackView.isHidden = false
                self.topConstraint.constant = 38
                
                self.btnPayPerView.backgroundColor = UIColor.placeHolderColor()
            }
            else {
                self.subTableViewTopConstraint.constant = -5
            }
            
            /// Fetch subscription payment details
            self.paymentViewModel.isMultipartContent = self.isMultipartContent ?? false
            self.paymentViewModel.setupPayments(paymentType: "Subscription")
        }
        else if hasPPVPlans {
            self.btnPayPerView.isHidden = true
            self.btnSubscription.isHidden = true
            //self.rightConstraint.constant = 2 * self.rightConstraint.constant
            self.btnPayPerView.backgroundColor = UIColor.buttonColor()
            self.payPerViewTableView.isHidden = false
            self.subscriptionTableView.isHidden = true
            self.checkOutView.isHidden = false
            self.payPerViewTableView.isUserInteractionEnabled = true
            
            /// Fetch subscription payment details
            self.paymentViewModel.isMultipartContent = self.isMultipartContent ?? false
            self.paymentViewModel.setupPayments(paymentType: "PPV")
        }
    }
    
    @objc func handleOptionsLoaded(notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            self?.appD.options = SubscriptionService.shared.options!
        }
    }
    
    @objc func handleRestoreFalied(notification: Notification) {
        ProgressIndicator.shared.hide()
        self.subscriptionTableView.isUserInteractionEnabled = true
        AlertUtility.init().showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.THERE_IS_NO_PURCHASED_PLAN_TO_BE_RESTORED))
    }
    
    @objc func handleRestoreSuccessfull(notification: Notification) {
        ProgressIndicator.shared.hide()
        self.subscriptionTableView.isUserInteractionEnabled = true
        UserDefaults.standard.set("true", forKey: "subscribed")
        
        DispatchQueue.main.async { [weak self] in
            if self?.page == "fromSplash" ||  self?.page == "mainpage"{
                self?.page = ""
                
                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                self?.appD.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                self?.appD.window?.rootViewController = slideMenuController
                self?.appD.window?.makeKeyAndVisible()
            }
            else{
                AlertUtility.init().showAlertDefaultWithDismiss(vc: self!, message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_PURCHASED_PLAN_HAS_BEEN_RESTORED), isPushed: true)
            }
        }
    }
    
    @objc func handlePurchaseFailed(notification: Notification) {
        ProgressIndicator.shared.hide()
        self.subscriptionTableView.isUserInteractionEnabled = true
        self.payPerViewTableView.isUserInteractionEnabled = true
        
        if let userInfo = notification.userInfo,
           let transactionError = userInfo["transactionError"] as? String,
           transactionError == "Payment_cancelled" {
            return
        }
        
        if let userInfo = notification.userInfo,
           let paymentFailedMessage = userInfo["paymentFailedMessage"] as? String,
           !paymentFailedMessage.isEmpty {
            
            let title = "Payment Failed:"
            let message = paymentFailedMessage
            let paymentMsg = "\(title) \(message)"
            
            self.view.makeToast(message: paymentMsg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        self.view.makeToast(message: "Payment Failed!", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
    
    @objc func handlePurchaseSuccessfull(notification: Notification) {
        /* Multiple choose-plan controllers can remain registered for this global
         notification (for example, a registration flow still in the stack).
         Only the currently visible controller should consume the purchase state.*/
        guard self.appD.topViewController() === self else { return }
        
        ProgressIndicator.shared.hide()
        self.subscriptionTableView.isUserInteractionEnabled = true
        
        if self.appD.selectPaymentType == "Subscription"{
            UserDefaults.standard.set("true", forKey: "subscribed")
        }
        
        self.subscriptionData.filter {$0.isSelected == true}.first?.isSelected = false
        
        /// Check what kind of plan change this was and show the right message
        let changeType = notification.userInfo?["changeType"] as? String
        print("$$$ changeType", changeType)
        switch changeType {
        case "upgrade", "newSubscription":
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOU_RE_NOW_ON_THE_NEW_PLAN), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            
        case "downgrade", "crossgrade":
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_PLAN_WILL_CHANGE_AT_YOUR_NEXT_RENEWAL_DATE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            
        default:
            break
        }
        
        DispatchQueue.main.async { [weak self] in
            if (self?.appD.is_purchase) ?? false{
                self?.appD.loginPlay = true
                self?.appD.loginPlaySingle = true
                self?.appD.loginPlayDetails = true
                self?.appD.is_purchase = false
                
                if self?.page == "afterClickDownload"{
                    self?.appD.fromPaymentPage = true
                    //self?.showAlertForSuccessDownload()
                }
                else if self?.appD.fromMyPlan == true || self?.page == "choosePlan" || self?.page == "myplan" {
                    self?.appD.fromMyPlan = false
                    self?.appD.showPlanList = self?.page != "registration"
                    if self?.page == "registration" {
                        self?.navigateToHome()
                    } else {
                        self?.appD.topViewController()?.navigationController?.popViewController(animated: true)
                    }
                }
                else {
                    self?.appD.bulkDownload = self?.bulkdownload ?? false
                    if self?.page == "registration" {
                        self?.navigateToHome()
                    } else {
                        self?.appD.topViewController()?.navigationController?.popViewController(animated: true)
                    }
                }
            }
        }
    }
    
    func buyPlan() {
        ProgressIndicator.shared.show()
        self.subscriptionTableView.isUserInteractionEnabled = false
        print("Storekit selectedPlanID:", self.appD.selectedPlanID)
        if(self.appD.selectedPlanID != ""){
            var isExternalIdFound = false
            
            print("Storekit self.appD.options:", self.appD.options.count)
            
            for index in 0..<self.appD.options.count{
                print("Storekit product id: \(self.appD.outsourcePlanID) == \(self.appD.options[index].product.productIdentifier)")
                
                if self.appD.outsourcePlanID == self.appD.options[index].product.productIdentifier {
                    isExternalIdFound = true
                    let option = self.appD.options[index]
                    
                    // NEW: determine change type before purchasing
                    SubscriptionService.shared.pendingChangeType = SubscriptionService.shared.changeType(forProductId: option.product.productIdentifier)
                    print("Storekit change type: \(String(describing: SubscriptionService.shared.pendingChangeType))")
                    
                    SubscriptionService.shared.purchase(subscription: option)
                }
            }
            
            if isExternalIdFound == false {
                print("Storekit isExternalIdFound:", isExternalIdFound)
                let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.SORRY_WE_ARE_UNABLE_TO_PROCESS_YOUR_PAYMENT), preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: { action in
                    
                    switch action.style{
                    case .default, .cancel, .destructive:
                        ProgressIndicator.shared.hide()
                        self.subscriptionTableView.isUserInteractionEnabled = true
                        break
                    @unknown default:
                        fatalError()
                    }}))
                self.present(alert, animated: true, completion: nil)
            }
        }
        
        else{
            print("Storekit else:")
            
            if self.appD.selectedPlan != ""{
                print("Storekit selectedPlan2:")
                let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.SORRY_WE_ARE_UNABLE_TO_PROCESS_YOUR_PAYMENT), preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: { action in
                    
                    switch action.style{
                    case .default, .cancel, .destructive:
                        ProgressIndicator.shared.hide()
                        self.subscriptionTableView.isUserInteractionEnabled = true
                        break
                    @unknown default:
                        fatalError()
                    }}))
                self.present(alert, animated: true, completion: nil)
            }
        }
    }
}

//MARK: - API Call
extension PhoenixChoosePlanViewController {
    
    public func sendReceiptData(receipt data: Data, completion: @escaping UploadReceiptCompletionNew){
        let defaults = UserDefaults.standard
        UserDefaults.standard.set(data.base64EncodedString(), forKey: "SourceID")
        
        paymentViewModel.setSubscription(receipt: data) { resultnew in
            completion(resultnew)
        }
    }
}
