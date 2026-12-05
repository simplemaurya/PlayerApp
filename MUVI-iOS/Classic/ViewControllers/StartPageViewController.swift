//
//  StartPageViewController.swift
//  iOn Sport
//
//  Created by MUVI on 15/03/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import NVActivityIndicatorView
class StartPageViewController:UIViewController
{
    var activityIndicator:NVActivityIndicatorView!
    
    override func viewWillAppear(_ animated: Bool) {
        
      
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor(red: 69/255, green: 140/255, blue: 204/255, alpha: 1.0)
        )
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.activityIndicator.startAnimating()
    }
    override func viewWillDisappear(_ animated: Bool) {
        
        self.activityIndicator.stopAnimating()
    }
}
