//
//  FavouriteViewController.swift
//  MUVI-iOS
//
//  Created by MUVI on 5/23/17.
//  Copyright © 2017 Muvi. All rights reserved.
//


//Favourite Page -----
//

import Foundation
import UIKit

fileprivate func < <T : Comparable>(lhs: T?, rhs: T?) -> Bool {
    switch (lhs, rhs) {
    case let (l?, r?):
        return l < r
    case (nil, _?):
        return true
    default:
        return false
    }
}
//import ASToast

//MyProtocol,
class FavouriteViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,ActionBarNavControllerDelegate, UIGestureRecognizerDelegate,customLayoutDelegate
{
    
    //Outlet used for CollectionView
    @IBOutlet weak var myCollectionView: UICollectionView!
    // Variable used for appdeligate
    @IBOutlet weak var heightconst: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    // Variable used for Navigationbar Button
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // Variable used for cell re use identifier
    var reuseIdentifier = "Cell"
    // Variable used for offsetNumber
    var offsetNumber = 1;
    // Variable used for Limit
    var limitNo = 10
    // Variable used for main array
    var mainArray = [NSArray]()
    // Variable used for getting Controller()
    var objectC = Controller()
   
    // Variable used for count no of items
    var itemCount:String!
    // Variable used for getting searchbar
    var searchBar:UISearchBar = UISearchBar()
    // Variable used for checking wheather search on or off
    var isSearchOn = false;
    // Variable used for storing contentList array
    var contentListArray: [FavouriteViewModel] = [FavouriteViewModel]()
    // Variable used for getting activity indicator
    var activityIndicator :NVActivityIndicatorView!
    // Variable used for content_types_id
    var content_types_id:String = ""
    // Variable used for permalink as String
    var permalink: String!
    // Variable used for getting count value
    var count:Int = 1
    // Variable used for title name as String
    var titleName:String!
    // Variable used for no of column
    var columncount: Int = 0
    // Variable used for interior space
    var miniInteriorSpacing: Int = 0
    // Variable used for getting genere list
    var geneList: String = ""
    // Variable used for list of order
    var orderlist: String = "lastupload"
    // Variable used for getting the index path
    var selectedIndexPath = -1
    // Variable used for getting navigation controller
    var navController:ActionBarNavController!
    // Variable used for getting tapgesture
    var tapBGGesture: UITapGestureRecognizer!
    // Variable used for finding menu show or hide
    var menuShow: Bool = false
    // Variable used for choosing preferred language
    var langChoose:String!
    
    //google cast
    // Outlet for miniview
    @IBOutlet weak var miniView: UIView!
    // Variable used for getting timer
    var timer:Timer!
    //outlet used for getting height constraints
    @IBOutlet weak var heightconstraint: NSLayoutConstraint!
    // Variable used for getting mini media view controller
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // Variable used for getting remote client
    var remoteClient:GCKRemoteMediaClient!
    // Variable used for getting media data as string
    var mediaData:String!
    // Variable used for gogle cast button
//    var googleCastButto:GCKUICastButton!
    // Variable used for device scanner
   // private var deviceScanner: GCKDeviceScanner
    // Variable used for getting media information
    var mediaInformation: GCKMediaInformation?
    // Variable used for
    var castToSwitchButton:UIButton!
    // Variable used for getting title array
    var titles:[Content] = [Content]()
    // Variable used for button
    var myBtn: UIBarButtonItem!
    // Variable used for movie stream unique id
    var movie_stream_uniq_id:String!
    // Variable used for getting episode
    var is_episode:String!
    // Variable used for getting the left bar button
    var leftBarButton: ENMBadgedBarButtonItem?
    // Variable used for getting notification as string
    var notify:String!
    // Variable used for getting count no of notification
    var noti_count = 0
  
    @IBOutlet weak var subView: UIView!
    //added by sujit for chromecast
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    // Variable used for getting the media status of chrome cast
    var chromecastTimer : Timer!
    // Variable used for getting current track index value
    var active_track_index:String = "0"
    //variable for flag value chromecast playpause
    var activeCasting = false
    //outlet for castview view
    @IBOutlet weak var Castview: ChromeCastView!
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
   
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appD.kGCKMediaDefaultReceiverApplicationID
    }()
    
    required init(coder aDecoder: NSCoder) {
//        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
//            kGCKMediaDefaultReceiverApplicationID)
//        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
        super.init(coder: aDecoder)!
    }
   
    
    
    /// handleLongPress : for gesture recognizer used function
    ///
    /// - Parameter gestureRecognizer: UILongPressGestureRecognizer
    @objc func handleLongPress(_ gestureRecognizer : UILongPressGestureRecognizer){
        
        if (gestureRecognizer.state == UIGestureRecognizer.State.ended){
            return
        }
            
        else if gestureRecognizer.state == .began {
            
            let p = gestureRecognizer.location(in: self.myCollectionView)
            
            if let indexPath = self.myCollectionView.indexPathForItem(at: p) {
                self.selectedIndexPath = indexPath.row
                
                self.myCollectionView.reloadData()
            }
        
        }
        
    }
    override func viewWillDisappear(_ animated: Bool) {
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
    }
 
    override func viewDidLoad() {
        super.viewDidLoad()
         GCKCastContext.sharedInstance().sessionManager.add(self)
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        if let fv = UserDefaults.standard.string(forKey: "my_favourite"){
            self.navigationItem.title = fv
        }else{
            self.navigationItem.title = "My Favorite"
        }
        
        self.navigationItem.accessibilityLabel = "My Favorites"
        //long press
        let lpgr : UILongPressGestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        
        lpgr.minimumPressDuration = 1.0 // 1 second press
        lpgr.allowableMovement = 15 // 15 points
        lpgr.delegate = self
        lpgr.delaysTouchesBegan = true
        self.myCollectionView?.addGestureRecognizer(lpgr)
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.myCollectionView.backgroundColor = UIColor.clear
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)

        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )

        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
      
        self.myCollectionView.delegate = self
        self.myCollectionView.dataSource = self
     
        
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.ViewFav()
        }
        else
        {
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            destination.mainPageComing = "favpage"
            
            
            let navigationController = UINavigationController(rootViewController: destination)
             navigationController.modalPresentationStyle = .fullScreen
            present(navigationController, animated: false, completion: nil)
        }
        
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: googleCastButto)
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        
        let button5 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(FavouriteViewController.searchOption(_:)))
        
        //added by dipya for tags
        button5.accessibilityIdentifier = "search"
        
        //CMS enabled by Dipya
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isChromecastEnable") == "0"{
            
            navigationItem.setRightBarButtonItems([button5], animated: false)
        }
        else
        {
            navigationItem.setRightBarButtonItems([button5,spaceButton], animated: false)
        }
  
        self.navigationController?.navigationBar.isTranslucent = false
        
        
        //items in the navigation bar as white
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        print("FavouriteViewController")
        
        
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            
            if UserDefaults.standard.string(forKey:  "lang_count") == "1"{
                if let c = UserDefaults.standard.string(forKey:  "profile"){
                    
                    self.navController.setMenuList([UserDefaults.standard.string(forKey:  "profile") as Any,UserDefaults.standard.string(forKey:  "language_popup_language") as Any,UserDefaults.standard.string(forKey:  "purchase_history") as Any,UserDefaults.standard.string(forKey:  "logout") as Any])
                    
                }
            }
            else{
                if let c = UserDefaults.standard.string(forKey:  "profile"){
                    
                    self.navController.setMenuList([UserDefaults.standard.string(forKey:  "profile") as Any, UserDefaults.standard.string(forKey: "language_popup_language") as Any,UserDefaults.standard.string(forKey:  "purchase_history") as Any, UserDefaults.standard.string(forKey:  "logout") as Any])
                    
                }
                
            }
            
        }
        else{
            if let c = UserDefaults.standard.string(forKey:  "login"){
                if UserDefaults.standard.string(forKey:  "lang_count") == "1"{
                    
                    self.navController.setMenuList([UserDefaults.standard.string(forKey:  "login") as Any,UserDefaults.standard.string(forKey: "btn_register") as Any])
                }
                else{
                    self.navController.setMenuList([UserDefaults.standard.string(forKey:  "login") as Any,UserDefaults.standard.string(forKey:  "btn_register") as Any, UserDefaults.standard.string(forKey:  "language_popup_language") as Any])
                }
            }
        }
        
        
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(FavouriteViewController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        
        
       
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            noti_count = 0
        }
        leftBarButton?.badgeValue = "\(noti_count)"
        
        
        navigationItem.leftItemsSupplementBackButton = true
        
        
        navigationItem.setLeftBarButton(button2, animated: false)

        NotificationCenter.default.addObserver(self, selector: #selector(refreshList(_:)), name: NSNotification.Name(rawValue: "indexPathRecieved"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.ViewFav), name: NSNotification.Name(rawValue: "viewFavoriteList"), object: nil)
        
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        
    }
    override func viewWillAppear(_ animated: Bool) {
        
        self.appD.allowRotate = false
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        GCKCastContext.sharedInstance().sessionManager.add(self)
        
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(FavouriteViewController.update), userInfo: nil, repeats: true);
        
        if self.appD.isReadyToCast == true  &&  self.appD.playedInChromecast
        {
            self.subView.isHidden = true
            self.audioMiniheit.constant = 0
            let _ : GCKCastContext = GCKCastContext.sharedInstance()
            
            self.appD.activeCasting ? self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal) : self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
            self.Castview.isHidden = false
            self.heightconst.constant = 140
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(FavouriteViewController.update), userInfo: nil, repeats: true);
            
            
        }
            
        else {
            
            self.Castview.isHidden = true
           if AudioPlayerManager.shared.isPlaying() {
                
                self.subView.isHidden = false
                self.audioMiniheit.constant = 60
                self.heightconst.constant = 62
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
                self.heightconst.constant = 0
            }
        }
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation") // editated by suraj
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        
    }
    
    @objc func searchOption(_ sender:AnyObject)
    {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        self.navigationController?.pushViewController(destination!, animated: true)
        
//        let navBar = UINavigationController(rootViewController: destination!)
//         navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
    }
   
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheit.constant = 60
        self.heightconst.constant = 62
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        self.heightconst.constant = 0
        AudioPlayerManager.shared.stop()
    }
    /// reloadnotificationcount : for getting number of notification
    @objc func reloadnotificationcount()  {
        
        let deviceID = UIDevice.current.identifierForVendor!.uuidString
        
        self.noticount(["authToken": (self.appD.authToken),"device_id": deviceID,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: (self.appD.appBaseUrl) + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    
                }
                else
                {
                    var con = 0
                    
                    con = UserDefaults.standard.integer(forKey: "countt")
                    self.leftBarButton?.badgeValue = "\(con)"
                    //}
                    if con == 0{
                        self.notify = "Notification"
                        let defaults = UserDefaults.standard
                        defaults.setValue(self.notify, forKey: "notify")
                        defaults.synchronize()
                    }else{
                        self.notify = "Notification (\(con))"
                        let defaults = UserDefaults.standard
                        defaults.setValue(self.notify, forKey: "notify")
                        defaults.synchronize()
                        
                    }
                    
                    
                }
                
            })
        }
        
    }
    
    /// noticount : GetNoOfUnreadNotification
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: getting post data in _succeeded and _ msg
    func noticount(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        let deviceID = UIDevice.current.identifierForVendor!.uuidString//getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
       

        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
           
            guard let data = data else {
                return
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
           
            
                if let parseJSON = json {
                    
                    if let success = parseJSON["status"] as? String {
                        if success == "Success"{
                            let defaults = UserDefaults.standard
                            //self.count = parseJSON["count"] as? Int
                            defaults.set(parseJSON["count"] as! String, forKey: "countt")
                            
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
 
    /// settingsBGTapped : when setting button tapped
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
    
    //***** API call for remove from favourite list ----- ******
    /// removeForFav : called when favourite button unchecked
    ///
    /// - Parameter sender: AnyObject
    @objc func removeForFav(_ sender:AnyObject){
        
        
        
        
        print("Dipya00-\(self.appD.authToken) --- Selected Index:- \(self.selectedIndexPath)")
        print("Dipya01-\(String(describing: self.titles[selectedIndexPath].muvi_uniq_id))")
        print("Dipya02-\(String(describing: self.contentListArray[0].is_episode))")
        print("Dipya03-\(UserDefaults.standard.string(forKey: "id")!)")
        
        
        self.activityIndicator.startAnimating()
        
        self.is_episode = self.contentListArray[0].is_episode
        
        self.removingFavData(["authToken": self.appD.authToken,"movie_uniq_id": self.titles[selectedIndexPath].muvi_uniq_id!, "content_type":self.contentListArray[0].is_episode!, "user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appD.appBaseUrl + "DeleteFavList") { (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                }
                else
                {
                    print("removed")
                    let jsonFileName = UserDefaults.standard.string(forKey: "getContentDetailsJsonFile") ?? "ContentDetails"
                    if Storage.fileExists(jsonFileName, in: .caches) {
                        Storage.remove(jsonFileName, from: .caches)
                    }
                    print("Content for Removing Array :-\(self.contentListArray.count)")
                    
                    self.contentListArray.remove(at: self.selectedIndexPath)
                    self.selectedIndexPath = -1
                    if self.contentListArray.count == 0{
                        var no_content = "No Content to display."
                        var alert = "Alert"
                        
                        if let con = UserDefaults.standard.string(forKey: "no_content")
                        {
                            no_content = con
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
                        
                        let alertController = UIAlertController(title: alert, message: no_content, preferredStyle: .alert)
                        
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
                    self.myCollectionView.reloadData()
                    
                    self.activityIndicator.stopAnimating()
                    
                }
            })
        }
        
    }
    
    /// removingFavData : for removing favourite data when favourite button unchecked
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Post data in _succeeded and _msg
    func removingFavData(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        //var request = URLRequest(url:myUrl!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["movie_uniq_id"], forHTTPHeaderField: "movie_uniq_id")
        request.setValue(params["content_type"], forHTTPHeaderField: "content_type")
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
                    
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        
                        print("Succes: \(success)")
                        
                        if success == 200{
                            postCompleted(true, "Removed successfully")
                            
                        }
                            
                        else
                        {
                            
                            
                            postCompleted(false, "Please check your Internet Connection.")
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

    /// dissmiss : for dismissing
    ///
    /// - Parameter sender: Any
    @objc func dissmiss(_ sender: Any)
    {
        if let c = self.objectC.task{
            if c.state == .completed || self.objectC.task.state == .running
            {
                print("Satys its running")
                self.objectC.task.cancel()
            }
        }
        self.dismiss(animated: false, completion: nil)
        
        
        //triggering notifiation for data reload in Details Page
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
    }

    var contentType:String!
    var index:Int! = 0
    
    /// refreshList : for getting refresh and activity indicator effect
    ///
    /// - Parameter notification: NSNotification
    @objc func refreshList(_ notification: NSNotification)
    {
        print("enter here")
        
        self.activityIndicator.stopAnimating()
        
        if let myDict = notification.object as? [String:Any]
        {
            print("notification")
            if let myInt = myDict["myRow"] as? Int {
                index = myInt
                
                self.ViewFav()
                
                return
                
            }
        }
    }

    //**** Calling API call for View Favourite List ----- *****
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    
    /// ViewFav : for calling favourite Method
    @objc func ViewFav()
    {
        
        print("View Favourite method is called")
        self.contentListArray.removeAll()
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
            
            
            
            self.postForFav(["authToken": self.appD.authToken,"user_id": UserDefaults.standard.string(forKey: "id")!], url: self.appD.appBaseUrl + "ViewFavourite") { (succeeded: Bool, msg: String,_ data:[Content],itemC:Int) -> () in
                
                DispatchQueue.main.async(execute: { () -> Void in
                    print("Coming here for Fav........")
                    
                    
                    self.activityIndicator.stopAnimating()
                    if (!succeeded)
                    {
                        
                        var no_content = "No Content to display."
                        var alert = "Alert"
                        var error_data_fetching = "Error in data fetching. Please try again."
                        if let con = UserDefaults.standard.string(forKey: "no_content")
                        {
                            no_content = con
                        }
                        
                        if let con = UserDefaults.standard.string(forKey: "alert")
                        {
                            alert = con
                        }
                        
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            error_data_fetching = con
                        }
                        
                        var btnok:String = "Ok"
                        
                        if let con = UserDefaults.standard.string(forKey:"btn_ok")
                        {
                            btnok = con
                        }
                        print("not success")
                        if itemC == 0
                        {
                            let alertController = UIAlertController(title: alert, message: no_content, preferredStyle: .alert)
                            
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
                        else
                        {
                            
                            let alertController = UIAlertController(title: alert, message: error_data_fetching, preferredStyle: .alert)
                            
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
                    else
                    {
                        
                        
                        if data.count == 0
                        {
                            self.myCollectionView?.isHidden = true
                            
                            var no_content = "No Content to display."
                            var alert = "Alert"
                            
                            if let con = UserDefaults.standard.string(forKey: "no_content")
                            {
                                no_content = con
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
                            
                            let alertController = UIAlertController(title: alert, message: no_content, preferredStyle: .alert)
                            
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
                        else
                        {
                         
                            let contentList = data.map({return FavouriteViewModel(favouriteModel: $0)})
                            self.contentListArray.append(contentsOf: contentList)
                           // self.contentListArray = data.map({return FavouriteViewModel(favouriteModel: $0)})
                            
                            print("Content Array :-\(self.contentListArray.count)-- tt:- \(String(describing: self.contentListArray[0].name))")
                             print("Content Array :-\(self.contentListArray.count)-- tt:- \(String(describing: self.contentListArray[0].muvi_uniq_id))")
                            let cellSize = self.getCollectionViewCellSize(imageUrl: self.contentListArray[0].poster_url!)
                            self.imageSizeWidth = cellSize.width
                            self.imageSizeHeight = cellSize.height
                            self.itemCount = String(itemC)
                            self.myCollectionView?.isHidden = false
                            self.myCollectionView?.reloadData()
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
            self.myCollectionView?.isHidden = true
            self.activityIndicator.stopAnimating()
            
        }
        
    }

    
    /// postForFav : post methodology when favourite clicked
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: getting post value in _succeeded , _msg , _data and _itemCount
    func postForFav(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[Content],_ itemCount:Int) -> ()) {
        

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
        //print("Permalink" + params["permalink"]!)
        self.titles = [Content]()
        let item_count:Int = 0
        
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        
        //orderby
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")


        let task = session.dataTask(with: request, completionHandler: { data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error",[Content](),item_count)
                return
            }
                        
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
                if let parseJSON = json {
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["status"] as? Int { //code
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success == 200)
                        if isEqual == false{
                            NSLog("3")
                            postCompleted(false, "Authentication Failure",self.titles,item_count)
                        }
                        else
                        {
                            let stringNumber:String = parseJSON["item_count"] as! String//check 412
                            var itemCount:Int
                            itemCount = Int(stringNumber)!
                            let myBoard: NSArray = parseJSON["movieList"] as? NSArray ?? NSArray()
                           
                            for index:Int in 0  ..< myBoard.count {
                                
                                let json = myBoard[index] as! NSDictionary
                                
                                var name = ""
                                var id = ""
                                var poster = ""
                                var perm:String
                                var muvi_Uniqe_id = ""
                                let movie_stream_uniq_id  = ""
                                
                                var movie_id = ""
                                let movie_stream_id = ""
                                var ppv_plan_id = ""
                                var full_movie = ""
                                var genre = ""
                                var release_date = ""
                                var content_types_id = ""
                                var is_converted = ""
                                var is_ppv = 0
                                var video_duration = ""
                                
                                var embeddedUrl = ""
                                
                                // NSLog("\(index)")
                                if let namecheck = json["title"] as? String
                                {
                                    name = namecheck
                                }
                                else
                                {
                                    name = ""
                                }
                                print(name)
                                
                                if let muvi_uniq_i = json["movie_uniq_id"] as? String
                                {
                                    muvi_Uniqe_id = muvi_uniq_i
                                }
                                else
                                {
                                    muvi_Uniqe_id = ""
                                }
                                if let idCheck = json["movie_id"] as? String
                                {
                                    id = idCheck
                                }
                                else
                                {
                                    id = ""
                                }
                                
                                if let posterCheck = json["poster"] as? String
                                {
                                    poster = posterCheck
                                }
                                else
                                {
                                    poster = ""
                                }
                                var story:String
                                if let stor = json["story"] as? String
                                {
                                    story = stor
                                }
                                else
                                {
                                    story = ""
                                }
                                
                                if let permCheck = json["permalink"] as? String
                                {
                                    perm = permCheck
                                }
                                else
                                {
                                    perm = ""
                                }
                                
                                if let embeddedUr = json["embeddedUrl"] as? String
                                {
                                    embeddedUrl = embeddedUr
                                }
                                else
                                {
                                    embeddedUrl = ""
                                }
                                
                                if let movie_i = json["movie_id"] as? String
                                {
                                    movie_id = movie_i
                                }
                                if let ppv_plan_i = json["ppv_plan_id"] as? String
                                {
                                    ppv_plan_id = ppv_plan_i
                                }
                                
                                if let full_movi = json["full_movie"] as? String
                                {
                                    full_movie = full_movi
                                }
                                else
                                {
                                    full_movie = ""
                                }
                                
                                
                                if let directo = json["genre"] as? String
                                {
                                    genre = directo
                                    var genSt = genre.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
                                    genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
                                    genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
                                    genre = genSt
                                    
                                }
                                else
                                {
                                    genre = ""
                                }
                                
                                var is_episode = ""
                                if let release_dat = json["release_date"] as? String
                                {
                                    release_date = release_dat
                                }
                                else
                                    
                                {
                                    release_date = ""
                                }
                                
                                if let content_types_i = json["content_types_id"] as? String
                                {
                                    content_types_id = content_types_i
                                }
                                
                                if let is_converte = json["is_converted"] as? String
                                {
                                    is_converted = is_converte
                                }
                                else{
                                    is_converted = ""
                                }
                                
                                if let is_pp = json["is_ppv"] as? Int
                                {
                                    is_ppv = is_pp
                                }
                                else{
                                    is_ppv = 0
                                }
                                
                                if let video_duratio = json["video_duration"] as? String
                                {
                                    video_duration = video_duratio
                                }
                                else{
                                    video_duration = ""
                                }
                                
                                if let is_episod = json["is_episode"] as? String
                                {
                                    is_episode = is_episod
                                }
                                else
                                {
                                    is_episode = ""
                                }
                                
                                let movie:Content = Content(movie_stream_uniq_id: movie_stream_uniq_id, movie_id: movie_id, movie_stream_id: movie_stream_id, muvi_uniq_id: muvi_Uniqe_id, permalink: perm, ppv_plan_id: ppv_plan_id, name: name, full_movie: full_movie, story: story, genre: genre, release_date: release_date, content_types_id: content_types_id, is_converted: is_converted, poster_url: poster, is_ppv: is_ppv, video_duration: video_duration, is_episode: is_episode, embeddedUrl: embeddedUrl,is_play_list: "",list_id: "")
                                
                                self.titles.append(movie)
                                print("Muvi Id:- \(String(describing: self.titles[0].muvi_uniq_id))")
                                
                            }
                            postCompleted(true, "Data Received",self.titles,itemCount)
                            
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error",self.titles,item_count)
                }
            }
            catch {
                postCompleted(false, "Error",self.titles,item_count)
            }
        })
        
        task.resume()

    }
    
    /// canAutoRotate : used for auto rotating
    ///
    /// - Returns: Bool
    @objc override func canAutoRotate() -> Bool {
        return false
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
       
        return self.contentListArray.count
    }
   func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FavouriteControllerCell", for: indexPath) as! FavouriteControllerCell
       
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        cell.favouriteViewModel = contentListArray[indexPath.row]
        cell.removeFavBtn.isHidden = true
        
        if self.selectedIndexPath >= 0 && indexPath.row == selectedIndexPath{
            cell.removeFavBtn.isHidden = false
            cell.removeFavBtn.setFAIcon(icon: .FATimes, iconSize: 25, forState: .normal)
            cell.removeFavBtn.addTarget(self, action: #selector(FavouriteViewController.removeForFav(_:)), for: .touchUpInside)
        }
    
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        
        return UIEdgeInsets(top: 3, left: 0, bottom: 3, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 3
    }
    
    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5.0
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if self.contentListArray[0].poster_url!.contains("/no-image."){
            let cellSize = self.getCollectionViewCellSize(imageUrl: "https://api.muvi.com/themes/mobplay/images/No-Image-Vertical.png")
            let width = cellSize.width
            let height = cellSize.height
            return CGSize(width: width, height: height);
        }
        else{
             return CGSize(width: self.imageSizeWidth, height: self.imageSizeHeight);
        }
        
    }

    var subtitleIndex:Int = 1
    
    /// subtitleoffFun : when clicked on subtitle off
    ///
    /// - Parameter noti: NSNotification
    @objc func subtitleoffFun(_ noti:NSNotification) {
        if self.remoteClient == nil{
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        }else{
            let index:Int = noti.object as! Int
        print("erwhjk:- \(index)")
        self.subtitleIndex = index
        if index == 0 {
            
            self.remoteClient.setActiveTrackIDs([])
            
        }else{
            
            let indexx:Int = index - 1
            let innn = NSNumber(value: indexx)
            
            self.remoteClient.setActiveTrackIDs([innn])
            self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
          
            print(self.active_track_index)
        }
        }
    }
    //Function for converting Timeinterval to String
    //Created by Sujit
    // Returns time
    func stringFromTime(interval: TimeInterval) -> String {
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if self.contentListArray.count <= 0 {
            return
        }
        if (self.contentListArray[indexPath.row].content_types_id) == "2" || (self.contentListArray[indexPath.row].content_types_id) == "1" ||  (self.contentListArray[indexPath.row].content_types_id) == "4"
        {
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            
//            let navigationController = ActionBarNavController(rootViewController: destination)
            let permalink = self.contentListArray[indexPath.row].permalink!
            let name = self.contentListArray[indexPath.row].name!
            let story = self.contentListArray[indexPath.row].story!
            let genre = self.contentListArray[indexPath.row].genre!
            destination.name = name
            destination.story = story
            destination.permalink = permalink
            destination.genre = genre
            destination.videoDurations = self.contentListArray[indexPath.row].video_duration!
            destination.releaseDate = self.contentListArray[indexPath.row].release_date!
            destination.poster = self.contentListArray[indexPath.row].poster_url
            destination.is_episode = self.contentListArray[indexPath.row].is_episode!
//            navigationController.modalPresentationStyle = .fullScreen
//            present(navigationController, animated: false, completion: nil)
            self.navigationController?.pushViewController(destination, animated: true)
            let backItem = UIBarButtonItem()
            backItem.title = "Back"
            navigationItem.backBarButtonItem = backItem
        }else if self.contentListArray[indexPath.row].content_types_id == "5" || (self.contentListArray[indexPath.row].content_types_id) == "6"{
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            destination.permalink = self.contentListArray[indexPath.row].permalink!
            destination.isFavBool = true
            
            self.navigationController?.pushViewController(destination, animated: true)
        }
        else {
            print("Episodes multipart coming here!!!!")
            
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
            
//            let navigationController = ActionBarNavController(rootViewController: destination)
            let permalink = self.contentListArray[indexPath.row].permalink!
            
            let name = self.contentListArray[indexPath.row].name!

            destination.name = name
            destination.permalink = permalink
            destination.permalinkForFollow = permalink
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        
        if section == 0
        {
            return "Filter By"
        }
        else
        {
            return "Sort By"
        }
        
    }

    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int){
        
        let header = view as! UITableViewHeaderFooterView
        header.textLabel?.textColor = UIColor.textColor()
    }
    
}

extension FavouriteViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.contentListArray.removeAll()
            self.ViewFav()
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
// MARK: - ChromeCast Delegates
extension FavouriteViewController: GCKSessionManagerListener,GCKGenericChannelDelegate {
    
    
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
        
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        
        
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonObject)
            if let json = String(data: jsonData, encoding: .utf8) {
                channel.sendTextMessage(json, error: nil)
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        
        
    }
    
    func castChannelDidConnect(_ channel: GCKGenericChannel) {
        
        print("Connected Channel")
        GCKCastContext.sharedInstance().sessionManager.add(self)
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        
        jsonObject.setValue(UserDefaults.standard.string(forKey: "chromecast_splash_image_url"), forKey: "splash_image")
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonObject)
            if let json = String(data: jsonData, encoding: .utf8) {
                channel.sendTextMessage(json, error: nil)
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        
    }
    /// sessionManager : for getting session when started
    ///
    /// - Parameters:
    ///   - sessionManager: GCKSessionManager
    ///   - session: GCKCastSession
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session starts")
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        chk.delegate = self
        session.add(chk)
        
        self.appD.isReadyToCast = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(DetailsPage.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(FavouriteViewController.update), userInfo: nil, repeats: true);
        
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
    }
    
    /// sessionManager : for managing session data
    ///
    /// - Parameters:
    ///   - sessionManager: GCKSessionManager
    ///   - session: GCKSession
    ///   - error: Error
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end here")
        guard error == nil else { return }
        
        //  if self.dataAarray[0].isADV == false{
        // self.castToSwitchButton.setTitle("Watch Now", forState: UIControlState.normal)
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        
        self.remoteClient = nil
        
        self.Castview.isHidden = true
        
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        UserDefaults.standard.set(1,forKey: "indexvalue")
        
    }
    /// castChannelDidDisconnect : for disconnecting channel from cast
    ///
    /// - Parameter channel: GCKGenericChannel
    func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
        print("Disconnected Channel")
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        self.remoteClient = nil
        self.heightconst.constant = 0
        self.Castview.isHidden = true
        
        
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
        
    }
    /// update : for updation after playing
    @objc func update()   {
        if self.remoteClient != nil{
          
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let _ : GCKCastContext = GCKCastContext.sharedInstance()
                let data = ChromeCastUtility.shared.getValue()
              
                self.Castview.castTitle.text = data.castTitle
                self.Castview.castSeason.text = data.castSeason
                
                
                self.Castview.castPoster.kf.setImage(with: URL(string: data.castPoster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.Castview.castPoster.contentMode = .scaleToFill
                }
                
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                let videoDuration = Double(content_duration?.streamDuration ?? 0.0)
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                
                if Controller.SubtitleModel.count > 1 {
                    self.Castview.castSubTitlebtn.isHidden = false
                    self.Castview.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.Castview.castSubTitlebtn.isHidden = true
                }
                
                
                print("StatusMedia:- Playing")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                
                
                self.Castview.isHidden = true
                
                
                
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                UserDefaults.standard.set(1,forKey: "indexvalue")
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                print("StatusMedia:- unknwon")
                self.Castview.isHidden = true
                
                
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
            }
            else{
                self.appD.playedInChromecast = false
                print("StatusMedia:- paused")
            }
            
        }
        
    }
    //chromeCastarrowbtnbtnClicked : Action for chromeCastarrowbtnbtnClicked
    ///created by sujit
    ///Return : void
    @objc func expandedBtnClicked(){
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "ChromeCastFullView") as! ChromeCastFullView
        let navbar = UINavigationController(rootViewController: destination)
         navbar.modalPresentationStyle = .fullScreen
        self.present(navbar, animated: true, completion: nil)
    }
    //chromecast playbtnclicked
    
    @objc func chromeCastPlaybtnClicked(){
        self.appD.activeCasting = !self.appD.activeCasting
        if self.remoteClient != nil && self.appD.activeCasting{
            self.remoteClient.play()
            
            self.Castview.castPlaybtn.setImage(UIImage(named: "castpausebtn"), for: .normal)
            
        }else{
            if self.remoteClient != nil {
                
                self.remoteClient.pause()
                self.Castview.castPlaybtn.setImage(UIImage(named: "castplaybtn"), for: .normal)
            }
            
        }
    }
    //chromecast subtitlebtn clicked
    @objc func subTitlebtnClicked(){
        if self.appD.isReadyToCast == true{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
            
            destination.SubtitleArray = Controller.SubtitleModel
            self.present(destination, animated: true, completion: nil)
        }else{
            print("Not connected")
        }
    }
    ///
    /// - Parameter sender: Any
    @IBAction func sutltbutnclick(_ sender: Any) {
        DispatchQueue.main.async(execute: { () -> Void in
            if self.appD.isReadyToCast == true{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
               destination.SubtitleArray = Controller.SubtitleModel
                self.present(destination, animated: true, completion: nil)
                
            }
            else{
                print("Not connected")
            }
        })
    }

}
