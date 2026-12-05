//
//  TransitionCoordinator.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/08/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class TransitionCoordinator: NSObject {

    
}

class TransitionDelegate: NSObject, UIViewControllerTransitioningDelegate {
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return PresentAnimator()
    }
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return DismissAnimator()
    }
}
