//
//  PhoenixMyPlanViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 31/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import SafariServices
import Alamofire
import Muvi6APISDK

class PhoenixMyPlanViewController: UIViewController , SFSafariViewControllerDelegate {
    
    @IBOutlet weak var noPlanView: UIView!
    @IBOutlet weak var choosePlan: UIView!
    @IBOutlet weak var quesMarkBackg1: UIView!
    @IBOutlet weak var quesMarkBackg2: UIView!
    @IBOutlet weak var quesMarkLbl: UILabel!
    @IBOutlet weak var noPlanAddedLbl: UILabel!
    @IBOutlet weak var noPlanSelectedLbl: UILabel!
    @IBOutlet weak var choosePlanBtn: UIButton!
    @IBOutlet weak var alreadyPurchasedLabel: UILabel!
    @IBOutlet weak var restorePurchasedLabel: UILabel!
    @IBOutlet weak var restorePurchasedButton: UIButton!
    @IBOutlet weak var myPlanTableView: UITableView!
    
    public static let myPlanView = PhoenixMyPlanViewController()
    var activityIndicator:NVActivityIndicatorView!
    var noInternetView : PhoenixNoInternetView!
    var alertUtility = AlertUtility()
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var window: UIWindow?
    
    var date_array:[String] = [String]()
    var deviceID:String!
    var mainPageComing:String!
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var selectedPlanID = ""
    var renualStatus = ""
    var outSourceId = ""
    
    var planCancelled = false
    var goToItunespage = false
    var isInternetAvailable: Bool = false
    var hasUpcomingPlan = false
    
    var myPlanViewModels = [MyPlanViewModel]()
    let paymentViewModel = PaymentViewModel()
    var allContentPlans = [MyPlanViewModel]()
    var specificContentPlans = [MyPlanViewModel]()
    var PPVData: PPVCheckModel?
    var plan_array:[MyPlans] = [MyPlans]()
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: SubscriptionService.restoreSuccessfulNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: SubscriptionService.restoreFaliedfulNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: SubscriptionService.restorePurchaseAlreadyNotification, object: nil)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.initialSetup()
        self.setupCallBacks()
        self.changeStatusBarStyle()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return appD.statusBarStyle
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)

        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        if #available(iOS 13.0, *) {
            navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        
        /// Reclaim the shared indicator every time this screen appears
        if ProgressIndicator.shared.activityIndicator.superview !== self.view {
            self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }
        
        if self.appD.showPlanList {
            self.noPlanView.isHidden = true
            self.appD.showPlanList = false
            
            if UserDefaults.standard.string(forKey: "subscribed") == "true" {
                self.paymentViewModel.getMyPlanList()
            } else {
                self.noPlanView.isHidden = false
            }
        }
        
        self.updateTabbarStickyPlayerView()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateRestorePurchaseLayout()
    }

    private func updateRestorePurchaseLayout() {
        guard let stack = alreadyPurchasedLabel.superview as? UIStackView else { return }
        let availableWidth = noPlanView.bounds.width - 40
        guard availableWidth > 0 else { return }
        let singleLineSize = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        let textWidth = alreadyPurchasedLabel.sizeThatFits(singleLineSize).width
            + restorePurchasedLabel.sizeThatFits(singleLineSize).width + stack.spacing
        let axis: NSLayoutConstraint.Axis = textWidth <= availableWidth ? .horizontal : .vertical
        if stack.axis != axis {
            stack.axis = axis
            stack.alignment = axis == .horizontal ? .center : .fill
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        ProgressIndicator.shared.hide()
        self.appD.loginPlay = false
        self.updateAudioMiniViewForProfile()
    }
    
    private func initialSetup(){
        if UIApplication.shared.keyWindow != nil {
            let appWindow =  UIApplication.shared.keyWindow!
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            self.noInternetView.isHidden = true
            self.noInternetView.delegate = self
            appWindow.addSubview(noInternetView)
        }
        
        self.setupNavigationBar()
        
        /// No Plan View Setup
        noPlanView.backgroundColor = UIColor.appbackgroundColor()
        quesMarkBackg1.backgroundColor = .clear
        quesMarkBackg1.addLineDashedStroke(pattern: [2, 2], radius: quesMarkBackg1.frame.height, color: UIColor.lightGray.cgColor)
        quesMarkBackg2.layer.cornerRadius = quesMarkBackg2.frame.height/2
        quesMarkBackg2.backgroundColor = UIColor.placeHolderColor()
        quesMarkLbl.textColor = .lightGray
        noPlanAddedLbl.textColor = UIColor.textColor()
        noPlanAddedLbl.font =  UIFont.lblBold().withSize(20)
        noPlanAddedLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_PLAN_ADDED)
        noPlanSelectedLbl.textColor = UIColor.descriptionTextColor()
        noPlanSelectedLbl.font =  UIFont.normalText().withSize(15)
        noPlanSelectedLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_PLAN_HAS_BEEN_SELECTED)
        choosePlanBtn.backgroundColor = UIColor.buttonColor()
        choosePlanBtn.titleLabel?.textColor = UIColor.textColor()
        choosePlanBtn.layer.cornerRadius = 5.0
        choosePlanBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CHOOSE_PLAN), font:UIFont.btnTitleLabel().withSize(15))
        choosePlanBtn.addTarget(self, action: #selector(choosePlanBtnAction), for: .touchUpInside)
        
        /// Restore Plan
        self.alreadyPurchasedLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.HAVING_AN_EXISTING_PLAN), font: .lblNormal().withSize(13), textColor: .textColor(), textAlignment: .left)
        self.restorePurchasedLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.RESTORE_PURCHASE), font: .lblNormal().withSize(13), textColor: .buttonColor(), textAlignment: .right)
        
        for label in [alreadyPurchasedLabel, restorePurchasedLabel] {
            label?.numberOfLines = 0
            label?.lineBreakMode = .byWordWrapping
            label?.textAlignment = .center
        }
        alreadyPurchasedLabel.numberOfLines = 1
        alreadyPurchasedLabel.adjustsFontSizeToFitWidth = true
        alreadyPurchasedLabel.minimumScaleFactor = 0.5

        self.restorePurchasedButton.addTarget(self, action: #selector(self.restorePurchaseButtonAction), for: .touchUpInside)
        self.addObserverForRestore()
        ProgressIndicator.shared.show()
        
        /// Calling the My Plan API
        noPlanView.isHidden = true
        self.paymentViewModel.getMyPlanList()
        
        self.setMyPlanTableView()
    }
    
    func changeStatusBarStyle(){
        switch appD.themeType {
        case 0: appD.statusBarStyle = .lightContent
        case 1: appD.statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    // Setup Navigation Bar
    private func setupNavigationBar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        
        self.navigationController?.navigationBar.backgroundColor = .clear
        self.setBackgroundColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.SUBSCRIPTION_BUNDLES), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    func addObserverForRestore(){
        NotificationCenter.default.addObserver(self, selector:#selector(handleRestoreSuccessfull(notification:)), name: SubscriptionService.restoreSuccessfulNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(handleRestoreFalied(notification:)), name: SubscriptionService.restoreFaliedfulNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(handleRestoreAlready(notification:)), name: SubscriptionService.restorePurchaseAlreadyNotification, object: nil)
    }
    
    func setupCallBacks(){
        paymentViewModel.showNoInternetAlert = { success in
            if success {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = false
                }
            }
        }
        
        paymentViewModel.showalert = { success in
            if success {
                self.showAlertInMyPlan(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_PLAN_TO_SHOW))
            }
        }
        
        paymentViewModel.showalertWithMessage = { output in
            if !output.isEmpty {
                DispatchQueue.main.async {
                    self.view.makeToast(message: output, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
            }
        }
        
        paymentViewModel.reloadMyPlanCollectionView = { success, myplanlist in
            if success {
                /// Do not include expired plans
                let validPlanList = myplanlist.filter { $0.planStatus != 0 }
                
                self.allContentPlans = validPlanList.filter { $0.isSpecificPlan == 0 }
                self.specificContentPlans = validPlanList.filter { $0.isSpecificPlan == 1 }
    
                self.paymentViewModel.myPlanViewModels.removeAll()
                self.paymentViewModel.myPlanViewModels = self.allContentPlans + self.specificContentPlans
              
                /// Plan list have downgraded plan
                self.hasUpcomingPlan = self.paymentViewModel.myPlanViewModels.contains { $0.planStatus == 4 }
    
                DispatchQueue.main.async {
                    if self.paymentViewModel.myPlanViewModels.isEmpty {
                        self.noPlanView.isHidden = false
                    } else {
                        self.noPlanView.isHidden = true
                        self.myPlanTableView.reloadData()
                    }
                }
            }
        }
        
        paymentViewModel.reloadMyPlanAPI = { success in
            if success {
                DispatchQueue.main.async {
                    self.paymentViewModel.getMyPlanList()
                }
            }
        }
        
        paymentViewModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        paymentViewModel.showNoPlanView = { success in
            ProgressIndicator.shared.hide()
            
            if success {
                self.noPlanView.isHidden = false
                
            } else {
                self.noPlanView.isHidden = true
            }
        }
        
        paymentViewModel.sendToPaymentViewController = { output in
            self.appD.subscribedPPVPlans.removeAll()
            self.appD.unsubscribedPPVPlans.removeAll()
            
            UserDefaults.standard.setValue("false", forKey: "subscribed")
            
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
            let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
            paymentVc.page = "myplan"
            paymentVc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(paymentVc, animated: true)
        }
        
        paymentViewModel.restorePurchaseActionStart = { success in
            if success {
                ProgressIndicator.shared.show()
                SubscriptionService.shared.restorePurchases()
            }
        }
    }
    
    func showAlertInMyPlan(message: String){
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
        }
        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }
}

//MARK: - Actions
extension PhoenixMyPlanViewController {
    
    @objc func backAction(){
        self.appD.fromMyPlan = false
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func choosePlanBtnAction(){
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            paymentViewModel.getSubscriptionDetails(page: "choosePlan")
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
        }
    }
}

//MARK: - No Internet Connection
extension PhoenixMyPlanViewController: NoInternetConnectionViewDelegate {
    
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
            }
            if UserDefaults.standard.string(forKey: "subscribed") == "true" {
                self.paymentViewModel.getMyPlanList()
            } else {
                self.noPlanView.isHidden = false
            }
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}


//MARK: - Restore purchase
extension PhoenixMyPlanViewController {
    
    @objc func restorePurchaseButtonAction(){
        if Reachability.isConnectedToNetwork() == true {
            self.appD.restoreClick = "MyPlan"
            ProgressIndicator.shared.show()
            paymentViewModel.getSubscriptionDetails(isComingFromRestore: true, page: "myPlan")
        }
    }
    
    @objc func handleRestoreFalied(notification: Notification) {
        ProgressIndicator.shared.hide()
        self.showAlertInMyPlan(message: LanguageTranslation.shared.getLangString(key: LanguageKey.THERE_IS_NO_PLAN_TO_BE_RESTORED))
    }
    
    @objc func handleRestoreAlready(notification: Notification) {
        ProgressIndicator.shared.hide()
        self.showAlertInMyPlan(message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_PURCHASE_HAS_BEEN_RESTORED))
    }
    
    @objc func handleRestoreSuccessfull(notification: Notification) {
        UserDefaults.standard.set("true", forKey: "subscribed")
        ProgressIndicator.shared.hide()
        self.paymentViewModel.getMyPlanList()
        self.showAlertInMyPlan(message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_PURCHASE_HAS_BEEN_RESTORED))
    }
    
    public func sendRestoredReiptData(receipt data: Data, completion: @escaping UploadReceiptCompletionNew) {
        self.appD.restoreClick = ""
        UserDefaults.standard.set(data.base64EncodedString(), forKey: "SourceID")
        
        if(self.appD.subscriptionPlans.count == 0){
            return
        }
        
        var planListModel = PlanListModel()
        for index:Int in 0 ..< self.appD.subscriptionPlans.count {
            if(self.appD.subscriptionPlans[index].externalPlanId == self.appD.restoreProduct){
                planListModel = self.appD.subscriptionPlans[index]
                self.appD.check_index = index
            }
        }
        
        self.appD.selectPaymentType = "Subscription"
        self.appD.selectedPlan = planListModel.name ?? ""
        self.selectedPlanID = planListModel.externalPlanId ?? ""
        self.appD.selectedPlanID = planListModel.externalPlanId ?? ""
        self.appD.currencyID = planListModel.currency_id ?? ""
        self.appD.outsourcePlanID = planListModel.externalPlanId ?? ""
        self.appD.planID = planListModel.subscriptionPlanUuid ?? ""
        self.appD.pricingId = planListModel.subscriptionPricingUuid ?? ""
        
        paymentViewModel.setSubscription(receipt: data) { resultnew in
            switch resultnew {
            case .restore(let message):
                DispatchQueue.main.async {
                    ProgressIndicator.shared.hide()
                    NotificationCenter.default.post(name: SubscriptionService.restorePurchaseAlreadyNotification, object: nil)
                }
            default:
                DispatchQueue.main.async {
                    completion(resultnew)
                }
            }
        }
    }
}

//MARK: - MyPlan TableView
extension PhoenixMyPlanViewController: UITableViewDataSource, UITableViewDelegate {
    
    func setMyPlanTableView() {
        myPlanTableView.dataSource = self
        myPlanTableView.delegate = self
        myPlanTableView.register(UINib(nibName: Storyboard.MY_PLAN_TABLEVIEW_CELL, bundle: nil),
                                 forCellReuseIdentifier: Storyboard.MY_PLAN_TABLEVIEW_CELL)
        myPlanTableView.rowHeight = UITableView.automaticDimension
        myPlanTableView.separatorStyle = .none
        myPlanTableView.backgroundColor = .appbackgroundColor()
        myPlanTableView.showsVerticalScrollIndicator = false
        myPlanTableView.showsHorizontalScrollIndicator = false
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return plansForSection(section).count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        return configMyPlanTableCell(tableView, cellForRowAt: indexPath)
    }
    
    func configMyPlanTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> MyPlanTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.MY_PLAN_TABLEVIEW_CELL, for: indexPath) as! MyPlanTableViewCell
        
        let plans = plansForSection(indexPath.section)
        
        guard indexPath.row < plans.count else {
            return cell
        }
        
        let plan = plans[indexPath.row]
        
        //let plan: MyPlanViewModel = (indexPath.section == 0) ? allContentPlans[indexPath.row] : specificContentPlans[indexPath.row]
        cell.delegate = self
        cell.hasUpcomingPlan = self.hasUpcomingPlan
        cell.plan = plan
        
        return cell
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        var count = 0
        
        if !allContentPlans.isEmpty { count += 1 }
        if !specificContentPlans.isEmpty { count += 1 }
        
        return count
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        headerView.backgroundColor = .clear
        
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.lblBold().withSize(16)
        label.textColor = UIColor.textColor()
        label.backgroundColor = UIColor.appbackgroundColor()
        
        let isSpecificSection = isSpecificContentSection(section)
        
        label.text = isSpecificSection
                ? LanguageTranslation.shared.getLangString(key: LanguageKey.SPECIFIC_CONTENT_ACCESS_PLANS).uppercased()
                : LanguageTranslation.shared.getLangString(key: LanguageKey.ALL_CONTENT_ACCESS_PLANS).uppercased()
        
        headerView.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 15),
            label.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -15),
            label.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 0),
            label.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 0)
        ])
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 30
    }
    
    private func plansForSection(_ section: Int) -> [MyPlanViewModel] {
        if !allContentPlans.isEmpty && !specificContentPlans.isEmpty {
            return section == 0 ? allContentPlans : specificContentPlans
        }

        if !allContentPlans.isEmpty {
            return allContentPlans
        }

        return specificContentPlans
    }

    private func isSpecificContentSection(_ section: Int) -> Bool {
        if !allContentPlans.isEmpty && !specificContentPlans.isEmpty {
            return section == 1
        }

        return allContentPlans.isEmpty && !specificContentPlans.isEmpty
    }
}

extension PhoenixMyPlanViewController: MyPlanTableViewCellDelegate {
    
    func didTapChange(_ cell: MyPlanTableViewCell) {
        if Reachability.isConnectedToNetwork() == true {
            
            guard let indexPath = myPlanTableView.indexPath(for: cell) else {
                return
            }
            
            let index = indexPath.row
    
            let selectedPlan = self.paymentViewModel.myPlanViewModels[index]
            SubscriptionService.shared.activePlanInfo = PlanInfo(planUuid: selectedPlan.planid,
                                                                 externalUuid: "",
                                                                 pricingUuid: "",
                                                                 nextBilling: selectedPlan.nextBillingDate)
            
            paymentViewModel.getSubscriptionDetails(page: "myPlan")
            
        } else {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func didTapCancel(_ cell: MyPlanTableViewCell) {
        guard let indexPath = myPlanTableView.indexPath(for: cell) else {
            return
        }
        
        let index = indexPath.row
        
        showAlert(
            title: "Cancel Free Plan?",
            message: "Are you sure you want to cancel your Free Plan?",
            primaryTitle: "Cancel",
            secondaryTitle: "Keep Plan",
            primaryStyle: .destructive, primaryHandler:  { [weak self] in
                let plan = self?.paymentViewModel.myPlanViewModels[safe: index]
                self?.paymentViewModel.cancelSubscription(subscriptionUUID: plan?.subscriptionId ?? "")
            })

    }
    
    func didTapManage(_ cell: MyPlanTableViewCell) {
        let safariVC = SFSafariViewController(url: NSURL(string: "https://apps.apple.com/account/subscriptions")! as URL)
        //self.goToItunespage = true
        self.present(safariVC, animated: true, completion: nil)
        
    }
}

