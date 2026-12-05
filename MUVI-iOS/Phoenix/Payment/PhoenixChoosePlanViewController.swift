//
//  PhoenixChoosePlanViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 13/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation


class PhoenixChoosePlanViewController: UIViewController, UITabBarControllerDelegate {
    
    @IBOutlet weak var payPerViewTableView: UITableView!
    @IBOutlet weak var subscriptionTableView: UITableView!
    @IBOutlet weak var topButtonStackView: UIStackView!
    @IBOutlet weak var btnSubscription: UIButton!
    @IBOutlet weak var btnPayPerView: UIButton!
    @IBOutlet weak var checkOutView: UIView!
    @IBOutlet weak var checkOutLabel: UILabel!
    @IBOutlet weak var totalAmountLabel: UILabel!
    @IBOutlet weak var checkOutBtn: UIButton!
    @IBOutlet weak var subTableViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var ppvTableViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet var subscriptionBottomConstraint: NSLayoutConstraint!
    @IBOutlet var checkOutBottomConstraint: NSLayoutConstraint!
    
    public static let purchase = PhoenixChoosePlanViewController()
    var activityIndicator:NVActivityIndicatorView!
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    var toolBar = UIToolbar()
    var picker  = UIPickerView()
    var noContentLabel: UILabel!
    var noInternetView : PhoenixNoInternetView!
    
    var fromShorts: Bool = false
    var isMultipartContent: Bool?
    var isInternetAvailable: Bool = false
    var checkLevel0: Bool = false
    var checkLevel1: Bool = false
    var checkLevel2: Bool = false
    var intitalLoad = true
    var hidePPVCategoryTitle = false
    var bulkdownload: Bool = false
    
    var paymentViewModel = PaymentViewModel()
    var ppvDict = [String:[PPVPlanListModel]]()
    var subscriptionData = [PlanListModel]()
    var allContentPlans: [PlanListModel] = []
    var specificContentPlans: [PlanListModel] = []
    
    var selectedForPicker : Int = 0
    var selectedIndex: Int = 0
    var selectedPickerIndex = 0
    var ppvLevelDetails = [Int]()
    var allowedlevel = 0
    
    var ppvCategoryList = [String]()
    var ppvNameDetails = [String]()
    var multiPartContentUUIDs = [String]()
    var singlePartUUID: String?
    var selectedPlanID = ""
    var page = ""
    var ppvCategoryTitle = ""
    var seasonName: String = ""
    var episodeName: String = ""
    var planName: String = ""
    
    var expandedIndexPaths = Set<IndexPath>()
    
    var backActionWithoutPurchase: (() -> ())?
    
    var pickerContainerView: UIView!
    var pickerTableView = UITableView(frame: .zero, style: .plain)
    var ppvCategoryNames: [String] = []
    var selectedPickerCategory: String?
    
    var customPickerView: PPVCustomPickerView!
    var customPickerHeightConstraint: NSLayoutConstraint?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.initialSetup()
        self.setupNavigationBar()
        self.setupCallBack()
        self.setupTableView()
        self.setupTopMenuButton()
        self.setUpDownPicker()
        self.setupNotifications()
        self.setupPlan()
        self.changeStatusBarStyle()
        
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else {
                return
            }
            if !tabBarController.castView.isHidden {
                self.subscriptionBottomConstraint.constant = -70
                self.checkOutBottomConstraint.constant = 70
            }
        }
        else if MuviTemplate.shared.activeTemplate == .Raiden {
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else {
                return
            }
            if !tabBarController.castView.isHidden {
                self.subscriptionBottomConstraint.constant = -70
                self.checkOutBottomConstraint.constant = 70
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        if #available(iOS 13.0, *) {
            navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        
        self.updateTabbarStickyPlayerView()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        ProgressIndicator.shared.hide()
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
    
    private func initialSetup(){
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        /// Configure No Content Label
        self.noContentLabel = UILabel(frame: CGRect(x: 0, y: (self.view.frame.size.height/2)-30, width: self.view.frame.size.width, height: 30))
        self.view.addSubview(self.noContentLabel)
        self.noContentLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
        self.noContentLabel.font = UIFont.showLabel()
        self.noContentLabel.textColor = UIColor.white
        self.noContentLabel.textAlignment = .center
        self.noContentLabel.isHidden = true
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        /// Hide the CheckOut view
        self.checkOutView.isHidden = true
        self.checkOutView.backgroundColor = UIColor.buttonColor()
        self.checkOutBtn.tintColor = UIColor.textColor()
        self.checkOutBtn.addTarget(self, action: #selector(self.checkOutBtnTapped), for: .touchUpInside)
        self.checkOutLabel.setLabelDefaultProperty(text: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.PROCEED_TO_CHECKOUT))", font: UIFont.lblNormal().withSize(14), textColor: UIColor.textColor())
        self.totalAmountLabel.setLabelDefaultProperty(text: "39.16",font: UIFont.lblBold().withSize(25), textColor: UIColor.textColor())
        
        self.btnSubscription.isHidden = true
        self.btnPayPerView.isHidden = true
        self.topButtonStackView.isHidden = true
        self.topConstraint.constant = 0
        self.subTableViewTopConstraint.constant = 20
        self.ppvTableViewTopConstraint.constant = 20
        
        MuviPIPVideoPlayer.shared.destroy()
        AudioPlayerManager.shared.pause()
        self.appD.currentAudioPlayingId = ""
        
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        
        self.hideAudioStickyPlayer()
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
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.PLANS), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    func navigateToHome() {
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            let notificationViewModel = NotificationViewModel()
            
            notificationViewModel.getUnreadNotificationCount { unread_count in
                DispatchQueue.main.async {
                    PushNotification.shared.pendingNotification = 0
                    PushNotification.shared.unreadCount = 0
                    UserDefaults.standard.set(true, forKey: "notification_fromReg")
                    UserDefaults.standard.set(true, forKey: "notification_unread_count")
                    
                    self.goToHomePage()
                }
            }
        } else {
            self.goToHomePage()
        }
        
    }
    
    func goToHomePage(){
        DispatchQueue.main.async{
            if (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
                let viewController : MultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
                let navC = UINavigationController(rootViewController: viewController)
                navC.modalPresentationStyle = .fullScreen
                self.present(navC, animated: false)
            } else {
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
                let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
                viewController.delegate = self
                viewController.selectedIndex = 0
                viewController.modalPresentationStyle = .fullScreen
                self.present(viewController, animated: false)
            }
        }
    }
    
    func setupCallBack(){
        paymentViewModel.reloadTableView = { success in
            self.subscriptionTableView.reloadData()
        }
        
        paymentViewModel.reloadTableView = { success in
            self.payPerViewTableView.reloadData()
        }
        
        paymentViewModel.setPpvData = { ppvData in
            self.ppvDict = ppvData
            
            if self.ppvDict.count > 0 {
                if self.ppvDict.count == 1 {
                    self.hidePPVCategoryTitle = true
                }
                
                let index = self.ppvDict.index(self.ppvDict.startIndex, offsetBy: 0)
                self.planName = self.ppvDict.keys[index]
            }
            
            self.checkLevel0 = true
            self.checkLevel1 = false
            self.checkLevel2 = false
            self.payPerViewTableView.reloadData()
        }
        
        paymentViewModel.setSubscriptionData = { data in
            let activePlanUuid = SubscriptionService.shared.activePlanInfo?.planUuid
            let isFromMyPlan = self.appD.fromMyPlan
            
            /// All-content plans: always exclude specific plans.
            /// Additionally exclude free plans when viewed from My Plan.
            self.allContentPlans = data
                .filter { plan in
                    guard plan.isSpecificPlan == 0 else { return false }
                    if isFromMyPlan {
                        return plan.isFreePlan == 0
                    }
                    return true
                }
                .sorted { $0.subscriptionPlanUuid == activePlanUuid && $1.subscriptionPlanUuid != activePlanUuid }
            
            /// Specific-content plans: only relevant outside My Plan (not merged in when fromMyPlan)
            self.specificContentPlans = data
                .filter { $0.isSpecificPlan == 1 }
                .sorted { $0.subscriptionPlanUuid == activePlanUuid && $1.subscriptionPlanUuid != activePlanUuid }
            
            self.subscriptionData = isFromMyPlan
            ? self.allContentPlans
            : (self.allContentPlans + self.specificContentPlans)
            
            
            self.subscriptionTableView.reloadData()
        }
        
        paymentViewModel.goToHome = { [weak self] isSuccess in
            if isSuccess {
                if self?.appD.selectPaymentType == "Subscription"{
                    UserDefaults.standard.set("true", forKey: "subscribed")
                }
                self?.subscriptionData.filter {$0.isSelected == true}.first?.isSelected = false
                
                if self?.page == "registration" {
                    self?.navigateToHome()
                } else {
                    DispatchQueue.main.async {
                        self?.appD.fromMyPlan = false
                        self?.appD.showPlanList = true
                        self?.appD.loginPlay = true
                        self?.appD.loginPlaySingle = true
                        self?.appD.loginPlayDetails = true
                        self?.appD.is_purchase = false
                        
                        self?.appD.topViewController()?.navigationController?.popViewController(animated: true)
                    }
                }
            }
        }
    }
    
    func setupTopMenuButton(){
        self.btnSubscription.backgroundColor = UIColor.buttonColor()
        self.btnPayPerView.backgroundColor = UIColor.placeHolderColor()
        self.btnSubscription.setupTopButton(buttonText: LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION))
        self.btnPayPerView.setupTopButton(buttonText: LanguageTranslation.shared.getLangString(key: LanguageKey.PAY_PER_VIEW))
        self.btnSubscription.addTarget(self, action: #selector(self.subscriptionBtnAction), for: .primaryActionTriggered)
        self.btnPayPerView.addTarget(self, action: #selector(self.payperViewBtnAction), for: .primaryActionTriggered)
    }
    
    func setUpDownPicker() {
        pickerContainerView = UIView()
        pickerContainerView.translatesAutoresizingMaskIntoConstraints = false
        pickerContainerView.backgroundColor = UIColor.appbackgroundColor()
        
        customPickerView = PPVCustomPickerView()
        customPickerView.translatesAutoresizingMaskIntoConstraints = false

        customPickerView.onSelect = { [weak self] row in
            guard let self = self, row >= 0, row < self.ppvDict.count else { return }
            self.selectedPickerIndex = row
            let index = self.ppvDict.index(self.ppvDict.startIndex, offsetBy: row)
            self.planName = self.ppvDict.keys[index]
        }
        customPickerView.onDone = { [weak self] in self?.onDoneButtonTapped() }

        pickerContainerView.addSubview(customPickerView)

        NSLayoutConstraint.activate([
            customPickerView.topAnchor.constraint(equalTo: pickerContainerView.topAnchor),
            customPickerView.leadingAnchor.constraint(equalTo: pickerContainerView.leadingAnchor),
            customPickerView.trailingAnchor.constraint(equalTo: pickerContainerView.trailingAnchor),
            customPickerView.heightAnchor.constraint(equalToConstant: PPVCustomPickerView.totalHeight),
            customPickerView.bottomAnchor.constraint(equalTo: pickerContainerView.bottomAnchor)
        ])
    }
    
    func setupNotifications() {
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
    }
    
    func setupTableView(){
        self.payPerViewTableView.isHidden = true
        self.subscriptionTableView.isHidden = false
        self.setSubscriptionTableView()
        self.setPPVTableView()
    }
    
     @objc func backAction(){
         self.backActionWithoutPurchase?()
         self.appD.fromPaymentPage = page != "registration"
         self.appD.selectedRelatedChildAod = false
         if page == "registration" {
             self.navigateToHome()
         } else {
             self.navigationController?.popViewController(animated: true)
         }
     }
}


extension PhoenixChoosePlanViewController {
    
    @objc func subscriptionBtnAction(){
        if self.appD.selectPaymentType != "Subscription" {
            self.payPerViewTableView.isHidden = true
            self.subscriptionTableView.isHidden = false
            self.btnSubscription.backgroundColor = UIColor.buttonColor()
            self.btnPayPerView.backgroundColor = UIColor.placeHolderColor()
            self.checkOutView.isHidden = true
            self.appD.selectPaymentType = "Subscription"
            
            /// Fetch subscription payment details
            self.paymentViewModel.setupPayments(paymentType: "Subscription")
        }
    }
    
    @objc func payperViewBtnAction(){
        if self.appD.selectPaymentType != "PPV" {
            self.subscriptionTableView.isHidden = true
            self.payPerViewTableView.isHidden = false
            self.checkOutView.isHidden = false
            self.btnSubscription.backgroundColor = UIColor.placeHolderColor()
            self.btnPayPerView.backgroundColor = UIColor.buttonColor()
            self.appD.selectPaymentType = "PPV"
            
            /// Fetch subscription payment details
            self.paymentViewModel.setupPayments(paymentType: "PPV")
        }
    }
}

//MARK: - Set tableviews
extension PhoenixChoosePlanViewController: UITableViewDelegate, UITableViewDataSource {
    
    func setSubscriptionTableView() {
        subscriptionTableView.dataSource = self
        subscriptionTableView.delegate = self
        subscriptionTableView.rowHeight = UITableView.automaticDimension
        subscriptionTableView.separatorStyle = .none
        subscriptionTableView.backgroundColor = .appbackgroundColor()
        subscriptionTableView.showsVerticalScrollIndicator = false
        subscriptionTableView.showsHorizontalScrollIndicator = false
        subscriptionTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.subscriptionTableView.frame.width, height: 0))
        subscriptionTableView.register(UINib(nibName: Storyboard.PLAN_TABLE_VIEW_CELL, bundle: nil),
                                       forCellReuseIdentifier: Storyboard.PLAN_TABLE_VIEW_CELL)
        subscriptionTableView.register(UINib(nibName: Storyboard.PHOENIX_PLANSECTION_TERMSANDCONDITION_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_PLANSECTION_TERMSANDCONDITION_CELL)
    }
    
    func setPPVTableView() {
        self.payPerViewTableView.delegate = self
        self.payPerViewTableView.dataSource = self
        
        self.payPerViewTableView.backgroundColor = UIColor.appbackgroundColor()
        self.payPerViewTableView.isOpaque = true
        
        self.payPerViewTableView.tableFooterView = UIView(
            frame: CGRect(
                x: 0,
                y: 0,
                width: self.payPerViewTableView.frame.width,
                height: 0
            )
        )
        
        self.payPerViewTableView.rowHeight = UITableView.automaticDimension
        
        self.payPerViewTableView.register(
            UINib(
                nibName: Storyboard.PHOENIX_PAYPERVIEW_TABLEVIEW_CELL,
                bundle: nil
            ),
            forCellReuseIdentifier: Storyboard.PHOENIX_PAYPERVIEW_TABLEVIEW_CELL
        )
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView == self.subscriptionTableView {
            
            if indexPath.row == 0 {
                return expandedIndexPaths.contains(indexPath) ? UITableView.automaticDimension : UITableView.automaticDimension //110
            }
            
            if expandedIndexPaths.contains(indexPath) {
                return UITableView.automaticDimension
            }
            
            return UITableView.automaticDimension
            
        } else if tableView == self.payPerViewTableView {
            return UITableView.automaticDimension
        }
        
        return .zero
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if tableView == self.subscriptionTableView {
            
            /// From myplan -> show only all content plans
            if self.appD.fromMyPlan {
                return (allContentPlans.isEmpty) ? 0 : 1
            }
            var count = 0
                
            if !allContentPlans.isEmpty { count += 1 }
                
            if !specificContentPlans.isEmpty { count += 1 }
                
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            if targetName == "Dambe Warriors" || targetName == "TevyNow Network" || targetName == "Julius Plus" || targetName == "BeaconTV" || targetName == "Almasrah" || targetName == "Saint Michaels Fight Promotions" || targetName == Target.Doiing || targetName == Target.Chilling || targetName == Target.LATIVATV || targetName == Target.USHUBTV || self.appD.targetName == Target.AlhilalSCTV {
                count += 1
            }
                
            return count
        }
        
        return 1
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        if tableView == self.payPerViewTableView {
            return nil
        }
        
        if self.appD.fromMyPlan && tableView == self.subscriptionTableView {
            return nil
        }
        
        let planSectionCount =
            (!allContentPlans.isEmpty ? 1 : 0) +
            (!specificContentPlans.isEmpty ? 1 : 0)
        
        // No header for Terms & Conditions
        if section == planSectionCount {
            return nil
        }
        
        let headerView = UIView()
        headerView.backgroundColor = UIColor.appbackgroundColor()
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.lblBold().withSize(16)
        titleLabel.textColor = UIColor.textColor()
        titleLabel.numberOfLines = 1
        
        let descriptionLabel = UILabel()
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = UIFont.lblNormal().withSize(14)
        descriptionLabel.textColor = UIColor.textColor().withAlphaComponent(0.7)
        descriptionLabel.numberOfLines = 0
        
        // Set title and description
        if !allContentPlans.isEmpty && !specificContentPlans.isEmpty {
            if section == 0 {
                titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_CONTENT_ACCESS_PLANS).uppercased()
                descriptionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ENJOY_ALL_OFFERS)
            } else {
                titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SPECIFIC_CONTENT_ACCESS_PLANS).uppercased()
                descriptionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PAY_ONLY_FOR_WHAT_YOU_WANT)
            }
            
        } else if !allContentPlans.isEmpty {
            titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_CONTENT_ACCESS_PLANS).uppercased()
            descriptionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ENJOY_ALL_OFFERS)
            
        } else {
            titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SPECIFIC_CONTENT_ACCESS_PLANS).uppercased()
            descriptionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PAY_ONLY_FOR_WHAT_YOU_WANT)
        }
        
        headerView.addSubview(titleLabel)
        headerView.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            // Title
            titleLabel.leadingAnchor.constraint(
                equalTo: headerView.leadingAnchor,
                constant: 15
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: headerView.trailingAnchor,
                constant: -15
            ),
            titleLabel.topAnchor.constraint(
                equalTo: headerView.topAnchor,
                constant: 8
            ),
            
            // Description
            descriptionLabel.leadingAnchor.constraint(
                equalTo: headerView.leadingAnchor,
                constant: 15
            ),
            descriptionLabel.trailingAnchor.constraint(
                equalTo: headerView.trailingAnchor,
                constant: -15
            ),
            descriptionLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 5
            ),
            descriptionLabel.bottomAnchor.constraint(
                equalTo: headerView.bottomAnchor,
                constant: -8
            )
        ])
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if tableView == self.payPerViewTableView {
            return 0
        }
        if self.appD.fromMyPlan && tableView == self.subscriptionTableView {
            return 0
        }
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.payPerViewTableView {
            return 1
        }
        
        if tableView == self.subscriptionTableView {
            if self.appD.fromMyPlan {
                return allContentPlans.count
            }
                
            let planSectionCount =
            (!allContentPlans.isEmpty ? 1 : 0) +
            (!specificContentPlans.isEmpty ? 1 : 0)
            
            /// Last section is Terms & Conditions
            if section == planSectionCount {
                return 1
            }
            
            /// Both plans available
            if !allContentPlans.isEmpty && !specificContentPlans.isEmpty {
                
                if section == 0 {
                    return allContentPlans.count
                }
                
                if section == 1 {
                    return specificContentPlans.count
                }
            }
            
            /// Only All Content plans
            if !allContentPlans.isEmpty {
                return allContentPlans.count
            }
            
            /// Only Specific plans
            if !specificContentPlans.isEmpty {
                return specificContentPlans.count
            }
        }
        
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.subscriptionTableView {
            
            let planSectionCount =
            (!allContentPlans.isEmpty ? 1 : 0) +
            (!specificContentPlans.isEmpty ? 1 : 0)
            
            /// Last section = Terms & Conditions
            if indexPath.section == planSectionCount {
                return self.configPolicyCell(tableView, cellForRowAt: indexPath)
            }
            
            /// Plan sections
            return self.configSubscriptionCell(tableView, cellForRowAt: indexPath)
        }
        
        else if tableView == self.payPerViewTableView {
            return self.configPayPerViewCell(tableView, cellForRowAt: indexPath)
        }
        
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == self.subscriptionTableView {
            if indexPath.section == 0{
                for index in 0..<self.subscriptionData.count{
                    if indexPath.row == index{
                        self.appD.selectPaymentType = "Subscription"
                        self.subscriptionData[index].isSelected = true
                        self.appD.selectedPlan = self.subscriptionData[index].name ?? ""
                        self.selectedPlanID = self.subscriptionData[index].externalPlanId ?? ""
                        self.appD.selectedPlanID = self.subscriptionData[index].externalPlanId ?? ""
                        self.appD.currencyID = self.subscriptionData[index].currency_id ?? ""
                        self.appD.outsourcePlanID = self.subscriptionData[index].externalPlanId ?? ""
                        self.appD.planID = self.subscriptionData[index].subscriptionPlanUuid ?? ""
                        self.appD.pricingId = self.subscriptionData[index].subscriptionPricingUuid ?? ""
                        self.appD.check_index = index
                    }
                    else{
                        self.subscriptionData[index].isSelected = false
                    }
                }
                
                self.subscriptionTableView.reloadData()
                
            }
            return
        }
        else if tableView == self.payPerViewTableView {}
    }
}

//MARK: - Picker View
extension PhoenixChoosePlanViewController : UIPickerViewDelegate, UIPickerViewDataSource {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return self.ppvDict.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        let intIndex = row
        let index = self.ppvDict.index(self.ppvDict.startIndex, offsetBy: intIndex)
        return self.ppvDict.keys[index]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedPickerIndex = row
        let intIndex = row
        let index = self.ppvDict.index(self.ppvDict.startIndex, offsetBy: intIndex)
        self.planName = self.ppvDict.keys[index]
    }
}

//MARK: - No Internet Connection
extension PhoenixChoosePlanViewController : NoInternetConnectionViewDelegate {
    
    func refreshCurrentViewController(sender: UIButton) {}
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {}
}
