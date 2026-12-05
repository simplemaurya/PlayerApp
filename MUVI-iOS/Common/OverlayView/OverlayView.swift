//
//  OverlayView.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 11/12/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

class OverlayView: UIView {
   
    // Initialize the view with a semi-transparent background
    override init(frame: CGRect) {
        super.init(frame: frame)

        let progressView = UIView()
        progressView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
        progressView.backgroundColor = .clear
        UIApplication.topViewController()?.view.addSubview(progressView)
        UIApplication.topViewController()?.view.bringSubviewToFront(progressView)
        let rect = CGRect(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 60,height: 60))
        let activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: UIColor.buttonColor(), padding: 0)
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
        activityIndicator.startAnimating()
        progressView.addSubview(activityIndicator)
        self.addSubview(progressView)
        self.bringSubviewToFront(progressView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
