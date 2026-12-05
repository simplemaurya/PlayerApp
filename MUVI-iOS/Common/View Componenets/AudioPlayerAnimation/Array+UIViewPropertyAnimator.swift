//
//  Array+UIViewPropertyAnimator.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/08/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation

extension Array where Element: UIViewPropertyAnimator {
    
    var isReversed: Bool {
        set {
            forEach { $0.isReversed = newValue }
        }
        get {
            assertionFailure("The getter is not supported!")
            return false
        }
    }
    
    var fractionComplete: CGFloat {
        set {
            forEach { $0.fractionComplete = newValue }
        }
        get {
            assertionFailure("The getter is not supported!")
            return 0
        }
    }
    
    func startAnimations() {
        forEach { $0.startAnimation() }
    }
    
    func pauseAnimations() {
        forEach { $0.pauseAnimation() }
    }
    
    func continueAnimations(withTimingParameters parameters: UITimingCurveProvider? = nil, durationFactor: CGFloat = 0) {
        forEach { $0.continueAnimation(withTimingParameters: parameters, durationFactor: durationFactor) }
    }
    
    func reverse() {
        forEach { $0.isReversed = !$0.isReversed }
    }
    
    mutating func remove(_ element: Element) {
        self = self.filter { $0 != element }
    }
}

extension Array where Element == LiveChatMessage {
    
    func sortedByDate(latestFirst: Bool = false) -> [LiveChatMessage] {
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        return self.sorted {
            
            let date1 = formatter.date(from: $0.time) ?? .distantPast
            let date2 = formatter.date(from: $1.time) ?? .distantPast
            
            return latestFirst ? (date1 > date2) : (date1 < date2)
        }
    }
}
