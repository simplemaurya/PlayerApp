//
//  PurchaseHistoryViewController.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 05/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit

import Alamofire
import WebKit
import Muvi6APISDK

class PurchaseHistoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIGestureRecognizerDelegate{
    // tableview outlet
    @IBOutlet weak var purchaseTableView: UITableView!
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
    // searchbar
    var searchBar:UISearchBar = UISearchBar()
    // search status
    var isSearchOn = false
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
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var alertUtility = AlertUtility()
    var purchaseViewModels = [PurchaseHisViewModel]()
    
    //AOD Miniview
    @IBOutlet weak var AudioView: UIView!
    var subView = UIView()
    var posterUrl:String = ""
    var name:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()

        self.purchaseTableView.register(UINib(nibName: "PurchaseCell", bundle: nil), forCellReuseIdentifier: "PurchaseCell")
        let backButton = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(dissmiss))
        self.navigationItem.accessibilityLabel = "page_title_purchase_history"
        self.navigationItem.setLeftBarButtonItems([backButton], animated: true)
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()

        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(), NSAttributedString.Key.foregroundColor: UIColor.navBarItemColorChange()]

        if self.defaultsLang.string(forKey: "purchase_history") != nil {
            self.navigationItem.title = defaultsLang.string(forKey: "purchase_history")!
        }
        else{
            self.navigationItem.title = "Purchase History"
        }
        docbaseurl =   self.appd.documentUrl + "docs/"
        func canAutoRotate() -> Bool {
            return false

        }

        self.navigationController?.navigationBar.isTranslucent = false

        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]


        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)

        self.view.backgroundColor = UIColor.appbackgroundColor()

        getPurchaseDetails()
        
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
       
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if AudioPlayerManager.shared.isPlaying() {
            setupAudioMiniView()
        } else {
            AudioView.isHidden = true
            self.subView.isHidden = true
        }
    }
    
    //called when no AudioUrl found for content
    @objc func showMiniView() {
        print("called noti")
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }
        self.subView.isHidden = false
        AudioView.isHidden = false
    }
    
    @objc func hideMiniView() {
        AudioView.isHidden = true
        self.subView.isHidden = true
        AudioPlayerManager.shared.stop()
    }
    
    func setupAudioMiniView(){
        AudioView.isHidden = false
        self.subView.isHidden = false
        
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        initialViewcontroller.posterUrl = self.posterUrl
        initialViewcontroller.name = self.name
        initialViewcontroller.genre = self.appd.genre
        let def = UserDefaults.standard
        def.setValue("no", forKey: "comingNow")
        def.synchronize()
        addChild(initialViewcontroller)
        initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        AudioView.addSubview(initialViewcontroller.view)
        NSLayoutConstraint.activate([
            initialViewcontroller.view.leadingAnchor.constraint(equalTo: AudioView.leadingAnchor),
            initialViewcontroller.view.trailingAnchor.constraint(equalTo: AudioView.trailingAnchor),
            initialViewcontroller.view.topAnchor.constraint(equalTo: AudioView.topAnchor),
            initialViewcontroller.view.bottomAnchor.constraint(equalTo: AudioView.bottomAnchor)
        ])
        
        initialViewcontroller.didMove(toParent: self)
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if touch.view == self.webView{
            return false
        }
        return true
        
    }
    @objc func dissmiss()
    {
        self.navigationController?.popViewController(animated: true)
//        self.dismiss(animated: true, completion: nil)
    }
    override func canAutoRotate() -> Bool {
        return false
    }
    
    /// getPurchaseDetails : purchase details
    func getPurchaseDetails() {
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
       // print("USERID:\(defaultsLang.string(forKey: "id")!)")
        
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            activityIndicator.startAnimating()
            ApiGateway.shared.paymentHistory { output, Error in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    
                    if output.paymentHistory?.paymentHistoryList?.count == 0
                    {
                        self.purchaseTableView?.isHidden = true
                        self.noPurchaseHistoryAlert(message: Error?.errorDescription ?? "No purchase History to show")
                    }else{
                        
                        self.purchaseViewModels = output.paymentHistory?.paymentHistoryList?.map({ return PurchaseHisViewModel(purchaseModel: $0)
                            
                        }) ?? [PurchaseHisViewModel]()
                        
                        print("Content Array :-\(self.contentListArray.count)")
                        
                        self.purchaseTableView?.isHidden = false
                        self.purchaseTableView?.reloadData()
                        self.purchaseTableView?.layoutIfNeeded()
                        self.activityIndicator.stopAnimating()
                    }
                }else{
                    self.noPurchaseHistoryAlert(message: Error?.errorDescription ?? "No purchase History to show")
                }
            }
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
        
    }
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.purchaseViewModels.count
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        // let cell: UITableViewCell? = nil
        print(indexPath.row)
        
        print("row coming")
        let cell = tableView.dequeueReusableCell(withIdentifier: "PurchaseCell", for: indexPath) as! PurchaseCell
        
        
        ///download receipt button
        cell.downloadReceiptButton.isHidden = true
        cell.downloadReceiptButton.setFATitleColor(color: UIColor.textColor())
        cell.downloadReceiptButton.setFAIcon(icon: .FACloudDownload, iconSize: 25, forState: .normal)
        cell.downloadReceiptButton.tag = indexPath.row
        cell.downloadReceiptButton.addTarget(self, action:  #selector(self.downloadButtonClicked(_:)), for: .touchUpInside)
       
        cell.purchaseViewModel = self.purchaseViewModels[indexPath.row]
        
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 170//160
        
  
    }
    
    @objc func downloadButtonClicked(_ sender: UIButton){
   
        if Reachability.isConnectedToNetwork() == true {
            let id = self.purchaseViewModels[sender.tag].id
            
            
            self.getPDF(id: id)
            
        }
        else{
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
            self.alertUtility.showAlertDefault(vc: self, message: con)
                
            }
            else{
            self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
            }
            
        }
        
        
        
    }
    
    @objc func settingsBGTapped()
    {
        self.webView.removeFromSuperview()
    }
    
    ///MARK:- functionality for downloading pdf file
    /// getPDF : pdf store
    func getPDF(id: String) {
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            
            activityIndicator.startAnimating()
            
            
            
            self.objectC.postForPdf(["authToken": self.appd.authToken,"id": id, "device_type":"app", "user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appd.appBaseUrl +  "GetInvoicePDF") { (succeeded: Bool, msg: String, urlpdf: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }
                        
                    }
                    else
                    {
                       self.urlpdf = urlpdf
                        DispatchQueue.main.async(execute: { () -> Void in
                          
                            
                            self.downloadfile()
                            
                        })
                    }
                    
                })
            }
            
            
        }
        else{
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                self.alertUtility.showAlertDefault(vc: self, message: con)
                
            }
            else{
                self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
            }
           
            activityIndicator.stopAnimating()
            
        }
        
        
    }
    /// downloadfile : downloading file details
    func downloadfile(){
        
        print("comming here to download")
        
        self.activityIndicator.startAnimating()
        
        let destination: DownloadRequest.DownloadFileDestination = { _, _ in
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            self.fileURL = documentsURL.appendingPathComponent(documentsURL.absoluteString + self.urlpdf)
            print("File Url:-\(String(describing: self.fileURL))")
            return (self.fileURL, [.removePreviousFile, .createIntermediateDirectories])
            
            
        }
        
        // self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
        
        Alamofire.download(self.docbaseurl + self.urlpdf,to: destination)
            .downloadProgress { progress in
                print(progress.fractionCompleted)
                if progress.fractionCompleted < 0.05{
                    // downloadProgress.setProgress(0.1, animated: true)
                }
                else
                {
                   
                }
            }
            .responseData { response in
                if let data = response.result.value {
                    
                    
                    
                    DispatchQueue.main.async(execute: { () -> Void in
                        
                     
                        
                        self.activityIndicator.stopAnimating()
                        
                        
                       
                            print("webview coming here")
                           
                            self.webView = WKWebView(frame: CGRect(x:20,y:68,width:self.view.frame.size.width-50, height:self.view.frame.size.height-100))
                            self.webView.loadFileURL(self.fileURL, allowingReadAccessTo: self.fileURL)
                            self.view.addSubview(self.webView)
                            let tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
                            tapBGGesture.delegate = self as UIGestureRecognizerDelegate
                            tapBGGesture.numberOfTapsRequired = 1
                            tapBGGesture.cancelsTouchesInView = false
                            self.view.addGestureRecognizer(tapBGGesture)
                      
                       
                        
                        self.isDownload = true
                        if(self.isDownload){
                            
                            self.deletFilepath()
                            
                        }
             
                    })
                    
                
                }
        }
        
        
        
    }
    /// deletFilepath : for delete invoice
    func deletFilepath() {
        //{"code":200,"status":"OK","msg":"Successfully Delete"}
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            activityIndicator.startAnimating()
            //            self.registerUser()
            self.objectC.postForDeletPdf(["authToken": self.appd.authToken,"filepath":self.urlpdf], url: self.appd.appBaseUrl +  "DeleteInvoicePath") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }
                        
                    }
                    else
                    {
                       
                        DispatchQueue.main.async(execute: { () -> Void in
                      
                            
                            
                            
                            self.isDownload = false
                            
                        })
                    }
                    
                })
            }
            
            
        }
        else{
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                self.alertUtility.showAlertDefault(vc: self, message: con)
            }else{
                
                self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
            }
            activityIndicator.stopAnimating()
            
        }
        
        
    }
    
    
}

extension PurchaseHistoryViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            getPurchaseDetails()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}

extension PurchaseHistoryViewController {
    func noPurchaseHistoryAlert(message: String) {
        let alertController = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "Ok", style: UIAlertAction.Style.default) {
            UIAlertAction in
            print("OK Pressed")
            //self.navigationController?.popViewController(animated: true)
        }
        alertController.addAction(okAction)
        self.present(alertController, animated: true, completion: nil)
    }
}
