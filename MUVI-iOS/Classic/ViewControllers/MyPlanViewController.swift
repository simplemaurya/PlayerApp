//
//  MyPlanViewController.swift
//  MUVI-iOS
//
//  Created by admin on 23/11/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit
import SafariServices
import Alamofire
import Muvi6APISDK
class MyPlanViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,SFSafariViewControllerDelegate {
    // My plan view button
    @IBOutlet weak var btnManage: UIButton!
    // tableview outlet
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var tableviewButtonConstraints: NSLayoutConstraint!
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var stackViewHeight: NSLayoutConstraint!
    
    // my plan array
    var plan_array:[MyPlans] = [MyPlans]()
    // data array
    var date_array:[String] = [String]()
    // activity indicator
    var activityIndicator:NVActivityIndicatorView!
    // appdeligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // for getting device id
    var deviceID:String!
    // for main page coming
    var mainPageComing:String!
    // window
    var window: UIWindow?
    var planCancelled = false
    //AOD Miniview
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var alertUtility = AlertUtility()
    var myPlanViewModels = [MyPlanViewModel]()
    var controler = Muvi6ApiController()
    var goToItunespage = false
    var selectedPlanID = ""
    var renualStatus = ""
    // for PPV data
    var PPVData: PPVCheckModel?
    var outSourceId = ""
    
    public static let myPlanView = MyPlanViewController()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if goToItunespage{
            //call itunes verify api
            self.verifySubscriptionStatus()
        }
        if AudioPlayerManager.shared.isPlaying() {
            self.subView.isHidden = false
            self.stackViewHeight.constant = 120
            setupAudioMiniView()
        }else
        {
            self.subView.isHidden = true
            self.stackViewHeight.constant = 60
        }
    }
    
    //MARK: - Setup functions
    
    func setup(){
        self.btnManage.isHidden = true
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.tableView?.register(UINib(nibName: "MyPlanCell", bundle: nil), forCellReuseIdentifier: "MyPlanCell")
        self.tableView?.delegate = self
        self.tableView?.dataSource = self
        
        let imageViewRight:UIImageView = UIImageView()
        imageViewRight.frame = CGRect(x:0, y:15, width:20, height:20)
        let rightImage:UIImage = UIImage(named: "back_icon")!
        imageViewRight.image = rightImage
        //put the imageView inside a uiview
        let rightView:UIView = UIView()
        rightView.frame = CGRect(x:0, y:0, width:45, height:45)
        rightView.addSubview(imageViewRight)
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(handleRestoreSuccessfull(notification:)),
                                               name: SubscriptionService.restoreSuccessfulNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector:#selector(handleRestoreFalied(notification:)),
                                               name: SubscriptionService.restoreFaliedfulNotification,
                                               object: nil)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        let backButton = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(MyPlanViewController.backButtonPressed(_:)))
        backButton.accessibilityIdentifier = "back"
        navigationItem.setLeftBarButton(backButton, animated: false)
        
        self.tableView?.backgroundColor = UIColor.appbackgroundColor()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        let restoreButton = UIBarButtonItem(title: "Restore",
                                            style: .plain,
                                            target: self,
                                            action: #selector(self.restoreTapped(_:)))
        navigationItem.rightBarButtonItem = restoreButton
        self.getMyPlanList()
    }
    
    func setupAudioMiniView(){
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        initialViewcontroller.posterUrl = self.posterUrl
        initialViewcontroller.name = self.name
        initialViewcontroller.genre = self.appD.genre
        let def = UserDefaults.standard
        def.setValue("no", forKey: "comingNow")
        def.synchronize()
        addChild(initialViewcontroller)
        initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        self.subView.addSubview(initialViewcontroller.view)
        NSLayoutConstraint.activate([
            initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
            initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
            initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
            initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
        ])
        
        initialViewcontroller.didMove(toParent: self)
    }
    
    
    @objc func restoreTapped(_ sender: AnyObject) {
        self.appD.restoreClick = "MyPlan"
        activityIndicator.startAnimating()
        self.getPlanDetailsFromCMS()
        SubscriptionService.shared.restorePurchases()
        
    }
    
    @objc func handleRestoreFalied(notification: Notification) {
        
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }
        
        AlertUtility.init().showAlertDefault(vc: self, message: "There is no purchased plan to be restored.")
        
    }
    
    @objc func handleRestoreSuccessfull(notification: Notification) {
        
        activityIndicator.stopAnimating()
        self.getMyPlanList()
        
        AlertUtility.init().showAlertDefault(vc: self, message: "Your purchased plan has been restored successfully.")
    }
    
    func getPlanDetailsFromCMS(){
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
           
            ApiGateway.shared.getSubScriptionPlans() { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.appD.subscriptionPlans.removeAll()
                        SubscriptionService.shared.externalIds.removeAll()

                        let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                            PlanListModel(planList: $0)
                        })
                        self.appD.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())

                        let externalIds = output.subscriptionPlans?.subscriptionPlansList?.compactMap({ return
                            $0.externalPlanId
                        })

                        if externalIds != nil {
                            SubscriptionService.shared.externalIds = externalIds ?? []
                        }
                        else {
                            SubscriptionService.shared.externalIds = []
                        }
                        
                    } else if let _ = error {
                        self.activityIndicator.stopAnimating()
                    }
                }
            }
        }
    }
    
    
    /// This function is used to show an alert with the option for Payment Page.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the Description for Alert.
    func sendTopaymentPage(title:String, desc:String){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        var purchaseButtonTitle = "Purchase"
        if let con =  UserDefaults.standard.string(forKey: "purchase"){
            purchaseButtonTitle = con
        }
        
        var btnok:String = "Ok"
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            btnok = con
        }
        // Create the alert controller
        let alertController = UIAlertController(title: title,
                                                message: desc,
                                                preferredStyle: UIAlertController.Style.alert)
        
        alertController.addAction(UIAlertAction(title:  purchaseButtonTitle,
                                                style: UIAlertAction.Style.default,
                                                handler: {(alert: UIAlertAction!) in
            NSLog("OK Pressed")
            
            
            let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                destination.page = "guestUser"
            }
            //  self.appD.muvi_id = self.muvi_uniq_id
            self.appD.season_id = "" //self.season_id
            
            //self.appD.stream_unique_id = self.movie_stream_uniq_id
            
            
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false)
            
        }))
        let cancelAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            //self.dismiss(animated: false, completion:nil)
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }
        self.subView.isHidden = false
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        AudioPlayerManager.shared.stop()
    }
    
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    /// manageBtn : my plan button function
    ///
    /// - Parameter sender: Any
    @IBAction func manageBtn(_ sender: Any) {
        
        let safariVC = SFSafariViewController(url: NSURL(string: "https://apps.apple.com/account/subscriptions")! as URL)
        self.goToItunespage = true
        self.present(safariVC, animated: true, completion: nil)
        
        // UIApplication.shared.openURL(NSURL(string: "")! as URL)
        
    }
    
    /// getMyPlanList : for getting list of all plans
    func getMyPlanList(){
        
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            activityIndicator.startAnimating()
            ApiGateway.shared.getPlanLists() { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.activityIndicator.stopAnimating()
                        
                        let planListArray = output.myPlans?.myPlansList?.map({ return
                            MyPlanViewModel(myPlan: $0)
                        })
                        
                        self.myPlanViewModels.append(contentsOf: planListArray ?? [MyPlanViewModel]())
                        self.btnManage?.isHidden = false
                        self.btnManage?.backgroundColor = UIColor.buttonColor()
                        self.tableviewButtonConstraints?.constant = 0
                        self.tableView?.reloadData()
                    } else if let _ = error {
                        self.btnManage?.isHidden = true
                        self.tableviewButtonConstraints?.constant = -60
                        self.activityIndicator.stopAnimating()
                        self.showAlertInMyPlan(message: "No plan list to show.")
                    }
                }
            }
        }
        else{
            self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: Constant.No_INTERNET_MSG)
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
            }
            
        }
    }
    
    var planId = ""
    //
    /// sendReiptData : send and receipt with parameter
    ///
    /// - Parameters:
    ///   - data: Data
    ///   - completion: UploadReceiptCompletionNew
    public func sendRestoredReiptData(receipt data: Data, completion: @escaping UploadReceiptCompletionNew){
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.activityIndicator?.startAnimating()
        self.appD.restoreClick = ""
        //        if(self.appD.planId_array.count == 0){
        //               return
        //           }
        
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        //self.appd.planId_array[self.appd.externalId.indexes(of: "A")]
        
        
        var planListModel = PlanListModel()
        for index:Int in 0 ..< self.appD.subscriptionPlans.count{
            
            if(self.appD.subscriptionPlans[index].externalPlanId == self.appD.restoreProduct){
                planListModel = self.appD.subscriptionPlans[index]
            }
            
        }
        self.outSourceId = data.base64EncodedString()
        //        self.planId = self.appD.subscriptionPlans[self.appD.check_index].subscriptionPlanUuid ?? ""
        //        self.selectedPlanID = self.appD.subscriptionPlans[self.appD.check_index].externalProductId ?? ""
        //var check_index = self.appD.externalId.indexes(of: self.appD.restoreProduct)
        //print(check_index)
        let setSubscriptionActivationInput = SetSubscriptionActivationInput.init(token: ":app_token", planId: planListModel.subscriptionPlanUuid ?? "", deviceType: "3", outSourceUserId: data.base64EncodedString(), outSourcePlanId: planListModel.externalPlanId ?? "",pricingId: "",monetizationType: "1",contentUuid: "", externalPlanUuid: planListModel.externalPlanId ?? "", activePlanUuid: "", activePlanPricingUuid: "")
        
        let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
        ApiGateway.shared.setSubscriptionActivation(input: setSubscriptionActivationInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    
                    if output.code == 200{
                        DispatchQueue.main.async {
                            self.getMyPlanList()
                        }
                        UserDefaults.standard.set("true", forKey: "subscribed")
                        completion(.succ(("Success","")))
                        
                    }
                    
                    self.activityIndicator?.stopAnimating()
                } else {
                    
                    DispatchQueue.main.async {
                        self.activityIndicator?.stopAnimating()
                    }
                    completion(.fail(("Fail", "")))
                    
                }
            }
        }
    }
    
    func verifySubscriptionStatus(){
        
        self.outSourceId = UserDefaults.standard.string(forKey: "SourceID") ?? ""
        ApiGateway.shared.verifyReceipt(receiptData: self.outSourceId) { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    self.renualStatus = output.pendingRenewalInfo?[0].autoRenewStatus ?? ""
                    if self.renualStatus == "0"{
                        self.cancelSubscription()
                    }else{
                        return
                    }
                } else if let error = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    func cancelSubscription() {
        ApiGateway.shared.cancelSubscription() { (output, error) in
            DispatchQueue.main.async {
                if output != nil {
                    if output?.code == 200{
                        AlertUtility.init().showAlertDefault(vc: self, message: output?.message ?? "Cancel subscription Sucessfully")
                    }
                } else {
                    AlertUtility.init().showAlertDefault(vc: self, message: error?.errorDescription ?? "")
                    print("VD error :::: \(error?.errorDescription ?? "")")
                }
                // self.gotoIntentNetPage()
            }
        }
    }
    
    /// ReadAllNotification : for notification
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: post data as _succeeded and _msg
    
    
    
    
    @objc func backButtonPressed(_ sender:MyPlanViewController)
    {
        self.navigationController?.popViewController(animated: true)
        //self.dismiss(animated: true, completion: nil)
    }
    
    // MARK: - Table view data source
    
    func numberOfSectionsInTableView(tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        print("Clled:- \(plan_array.count)")
        return self.myPlanViewModels.count
    }
    
    @available(iOS 2.0, *)
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: MyPlanCell  = tableView.dequeueReusableCell(withIdentifier: "MyPlanCell", for: indexPath as IndexPath)as! MyPlanCell
        cell.myPlansViewModel = myPlanViewModels[indexPath.row]
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if UIDevice.current.userInterfaceIdiom == .pad{
            return planCancelled == true ?  130 :  160
        }
        if(myPlanViewModels[indexPath.row].status == "cancelled"){
            
            return 150
        }
        else{
            return 180
        }
    }
    
    @objc func buttonTapped() {
    }
}

extension MyPlanViewController {
    
    func showAlertInMyPlan(message: String){
        let alertController = UIAlertController(title: Constant.ALERT_TITLE_DEFAULT, message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: Constant.BUTTON_OK, style: UIAlertAction.Style.default) {
            UIAlertAction in
            
            //self.navigationController?.popViewController(animated: true)
        }
        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }
}
