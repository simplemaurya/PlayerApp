//
//  PhoenixLoginCreateAccountTabBarController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 04/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixLoginCreateAccountTabBarController: UITabBarController {
    var mainTabbar:UITabBarController?
    override func viewDidLoad() {
        super.viewDidLoad()
//        self.tabBar.isHidden = true
        self.tabBarController?.selectedIndex = 0
        self.tabBar.backgroundColor = UIColor.tabBarColor()
      
      if UIDevice.current.userInterfaceIdiom == .pad {
          if #available(iOS 17.0, *) {
              self.traitOverrides.horizontalSizeClass = .compact
          } else {
              // Fallback on earlier versions
          }
      }
    }
    

    
}
