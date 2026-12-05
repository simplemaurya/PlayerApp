//
//  PhoenixCheckInboxViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 25/04/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Firebase
import FirebaseMessaging
import Muvi6APISDK

class PhoenixCheckInboxViewController: UIViewController {
    
    
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var emailView: UIView!
    @IBOutlet weak var emailVerifyIconImageView: UIImageView!
    @IBOutlet weak var checkInboxLabel: UILabel!
    @IBOutlet weak var verificationCodeTitleLabel: UILabel!
    @IBOutlet weak var userEmailLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    var appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var statusBarStyle: UIStatusBarStyle = .lightContent
    var window: UIWindow!
    var token: String = ""
    let defaultsLang = UserDefaults.standard
    let createAccount = CreateAccountViewModel()
    var countryCode = ""
    var mobileNo:String = ""
    var fullName:String = ""
    var email:String = ""
    var password = ""
    var username: String = ""
    var comingFromPage = ""
    var referralCode: String = ""
    
    var goBackToHomePage: ((_ isLoggedIn:Bool,_ isPayment:Bool) -> ())?
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.changeStatusBarStyle()
        self.setBackgroundColor()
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
    
    
    private func initialSetup(){
        self.emailView.backgroundColor = .clear
        self.emailView.layer.cornerRadius = self.emailView.frame.height / 2
        self.emailView.layer.borderWidth = 2
        self.emailView.layer.borderColor = UIColor.descriptionTextColor().cgColor
        self.checkInboxLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.CHECK_YOUR_INBOX)
        self.emailVerifyIconImageView.tintColor = .buttonColor()
        self.checkInboxLabel.font = .lblBold().withSize(24)
        self.checkInboxLabel.textColor = .textColor()
        self.verificationCodeTitleLabel.font = .lblNormal().withSize(14)
        self.verificationCodeTitleLabel.textColor = .descriptionTextColor()
        self.verificationCodeTitleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.A_VERIFICATION_CODE_HAS_BEEN_SENT_TO)
        self.userEmailLabel.font = .lblNormal().withSize(14)
        self.userEmailLabel.textColor = .buttonColor()
        self.userEmailLabel.text = self.email.maskedEmail()
        self.continueButton.backgroundColor = .buttonColor()
        self.continueButton.layer.cornerRadius = 5
        self.continueButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CONTINUE), for: .normal)
        self.continueButton.titleLabel?.font = UIFont.btnTitleLabel().withSize(16)
        self.continueButton.setTitleColor(.textColor(), for: .normal)
        self.backButton.tintColor = UIColor.textColor()
        self.backButton.addTarget(self, action: #selector(self.backAction(_:)), for: .touchUpInside)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.userEmailLabel.text = self.email.maskedEmail()
    }
    
    
    @objc func backAction(_ sender: Any) {
        DispatchQueue.main.async{
            if self.comingFromPage == "registration" {
                self.tabBarController?.selectedIndex = 1
            } else {
                self.tabBarController?.selectedIndex = 0
            }
        }
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        DispatchQueue.main.async {
            self.goToEmailOtpPage()
        }
    }
    
    func goToEmailOtpPage(){
        print("Go to Email OTP Page::::")
        let viewController = self.tabBarController?.viewControllers![3] as! PhoenixEmailVerifyOTPViewController
        viewController.fullName = self.fullName
        viewController.email = self.email
        viewController.password = self.password
        viewController.referralCode = self.referralCode
        viewController.comingFromPage = "registration"
        if self.appD.targetName == "Sigma" {
            viewController.mobileNo = self.mobileNo
        }
        self.tabBarController?.selectedIndex = 3
    }
}
