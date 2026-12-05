//
//  PhoenixGetStartedViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 06/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixGetStartedViewController: UIViewController {

    @IBOutlet weak var lblTiltle: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    @IBOutlet weak var btnGetStarted: UIButton!
    
    var goToLoginPage: ((Bool) -> ())?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    //MARK: Initial setup functions
    func initialSetup(){
        //Assigning all initial label default property
//        lblTiltle.setLabelDefaultProperty()
//        lblDescription.setLabelDefaultProperty()
        
        //Assigning all initial button default property
        btnGetStarted.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.GET_STARTED))
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    //MARK: Button Action
    
    @IBAction func getStartedButtonAction(_ sender: UIButton) {
        UserDefaults.standard.set(false, forKey: "isGetStarted")
        self.dismiss(animated: false, completion: {
            self.goToLoginPage?(true)
        })
    }
    

}
