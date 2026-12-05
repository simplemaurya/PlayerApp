//
//  DeleteAccountViewController.swift
//  Vishwam.tv
//
//  Created by Dheeraj Kumar Mani on 11/08/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixDeleteAccountViewController: UIViewController {
    let apiController = Controller()

    var activityIndicator: NVActivityIndicatorView!

    var hasUserConfirmedFromCheckBox: Bool = false
    
    @IBOutlet weak var deleteAccountTableView: UITableView!
    let profileViewModel = ProfileViewModel()
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        changeStatusBarStyle()
        setCallBacks()
        self.setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
      
        //Activity Indicator
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
      
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    func setCallBacks(){
        //MARK: - Show and Hide Activity Indicator
        profileViewModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.activityIndicator.startAnimating()
            } else {
                ProgressIndicator.shared.activityIndicator.stopAnimating()
            }
        }
      
        profileViewModel.goToHomePage = { success in
            self.tabBarController?.selectedIndex = 0
        }
        profileViewModel.accountDeleted = { success in
            print("account deleted deletevc")
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func setupView() {
        
       // self.addBackButton()
      //  self.setupActivityIndicator()
        self.setupColorForTheme()
    }
    
    private func setupNavigationBar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_ACCOUNT), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return appD.statusBarStyle
    }
    
    func changeStatusBarStyle(){
      switch appD.themeType {
      case 0: appD.statusBarStyle = .lightContent
      case 1: appD.statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }
    
    func setupActivityIndicator() {
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(self.activityIndicator)

    }
    
    func addBackButton() {
        
        let crossButton = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(backAction))
        crossButton.accessibilityIdentifier = "back"
        navigationItem.setLeftBarButton(crossButton, animated: true)
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupColorForTheme() {
        self.view.backgroundColor = .appbackgroundColor()
    }
    
    @IBAction func Action_ManageCheckbox(_ sender: UIButton) {
        
        hasUserConfirmedFromCheckBox = !hasUserConfirmedFromCheckBox
        
//        if hasUserConfirmedFromCheckBox {
//            sender.setFAIcon(icon: .FACheckSquare, forState: .normal)
//        }
        self.deleteAccountTableView.reloadData()
        
    }
    
    @IBAction func Action_CloseAccount(_ sender: UIButton) {
        self.deleteAccountWS()
    }
    
    @IBAction func Action_Cancel(_ sender: UIButton) {
        self.backAction()
    }

}

extension PhoenixDeleteAccountViewController {
    
    func deleteAccountWS() {
        profileViewModel.deleteAccount()
//        self.activityIndicator.startAnimating()
        
//        let user = User()
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//
//        let paramDict = ["authToken": appDelegate.authToken,
//                         User.CodingKeys.userId.rawValue: user.userId]
        
//        let url = appDelegate.appBaseUrl + "DeleteUser"
//
//        self.apiController.deleteAccount (
//            paramDict, url: url) { (succeeded: Bool, msg: String) -> () in
//
//            DispatchQueue.main.async(execute: { () -> Void in
//
//                self.activityIndicator.stopAnimating()
//
//                if succeeded {
//                    // self.gotoHomeScreen()
//                } else {
//                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                }
//            })
//        }

    
    }
    
    func gotoHomeScreen() {
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
      
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        appDelegate.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        appDelegate.window?.rootViewController = slideMenuController
        appDelegate.window?.makeKeyAndVisible()

    }
    
}

extension PhoenixDeleteAccountViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
       return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let deleteAccountCell = tableView.dequeueReusableCell(withIdentifier: "PhoenixDeleteAccountTableViewCell", for: indexPath) as? PhoenixDeleteAccountTableViewCell
        deleteAccountCell?.setupView()
        
        if hasUserConfirmedFromCheckBox {
            deleteAccountCell?.checkboxSelectionImageView.tintColor = UIColor.buttonColor()
            deleteAccountCell?.checkboxButton.setFATitleColor(color: UIColor.buttonColor())
            deleteAccountCell?.checkboxButton.setFAIcon(icon: .FACheckSquare,
                                                        forState: .normal)

        } else {
            deleteAccountCell?.checkboxSelectionImageView.tintColor = UIColor.textColor()
            deleteAccountCell?.checkboxButton.setFATitleColor(color: UIColor.textColor())
            deleteAccountCell?.checkboxButton.setImage(nil, for: .normal)
        }

        return deleteAccountCell ?? UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return UITableView.automaticDimension
    }
    
    func getUserFirstName(_ name: String) -> String {
        return name.components(separatedBy: " ").first!
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        
        let footerCell = tableView.dequeueReusableCell(withIdentifier: "PhoenixDeleteFooterViewCell") as? PhoenixDeleteFooterViewCell

        footerCell?.setupView()
        
        if hasUserConfirmedFromCheckBox {
            footerCell?.closeAccountButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CLOSE_MY_ACCOUNT), font:UIFont.lblBold().withSize(17), isEnabled: true)
            footerCell?.closeAccountButton.alpha = 1.0
           
        } else {
            footerCell?.closeAccountButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CLOSE_MY_ACCOUNT), font:UIFont.lblBold().withSize(17), isEnabled: false)
            footerCell?.closeAccountButton.alpha = 0.3
           
        }
        return footerCell

    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    
}

extension UILabel {

    func setLineSpacing(_ lineSpacing: CGFloat) {
        let attributedString = NSMutableAttributedString(string: self.text ?? "")
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = lineSpacing
        attributedString.addAttribute(NSAttributedString.Key.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, attributedString.length))
        self.attributedText = attributedString
    }

  
    func attributedText(withString string: String, boldString: String, font: UIFont) {
        let attrs = [NSAttributedString.Key.font : UIFont(name: VDFont.shared.boldFont ?? "Roboto-Bold", size: 13)]
        let attributedString = NSMutableAttributedString(string:boldString, attributes:attrs)

        let normalattr = [NSAttributedString.Key.font : UIFont.normalText().withSize(13)]
        let normalString = NSMutableAttributedString(string:string,attributes: normalattr)
       
        normalString.append(attributedString)
        
        self.attributedText = normalString
    }
}

extension UIButton {
    
    func enableButton() {
        self.isEnabled = true
        self.setTitleColor(.white, for: .normal)
        self.backgroundColor = .buttonColor()
//        self.layer.borderWidth = 0.0
    }
    
    func disableButton() {
        self.isEnabled = false
        self.setTitleColor(.textColor().withAlphaComponent(0.3), for: .normal)
        self.backgroundColor = .gray
//        self.layer.borderWidth = 1.0
//        self.layer.borderColor = UIColor.secondaryButtonBorder().cgColor
    }
    
    func makeSecondaryButton() {
        
        self.backgroundColor = .systemBlue
        self.setTitleColor(.textColor(), for: .normal)
        self.layer.borderWidth = 1.0
        self.layer.borderColor = UIColor.systemBlue.cgColor

    }
    
}
