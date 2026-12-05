//
//  Plan Upgrade+Downgrade.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/07/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

enum PlanChangeType: String {
    case upgrade
    case downgrade
    case crossgrade
    case newSubscription
    case same
}

extension SubscriptionService {
    
    // Match this order to your App Store Connect subscription group ranking
    static let levelMap: [String: Int] = [
        "com.sapphire.specific_grayman"     : 9,
        "com.sapphire.specific_mist"        : 8,
        "com.sapphire.specific_newlive"     : 7,
        "com.sapphire.ultimate_plan"        : 6,
        "com.sapphire.premium_plus_plan"    : 5,
        "com.sapphire.premium_plan"         : 4,
        "com.sapphire.standard_plan"        : 3,
        "com.sapphire.starter_plan"         : 2,
        "com.sapphire.one_day_plan"         : 1
    ]
    
    func changeType(forProductId targetId: String) -> PlanChangeType {
        /// No current plan or unrecognized product — treat as a fresh subscription
        guard let currentId = activePlanInfo?.externalUuid,
              let currentLevel = SubscriptionService.levelMap[currentId] else {
            return .newSubscription
        }
        
        /// Target product not in our known plan map
        guard let newPlanLevel = SubscriptionService.levelMap[targetId] else {
            return .newSubscription
        }
        
        if targetId == currentId { return .same }
        if newPlanLevel < currentLevel { return .upgrade }
        if newPlanLevel > currentLevel { return .downgrade }
        return .crossgrade
    }
    
    func isSameSubscriptionGroup(forProductId targetId: String) -> Bool {
        return SubscriptionService.levelMap.keys.contains(targetId)
    }
}
