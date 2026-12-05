//
//  MyPlanViewModel.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 16/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK

struct MyPlanViewModel {
    var end_date: String = ""
    var name: String = ""
    var short_desc: String = ""
    var duration:String = ""
    var price: String = ""
    var status: String = ""
    var color: UIColor
    var planid:String = ""
    var subscriptionId:String = ""
    var isFreePlan:Int = 0
    var planStatus:Int = 0
    var nextBillingDate = ""
    var planAmount = ""
    var planDuration = ""
    var isExpired = false
    var isSpecificPlan = 0
    
    init(myPlan: MyPlansInfo) {
        if myPlan.planStatus == 2 || myPlan.planStatus == 0 {
            self.status = UserDefaults.standard.string(forKey: "cancelled") ?? "Cancelled"
            self.color = UIColor(hex: "#D20215", alpha: 1)
        } else {
            self.status = UserDefaults.standard.string(forKey: "active") ?? "Active"
            self.color = UIColor(hex: "#21a146", alpha: 1)
        }
        
        self.name = myPlan.planName ?? ""
        let expiry_date = UserDefaults.standard.string(forKey: "expiry_date") ?? "Expiry Date"
        self.end_date = expiry_date + " " + ":" + (myPlan.nextBillingDate ?? "")
        self.duration = ((myPlan.planInterval?.stringgValue ?? "") + (myPlan.planIntervalUnit ?? ""))
        self.price = ((myPlan.currencySymbol!) + (myPlan.planPrice?.stringggValue ?? ""))
        self.planid = myPlan.subscriptionPlanUuid ?? ""
        self.subscriptionId = myPlan.subscriptionUuid ?? ""
        self.isFreePlan = myPlan.isFreePlan ?? 0
        self.planStatus = myPlan.planStatus ?? 0
        self.planDuration = "\(myPlan.planInterval?.stringgValue ?? "") \(myPlan.planIntervalUnit ?? "")"
        self.nextBillingDate = myPlan.nextBillingDate ?? ""
        self.planAmount = "\(myPlan.currencySymbol!) \(myPlan.planPrice?.stringggValue ?? "")"
        self.isSpecificPlan = myPlan.isSpecificPlan ?? 0
    }
}

extension Int {
    var stringgValue:String {
        return "\(self)"
    }
}

extension Float {
    var stringggValue:String {
        return "\(self)"
    }
}
