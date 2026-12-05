//
//  PhoenixPlanPopUpViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 14/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixPlanPopUpViewController: UIViewController {

    @IBOutlet weak var planPopUpView: UIView!
    @IBOutlet weak var planDetailsLabel: UILabel!
    
    @IBOutlet weak var planDetailsView: UIView!
    @IBOutlet weak var planDurationTitleLabel: UILabel!
    @IBOutlet weak var planDurationValueLabel: UILabel!
    @IBOutlet weak var planAmountValueLabel: UILabel!
    @IBOutlet weak var planAmountTitleLabel: UILabel!
    @IBOutlet weak var planNextBillingTitleLabel: UILabel!
    @IBOutlet weak var planNextBillingValueLabel: UILabel!
    @IBOutlet weak var btnCancel: UIButton!
    
    var planDescription:String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        
        planDurationTitleLabel.text = planDescription
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    //MARK: - Initial setup
    private func initialSetup(){
        self.view.backgroundColor = UIColor.clear
        self.planPopUpView.backgroundColor = UIColor.appbackgroundColor()
        self.planPopUpView.layer.cornerRadius = 8
        self.planPopUpView.layer.masksToBounds = true
        
        self.planDetailsView.backgroundColor = UIColor.placeHolderColor()
        self.planDetailsView.layer.cornerRadius = 8
        self.planDetailsView.layer.masksToBounds = true
        
        self.planDetailsLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.PLAN_DETAILS), font: UIFont.lblBold().withSize(18), textColor: UIColor.textColor())
        
        //Plan Name Details
        self.planDurationTitleLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.PLAN_DURATION), font: UIFont.lblNormal().withSize(13),textColor: UIColor.descriptionTextColor(), textAlignment: .left)
        self.planDurationValueLabel.setLabelDefaultProperty(text: "", font: UIFont.lblBold().withSize(13), textColor: UIColor.textColor(), textAlignment: .right)
        
        //Amount
        self.planAmountTitleLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.AMOUNT), font: UIFont.lblNormal().withSize(13),textColor: UIColor.descriptionTextColor(), textAlignment: .left)
        self.planAmountValueLabel.setLabelDefaultProperty(text: "", font: UIFont.lblBold().withSize(13), textColor: UIColor.textColor(), textAlignment: .right)
        
        
        //Plan Billing
        self.planNextBillingTitleLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.NEXT_BILLING), font: UIFont.lblNormal().withSize(13),textColor: UIColor.descriptionTextColor(), textAlignment: .left)
        self.planNextBillingValueLabel.setLabelDefaultProperty(text: "", font: UIFont.lblBold().withSize(13), textColor: UIColor.textColor(), textAlignment: .right)
        
        
        self.btnCancel.backgroundColor = UIColor.placeHolderColor()
        self.btnCancel.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), for: .normal)
        self.btnCancel.setTitleColor(UIColor.descriptionTextColor(), for: .normal)
        self.btnCancel.addTarget(self, action: #selector(self.cancelButtonAction), for: .primaryActionTriggered)
        self.btnCancel.layer.cornerRadius = 4
        self.btnCancel.layer.masksToBounds = true
        
        planDurationTitleLabel.numberOfLines = 4
        planAmountTitleLabel.isHidden = true
        planNextBillingTitleLabel.isHidden = true
        planDurationValueLabel.isHidden = true
        planAmountValueLabel.isHidden = true
        planNextBillingValueLabel.isHidden = true
    }
    
    @objc func cancelButtonAction(){
        self.dismiss(animated: true)
    }
}
