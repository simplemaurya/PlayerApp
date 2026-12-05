//
//  PaymentViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import Alamofire
import Muvi6APISDK
class PaymentViewController: UIViewController,SpyDelegate {
   
    @IBOutlet weak var restoreBtn: UIButton!
//    @IBOutlet weak var selectPlanLabel: UILabel!
    @IBOutlet weak var planTableView: UITableView!
    @IBOutlet weak var buyNowButton: UIButton!
    @IBOutlet weak var terms: UIButton!
    @IBOutlet weak var privacy: UIButton!
    
    @IBOutlet weak var subscriptionDetailsText: UILabel!
    
    var activityIndicator : NVActivityIndicatorView!
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    public static let purchase = PaymentViewController()
    /// It is used to hold the all subscription plans
    
    
    /// It is used to hold the current selected section
    var selectedIndex: Int = 0
    var selectedPlanID = ""
    let objectC = Controller()
    //add skip button
    var skipButton: UIBarButtonItem!
    var page = ""
    var pages = ""
    var guestName = ""
    var guestEmail = ""
    var currentView = self
    var picker:DownPicker!
    var headerView : MenusTableViewCellHeader!
    var categoryArr = [String]()
    var ppvCatData = [String:[PPVPlanListModel]]()
    var ppvCategoryTF : UITextField!
    var isMultipartContent : Bool = false
    var contentName = ""
    var structureUuid = ""
    var selectedPickerIndex = 0
    var previousSelectedIndex = 0
    var ppvCategoryTitle = ""
    var subDict = [String:[PPVPlanListModel]]()
    var unsubDict = [String:[PPVPlanListModel]]()
    var pickerView = UIPickerView()
    var toolBar = UIToolbar()
    var ppvPlanDict = [String:[PPVPlanListModel]]()
    var singlePartUUID: String?
    var initialload = true
    var subDictPricingUuid = [String:[PPVPlanListModel]]()
    var downloadStatusTrue:Bool!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //Stop audio/video player
        AudioPlayerManager.shared.stop()
        MuviPIPVideoPlayer.shared.destroy()

        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        
       // SKPaymentQueue.default().add(self)
        SubscriptionService.shared.loadSubscriptionOptions()
        ppvPlanDict = self.appD.subscribedPPVPlans.count > 0 ? self.appD.subscribedPPVPlans : self.appD.unsubscribedPPVPlans
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
        self.view.addSubview(activityIndicator)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        let backButton = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(PaymentViewController.backBtn(_:)))
        backButton.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(backButton, animated: false)
        //add skip button
        skipButton = UIBarButtonItem(title: UserDefaults.standard.string(forKey: "btn_skip") ?? "Skip", style:.plain, target: self, action: #selector(self.skipButtonPressed(_:)))
        
        let signup_step = UserDefaults.standard.string(forKey: "signup_step")
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        
        if ( signup_step == "2" && payment_intigration_phase == "0" ) || ( signup_step == "2" && payment_intigration_phase == "1" ){
            navigationItem.setRightBarButton(skipButton, animated: false)
        }
        
        self.title = UserDefaults.standard.string(forKey: "planpage_title") ?? "Select Your Plan"
        self.planTableView.dataSource = self
        self.planTableView.delegate = self
        self.planTableView.register(UINib(nibName: "PlanCells", bundle: nil), forCellReuseIdentifier: "PlanCells")
        // self.planTableView.register(UINib(nibName: "VoucherCell", bundle: nil), forCellReuseIdentifier: "VoucherCell")
        
        self.planTableView.register(UINib(nibName: "MenusTableViewCellHeader", bundle: nil), forCellReuseIdentifier: "MenusTableViewCellHeader")
        self.planTableView.register(UINib(nibName: "PaymentFooterCellTableViewCell", bundle: nil), forCellReuseIdentifier: "PaymentFooterCellTableViewCell")
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
       self.restoreBtn.setTitleColor(UIColor.buttonColor(), for: .normal)
       self.buyNowButton.backgroundColor = UIColor.buttonColor()
       self.buyNowButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
       self.buyNowButton.setTitle(UserDefaults.standard.string(forKey: "buy_now") ?? "Buy now", for: .normal)
       self.buyNowButton.titleLabel?.font = UIFont.btnTitleLabel()
       self.buyNowButton.addTarget(self, action: #selector(self.buynowAction), for: .touchUpInside)
       
        self.restoreBtn.setTitle("Already Purchase? Restore", for: .normal)
        self.restoreBtn.addTarget(self, action: #selector(alreadyPurchasedClick), for: .touchUpInside)
        
        self.appD.options = SubscriptionService.shared.options ?? [Subscription]()
        print("externalIds: ", SubscriptionService.shared.externalIds)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleOptionsLoaded(notification:)),
                                               name: SubscriptionService.optionsLoadedNotification,
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handlePurchaseSuccessfull(notification:)),
                                               name: SubscriptionService.purchaseSuccessfulNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                                      selector: #selector(handlePurchaseFailed(notification:)),
                                                      name: SubscriptionService.purchaseFailedNotification,
                                                      object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(handleRestoreSuccessfull(notification:)),
                                               name: SubscriptionService.restoreSuccessfulNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(handleRestoreFalied(notification:)),
                                               name: SubscriptionService.restoreFaliedfulNotification,
                                               object: nil)
        
        //MARK: - This is used to check if user is subscribe or not
        
         self.setUpPlans()
        
        for i in 0..<self.appD.subscribedPPVPlans.count{
            let intIndex = i // where intIndex < myDictionary.count
            let index = self.appD.subscribedPPVPlans.index(self.appD.subscribedPPVPlans.startIndex, offsetBy: intIndex)
            categoryArr.append(self.appD.subscribedPPVPlans.keys[index])
            print(self.appD.subscribedPPVPlans.keys[index])
        }
        //
        
       // self.setUpPickerView()
        
    }
        
//        self.subscriptionDetailsText.textColor = .textColor()
//        self.subscriptionDetailsText.text = UserDefaults.standard.string(forKey: "subscription_details_text") ?? "Subscriptions will automatically renew unless canceled within 24-hours before the end of the current period. You can cancel anytime with your iTunes account settings. Any unused portion of a free trial will be forfeited if you purchase a subscription. For more information, see our below link."
        
    func setUpPickerView(){
        let pickerView = UIPickerView()
        addButtonOnPicker()
        pickerView.delegate = self
        pickerView.dataSource = self
        self.headerView.ppvCategoryTitle.inputView = pickerView
    }
    
    @objc func ppvCategorySelected(_ dp: Any) {
        ppvCatData = self.appD.subscribedPPVPlans.filter{$0.key == ppvCategoryTF.text}
        self.headerView.ppvCategoryTitle.text = "muvi"
        self.planTableView.reloadData()
       // self.headerView.ppvCategoryTitle.text = "muvi"
    }
    
    func addButtonOnPicker() {
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        let space = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "OK", style: .done, target: self, action: #selector(onClickDoneButton))
        doneButton.tintColor = .black
        let cancelButton = UIBarButtonItem(title: UserDefaults.standard.string(forKey: "btn_cancel") ?? "Cancel", style: .plain, target: self, action: #selector(onClickCancelButton))
        cancelButton.tintColor = .black
        toolBar.setItems([cancelButton, space, doneButton ], animated: true)
        toolBar.isUserInteractionEnabled = true
        toolBar.sizeToFit()
        self.headerView.ppvCategoryTitle.inputAccessoryView = toolBar
    }
    
    @objc func onClickDoneButton() {
        self.previousSelectedIndex = selectedPickerIndex
        let index = self.ppvPlanDict.index(self.ppvPlanDict.startIndex, offsetBy: selectedPickerIndex)
    
        if self.ppvPlanDict.values[index].count > 0 {
            self.ppvPlanDict.values[index][0].isSelected = true
        }
       
        self.headerView.ppvCategoryTitle.text = self.ppvPlanDict.keys[index]
        self.ppvCategoryTitle = self.ppvPlanDict.keys[index]
        self.appD.selectedPlan = self.ppvPlanDict.values[index][0].title
        self.appD.selectedPlanID = self.ppvPlanDict.values[index][0].outSourcePlanId
        self.selectedPlanID = self.ppvPlanDict.values[index][0].externalProductId
        self.appD.pricingId = self.ppvPlanDict.values[index][0].pricing_id
        self.appD.selectedPricingUuid = self.ppvPlanDict.values[index][0].pricing_id
        self.appD.planID = self.ppvPlanDict.values[index][0].id
        
        self.planTableView.reloadData()
        self.view.endEditing(true)
    }
    
    @objc func onClickCancelButton() {
        self.selectedPickerIndex = self.previousSelectedIndex
        self.planTableView.reloadData()
        self.view.endEditing(true)
    }
    
    fileprivate func setUpPlans() {

        if self.appD.subscriptionPlans.count > 0 && UserDefaults.standard.string(forKey: "subscribed") == "false" {
            self.appD.subscriptionPlans[0].isSelected = true
            self.appD.selectedPlan = self.appD.subscriptionPlans[0].name ?? ""
           // self.selectedPlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
            self.selectedPlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
            self.appD.selectedPlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
            self.appD.currencyID = self.appD.subscriptionPlans[0].currency_id ?? ""
            self.selectedIndex = 0
            self.appD.selectPaymentType = "Subscription"
            self.appD.selectedPricingUuid = self.appD.subscriptionPlans[0].subscriptionPricingUuid ?? ""
            
            if self.appD.subscribedPPVPlans.count > 0 {
                let subInd = self.appD.subscribedPPVPlans.index(self.appD.subscribedPPVPlans.startIndex, offsetBy: 0)
                self.ppvCategoryTitle = self.appD.subscribedPPVPlans.keys[subInd]
                subDict = self.appD.subscribedPPVPlans.filter{$0.key == self.ppvCategoryTitle}
            } else if self.appD.unsubscribedPPVPlans.count > 0 {
                let subInd = self.appD.unsubscribedPPVPlans.index(self.appD.unsubscribedPPVPlans.startIndex, offsetBy: 0)
                self.ppvCategoryTitle = self.appD.unsubscribedPPVPlans.keys[subInd]
                unsubDict = self.appD.unsubscribedPPVPlans.filter{$0.key == self.ppvCategoryTitle}
            }
        }
        else if self.appD.subscribedPPVPlans.count > 0 && UserDefaults.standard.string(forKey: "subscribed") == "true"  {
            let subInd = self.appD.subscribedPPVPlans.index(self.appD.subscribedPPVPlans.startIndex, offsetBy: 0)
            self.ppvCategoryTitle = self.appD.subscribedPPVPlans.keys[subInd]
            self.appD.subscribedPPVPlans.values[subInd][0].isSelected = true
            self.appD.selectedPlan = self.appD.subscribedPPVPlans.values[subInd][0].title
            self.selectedPlanID = self.appD.subscribedPPVPlans.values[subInd][0].externalProductId
            self.appD.selectedPlanID = self.appD.subscribedPPVPlans.values[subInd][0].outSourcePlanId
            self.appD.planID = self.appD.subscribedPPVPlans.values[subInd][0].id
            self.appD.currencyID = self.appD.subscribedPPVPlans.values[subInd][0].currency_id
            self.appD.pricingId = self.appD.subscribedPPVPlans.values[subInd][0].pricing_id
            self.appD.selectedPricingUuid = self.appD.subscribedPPVPlans.values[subInd][0].pricing_id
            self.appD.selectedContentUUID = self.appD.multipartUUIDDict[0] ?? ""
            
            if !self.isMultipartContent {
                self.appD.selectedContentUUID = self.singlePartUUID ?? ""
            }
            
            self.selectedIndex = 1
            self.appD.selectPaymentType = "PPV"
            subDict = self.appD.subscribedPPVPlans.filter{$0.key == self.ppvCategoryTitle}
            
            print(self.appD.subscribedPPVPlans)
        }
        else if self.appD.unsubscribedPPVPlans.count > 0 {
            let subInd = self.appD.unsubscribedPPVPlans.index(self.appD.unsubscribedPPVPlans.startIndex, offsetBy: 0)
            self.ppvCategoryTitle = self.appD.unsubscribedPPVPlans.keys[subInd]
            self.appD.unsubscribedPPVPlans.values[subInd][0].isSelected = true
            self.appD.selectedPlan = self.appD.unsubscribedPPVPlans.values[subInd][0].title
            self.selectedPlanID = self.appD.unsubscribedPPVPlans.values[subInd][0].externalProductId
            self.appD.selectedPlanID = self.appD.unsubscribedPPVPlans.values[subInd][0].outSourcePlanId
            self.appD.planID = self.appD.unsubscribedPPVPlans.values[subInd][0].id
            self.appD.currencyID = self.appD.unsubscribedPPVPlans.values[subInd][0].currency_id
            self.appD.pricingId = self.appD.unsubscribedPPVPlans.values[subInd][0].pricing_id
            self.appD.selectedPricingUuid = self.appD.unsubscribedPPVPlans.values[subInd][0].pricing_id
            self.appD.selectedContentUUID = self.appD.multipartUUIDDict[0]!
            
            if !self.isMultipartContent {
                self.appD.selectedContentUUID = self.singlePartUUID ?? ""
            }
            
            self.selectedIndex = 1
            self.appD.selectPaymentType = "PPV"
            unsubDict = self.appD.unsubscribedPPVPlans.filter{$0.key == self.ppvCategoryTitle}
            print(self.appD.unsubscribedPPVPlans)
           
        }
        if page == "guestUser" || page == "afterClickDownload"{
            self.selectedIndex = 1
        }
    }
    
    
    @objc func alreadyPurchasedClick(_ sender: UIButton) {
        self.appD.restoreClick = "Payment"
        activityIndicator.startAnimating()
        SubscriptionService.shared.restorePurchases()
    }
    
    
    @objc func skipButtonPressed(_ sender:AnyObject)
    {
        self.appD.subscriptionPlans.filter {$0.isSelected == true}.first?.isSelected = false
//        self.appD.unsubscribedPPVPlans.filter {$0.isSelected == true}.first?.isSelected = false
//        self.appD.subscribedPPVPlans.filter {$0.isSelected == true}.first?.isSelected = false
//
        if self.page == "fromSplash" || self.pages == "fromSignin" || self.pages == "FromSignUp"{
            
            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
            let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
            let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
            let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
            //slideMenuController.automaticallyAdjustsScrollViewInsets = true
           // slideMenuController.modalPresentationStyle = .fullScreen
            //self.present(slideMenuController, animated: false, completion: nil)
            self.appD.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
            self.appD.window?.rootViewController = slideMenuController
            self.appD.window?.makeKeyAndVisible()
            
        }
        else{
            self.dismiss(animated:true , completion: nil)
        }
    }
    
    func didFindWeaponOfMassDestruction(found: Bool, index:Int) {
        // Handle the received data here
        if found{
             activityIndicator?.startAnimating()
            let option = self.appD.options[index]
            SubscriptionService.shared.purchase(subscription: option)
            
        }else{
            
        }
    }
    
    
    @objc func backBtn(_ sender: Any){
        
        self.appD.subscriptionPlans.filter {$0.isSelected == true}.first?.isSelected = false
//        self.appD.unsubscribedPPVPlans.filter {$0.isSelected == true}.first?.isSelected = false
//        self.appD.subscribedPPVPlans.filter {$0.isSelected == true}.first?.isSelected = false
        
        if self.page == "fromSplash"{
            self.logOut()
        }
        else if self.page == "mainPage"{
            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
            let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
            let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
            let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
           //slideMenuController.automaticallyAdjustsScrollViewInsets = true
            // slideMenuController.modalPresentationStyle = .fullScreen
             //self.present(slideMenuController, animated: false, completion: nil)
             self.appD.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
            self.appD.window?.rootViewController = slideMenuController
             self.appD.window?.makeKeyAndVisible()
            
        }
        else{
            self.dismiss(animated: true, completion: nil)
        }
    }
    func logoutAction()
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        print("login_history:\(String(describing: login_history_id))")
        
        self.objectC.callLogOut(["authToken": self.appD.authToken,"login_history_id":login_history_id!], url: self.appD.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else{
                    let signup_step = UserDefaults.standard.string(forKey: "signup_step")
                    let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
                    
                    if ( signup_step == "1" && payment_intigration_phase == "0" ) || ( signup_step == "2" && payment_intigration_phase == "0" ){
                        
                        
                        Storage.clear(.caches)
                        self.appD.logout_value = true
                        UserDefaults.standard.removeObject(forKey: "Keylogin")
                        UserDefaults.standard.removeObject(forKey: "id")
                        UserDefaults.standard.removeObject(forKey: "registeredemail")
                        UserDefaults.standard.removeObject(forKey: "subscribed")
                        UserDefaults.standard.removeObject(forKey: "loginDate")
                        UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
                        UserDefaults.standard.removeObject(forKey: "AppleLoginSuccess")
                        //Apple SignOut
//                        KeychainItem.deleteUserIdentifierFromKeychain()
//                        KeychainItem.deleteemailIdFromKeychain()
//                        KeychainItem.deleteGivenNameFromKeychain()
//                        KeychainItem.deleteFamilyNameFromKeychain()
                        
                        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
                        UserDefaults.standard.removeObject(forKey: "sectionId")
                        UserDefaults.standard.removeObject(forKey: "sectionList")
                        UserDefaults.standard.removeObject(forKey: "totalContent")
                        
                        
                        UserDefaults.standard.synchronize()
                        NSLog("Removed Key")
                        
                        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                        // start from here now
                        
                        let mainViewController = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                        //mainViewController.mainArray = self.mainArray
                        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                        mainViewController.mainPageComing = "fromSplash"
                        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                        
                        // leftViewController. = nvc
                        
                        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                        self.appD.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                        self.appD.window?.rootViewController = slideMenuController
                        self.appD.window?.makeKeyAndVisible()
            
                    }
                }
                
            })
        }
        
    }
    
    func logOut(){
        let alert = UserDefaults.standard.string(forKey: "alert") ?? "Alert"
        let sign_out_warning = UserDefaults.standard.string(forKey: "payment_logout_msg") ?? "If you want to leave the app, have to logout first."
        let btncancel:String = UserDefaults.standard.string(forKey: "cancel") ?? "Cancel"
        let logout:String = UserDefaults.standard.string(forKey: "payment_logout_btn") ?? "Logout"
        
        
        
        
        let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
        
        //Create and add the Cancel action
        let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
            //Do some stuff
        }
        actionSheetController.addAction(cancelAction)
        
        let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
            
             var isInternetAvailable = false
        if #available(iOS 12.0, *) {
            isInternetAvailable = Reachability.isConnectedToNetwork()//NetworkCheck.sharedInstance().currentStatus == .satisfied ? true:false
        } else {
            isInternetAvailable = Reachability.isConnectedToNetwork()
        }
        if isInternetAvailable == true {
                
                self.logoutAction()
                
            }
        }
        
        actionSheetController.addAction(nextAction)
        
        self.present(actionSheetController, animated: true, completion: nil)
        
        
        
        return
    }
    
    /// This method is used to collapse or expand the options
    @objc func collapseExpandAction(sender: UIButton){
        let subInd = subDict.index(subDict.startIndex, offsetBy: 0)
        let unsubInd = unsubDict.index(unsubDict.startIndex, offsetBy: 0)
         
        if sender.tag == 0{
            self.appD.selectPaymentType = "Subscription"
            for index in 0..<self.appD.subscriptionPlans.count{
                if sender.tag == index{
                    self.appD.subscriptionPlans[index].isSelected = true
                    self.appD.selectedPlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
                    self.selectedPlanID = self.appD.subscriptionPlans[0].externalPlanId ?? ""
                    self.appD.selectedPricingUuid = self.appD.subscriptionPlans[0].subscriptionPricingUuid ?? ""
                }
                else{
                    self.appD.subscriptionPlans[index].isSelected = false
                }
            }
          
            if self.subDict.count > 0{
                for index in 0..<self.subDict.values[subInd].count{
                    self.subDict.values[subInd][index].isSelected = false
                }
            }
            if self.unsubDict.count > 0{
                for index in 0..<self.unsubDict.values[unsubInd].count{
                    self.unsubDict.values[unsubInd][index].isSelected = false
                }
            }
            
        }else if sender.tag == 1{
            self.appD.selectPaymentType = "PPV"
            for index in 0..<self.appD.subscriptionPlans.count{
                self.appD.subscriptionPlans[index].isSelected = false
            }
            if self.subDict.count > 0{
                for index in 0..<self.subDict.values[subInd].count{
                    self.subDict.values[subInd][index].isSelected = true
                    self.appD.selectedPlanID = self.subDict.values[subInd][0].outSourcePlanId
                    self.selectedPlanID = self.subDict.values[subInd][0].externalProductId
                    self.appD.planID = self.subDict.values[subInd][0].id
                    self.appD.selectedPricingUuid = self.subDict.values[subInd][0].pricing_id
                    
                    if self.appD.multipartUUIDDict[0] != nil {
                        self.appD.selectedContentUUID = self.appD.multipartUUIDDict[0]!
                    }
                    if !self.isMultipartContent {
                        self.appD.selectedContentUUID = self.singlePartUUID ?? ""
                    }
                    
                }
            }
            if self.unsubDict.count > 0{
                for index in 0..<self.unsubDict.values[unsubInd].count{
                    self.unsubDict.values[unsubInd][index].isSelected = true
                    self.appD.selectedPlanID = self.unsubDict.values[unsubInd][0].outSourcePlanId
                    self.selectedPlanID = self.unsubDict.values[unsubInd][0].externalProductId
                    self.appD.planID = self.unsubDict.values[unsubInd][0].id
                    self.appD.selectedPricingUuid = self.unsubDict.values[unsubInd][0].pricing_id
                   
                    if self.appD.multipartUUIDDict[0] != nil {
                        self.appD.selectedContentUUID = self.appD.multipartUUIDDict[0]!
                    }
                    if !self.isMultipartContent {
                        self.appD.selectedContentUUID = self.singlePartUUID ?? ""
                    }
                }
            }
            
        }
        
        self.selectedIndex = sender.tag
        self.planTableView.reloadData()
    }
    
    @objc func collapseCategoryAction(sender: UIButton){
        print("CategoryActionCalled")
//      /
                   
//        toolBar.barStyle = .default
//        toolBar.isTranslucent = true
//        let space = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
//        let doneButton = UIBarButtonItem(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "OK", style: .done, target: self, action: #selector(onClickDoneButton))
//        doneButton.tintColor = .black
//        let cancelButton = UIBarButtonItem(title: UserDefaults.standard.string(forKey: "btn_cancel") ?? "Cancel", style: .plain, target: self, action: #selector(onClickCancelButton))
//        cancelButton.tintColor = .black
//        toolBar.setItems([cancelButton, space, doneButton ], animated: true)
//        toolBar.isUserInteractionEnabled = true
//        toolBar.sizeToFit()
//        self.view.addSubview(toolBar)
    }
    
    @objc func showPlaninfo(sender: UIButton){
        let alert = UIAlertController(title: "Plan Details", message: self.appD.subscriptionPlans[sender.tag].short_desc, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default, handler: { action in
            switch action.style{
            case .default, .cancel, .destructive: break
            @unknown default:
                fatalError()
            }}))
        self.present(alert, animated: true, completion: nil)
    }
    @objc func termsAction(){
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                           let destination = storyboard.instantiateViewController(withIdentifier: "PrivacyPolicy") as! PrivacyPolicy
                           destination.permalink = "terms-conditions"
                           destination.delegate = self
                           destination.modalTransitionStyle = .coverVertical
                           destination.modalPresentationStyle = .fullScreen
                           self.present(destination, animated: false, completion: nil)
    }
    @objc func privacyAction(){
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                           let destination = storyboard.instantiateViewController(withIdentifier: "PrivacyPolicy") as! PrivacyPolicy
                           destination.permalink = "privacy-policy"
                           destination.delegate = self
                           destination.modalTransitionStyle = .coverVertical
                           destination.modalPresentationStyle = .fullScreen
                           self.present(destination, animated: false, completion: nil)
        
    }

    @objc func buynowAction(){
        print("$$$$$ planId:  ", self.appD.planID)
        print("$$$$$ outSourcePlanId: ", self.appD.selectedPlanID, self.selectedPlanID)
        print("$$$$$ pricingId: ", self.appD.selectedPricingUuid)
        print("$$$$$ contentUuid: ", self.appD.selectedContentUUID)
        
        self.activityIndicator.startAnimating()
        self.planTableView.isUserInteractionEnabled = false
            
        if(self.selectedPlanID != ""){
            var isExternalIdFound = false
            
            print("Selected options :", self.appD.options)
            for index in 0..<self.appD.options.count{
                print("Selected plan id : \(self.appD.selectedPlanID) == Product id : \(self.appD.options[index].product.productIdentifier)")
                
                if self.appD.selectedPlanID == self.appD.options[index].product.productIdentifier {
                    isExternalIdFound = true
                    let option = self.appD.options[index]
                    SubscriptionService.shared.purchase(subscription: option)
                }
            }
            
            if isExternalIdFound == false {
                let alert = UIAlertController(title: "Alert", message: "Sorry! We are unable to process your payment. Please contact support or admin for next steps.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "OK", style: .default, handler: { action in
                    
                    switch action.style{
                        case .default, .cancel, .destructive:
                            self.activityIndicator.stopAnimating()
                            self.planTableView.isUserInteractionEnabled = true
                            break
                        @unknown default:
                            fatalError()
                    }
                }))
                self.present(alert, animated: true, completion: nil)
            }
        }
        
//        else if self.selectedPlanID == ""{
//            let alert = UIAlertController(title: "Alert", message: "The external id for the selected plan is missing.", preferredStyle: .alert)
//            alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "OK", style: .default, handler: { action in
//
//                switch action.style{
//                    case .default, .cancel, .destructive:
//                        self.activityIndicator.stopAnimating()
//                        self.planTableView.isUserInteractionEnabled = true
//                        break
//                    @unknown default:
//                        fatalError()
//                }
//            }))
//            self.present(alert, animated: true, completion: nil)
//        }
            
        else{
            self.activityIndicator.stopAnimating()
            
            if self.appD.selectedPlan != ""{
                let alert = UIAlertController(title: "Alert", message: "Sorry! We are unable to process your payment. Please contact support or admin for next steps.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "OK", style: .default, handler: { action in
                    
                    switch action.style{
                        case .default, .cancel, .destructive:
                            self.activityIndicator.stopAnimating()
                            self.planTableView.isUserInteractionEnabled = true
                            break
                        @unknown default:
                            fatalError()
                    }
                }))
                self.present(alert, animated: true, completion: nil)
            }
        }
    }
    
    @objc func handleOptionsLoaded(notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            self?.appD.options = SubscriptionService.shared.options!
        }
    }
    
    
    @objc func handleRestoreFalied(notification: Notification) {
        
        activityIndicator.stopAnimating()
        self.planTableView.isUserInteractionEnabled = true
        AlertUtility.init().showAlertDefault(vc: self, message: "There is no purchased plan to be restored.")
        
        
    }
    
    @objc func handleRestoreSuccessfull(notification: Notification) {
        
        activityIndicator.stopAnimating()
        self.planTableView.isUserInteractionEnabled = true
        UserDefaults.standard.set("true", forKey: "subscribed")
       //
         DispatchQueue.main.async { [weak self] in
            if self?.page == "fromSplash" ||  self?.page == "mainpage"{
            self?.page = ""
            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
            
            
            let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
            
            let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
            
            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
            
            
            
            let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
            //slideMenuController.automaticallyAdjustsScrollViewInsets = true
            // slideMenuController.modalPresentationStyle = .fullScreen
             //self.present(slideMenuController, animated: false, completion: nil)
                self?.appD.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                self?.appD.window?.rootViewController = slideMenuController
                self?.appD.window?.makeKeyAndVisible()
        }
            else{
                AlertUtility.init().showAlertDefaultWithDismiss(vc: self!, message: "Your purchased plan has been restored successfully.")
            }
        }
        
    }
    
    @objc func handlePurchaseFailed(notification: Notification) {
        activityIndicator?.stopAnimating()
        self.planTableView.isUserInteractionEnabled = true
    }
    
    @objc func handlePurchaseSuccessfull(notification: Notification) {
        activityIndicator?.stopAnimating()
        self.planTableView.isUserInteractionEnabled = true
        if self.appD.selectPaymentType == "Subscription"{
            UserDefaults.standard.set("true", forKey: "subscribed")
        }
        
        self.appD.subscriptionPlans.filter {$0.isSelected == true}.first?.isSelected = false
        //        self.appD.unsubscribedPPVPlans.filter {$0.isSelected == true}.first?.isSelected = false
        //        self.appD.subscribedPPVPlans.filter {$0.isSelected == true}.first?.isSelected = false
        
        print("self?.appD.is_purchase", self.appD.is_purchase)
    
        DispatchQueue.main.async { [weak self] in
            if (self?.appD.is_purchase) ?? false{
                self?.appD.loginPlay = true
                self?.appD.loginPlaySingle = true
                self?.appD.loginPlayDetails = true
                self?.appD.is_purchase = false
                if self?.page == "fromSplash" ||  self?.page == "mainpage"{
                    self?.page = ""
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    
                    
                    let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                    
                    let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                    
                    let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                    
                    
                    
                    let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                    //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                    // slideMenuController.modalPresentationStyle = .fullScreen
                    //self.present(slideMenuController, animated: false, completion: nil)
                    self?.appD.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                    self?.appD.window?.rootViewController = slideMenuController
                    self?.appD.window?.makeKeyAndVisible()
                }
                else if self?.page == "guestUser" {
                    self?.showAlertForSuccessPayment()
                }
                else if self?.page == "afterClickDownload"{
                    self?.appD.fromPaymentPage = true
                    self?.showAlertForSuccessDownload()
                }
                else{
                    self?.appD.topViewController()?.dismiss(animated:false , completion: nil)
                }
            }
        }
    }
    
    func showAlertForSuccessPayment(){
        var payment_success = "Thank you for your purchase!"
        var payment_msg = "You will receive an email with the download link of the purchased content."
        var playnow_msg = "To continue playing on the app click on the Play Now button"
        var play = "Play Now"
        if let con = UserDefaults.standard.string(forKey:"guestuser_downloadlink_msg")
        {
            payment_msg = con
        }
        if let con = UserDefaults.standard.string(forKey:"playnow_btn_text")
        {
            playnow_msg = con
        }
        if let con = UserDefaults.standard.string(forKey:"guestuser_purchase_sucess")
        {
            payment_success = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"play")
        {
            play = con
        }
        
        let alertController = UIAlertController(title: payment_success, message: payment_msg + playnow_msg , preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: play, style:.cancel) {
            UIAlertAction in
            self.dismiss(animated: false, completion: {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "playContent"), object: nil)
            })
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    func showAlertForSuccessDownload(){
        var payment_success = "Thank you for your Payment"
        var payment_msg = "You will receive an emial with download link of the purchased content"
        _ = "To continue playing on the app click on the Play Now button"
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"payment_msg")
        {
            payment_msg = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"payment_success")
        {
            payment_success = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"OK")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: payment_success, message: payment_msg  , preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            
            self.dismiss(animated:false , completion: nil)
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    var planId = ""
    /// sendReiptData : send and receipt with parameter
    ///
    /// - Parameters:
    ///   - data: Data
    ///   - completion: UploadReceiptCompletionNew
    public func sendRestoredReiptData(receipt data: Data, completion: @escaping UploadReceiptCompletionNew){
        self.appD.restoreClick = ""
//        if(self.appD.planId_array.count == 0){
//            return
//        }
        
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        //self.appd.planId_array[self.appd.externalId.indexes(of: "A")]
        
        
        var planListModel = PlanListModel()
        for index:Int in 0 ..< self.appD.subscriptionPlans.count{
           
//            if(self.appD.subscriptionPlans[index].externalProductId == self.appD.restoreProduct){
//                planListModel = self.appD.subscriptionPlans[index]
//
//            }
            
            
            if(self.appD.subscriptionPlans[index].externalPlanId == self.appD.restoreProduct){
                planListModel = self.appD.subscriptionPlans[index]
                
            }
            
        }
        //self.planId = planListModel.subscriptionPlanUuid ?? "" self.appD.subscriptionPlans[self.appD.check_index].subscriptionPlanUuid ?? ""
//        //self.appD.planId_array[self.appD.check_index]
//        self.selectedPlanID = self.appD.subscriptionPlans[self.appD.check_index].externalProductId ?? ""
        UserDefaults.standard.set(data.base64EncodedString(), forKey: "SourceID")
        //========
        let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token", planId: planListModel.subscriptionPlanUuid ?? "", deviceType: "3", outSourceUserId: data.base64EncodedString(), outSourcePlanId: planListModel.externalPlanId ?? "",pricingId: self.appD.selectedPricingUuid,monetizationType: "1",contentUuid: "", externalPlanUuid: planListModel.externalPlanId ?? "", activePlanUuid: "", activePlanPricingUuid: "")

        ApiGateway.shared.setSubscriptionActivation(input: setSubscriptionActivationInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    if output.code == 200{
                        UserDefaults.standard.set("true", forKey: "subscribed")
                        completion(.succ(("Success", "")))
                    }
                    self.activityIndicator?.stopAnimating()
                } else {
                    self.activityIndicator?.stopAnimating()
                    completion(.fail(("Fail", "")))
                }
            }
        }
    }
        //========
//        //var check_index = self.appD.externalId.indexes(of: self.appD.restoreProduct)
//        //print(check_index)
//        let parameters: Parameters =  ["authToken": self.appD.authToken, "email": registeredemail!, "plan_id": planListModel.unique_id, "device_type": "3","out_source_user_id":data.base64EncodedString(),"out_source_plan_id":planListModel.externalProductId,"amount":planListModel.price]
//
//
//        Alamofire.request(self.appD.appBaseUrl + "SetSubscriptionForOtherDevices", method: .post, parameters: parameters)
//
//            .responseJSON { response in
//                debugPrint(response)
//                //self.writeBBTokenFile()\
//                if let JSON = response.result.value {
//                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
//
//                    if dictionary["code"] as? Int == 200{
//                        UserDefaults.standard.set("true", forKey: "subscribed")
//                        completion(.succ("Success"))
//
//                    }
//                    else{
//                        completion(.fail("Fail"))
//                    }
//
//                }
//
//        }
//
//    }
    
    //Send purchased receipt
    public func sendReceiptData(receipt data: Data, completion: @escaping UploadReceiptCompletionNew){
        
        //For subscription
        if self.appD.selectPaymentType == "Subscription"{
            if self.appD.check_index >= 0 {
                self.planId = self.appD.subscriptionPlans[self.appD.check_index].subscriptionPlanUuid ?? ""
                self.selectedPlanID = self.appD.subscriptionPlans[self.appD.check_index].externalPlanId ?? ""
            }

            let defaults = UserDefaults.standard
            UserDefaults.standard.set(data.base64EncodedString(), forKey: "SourceID")
            
            let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token", planId: self.planId, deviceType: "3", outSourceUserId: data.base64EncodedString(), outSourcePlanId: self.selectedPlanID,pricingId: self.appD.selectedPricingUuid,monetizationType: "1",contentUuid: "", externalPlanUuid: self.selectedPlanID, activePlanUuid: "", activePlanPricingUuid: "")
            
            ApiGateway.shared.setSubscriptionActivation(input: setSubscriptionActivationInput) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        
                        if output.code == 200{
                            UserDefaults.standard.set("true", forKey: "subscribed")
                            completion(.succ(("Success", "")))
                            
                        }
                    } else {
                        
                        self.view.makeToast(message: "Payment Failed!",duration: 5.0,
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                        
                        completion(.fail(("Fail", "")))
                    }
                }
            }
        }
        
        //For PPV
        else if self.appD.selectPaymentType == "PPV"{
            let defaults = UserDefaults.standard
            var user_id = ""
            var is_a_guestuser = "0"
        
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil  {
                user_id = defaults.string(forKey: "UserIdForGuest") ?? ""
                is_a_guestuser = "1"
            }
            else{
                user_id = defaults.string(forKey: "id") ?? ""
                is_a_guestuser = "0"
            }
            
            if self.appD.selectedPlan.contains("Show"){
                self.appD.season_id = "0"
                self.appD.stream_unique_id = "0"
            }
            else if self.appD.selectedPlan.contains("Season") {
                self.appD.stream_unique_id = "0"
            }
            else if self.appD.selectedPlan.contains("Episode"){
            
            }
            else{
                self.appD.season_id = "0"
                self.appD.stream_unique_id = "0"
            }

            var selectedIDList = [String]()
            if !self.appD.selectedPlanID.isEmpty {
                if self.appD.selectedPlanID.contains("_") {
                    selectedIDList = self.appD.selectedPlanID.components(separatedBy: "_")
                }
            }
    
            let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token", planId:  self.appD.planID, deviceType: "3", outSourceUserId: data.base64EncodedString(), outSourcePlanId: self.appD.selectedPlanID,pricingId: self.appD.selectedPricingUuid,monetizationType: "2",contentUuid:self.appD.selectedContentUUID,externalPlanUuid: selectedIDList[0], activePlanUuid: "", activePlanPricingUuid: "")
            print("ppv setSubscription", setSubscriptionActivationInput)
            let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
            
            ApiGateway.shared.setSubscriptionActivation(input: setSubscriptionActivationInput) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if output.code == 200{
                            // UserDefaults.standard.set("true", forKey: "subscribed")
                            completion(.succ(("Success","")))
                        }
                
                    } else {
                        
                        self.view.makeToast(message: "Payment Failed!",duration: 5.0,
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                        
                        completion(.fail(("Fail","")))
                    }
                }
            }
        }
    }
}


extension PaymentViewController: UITableViewDataSource, UITableViewDelegate{
    func numberOfSections(in tableView: UITableView) -> Int {
        if selectedIndex == 1{
            return 4
        }
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
      //if self.selectedIndex == section{
            switch section{
            case 0:
                if page == "guestUser" || page == "afterClickDownload" || self.selectedIndex == 1 {
                    return 0
                }else if UserDefaults.standard.string(forKey: "subscribed") == "false"{
                    return self.appD.subscriptionPlans.count
                } else{
                return 0
                }
            case 1:
                return 0
            case 2:
                if page == "guestUser" || page == "afterClickDownload"{
                    return 0
                }
                return (self.appD.subscriptionPlans.count + 1 > 0 && self.appD.subscribedPPVPlans.count > 0) ?  self.appD.subscribedPPVPlans.values.first?.count ?? 0 : 0
            case 3:
                return (UserDefaults.standard.string(forKey: "subscribed") == "false") ? self.appD.unsubscribedPPVPlans.values.first?.count ?? 0 : 0
                
            default:
                return 0
            }

    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 && self.appD.subscriptionPlans.count>0{
            let cell: PlanCells = tableView.dequeueReusableCell(withIdentifier: "PlanCells", for: indexPath) as! PlanCells
//            cell.backgroundColor = UIColor.episodeCardColor()
//            cell.contentView.backgroundColor = UIColor.episodeCardColor()
            cell.priceSymbol.text = self.appD.subscriptionPlans[indexPath.row].currencySymbol
            cell.priceValue.text = "\((self.appD.subscriptionPlans[indexPath.row].subscriptionPlanPrice)!)"
            appD.pricingId = self.appD.subscriptionPlans[indexPath.row].subscriptionPricingUuid ?? ""
           
            //let freeTrialLabel = (Int(self.appD.subscriptionPlans[indexPath.row].trial_period ?? "") ?? 0) > 0 ? "\(self.appD.subscriptionPlans[indexPath.row].trial_period) \(self.appD.subscriptionPlans[indexPath.row].trial_recurrence) \(UserDefaults.standard.string(forKey: "free_trial") ?? "Free Trial")" : (UserDefaults.standard.string(forKey: "no_free_trial_text") ?? "No Free Trial")
            
            var freeTrialLabel = ""
            let planFreeTrialInterval = self.appD.subscriptionPlans[indexPath.row].planFreeTrialInterval ?? 0
            let planFreeTrialUnit = self.appD.subscriptionPlans[indexPath.row].planFreeTrialUnit ?? ""
            
            if planFreeTrialInterval != 0 && !planFreeTrialUnit.isEmpty {
                freeTrialLabel = "\(planFreeTrialInterval) \(planFreeTrialUnit) (s) Free Trial"
            }
            else {
                freeTrialLabel = "No Free Trial"
            }
            
            let planDuration = "\((self.appD.subscriptionPlans[indexPath.row].planInterval)!)" + " " + String(self.appD.subscriptionPlans[indexPath.row].planIntervalUnit!)
            cell.planDuration.text = freeTrialLabel == "" ? planDuration : planDuration + " " + "|" + " " + freeTrialLabel
            cell.planName.text = self.appD.subscriptionPlans[indexPath.row].name
            cell.selectUnSelectImage.image = self.appD.subscriptionPlans[indexPath.row].isSelected ?? false ? UIImage.fontAwesomeIcon(name: .dotCircleO, textColor: UIColor.buttonColor(), size: CGSize(width: 30, height: 30)) : UIImage.fontAwesomeIcon(name: .circleO, textColor: UIColor.hintcolor(), size: CGSize(width: 30, height: 30))
            cell.planInfoButton.tag = indexPath.row
            cell.planInfoButton.addTarget(self, action: #selector(self.showPlaninfo(sender:)), for: .touchUpInside)
            
            cell.planName.textColor = UIColor.textColor()
            cell.priceValue.textColor = UIColor.white
            cell.priceSymbol.textColor = UIColor.white
            cell.isUserInteractionEnabled = true
            cell.planDuration.isHidden = false
            cell.freeTrialLabel.isHidden = false
            cell.planInfoButton.isHidden = false
            return cell
        }
        else if indexPath.section == 1 {
            let cell = UITableViewCell()
            return cell
        }
        else if indexPath.section == 2{
            let cell: PlanCells = tableView.dequeueReusableCell(withIdentifier: "PlanCells", for: indexPath) as! PlanCells
            //cell.backgroundColor = UIColor.episodeCardColor()
            //cell.contentView.backgroundColor = UIColor.episodeCardColor()
            cell.planDuration.isHidden = true
            cell.freeTrialLabel.isHidden = true
            subDict = self.appD.subscribedPPVPlans.filter{$0.key == self.ppvCategoryTitle}
            let index = subDict.index(subDict.startIndex, offsetBy: 0)
            cell.priceSymbol.text = subDict.values[index][indexPath.row].currency_symbol
            cell.priceValue.text = subDict.values[index][indexPath.row].price_for_content
            cell.planName.text = self.isMultipartContent ? subDict.values[index][indexPath.row].title : self.contentName
            
            if initialload {
                if indexPath.row == 0 {
                    subDict.values[index][0].isSelected = true
                }
                else {
                    subDict.values[index][indexPath.row].isSelected = false
                }
            }
            
            cell.selectUnSelectImage.image = subDict.values[index][indexPath.row].isSelected ? UIImage.fontAwesomeIcon(name: .dotCircleO, textColor: UIColor.buttonColor(), size: CGSize(width: 30, height: 30)) : UIImage.fontAwesomeIcon(name: .circleO, textColor: UIColor.hintcolor(), size: CGSize(width: 30, height: 30))
            cell.planInfoButton.isHidden = true
            
            if UserDefaults.standard.string(forKey: "subscribed") == "false"{
                cell.isUserInteractionEnabled = false
                cell.planName.textColor = UIColor.gray
                cell.priceValue.textColor = UIColor.gray
                cell.priceSymbol.textColor = UIColor.gray
            }
            else{
                cell.planName.textColor = UIColor.textColor()
                cell.priceValue.textColor = UIColor.white
                cell.priceSymbol.textColor = UIColor.white
                cell.isUserInteractionEnabled = true
            }
            return cell
        }
        else if indexPath.section == 3{
            let cell: PlanCells = tableView.dequeueReusableCell(withIdentifier: "PlanCells", for: indexPath) as! PlanCells
            //cell.backgroundColor = UIColor.episodeCardColor()
            //cell.contentView.backgroundColor = UIColor.episodeCardColor()
            cell.planDuration.isHidden = true
            cell.freeTrialLabel.isHidden = true
            unsubDict = self.appD.unsubscribedPPVPlans.filter{$0.key == self.ppvCategoryTitle}
            print(unsubDict)
            let index = unsubDict.index(unsubDict.startIndex, offsetBy: 0)
            
            
            cell.priceSymbol.text = unsubDict.values[index][indexPath.row].currency_symbol
            cell.priceValue.text = unsubDict.values[index][indexPath.row].price_for_content
            cell.planName.text = self.isMultipartContent ? unsubDict.values[index][indexPath.row].title : self.contentName
            
            if initialload {
                if indexPath.row == 0 {
                    unsubDict.values[index][0].isSelected = true
                }
                else {
                    unsubDict.values[index][indexPath.row].isSelected = false
                }
            }
            
            cell.selectUnSelectImage.image = unsubDict.values[index][indexPath.row].isSelected ? UIImage.fontAwesomeIcon(name: .dotCircleO, textColor: UIColor.buttonColor(), size: CGSize(width: 30, height: 30)) : UIImage.fontAwesomeIcon(name: .circleO, textColor: UIColor.hintcolor(), size: CGSize(width: 30, height: 30))
            cell.planInfoButton.isHidden = true
            
            if UserDefaults.standard.string(forKey: "subscribed") == "true"{
                cell.isUserInteractionEnabled = false
                cell.planName.textColor = UIColor.gray
                cell.priceValue.textColor = UIColor.gray
                cell.priceSymbol.textColor = UIColor.gray
            }
            else{
                cell.planName.textColor = UIColor.textColor()
                cell.priceValue.textColor = UIColor.white
                cell.priceSymbol.textColor = UIColor.white
                cell.isUserInteractionEnabled = true
            }
            return cell
        }
        else{
            let cell = UITableViewCell()
            return cell
        }
        
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath.section {
        case 0:
            return self.appD.subscriptionPlans.count > 0 ? 60 : 0
        case 1:
            return 0
        case 2:
            return UserDefaults.standard.string(forKey: "subscribed") == "true" ? (self.appD.subscribedPPVPlans.count > 0 ? 50 : 0) :0
           // return self.appD.subscribedPPVPlans.count > 0 ? 50 : 0
        case 3:
            return self.appD.unsubscribedPPVPlans.count > 0 ? 50 : 0
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let subInd = subDict.index(subDict.startIndex, offsetBy: 0)
        let unsubInd = unsubDict.index(unsubDict.startIndex, offsetBy: 0)
        
        if indexPath.section == 0{
            for index in 0..<self.appD.subscriptionPlans.count{
                print("\(indexPath.row) == \(index)")
                
                if indexPath.row == index{
                    self.appD.selectPaymentType = "Subscription"
                    self.appD.subscriptionPlans[index].isSelected = true
                    self.appD.selectedPlan = self.appD.subscriptionPlans[index].name ?? ""
                    self.selectedPlanID = self.appD.subscriptionPlans[index].externalPlanId ?? ""
                    self.appD.selectedPlanID = self.appD.subscriptionPlans[index].externalPlanId ?? ""
                    self.appD.currencyID = self.appD.subscriptionPlans[index].currency_id ?? ""
                    self.appD.check_index = index
                    self.appD.selectedPricingUuid = self.appD.subscriptionPlans[index].subscriptionPricingUuid ?? ""
                    print("Selected subscription external id ::", self.selectedPlanID)
                }
                else{
                    self.appD.subscriptionPlans[index].isSelected = false
                }
            }
          
            if self.subDict.count > 0{
                for index in 0..<self.subDict.values[subInd].count{
                    self.subDict.values[subInd][index].isSelected = false
                }
            }
            
            if self.unsubDict.count > 0{
                for index in 0..<self.unsubDict.values[unsubInd].count{
                    self.unsubDict.values[unsubInd][index].isSelected = false
                }
            }
        }
        
        else if indexPath.section == 2{
            initialload = false
            
            if UserDefaults.standard.string(forKey: "subscribed") == "true"{
                for index in 0..<self.appD.subscriptionPlans.count{
                    self.appD.subscriptionPlans[index].isSelected = false
                }

                for index in 0..<self.subDict.values[subInd].count{
                    print("\(indexPath.row) == \(index)")
                    if indexPath.row == index{
                        self.appD.selectPaymentType = "PPV"
                        self.subDict.values[subInd][index].isSelected = true
                        self.appD.selectedPlan = self.subDict.values[subInd][index].title
                        self.appD.pricingId = self.subDict.values[subInd][index].pricing_id
                        self.appD.selectedPricingUuid = self.subDict.values[subInd][index].pricing_id
                        self.appD.planID = self.subDict.values[subInd][index].id
                        self.appD.selectedPlanID = self.subDict.values[subInd][index].outSourcePlanId
                        self.selectedPlanID = self.subDict.values[subInd][index].externalProductId
                        self.appD.currencyID = self.subDict.values[subInd][index].currency_id
                        self.appD.selectedContentUUID = self.appD.multipartUUIDDict[index]!
                        
                        print("Selected subscribed ppv plan type ::", self.appD.selectedContentUUID)
                        print("Selected subscribed ppv plan id ::", self.selectedPlanID, self.appD.selectedPlanID)
                    }
                    else{
                        self.subDict.values[subInd][index].isSelected = false
                    }
                }
            }
        }
        
        else if indexPath.section == 3{
            initialload = false
            
            for index in 0..<self.appD.subscriptionPlans.count{
                self.appD.subscriptionPlans[index].isSelected = false
            }

            for index in 0..<self.unsubDict.values[unsubInd].count{
                print("\(indexPath.row) == \(index)")
                if indexPath.row == index{
                    self.appD.selectPaymentType = "PPV"
                    self.unsubDict.values[unsubInd][index].isSelected = true
                    self.appD.selectedPlan = self.unsubDict.values[unsubInd][index].title
                    self.appD.pricingId = self.unsubDict.values[unsubInd][index].pricing_id
                    self.appD.selectedPricingUuid = self.unsubDict.values[unsubInd][index].pricing_id
                    self.appD.planID = self.unsubDict.values[unsubInd][index].id
                    self.appD.selectedPlanID = self.unsubDict.values[unsubInd][index].outSourcePlanId
                    self.selectedPlanID = self.unsubDict.values[unsubInd][index].externalProductId
                    self.appD.currencyID = self.unsubDict.values[unsubInd][index].currency_id
                    self.appD.selectedContentUUID = self.appD.multipartUUIDDict[index]!
                    print("Selected unsubscribed ppv plan type ::", self.appD.selectedContentUUID)
                    print("Selected unsubscribed ppv plan id ::", self.selectedPlanID, self.appD.selectedPlanID)
                }
                else{
                    self.unsubDict.values[unsubInd][index].isSelected = false
                }
            }
        }
        
        self.planTableView.reloadData()
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        switch section {
        case 0:
            if page == "guestUser" || page == "afterClickDownload"{
                return 0
            }
            return UserDefaults.standard.string(forKey: "subscribed") == "false" ? self.appD.subscriptionPlans.count > 0 ? 50 : 0 : 0
        case 1:
            return ((self.appD.subscribedPPVPlans.count > 0 || self.appD.unsubscribedPPVPlans.count > 0) && page != "banner") ? (self.selectedIndex == 1 ? 110: 50) : 0
        case 2:
            if page == "guestUser" || page == "afterClickDownload"{
                return 0
            }
            return UserDefaults.standard.string(forKey: "subscribed") == "true" ? (self.appD.subscribedPPVPlans.count > 0 ? 50 : 0) :0
            
        case 3:
            if page == "guestUser" || page == "afterClickDownload"{
                return 50
            }
            //return self.appD.unsubscribedPPVPlans.count > 0 ? 50 : 0
            return UserDefaults.standard.string(forKey: "subscribed") == "false" ? self.appD.unsubscribedPPVPlans.count > 0 ? 50 : 0 :0
        default:
            return 0
        }
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        let headerView: MenusTableViewCellHeader = tableView.dequeueReusableCell(withIdentifier: "MenusTableViewCellHeader") as! MenusTableViewCellHeader
        headerView.backgroundColor = UIColor.appbackgroundColor()
        headerView.contentView.backgroundColor = UIColor.clear
        headerView.label1.backgroundColor = UIColor.appbackgroundColor()
        headerView.label1.setTitleColor(UIColor.textColor(), for: .normal)
        headerView.images1.backgroundColor = UIColor.buttonColor()
        headerView.btnforView.backgroundColor = UIColor.clear
        headerView.backgroundColor = UIColor.appbackgroundColor()
        headerView.myView1.backgroundColor = UIColor.appbackgroundColor()
        headerView.label1.setTitleColor(UIColor.textColor(),for: .normal)
        headerView.label1.setTitleColor(UIColor.textColor(),for: .selected)
        headerView.label1.titleLabel?.font = UIFont.lblNormal().withSize(18)
        headerView.btnExpandable.tag = section
        headerView.label1.tag = section
        headerView.btnExpandable.isSelected = (self.selectedIndex == section)
       
        self.headerView = headerView
        self.headerView.ppvCategoryTitle.isMultipleTouchEnabled = false
        self.headerView.ppvCategoryTitle.tintColor = .clear
        
        let ppvSubTitle = "   " + (UserDefaults.standard.string(forKey: "with_subscription_text") ?? "With Subscription")
        let ppvUnsubTitle = "   " + (UserDefaults.standard.string(forKey: "without_subscription_text") ?? "Without Subscription")
       
        self.headerView.label1.titleLabel?.text = ""
        headerView.label1.titleLabel?.text = ""
        
        switch section {
        case 0:
            headerView.label1.setTitle(UserDefaults.standard.string(forKey: "subscription") ?? "Subscription", for: .normal)
            headerView.ppvCategoryView.isHidden = true
            headerView.btnExpandable.addTarget(self, action: #selector(self.collapseExpandAction(sender:)), for: .touchUpInside)
            headerView.label1.addTarget(self, action: #selector(self.collapseExpandAction(sender:)), for: .touchUpInside)
            break;
        case 1:
            setUpPickerView()
            headerView.label1.setTitle(UserDefaults.standard.string(forKey: "pay_per_view_text") ?? "Pay Per View", for: .normal)
            headerView.ppvCategoryView.isHidden = self.selectedIndex == 1 ? false : true
            headerView.ppvCategoryView.layer.borderColor = UIColor.buttonColor().cgColor
            headerView.ppvCategoryView.layer.borderWidth = 1.25
            headerView.ppvCategoryView.layer.cornerRadius = self.appD.cornerRadius
            headerView.ppvCategoryView.clipsToBounds = true
            ppvPlanDict = self.appD.subscribedPPVPlans.count > 0 ? self.appD.subscribedPPVPlans : self.appD.unsubscribedPPVPlans
            let index = ppvPlanDict.index(ppvPlanDict.startIndex, offsetBy: self.selectedPickerIndex)
            print(ppvPlanDict.keys[index])
            headerView.ppvCategoryTitle.text = ppvPlanDict.keys[index]
            self.ppvCategoryTitle = ppvPlanDict.keys[index]
            headerView.ppvCategoryTitle.textColor = UIColor.buttonColor()
            headerView.btnExpandable.addTarget(self, action: #selector(self.collapseExpandAction(sender:)), for: .touchUpInside)
            headerView.label1.addTarget(self, action: #selector(self.collapseExpandAction(sender:)), for: .touchUpInside)
            headerView.categoryExpandableBtn.addTarget(self, action: #selector(self.collapseCategoryAction(sender:)), for: .touchUpInside)
            break;
        case 2:
            initialload = true
            headerView.label1.setTitle(ppvSubTitle, for: .normal)
            headerView.ppvCategoryView.isHidden = true
            headerView.btnExpandable.isHidden = true
            break;
        case 3:
            initialload = true
            headerView.label1.setTitle(ppvUnsubTitle, for: .normal)
            headerView.ppvCategoryView.isHidden = true
            headerView.btnExpandable.isHidden = true
            break;
        default:
            break;
        }
        
        return headerView
    }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let headerView: PaymentFooterCellTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentFooterCellTableViewCell") as! PaymentFooterCellTableViewCell
        headerView.backgroundColor = UIColor.appbackgroundColor()
        headerView.contentView.backgroundColor = UIColor.clear
        let subscriptionDetails = UserDefaults.standard.string(forKey: "subscription_renew_warning_text") ?? "Subscriptions will automatically renew unless canceled within 24-hours before the end of the current period. You can cancel anytime with your iTunes account settings. Any unused portion of a free trial will be forfeited if you purchase a subscription."
        //for_more_information_text
           let moreInformationText = UserDefaults.standard.string(forKey: "for_more_information_text") ?? " For more information, see our below link."
           let ppvDetails = moreInformationText
        print(self.appD.subscriptionPlans.count, ppvPlanDict.count)
        
        if self.appD.subscriptionPlans.count > 0 || ppvPlanDict.count > 0 {
            headerView.subscriptionDetailsText.text = subscriptionDetails + moreInformationText
        }
        else {
            headerView.subscriptionDetailsText.text = ppvDetails
        }
           
        headerView.termsCondition.addTarget(self, action: #selector(self.termsAction), for: .touchUpInside)
        headerView.privacyPolicyBtn.addTarget(self, action: #selector(self.privacyAction), for: .touchUpInside)
 
        headerView.termsCondition.setTitle(UserDefaults.standard.string(forKey: "terms_and_conditions") ?? "Terms & Conditions", for: .normal)
        headerView.privacyPolicyBtn.setTitle(UserDefaults.standard.string(forKey: "privacy_policy") ?? "Privacy policy", for: .normal)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if self.selectedIndex == 1{
            switch section{
               case 0,1,2:
                   return 0
               case 3:
                   return 150
               default:
                   return 0
               }
           }
        else{
             switch section{
                case 0,3,2:
                    return 0
                case 1:
                    return 150
                default:
                    return 0
                }
        }
        
     }
}

extension PaymentViewController: UITextFieldDelegate{
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: textField.frame.size.height - width, width:  textField.frame.size.width, height: 1.0)
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
        
        if UIDevice.current.userInterfaceIdiom == .phone{
            if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
            {
                animateViewMoving(true, moveValue: 80)
                
            }
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.darkGray.cgColor
        border.frame = CGRect(x: 0, y: textField.frame.size.height, width:  textField.frame.size.width, height: 1.0)
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        if UIDevice.current.userInterfaceIdiom == .phone{
            if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
            {
                animateViewMoving(false, moveValue: 80)
                
            }
        }
    }
    
    
    /// animateViewMoving : Function for Upper animation
    /// - Parameter _ up: Bool
    /// - Parameter moveValue: CGFloat
    /// - Returns: Void
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
}

extension PaymentViewController : UIPickerViewDelegate,UIPickerViewDataSource{
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int{
        return self.ppvPlanDict.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        let intIndex = row
        let index = self.ppvPlanDict.index(self.ppvPlanDict.startIndex, offsetBy: intIndex)
        self.selectedPickerIndex = row
        return self.ppvPlanDict.keys[index]
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        self.selectedPickerIndex = row
    }
}
