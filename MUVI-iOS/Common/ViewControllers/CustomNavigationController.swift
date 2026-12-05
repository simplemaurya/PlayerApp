//
//  CustomNavigationController.swift
//  MUVI-iOS
//
//  Created by Muvi on 23/03/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class CustomNavigationController: UINavigationController {

    override var preferredStatusBarStyle: UIStatusBarStyle {
      return topViewController?.preferredStatusBarStyle ?? .default
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavigationStyle()
    }
    
    func setupNavigationStyle(){
        if #available(iOS 15.0, *) {
            let imageRenderer = UIGraphicsImageRenderer(size:.init(width:100, height:100))
            let backgroundImage = imageRenderer.image { imageView in
                UIColor.navBarColor().setFill()
                imageView.fill(.init(x: 0, y: 0, width: 100, height: 100))
            }
            UINavigationBar.appearance().setBackgroundImage(backgroundImage, for: .default)
            
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.navBarColor()
            appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.textColor(),
                                              NSAttributedString.Key.font: UIFont.navBarFont()]
            UINavigationBar.appearance().standardAppearance = appearance;
            UINavigationBar.appearance().scrollEdgeAppearance = UINavigationBar.appearance().standardAppearance
            
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).standardAppearance = appearance
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).scrollEdgeAppearance = UINavigationBar.appearance().standardAppearance
        } else {
            UINavigationBar.appearance().barTintColor = UIColor.navBarColor()
            UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.white]
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).barTintColor = UIColor.navBarColor()
            
        }
        
    }
        
}
