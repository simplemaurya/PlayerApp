//
//  GeoBlockViewController.swift
//  MUVI-iOS
//
//  Created by Manoranjan on 24/11/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class GeoBlockViewController: UIViewController {

    @IBOutlet weak var banImgView: UIImageView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var okbutton: UIButton!

    let appD = UIApplication.shared.delegate as! AppDelegate

    var statusBarStyle: UIStatusBarStyle = .lightContent
  
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        view.backgroundColor = UIColor.appbackgroundColor()

        
        headerLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.Oops)
        headerLabel.textColor = UIColor.textColor()
        headerLabel.font = UIFont.headerlable().withSize(20)
        
        messageLabel.text = ""
        messageLabel.font = UIFont.lblNormal().withSize(15)
        messageLabel.numberOfLines = 0
        messageLabel.lineBreakMode = .byWordWrapping
        messageLabel.textColor = UIColor.descriptionTextColor()
        
        banImgView.image = UIImage(named: "ban")?.withRenderingMode(.alwaysTemplate)
        banImgView.tintColor = .white

        okbutton.layer.cornerRadius = 2.0
        okbutton.backgroundColor = UIColor.buttonColor()
        okbutton.layer.borderColor = UIColor.textColor().cgColor
        okbutton.tintColor = UIColor.textColor()
        okbutton.addTarget(self, action: #selector(exitApp), for: .touchUpInside)
        okbutton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.OK), for: .normal)
        changeStatusBarStyle()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }

    func changeStatusBarStyle(){
      switch appD.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }

    @objc func exitApp(){
        exit(0)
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
