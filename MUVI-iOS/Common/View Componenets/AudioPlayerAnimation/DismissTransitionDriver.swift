//
//  DismissTransitionDriver.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/08/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class DismissTransitionDriver {
    
    // MARK: - Properties
    var animator: UIViewPropertyAnimator?
    private let ctx: UIViewControllerContextTransitioning
    private let fromVC: UIViewController
    private let toVC: UIViewController
    private let fromView: UIView
    private let toView: UIView
//    private let secondaryView: SecondaryView
    
    // MARK: - Lifecycle
    init(transitionContext: UIViewControllerContextTransitioning) {
        ctx = transitionContext
        fromVC = transitionContext.viewController(forKey: .from)!
        toVC = transitionContext.viewController(forKey: .to)!
        fromView = fromVC.view!
        toView = toVC.view!
//        secondaryView = fromView as! SecondaryView

        createAnimator()
    }
    
    // MARK: - Methods
    private func createAnimator() {
        /// Preparing
//        secondaryView.hideVContent()
        
        /// Animation
        animator = UIViewPropertyAnimator(duration: 1, curve: .easeOut) { [weak self] in
//            self?.fromView.alpha = 0
//            self?.toView.alpha = 1
        }
        animator?.startAnimation()
        
        animator?.addCompletion { [weak self] _ in
            self?.completeAnimation()
        }
    }
    
    private func completeAnimation() {
        let success = !ctx.transitionWasCancelled
        ctx.completeTransition(success)
    }
}
