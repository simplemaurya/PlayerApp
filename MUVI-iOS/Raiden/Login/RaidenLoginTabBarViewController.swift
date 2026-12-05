//
//  RaidenLoginTabBarViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 23/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenLoginTabBarViewController: UITabBarController {
    var mainTabbar:UITabBarController?
    override func viewDidLoad() {
        super.viewDidLoad()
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
