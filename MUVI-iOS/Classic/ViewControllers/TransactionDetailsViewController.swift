//
//  TransactionDetailsViewController.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 05/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
//import KFSwiftImageLoader
//import NVActivityIndicatorView
//import ASToast
import Alamofire
import WebKit


class TransactionDetailsViewController: UIViewController, UIGestureRecognizerDelegate{
    //, URLSessionDownloadDelegate, UIDocumentInteractionControllerDelegate
    // tnx date outlet
    @IBOutlet weak var transactionDate: UILabel!
    // tnx date order outlet
    @IBOutlet weak var transactionOrder: UILabel!
    // tnx amount outlet
    @IBOutlet weak var transactionAmount: UILabel!
    // tnx invoice outlet
    @IBOutlet weak var transactionInvoice: UILabel!
    // tnx status outlet
    @IBOutlet weak var transactionStatus: UILabel!
    // tnx plan outlet
    @IBOutlet weak var transactionPlan: UILabel!
    // tnx details outlet
    @IBOutlet weak var transactionDetailsHead: UILabel!
    // tnx date static outlet
    @IBOutlet weak var transactionDateStatic: UILabel!
    // tnx order static outlet
    @IBOutlet weak var transactionOrderStatic: UILabel!
    // tnx amount outlet
    @IBOutlet weak var transactionAmountStatic: UILabel!
    // tnx invoice outlet
    @IBOutlet weak var transactionInvoiceStatic: UILabel!
    // tnx status static outlet
    @IBOutlet weak var transactionStatusStatic: UILabel!
    // tnx plan static outlet
    @IBOutlet weak var transactionPlanStatic: UILabel!
    // download button
    @IBOutlet weak var download: UIButton!
    
    
    // date tnx string
    var dateTrans:String!
    // order tnx string
    var orderTrans:String!
    // amount tnx string
    var amountTrans:String!
    var currencySymbol:String!
    // invoice tnx string
    var invoiceTrans:String!
    // status tnnx string
    var statusTrans:String!
    // plan name string
    var planName:String!
    //id in string
    var id: String!
    // upload pdf string
    var urlpdf: String!
    // doc base url
    var docbaseurl:String!
    // activity indicator
    var activityIndicator:NVActivityIndicatorView!
    // appdeligate
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    // download task
    var downloadTask: URLSessionDownloadTask!
    // background session
    var backgroundSession: URLSession!
    // progress view
    var progressView: UIProgressView!
    // my data
    var myData:NSMutableData!
    // file name string
    var fileName:String!
    // download status
    var isDownload:Bool = false
    // file url
    var fileURL: URL!
    // web view
    var webView : WKWebView!
    // default language
    let defaultsLang = UserDefaults.standard
    
    var alertUtility = AlertUtility()
    override func canAutoRotate() -> Bool {
        return false
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.download.layer.cornerRadius = 5.0
        self.download.clipsToBounds = true
        
        
        docbaseurl =   self.appd.documentUrl + "docs/"
        func canAutoRotate() -> Bool {
            return false
            
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        let backButton = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(dissmiss))
        self.navigationItem.setLeftBarButtonItems([backButton], animated: true)
        
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController?.navigationBar.isTranslucent = false
        
        if self.defaultsLang.string(forKey: "transaction_detail") != nil {
            self.navigationItem.title = defaultsLang.string(forKey: "transaction_detail")!
            
        }
        else{
            self.navigationItem.title = "Transaction Details"
        }
        
        if self.defaultsLang.string(forKey: "transaction_detail") != nil {
            self.transactionDetailsHead.text = defaultsLang.string(forKey: "transaction_detail")!
        }
        else{
            self.transactionDetailsHead.text = "Transaction Details"
        }
        
        
        if self.defaultsLang.string(forKey: "transaction_date") != nil {
            self.transactionDateStatic.text = defaultsLang.string(forKey: "transaction_date")!
        }
        else{
            self.transactionDateStatic.text = "Transaction Date:"
        }
        
        if self.defaultsLang.string(forKey: "transaction_detail_order_id") != nil {
            self.transactionOrderStatic.text = defaultsLang.string(forKey: "transaction_detail_order_id")!
        }
        else{
            self.transactionOrderStatic.text = "Order:"
        }
        
        if self.defaultsLang.string(forKey: "amount") != nil {
            self.transactionAmountStatic.text = defaultsLang.string(forKey: "amount")!
        }
        else{
            self.transactionAmountStatic.text = "Amount:"
        }
        
        if self.defaultsLang.string(forKey: "invoice") != nil {
            self.transactionInvoiceStatic.text = defaultsLang.string(forKey: "invoice")!
        }
        else{
            self.transactionInvoiceStatic.text = "Invoice:"
        }
        
        if self.defaultsLang.string(forKey: "transaction_status") != nil {
            self.transactionStatusStatic.text = defaultsLang.string(forKey: "transaction_status")!
        }
        else{
            self.transactionStatusStatic.text = "Transaction Status:"
        }
        
        if self.defaultsLang.string(forKey: "plan_name") != nil {
            self.transactionPlanStatic.text = defaultsLang.string(forKey: "plan_name")!
        }
        else{
            self.transactionPlanStatic.text = "Plan Name:"
        }
        if self.defaultsLang.string(forKey: "view_details") != nil {
            self.download.setTitle(defaultsLang.string(forKey:"view_details")!, for: .normal)
        }
        else{
            self.download.setTitle("View details", for: .normal)
        }
        //
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        self.purchaseDetails()
        
        
        //        let backgroundSessionConfiguration = URLSessionConfiguration.background(withIdentifier: "backgroundSession")
        //        backgroundSession = Foundation.URLSession(configuration: backgroundSessionConfiguration, delegate: self, delegateQueue: OperationQueue.main)
        //        self.progressView.setProgress(0.0, animated: false)
        //        self.view.addSubview(progressView)
    }
    override func viewWillAppear(_ animated: Bool) {
        
        super.viewWillAppear(false)
        
        self.webView = WKWebView(frame: CGRect(x:20,y:68,width:self.view.frame.size.width-50, height:self.view.frame.size.height-100))
    }
    
    @objc func dissmiss()
    {
        self.dismiss(animated: true, completion: nil)
    }
    /// downloadFunc : for downloading
    ///
    /// - Parameter sender: Any
    @IBAction func downloadFunc(_ sender: Any) {
        
        
        
        /*let url = URL(string: "https://www.pdf-archive.com/2011/02/27/dummy/dummy.pdf")!
         downloadTask = backgroundSession.downloadTask(with: url)
         downloadTask.resume()*/
        //        self.getPDF()
        
        if Reachability.isConnectedToNetwork() == true {
            
            self.view.addSubview(self.webView)
            let tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
            tapBGGesture.delegate = self
            tapBGGesture.numberOfTapsRequired = 1
            tapBGGesture.cancelsTouchesInView = false
            self.view.addGestureRecognizer(tapBGGesture)
        }
        else{
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                self.alertUtility.showAlertDefault(vc: self, message: con)
            }else{
                
                self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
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
            self.postForDeletPdf(["authToken": self.appd.authToken,"filepath":self.urlpdf], url: self.appd.appBaseUrl +  "DeleteInvoicePath") { (succeeded: Bool, msg: String) -> () in
                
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
                        // JLToast.makeText("User data retrieved successfully", duration: 2.5).show()
                        DispatchQueue.main.async(execute: { () -> Void in
                            // Show the alert
                            
                            
                            
                            self.isDownload = false
                            // self.view.makeToast(message: "Successfully Delete", backgroundColor: nil, messageColor: nil)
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
    
    /// getPDF : pdf store
    func getPDF() {
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            
            activityIndicator.startAnimating()
            
            
            self.postForPdf(["authToken": self.appd.authToken,"id": id, "device_type":"app", "user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appd.appBaseUrl +  "GetInvoicePDF") { (succeeded: Bool, msg: String) -> () in
                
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
                        // JLToast.makeText("User data retrieved successfully", duration: 2.5).show()
                        DispatchQueue.main.async(execute: { () -> Void in
                            // Show the alert
                            
                            //                            self.view.makeToast(message: self.urlpdf, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                            self.downloadfile()
                            //self.deletFilepath()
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
    
    /// purchaseDetails : show purchase details
    func purchaseDetails() {
        
        let defaults = UserDefaults.standard
        
        
        let id = defaults.string(forKey: "id")
        
        
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            activityIndicator.startAnimating()
            //            self.registerUser()
            self.postForDetails(["authToken": self.appd.authToken, "id":self.id, "user_id": id!], url: self.appd.appBaseUrl +  "Transaction") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        
                        if let con = UserDefaults.standard.string(forKey: "try_again")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }
                        
                    }
                    else
                    {
                       
                        DispatchQueue.main.async(execute: { () -> Void in
                            // Show the alert
                            
                            self.transactionDate.text = self.dateTrans
                            self.transactionOrder.text = self.orderTrans
                            self.transactionPlan.text = self.planName
                            self.transactionAmount.text = self.currencySymbol + " " + self.amountTrans
                            self.transactionStatus.text = self.statusTrans
                            self.transactionInvoice.text = self.invoiceTrans
                           
                            
                        })
                    }
                    self.getPDF()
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
    
    /// postForPdf : post pdf file
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: post data as _succeeded and "_msg
    func postForPdf(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["id"], forHTTPHeaderField: "id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["device_type"], forHTTPHeaderField: "device_type")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
           
            var json:NSDictionary!
            
                do {
                    json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
               
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            self.urlpdf = parseJSON["section"] as? String
                            
                            postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
                }
                catch {
                    postCompleted(false, "Error")
            }
        })
        
        task.resume()
        
    }
    
    /// postForDeletPdf : for delete function
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: post data as _succeeded and _msg
    func postForDeletPdf(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
       
        
         request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["filepath"], forHTTPHeaderField: "filepath")
        
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
           
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
                if let parseJSON = json {
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            NSLog("3")
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            //self.urlpdf = parseJSON["section"] as? String
                            
                            postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                  
                    postCompleted(false, "Error")
                }
            }
            catch {
                 postCompleted(false, "Error")
            }
        })
        
        task.resume()
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if touch.view == self.webView{
            return false
        }
        return true
        
    }
    
    /// postForDetails : for posting details
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: get in _succeeded and _msg
    func postForDetails(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["id"], forHTTPHeaderField: "id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
                do {
                    json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            let myBoard: NSDictionary = parseJSON["section"] as? NSDictionary ?? NSDictionary()
                            if myBoard["payment_method"] != nil
                            {
                                //self.displayname = name as? String
                            }
                            else
                            {
                                //self.displayname = ""
                            }
                            //currencySymbol
                            
                            self.currencySymbol = myBoard["currency_symbol"] as? String ?? ""
                            if let transaction_status = myBoard["transaction_status"]
                            {
                                self.statusTrans = transaction_status as? String
                            }
                            else
                            {
                                self.statusTrans = ""
                            }
                            
                            if let transaction_date = myBoard["transaction_date"] as? String
                            {
                                self.dateTrans = transaction_date as? String
                            }
                            else
                            {
                                self.dateTrans = ""
                            }
                            if let amount = myBoard["amount"] as? String
                            {
                                self.amountTrans = amount
                            }
                            else
                            {
                                self.amountTrans = ""
                            }
                            
                            if let invoice_id = myBoard["invoice_id"] as? String
                            {
                                self.invoiceTrans = invoice_id
                            }
                            else
                            {
                                self.invoiceTrans = ""
                            }
                            
                            if let order_number = myBoard["order_number"]
                            {
                                self.orderTrans = order_number as? String
                            }
                            else
                            {
                                self.orderTrans = ""
                            }
                            
                            if let plan_name = myBoard["plan_name"] as? String
                            {
                                self.planName = plan_name
                            }
                            else
                            {
                                self.planName = ""
                            }
                            
                            postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
                }
                catch {
                     postCompleted(false, "Error")
            }
        })
        
        task.resume()
        
    }
    @objc func settingsBGTapped()
    {
        self.webView.removeFromSuperview()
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
        
      
        
        Alamofire.download(self.docbaseurl + self.urlpdf,to: destination)
            .downloadProgress { progress in
                print(progress.fractionCompleted)
                if progress.fractionCompleted < 0.05{
                   
                }
                else
                {
                    
                }
            }
            .responseData { response in
                if let data = response.result.value {
                    
                    
                    
                    DispatchQueue.main.async(execute: { () -> Void in
                        
                    
                        self.activityIndicator.stopAnimating()
                      
                        self.webView.loadFileURL(self.fileURL, allowingReadAccessTo: self.fileURL)
                      
                        self.isDownload = true
                        if(self.isDownload){
                            
                            self.deletFilepath()
                            
                        }
        
                    })
                    
                   
                }
        }
        
        
        
    }
    
    /// didRotate : for rotation
    ///
    /// - Parameter fromInterfaceOrientation: UIInterfaceOrientation
    override func didRotate(from fromInterfaceOrientation: UIInterfaceOrientation) {
        
            self.webView = WKWebView(frame: CGRect(x:20,y:68,width:self.view.frame.size.width-40, height:self.view.frame.size.height-40))
            self.webView.loadFileURL(self.fileURL, allowingReadAccessTo: self.fileURL)
            self.view.addSubview(self.webView)
      
        
    }
    
}
