//
//  AppDelegate+Payment.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/07/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Foundation
import StoreKit
import CoreData
import Muvi6APISDK

//MARK: - Payment
extension AppDelegate: SKPaymentTransactionObserver {
    
    // Method to add the observer
    func addPaymentObserver() {
        SKPaymentQueue.default().add(self)
    }
    
    // Method to remove the observer
    func removePaymentObserver() {
        SKPaymentQueue.default().remove(self)
    }
    
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            
            switch transaction.transactionState {
            case .purchasing:
                handlePurchasingState(for: transaction, in: queue)
                
            case .purchased:
                handlePurchasedState(for: transaction, in: queue)
                
            case .restored:
                if let latestTransaction = transactions.latest() {
                    handleRestoredState(for: latestTransaction, in: queue)
                    return
                }
                
            case .failed:
                handleFailedState(for: transaction, in: queue)
                
            case .deferred:
                handleDeferredState(for: transaction, in: queue)
                
            @unknown default:
                break
            }
        }
    }
    
    // Called when all restorable transactions have been processed by the payment queue.
    func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
        if !hasRestorablePurchases {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: SubscriptionService.restoreFaliedfulNotification, object: nil)
            }
        }
        
        /// Remove the observer after restoring is completed
        self.removePaymentObserver()
    }
    
    func handleRestoredState(for transaction: SKPaymentTransaction, in queue: SKPaymentQueue) {
        self.hasRestorablePurchases = true
        restoreProduct = transaction.payment.productIdentifier
        print("Restore product id: \(restoreProduct)")
        queue.finishTransaction(transaction)
        
        SubscriptionService.shared.restoreReceipt { (success) in
            if(success){
                print("Restore Receipt Success")
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: SubscriptionService.restoreSuccessfulNotification, object: nil)
                }
            } else {
                print("Restore Receipt Failed")
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: SubscriptionService.restoreFaliedfulNotification, object: nil)
                }
            }
            
        }
        
        /// Finishes the restored transaction.
        SKPaymentQueue.default().finishTransaction(transaction)
    }
    
    // Logs all transactions that have been removed from the payment queue.
    func paymentQueue(_ queue: SKPaymentQueue, removedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            print("\(transaction.payment.productIdentifier) \("was removed from the payment queue.")")
        }
        
        /// Remove the observer after handling the transactions
        self.removePaymentObserver()
    }
    
    // Called when StoreKit confirms a purchase (new sub, upgrade, or a downgrade/crossgrade being scheduled)
    func handlePurchasedState(for transaction: SKPaymentTransaction, in queue: SKPaymentQueue) {
        print("User purchased product id: \(transaction.payment.productIdentifier)")
        queue.finishTransaction(transaction)
        
        // What kind of change this was (upgrade/downgrade/etc), set earlier in purchase(subscription:)
        let changeType = SubscriptionService.shared.pendingChangeType ?? .newSubscription
        let productId = transaction.payment.productIdentifier
        
        // Validate purchase with backend using the App Store receipt
        SubscriptionService.shared.uploadReceipt { success, message  in
            if success {
                print("Upload Receipt Success")
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: SubscriptionService.purchaseSuccessfulNotification,
                                                    object: nil,
                                                    userInfo: [
                                                        "changeType": changeType.rawValue,
                                                        "productId": productId
                                                    ])
                }
            } else {
                print("Upload Receipt Failed")
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: SubscriptionService.purchaseFailedNotification,
                                                    object: nil,
                                                    userInfo: [
                                                        "paymentFailedMessage": message
                                                    ])
                }
            }
        }
        
        // Reset so it doesn't carry over to the next purchase
        SubscriptionService.shared.pendingChangeType = nil
        
        /// Finishes the restored transaction.
        SKPaymentQueue.default().finishTransaction(transaction)
    }

    func handlePurchasingState(for transaction: SKPaymentTransaction, in queue: SKPaymentQueue) {
        print("User is attempting to purchase product id: \(transaction.payment.productIdentifier)")
    }
    
    func handleFailedState(for transaction: SKPaymentTransaction, in queue: SKPaymentQueue) {
        var transactionError: String = ""
        
        if let error = transaction.error as? SKError {
           
            switch error.code {
            case .paymentCancelled:
                transactionError = "Payment_cancelled"
                print("❌ Payment was cancelled by the user.")
                
            default:
                print("❌ Payment failed: \(error.localizedDescription)")
            }
        }
        else {
            print("❌ Unknown error occurred.")
        }
        
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: SubscriptionService.purchaseFailedNotification, object: nil, userInfo: ["transactionError": transactionError])
        }
        
        /// Finishes the restored transaction.
        SKPaymentQueue.default().finishTransaction(transaction)
    }
    
    func handleDeferredState(for transaction: SKPaymentTransaction, in queue: SKPaymentQueue) {
        print("Purchase deferred for product id: \(transaction.payment.productIdentifier)")
    }
    
    // Called when an error occur while restoring purchases. Notify the user about the error.
    func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Error) {
        print("$$$ transaction failed with error \(error.localizedDescription)")
        
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: SubscriptionService.purchaseFailedNotification, object: nil)
        }
        
        if let error = error as? SKError, error.code != .paymentCancelled {
            DispatchQueue.main.async {
                print(error.localizedDescription)
            }
        }
        
        /// Remove the observer after restoring fails
        self.removePaymentObserver()
    }
}
