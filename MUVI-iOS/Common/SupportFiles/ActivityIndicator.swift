//
//  ActivityIndicator.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 09/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit

class ProgressIndicator: NSObject {
    
    static let shared = ProgressIndicator()
    var activityIndicator :NVActivityIndicatorView!
    private var blocksInteractionWhileAnimating = true
    private override init() {
        let rect = CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 60,height: 60))
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: UIColor.buttonColor(), padding: 0)
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
    }

    func attach(to view: UIView) {
        DispatchQueue.main.async {
            let wasAnimating = self.activityIndicator.isAnimating

            if self.activityIndicator.superview !== view {
                self.activityIndicator.superview?.isUserInteractionEnabled = true
                self.activityIndicator.removeFromSuperview()
                view.addSubview(self.activityIndicator)
            }

            self.activityIndicator.center = CGPoint(x: view.bounds.midX, y: view.bounds.midY)
            self.activityIndicator.autoresizingMask = [
                .flexibleLeftMargin,
                .flexibleRightMargin,
                .flexibleTopMargin,
                .flexibleBottomMargin
            ]
            view.bringSubviewToFront(self.activityIndicator)
            view.isUserInteractionEnabled = !wasAnimating || !self.blocksInteractionWhileAnimating
        }
    }

    func show(blocksInteraction: Bool = true) {
        DispatchQueue.main.async {
            self.blocksInteractionWhileAnimating = blocksInteraction
//            // Ensure the activity indicator is added to the window or a valid view
//            if self.activityIndicator.superview == nil {
//                if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
//                    window.addSubview(self.activityIndicator)
//                }
//            }
//            
//            self.activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2)
//            
            if let superview = self.activityIndicator.superview {
                self.activityIndicator.center = CGPoint(x: superview.bounds.midX, y: superview.bounds.midY)
                superview.bringSubviewToFront(self.activityIndicator)
            }
            self.activityIndicator.startAnimating()
            self.activityIndicator.superview?.isUserInteractionEnabled = !blocksInteraction
        }
    }
    
    func hide() {
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
            //self.activityIndicator.removeFromSuperview()
            self.activityIndicator.superview?.isUserInteractionEnabled = true
        }
    }
    
    func setColor(_ color: UIColor) {
        DispatchQueue.main.async {
            self.activityIndicator.color = color
        }
    }
}
