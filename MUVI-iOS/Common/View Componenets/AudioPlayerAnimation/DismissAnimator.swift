//
//  DismissAnimator.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/08/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class DismissAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    
    // MARK: - Properties
    private var transitionDriver: DismissTransitionDriver?
    
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return AnimationConstant.animationDuration
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        transitionDriver = DismissTransitionDriver(transitionContext: transitionContext)
    }
    
    
    func interruptibleAnimator(using transitionContext: UIViewControllerContextTransitioning) -> UIViewImplicitlyAnimating {
        return transitionDriver!.animator!
    }
    
    func animationEnded(_ transitionCompleted: Bool) {
        transitionDriver = nil
    }
}
