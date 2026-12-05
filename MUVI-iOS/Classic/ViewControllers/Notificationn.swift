//
//  Notificationn.swift
//  FirstDigital
//
//  Created by rasbor on 24/08/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import NVActivityIndicatorView
//import ASToast
class Notificationn: UIViewController,UITableViewDelegate,UITableViewDataSource {

    @IBOutlet weak var tableView: UITableView!
    //Notification Array
    var noti_array:[String] = [String]()
    var activityIndicator:NVActivityIndicatorView!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var deviceID:String!
    var mainPageComing:String!
    var window: UIWindow?
    var alertUtility = AlertUtility()
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.title = UserDefaults.standard.object(forKey: "notification_title") as? String
        self.tableView.estimatedRowHeight = 52.0
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.isOpaque = false
        self.tableView.backgroundView = nil
        
        self.tableView.register(UINib(nibName: "NotificationCell", bundle: nil), forCellReuseIdentifier: "NotificationCell")
        self.tableView.delegate = self
        self.tableView.dataSource = self
        
        let imageViewRight:UIImageView = UIImageView()
        imageViewRight.frame = CGRect(x:0, y:15, width:20, height:20)
        let rightImage:UIImage = UIImage(named: "back_icon")!
        imageViewRight.image = rightImage
        //put the imageView inside a uiview
        let rightView:UIView = UIView()
        rightView.frame = CGRect(x:0, y:0, width:45, height:45)
        rightView.addSubview(imageViewRight)
       
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        let backButton = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(Notificationn.backButtonPressed(_:)))
        backButton.accessibilityIdentifier = "back"
        navigationItem.setLeftBarButton(backButton, animated: false)
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        self.deviceID = self.getUniqueDeviceIdentifierAsString()
        self.getNotification()
        
    }
    
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    /// getNotification : function for getting Notification
    /// - Returns: Void
    func getNotification(){
        
        if self.isInternetAvailable {
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            activityIndicator.startAnimating()
            var userId:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                userId = con
            }
            self.deviceID = getUniqueDeviceIdentifierAsString()
            self.ReadAllNotification(["authToken": self.appD.authToken,"device_id": self.deviceID,"user_id":userId], url: self.appD.appBaseUrl +  "NotificationLists") { (succeeded: Bool, msg: String) -> () in
                
                DispatchQueue.main.async(execute: { () -> Void in
                   
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: "No notification found.")
 
                    }
                    else
                    {
                        self.tableView.reloadData()
                        self.ReadAllNotice()
                    }
                    
                    
                })
            }
            
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    /// ReadAllNotice : function for reading all notification
    /// - Returns: Void
    func ReadAllNotice(){
        if self.isInternetAvailable {
            self.view.addSubview(activityIndicator)
            //activityIndicator.startAnimating()
            self.deviceID = getUniqueDeviceIdentifierAsString()
            self.ReadAllNotices(["authToken": self.appD.authToken,"device_id": self.deviceID], url: self.appD.appBaseUrl +  "ReadAllNotification") { (succeeded: Bool, msg: String) -> () in
              
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        
                    }
                    else
                    {
                        
                    }

                })
            }
            
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    /// ReadAllNotices : function for posting all Notification
    /// - Parameter _params: Allows Dictionary
    /// - Parameter url: Allows String
     /// - Parameter postCompleted: Returns Succeeded and Msg
    /// - Returns: Void
    func ReadAllNotices(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())
        
    {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        //Data set
        
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        
        self.deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(String(describing: deviceID))")
        
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                return
            }
           
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
                if let parseJSON = json {
                  
                    if let success = parseJSON["code"] as? NSNumber {
                        if success == 200{
                            
                            let defaults = UserDefaults.standard
                          
                            defaults.set(0, forKey: "countt")
                            
                            
                            print("sucess")
                            print(UserDefaults.standard.integer(forKey: "countt"))
                        }else{
                            postCompleted(false, "Data Received")
                        }
                        
                        postCompleted(true, "Data Received")
                        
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
    
    /// ReadAllNotification : function for Posting Notification
    /// - Parameter _params: Allows Dictionary
    /// - Parameter url: Allows String
    /// - Parameter postCompleted: Returns Succeeded and Msg
    /// - Returns: Void
    func ReadAllNotification(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())
        
    {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        self.deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(String(describing: deviceID))")
        //Data set
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")

        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
          request.setValue(deviceID, forHTTPHeaderField: "device_id")
        
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        let jsonParameter: [String: Any] = ["authToken": self.appD.authToken,
//                                            "device_id":deviceID,
//
//                                            "country":UserDefaults.standard.string(forKey: "countryRestrictionValue") ?? ""]
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
//        } catch let error {
//
//            print(error.localizedDescription)
//
//        }
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
           
                if let parseJSON = json {
                    
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? NSNumber {
                        if success == 200{
                            if(parseJSON["notifyList"] == nil){
                                postCompleted(false, "Error")
                            }
                            else{
                                let myBoard:NSArray = parseJSON["notifyList"] as? NSArray ?? NSArray()
                                for index:Int in 0 ..< myBoard.count
                                {
                                    let mytemp = myBoard[index] as? NSDictionary ?? NSDictionary()
                                    self.noti_array.append(mytemp["message"] as? String ?? "")
                                    self.noti_array.reverse()
                                    
                                    
                                }
                                
                                
                            }
                        }
                        
                        postCompleted(true, "Data Received")
                        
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
    
    /// getUniqueDeviceIdentifierAsString : function for getting uniqueIdentifier
    /// - Returns: String
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        var strApplicationUUID = ""
        if let c = SAMKeychain.password(forService: appName, account: "incoding")
        {
            strApplicationUUID = c
            return strApplicationUUID
            
        }
        else{
            strApplicationUUID = (UIDevice.current.identifierForVendor?.uuidString)!
            SAMKeychain.setPassword(strApplicationUUID, forService: appName, account: "incoding")
        }
        return strApplicationUUID
    }
    
    
    @objc func backButtonPressed(_ sender:Notificationn)
    {
        
        print("sujit hahakkkk")
        print(UserDefaults.standard.integer(forKey: "countt"))
        print("sujit haha")
        //print(mainPageComing)
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        self.dismiss(animated: true, completion: nil)
        
    }
    
    // MARK: - Table view data source
    
    func numberOfSectionsInTableView(tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        print("Clled:- \(noti_array.count)")
        return noti_array.count
    }
    
    @available(iOS 2.0, *)
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       
        let cell: NotificationCell  = tableView.dequeueReusableCell(withIdentifier: "NotificationCell", for: indexPath as IndexPath)as! NotificationCell
        
        cell.backgroundColor = UIColor.appbackgroundColor()
        cell.noti_label.text = noti_array[indexPath.row]
       
        return cell
        
    }
    
    
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    
}

extension Notificationn: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.noti_array.removeAll()
            self.getNotification()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
