//
//  FollowListingViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 10/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import UIKit
//import NVActivityIndicatorView

class FollowListingViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    
    
    
    let apiQueue = OperationQueue()
    var willStopLoading: Bool = false
    // list of content array
    var categoryArray = [FollowListViewModel]() //followtype = 1
    var castListarray = [FollowListViewModel]()// followtype = 2
    var multiPartArray = [FollowListViewModel]()// followtype = 3
    // used for content category
    var category: String = ""
    // used for language selection
    var langChoose:String!
    var contentType:String!
    var index:Int! = 0
    // offset number variable
    @IBOutlet weak var singlenameOnTab: UILabel!
    var offset = 1;
    // limit number variable
    var limitNo = 30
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
    var followType:String?
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var followButton = UIButton()
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    // Array which store all the name of segmented control
    var nameOnTab = [String]()
    var contentId = ""
    var categoryId = ""
    var castId = ""
    var id = ""
    //AOD Miniview
    //var subView = UIView()
    
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    var backButton: UIBarButtonItem!
    var multipartIndex = 0
    var categoryIndex = 0
    var castIndex = 0
    //Add search button
    var searchButton: UIBarButtonItem!
    var destination = ""
    let followers = UserDefaults.standard.string(forKey: "followers")
    @IBOutlet weak var ListingTab: UISegmentedControl!
    
    @IBOutlet weak var tableView: UITableView!

    override func viewDidLoad() {
        super.viewDidLoad()
        
         self.setUpView()
         self.setUpSegmentedView()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
      
    }
    
    override func viewWillAppear(_ animated: Bool) {
       if AudioPlayerManager.shared.isPlaying()  {
            
            self.subView.isHidden = false
            self.audioMiniheit.constant = 60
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
            self.audioMiniheit.constant = 0
        }
    }
    // MARK: - Initially set view
    func setUpView()
    {
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        //add search button
        tableView.delegate = self
        tableView.dataSource = self
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(UploadsViewController.searchOption(_:)))
        searchButton.accessibilityIdentifier = "search"
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.topItem?.title = UserDefaults.standard.string(forKey: "followings") ?? "Followings"
        
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        backButton = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(self.dissmiss(_:)))
        
        navigationItem.setLeftBarButton(backButton, animated: false)
        navigationItem.setRightBarButtonItems([searchButton], animated: false)
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.register(UINib(nibName: "FollowListTableViewCell", bundle: nil), forCellReuseIdentifier: "FollowListTableViewCell")
    }
    // MARK: - Initially set SegmentedView
    func setUpSegmentedView()
    {
        if UserDefaults.standard.string(forKey: "can_follow_category") == "1" { //can_follow_category
            nameOnTab.append(UserDefaults.standard.string(forKey: "Category") ?? "Category")
        }
        if UserDefaults.standard.string(forKey: "can_follow_cast") == "1" { //cast_crew_button_title
            nameOnTab.append(UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew")
            
        }
        if UserDefaults.standard.string(forKey: "can_follow_mpp") == "1" {
            nameOnTab.append(UserDefaults.standard.string(forKey: "contents") ?? "Content")
        }
        if nameOnTab.count > 1{
            self.ListingTab.isHidden = false
            //self.singlenameOnTab.isHidden = true
            //self.ListingTab.removeBorders()
           // let rightSwipe = UISwipeGestureRecognizer(target: self , action: Selector(("swiped:")))
            //rightSwipe.direction = .right
            //self.ListingTab.addGestureRecognizer(rightSwipe)
            self.ListingTab.replaceSegments(segments: nameOnTab)
            ListingTab.selectedSegmentIndex = 0
           
            self.ListingTab.backgroundColor = UIColor.textColor()
            self.ListingTab.setTitleTextAttributes([NSAttributedString.Key.font: UIFont.lblHeader(),
                                                    NSAttributedString.Key.foregroundColor: UIColor.appbackgroundColor()], for: UIControl.State.normal)
            self.ListingTab.setTitleTextAttributes([NSAttributedString.Key.font: UIFont.lblHeader(),
                                                    NSAttributedString.Key.foregroundColor: UIColor.white], for: UIControl.State.selected)
            
            let title = ListingTab.titleForSegment(at: ListingTab.selectedSegmentIndex)
            
           if #available(iOS 13.0, *) {
                self.ListingTab.selectedSegmentTintColor = UIColor.buttonColor()
            } else {
                // Fallback on earlier versions
                self.ListingTab.tintColor = UIColor.buttonColor()
            }
            switch(title)
            {
                
            case UserDefaults.standard.string(forKey: "Category") ?? "Category":
                self.followListOfCategory("1")
                break
                
            case UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew":
                self.followListOfCategory("2")
                break
            case UserDefaults.standard.string(forKey: "contents") ?? "Content":
                self.followListOfCategory("3")
                break
                
                
            default:
                break
                
            }
            
            
            
        }else if nameOnTab.count == 1{
            self.ListingTab.isHidden = true
            self.singlenameOnTab.isHidden = false
            self.singlenameOnTab.textColor = UIColor.buttonTextColor()
            self.singlenameOnTab.font = UIFont.lblHeader()
            self.singlenameOnTab.text = nameOnTab[0]
            
            let title = nameOnTab[0]
            self.tableView.isHidden = false
            switch(title)
            {
            case UserDefaults.standard.string(forKey: "contents") ?? "Content":
                self.followListOfCategory("3")
                break
            case UserDefaults.standard.string(forKey: "Category") ?? "Category":
                self.followListOfCategory("1")
                break
                
            case UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew":
                self.followListOfCategory("2")
                break
                
            default:
                break
                
            }
           
        }
    }
    
    @objc func searchOption(_ sender:AnyObject)
    {
       
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        
        self.navigationController?.pushViewController(destination!, animated: true)
//        let navBar = UINavigationController(rootViewController: destination!)
//        navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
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
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        AudioPlayerManager.shared.stop()
    }
    @IBAction func segmentedControlActionChange(_ sender: UISegmentedControl) {
        let title = ListingTab.titleForSegment(at: ListingTab.selectedSegmentIndex)
        if #available(iOS 13.0, *) {
            self.ListingTab.selectedSegmentTintColor = UIColor.buttonColor()
        } else {
            // Fallback on earlier versions
            self.ListingTab.tintColor = UIColor.buttonColor()
        }
        switch(title)
        {
            
        case UserDefaults.standard.string(forKey: "Category") ?? "Category":
            self.categoryArray.removeAll()
            self.multiPartArray.removeAll()
            self.castListarray.removeAll()
            self.tableView.reloadData()
            self.followListOfCategory("1")
            break
            
        case UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew":
            self.categoryArray.removeAll()
            self.multiPartArray.removeAll()
            self.castListarray.removeAll()
            self.tableView.reloadData()
            self.followListOfCategory("2")
            break
        case UserDefaults.standard.string(forKey: "contents") ?? "Content":
            self.categoryArray.removeAll()
            self.multiPartArray.removeAll()
            self.castListarray.removeAll()
            self.tableView.reloadData()
            self.followListOfCategory("3")
            break
            
        default:
            break
            
        }
        
    }
    
    @IBAction func segmentedControlTapped(_ sender: Any) {
        tableView.reloadData()
    }
    /// This method is called when we clicked on back button
    @objc func dissmiss(_ sender: Any)
    {
        
        self.dismiss(animated: false, completion: nil)
        
        
    }
    
 
    ///MARK:- Delegates of Table View
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        var returnValue = 0
        if nameOnTab.count > 1{
            let title = ListingTab.titleForSegment(at: ListingTab.selectedSegmentIndex)
            switch(title)
            {
            case UserDefaults.standard.string(forKey: "Category") ?? "Category":
                returnValue = categoryArray.count
                break
            case UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew":
                returnValue = castListarray.count
                break
                
            case UserDefaults.standard.string(forKey: "contents") ?? "Content":
                returnValue = multiPartArray.count
                break
                
            default:
                break
                
            }
        }
        else{
            let titleOflabel =  nameOnTab[0]
            switch(titleOflabel)
            {
            case UserDefaults.standard.string(forKey: "Category") ?? "Category":
                returnValue = categoryArray.count
                break
            case UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew":
                returnValue = castListarray.count
                break
                
            case UserDefaults.standard.string(forKey: "contents") ?? "Content":
                returnValue = multiPartArray.count
                break
                
            default:
                break
                
            }
        }
        return returnValue
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "FollowListTableViewCell", for: indexPath) as! FollowListTableViewCell
        
       
      
        // To get the title of segment
        var nameTitle = ""
        if nameOnTab.count > 1 {
            nameTitle = ListingTab.titleForSegment(at: ListingTab.selectedSegmentIndex) ?? ""
        }
        else {
            nameTitle =  nameOnTab[0]
        }
        switch(nameTitle)
        {
        case UserDefaults.standard.string(forKey: "contents") ?? "Content":
            
            
            
            cell.followButton.tag = indexPath.row
            self.destination = UserDefaults.standard.string(forKey: "contents") ?? "Content"
            cell.followButton.addTarget(self, action:  #selector(self.followButtonClicked(_:)), for: .touchUpInside)
            cell.followListModel = multiPartArray[indexPath.row]
            
            break
            
        case UserDefaults.standard.string(forKey: "Category") ?? "Category":
            
           
            
            cell.followButton.addTarget(self, action:  #selector(self.followButtonClicked(_:)), for: .touchUpInside)
            cell.followButton.tag = indexPath.row
            self.destination = UserDefaults.standard.string(forKey: "Category") ?? "Category"
            cell.followListModel = categoryArray[indexPath.row]
            break
            
        case UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew":
            
            cell.followButton.tag = indexPath.row
            cell.followButton.addTarget(self, action:  #selector(self.followButtonClicked(_:)), for: .touchUpInside)
           
            self.destination = UserDefaults.standard.string(forKey: "cast_crew_button_title") ?? "Cast and Crew"
            cell.followListModel = castListarray[indexPath.row]
            break
            
        default:
            break
            
            
        }
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 130
    }
    
    /// MARK:- API call for listing of all follow items
    func followListOfCategory(_ followType: String){
        
        
        if followType == "1"{
            self.categoryArray.removeAll()
        }
        else if followType == "2"{
            self.castListarray.removeAll()
        }else{
            
            self.multiPartArray.removeAll()
        }
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        
        
        if self.isInternetAvailable {
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            
            self.view.addSubview(activityIndicator)
            activityIndicator.startAnimating()
            
            print(self.appD.authToken)
            print("Dipya's UserId:-\(String(describing: UserDefaults.standard.string(forKey: "id")))")
            
            
            
            self.objectC.getFollowList( params: ["authToken": self.appD.authToken,"user_id": UserDefaults.standard.string(forKey: "id")!,"follow_type": followType,"offset": String(self.offset), "limit":String(limitNo),"lang_code": (self.appD.lang)], url: self.appD.appBaseUrl + "getFollowList") { (succeeded: Bool, msg: String,_ data:[FollowListModel],itemC:Int) -> () in
                
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    
                    
                    self.activityIndicator.stopAnimating()
                    if (!succeeded)
                    {
                        if data.count == 0
                        {
                            self.tableView?.isHidden = true
                            self.tableView.backgroundColor = UIColor.appbackgroundColor()
                            self.activityIndicator.stopAnimating()
                            if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                            {
                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                                
                            }else{
                                self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                                
                            }
                        }
                        else{
                            if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                            {
                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                                
                            }else{
                                self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                                
                            }
                        }
                        
                    }
                    else
                    {
                        
                        
                        if data.count == 0 && followType == "1"{
                            self.tableView.isHidden = true
                            self.noFollowContentAlert("1")
                            
                        }else if data.count == 0 && followType == "2"{
                            self.tableView.isHidden = true
                            self.noFollowContentAlert("2")
                        }
                        else if data.count == 0 && followType == "3"{
                            self.tableView.isHidden = true
                            self.noFollowContentAlert("3")
                        }
                        else
                           
                        {
                            self.tableView.isHidden = false
                            if followType == "1"{
                               // self.categoryArray.append(contentsOf: data)
                                self.categoryArray = data.map({return FollowListViewModel(followListModel: $0)})
                            }
                            else if followType == "2"{
                                //self.castListarray.append(contentsOf: data)
                                self.castListarray = data.map({return FollowListViewModel(followListModel: $0)})
                            }else{
                                
//                                self.multiPartArray.append(contentsOf: data)
                                self.multiPartArray = data.map({return FollowListViewModel(followListModel: $0)})
                            }
                            
                            
                            
                            self.tableView?.isHidden = false
                            self.tableView?.reloadData()
                            self.tableView?.layoutIfNeeded()
                            self.activityIndicator.stopAnimating()
                            
                        }
                        
                        
                    }
                    
                })
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.tableView?.isHidden = true
            self.activityIndicator.stopAnimating()
            
        }
        
    }
    @objc func followButtonClicked(_ sender: UIButton){
        
        
        if destination == UserDefaults.standard.string(forKey: "contents") ?? "Content"{
            self.id = self.multiPartArray[sender.tag].id
            self.followType = "3"
            
        }else if destination == UserDefaults.standard.string(forKey: "Category") ?? "Category"{
            self.id = self.categoryArray[sender.tag].id
            self.followType = "1"
        }else{
            self.id = self.castListarray[sender.tag].id
            self.followType = "2"
        }
        self.activityIndicator.startAnimating()
        self.objectC.getFollowstatus(["authToken": self.appD.authToken,"follow_type": self.followType ?? "", "user_id":UserDefaults.standard.string(forKey: "id") ?? "","unique_id": self.id], url: self.appD.appBaseUrl + "unFollow" ){ (succeeded: Bool, code: Int) -> () in
            
            
            DispatchQueue.main.async(execute: { () -> Void in
                
               // //UIApplication.shared.endIgnoringInteractionEvents()
                
                self.activityIndicator.stopAnimating()
                
                if (!succeeded)
                {
                    
                    self.activityIndicator.stopAnimating()
                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                    {
                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        
                    }else{
                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        
                        
                    }
                    
                    
                }
                else
                {
                    
                    
                    if self.destination == UserDefaults.standard.string(forKey: "contents") ?? "Content"{
                        if self.multiPartArray.count > 0{

//                            self.multiPartArray = self.multiPartArray.filter {
//                                $0.id != self.id
//                            }
                            self.multiPartArray.remove(at: sender.tag)
                            self.tableView.deleteRows(at: [NSIndexPath(item: sender.tag, section: 0) as IndexPath], with: .left)
                            self.tableView.reloadData()
                            if self.multiPartArray.count == 0 {
                                self.noFollowContentAlert("3")
                            }
//                             NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
                            UserDefaults.standard.removeObject(forKey: "FollowStatusForMultiPart\(self.id)")
                        }
                        
                    }else if self.destination == UserDefaults.standard.string(forKey: "Category") ?? "Category"{
                        if self.categoryArray.count > 0{
//                            self.categoryArray = self.categoryArray.filter {
//                                $0.id != self.id
//                            }
                            self.categoryArray.remove(at: sender.tag)
                            self.tableView.deleteRows(at: [NSIndexPath(item: sender.tag, section: 0) as IndexPath], with: .left)
                            self.tableView.reloadData()
                            if self.categoryArray.count == 0 {
                                self.noFollowContentAlert("1")
                            }
//                             NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
                            UserDefaults.standard.removeObject(forKey: "categoryId\(self.id)")
                        }
                    }else{
                        
                        if self.castListarray.count > 0{
//                            self.castListarray = self.castListarray.filter {
//                                $0.id != self.id
//                            }
                            self.castListarray.remove(at: sender.tag)
                            self.tableView.deleteRows(at: [NSIndexPath(item: sender.tag, section: 0) as IndexPath], with: .left)
                            self.tableView.reloadData()
                            if self.castListarray.count == 0 {
                                self.noFollowContentAlert("2")
                            }
                            UserDefaults.standard.removeObject(forKey: "FollowStatusForCast\(self.id)")
                        }
                    }
//                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
                    
                }
            })
            
            
        }
        
    }
    /// Alert message where no Content present
    func noFollowContentAlert(_ followType: String){
        
        var no_content = "Oops ! You haven't followed any Content yet"
        var alert = "Alert"
        var no_category = "Oops ! You haven't followed any Category yet"
        var no_cast = "Oops ! You haven't followed any Cast and Crew yet"
        var title = ""
        if let con = UserDefaults.standard.string(forKey: "no_content_found")
        {
            no_content = con
        }
        if let con = UserDefaults.standard.string(forKey: "no_category_found")
        {
            no_category = con
        }
        if let con = UserDefaults.standard.string(forKey: "no_castcrew_found")
        {
            no_cast = con
        }
        if let con = UserDefaults.standard.string(forKey: "alert")
        {
            alert = con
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
        if followType == "1"{
            title = no_category
        }
        else if  followType == "2" {
            title = no_cast
            
        }else if followType == "3"{
            title = no_content
        }
        let alertController = UIAlertController(title: alert, message: title, preferredStyle: .alert)
        // Create the actions
        let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            //self.dismiss(animated: true, completion: nil)
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        
        self.present(alertController, animated: true, completion: nil)
        
    }
    
}

extension UISegmentedControl {
    func replaceSegments(segments: [String]) {
        self.removeAllSegments()
        for segment in segments {
            self.insertSegment(withTitle: segment, at: self.numberOfSegments, animated: false)
        }
    }
}
extension FollowListingViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            
            let op1 = BlockOperation {
                self.followListOfCategory("1")
            }
            //self.getBannerSectionlist()
            let op2 = BlockOperation {
                self.followListOfCategory("2")
            }
            let op3 = BlockOperation {
                self.followListOfCategory("3")
            }
            apiQueue.addOperation(op1)
            apiQueue.addOperation(op2)
            apiQueue.addOperation(op3)
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        
    }
}
extension UISegmentedControl {
    func removeBorders() {
        setBackgroundImage(imageWithColor(color: backgroundColor!), for: .normal, barMetrics: .default)
        setBackgroundImage(imageWithColor(color: tintColor!), for: .selected, barMetrics: .default)
        setDividerImage(imageWithColor(color: UIColor.clear), forLeftSegmentState: .normal, rightSegmentState: .normal, barMetrics: .default)
    }
    
    // create a 1x1 image with this color
    private func imageWithColor(color: UIColor) -> UIImage {
        let rect = CGRect(x: 0.0, y: 0.0, width:  1.0, height: 1.0)
        UIGraphicsBeginImageContext(rect.size)
        let context = UIGraphicsGetCurrentContext()
        context!.setFillColor(color.cgColor);
        context!.fill(rect);
        let image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        return image!
    }
}
