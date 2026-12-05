//
//  PurchaseHisViewModel.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 18/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

struct PurchaseHisViewModel {
    var invoiveAttributedText = NSMutableAttributedString()
    var amountStatic = ""
    var amountAttributedText = NSMutableAttributedString()
    var invoiveText = NSMutableAttributedString()
    var planNameStatis = ""
    var planName = ""
    var durationStatic = ""
    var transcationPeriod = ""
    var purchaseDate = ""
    var expireLable = ""
    var transcationStatus = ""
    var id = ""
    var orderId = ""
    var price = "0.0"
    var currencySymbol = ""
    var color = UIColor()
    //===========
    
    
    
    init(purchaseModel: PaymentHistoryInfo){
        self.id = purchaseModel.transactionUuid ?? ""
        self.orderId = purchaseModel.orderUuid ?? ""
        self.price = "\(purchaseModel.billingAmount, default: "0.0")"
        self.currencySymbol = purchaseModel.currencySymbol ?? ""
        let not_available = UserDefaults.standard.string(forKey: "not_available") ?? "N/A"
        
        ///invoice
        let invoiveStaticAttribute = [ NSAttributedString.Key.font: UIFont.lblHeader(), NSAttributedString.Key.foregroundColor: UIColor.textColor()]
        let invoiveAttribute = [ NSAttributedString.Key.font: UIFont.lblHeader(), NSAttributedString.Key.foregroundColor: UIColor.hintcolor()]
        if UserDefaults.standard.string(forKey: "invoice") != nil {
            invoiveAttributedText = NSMutableAttributedString(string: UserDefaults.standard.string(forKey: "invoice")! + ":", attributes: invoiveStaticAttribute)
            
        }
        else{
            invoiveAttributedText = NSMutableAttributedString(string: "Invoice:", attributes: invoiveStaticAttribute)
            
        }
        if purchaseModel.orderUuid == ""{
            invoiveText = NSMutableAttributedString(string: " " + not_available, attributes: invoiveAttribute)
        }else{
            invoiveText = NSMutableAttributedString(string: " " + purchaseModel.orderUuid!, attributes: invoiveAttribute)
        }
        invoiveAttributedText.append(invoiveText)

        ////amount
               
               if UserDefaults.standard.string(forKey: "amount") != nil {
                   self.amountStatic = UserDefaults.standard.string(forKey: "amount")! + ":"
               }
               else{
                   self.amountStatic = "Amount:"
               }
               
               if  purchaseModel.billingAmount! == 0.0 {
                   amountAttributedText = NSMutableAttributedString(string: not_available, attributes: invoiveAttribute)
               }
               else{
                   amountAttributedText = NSMutableAttributedString(string: purchaseModel.currencySymbol! + String (purchaseModel.billingAmount!), attributes: invoiveAttribute)
               }
               amountAttributedText = NSMutableAttributedString(string: purchaseModel.currencySymbol! + String(purchaseModel.billingAmount!), attributes: invoiveAttribute)
               let separator = NSAttributedString(string: " " + "|", attributes: invoiveStaticAttribute)
               amountAttributedText.append(separator)
        
        ///Plan Name
               
               if UserDefaults.standard.string(forKey: "plan_name") != nil {
                   self.planNameStatis = UserDefaults.standard.string(forKey: "plan_name")! + ":"
               }
               else{
                   self.planNameStatis = "Plan Name:"
               }
               
               if purchaseModel.itemName == "" {
                   self.planName = not_available
               }else{
                   self.planName = purchaseModel.itemName!
               }
       
        self.purchaseDate = purchaseModel.transactionDate?.uppercased() ?? ""
        self.transcationStatus = purchaseModel.transactionStatus ?? ""
        self.expireLable = purchaseModel.transactionStatus ?? ""
//        //transaction_status_expired
//        if purchaseModel.statusppv == "N/A"{
//            self.expireLable = UserDefaults.standard.string(forKey: "transaction_status_expired") ?? "Expired"
//            //self.expireDotIcon.setTitleColor(UIColor.red, for: .normal)
//            self.color = UIColor.red
//        }
//        else
//        {
//            self.expireLable = purchaseModel.statusppv
//            //self.expireDotIcon.setTitleColor( , for: .normal)
//            self.color = UIColor(hex: "#21a146", alpha: 1)
//        }
        
    }
    //===========
   /* init(purchaseModel: PurchaseModel) {
        
        
        
        self.id = purchaseModel.id
        let not_available = UserDefaults.standard.string(forKey: "not_available") ?? "N/A"
        
        
        ///invoice
        let invoiveStaticAttribute = [ NSAttributedString.Key.font: UIFont.lblHeader(), NSAttributedString.Key.foregroundColor: UIColor.textColor()]
        let invoiveAttribute = [ NSAttributedString.Key.font: UIFont.lblHeader(), NSAttributedString.Key.foregroundColor: UIColor.hintcolor()]
        if UserDefaults.standard.string(forKey: "invoice") != nil {
            invoiveAttributedText = NSMutableAttributedString(string: UserDefaults.standard.string(forKey: "invoice")! + ":", attributes: invoiveStaticAttribute)
            
        }
        else{
            invoiveAttributedText = NSMutableAttributedString(string: "Invoice:", attributes: invoiveStaticAttribute)
            
        }
        if purchaseModel.invoice_id == ""{
            invoiveText = NSMutableAttributedString(string: " " + not_available, attributes: invoiveAttribute)
        }else{
            invoiveText = NSMutableAttributedString(string: " " + purchaseModel.invoice_id, attributes: invoiveAttribute)
        }
        invoiveAttributedText.append(invoiveText)
        
        
        ////amount
        
        if UserDefaults.standard.string(forKey: "amount") != nil {
            self.amountStatic = UserDefaults.standard.string(forKey: "amount")! + ":"
        }
        else{
            self.amountStatic = "Amount:"
        }
        
        if  purchaseModel.amount == "" {
            amountAttributedText = NSMutableAttributedString(string: not_available, attributes: invoiveAttribute)
        }
        else{
            amountAttributedText = NSMutableAttributedString(string: purchaseModel.currency_symbol + purchaseModel.amount, attributes: invoiveAttribute)
        }
        amountAttributedText = NSMutableAttributedString(string: purchaseModel.currency_symbol + purchaseModel.amount, attributes: invoiveAttribute)
        let separator = NSAttributedString(string: " " + "|", attributes: invoiveStaticAttribute)
        amountAttributedText.append(separator)
        
        ///Plan Name
        
        if UserDefaults.standard.string(forKey: "plan_name") != nil {
            self.planNameStatis = UserDefaults.standard.string(forKey: "plan_name")! + ":"
        }
        else{
            self.planNameStatis = "Plan Name:"
        }
        
        if purchaseModel.plan_name == "" {
            self.planName = not_available
        }else{
            self.planName = purchaseModel.plan_name
        }
        
        
        ///Duration
        if UserDefaults.standard.string(forKey: "duration") != nil {
            self.durationStatic = UserDefaults.standard.string(forKey: "duration")!
        }
        else{
            self.durationStatic = "Duration:"
        }
        if purchaseModel.plan_duration == ""{
            self.transcationPeriod = not_available
        }else{
            self.transcationPeriod = purchaseModel.plan_duration
        }
        ///transaction date and status
        self.purchaseDate = purchaseModel.transaction_date
        self.transcationStatus = purchaseModel.transaction_status
        
        //transaction_status_expired
        if purchaseModel.statusppv == "N/A"{
            self.expireLable = UserDefaults.standard.string(forKey: "transaction_status_expired") ?? "Expired"
            //self.expireDotIcon.setTitleColor(UIColor.red, for: .normal)
            self.color = UIColor.red
        }
        else
        {
            self.expireLable = purchaseModel.statusppv
            //self.expireDotIcon.setTitleColor( , for: .normal)
            self.color = UIColor(hex: "#21a146", alpha: 1)
        }
        
        
    }*/
    
}
