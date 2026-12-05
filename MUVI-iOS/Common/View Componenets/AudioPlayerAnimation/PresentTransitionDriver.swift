//
//  PresentTransitionDriver.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/08/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation

class PresentTransitionDriver {
    
    // MARK: - Properties
    var animator: UIViewPropertyAnimator?
    private let ctx: UIViewControllerContextTransitioning
    private let container: UIView
    private let fromVC: UIViewController
    private let toVC: UIViewController
    private let fromView: UIView
    private let toView: UIView
//    private let secondaryView: SecondaryView
    
    // MARK: - Lifecycle
    init(transitionContext: UIViewControllerContextTransitioning) {
        ctx = transitionContext
        container = transitionContext.containerView
        fromVC = transitionContext.viewController(forKey: .from)!
        toVC = transitionContext.viewController(forKey: .to)!
        fromView = fromVC.view!
        toView = toVC.view!
//        secondaryView = toView as! SecondaryView

        self.createAnimator()
    }
    
    // MARK: - Methods
    private func createAnimator() {
        /// Preparing
        container.addSubview(toView)
        
        toView.translatesAutoresizingMaskIntoConstraints = false
        toView.topAnchor.constraint(equalTo: container.topAnchor).isActive = true
        toView.trailingAnchor.constraint(equalTo: container.trailingAnchor).isActive = true
        toView.bottomAnchor.constraint(equalTo: container.bottomAnchor).isActive = true
        toView.leadingAnchor.constraint(equalTo: container.leadingAnchor).isActive = true
        container.layoutIfNeeded()
        
//        secondaryView.cTopVContent.constant = UIScreen.main.bounds.size.height
//        secondaryView.layoutIfNeeded()
        
        /// Animation
        animator = UIViewPropertyAnimator(duration: AnimationConstant.animationDuration, curve: .easeOut) { [weak self] in
//            self?.stretchFromBottom()
            self?.roundCorners()
            
//            self?.fromView.alpha = 0
        }
        animator?.startAnimation()
        
        animator?.addCompletion { [weak self] _ in
            self?.completeAnimation()
        }
    }
    
    private func stretchFromBottom() {
//        toVC.view.topAnchor.constraint(equalTo: self.t) = UIScreen.main.bounds.size.height / 2.0
        
        var cTopVContent = self.toVC.view.topAnchor.constraint(equalTo: self.toVC.view.topAnchor)
        cTopVContent.constant = 200
//        self.toVC.view.topAnchor.constraint(equalTo: cTopVContent, constant: 100)
        self.toVC.view.layoutIfNeeded()
    }
    
    private func roundCorners() {
        self.toVC.view.layer.cornerRadius = AnimationConstant.presentedViewCornerRadius
    }
    
    private func completeAnimation() {
        let success = !ctx.transitionWasCancelled
        ctx.completeTransition(success)
    }
}
