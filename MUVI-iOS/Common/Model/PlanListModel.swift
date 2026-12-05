//
//  PlanListModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 05/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class PlanListModel {
    var id: String?
    var price: String?
    var name: String?
    var short_desc: String?
    var unique_id: String?
    var frequency: String?
    var recurrence: String?
    var symbol: String?
    var isSelected: Bool?
    var trial_recurrence: String?
    var trial_period: String?
    var externalProductId: String?
    var currency_id: String?
    var subscriptionPlanUuid: String?
    var planName: String?
    var planStatus: Int?
    var isFreePlan: Int?
    var isDefault: Int?
    var externalPlanId: String?
    var externalPlanDescription: String?
    var planInterval: Int?
    var planIntervalUnit: String?
    var planFreeTrialInterval: Int?
    var planFreeTrialUnit: String?
    var countryCode: String?
    var currencyCode: String?
    var currencySymbol: String?
    var priceStatus: Int?
    var subscriptionPlanPrice: Double?
    var countryName: String?
    var subscriptionPricingUuid: String?
    var isSpecificPlan: Int?
    
    init(planList: SubsciptioInfo){
        self.subscriptionPlanUuid = planList.subscriptionPlanUuid
        self.planName = planList.planName
        self.short_desc = planList.planDescription
        self.name = planList.planName
        self.planStatus = planList.planStatus
        self.isFreePlan = planList.isFreePlan
        self.isDefault = planList.isDefault
        self.externalPlanId = planList.externalPlanId
        self.externalPlanDescription = planList.externalPlanDescription
        self.planInterval = planList.price?[0].planInterval
        self.planIntervalUnit = planList.price?[0].planIntervalUnit
        self.planFreeTrialInterval = planList.price?[0].planFreeTrialInterval
        self.planFreeTrialUnit = planList.price?[0].planFreeTrialUnit
        self.countryCode = planList.price?[0].countryCode
        self.currencyCode = planList.price?[0].currencyCode
        self.currencySymbol = planList.price?[0].currencySymbol
        self.priceStatus = planList.price?[0].priceStatus
        self.subscriptionPlanPrice = planList.price?[0].subscriptionPlanPrice
        self.countryName = planList.price?[0].countryName
        self.subscriptionPricingUuid = planList.price?[0].subscriptionPricingUuid
        self.planFreeTrialUnit = planList.price?[0].planFreeTrialUnit
        self.isSpecificPlan = planList.isSpecificPlan
    }
    
    init(id: String, price: String, name: String, short_desc: String, unique_id: String, frequency: String, recurrence: String, symbol: String, trial_recurrence: String, trial_period: String, isSelected: Bool = false,externalProductId:String,currency_id:String) {
        self.id = id
        self.price = price
        self.name = name
        self.short_desc = short_desc
        self.unique_id = unique_id
        self.frequency = frequency
        self.recurrence = recurrence
        self.symbol = symbol
        self.trial_recurrence = trial_recurrence
        self.trial_period = trial_period
        self.isSelected = isSelected
        self.externalProductId = externalProductId
        self.currency_id = currency_id
    }
    
    init() {
        self.id = ""
        self.price = ""
        self.name = ""
        self.short_desc = ""
        self.unique_id = ""
        self.frequency = ""
        self.recurrence = ""
        self.symbol = ""
        self.trial_recurrence = ""
        self.trial_period = ""
        self.isSelected = false
        self.externalProductId = ""
        self.currency_id = ""
        
    }
}

class PPVPlanListModel:Codable {
    var id: String
    var title: String
    var pricing_id: String
    var price_for_content: String
    var is_show: Int
    var currency_id: String
    var country_code: String
    var currency_code: String
    var currency_symbol: String
    var isActive: Bool
    var isSelected: Bool
    var externalProductId: String
    var planLevel: Int
    var outSourcePlanId: String
    
    init(id: String, title: String, pricing_id: String, price_for_content: String, is_show: Int, currency_id: String,country_code: String, currency_code: String, currency_symbol: String, isSelected: Bool = false, isActive: Bool = false,externalProductId:String,planLevel:Int,outSourcePlanId:String) {
        self.id = id
        self.title = title
        self.pricing_id = pricing_id
        self.price_for_content = price_for_content
        self.is_show = is_show
        self.currency_id = currency_id
        self.country_code = country_code
        self.currency_code = currency_code
        self.currency_symbol = currency_symbol
        self.isSelected = isSelected
        self.isActive = isActive
        self.externalProductId = externalProductId
        self.planLevel = planLevel
        self.outSourcePlanId = outSourcePlanId
    }
    
    init() {
        self.id = ""
        self.title = ""
        self.pricing_id = ""
        self.price_for_content = ""
        self.is_show = 0
        self.currency_id = ""
        self.country_code = ""
        self.currency_code = ""
        self.currency_symbol = ""
        self.isSelected = false
        self.isActive = false
        self.externalProductId = ""
        self.planLevel = 0
        self.outSourcePlanId = ""
    }
}
