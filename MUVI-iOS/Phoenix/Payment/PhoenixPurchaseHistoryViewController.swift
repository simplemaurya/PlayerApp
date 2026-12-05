//
//  PhoenixPurchaseHistoryViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 09/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit

import Alamofire
import WebKit
import Muvi6APISDK

class PhoenixPurchaseHistoryViewController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var purchaseHistoryTableView: UITableView!
    @IBOutlet weak var tableViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var noPurchaseLabel: UILabel!
    
    // activity indicator
    var activityIndicator:NVActivityIndicatorView!
    // appdeligate
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    //changed for commitsatya is commiting
    // main array
    var mainArray = [NSArray]()
    // controller()
    var objectC = Controller()
    // no of item
    var itemCount:String!
    
    // content list array
    var contentListArray: [PurchaseModel] = [PurchaseModel]()
    // default language
    let defaultsLang = UserDefaults.standard
    // language choose
    var langChoose:String!
    // purchase history
    var purchaseHistoryArray = ["1234567","234567","09876","1234567","234567","09876","1234567","234567","09876"]
    // upload pdf string
    var urlpdf: String!
    // doc base url
    var docbaseurl:String!
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    // file name string
    var fileName:String!
    // download status
    var isDownload:Bool = false
    // file url
    var fileURL: URL!
    // web view
    var webView : WKWebView!
    
    var controler = Muvi6ApiController()
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var alertUtility = AlertUtility()
    var purchaseViewModels = [PurchaseHisViewModel]()
    
    
    //View Model
    let paymentViewModel = PaymentViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.initialSetUp()
        self.setUpTableView()
        self.setupNavigationController()
        self.setUpCallBack()
    }
    
    //MARK: - Initial Setup For The View
    private func initialSetUp(){
        self.setBackgroundColor()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        docbaseurl = self.appd.documentUrl + "docs/"
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.noPurchaseLabel.isHidden = true
        
        //Purchase History
        self.paymentViewModel.getPurchaseHistory()
      self.changeStatusBarStyle()
        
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
  override var preferredStatusBarStyle: UIStatusBarStyle {
    return appd.statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appd.themeType {
    case 0: appd.statusBarStyle = .lightContent
    case 1: appd.statusBarStyle = .default
      default: break
    }
    setNeedsStatusBarAppearanceUpdate()
}
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
//        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.updateTabbarStickyPlayerView()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.updateAudioMiniViewForProfile()
    }
    
    //MARK: - Setup Navigation Controller
    func setupNavigationController(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.backgroundColor = .clear
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.PURCHASE_HISTORY), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    //MARK: - Back Action
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - Setup Table View
    func setUpTableView(){
        self.purchaseHistoryTableView.delegate = self
        self.purchaseHistoryTableView.dataSource = self
        self.purchaseHistoryTableView.backgroundColor = .clear
        self.purchaseHistoryTableView.register(UINib(nibName: Storyboard.PHOENIX_PURCHASEHISTORY_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_PURCHASEHISTORY_CELL)
        self.purchaseHistoryTableView.separatorColor = UIColor.placeHolderColor()
        //self.tableViewTopConstraint.constant = -2.0
    }
    
    //MARK: - Call Backs
    func setUpCallBack(){
        //No Internet Alert
        self.paymentViewModel.showNoInternetAlert = { success in
            if success {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION))
            }
        }
        
        //Show Alert
        paymentViewModel.showalert = { success in
            if success {
                //self.noPurchaseHistoryAlert(message: "No Purchase History")
                //self.view.makeToast(message: "No Purchase History", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                
                self.noPurchaseLabel.isHidden = false
                self.noPurchaseLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_PURCHASE_HISTORY)
                self.noPurchaseLabel.textColor = UIColor.textColor()
                self.noPurchaseLabel.backgroundColor = UIColor.clear
                self.noPurchaseLabel.font = UIFont.lblNormal().withSize(17)
            }
        }
        
        //Reload Collection View
        paymentViewModel.reloadTableView = { success in
            if success {
                self.purchaseHistoryTableView.reloadData()
            }
        }
        
        //Activity Indicator
        paymentViewModel.showActivityIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
    }
    
    func configPurchaseHistoryCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixPurchaseHistoryTableViewCell {
        let cell : PhoenixPurchaseHistoryTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_PURCHASEHISTORY_CELL, for: indexPath) as! PhoenixPurchaseHistoryTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.purchaseViewModel = self.paymentViewModel.purchaseViewModels[indexPath.row]
        return cell
    }
    
    //Purchase History Alert
    func noPurchaseHistoryAlert(message: String) {
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: UIAlertAction.Style.default) {
            UIAlertAction in
            print("OK Pressed")
            //self.navigationController?.popViewController(animated: true)
        }
        alertController.addAction(okAction)
        self.present(alertController, animated: true, completion: nil)
    }
}

extension PhoenixPurchaseHistoryViewController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.paymentViewModel.purchaseViewModels.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        return self.configPurchaseHistoryCell(tableView, cellForRowAt: indexPath)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 115
    }
}

extension PhoenixPurchaseHistoryViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
            }
            
            //Get Purchase History
            self.paymentViewModel.getPurchaseHistory()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}
