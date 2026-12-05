//
//  Pre_SignInVIewControllerViewController.swift
//  TheON!Channel
//
//  Created by MUVI-Santanu on 17/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class Pre_SignInVIewControllerViewController: UIViewController {
 @IBOutlet weak var backImage: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        
            if UIDevice.current.userInterfaceIdiom == .pad {
                
                let yourImage: UIImage = UIImage(named: "BackgroundImageI") ?? UIImage()
                self.backImage.image = yourImage
            }
            else if (Device.IS_IPHONE_X){
                self.backImage.image = UIImage(named: "Default-Portrait_iphoneX_1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else{
                if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 {
                    self.backImage.image = UIImage(named: "Default-iPhone6_1.png") ?? UIImage(named: "BackgroundImageIphone")
                }
                else if UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus {
                    self.backImage.image = UIImage(named: "Default-iPhone6Plus_1.png") ?? UIImage(named: "BackgroundImageIphone")
                }
                else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
                {
                    self.backImage.image = UIImage(named: "Default-568h@2x-1_1.png") ?? UIImage(named: "BackgroundImageIphone")
                }
                else{
                    self.backImage.image = UIImage(named: "Default-iPhone6Plus_1.png") ?? UIImage(named: "BackgroundImageIphone")
                }
                
                
            }
        
        
    }

    override func viewWillAppear(_ animated: Bool) {
         super.viewWillAppear(animated)
         statusBarHidden = true // show statusBar, animated, by triggering didSet block
    
     }
    
    var statusBarHidden: Bool = true {
           didSet {
               UIView.animate(withDuration: 0.5) { () -> Void in
                   self.setNeedsStatusBarAppearanceUpdate()
               }
           }
       }
       
       override var prefersStatusBarHidden: Bool {
           return statusBarHidden
       }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
