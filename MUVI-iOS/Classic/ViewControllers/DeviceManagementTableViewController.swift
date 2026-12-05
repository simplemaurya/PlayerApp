//
//  DeviceManagementViewControllerTableViewController.swift
//  MUVI-iOS
//
//  Created by MUVI on 08/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit
import Alamofire
//import NVActivityIndicatorView
import Muvi6APISDK
class DeviceManagementTableViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    // Controller()
    var objectC = Controller()
    // device list array
    var deviceListArray: [DeviceViewModel] = [DeviceViewModel]()
    // activity indicator
    var activityIndicator : NVActivityIndicatorView!
    // device list array
    var deviceIdList :[String] = []
    // device name list array
    var deviceNameList :[String] = []
    // flag array
    var flag :[String] = []
    var controler = Muvi6ApiController()
    // tableview outlet
    @IBOutlet weak var deviceTableView: UITableView!
    // appdeligatec
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    // bar button
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    var targetName = ""
    var alertUtility = AlertUtility()
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false

    @IBAction func backAction(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        self.deviceTableView.register(UINib(nibName: "DeviceTableViewCell", bundle: nil), forCellReuseIdentifier: "DeviceTableViewCell")
        if let con = UserDefaults.standard.string(forKey: "manage_device"){
            self.title = con
        }else{
            self.title = "Manage Device"
        }
        
        self.navigationItem.accessibilityLabel = "page_title_manage_device"
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(DeviceManagementTableViewController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.deviceTableView.backgroundColor = UIColor.clear
        
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        
        self.manageDevice()
    }
    
    override func viewWillAppear(_ animated: Bool) {

    }
    
   

    
    
    /// dissmiss : for dismissal
    ///
    /// - Parameter sender: Any
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            
            if let c = self.objectC.task{
                if self.objectC.task.state == .completed || self.objectC.task.state == .running
                {
                    print("Satys its running")
                    self.objectC.task.cancel()
                }
            }
            self.dismiss(animated: false, completion: nil)
            
        })
        
    }
    
    
    
    
    /* get all device list function */
    /// manageDevice : for get all device list function
    func manageDevice(){
        if self.isInternetAvailable{
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.deviceListArray.removeAll()
            self.activityIndicator.startAnimating()
            //========
            ApiGateway.shared.getDevices() { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.activityIndicator.stopAnimating()
                        self.deviceListArray = (output.data?.deviceList?.map({
                            return DeviceViewModel(deviceModel: $0)
                        }) ?? [DeviceViewModel]())
                        self.deviceTableView.isHidden = false
                        self.deviceTableView.reloadData()
                        self.activityIndicator.stopAnimating()
                    } else if let _ = error {
                        self.activityIndicator.stopAnimating()
                    }
                }
            }
            //=======
          /*  self.objectC.getDeiveList(["authToken":self.appd.authToken,"user_id":id!, "device":deviceID,"lang_code":"en"], url: self.appd.appBaseUrl + "ManageDevices") { (succeeded: Bool, msg: String,_ data:[DeviceModel]) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    //UIApplication.shared.endIgnoringInteractionEvents()
                    self.activityIndicator.stopAnimating()
                    if (!succeeded)
                    {
                        if data.count == 0
                        {
                            self.deviceTableView.isHidden = true
                            
                            self.activityIndicator.stopAnimating()
                            if let con = UserDefaults.standard.string(forKey: "no_devices_available")
                            {
                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                                
                            }else{
                                self.view.makeToast(message: "No devices available for this user.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                                
                            }

                        }
                        
                    }
                    else
                    {
                        
                        
                        if data.count == 0
                        {
                            self.deviceTableView.isHidden = true
                            self.view.makeToast(message: UserDefaults.standard.string(forKey: "no_devices_available")!, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                            
                        }
                        else
                        {
                           // self.deviceListArray.append(contentsOf: data)
                            self.deviceListArray = data.map({return DeviceViewModel(deviceModel: $0)})
                            self.deviceTableView.isHidden = false
                            self.deviceTableView.reloadData()
                            self.activityIndicator.stopAnimating()
                            
                        }
                    }
                })
            }*/
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
        }
        
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    // MARK: - Table view data source
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        
        if self.deviceListArray.count > 0 {
            
            return self.deviceListArray.count
            
        }
        else{
            
            return 0
        }
        
    }
    
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       
        let cell: UITableViewCell? = nil
        
        self.targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(self.targetName)
        
        if self.deviceListArray.count > 0 {
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "DeviceTableViewCell", for: indexPath) as? DeviceTableViewCell
            cell?.selectionStyle = UITableViewCell.SelectionStyle.none
            cell?.accessibilityIdentifier = "device" + String(indexPath.row + 1)
            cell?.deviceId.accessibilityIdentifier = "device" + String(indexPath.row + 1)
            cell?.deviceName.accessibilityIdentifier = "device" + String(indexPath.row + 1)
            cell?.deleteDevice.accessibilityIdentifier = "deregister" + String(indexPath.row + 1)
            
            
            cell?.deleteDevice.tag = indexPath.row
             
            cell?.deleteDevice.addTarget(self, action: #selector(DeviceManagementTableViewController.removeDevice(_:)), for: .touchUpInside)
            //}
            cell?.deviceViewModel = deviceListArray[indexPath.row]
            
            return cell!
            
        }
        return cell!
    }
    
    /// removeDevice : Device list
    ///
    /// - Parameter sender: Button
    @objc func removeDevice(_ sender: UIButton)
    {
       
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            let stop_casting_alert = UserDefaults.standard.string(forKey: "stop_casting_alert") // ?? "Please stop casting before log out from app."
                             
                       if self.appd.isReadyToCast && self.appd.playedInChromecast == true || self.appd.isReadyToCast {
                                 
                                 
                       self.alertUtility.showAlertDefault(vc: self, message: stop_casting_alert ?? "")
                                 
                       }
                       else{
            activityIndicator.startAnimating()
            
            self.deRegisterDevice(d_id: self.deviceListArray[sender.tag].device ?? "")
            }
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    
    // for removing a part9culare device coding by santanu
    
    /// deRegisterDevice : for removing a part9culare device coding by santanu
    ///
    /// - Parameter d_id: String
    func deRegisterDevice(d_id:String){
        //=============
        ApiGateway.shared.deleteDevice(deviceUuid: d_id) { output, error in
            if let output = output {
                self.activityIndicator.stopAnimating()
                //if var con = UserDefaults.standard.string(forKey: "remove_device_request_succ")
                //Remove device request successful.
                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message: UserDefaults.standard.string(forKey: "remove_device_request_succ") , preferredStyle: UIAlertController.Style.alert)
                
                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                    self.activityIndicator.startAnimating()
                    self.manageDevice()
                }))
                self.present(alert, animated: true, completion: nil)
            } else if let error = error {
                self.activityIndicator.stopAnimating()
                if let con = UserDefaults.standard.string(forKey: "error_data_fetching"){
                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: nil)
                }else{
                    self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: nil)
                }
            }
        }
        //==============
        //UIApplication.shared.beginIgnoringInteractionEvents()
      /*  self.objectC.removeDevice(params: ["authToken":self.appd.authToken,"user_id":id!, "device":d_id,"lang_code":"en"], url: self.appd.appBaseUrl + "RemoveDevice") {
            (succeeded: Bool, msg: String) -> () in
            
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                //UIApplication.shared.endIgnoringInteractionEvents()

                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                    // alert showing if internet connection not available
                    
                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                    {
                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: nil)
                        
                    }else{
                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: nil)
                        
                    }
                }
                else
                {
                    
                    self.activityIndicator.stopAnimating()
                    //if var con = UserDefaults.standard.string(forKey: "remove_device_request_succ")
                    //Remove device request successful.
                    
                    let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message: UserDefaults.standard.string(forKey: "remove_device_request_succ") , preferredStyle: UIAlertController.Style.alert)
                    
                    alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                        self.activityIndicator.startAnimating()
                        self.manageDevice()
                    }))
                    self.present(alert, animated: true, completion: nil)
                    
                    
                }
                
            })
        }*/
        
    }
    
    

    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int){
        // view.tintColor = UIColor(hex: "#662D91", alpha: 1.0)
        //let header = UIView()
        let header = view as! UITableViewHeaderFooterView
        // header.textLabel?.textColor = UIColor(red: 184/255, green: 28/255, blue: 53/255, alpha: 1.0)
        
        self.targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(self.targetName)
        

            header.textLabel?.textColor = UIColor.buttonColor()
        
            header.contentView.backgroundColor = UIColor.appbackgroundColor()
       
        header.textLabel?.font = UIFont.lblHeader()//UIFont(name: "OpenSans", size: 20)!
        header.textLabel?.font = header.textLabel?.font.withSize(18)
    }
}

extension DeviceManagementTableViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.manageDevice()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}
