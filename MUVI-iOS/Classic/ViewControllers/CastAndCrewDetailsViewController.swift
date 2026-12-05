//
//  CastAndCrewDetailsViewController.swift
//  MUVI-iOS
//
//  Created by Dipya on 28/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK

class CastAndCrewDetailsViewController: UIViewController,ActionBarNavControllerDelegate, UIGestureRecognizerDelegate, UICollectionViewDataSource, UICollectionViewDelegate, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegateFlowLayout
{
    
    @IBOutlet weak var tableview: UITableView!
    //VAriable used for Navigation Controller
    var navController:ActionBarNavController!
    //VAriable used for GestureRecognizer
    var tapBGGesture: UITapGestureRecognizer!
    // Variable used for activity Indicator
    var activityIndicator:NVActivityIndicatorView!
    //VAriable used for Menu
    var menuShow: Bool = false
    //label variable for description
    var desc:UILabel = UILabel()
    // variable used for permalink
    var permalink: String?
    // variable used foe appdeligate
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    // variable used foe navigation bar button
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // variable used for cast and crew array
    var CastCrewDetailsArray:[CastCrewDetailsViewModel] = [CastCrewDetailsViewModel]()
    // variable used for posterUrl string
    var posterURL:String = ""
    // variable used for postername string
    var posterName:String = ""
    // variable used for story string
    var story:String = ""
    // variable used for content type string
    var content_types_id:String = ""
    // variable used for genre string
    var genre:String = ""
    // variable used for posterUrl string
    var posterURLString:String = ""
    // variable used for name string
    var name:String = ""
    // variable used for summary string
    var summary:String = ""
    // variable used for cast_image string
    var cast_image:String = ""
    // variable used for release_date string
    var followStatus:Int = 0
    var release_date:String = ""
    // variable used for search bar typed string
    var searchComeing:String!
    // Variable used for accessing Controller()
    var objectC = Controller()
    // variable used for rating show string
    var showrating:Int!
    // variable used for rating string
    var rating:String!
    // to store the permalink of content
    var permalinkForFollow = ""
    // variable used for reviews strings
    var reviews:String!
    
    //  variable used for determine imgae size if it is potrait or not
    var isPotrait = true
    
    // variable used for getting iposter image width
    var imageSizeWidth: CGFloat = 0.0
    
    // variable used for getting iposter image height
    var imageSizeHeight: CGFloat = 0.0
    
    // for states in array
    var states : Array<Bool>!
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var bgImage = UIImage()
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    ///Outlet for follow button
    var controler = Muvi6ApiController()
    //Follow Login Check
    var isFollowCheckLogin = "false"
    //Variable used for checking follow button
    var checkLoginFollowButton = UIButton()
    var followButton = UIButton()
    /// This variable is used to start a queue operation
    let apiQueue = OperationQueue()
    let followTitle = UserDefaults.standard.string(forKey: "follow") ?? "Follow"
    let UnfollowTitle = UserDefaults.standard.string(forKey: "following") ?? "Following"
    
    @IBOutlet weak var backButton: UIButton!
    //***** Loading of the function *****//
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setNeedsStatusBarAppearanceUpdate()
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.navigationController?.isNavigationBarHidden = true
        
        self.navigationItem.accessibilityLabel = "page_title_cast_crew"

        self.navigationController?.navigationBar.isTranslucent = false
        
        //items in the navigation bar as white
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        states = [Bool](repeating: true, count: 3)
        tableview.estimatedRowHeight = 44.0
        
        tableview.rowHeight = UITableView.automaticDimension
        
        //register table
        self.tableview.register(UINib(nibName: "CastCrewDetailsInfo", bundle: nil), forCellReuseIdentifier: "CastCrewDetailsInfoCell")
        self.tableview.register(UINib(nibName: "CastCrewDetailsInfoCollectionView", bundle: nil), forCellReuseIdentifier: "CastCrewDetailsInfoCollectionViewCell")
        self.tableview.register(UINib(nibName: "DescriptionCell", bundle: nil), forCellReuseIdentifier: "DescriptionCell")
        self.tableview.dataSource = self
        self.tableview.delegate = self
        
        self.tableview.estimatedRowHeight = 200.0
        self.tableview.rowHeight = UITableView.automaticDimension
        
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        self.backButton.setImage(UIImage(named: "back_icon") ?? UIImage(named: "back_icon"), for: .normal)
       
        self.backButton.tintColor = UIColor.white
        self.backButton.addTarget(self, action:  #selector(self.dismissVC(_:)), for: .touchUpInside)
       
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
//        activityIndicator.startAnimating()
        
        //function call
        self.castCrewDetails()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefresh(sender:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
        //******* removing back button image from storyboard and creating programmatically ----- Created by Dipya on *******
        
        let c  = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(CastAndCrewDetailsViewController.dismissVC(_:)))
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        //***** setting the icon in left nav bar ******
        navigationItem.leftItemsSupplementBackButton = false
        navigationItem.setLeftBarButton(c, animated: false)
                
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.tableview.backgroundColor = UIColor.appbackgroundColor()
        //if (self.appd.logOutStatus == 1 && self.appd.appKillStatus == 1) || self.appd.logOutStatus == 1{
        if UserDefaults.standard.integer(forKey: "logOutStatus") == 1 {
            UserDefaults.standard.removeObject(forKey: "FollowStatusForCast\(self.idForCast)")
            UserDefaults.standard.synchronize()
        }
    }
    
//    override var preferredStatusBarStyle: UIStatusBarStyle {
//        return .lightContent
//    }
    
    //code by debashish
    override func viewWillAppear(_ animated: Bool) {
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)

        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation") // editated by suraj
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
    }
    
    
    /// remoteRefresh : used for refresh for different state
    ///
    /// - Parameter sender:AnyObject
    @objc func remoteRefresh(sender:AnyObject) {
        self.appd.menuShow = false
        self.activityIndicator.startAnimating()
        self.view.addSubview(activityIndicator)
        
        
        let castDetailsOperation = BlockOperation{
            self.castCrewDetails()
        }
        apiQueue.addOperation(castDetailsOperation)
        
        if(self.isFollowCheckLogin == "true"){
            self.isFollowCheckLogin = "false"
            let followOperation = BlockOperation {
                self.followButtonClicked(self.checkLoginFollowButton)
            }
            apiQueue.addOperation(followOperation)
        }
        
    }
    
    
    
    /// dismissVC : Used for dismissal of ViewController
    ///
    /// - Parameter sender: Any
    @IBAction func dismissVC(_ sender: Any) {
        //self.dismiss(animated: true, completion: nil)
        self.navigationController?.popViewController(animated: true)
    }
    
    /// settingsBGTapped : Setting button Tapped function
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        self.navController.hideDropDownMenu()
        self.menuShow = false
        
        
    }
 
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        return true
    }
    
//    func preparedSources(text: String) -> [(text: String, textReplacementType: ExpandableLabel.TextReplacementType, numberOfLines: Int, textAlignment: NSTextAlignment)] {
//        return [(text, .word, 4, .left)]
//    }
  
    /// gestureRecognizer : used for menu gesture
    ///
    /// - Parameters:
    ///   - gestureRecognizer: UIGestureRecognizer
    ///   - otherGestureRecognizer: UIGestureRecognizer
    /// - Returns: Bool
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.menuShow == true{
            return true
        }
        return false
    }
    
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if CastCrewDetailsArray.count == 0{
            return 0
        }
        else{
            return 3
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
   
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell? = UITableViewCell()
        switch indexPath.section{
        case 0:
            if indexPath.row == 0
            {
                print("Checking for table view call")
                print(name)
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "CastCrewDetailsInfoCell", for: indexPath as IndexPath) as! CastCrewDetailsInfoCell
                
                cell.backgroundColor = UIColor.clear
//                cell.setBackgroundImage(image: self.bgImage)
                guard CastCrewDetailsArray.count > 0 else {
                    return cell
                }
                
                cell.castName.text =  self.CastCrewDetailsArray[0].castName
                self.cast_image = self.CastCrewDetailsArray[0].poster_url ?? ""
                cell.followButton.isHidden = true
                if UserDefaults.standard.string(forKey: "isFollow") == "1" && UserDefaults.standard.string(forKey: "can_follow_cast") == "1"
                {
                    cell.followButton.isHidden = true
                }
                else{
                    cell.followButton.isHidden = true
                }
              
                /// Check follow status
                
                self.idForCast = self.CastCrewDetailsArray[indexPath.row].idForCast ?? ""
                if UserDefaults.standard.integer(forKey: "logOutStatus") == 1{
                    UserDefaults.standard.removeObject(forKey: "FollowStatusForCast\(self.idForCast)")
                    
                }
                self.followStatus = UserDefaults.standard.integer(forKey: "FollowStatusForCast\(self.idForCast)")
                
                if self.followStatus == 0{
                   
                    cell.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                    cell.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                                postfixText: "  " + followTitle, size: 15, forState: .normal)
                }else{
                   
                    cell.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                    cell.followButton.setFAText(prefixText: "", icon: .FACheck,
                                                postfixText: "  " + UnfollowTitle, size: 15, forState: .normal)
                }
                cell.followButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
                self.followButton = cell.followButton
                
                cell.followButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
                //cell.followButton.accessibilityIdentifier = "viewtrailer"
                cell.followButton.titleLabel?.numberOfLines = 2
                
                
                cell.followButton.layer.cornerRadius = self.appd.cornerRadius
                cell.followButton.titleLabel?.textAlignment = .center
                if self.cast_image == ""{
                    cell.castImage.image = UIImage(named: "banner_preview")
                    cell.castImage.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
                    cell.castbckground.image = cell.castImage.image
                    cell.castbckground.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
                    
                }else{
               
                cell.castImage.kf.setImage(with: URL(string: self.cast_image), placeholder: UIImage(named: "banner_preview"), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    cell.castImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.castImage.contentMode = UIView.ContentMode.scaleAspectFill
                    cell.castImage.clipsToBounds = true
                    // Setting same image for blur background view
                    cell.castbckground.image = cell.castImage.image
                }
                }
                
                   // }
                cell.followButton.addTarget(self, action:  #selector(self.followButtonClicked(_:)), for: .touchUpInside)
                if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                    cell.followButton.isHidden = true
                }
                return cell
            }
            break;
        case 1:
            let cell = tableView.dequeueReusableCell(withIdentifier: "DescriptionCell", for: indexPath as IndexPath) as! DescriptionCell
            print("Story is: \(self.summary)")
           

            cell.castDescription.font = UIFont.lblNormal()
            //cell.castDescription.textColor = UIColor.textColor()
            var view_less = "View less"
            if let con = UserDefaults.standard.string(forKey: "view_less") {
                view_less = con
            }
           // self.summary = self.CastCrewDetailsArray[indexPath.row].story ?? ""
            cell.castDescription.text = self.summary
            
            return cell
//        case 2:
//            let cell = tableView.dequeueReusableCell(withIdentifier: "CastCrewDetailsInfoCollectionViewCell", for: indexPath as IndexPath) as! CastCrewDetailsInfoCollectionViewCell
//            cell.backgroundColor = UIColor.appbackgroundColor()
//            cell.viewCastCrewCollectionView.delegate = self
//            cell.viewCastCrewCollectionView.dataSource = self
//            cell.viewCastCrewCollectionView.backgroundColor = UIColor.clear
//            cell.viewCastCrewCollectionView.register(UINib(nibName: "CastCrewCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "CastCrewCollectionViewCell")
//
//            cell.viewCastCrewCollectionView.reloadData()
//
//            return cell
        default:
            break;
        }
        
        return cell!
    }
    
    
//    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
//        if section == 2{
//            let header = view as! UITableViewHeaderFooterView
//            header.backgroundColor = UIColor.clear
//            header.contentView.backgroundColor = UIColor.clear
//            header.tintColor = UIColor.clear
//            header.textLabel?.text = UserDefaults.standard.string(forKey: "filmography") ?? "Filmography"
//            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
//            if targetName == "Twisted Mirror TV"{
//                header.textLabel?.textColor = Color.white
//            }
//            else{
//                header.textLabel?.textColor = UIColor.buttonColor()
//            }
//           // header.textLabel?.textColor = UIColor.buttonColor()
//            header.textLabel?.font = UIFont.lblBold().withSize(16)
//        }
//
//    }
//    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
//        if self.CastCrewDetailsArray.count > 0 && section == 2{
//            return 50
//        }
//        else{
//            return 0
//        }
//
//    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        switch indexPath.section{
        case 0:
            if UIDevice.current.userInterfaceIdiom == .pad{
                 return self.view.frame.height * 0.5
            }else{
            return self.view.frame.height * 0.4
            }
        case 1:
            return UITableView.automaticDimension
//        case 2:
//            if(self.imageSizeHeight == 0.0){
//                return 0
//            }
//            else{
//                return self.imageSizeHeight + 30
//            }
            
        default:
            return 0
        }
    }
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
   
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return CastCrewDetailsArray.count
    }
    
    // make a cell for each cell index path
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CastCrewCollectionViewCell", for: indexPath) as! CastCrewCollectionViewCell
        
        cell.castCrewViewModel = CastCrewDetailsArray[indexPath.item]
        return cell
    }
  
    // MARK: - UICollectionViewDelegate protocol
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if self.CastCrewDetailsArray[indexPath.row].content_types_id! == "3"{
            
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
            
            destination.permalink = self.CastCrewDetailsArray[indexPath.row].permalink
            
            destination.permalinkForFollow = self.CastCrewDetailsArray[indexPath.row].permalink ?? ""
            self.navigationController?.pushViewController(destination, animated: true)
        }
        else{
            
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            
            destination.name = name
            destination.story = self.CastCrewDetailsArray[indexPath.row].story!
            destination.permalink = self.CastCrewDetailsArray[indexPath.row].permalink ?? ""
            destination.poster = self.CastCrewDetailsArray[indexPath.row].poster_url
            destination.content_types_id = self.CastCrewDetailsArray[indexPath.row].content_types_id!
            destination.genre = self.CastCrewDetailsArray[indexPath.row].genre
            destination.releaseDate = self.CastCrewDetailsArray[indexPath.row].release_date
            
            destination.rating = self.rating
            destination.reviews = self.reviews
         
            destination.showrating = self.showrating
            
            destination.searchComeing = "CastAndCrewDetails"
            
            
            self.navigationController?.pushViewController(destination, animated: true)
            
        }
        
    }
   
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
           return CGSize(width: self.imageSizeWidth, height: self.imageSizeHeight)
        
    }
    ///MARK:- This method is called when follow button is clicked
    @objc func followButtonClicked(_ sender: UIButton){
        let defaults = UserDefaults.standard
        
        if let name = defaults.string(forKey: "Keylogin"){
            var apiName = ""
            let category_id = defaults.string(forKey: "idForCast\(self.permalinkForFollow )")
            self.followStatus = UserDefaults.standard.integer(forKey: "FollowStatusForCast\(self.idForCast)")
            
            if self.followStatus == 0{
                apiName = "addFollow"
                self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                self.followButton.setFAText(prefixText: "", icon: .FACheck,
                                            postfixText: "  " + UnfollowTitle, size: 15, forState: .normal)
            }
            else{
                apiName = "unFollow"
                self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                self.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                            postfixText: "  " + followTitle, size: 15, forState: .normal)
            }
            self.followButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
            self.objectC.getFollowstatus(["authToken": self.appd.authToken,"follow_type": "2", "user_id":UserDefaults.standard.string(forKey: "id") ?? "","unique_id": category_id ?? " "], url: self.appd.appBaseUrl + apiName ){ (succeeded: Bool, code: Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    ////UIApplication.shared.endIgnoringInteractionEvents()
                    
                    if (!succeeded)
                    {
                        self.activityIndicator.stopAnimating()
                        if apiName == "addFollow" {
                            self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                            self.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                                        postfixText: "  " + self.followTitle, size: 15, forState: .normal)
                        }
                        else{
                            
                            self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                            self.followButton.setFAText(prefixText: "", icon: .FACheck,
                                                        postfixText: "  " + self.UnfollowTitle, size: 15, forState: .normal)
                        }
                        self.followButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
                        
                       
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }
                        
                        
                    }
                    else
                    {
                        
                        
                        self.activityIndicator.stopAnimating()
                        if apiName == "addFollow"{
                            
                            
                            self.followStatus = 1
                            UserDefaults.standard.set( self.followStatus, forKey: "FollowStatusForCast\(self.idForCast)")
                            
                        }
                        else{
                         self.followStatus = 0
                            UserDefaults.standard.set( self.followStatus, forKey: "FollowStatusForCast\(self.idForCast)")
                            
                            
                        }
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "FollowList"), object: nil)
                        self.tableview.reloadData()
                     
                        
                    }
                })
                
            }
        }
        else{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
           destination.mainPageComing = "FromCastandCrew"
            self.followStatus = 0
            UserDefaults.standard.set( self.followStatus, forKey: "FollowStatusForCast\(self.idForCast)")
            self.isFollowCheckLogin = "true"
            let navigationController = UINavigationController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            
        }
    }
    /// castcrewDetails : Function for Api Call
    func castCrewDetails() {
        
        if self.isInternetAvailable //|| Storage.fileExists("getCastDetail\(self.appd.lang )\(self.permalink ?? "").json", in: .caches)
        {
            print("permalinkOption:\(String(describing: self.permalink))")
            var userId:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                userId = con
            }
            
            // Getting data from cache
            if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.castDetails.value + (self.permalink ?? "")) {
                self.activityIndicator.startAnimating()
            }
            /// Loading cast details from caching
            if let castResponse = CacheController.shared.getCastCacheData(self.permalink ?? "")  {
                self.reloadingCastDetails(castDetailsOutput: castResponse)
            }
            
            //=========
            /// Loading cast details from API
            ApiGateway.shared.getCastDetails(self.permalink ?? "") { (output, error) in
                
                self.activityIndicator.stopAnimating()
                if let output = output {
                    self.reloadingCastDetails(castDetailsOutput: output)
                }
            }
           
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
    }
    
    func reloadingCastDetails(castDetailsOutput: CastDetailsOutputResponse){
        //self.activityIndicator.stopAnimating()
        self.CastCrewDetailsArray = (castDetailsOutput.castList?.castList?.map({ return
            CastCrewDetailsViewModel(castCrewModel: $0)
        }))!
        
       // self.activityIndicator.stopAnimating()
        print("Content Array in a table:-\(self.CastCrewDetailsArray.count)")
        
        if self.CastCrewDetailsArray.count > 0 {
            
            self.summary = self.CastCrewDetailsArray[0].story ?? ""
            var cellSize = CGSize(width: 0.0, height: 0.0)
            if self.isInternetAvailable{
                cellSize = self.getCollectionViewCellSize(imageUrl: self.CastCrewDetailsArray[0].poster_url ?? "")
                let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
                UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.permalink ?? "")")
                UserDefaults.standard.synchronize()
            }
            else{
                
                cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.permalink ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
            }
            self.imageSizeWidth = cellSize.width
            self.imageSizeHeight = cellSize.height
        }
        
        self.tableview?.isHidden = false
        //self.tableview.backgroundColor = .appbackgroundColor()
        self.tableview.reloadData()
    }
    var idForCast = ""
    /// castPostDetails : used for posting cast Details
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Stores data from response that is _ succeeded ,_ msg ,_ data, _name , _ summary , _ cast_image
  
    
}

//
// MARK: ExpandableLabel Delegate
//
/*extension CastAndCrewDetailsViewController: ExpandableLabelDelegate{
    
    func willExpandLabel(_ label: ExpandableLabel) {
        tableview.beginUpdates()
    }
    
    func didExpandLabel(_ label: ExpandableLabel) {
        let point = label.convert(CGPoint.zero, to: tableview)
        
        if let indexPath = tableview.indexPathForRow(at: point) as IndexPath? {
            states[indexPath.row] = false
        }
        tableview.endUpdates()
    }
    
    func willCollapseLabel(_ label: ExpandableLabel) {
        tableview.beginUpdates()
    }
    
    func didCollapseLabel(_ label: ExpandableLabel) {
        let point = label.convert(CGPoint.zero, to: tableview)
        if let indexPath = tableview.indexPathForRow(at: point) as IndexPath? {
            states[indexPath.row] = true
        }
        tableview.endUpdates()
    }
    
    
    func shouldCollapseLabel(_ label: ExpandableLabel) -> Bool {
        return true
    }
}*/


extension CastAndCrewDetailsViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            
            activityIndicator.startAnimating()
            self.castCrewDetails()
            
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
