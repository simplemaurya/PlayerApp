//
//  UploadsViewController.swift
//  MUVI-iOS
//
//  Created by Sujit on 27/07/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import ASToast
//import NVActivityIndicatorView
class UploadsViewController:UIViewController,UINavigationControllerDelegate,ActionBarNavControllerDelegate,UIGestureRecognizerDelegate, FloatyDelegate
{
    let apiQueue = OperationQueue()
    
    //Boolean type varriable for set poster image
    var isPosterSet = false
    var willStopLoading: Bool = false
    // list of content array
    var contentListArray: [ContentY] = [ContentY]()
    // used for content category
    var category: String = ""
    // used for language selection
    var langChoose:String!
    var contentType:String!
    var index:Int! = 0
    // offset number variable
    var offsetNumber = 1;
    //@IBOutlet weak var bottomflotyview: NSLayoutConstraint!
    // limit number variable
    var limitNo = 10
    // Contains main Array
    var mainArray = [NSArray]()
    // contains Controller()
    var objectC = Controller()
    // Appdeligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // Activity indicator variable
    var activityIndicator :NVActivityIndicatorView!
    // Number of items variable
    var itemCount:String!
    
    // var navController:ActionBarNavController!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var headerConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var tableViewBottomHeight: NSLayoutConstraint!
    @IBOutlet weak var footerView: UIView!
    @IBOutlet weak var UploadContentbtn: UIButton!
    
    @IBOutlet weak var action: UILabel!
    @IBOutlet weak var contentName: UILabel!
    @IBOutlet weak var LiveContentbtn: UIButton!
    var navController:ActionBarNavController!
    // used for checking menu show or hide
    var menuShow: Bool = false
   
    // used for left bar button
    var leftBarButton: ENMBadgedBarButtonItem?
    // used for notification count
    var noti_count = 0
    // used for notification
    var notify:String!
    // used for tap gesture recogniser
    var tapBGGesture: UITapGestureRecognizer!
    //AOD Miniview
    //var subView = UIView()
    
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var searchButton: UIBarButtonItem!
    var comingfrom : String = ""
    var window:UIWindow!
    var filterButton: UIBarButtonItem!
    let defaultsLang = UserDefaults.standard
    var orderlist: String = "lastupload"
    var geneList: String = ""
    var commingFromMetadata = false
    var alertUtility = AlertUtility()
    
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var Allbtn: UIButton!
    @IBAction func Allbtnclicked(_ sender: Any) {
        self.Allbtn.setTitleColor(UIColor.red, for: .normal)
        self.Livebtn.setTitleColor(UIColor.white, for: .normal)
        self.Offlinebtn.setTitleColor(UIColor.white, for: .normal)
    }
    @IBOutlet weak var floatyView: Floaty!
    @IBAction func Livebtnclicked(_ sender: Any) {
        self.Allbtn.setTitleColor(UIColor.white, for: .normal)
        self.Livebtn.setTitleColor(UIColor.red, for: .normal)
        self.Offlinebtn.setTitleColor(UIColor.white, for: .normal)
    }
    @IBOutlet weak var Livebtn: UIButton!
    @IBOutlet weak var Offlinebtn: UIButton!
    
    var localPermalink = ""
    var categoryLists: [CategoryListModel] = [CategoryListModel]()
    
    var stringValueGenre = ""
    var stringCategoryValue = ""
    var checkCategory = false
    
    // var floaty = Floaty()
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    
    var categoryIds:[String] = [String]()
    var categoryNames:[String] = [String]()
    
    @IBAction func Offlinebtnclicked(_ sender: Any) {
        self.Allbtn.setTitleColor(UIColor.white, for: .normal)
        self.Livebtn.setTitleColor(UIColor.white, for: .normal)
        self.Offlinebtn.setTitleColor(UIColor.red, for: .normal)
        
        
        
    }
    @IBAction func UploadContentbtnclicked(_ sender: Any) {
        let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "UploadContentViewController") as! UploadContentViewController
        
        let navBar = ActionBarNavController(rootViewController: mainViewController)
        navBar.modalPresentationStyle = .fullScreen
        self.present(navBar, animated: false, completion: nil)
    }
    
    //    @IBAction func LiveContentbtnclicked(_ sender: Any) {
    //        let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "LiveVideoUploadMetadata") as! LiveVideoUploadMetadata
    //
    //        let navBar = ActionBarNavController(rootViewController: mainViewController)
    //
    //        self.present(navBar, animated: false, completion: nil)
    //    }
    
    override func viewDidLoad() {
        
        print(contentType ?? "")
        
        UserDefaults.standard.removeObject(forKey: "SavedCategoryArrayFilter")
        UserDefaults.standard.removeObject(forKey: "SavedCategoryNameFilter")
        
        if self.commingFromMetadata {
            contentType = UserDefaults.standard.string(forKey: "localPermalink")
            
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(self.activityIndicator)
        self.stackView.isHidden = true
        self.headerView.isHidden = true
        self.navigationController?.navigationBar.isTranslucent = false
        // self.window = UIWindow(frame: UIScreen.main.bounds)
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableViewBottomHeight.constant = 0
        self.headerConstraint.constant = 2
        //        self.stackView.layer.borderWidth = 5.0
        //        self.stackView.layer.borderColor = UIColor.gray.cgColor
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        contentName.accessibilityIdentifier = "content_name"
        action.accessibilityIdentifier = "action"
        self.navigationItem.accessibilityLabel = "page_title_my_uploads"
        
        if let con = UserDefaults.standard.string(forKey: "my_uploads")
        {
            self.navigationItem.title = con
        }else{
            self.navigationItem.title = "My Uploads"
        }
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        // add menu button
        
        button1 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain,target: self , action: #selector(UploadsViewController.dissmiss(_:)))
        button1.accessibilityIdentifier = "back"
        navigationItem.setLeftBarButton(button1, animated: false)
        
        //add option button
        //  button2 =  UIBarButtonItem(image: UIImage(named: "option"), style: .plain, target: self , action: #selector(UploadsViewController.dissmiss(_:)))
        
        // add menu button
        filterButton = UIBarButtonItem(image: UIImage(named: "funnel"), style: .plain, target: self, action: #selector(UploadsViewController.filterOption(_:)))
        
        //added by dipya for tags
        filterButton.accessibilityIdentifier = "filter"
        
        
        //Badge Notification added by Debashish
        let image = UIImage(named: "notification")
        let button4 = UIButton(type: .custom)
        if let knownImage = image {
            button4.frame = CGRect(x: 0.0, y: 0.0, width: knownImage.size.width, height: knownImage.size.height)
        }
        else {
            button4.frame = CGRect.zero;
        }
        
        button4.setBackgroundImage(image, for: UIControl.State())
        button4.addTarget(self,
                          action: #selector(ViewAllController.gotoNotification(_:)),
                          for: UIControl.Event.touchUpInside)
        
        //added by dipya for tags
        button4.accessibilityIdentifier = "notify_bell"
       
        let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(noti_count)")
        leftBarButton = newBarButton
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            noti_count = 0
        }
        //noti_count = noti_count + 1
        leftBarButton?.badgeValue = "\(noti_count)"
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
//        if  UIDevice.current.deviceType == .iPhoneX ||
//            UIDevice.current.deviceType == .iPhoneXS ||
//            UIDevice.current.deviceType == .iPhoneXSMax ||
//            UIDevice.current.deviceType == .iPhoneXR {
//            self.subView.frame = CGRect(x: 0, y: UIScreen.main.bounds.size.height - 150, width: UIScreen.main.bounds.size.width, height: 60)//70   145
//        }
//        else{
//            self.subView.frame = CGRect(x: 0, y: UIScreen.main.bounds.size.height - 120 , width: UIScreen.main.bounds.size.width, height: 60)//113
//        }
//        self.view.addSubview(self.subView)
        //===
        
        //add search button
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(UploadsViewController.searchOption(_:)))
        searchButton.accessibilityIdentifier = "search"
        //leftBarButton!,
        self.navigationItem.setRightBarButtonItems([searchButton,filterButton], animated: false)
        
        //register cell for tableview
        // tableView.register(UploadCell.self, forCellReuseIdentifier: "UploadCell")
        self.tableView.register(UINib(nibName: "UploadCell", bundle: nil), forCellReuseIdentifier: "UploadCell")
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.contentName.textColor = UIColor.textColor()
        self.action.textColor = UIColor.textColor()
        self.headerView.backgroundColor = UIColor.buttonColor()
        self.footerView.backgroundColor = UIColor.buttonColor()
        // self.UploadContentbtn.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 5.0, right: 0.0)
        self.UploadContentbtn.layer.cornerRadius = 5.0
        self.UploadContentbtn.clipsToBounds = true
        //        self.LiveContentbtn.layer.cornerRadius = 5.0
        //        self.LiveContentbtn.clipsToBounds = true
        //FAPlusCircle
        
        self.UploadContentbtn.setFATitleColor(color: UIColor.buttonColor())
        // cell.Editbtn.setFAIcon(icon: .FAPencil, iconSize: 15, forState: .normal)
        self.UploadContentbtn.setFAText(prefixText: "", icon: FAType.FAPlusCircle,
                                        postfixText: "  " + "Upload Content", size: 15, forState: .normal)
        
        self.contentName.text = "   " + UserDefaults.standard.string(forKey: "content_name")!
        self.action.text = UserDefaults.standard.string(forKey: "label_action")
        
        
        
        self.action.font = UIFont.headerlable()
        self.contentName.font = UIFont.headerlable()
        
//        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
//        tapBGGesture.delegate = self
//        tapBGGesture.numberOfTapsRequired = 1
//        tapBGGesture.cancelsTouchesInView = false
//        self.view.addGestureRecognizer(tapBGGesture)
        
        layoutFAB()
        
        
        
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.categoryValue(_:)), name: NSNotification.Name(rawValue: "FilterUGCValue"), object: nil)
        if Reachability.isConnectedToNetwork() == true{
            
            
            let getCategorList = BlockOperation {
                self.getCategoryList()
            }
            let uploadContent = BlockOperation {
                self.ContentListFunc(cat: self.stringValueGenre)
            }
            
            apiQueue.addOperation(getCategorList)
            apiQueue.addOperation(uploadContent)
        }
        else{
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.dismiss(animated: true, completion: nil)
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            // Connect to internet and and choose any sorting option to reload.
            self.stackView.isHidden = true
            self.tableView?.isHidden = true
        }
        
        
    }
    
    
    // MARK: - SetCategory
    /// categoryValue : used for selected category
    ///
    /// - Parameter notification: NSNotification
    @objc func categoryValue(_ notification:NSNotification)
    {
        self.checkCategory = true
        let dict = notification.object as! NSDictionary
        let receivedgenre = dict["category"] as! [String]
        //categoryName
        let categoryName = dict["categoryName"] as! [String]
        
        stringValueGenre = receivedgenre.joined(separator: ",")
        stringCategoryValue = categoryName.joined(separator: ",")
        print(stringValueGenre)
        self.contentListArray.removeAll()
        self.ContentListFunc(cat: self.stringValueGenre)
    }
    
    // MARK: - GetCategory
    /// getCategoryList : used for calling "getCategoryList" API
    ///
    func getCategoryList()
    {
        
        self.categoryLists.removeAll()
        self.activityIndicator.startAnimating()
        
        self.objectC.getCategoryListWebService(params: ["authToken":self.appD.authToken,"lang_code": (self.appD.lang)], url: self.appD.appBaseUrl + "getCategoryList")
        {
            (Success:Bool, msg: String, data: [CategoryListModel]) -> () in
            DispatchQueue.main.async {
                
                // self.activityIndicator.stopAnimating()
                
                if (!Success)
                {
                    
                }
                else
                {
                    self.categoryLists.append(contentsOf: data)
                }
            }
        }
        
    }
    
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheit.constant = 60
        self.tableViewBottomHeight.constant = 60
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        AudioPlayerManager.shared.stop()
    }
    
    func showNoContentAlert(){
        
        var no_content = "No Content to display."
        var alert = "Alert"
        let error_data_fetching = "No Content to display."
        var btnok:String = "Ok"
        // var error_data_fetching = "Error in data fetching. Please try again."
        
        if let con = UserDefaults.standard.string(forKey: "no_content")
        {
            no_content = con
        }
        if let con = UserDefaults.standard.string(forKey: "alert")
        {
            alert = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            btnok = con
        }
        
        let alertController = UIAlertController(title: alert, message: no_content, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            // self.dismiss(animated: true, completion: nil)
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    
    /// ContentListFunc : Used for calling "MYUploads" Api
    ///
    /// - Parameters:
    ///   - cat: String
    func ContentListFunc(cat: String)
    {
        print("santanu Here Coming")
        print("Permalinkokay here :-\(String(describing: self.contentType))")
        
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        if Reachability.isConnectedToNetwork() == true {
            
            self.activityIndicator.startAnimating()
            print("OFFSETNUMBER:\(self.offsetNumber)")
            
            
            
            print("gjgjdfhgjhfhj")
            print(contentType ?? "")
            print("Parameters value:\((contentType, self.appD.authToken, String(self.offsetNumber), String(limitNo), self.category, "", self.langChoose ))")
            
            let startDate = Date()
            //UIApplication.shared.beginIgnoringInteractionEvents()
            self.objectC.getUploadCOntent(["authToken": self.appD.authToken,"category":cat,"uploaded_content_type":"0", "lang_code":self.langChoose], url: self.appD.appBaseUrl + "MyUploads") { (succeeded: Bool, msg: String,_ data:[ContentY],itemC:Int) -> () in
                
                print("MyCount in getContentList:- \((itemC, self.contentType, self.appD.authToken, String(self.offsetNumber), String(self.limitNo), self.category, "", self.langChoose))")
                
                DispatchQueue.main.async(execute: { () -> Void in
                    print("Coming here ........")
                    // self.navigationItem.setRightBarButtonItems([], animated: true)
                    
                    //CMS enabled by Dipya
                    
                    
                    //add by dipya for target
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    print(targetName)
                    //UIApplication.shared.endIgnoringInteractionEvents()
                    
                    //                    self.activityIndicator.stopAnimating()
                    print("endFeature:- \(Date())")
                    print("getFeaturedContent: \(Date().timeIntervalSince(startDate))")
                    if (!succeeded)
                    {
                        self.activityIndicator.stopAnimating()
                        self.willStopLoading = true
                        print("not success")
                        
                        
                        print("not success")
                        if ((itemC == 0) && (self.contentListArray.count == 0))
                        {
                            self.showNoContentAlert()
                            
                        }
                        else if (self.contentListArray.count == 0)
                        {
                            
                            self.showNoContentAlert()
                            
                        }
                        
                    }
                    else
                    {
                        
                        if (data.count == 0) && (self.contentListArray.count == 0)
                        {
                            self.activityIndicator.stopAnimating()
                            self.willStopLoading = true
                            self.stackView.isHidden = true
                            self.tableView?.isHidden = true
                            self.headerView.isHidden = true
                            self.showNoContentAlert()
                            
                            
                        }
                        else if data.count == 0 && itemC == 0
                        {
                            self.activityIndicator.stopAnimating()
                            self.willStopLoading = true
                            self.stackView.isHidden = true
                            self.tableView?.isHidden = true
                            self.headerView.isHidden = true
                            self.showNoContentAlert()
                            
                        }
                        else
                        {
                            
                            self.contentListArray.append(contentsOf: data)
                            var url : URL!
                            url = URL(string: self.contentListArray[0].poster_url!)
                            let nsd = NSData(contentsOf: url!)
                            //var image = UIImage
                            
                            if let con = nsd {
                                let image = UIImage(data: con as Data)
                                
                                self.imageSizeWidth = (image?.size.width)!
                                self.imageSizeHeight = (image?.size.height)!
                                
                                if(((image?.size.width)! / (image?.size.height)!) < 1){
                                    
                                    self.isPotrait = true
                                }
                                else{
                                    self.isPotrait = false
                                }
                            }
                            else{
                                self.imageSizeWidth = 119.0
                                self.imageSizeHeight = 170.0
                                self.isPotrait = true
                            }
                            
                            self.itemCount = String(itemC)
                            self.tableView?.isHidden = false
                            self.stackView.isHidden = false
                            self.headerView.isHidden = false
                            self.tableView?.reloadData()
                            self.tableView?.layoutIfNeeded()
                            self.activityIndicator.stopAnimating()
                            
                            
                        }
                    }
                })
            }
        }
        else{
            
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.dismiss(animated: true, completion: nil)
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            // Connect to internet and and choose any sorting option to reload.
            self.stackView.isHidden = true
            self.tableView?.isHidden = true
          
            self.activityIndicator.stopAnimating()
           
        }
    }
    
    
    
    // MARK: - Set Floating Button
    /// layoutFAB : used for setting Floating Button into the View
    func layoutFAB() {
        let item = FloatyItem()
        item.hasShadow = false
        //        item.buttonColor = UIColor.navBarColor()
        //        item.circleShadowColor = UIColor.red
        //        item.titleShadowColor = UIColor.blue
        item.titleLabelPosition = .right
        item.title = "titlePosition right"
        item.handler = { item in
            print("float clicked")
        }
        item.itemBackgroundColor = UIColor.red
        //floaty.hand
        floatyView.hasShadow = false
  
        floatyView.friendlyTap = true
        floatyView.fabDelegate = self
        floatyView.buttonColor = UIColor.navBarColor()
 
        floatyView.accessibilityIdentifier = "upload_content"
        self.floatyView.respondsToKeyboard = false
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.floatyViewTap(sender:)))
        tap.delegate = self // This is not required
        floatyView.addGestureRecognizer(tap)
        
        // self.view.addSubview(floaty)
        
    }
    
    //currently not in used inthis ViewController
    func topMostController() -> UIViewController {
        var topController: UIViewController = UIApplication.shared.keyWindow!.rootViewController!
        while (topController.presentedViewController != nil) {
            topController = topController.presentedViewController!
        }
        return topController
    }
    
    // MARK: - FloatyView tap action
    /// floatyViewTap : Used for tap gesture on the FloatyView
    ///
    /// - Parameters:
    ///   - sender: floatyView
    @objc func floatyViewTap(sender: UITapGestureRecognizer? = nil) {
        
        let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "UploadContentViewController") as! UploadContentViewController
        
        let navBar = ActionBarNavController(rootViewController: mainViewController)
        mainViewController.categoryLists = self.categoryLists
        navBar.modalPresentationStyle = .fullScreen
        self.present(navBar, animated: false, completion: nil)
        
    }
    
    
    // MARK: - Floaty Delegate Methods
    func floatyWillOpen(_ floaty: Floaty) {
        print("Floaty Will Open")
    }
    
    func floatyDidOpen(_ floaty: Floaty) {
        print("Floaty Did Open")
        
    }
    
    func floatyWillClose(_ floaty: Floaty) {
        print("Floaty Will Close")
    }
    
    func floatyDidClose(_ floaty: Floaty) {
        print("Floaty Did Close")
    }
    
    /// settingsBGTapped : while setting button tapped
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        self.navController.hideDropDownMenu()
        self.appD.menuShow = false
        
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.appD.menuShow == true{
            return true
        }
        return false
    }
    
    
    
    @objc func searchOption(_ sender:AnyObject)
    {
        var _:Bool = false
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        
        
        let navBar = UINavigationController(rootViewController: destination!)
        self.present(navBar, animated: false, completion: nil)
        
    }
    @objc func dissmiss(_ sender: Any)
    {
        if comingfrom == "fromcroppervc"{
            self.window = UIWindow(frame: UIScreen.main.bounds)
            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
            // start from here now
            
            let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
            // mainViewController.comingfrom = "fromcroppervc"
            let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
            
            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
            
            
            
            let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
            //slideMenuController.automaticallyAdjustsScrollViewInsets = true
            self.appD.logout_value = true
            self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
            self.window?.rootViewController = slideMenuController
            self.window?.makeKeyAndVisible()
            // self.present(nvc, animated: true, completion: nil)
            
        }else{
            
            self.dismiss(animated: false, completion: nil)
        }
        
    }
    
    
    @objc func filterOption(_ sender:AnyObject)
    {
        let destination = FilterbyCategoryViewController(nibName: "FilterbyCategoryViewController", bundle: nil)
        let navBar = UINavigationController(rootViewController: destination)
        destination.categoryLists = self.categoryLists
        navBar.modalPresentationStyle = .fullScreen
        self.present(navBar, animated: false, completion: nil)
    }
    
    
    /// editContent : Edit content Metadata
    ///
    /// - Parameter sender: Button
    @objc func editContent(_ sender: UIButton)
    {
        self.categoryNames.removeAll()
        self.categoryIds.removeAll()
        
        if self.appD.lang == self.contentListArray[sender.tag].lang_code {
            self.getEditContent(senderTag: sender.tag)
        }
        else{
            
            let deafultLanguage = self.contentListArray[sender.tag].language
            var alert:String = "Alert"
            var btnok:String = "Ok"
            var msg:String = "Sorry! This content can only be edited in" + " " + (deafultLanguage ?? "English") + " language."
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            if let con = UserDefaults.standard.string(forKey:"language_mismatch_message")
            {
                msg = con + " " + (deafultLanguage ?? "English") + " language."
            }
            
            let alertController = UIAlertController(title: alert, message: msg, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                //UploadVideoWebView
                //cancel the video
                
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            
        }
        
    }
    
    /// getEditContent : for Edit a particulare content
    ///
    /// - Parameter senderTag: Int
    func getEditContent(senderTag:Int){
        
        
        for i:Int in 0 ..< categoryLists.count{
            self.categoryIds.append(self.categoryLists[i].categoryId)
        }
        
        let catId = self.contentListArray[senderTag].content_category_id ?? ""
        let fullNameArr = catId.components(separatedBy: ",")
        print(fullNameArr)
        for i:Int in 0 ..< fullNameArr.count {
            let categoryIdIndex = self.categoryIds.firstIndex(of:fullNameArr[i])
            self.categoryNames.append(self.categoryLists[categoryIdIndex ?? 0].categoryName)
        }
        
        print(self.categoryNames)
        
        let defaults = UserDefaults.standard
        UserDefaults.standard.removeObject(forKey: "SavedCategoryArray")
        UserDefaults.standard.removeObject(forKey: "SavedCategoryName")
        defaults.set(fullNameArr, forKey: "SavedCategoryArray")
        defaults.set(self.categoryNames, forKey: "SavedCategoryName")
        
        let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "EditContentViewController") as! EditContentViewController
        
        mainViewController.categoryLists = self.categoryLists
        mainViewController.localContentName = self.contentListArray[senderTag].name ?? ""
        mainViewController.localContentDescription = self.contentListArray[senderTag].story ?? ""
        mainViewController.fromView = "forEditContent"
        mainViewController.stringValueGenre = fullNameArr.joined(separator: ",")
        mainViewController.stringCategoryValue = self.categoryNames.joined(separator: ", ")
         print(self.categoryIds.joined(separator: ","))
        mainViewController.movieStreamUniqId = self.contentListArray[senderTag].movie_stream_uniq_id ?? ""
        mainViewController.bannerURL = self.contentListArray[senderTag].banner_url ?? ""
        mainViewController.posterURL = self.contentListArray[senderTag].poster_url ?? ""
        
        let navBar = ActionBarNavController(rootViewController: mainViewController)
        
        self.present(navBar, animated: false, completion: nil)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        UserDefaults.standard.removeObject(forKey: "imageDefaultsPoster")
        UserDefaults.standard.removeObject(forKey: "imageDefaultsBanner")
        
        
        if self.appD.uploadContentStatus || self.appD.uploadVideoStatus {
            self.appD.uploadContentStatus = false
            self.appD.uploadVideoStatus = false
            self.contentListArray.removeAll()
            self.buttonLabelArray.removeAll()
            self.headerView.isHidden = true
            self.stackView.isHidden = true
            self.tableView.isHidden = true
            
            self.ContentListFunc(cat: self.stringValueGenre)
        }
        if AudioPlayerManager.shared.isPlaying() {
            
            self.subView.isHidden = false
            self.tableViewBottomHeight.constant = 60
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
            
        }else
        {
            self.subView.isHidden = true
            self.tableViewBottomHeight.constant = 0
        }
        
    }
    
    /// shareContent : Share Content From UGC listing
    ///
    /// - Parameter sender: Button
    @objc func shareContent(_ sender: UIButton){
        
        // text to share
        var text = "Check this app out:"
        //sharing_msg
        if let con = UserDefaults.standard.string(forKey:"sharing_msg")
        {
            text = con
        }
        
        // set up activity view controller
        let textToShare = [ text ]
        let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = sender//self.view // so that iPads won't crash
        //activityViewController.popoverPresentationController?.sourceRect = sender.frame
        
        
        
        // exclude some activity types from the list (optional)
        activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop ] //, UIActivityType.postToFacebook
        
        // present the view controller
        self.present(activityViewController, animated: true, completion: nil)
        
    }
    
    /// deleteContent : Delete Content From UGC listing
    ///
    /// - Parameter sender: Button
    @objc func deleteContent(_ sender: UIButton)
    {
        if Reachability.isConnectedToNetwork() == true {
            
            // activityIndicator.startAnimating()
            
            var ok:String = "Yes"
            var cancel:String = "No"
            var upload:String = "Delete Content"
            var msg:String = "Are you sure want to delete this content?"
            if let con = UserDefaults.standard.string(forKey:"yes")
            {
                ok = con
            }
            if let con = UserDefaults.standard.string(forKey:"no")
            {
                cancel = con
            }
            if let con = UserDefaults.standard.string(forKey:"delete_content")
            {
                upload = con
            }
            if let con = UserDefaults.standard.string(forKey:"delete_content_msg")
            {
                msg = con
            }
            let alertController = UIAlertController(title: upload, message: msg, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                //UploadVideoWebView
                //cancel the video
                
            }
            let cancelAction = UIAlertAction(title: cancel, style: UIAlertAction.Style.cancel) {
                UIAlertAction in
                NSLog("Cancel Pressed")
                // self.dismiss(animated: true, completion: nil)
            }
            
            // Add the actions
            alertController.addAction(okAction)
            alertController.addAction(cancelAction)
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            
            self.getDeleteContent(movie_id: self.contentListArray[sender.tag].muvi_uniq_id ?? "")
        }
        else{
            
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.dismiss(animated: true, completion: nil)
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
        }
    }
    
    
    
    /// getDeleteContent : for removing a particulare content
    ///
    /// - Parameter movie_id: String
    func getDeleteContent(movie_id:String){
    }
    
    
    /// changeVideoFunction : Used for change video
    ///
    /// - Parameter sender: Button
    @objc func changeVideoFunction(_ sender: UIButton){
       
        if (self.contentListArray[sender.tag].full_movie == nil || self.contentListArray[sender.tag].full_movie == "") &&
            (self.contentListArray[sender.tag].is_converted == "0" ){
            
            self.chnageVideoLangugaeAlert(buttonvalue: "ADD", senderTag: sender.tag)
            
            
        }
        else if (self.contentListArray[sender.tag].full_movie != nil && self.contentListArray[sender.tag].full_movie?.length != 0) &&
            (self.contentListArray[sender.tag].is_converted == "0" ){
            
            // self.changeVideoAlert(buttonvalue: "CHANGE_DISABLE", senderTag: sender.tag)
           
            
        }
        else if (self.contentListArray[sender.tag].is_converted == "2" ){
            self.chnageVideoLangugaeAlert(buttonvalue: "ADD", senderTag: sender.tag)
           
            
        }
        else if (self.contentListArray[sender.tag].is_converted == "3" ){
            // self.changeVideoAlert(buttonvalue: "CHANGE_DISABLE", senderTag: sender.tag)
           
            
        }
            
        else{
            self.chnageVideoLangugaeAlert(buttonvalue: "CHANGE", senderTag: sender.tag)
            
            
        }
        
        
        
    }
    
    func chnageVideoLangugaeAlert(buttonvalue: String, senderTag: Int){
        if self.appD.lang == self.contentListArray[senderTag].lang_code {
            self.changeVideoAlert(buttonvalue: buttonvalue, senderTag: senderTag)
        }
        else{
            
            let deafultLanguage = self.contentListArray[senderTag].language
            var alert:String = "Alert"
            var btnok:String = "Ok"
            var msg:String = "Sorry! This content can only be edited in" + " " + (deafultLanguage ?? "English") + " language."
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            if let con = UserDefaults.standard.string(forKey:"language_mismatch_message")
            {
                msg = con + " " + (deafultLanguage ?? "English") + " language."
            }
            
            let alertController = UIAlertController(title: alert, message: msg, preferredStyle: .alert)
            
            // Create the actions
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                NSLog("OK Pressed")
                //UploadVideoWebView
                //cancel the video
                
            }
            
            
            // Add the actions
            alertController.addAction(okAction)
            
            // Present the controller
            self.present(alertController, animated: true, completion: nil)
            
        }
    }
    
    func changeVideoAlert(buttonvalue: String, senderTag: Int){
        
        var ok:String = "Ok"
        var cancel:String = "Cancel"
        var upload:String = "Upload Success"
        var alert:String = "Alert"
        var msg:String = "Do you want to change the video?"
        
        if let con = UserDefaults.standard.string(forKey:"yes")
        {
            ok = con
        }
        if let con = UserDefaults.standard.string(forKey:"no")
        {
            cancel = con
        }
        //        if let con = UserDefaults.standard.string(forKey:"upload_success")
        //        {
        //            upload = con
        //        }
        //
        //        if let con = UserDefaults.standard.string(forKey:"upload_video_warning")
        //        {
        //            msg = con
        //        }
        if let con = UserDefaults.standard.string(forKey:"alert")
        {
            alert = con
        }
        if buttonvalue == "CHANGE" {
            if let con = UserDefaults.standard.string(forKey:"change_video_warning")
            {
                msg = con
            }
            else{
                msg = "Do you want to change the video?"
            }
        }
        else if buttonvalue == "ADD"{
            if let con = UserDefaults.standard.string(forKey:"add_video_warning")
            {
                msg = con
            }
            else{
                msg = "Do you want to add a video?"
            }
        }
        let alertController = UIAlertController(title: alert, message: msg, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            self.getChangeVideoPath(index: senderTag)
            
            
        }
        let cancelAction = UIAlertAction(title: cancel, style: UIAlertAction.Style.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            //self.dismiss(animated: true, completion: nil)
        }
        
        // Add the actions
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    
    @objc func posterAction(_ sender: UITapGestureRecognizer)
    {
        
        print("Tapped on Image")
        print("\(String(describing: sender.view?.tag)) Tapped")
        let index = sender.view?.tag
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
        //navigationController?.pushViewController(destination, animated: true)
        //self.presentViewController(destination, animated: true, completion: nil)
        
        
        
        destination.permalink = self.contentListArray[index ?? 0].permalink ?? ""
        destination.poster = self.contentListArray[index ?? 0].poster_url
        destination.fromUGC = true
        
        
        let navigationController = ActionBarNavController(rootViewController: destination)
        present(navigationController, animated: false, completion: nil)
    }
    
    /// getChangeVideoPath : Used for "changeVideo" Api
    ///
    /// - Parameter index: Int
    func getChangeVideoPath(index: Int){
        
        if Reachability.isConnectedToNetwork() == true{
            //UIApplication.shared.beginIgnoringInteractionEvents()
            self.activityIndicator.startAnimating()
            
            let userId = UserDefaults.standard.string(forKey: "id")
            self.objectC.changeVideoAPI(params: ["authToken":self.appD.authToken, "user_id":userId!,"stream_uniq_id": self.contentListArray[index].movie_stream_uniq_id ?? "","lang_code": (self.appD.lang), "country": UserDefaults.standard.string(forKey: "countryRestrictionValue") ?? "IN","device_type":"3"], url: self.appD.appBaseUrl + "changeVideo")
            {
                (Success:Bool, msg: String, data: String) -> () in
                DispatchQueue.main.async {
                    
                    self.activityIndicator.stopAnimating()
                    //UIApplication.shared.endIgnoringInteractionEvents()
                    
                    if (!Success)
                    {
                        var alert = "Alert"
                        // let error_data_fetching = "No Content to display."
                        var btnok:String = "Ok"
                        var error_data_fetching = "Oops something went wrong.Please try again later."
                        
                        if let con = UserDefaults.standard.string(forKey: "oops_something_went_wrong_try_later")
                        {
                            error_data_fetching = con
                        }
                        if let con = UserDefaults.standard.string(forKey: "alert")
                        {
                            alert = con
                        }
                        
                        if let con = UserDefaults.standard.string(forKey:"btn_ok")
                        {
                            btnok = con
                        }
                        
                        let alertController = UIAlertController(title: alert, message: error_data_fetching, preferredStyle: .alert)
                        
                        // Create the actions
                        let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                            UIAlertAction in
                            NSLog("OK Pressed")
                            // self.dismiss(animated: true, completion: nil)
                        }
                        
                        
                        // Add the actions
                        alertController.addAction(okAction)
                        
                        
                        // Present the controller
                        self.present(alertController, animated: true, completion: nil)
                    }
                    else
                    {
                        print(data)
                          let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "UploadWebkitView") as! UploadWebkitView
                        
                        let navBar = ActionBarNavController(rootViewController: mainViewController)
                        mainViewController.uploadUrl = data
                        navBar.modalPresentationStyle = .fullScreen
                        self.present(navBar, animated: false, completion: nil)
                    }
                }
            }
            
            
        }
        else{
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                self.alertUtility.showAlertDefault(vc: self, message: con)
                
            }else{
                self.alertUtility.showAlertDefault(vc: self, message: "No internet connection.Please try again.")
            }
        }
        
    }
    
    var buttonLabelArray:[String] = [String]()
}

//MARK: - UITableView
extension UploadsViewController : UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.contentListArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        //let cell = tableView.dequeueReusableCell(withIdentifier: "UploadCell", for: indexPath) as! UploadCell
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "UploadCell") as! UploadCell
        
        cell.selectionStyle = UITableViewCell.SelectionStyle.none
        
        cell.pendingView.isHidden = true
        cell.pendingLabel.isHidden = true
        
        cell.ContentName.accessibilityIdentifier = "content_name"
        cell.Editbtn.accessibilityIdentifier = "edit"
        cell.Sharebtn.accessibilityIdentifier = "share"
        cell.ChangeVideobtn.accessibilityIdentifier = "change_video"
        
        
        
        cell.ContentName.textColor = UIColor.textColor()
        cell.Editbtn.setFATitleColor(color: UIColor.textColor())
        cell.Sharebtn.setFATitleColor(color: UIColor.textColor())
        cell.ChangeVideobtn.setFATitleColor(color: UIColor.textColor())
        // cell.Editbtn.setFAIcon(icon: .FAPencil, iconSize: 15, forState: .normal)
        
        let buttonAdd =  UserDefaults.standard.string(forKey: "btn_addvideo") ?? "Add Video"
        let buttonChange = UserDefaults.standard.string(forKey: "btn_changevideo") ?? "Change Video"
        
        cell.pendingLabel.text = UserDefaults.standard.string(forKey: "pending") ?? "Pending"
        
        cell.pendingLabel.font = UIFont.pendinglable()

        if self.contentListArray[indexPath.row].content_publish_status == 1 {
            cell.pendingView.isHidden = true
            cell.pendingLabel.isHidden = false
        }
        
        
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            
            cell.Editbtn.setFAText(prefixText: "", icon: FAType.FAPencil,
                                   postfixText: "  " + UserDefaults.standard.string(forKey: "btn_edit")! , size: 20, forState: .normal)
            cell.Sharebtn.setFAText(prefixText: "", icon: FAType.FAShareAlt,
                                    postfixText: "  " + UserDefaults.standard.string(forKey: "btn_share")!, size: 20, forState: .normal)
            
            
            
            
            if (self.contentListArray[indexPath.row].full_movie == nil || self.contentListArray[indexPath.row].full_movie == "") &&
                (self.contentListArray[indexPath.row].is_converted == "0" ){
                
                // self.buttonLabelArray.append("ADD")
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FAUpload,
                                              postfixText: "  " + buttonAdd, size: 20, forState: .normal)
            }
            else if (self.contentListArray[indexPath.row].full_movie != nil && self.contentListArray[indexPath.row].full_movie?.length != 0) &&
                (self.contentListArray[indexPath.row].is_converted == "0" ){
                
                // self.buttonLabelArray.append("CHANGE_DISABLE")
                cell.ChangeVideobtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FARefresh,
                                              postfixText: "  " + buttonChange, size: 20, forState: .normal)
            }
            else if (self.contentListArray[indexPath.row].is_converted == "2" ){
                
                //self.buttonLabelArray.append("ADD")
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FAUpload,
                                              postfixText: "  " + buttonAdd, size: 20, forState: .normal)
            }
            else if (self.contentListArray[indexPath.row].is_converted == "3" ){
                
                // self.buttonLabelArray.append("CHANGE_DISABLE")
                cell.ChangeVideobtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FARefresh,
                                              postfixText: "  " + buttonChange, size: 20, forState: .normal)
            }
                
            else{
                
                // self.buttonLabelArray.append("CHANGE")
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FAUpload,
                                              postfixText: "  " + buttonChange, size: 20, forState: .normal)
            }
            
            if self.contentListArray[indexPath.row].content_publish_status == 1 {
                cell.Editbtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.Sharebtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.ChangeVideobtn.setFATitleColor(color: UIColor.buttonDisableColor())
            }
            
        }
        else{
            
            cell.Editbtn.setFAText(prefixText: "", icon: FAType.FAPencil,
                                   postfixText: "  " + UserDefaults.standard.string(forKey: "btn_edit")! , size: 15, forState: .normal)
            cell.Sharebtn.setFAText(prefixText: "", icon: FAType.FAShareAlt,
                                    postfixText: "  " + UserDefaults.standard.string(forKey: "btn_share")!, size: 15, forState: .normal)
            
            
            if (self.contentListArray[indexPath.row].full_movie == nil || self.contentListArray[indexPath.row].full_movie == "") &&
                (self.contentListArray[indexPath.row].is_converted == "0" ){
                
                //self.buttonLabelArray.append("ADD")
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FAUpload,
                                              postfixText: "  " + buttonAdd, size: 15, forState: .normal)
            }
            else if (self.contentListArray[indexPath.row].full_movie != nil && self.contentListArray[indexPath.row].full_movie?.length != 0) &&
                (self.contentListArray[indexPath.row].is_converted == "0" ){
                
                //self.buttonLabelArray.append("CHANGE_DISABLE")
                cell.ChangeVideobtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FARefresh,
                                              postfixText: "  " + buttonChange, size: 15, forState: .normal)
            }
            else if (self.contentListArray[indexPath.row].is_converted == "2" ){
                
                //  self.buttonLabelArray.append("ADD")
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FAUpload,
                                              postfixText: "  " + buttonAdd, size: 15, forState: .normal)
            }
            else if (self.contentListArray[indexPath.row].is_converted == "3" ){
                
                //self.buttonLabelArray.append("CHANGE_DISABLE")
                cell.ChangeVideobtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FARefresh,
                                              postfixText: "  " + buttonChange, size: 15, forState: .normal)
            }
                
            else{
                print(indexPath.row)
                print(self.contentListArray[indexPath.row].name)
                print(self.contentListArray[indexPath.row].is_converted)
                // self.buttonLabelArray.append("CHANGE")
                cell.ChangeVideobtn.setFAText(prefixText: "", icon: FAType.FAUpload,
                                              postfixText: "  " + buttonChange, size: 15, forState: .normal)
            }
            print("Sanatnu\(buttonLabelArray)")
            
            if self.contentListArray[indexPath.row].content_publish_status == 1 {
                cell.Editbtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.Sharebtn.setFATitleColor(color: UIColor.buttonDisableColor())
                cell.ChangeVideobtn.setFATitleColor(color: UIColor.buttonDisableColor())
            }
        }
        
        // cell.ChangeVideobtn.titleLabel?.font = UIFont.lblNormal()
       
        
        //  cell.liveButton.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 5.0, right: 0.0)
        cell.liveButton.isHidden = true
        
        //        if indexPath.row == 1 || indexPath.row == 3 || indexPath.row == 5{
        //         cell.liveButton.isHidden = false
        //        }
        
        
        DispatchQueue.main.async(execute: { () -> Void in
            if UIDevice.current.userInterfaceIdiom == .pad
            {
                if self.isPotrait{
                    cell.imageHeight.constant = 240
                    cell.imageWidth.constant = (((self.imageSizeWidth) / (self.imageSizeHeight) )  * cell.imageHeight.constant )
                    //imageSizeWidth
                }
                else{
                    
                    cell.imageHeight.constant = 156
                    cell.imageWidth.constant = (((self.imageSizeWidth) / (self.imageSizeHeight) )  * cell.imageHeight.constant )
                }
            }
            else{
                if self.isPotrait{
                    
                    cell.imageHeight.constant = 170
                    cell.imageWidth.constant = (((self.imageSizeWidth) / (self.imageSizeHeight) )  * cell.imageHeight.constant )
                }
                else{
                    
                    cell.imageHeight.constant = 100
                    cell.imageWidth.constant = (((self.imageSizeWidth) / (self.imageSizeHeight) )  * cell.imageHeight.constant )
                }
            }
        })
        cell.ContentName.text = self.contentListArray[indexPath.row].name
        cell.posterImage.backgroundColor = UIColor.gray
        
        DispatchQueue.main.async(execute: { () -> Void in
            if self.contentListArray[indexPath.row].poster_url!.contains("no-image") {
                
               
                cell.posterImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.posterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.posterImage.contentMode = .scaleAspectFit
                    cell.posterImage.backgroundColor = UIColor.gray
                    cell.layoutIfNeeded()
                })
                
            }
            else {
            cell.posterImage.kf.setImage(with: URL(string: self.contentListArray[indexPath.row].poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                
                if let error = error {
                    
                    print("Error: \(error)")
                    cell.posterImage.backgroundColor = UIColor.gray
                    
                }
                else if image != nil {
                    
                cell.posterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                cell.posterImage.contentMode = UIView.ContentMode.scaleAspectFit
                cell.posterImage.backgroundColor = UIColor.clear
                cell.layoutIfNeeded()
                }
            })
        }
        })
        if (self.contentListArray.count - 1) == indexPath.row {
            self.activityIndicator.stopAnimating()
        }
        
        cell.Sharebtn.tag = indexPath.row
        cell.ChangeVideobtn.tag = indexPath.row
        cell.Editbtn.tag = indexPath.row
        cell.Sharebtn.addTarget(self, action: #selector(UploadsViewController.shareContent(_:)), for: .touchUpInside)
        cell.ChangeVideobtn.addTarget(self, action: #selector(self.changeVideoFunction(_:)), for: .touchUpInside)
        cell.Editbtn.addTarget(self, action: #selector(UploadsViewController.editContent(_:)), for: .touchUpInside)
            
        cell.posterImage.tag = indexPath.row
        let tap =  UITapGestureRecognizer(target: self, action: #selector(self.posterAction(_:)))
            //UITapGestureRecognizer(target: self, action: #selector(self.posterAction(id: indexPath.row)))
        cell.posterImage.addGestureRecognizer(tap)
        cell.posterImage.isUserInteractionEnabled = true
        
        if self.contentListArray[indexPath.row].content_publish_status == 1 {
            
            cell.posterImage.isUserInteractionEnabled = false
            cell.Editbtn.isUserInteractionEnabled = false
            cell.Sharebtn.isUserInteractionEnabled = false
            cell.ChangeVideobtn.isUserInteractionEnabled = false
            
        }
        else{
            cell.posterImage.isUserInteractionEnabled = true
            cell.Editbtn.isUserInteractionEnabled = true
            cell.Sharebtn.isUserInteractionEnabled = true
            cell.ChangeVideobtn.isUserInteractionEnabled = true
        }
        
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if self.contentListArray.count > 0 {
            
            
            
        }
        
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        
        
        if(indexPath.row == self.contentListArray.count - 1)
        {
            if !willStopLoading//(self.contentListArray.count < Int(self.itemCount))
            {
                
                print("coming here call 2")
                print(indexPath.row)
                print(self.contentListArray.count)
                print(self.offsetNumber)
                self.offsetNumber += 1
                self.activityIndicator.startAnimating()
                self.ContentListFunc(cat: self.stringValueGenre)
            }
        }
        
        
        
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            if self.isPotrait {
                return 285
            }
            else{
                return 220
            }
        }
        else{
            if self.isPotrait {
                return 220
            }
            else{
                return 155
            }
            
        }
        
        
    }
}

extension UIImage {
    func fixOrientation() -> UIImage {
        if self.imageOrientation == UIImage.Orientation.up {
            return self
        }
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
        self.draw(in: CGRect(x: 0, y: 0, width: self.size.width, height: self.size.height))
        if let normalizedImage: UIImage = UIGraphicsGetImageFromCurrentImageContext() {
            UIGraphicsEndImageContext()
            return normalizedImage
        } else {
            return self
        }
    }
}


