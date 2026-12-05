/**
 * Copyright (c) 2017 Razeware LLC
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

import Foundation
import StoreKit

class SubscriptionService: NSObject {
   
    static let sessionIdSetNotification = Notification.Name("SubscriptionServiceSessionIdSetNotification")
    static let optionsLoadedNotification = Notification.Name("SubscriptionServiceOptionsLoadedNotification")
    static let restoreSuccessfulNotification = Notification.Name("SubscriptionServiceRestoreSuccessfulNotification")
    static let restoreFaliedfulNotification = Notification.Name("SubscriptionServiceRestoreFailedNotification")
    static let purchaseSuccessfulNotification = Notification.Name("SubscriptionServicePurchaseSuccessfulNotification")
    static let purchaseFailedNotification = Notification.Name("SubscriptionServiceRestoNotification")
    static let restorePurchaseAlreadyNotification = Notification.Name("SubscriptionServiceRestoreAlreadyNotification")
    
    static let purchase = PaymentViewController()
    static let shared = SubscriptionService()
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var externalIds = [String]()
    
    //Plan upgrade/downgrade
    var pendingChangeType: PlanChangeType?
    var activePlanInfo: PlanInfo?
    var newPlanInfo: PlanInfo?
    
    var hasReceiptData: Bool {
        return loadReceipt() != nil
    }
  
    var currentSessionId: String? {
        didSet {
            NotificationCenter.default.post(name: SubscriptionService.sessionIdSetNotification, object: currentSessionId)
        }
    }
  
    var options: [Subscription]? {
        didSet {
            NotificationCenter.default.post(name: SubscriptionService.optionsLoadedNotification, object: options)
        }
    }
  
    func loadSubscriptionOptions() {
        let productIDs = Set(self.externalIds)
        print("🟡 StoreKit external IDs:", self.externalIds)
        print("🟡 StoreKit product IDs:", productIDs)
        let request = SKProductsRequest(productIdentifiers: productIDs)
        request.delegate = self
        request.start()
    }
  
    func purchase(subscription: Subscription) {
        let payment = SKPayment(product: subscription.product)
        self.appd.addPaymentObserver()
        SKPaymentQueue.default().add(payment)
    }
    
    private func loadReceipt() -> Data? {
        guard let url = Bundle.main.appStoreReceiptURL else {
            return nil
        }
    
        do {
            let data = try Data(contentsOf: url)
            return data
        } catch {
            print("Error loading receipt data: \(error.localizedDescription)")
            return nil
        }
    }
}

//MARK: - SKProductsRequestDelegate
extension SubscriptionService: SKProductsRequestDelegate {
   
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        print("✅ StoreKit didReceive called")
        print("✅ Products:", response.products)
        print("❌ Invalid products:", response.invalidProductIdentifiers)
        
        options = response.products.map { Subscription(product: $0) }
        print("Storekit productsRequest options: ", options ?? [])
        
        for product in response.products{
            print(product.localizedTitle)
        }
    }
  
    func request(_ request: SKRequest, didFailWithError error: Error) {
        print("❌ StoreKit request failed:")
        print("❌ Error:", error.localizedDescription)
        
        if request is SKProductsRequest {
            print("Subscription options failed loading: \(error.localizedDescription)")
        }
    }
}

//MARK: - Upload receipt to backend
extension SubscriptionService {
   
    func uploadReceipt(completion: ((_ success: Bool, _ message: String) -> Void)? = nil) {
        if let receiptData = loadReceipt() {
            
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                PhoenixChoosePlanViewController.purchase.sendReceiptData(receipt: receiptData){ [weak self] (result) in
    
                    guard self != nil else { return }
                    
                    switch result {
                    case .succ(let result):
                        print("🚫 Receipt Upload Success: \(result)")
                        self?.appd.is_purchase = true
                        completion?(true, "")
                        
                    case .fail(let error):
                        print("🚫 Receipt Upload Failed: \(error)")
                        completion?(false, error.1)
                        
                    case .restore(_):
                        print("🚫 Receipt Restore")
                        completion?(false, "")
                        break
                    }
                }
            }
            
            else if MuviTemplate.shared.activeTemplate == .Raiden {
                PhoenixChoosePlanViewController.purchase.sendReceiptData(receipt: receiptData){ [weak self] (result) in
                    
                    guard self != nil else { return }
                    
                    switch result {
                    case .succ(let result):
                        print("🚫 Receipt Upload Success: \(result)")
                        self?.appd.is_purchase = true
                        completion?(true, "")
                        
                    case .fail(let error):
                        print("🚫 Receipt Upload Failed: \(error)")
                        completion?(false, "")
                        
                    case .restore(_):
                        print("🚫 Receipt Restore")
                        completion?(false, "")
                        break
                    }
                }
            }
            
            else {
                PaymentViewController.purchase.sendReceiptData(receipt: receiptData){ [weak self] (result) in
                    
                    guard self != nil else { return }
                    
                    switch result {
                    case .succ(let result):
                        print("🚫 Receipt Upload Success: \(result)")
                        self?.appd.is_purchase = true
                        completion?(true, "")
                        
                    case .fail(let error):
                        print("🚫 Receipt Upload Failed: \(error)")
                        completion?(false, "")
                        
                    case .restore(_):
                        print("🚫 Receipt Restore")
                        completion?(false, "")
                        break
                    }
                }
            }
        }
    }
}

//MARK: - Restore receipt
extension SubscriptionService {
    
    func restorePurchases() {
        self.appd.addPaymentObserver()
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
  
    func restoreReceipt(completion: ((_ success: Bool) -> Void)? = nil) {
        if let receiptData = loadReceipt() {
          
            if(self.appd.restoreClick == "MyPlan"){
                PhoenixMyPlanViewController.myPlanView.sendRestoredReiptData(receipt: receiptData) { [weak self] (result) in
                    
                    guard self != nil else { return }
                   
                    switch result {
                    case .succ(let result):
                        print("🚫 Restore Receipt Upload Success: \(result)")
                        completion?(true)
                    case .fail(let error):
                        print("🚫 Restore Receipt Upload Failed: \(error)")
                        completion?(false)
                    case .restore(_):
                        print("🚫 Restore Receipt Restore")
                        completion?(false)
                        break
                    }
                }
            }
            
            else if(self.appd.restoreClick == "Payment"){
                PaymentViewController.purchase.sendRestoredReiptData(receipt: receiptData) { [weak self] (result) in
                   
                    guard self != nil else { return }
                    
                    switch result {
                    case .succ(let result):
                        print("🚫 Restore Receipt Upload Success: \(result)")
                        completion?(true)
                    case .fail(let error):
                        print("🚫 Restore Receipt Upload Failed: \(error)")
                        completion?(false)
                    case .restore(_):
                        print("🚫 Restore Receipt Restore")
                        completion?(false)
                        break
                    }
                }
            }
        }
    }
}
