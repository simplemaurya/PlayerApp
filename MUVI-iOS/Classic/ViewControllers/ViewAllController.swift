//
//  ViewAllController.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 08/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK
//import NVActivityIndicatorView
// FIXME: comparison operators with optionals were removed from the Swift Standard Libary.
// Consider refactoring the code to use the non-optional operators.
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
class ViewAllController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,MyProtocol,ActionBarNavControllerDelegate,customLayoutDelegate,GCKSessionManagerListener,GCKGenericChannelDelegate
    
{
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
        print("Called up\(message)")
        
        
        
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
    
    /// Added : Required for child content play
    
    var videoData:MuviPlayerModel?
    
    // movie url
    var movieUrl:String!
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var played_length:String = ""
    var isResume:Bool = false
    var movieUrls:String!
    var contentUuid:String! //Previously movie_stream_uniq_id
    var muvi_uniq_id:String!
    var story:String!
    /////////
    var noContentLabel: UILabel!
    var willStopLoading: Bool = false
    var willStopLoadingAdmin: Bool = false
    // filter variable
    var checkFilter = false
    @IBOutlet weak var adminPlaylistCollectionView: UICollectionView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var adminListtitleLabel: UILabel!
    //,ActionBarNavControllerDelegate
    @IBOutlet weak var myCollectionView: UICollectionView!
    @IBOutlet weak var shimmerView: UIView!
    
    // Appdeligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    //Search Button
    var searchButton: UIBarButtonItem!
    // BarButton
    var button2: UIBarButtonItem!
    // Filter Button
    var filterButton: UIBarButtonItem!
    // BarButton
    var button4: UIBarButtonItem!
    // Storing reuse Identifier
    var reuseIdentifier = "Cell"
    // offset number variable
    var offsetNumber = 1;
    // limit number variable
    var limitNo = 18
    // Contains main Array
    var mainArray = [NSArray]()
    // contains Controller()
    var objectC = Controller()
    
    // list of content array
    var contentListArray: [ContentX] = [ContentX]()
    // list of titles array
    var titles:[Content] = [Content]()
    // task url
    var task:URLSessionTask!
    // Number of items variable
    var itemCount:String!
    // Searchbar
    var searchBar:UISearchBar = UISearchBar()
    // For checking wheather search enable or not
    var isSearchOn = false;
    // Activity indicator variable
    var activityIndicator :NVActivityIndicatorView!
    // Content type variable
    var content_types_id:String!
    // Permaink variable
    var permalink: String!
    // Number of count variable
    var count:Int = 1
    // represents the content type Id
    var call:String!
    // Used for title name storing
    var titleName:String = ""
    // Used for number of column count
    var columncount: Int = 0
    //used for interior spacing
    var miniInteriorSpacing: Int = 0
    // used for genere list
    var geneList: String = ""
    //used for order ist
    var orderlist: String = ""
    // used for navigationbar
    var navController:ActionBarNavController!
    // used for tap gesture recogniser
    
    // used for checking menu show or hide
    var menuShow: Bool = false
    // used for language selection
    var langChoose:String!
    // used for timer
    var timer:Timer!
    //used for storing movie name
    var movieName:String!
    // used for date variable
    var dates:String!
    //used for genere
    var genres:String!
    // used for stories
    var storys:String!
    // used for duration
    var durations:String!
    //Outlet for dismiss button on Nav bar
    @IBOutlet weak var dismissButton: UIBarButtonItem!
    //Outlet for top constraints from collection view
    var alertUtility = AlertUtility()
    @IBOutlet weak var heightconst: NSLayoutConstraint!
    @IBOutlet weak var topConstraintsToSafeAreaFromAdminTitleView: NSLayoutConstraint!
    //@IBOutlet weak var topConstraintsToSafeAreaFollwView: NSLayoutConstraint!
    @IBOutlet weak var topConstraintsToSafeAreaFromAdminCollectionView: NSLayoutConstraint!
    //For Subtitle Data
    var subTitleLanguage:String = ""
    // for subtitle code
    var subTitleCode:String = ""
    // for sub title url store
    var subTitleUrl:String = ""
    var contentCategoryUuid: String = ""
    // var activityIndicator: NVActivityIndicatorView!
//    var barBu:UIBarButtonItem!
    // used for space bar on Nav Bar
    var spaceButton:UIBarButtonItem!
    //used for mini view on buttom
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // used for Remote client
    var remoteClient:GCKRemoteMediaClient!
    // used for storing media data
    var mediaData:String!
    // used for google chrome cast button
//    var googleCastButto:GCKUICastButton!
    // used for device scanning
    // private var deviceScanner: GCKDeviceScanner
    // used for media information
    var mediaInformation: GCKMediaInformation?
    // used for cast button
    var castToSwitchButton:UIButton!
    // used for default language store
    let defaultsLang = UserDefaults.standard
    // used for left bar button
    var leftBarButton: ENMBadgedBarButtonItem?
    // used for notification count
    var noti_count = 0
    // used for notification
    var notify:String!
    //added by sujit for chromecast
    var chromecastTimer: Timer!
    
    // used for active track index details
    var active_track_index:String = "0"
    // used for track array
    var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
    //var for Cromecast playpause
    var activeCasting = false
    // Outlet for cast view
    @IBOutlet weak var Castview: ChromeCastView!
    // filter array
    var filterByArray:[String] = [String]()
    var adminPlayListArray = [MovieListModal]()
    //genre name
    //follow status
    var isFollowStatus:Int?
    //sortby model class initialization
    var sortBy_Model:[SortByModel] = [SortByModel]()
    var default_Permalink = ""
   // var viewAllModels = [ViewAllViewModel]()
    var controler = Muvi6ApiController()
    //AOD Miniview
    // var subView = UIView()
    @IBOutlet weak var adminplaylistheight: NSLayoutConstraint!
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    //Follow Login Check
    var isFollowCheckLogin = "false"
    //Variable used for checking follow button
    var checkLoginFollowButton = UIButton()
    var posterImage = ""
    @IBOutlet weak var followButton: UIButton!
    let apiQueue = OperationQueue()
    // for PPV data
    var PPVData: PPVCheckModel?
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    //Shimmer view
    var shimmer: ViewallShimmer!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    let followTitle = UserDefaults.standard.string(forKey: "follow") ?? "Follow"
    let UnfollowTitle = UserDefaults.standard.string(forKey: "following") ?? "Following"
    var codeExecuted = false
    var sectionOffSet = 1
    var isDownloadClicked = false
    var viewAllModels = [ViewAllViewModel]()
    var bannerUrl = ""
    var parentContentList: ParentContentList? // used for nested content
    var relatedContentList = [RelatedContentList]() // used for nested content


    /// Pagination
    var contentCurrentPage = 1
    var contentsTotalCount = 0
//    var perPageContent = 12
    
    var isUserSubscribed = false
    var Isparent = ""
    var structureUuid = ""
    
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
    
    
    override var prefersStatusBarHidden : Bool {
        return false
    }
    
    var screenSize: CGRect!
    var screenWidth: CGFloat!
    var screenHeight: CGFloat!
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
    /// chromeCastPlaybtnClicked : Action for ChromecastPlaybtnClick
    ///
    /// - Returns: void
    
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
    /// subTitlebtnClicked : Action for subTitlebtnClicked
    ///
    /// - Returns: void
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        

        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.adminPlaylistCollectionView.isHidden = true
        self.adminplaylistheight.constant = 0
        self.titleLabel.isHidden = true
        self.adminListtitleLabel.isHidden = true
       
        self.topConstraintsToSafeAreaFromAdminTitleView.constant = 0
        self.noContentLabel = UILabel(frame: CGRect(x: 0, y: (self.view.frame.size.height/2)-30, width: self.view.frame.size.width, height: 30))
        self.view.addSubview(self.noContentLabel)
        
        self.noContentLabel.text = "No content Found."
        self.noContentLabel.font = UIFont.showLabel()
        self.noContentLabel.textColor = UIColor.white
        self.noContentLabel.textAlignment = .center
        self.noContentLabel.isHidden = true
        //self.noContentLabel.backgroundColor = .red
  
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.navigationItem.accessibilityLabel = (self.call == "1" ? "section_title" : "page_title")
        print(contentType ?? "")
        self.followButton.isHidden = true
        self.titleLabel.isHidden = true
        screenSize = UIScreen.main.bounds
        screenWidth = screenSize.width
        screenHeight = screenSize.height
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        
        self.Castview.castProgressbar.progress = 0.0
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        print("ViewAllController")
        
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        // self.adminPlaylistCollectionView.backgroundColor = .red
        var layout = self.adminPlaylistCollectionView.collectionViewLayout as! UICollectionViewFlowLayout
        layout.scrollDirection = .horizontal
        
        self.adminPlaylistCollectionView.register(UINib(nibName:"AdminPlayListCells",bundle:nil), forCellWithReuseIdentifier: "AdminPlayListCell")
        self.adminPlaylistCollectionView.dataSource = self
        self.adminPlaylistCollectionView.delegate = self
        
        // Okay Now
        let rect1 = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        GCKCastContext.sharedInstance().sessionManager.add(self)
        activityIndicator = NVActivityIndicatorView(frame: rect1, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        self.shimmer = ViewallShimmer(frame: self.shimmerView.bounds)
        self.shimmerView.clipsToBounds = true
        self.shimmerView.addSubview(self.shimmer)
        self.shimmerView.isHidden = true
        self.shimmer.startShimmeringEffect()
        self.view.addSubview(shimmer)
        
        self.loadCacheDataFeatureContent()

        self.loadCacheDtaContentList()

        NotificationCenter.default.addObserver(self, selector: (#selector(ViewAllController.didRotateMain(_:))), name:UIApplication.didChangeStatusBarOrientationNotification, object: nil)
        
        self.myCollectionView.delegate = self
        self.myCollectionView.dataSource = self
        self.myCollectionView.tag = 201
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(ViewAllController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(ViewAllController.searchOption(_:)))
        
        //added by dipya for tags
        searchButton.accessibilityIdentifier = "search"
        
        filterButton = UIBarButtonItem(image: UIImage(named: "funnel"), style: .plain, target: self, action: #selector(ViewAllController.filterOption(_:)))
        
        //added by dipya for tags
        filterButton.accessibilityIdentifier = "filter"
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        self.barBu = UIBarButtonItem(customView: googleCastButto)
        
//        navigationItem.leftItemsSupplementBackButton = false
        self.spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace
            , target: nil, action: nil)
        
        self.appD.multipartUUIDDict.removeAll()
        //dipya--- for nav bar item color
        
        let button4 = UIButton(type: .custom)
        button4.setFATitleColor(color: UIColor.navBarItemColorChange())
        button4.setFAIcon(icon: .FABell, iconSize: 24, forState: .normal)
        button4.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        button4.addTarget(self,
                          action: #selector(ViewAllController.gotoNotification(_:)),
                          for: .touchUpInside)
        
        //added by dipya for tags
        button4.accessibilityIdentifier = "notify_bell"
        
        let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(noti_count)")
        newBarButton.badgeBackgroundColor = .red
        newBarButton.badgeTextColor = .white
        leftBarButton = newBarButton
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            self.noti_count = 0
        }
        leftBarButton?.badgeValue = "\(noti_count)"
        //CMS enabled by Dipya
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isChromecastEnable") == "0" {
            navigationItem.setRightBarButtonItems(nil, animated: false)
        } else {
            navigationItem.setRightBarButtonItems([spaceButton], animated: false)
        }
    
        if defaults.bool(forKey: "FilterCaching") == true {
            defaults.set(false, forKey: "FilterCaching")
        }
        self.navigationItem.title = self.titleName
        if self.call == "1" {
            //CMS enabled by Dipya
            let defaults = UserDefaults.standard
            if defaults.string(forKey: "isChromecastEnable") == "0" {
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
//                    navigationItem.setRightBarButtonItems([leftBarButton!, searchButton], animated: false)
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
            }
            else
            {
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
//                    navigationItem.setRightBarButtonItems([leftBarButton!, searchButton,barBu,spaceButton], animated: false)
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                }
            }
            self.navigationItem.title = self.titleName
            self.followButton.isHidden = true
            self.titleLabel.isHidden = true
            ////self.topConstraintsToSafeAreaFollwView.constant = 0
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
            //self.topConstraintsToSafeAreaFromAdminCollectionView.constant = 0
            self.viewAllModels.removeAll()
            print("Feature Comming here")
            
            let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            indicatorView.startAnimating()
            self.myCollectionView.infiniteScrollIndicatorView = indicatorView
//            self.myCollectionView.infiniteScrollIndicatorView
            self.myCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
//            self.myCollectionView.infiniteScrollIndicatorView?.isHidden = false
            // Set custom indicator margin
            self.myCollectionView.infiniteScrollIndicatorMargin = 40
            // Set custom trigger offset
            self.myCollectionView.infiniteScrollTriggerOffset = 500
            
            self.myCollectionView.addInfiniteScroll { [weak self] (collView) -> Void in
                self?.featureContentFunc()
            }
            self.myCollectionView.beginInfiniteScroll(false)
        }
        else if self.call == "2"
        {
            //CMS enabled by Dipya
            let defaults = UserDefaults.standard
            
            //add by dipya for target
            
            if defaults.string(forKey: "isChromecastEnable") == "0"{
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    //                        self.navigationItem.setRightBarButtonItems([leftBarButton!,searchButton], animated: true)
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    self.navigationItem.setRightBarButtonItems([searchButton], animated: true)
                }
            }
            else
            {
                
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    //                        self.navigationItem.setRightBarButtonItems([leftBarButton!,searchButton,barBu,spaceButton], animated: true)
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                }
                
            }
            self.navigationItem.title = self.titleName
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
            
            
            let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            indicatorView.startAnimating()
            self.myCollectionView.infiniteScrollIndicatorView = indicatorView
            self.myCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
//            self.myCollectionView.infiniteScrollIndicatorView?.
//            self.myCollectionView.infiniteScrollIndicatorView?.isHidden = false
            // Set custom indicator margin
            self.myCollectionView.infiniteScrollIndicatorMargin = 40
            // Set custom trigger offset
            self.myCollectionView.infiniteScrollTriggerOffset = 500
            
            self.myCollectionView.addInfiniteScroll { [weak self] (collView) -> Void in
                self?.ContentListFunc(gen: "", order: "")
            }
            self.myCollectionView.beginInfiniteScroll(false)
            
            print("Normal Content Comming here\(String(describing: self.contentType))")
            
        } else if self.call == "3" {
            print("Nested Content")
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
//            self.loadingNestedContentList(contentList: self.parentContentList!)
            
            let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            indicatorView.startAnimating()
            self.myCollectionView.infiniteScrollIndicatorView = indicatorView
            self.myCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
//            self.myCollectionView.infiniteScrollIndicatorView?.isHidden = false
            // Set custom indicator margin
            self.myCollectionView.infiniteScrollIndicatorMargin = 40
            // Set custom trigger offset
            self.myCollectionView.infiniteScrollTriggerOffset = 500
            
            self.myCollectionView.addInfiniteScroll { [weak self] (collView) -> Void in
                self?.callForNestedContentChildList()
            }
            self.myCollectionView.beginInfiniteScroll(false)
        } else if self.call == "4" {
            print("Related Content")
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
//            self.loadingRelatedContentList()
            
            let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            indicatorView.startAnimating()
            self.myCollectionView.infiniteScrollIndicatorView = indicatorView
            self.myCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
//            self.myCollectionView.infiniteScrollIndicatorView?.isHidden = false
            // Set custom indicator margin
            self.myCollectionView.infiniteScrollIndicatorMargin = 40
            // Set custom trigger offset
            self.myCollectionView.infiniteScrollTriggerOffset = 500
            
            self.myCollectionView.addInfiniteScroll { [weak self] (collView) -> Void in
                self?.callForRelatedContent()
            }
            self.myCollectionView.beginInfiniteScroll(false)
        }
        else {
            //CMS enabled by Dipya
            let defaults = UserDefaults.standard
            if defaults.string(forKey: "isChromecastEnable") == "0"{
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    //                        navigationItem.setRightBarButtonItems([leftBarButton!, searchButton], animated: false)
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
            }
            else
            {
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    //                        navigationItem.setRightBarButtonItems([leftBarButton!, searchButton,barBu,spaceButton], animated: false)
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                }
            }
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshList(_:)), name: NSNotification.Name(rawValue: "indexPathRecieved"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(ViewAllController.remoteRefresh(sender:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(ViewAllController.filterValue(_:)), name: NSNotification.Name(rawValue: "filterValue"), object: nil)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            self.followButton.isHidden = true
        }
       
    }
    
    override var prefersHomeIndicatorAutoHidden: Bool {
        return true
    }
    ///MARK:- SetUp Follow Button
    //This is all setup for follow button
    func setUpFollowButton(){
        let defaults = UserDefaults.standard
        let category_id = defaults.string(forKey: "categoryId\(contentType ?? "")")
        if UserDefaults.standard.integer(forKey: "logOutStatus") == 1{
            UserDefaults.standard.removeObject(forKey: "categoryId\(category_id ?? "")")
            // UserDefaults.standard.removeObject(forKey: "FollowStatusForCategory\(contentType ?? "")")
            
            UserDefaults.standard.synchronize()
        }
      
        self.checkLoginFollowButton = (self.followButton)!
        if defaults.string(forKey: "isFollow") == "1" && defaults.string(forKey: "can_follow_category") == "1"{
            self.navigationItem.title = ""
            self.followButton.isHidden = true
            
            self.titleLabel.textColor = UIColor.textColor()
            
        }
        else
        {
            self.navigationItem.title = self.titleName
          //  self.titleLabel.isHidden = true
            self.followButton.isHidden = true
//            self.topConstraintsToSafeArea.constant = 0
        }
        /// Check follow status
        
        if defaults.integer(forKey: "categoryId\(category_id ?? "")") == 0{
            self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
            self.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                        postfixText: "  " + self.followTitle, size: 15, forState: .normal)
        }else{
            self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
            self.followButton.setFAText(prefixText: "", icon: .FACheck,
                                        postfixText: "  " + UnfollowTitle, size: 15, forState: .normal)
        }
        self.followButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        self.followButton.backgroundColor = UIColor.buttonColor()
        self.followButton.titleLabel?.textColor = UIColor.textColor()
        self.followButton.titleLabel?.font = UIFont.genereLabel()
        self.followButton.layer.cornerRadius = self.appD.cornerRadius
        self.followButton.clipsToBounds = true
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            self.followButton.isHidden = true
        }
        self.setUpConstraints()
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
        self.audioMiniheight.constant = 60
        self.heightconst.constant = 62
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheight.constant = 0
        self.heightconst.constant = 0
        AudioPlayerManager.shared.stop()
    }
    //This is called when we clicked on follow button
    @IBAction func followButtonClicked(_ sender: UIButton) {
        let defaults = UserDefaults.standard
        let category_id = defaults.string(forKey: "categoryId\(contentType ?? "")")
        if let name = defaults.string(forKey: "Keylogin"){
            var apiName = ""
            //self.isFollowStatus = UserDefaults.standard.integer(forKey: "FollowStatusForCategory\(contentType ?? "")")
            self.isFollowStatus = UserDefaults.standard.integer(forKey: "categoryId\(category_id ?? "")")
            
            if self.isFollowStatus == 0{
                apiName = "addFollow"
                self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                self.followButton.setFAText(prefixText: "", icon: .FACheck,
                                            postfixText: "  " + self.UnfollowTitle, size: 15, forState: .normal)
                
            }
            else{
                apiName = "unFollow"
                self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                self.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                            postfixText: "  " + self.followTitle, size: 15, forState: .normal)
                
                
            }
            self.activityIndicator.startAnimating()
            self.objectC.getFollowstatus(["authToken": self.appD.authToken,"follow_type": "1", "user_id":UserDefaults.standard.string(forKey: "id") ?? "","unique_id": category_id ?? ""], url: self.appD.appBaseUrl + apiName ){ (succeeded: Bool, code: Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    ////UIApplication.shared.endIgnoringInteractionEvents()
                    
                    self.activityIndicator.stopAnimating()
                    
                    if (!succeeded)
                    {
                        if apiName == "addFollow"{
                            
                            self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                            self.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                                        postfixText: "  " + self.followTitle, size: 15, forState: .normal)
                        }
                        else{
                            self.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                            self.followButton.setFAText(prefixText: "", icon: .FACheck,
                                                        postfixText: "  " + self.UnfollowTitle, size: 15, forState: .normal)
                        }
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
                        
                        
                        
                        if apiName == "addFollow"{
                            
                            
                            
                            
                            self.isFollowStatus = 1
                            // isFollowStatus
                            // UserDefaults.standard.set(self.isFollowStatus, forKey: "FollowStatusForCategory\(self.contentType ?? "")")
                            UserDefaults.standard.set(self.isFollowStatus, forKey: "categoryId\(category_id ?? "")")
                            UserDefaults.standard.synchronize()
                            
                        }
                        else{
                            
                            
                            self.isFollowStatus = 0
                            //UserDefaults.standard.set(self.isFollowStatus, forKey: "FollowStatusForCategory\(self.contentType ?? "")")
                            UserDefaults.standard.set(self.isFollowStatus, forKey: "categoryId\(category_id ?? "")")
                            
                            UserDefaults.standard.synchronize()
                        }
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "FollowList"), object: nil)
                        
                        
                    }
                })
                
            }
        }
        else{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            
            
            
            destination.mainPageComing = "FromViewAll"
            self.isFollowStatus = 0
            UserDefaults.standard.set(self.isFollowStatus, forKey: "categoryId\(category_id ?? "")")
            // UserDefaults.standard.set(isFollowStatus, forKey: "FollowStatusForCategory\(contentType ?? "")")
            UserDefaults.standard.synchronize()
            self.isFollowCheckLogin = "true"
            
            
            
            
            
            let navigationController = UINavigationController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            
        }
    }
    // getFilterDetails : FilterDetails  function
    //Mark getFilterDetails Function Description it takes 2 parameter
    /// - Parameter sender: authToken
    ///  lang_code
    
    
    func getFilterDetails()
    {
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }
        if self.isInternetAvailable {
            
            self.objectC.getFilterDetailsFunc(["authToken":self.appD.authToken,"lang_code": (self.appD.lang)], url: self.appD.appBaseUrl + "getFilterDetails")
            {
                (Success:Bool, msg:String,_ data:[SortByModel],_ dataFilter :[String],_ datapermalink : String) -> () in
                DispatchQueue.main.async {
                    
                    // self.activityIndicator.stopAnimating()
                    
                    if (!Success)
                    {
                        if UserDefaults.standard.string(forKey: "required_data_not_found") != nil
                        {
                            self.ContentListFunc(gen: self.geneList, order: "")
                            
                        }else{
                            
                            
                        }
                        
                    }
                    else
                    {
                        self.filterByArray.removeAll()
                        self.sortBy_Model.removeAll()
                        self.filterByArray.append(contentsOf:dataFilter)
                        self.sortBy_Model.append(contentsOf:data)
                        self.default_Permalink = datapermalink
                        self.orderlist = datapermalink
                        UserDefaults.standard.set(self.default_Permalink, forKey: "defaultSortByOption")
                        self.ContentListFunc(gen: self.geneList, order: self.default_Permalink)
                        if self.filterByArray.count == 0 && self.sortBy_Model.count == 0{
                            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
//                                self.navigationItem.setRightBarButtonItems([self.leftBarButton!,self.searchButton,self.barBu,self.spaceButton], animated: false)
                                self.navigationItem.setRightBarButtonItems([self.searchButton], animated: false)
                            }
                            else{
                                self.navigationItem.setRightBarButtonItems([self.searchButton,self.spaceButton], animated: false)
                            }
                            
                        }else{
                            self.filterButton = UIBarButtonItem(image: UIImage(named: "funnel"), style: .plain, target: self, action: #selector(ViewAllController.filterOption(_:)))
                            
                            self.filterButton.accessibilityIdentifier = "filter"
                            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                                //self.navigationItem.setRightBarButtonItems([self.leftBarButton!,self.searchButton,self.filterButton,self.barBu,self.spaceButton], animated: false)
                                self.navigationItem.setRightBarButtonItems([self.searchButton,self.spaceButton], animated: false)
                            }
                            else{
                                self.navigationItem.setRightBarButtonItems([self.searchButton,self.spaceButton], animated: false)
                            }
                        }
                        
                    }
                }
            }
        }else
        {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    
    
    //MARK: -Admin Playlist API
    func callAdminPlayListAPI() {
    
        
        //
        if Reachability.isConnectedToNetwork() == true{
            
            self.activityIndicator.startAnimating()
            
            self.objectC.calledApiforAdminPlayList(["authToken":self.appD.authToken,
                                                    "permalink":self.permalink ?? "","genre":"","orderby":"",
                                                    "limit":String(limitNo),"offset": "\(sectionOffSet)"], url: self.appD.appBaseUrl + "getContentList")
            {
                (Success:Bool, msg:String, data: [MovieListModal], itemC: String, category_id:String) -> () in
                
                DispatchQueue.main.async {
                    
                    self.activityIndicator.stopAnimating()
                    
                    if (!Success)
                    {
                        self.willStopLoadingAdmin = true
                        print("not success")
                        var no_content = "No Content to display."
                        var alert = "Alert"
                        let error_data_fetching = "Error in data fetching. Please try again."
                        if let con = UserDefaults.standard.string(forKey: "no_content")
                        {
                            no_content = con
                        }
                        
                        if let con = UserDefaults.standard.string(forKey: "no_content_alert")
                        {
                            alert = con
                        }
                        var btnok:String = "Ok"
                        
                        if let con = UserDefaults.standard.string(forKey:"btn_ok")
                        {
                            btnok = con
                        }
                        
                        print("not success")
                        self.willStopLoadingAdmin = true
                        if itemC == "0"
                        {
                            self.adminPlaylistCollectionView.isHidden = true
                            self.adminplaylistheight.constant = 0
                          //  self.topConstraintsToSafeArea.constant = 0
                        }
                        else
                        {
                            self.adminListtitleLabel.isHidden = true
                            self.titleLabel.isHidden = true
                            
                        }
                        self.setUpConstraints()
                    }
                    else
                    {
                        self.adminPlayListArray.append(contentsOf: data)
                        
                       self.adminPlaylistCellSize = self.getCollectionViewCellSize(imageUrl: self.adminPlayListArray[0].poster_playlist)
                        self.titleLabel.textColor = UIColor.textColor()
                            if self.adminPlayListArray.count > 0{
                                    self.titleLabel.text = "Playlists"
                                    self.adminplaylistheight.constant = self.adminPlaylistCellSize.height + 10.0
                                
                                self.titleLabel.isHidden = false
                                
                                    
                                }else{
                                 //   self.topConstraintsToSafeArea.constant = 0
                                    self.adminplaylistheight.constant = 0
                                    self.titleLabel.text = ""
                                self.titleLabel.isHidden = true
                                
                                }
                        
                        
                        
                        
                        self.setUpConstraints()
                       //  self.adminPlaylistCollectionView.reloadData()
//                        self.adminPlaylistCollectionView.backgroundColor = .red
//                        self.myCollectionView.backgroundColor = .blue
                        
                    }
                }
            }
        }
        else
        {
            self.alertUtility.showAlertDefault(vc: self, message: "no_content_alert")
            //self.alertUtility.showAlertDefault(title: UserDefaults.standard.string(forKey: "no_content_alert"), vc: self, message: Constant.No_INTERNET_MSG)
        }
    }
    
    func noContentFound(){
        self.shimmerView.isHidden = true
        self.shimmer.stopShimmeringEffect()
        self.activityIndicator.stopAnimating()
    
        if (self.adminPlayListArray.count == 0) && (self.viewAllModels.count == 0){
            self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: "no_content_alert")
        }else if (self.viewAllModels.count == 0){
            self.noContentLabel.isHidden = false
            self.noContentLabel.text = "No Content to display"
        }else{
            self.noContentLabel.isHidden = false
            self.noContentLabel.text = "No Content to display"
        }
    }
    //======
    
    var stringValueGenre = ""
    var stringValueOrderBy = ""
    
    // Below notification use for genreand Filter by Array
    //use this
    /// filterValue : used for filtering
    ///
    /// - Parameter notification: NSNotification
    @objc func filterValue(_ notification:NSNotification)
    {
        if (checkFilter){
            self.checkFilter = false
            let dict = notification.object as! NSDictionary
            let receivedgenre = dict["genre"] as! [String]
            let receivedorderBy = dict["orderBy"] as! [String]
            
            stringValueGenre = receivedgenre.joined(separator: ",")
            print(stringValueGenre)
            
            stringValueOrderBy = receivedorderBy.joined(separator: ",")
            print(stringValueOrderBy)
            
            
            self.viewAllModels.removeAll()
            self.offsetNumber = 1 //code add by santanu
            self.willStopLoading = false
            self.orderlist = stringValueOrderBy
            self.geneList = stringValueGenre
            self.ContentListFunc(gen: self.geneList, order: self.orderlist)
        }
    }
    
    
    
    // code chaGCKCastContext.sharedInstance().sessionManager.remove(self)nged
    override func viewWillDisappear(_ animated: Bool) {
        GCKCastContext.sharedInstance().sessionManager.remove(self)
        self.appD.menuShow = false
        UserDefaults.standard.removeObject(forKey: "datapermalink")
        self.navController.hideDropDownMenu()
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
    }
    
    /// remoteRefresh : used for refresh for different state
    ///
    /// - Parameter sender:AnyObject
    @objc func remoteRefresh(sender:AnyObject) {
        self.appD.menuShow = false
        self.myCollectionView.isHidden = true
        self.activityIndicator.startAnimating()
        self.viewAllModels.removeAll()
        self.offsetNumber = 1
        self.willStopLoading = false
        if self.call == "1"
        {
            //CMS enabled by Dipya
            let defaults = UserDefaults.standard
            if defaults.string(forKey: "isChromecastEnable") == "0"{
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                
                
            }
            else
            {
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                }
                
                
            }
            
            
            print("Feature Comming here")
            self.loadCacheDataFeatureContent()
            self.featureContentFunc()
        }
        else
        {
            if self.call == "2"
            {
                //CMS enabled by Dipya
                let defaults = UserDefaults.standard
                
                if defaults.string(forKey: "isChromecastEnable") == "0"{
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        self.navigationItem.setRightBarButtonItems([searchButton,filterButton], animated: true)
                    }
                    else{
                        self.navigationItem.setRightBarButtonItems([searchButton], animated: true)
                    }
                }
                else {
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                    }
                    else{
                        self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                    }
                }

                print("Normal Content Comming here\(String(describing: self.contentType))")
                
                
//                let contentListOperation = BlockOperation{
//
//                    self.getFilterDetails()
//                }
//                apiQueue.addOperation(contentListOperation)
                
//                if(self.isFollowCheckLogin == "true"){
//                    self.isFollowCheckLogin = "false"
//                    let followOperation = BlockOperation {
//                        self.followButtonClicked(self.checkLoginFollowButton)
//                    }
//                    apiQueue.addOperation(followOperation)
//                }
            }
            else
            {
                
                //CMS enabled by Dipya
                let defaults = UserDefaults.standard
                if defaults.string(forKey: "isChromecastEnable") == "0"{
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        self.navigationItem.setRightBarButtonItems([searchButton], animated: true)
                    }
                    else{
                        self.navigationItem.setRightBarButtonItems([searchButton], animated: true)
                    }
                    
                    
                }
                else
                {
                    
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                    }
                    else{
                        self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                    }
                    
                }
                
                
            }
        }
        
        self.activityIndicator.stopAnimating()
    }
    
    
    /*func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
     
     return true
     }
     func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
     if self.appD.menuShow == true{
     return true
     }
     return false
     }*/
    /// showMenu : for showing option menu
    ///
    /// - Parameter sender: AnyObject
    @objc func gotoNotification(_ sender:AnyObject)  {
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "Notificationn") as! Notificationn
        let navigationController = UINavigationController(rootViewController: destination)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: false, completion: nil)
        
    }
    
    /// searchOption : for Searching
    ///
    /// - Parameter sender: AnyObject
    @objc func searchOption(_ sender:AnyObject)
    {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        self.navigationController?.pushViewController(destination!, animated: true)
        
//        let navBar = UINavigationController(rootViewController: destination!)
//        navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
    }
    
    
    
    /// dissmiss : for dismissal
    ///
    /// - Parameter sender: Any
    @objc func dissmiss(_ sender: Any)
    {
        print("---isBeingPresented", isBeingPresented)
        if self.call == "2" {
            if isBeingPresented {
                self.navigationController?.popViewController(animated: true)
            }
            self.dismiss(animated: false, completion: nil)
        } else {
            if !isBeingPresented {
                self.dismiss(animated: true, completion: nil)
            }
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    var contentType:String!
    var index:Int! = 0
    
    /// refreshList : for refreshing and Notification show
    ///
    /// - Parameter notification: NSNotification
    @objc func refreshList(_ notification: NSNotification)
    {
        print("enter here")
        self.viewAllModels.removeAll(keepingCapacity: false)
        self.activityIndicator.stopAnimating()
        //notification.object as? [String:AnyObject]
        if let myDict = notification.object as? [String:Any]
        {
            print("notification")
            if let myInt = myDict["myRow"] as? Int {
                index = myInt
                if let c = self.activityIndicator
                {
                    c.stopAnimating()
                }
                self.contentType = self.appD.myList[index]
                if self.call == "2"
                {
                    self.ContentListFunc(gen: self.geneList, order: self.orderlist)
                    return
                }
            }
        }
    }
    
    
    
    /// filterOption : for filtering
    ///
    /// - Parameter sender: AnyObject
    @objc func filterOption(_ sender:AnyObject)
    {
        self.checkFilter = true
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        let destination = FilterbyandSortbyViewController(nibName: "FilterbyandSortbyViewController", bundle: nil)
        
        
        let defaults = UserDefaults.standard
        
        destination.filterByArray = self.filterByArray
        destination.sortBy_Model = self.sortBy_Model
        let array = [self.defaultsLang.string(forKey: "filter_by")!, self.defaultsLang.string(forKey: "sort_by")!]
        // destination?.selectedGenreArray.append(contentsOf: array)
        destination.showGenreOrderInHederArray = [String]()
        if defaults.string(forKey: "datapermalink") != nil {
            destination.selectedSortedArray.append(self.orderlist)
        }else{
            destination.selectedSortedArray.append(self.default_Permalink)
        }
        destination.showGenreOrderInHederArray.append(contentsOf: array)
        destination.selectedFilterArray = [String]()
        destination.selectedFilterArray = self.geneList.components(separatedBy: ",")
        //
        let navBar = UINavigationController(rootViewController: destination)
        navBar.modalPresentationStyle = .fullScreen
        self.present(navBar, animated: false, completion: nil)
        
    }
    
    @objc func didRotateMain(_ sender:AnyObject)
    {
        self.myCollectionView.reloadData()
    }
    
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    var adminPlaylistCellSize: CGSize = .zero
    //added by sujit for autogeneratedfeatured content
    var User_id:String!
    
    func loadCacheDataFeatureContent() {
        
        if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value + self.permalink) {
            //activityIndicator.startAnimating()
            self.shimmerView.isHidden = false
        }
        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value + self.permalink) && (self.contentCurrentPage == 1){
            self.myCollectionView?.isHidden = false
            if let featureContentsListResponse = CacheController.shared.getFeatureContentsCacheData(featureSectionUuid: self.permalink) {
                self.reloadingFeatureContent(featureContentsListOutput: featureContentsListResponse)
            }
        }
        
    }
    
    /// featureContentFunc : all feature details function
    func featureContentFunc()
    {
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.myCollectionView.finishInfiniteScroll()
                return
            }
        }
        
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.User_id = UserDefaults.standard.string(forKey: "id")
        }else{
            self.User_id = ""
        }
        if self.isInternetAvailable
        {
            //self.shimmer.startShimmeringEffect()
            //activityIndicator.startAnimating()
                       
            //==============

            ApiGateway.shared.getFeatureContents(isMiniFeature: 0, featureSectionUuid: self.permalink, userUuid: self.User_id, page: 1, perPage: 10, contentCurrentPage: contentCurrentPage) { [self] (output, page, error) in
                if let output = output {
                    print("ffff\(output.featuredContentList?.featuredContentList?[0].sectionContentList?.pageInfo?.totalCount), \(output.featuredContentList?.featuredContentList?[0].sectionContentList?.contentList?.count)")
                    self.adminPlaylistCollectionView.isHidden = true
                    self.adminplaylistheight.constant = 0
                    self.shimmerView.isHidden = true
                    self.activityIndicator.stopAnimating()
                    self.shimmer.stopShimmeringEffect()
                    self.contentsTotalCount = output.featuredContentList?.featuredContentList?[0].sectionContentList?.pageInfo?.totalCount ?? 0
                    
                    if self.contentCurrentPage == 1 {
                        self.viewAllModels.removeAll()
                    }
                    
                    self.contentCurrentPage += 1
                    self.reloadingFeatureContent(featureContentsListOutput: output)
                    self.myCollectionView.finishInfiniteScroll()
                    
                } else {
                   // self.activityIndicator.stopAnimating()
                    self.willStopLoading = true
                    
                    self.myCollectionView?.isHidden = true
                    self.myCollectionView.backgroundColor = UIColor.white
                    self.myCollectionView.finishInfiniteScroll()
                    self.shimmerView.isHidden = true
                    self.activityIndicator.stopAnimating()
                    self.shimmer.stopShimmeringEffect()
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
                    
                    var btnok:String = "Ok"
                    
                    if let con = UserDefaults.standard.string(forKey:"btn_ok")
                    {
                        btnok = con
                    }
                    let alertController = UIAlertController(title: alert, message: no_content, preferredStyle: .alert)
                    
                    let okAction = UIAlertAction(title: btnok, style: .default) {
                        UIAlertAction in
                        NSLog("OK Pressed")
                        self.dismiss(animated: true, completion: nil)
                    }
                    alertController.addAction(okAction)
                    self.present(alertController, animated: true, completion: nil)
                    
                }
            }
            
        }
        else{
            self.shimmerView.isHidden = true
            self.activityIndicator.stopAnimating()
            self.shimmer.stopShimmeringEffect()
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
            self.myCollectionView?.isHidden = true
            self.myCollectionView.backgroundColor = UIColor.clear
            //self.shimmer.stopShimmeringEffect()
        }
        
    }
    func reloadingFeatureContent(featureContentsListOutput: FeatureContentsListOutputResponse) {
        
        let viewAllModel = featureContentsListOutput.featuredContentList?.featuredContentList?[0].sectionContentList?.contentList?.map({
            return ViewAllViewModel(context: $0)
        })
        
        self.navigationItem.title = self.titleName
        self.viewAllModels.append(contentsOf: viewAllModel ?? [ViewAllViewModel]())
        var cellSize = CGSize(width: 0.0, height: 0.0)
        if self.isInternetAvailable{
            cellSize = self.getCollectionViewCellSize(imageUrl: self.viewAllModels[0].poster_url!)
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
            UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.contentType ?? "")")
            UserDefaults.standard.synchronize()
        }
        else {
            cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.contentType ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
        }
        
        self.imageSizeWidth = cellSize.width
        self.imageSizeHeight = cellSize.height
        //self.itemCount = String(itemC)
        self.shimmerView.isHidden = true
        self.shimmer?.stopShimmeringEffect()
        self.activityIndicator?.stopAnimating()
        self.myCollectionView?.isHidden = false
        self.myCollectionView?.reloadData()
        self.myCollectionView?.layoutIfNeeded()
    }
    //SetUp COnstraints for follow and Admin feature
    
    func setUpConstraints(){
        if self.followButton.isHidden && self.titleLabel.isHidden {
            
            //self.topConstraintsToSafeAreaFollwView.constant = 0.0
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = 0.0
            //                       self.topConstraintsToSafeAreaFromAdminCollectionView.constant = 0.0
        }
        else if self.followButton.isHidden {
            //self.topConstraintsToSafeAreaFollwView.constant = 0.0
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = 0.0
            self.topConstraintsToSafeAreaFromAdminCollectionView.constant = 30.0
        }
        else if self.titleLabel.isHidden {
            // //self.topConstraintsToSafeAreaFollwView.constant = 0.0
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = 0.0
            // self.topConstraintsToSafeAreaFromAdminCollectionView.constant = 0.0
        }
    }
    
    
    /// getFeautreContent : get detail of the specfied feature
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Post data in _succeeded , _msg , _data and _itemCount
    func getFeautreContent(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentX],_ itemCount:Int) -> ()) {
        
        if Storage.fileExists("getAppFeaturedContent\(params["section_id"] ?? "")\(params["lang_code"] ?? "").json", in: .caches) {
            
            let data = Storage.retrieve("getAppFeaturedContent\(params["section_id"] ?? "")\(params["lang_code"] ?? "").json", from: .caches, as: Data())
            let jsonData = try! JSONDecoder().decode([ContentX].self, from: data)
            postCompleted(true, "Data Received", jsonData, jsonData.count)
        }
        else {
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
            self.titles = [Content]()
            let item_count:Int = 0
            var request = URLRequest(url: URL(string: url)!)
            
            let sessionConfiguration = URLSessionConfiguration.default
            let session = URLSession(configuration: sessionConfiguration)
            let queue = DispatchQueue.global(qos: .background)
            
            request.httpMethod = "POST"
            request.setValue(params["section_id"], forHTTPHeaderField: "section_id")
            request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
            request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
            request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.setValue("mobile", forHTTPHeaderField: "platform")
            request.setValue("1", forHTTPHeaderField: "feature_content_offset")
            request.setValue("10", forHTTPHeaderField: "feature_content_limit")
            
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            queue.async(execute: {
                
                self.task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                    guard let data = data else {
                        return postCompleted(false, "Error",[ContentX](),item_count)
                    }
                    
                    
                    //                var json:NSDictionary!
                    do {
                        //                    json =  try! JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                        let parseJSON = try JSONDecoder().decode(MainData.self, from: data)
                        if parseJSON.status == "Error" {
                            postCompleted(false, "Authentication Failure",[ContentX](),0)
                        }
                        else
                        {
                            guard let myBoard = parseJSON.section else {
                                return
                            }
                            var titles:[ContentX] = [ContentX]()
                            for index:Int in 0  ..< myBoard.count {
                                let json = myBoard[index]
                                
                                //                            var genre:String
                                //                            if let directo = json.genre
                                //                            {
                                //                                genre = directo
                                //                                var genSt = genre.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
                                //                                genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
                                //                                genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
                                //                                genre = genSt
                                //                            }
                                //                            else
                                //                            {
                                //                                genre = ""
                                //                            }
                                //json.genre = json.genre ?? []
                                titles.append(json)
                            }
                            let data = try JSONEncoder().encode(titles)
                            if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                                Storage.addObject(data, to: .caches, as: "getAppFeaturedContent\(params["section_id"] ?? "")\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                            }
                            postCompleted(true, "Data Received",titles,myBoard.count)
                        }
                    }
                    catch let error{
                        print(error)
                        postCompleted(false, "Authentication Failure",[ContentX](),0)
                        
                    }
                })
                
                self.task.resume()
            })
        }
    }
    
    
    /// reloadnotificationcount : for reloading
    @objc func reloadnotificationcount()  {
        
        let deviceID = self.objectC.getUniqueDeviceIdentifierAsString()
        print("\(self.appD.authToken), \(deviceID)")
        
        self.objectC.noticount(params: ["authToken": (self.appD.authToken),"device_id": deviceID,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: (self.appD.appBaseUrl) + "GetNoOfUnreadNotification") {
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
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
                        con = 0
                    }
                    self.leftBarButton?.badgeValue = "\(con)"
                    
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
    
    func loadCacheDtaContentList() {
        
        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.ContentList.value + self.contentCategoryUuid) && (self.contentCurrentPage == 1){
            if let contentListResponse = CacheController.shared.getContentListByCategoryCacheData(contentCategoryUuid: self.contentCategoryUuid) {
                self.viewAllModels.removeAll()
                self.reloadingContentList(contentListOutput: contentListResponse)
                self.shimmerView.isHidden = true
                self.shimmer.stopShimmeringEffect()
            }
        } else {
            self.shimmerView.isHidden = false
        }
        
    }
 
    /// ContentListFunc : list of Content
    ///
    /// - Parameters:
    ///   - gen: String
    ///   - order: String
    func ContentListFunc(gen: String, order: String)
    {
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.myCollectionView.finishInfiniteScroll()
                return
            }
        }
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        
        let filterValue = UserDefaults.standard.bool(forKey: "FilterCaching")
        
        if self.isInternetAvailable  && (filterValue == false) {
            //self.shimmer.startShimmeringEffect()
            //self.activityIndicator.startAnimating()
            print("Parameters value:\((contentType, self.appD.authToken, String(self.offsetNumber), String(limitNo), gen, order, self.contentCategoryUuid))")
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            
            var userId:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                userId = con
            }

          ApiGateway.shared.getContentListByCategory(contentCategoryUuid: self.contentCategoryUuid, order: order, page: self.contentCurrentPage, onlyParent: false) { (output, page, error) in

                self.activityIndicator.stopAnimating()
                
                if let output = output {
                    self.contentsTotalCount = output.contentList?.pageInfo?.totalCount ?? 0
                    if page == 1 {
                        self.viewAllModels.removeAll()
                    }
                    self.contentCurrentPage += 1
                    self.reloadingContentList(contentListOutput: output)
                    self.myCollectionView.finishInfiniteScroll()
                    
                } else {
                    self.myCollectionView.finishInfiniteScroll()
                    self.willStopLoading = true
                    print("not success")
                    var no_content = "No Content to display."
                    var alert = "Alert"
                    let error_data_fetching = "Error in data fetching. Please try again."
                    if let con = UserDefaults.standard.string(forKey: "no_content")
                    {
                        no_content = con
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
                    print("not success")
                    if (self.viewAllModels.count == 0)
                    {
                        self.noContentFound()
                    }
                }
            }
        }
        else{
            activityIndicator.stopAnimating()
            //self.shimmer.stopShimmeringEffect()
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
        }
        
    }
    func reloadingContentList(contentListOutput: ContentListOutputResponse){
        if (!self.codeExecuted)
        {
            self.setUpFollowButton()
            self.codeExecuted = true
        }
        if (contentListOutput.contentList?.contentList?.count == 0) && (self.viewAllModels.count == 0)
        {
            self.willStopLoading = true
            self.myCollectionView?.isHidden = true
            self.noContentFound()
        }
        else if contentListOutput.contentList?.contentList?.count == 0
        {
            self.willStopLoading = true
            return
        }
        else
        {
            self.navigationItem.title = self.titleName
//            self.viewAllModels.removeAll()
            let contentData = contentListOutput.contentList?.contentList?.map({ return
                ViewAllViewModel(context: $0)
            })
            self.viewAllModels.append(contentsOf: contentData ?? [ViewAllViewModel]())
            var cellSize = CGSize(width: 0.0, height: 0.0)
            if self.isInternetAvailable{
                cellSize = self.getCollectionViewCellSize(imageUrl: self.viewAllModels[0].poster_url!)
                let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
                UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.contentType ?? "")")
                UserDefaults.standard.synchronize()
            }
            else{
                cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.contentType ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
            }
            self.imageSizeWidth = cellSize.width
            self.imageSizeHeight = cellSize.height
            //self.itemCount = String(itemC)
            self.shimmerView.isHidden = true
            self.shimmer.stopShimmeringEffect()
            self.activityIndicator.stopAnimating()
            self.myCollectionView?.isHidden = false
            self.myCollectionView?.reloadData()
            self.myCollectionView?.layoutIfNeeded()
        }
    }
    
    func callForNestedContentChildList() {
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.myCollectionView.finishInfiniteScroll()
                return
            }
        }
        
        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + (self.permalink ?? "")) && (self.contentCurrentPage == 1) {
            if let chldListResponse = CacheController.shared.getAllChildContentListCacheData(parentUuid: self.permalink ?? "") {
                self.reloadingChildLists(allChildOutput: chldListResponse)
            }
        }
        
        //======
        ApiGateway.shared.getAllChildContentList(parentUuid: permalink ?? "", page: 1) { output, response, currentPage, error in
            if let output = output {
                self.contentsTotalCount = output.childList?.pageInfo?.totalCount ?? 0
                if currentPage == 1 {
                    self.viewAllModels.removeAll()
                }
                self.contentCurrentPage += 1
                self.reloadingChildLists(allChildOutput: output)
                self.myCollectionView.finishInfiniteScroll()
            } else {
                
            }
        }
    }
    
    func reloadingChildLists(allChildOutput: ChildListOutputResponse) {
        
        self.parentContentList = allChildOutput.childList?.childList
        self.muvi_uniq_id = self.parentContentList?.contentUuid ?? ""
        
        if (!self.codeExecuted)
        {
            self.setUpFollowButton()
            self.codeExecuted = true
        }
        if (self.parentContentList?.childContent?.count == 0) && (self.viewAllModels.count == 0)
        {
            self.willStopLoading = true
            self.myCollectionView?.isHidden = true
            self.noContentFound()
        }
        else if self.parentContentList?.childContent?.count == 0
        {
            self.willStopLoading = true
            return
        }
        else
        {
            self.navigationItem.title = self.titleName
//            self.viewAllModels.removeAll()
            let contentData = self.parentContentList?.childContent?.map({ return
                ViewAllViewModel(context: $0)
            })
            self.viewAllModels.append(contentsOf: contentData ?? [ViewAllViewModel]())
            var cellSize = CGSize(width: 0.0, height: 0.0)
            if self.isInternetAvailable{
                cellSize = self.getCollectionViewCellSize(imageUrl: self.viewAllModels[0].poster_url!)
                let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
                UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.contentType ?? "")")
                UserDefaults.standard.synchronize()
            }
            else{
                cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.contentType ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
            }
            self.imageSizeWidth = cellSize.width
            self.imageSizeHeight = cellSize.height
            //self.itemCount = String(itemC)
            self.shimmerView.isHidden = true
            self.shimmer.stopShimmeringEffect()
            self.activityIndicator.stopAnimating()
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
            self.myCollectionView?.isHidden = false
            self.myCollectionView?.reloadData()
            self.myCollectionView?.layoutIfNeeded()
        }
    }
    
    func loadingNestedContentList(contentList: ParentContentList){
        if (!self.codeExecuted)
        {
            self.setUpFollowButton()
            self.codeExecuted = true
        }
        if (contentList.childContent?.count == 0) && (self.viewAllModels.count == 0)
        {
            self.willStopLoading = true
            self.myCollectionView?.isHidden = true
            self.noContentFound()
        }
        else if contentList.childContent?.count == 0
        {
            self.willStopLoading = true
            return
        }
        else
        {
            self.navigationItem.title = self.titleName
            self.viewAllModels.removeAll()
            let contentData = contentList.childContent?.map({ return
                ViewAllViewModel(context: $0)
            })
            self.viewAllModels.append(contentsOf: contentData ?? [ViewAllViewModel]())
            var cellSize = CGSize(width: 0.0, height: 0.0)
            if self.isInternetAvailable{
                cellSize = self.getCollectionViewCellSize(imageUrl: self.viewAllModels[0].poster_url!)
                let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
                UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.contentType ?? "")")
                UserDefaults.standard.synchronize()
            }
            else{
                cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.contentType ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
            }
            self.imageSizeWidth = cellSize.width
            self.imageSizeHeight = cellSize.height
            //self.itemCount = String(itemC)
            self.shimmerView.isHidden = true
            self.shimmer.stopShimmeringEffect()
            self.activityIndicator.stopAnimating()
            self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
            self.myCollectionView?.isHidden = false
            self.myCollectionView?.reloadData()
            self.myCollectionView?.layoutIfNeeded()
        }
    }
    
    func callForRelatedContent() {
        
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/Double(Utility.shared.perPageContent))))) {
                self.myCollectionView.finishInfiniteScroll()
                self.shimmerView.isHidden = true
                self.shimmer.stopShimmeringEffect()
                return
            }
        }
        
        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.relatedContent.value + (self.permalink ?? "")) && (self.contentCurrentPage == 1) {
            if let relatedContentResponse = CacheController.shared.getRelatedContentListCacheData(self.permalink ?? "") {
                self.reloadingrelatedContentData(relatedContentDataOutput: relatedContentResponse)
            }
        }
        
        ApiGateway.shared.getRelatedContentList(self.permalink, page: contentCurrentPage, perPage: 10) { (output, page, error) in
            if let output = output {
                self.contentsTotalCount = output.relatedContentList?.pageInfo?.totalCount ?? 0
                if page == 1 {
                    self.viewAllModels.removeAll()
                }
                self.contentCurrentPage += 1
                self.reloadingrelatedContentData(relatedContentDataOutput: output)
                self.myCollectionView.finishInfiniteScroll()
            } else {
                self.shimmerView.isHidden = true
                self.shimmer.stopShimmeringEffect()
                
                if error?.errorDescription == "Invalid Content" {
                    let alert = UIAlertController(title: "Alert", message:  "This content is not available to stream in your country", preferredStyle: UIAlertController.Style.alert)
                    
                    alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{ (action: UIAlertAction!) in
                        self.dismiss(animated: false, completion:nil)
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
            }
        }
    }
    
    func reloadingrelatedContentData(relatedContentDataOutput: RelatedContentOutputResponse){
        print("self.relatedContentDataOutput", relatedContentDataOutput.relatedContentList?.relatedContentList?.count)
        
        self.shimmerView.isHidden = true
        self.shimmer.stopShimmeringEffect()
        
        //self.relatedcontent_array_Vod = relatedContentDataOutput.data?.relatedContent ?? [RelatedContentList]()
        self.relatedContentList = relatedContentDataOutput.relatedContentList?.relatedContentList ?? [RelatedContentList]()
        
        if (!self.codeExecuted)
        {
            self.setUpFollowButton()
            self.codeExecuted = true
        }
        print("loadingRelatedContentList ")
        self.willStopLoading = true
        
        self.navigationItem.title = self.titleName
//        self.viewAllModels.removeAll()
        
        let contentData = self.relatedContentList.map {
            return ViewAllViewModel(context: $0.contentList[0])
        }
        self.viewAllModels.append(contentsOf: contentData )
        var cellSize = CGSize(width: 0.0, height: 0.0)
        if self.isInternetAvailable{
            cellSize = self.getCollectionViewCellSize(imageUrl: self.viewAllModels[0].poster_url!)
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
            UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.contentType ?? "")")
            UserDefaults.standard.synchronize()
        }
        else{
            cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.contentType ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
        }
        self.imageSizeWidth = cellSize.width
        self.imageSizeHeight = cellSize.height
        //self.itemCount = String(itemC)
        self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
        self.myCollectionView?.isHidden = false
        self.myCollectionView?.reloadData()
        self.myCollectionView?.layoutIfNeeded()

    }
    
    func loadingRelatedContentList(){
        if (!self.codeExecuted)
        {
            self.setUpFollowButton()
            self.codeExecuted = true
        }
        print("loadingRelatedContentList ")
        self.willStopLoading = true
        
        self.navigationItem.title = self.titleName
        self.viewAllModels.removeAll()
        
        let contentData = self.relatedContentList.map {
            return ViewAllViewModel(context: $0.contentList[0])
        }
        self.viewAllModels.append(contentsOf: contentData )
        var cellSize = CGSize(width: 0.0, height: 0.0)
        if self.isInternetAvailable{
            cellSize = self.getCollectionViewCellSize(imageUrl: self.viewAllModels[0].poster_url!)
            let encodedData = NSKeyedArchiver.archivedData(withRootObject: cellSize)
            UserDefaults.standard.set(encodedData, forKey: "CellSize \(self.contentType ?? "")")
            UserDefaults.standard.synchronize()
        }
        else{
            cellSize = NSKeyedUnarchiver.unarchiveObject(with: UserDefaults.standard.object(forKey: "CellSize \(self.contentType ?? "")") as! Data) as? CGSize ?? CGSize(width: 0.0, height: 0.0)
        }
        self.imageSizeWidth = cellSize.width
        self.imageSizeHeight = cellSize.height
        //self.itemCount = String(itemC)
        self.topConstraintsToSafeAreaFromAdminTitleView.constant = -8
        self.myCollectionView?.isHidden = false
        self.myCollectionView?.reloadData()
        self.myCollectionView?.layoutIfNeeded()

        
    }
    
    func playEndLevelChild(childContent: ViewAllViewModel) {
        //--Anu
        if childContent.rootParentUuid != childContent.permalink {
            if childContent.contentLevel == 1 {
                self.structureUuid = childContent.structureuuid ?? ""
                self.Isparent = "1"
                self.appD.multipartUUIDDict[0] = childContent.rootParentUuid
                self.appD.multipartUUIDDict[1] = childContent.permalink
            }
            else if childContent.contentLevel == 2 {
                self.structureUuid = childContent.structureuuid ?? ""
                self.Isparent = "1"
                self.appD.multipartUUIDDict[0] = childContent.rootParentUuid
                self.appD.multipartUUIDDict[1] = childContent.contentParentUuid
                self.appD.multipartUUIDDict[2] = childContent.permalink
            }
        }
        
        self.content_types_id = String(describing: childContent.contentAssetType)
        
        //  _ = stories[section].contentList?[index].contentEpisode
        
        // let is_converted = stories[section].contentList?[index].videoDetails?.encodingStatus
        // let childMediaPublish = stories[section].contentList?[index].is_media_published
        // self.muvi_uniq_id = stories[section].contentList?[index].muvi_uniq_id
        
        self.muvi_uniq_id  = childContent.contentParentUuid
        self.contentUuid = childContent.permalink
        self.name = childContent.name ?? ""
        self.posterUrl = childContent.poster_url ?? ""
        self.bannerUrl = childContent.bannerUrl ?? ""
        self.appD.audioBannerUrl = childContent.bannerUrl ?? ""
        // self.season_id = stories[section].contentList?[index].contentSeason ?? ""
        
        //        if  childMediaPublish == 0{
        //            self.showAlertForLaterPublish()
        //            return
        //        }
        
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            self.getVideoDetails(muvi_uniq_id ?? "", self.contentUuid ?? "")
            return
        }
            ///This will be implement later
            /*
             else if isFreeContent == "1" && UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "0"
             {
             self.objectOfHome.getVideoDetails(muvi_uniq_id ?? "", contentUuid ?? "" )
             return
             }
             */
        else{
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
            {
                DispatchQueue.main.async {
                    
                    self.activityIndicator.startAnimating()
                    self.checkPPVSubscription()
                    
                    return
                }
            }
            else
            {
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                
                destination.destination = "FromHomePage"
                let navigationController = ActionBarNavController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                self.present(navigationController, animated: false)
            }
        }
    }
    
    /// This function is used to check for PPV Subscription.
    func checkPPVSubscription() {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            var user_id = ""
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            }
            else{
                if let c = UserDefaults.standard.object(forKey: "id"){
                    user_id = c as! String
                }
                else{
                    return
                }
            }
            
            var purchaseType = "show"
            
            if self.content_types_id == "3"{
                purchaseType = "episode"
            }
            self.activityIndicator.startAnimating()
            
            if self.contentUuid == nil {
                return
            }
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                    //isAuthorized = true
                    if isAuthorized == 1{
                        self.getVideoDetails("", "")
                    }
                    else if isAuthorized == 0 || isAuthorized == 2{
                        let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                        print(monetizationMethods)
                        
                        if monetizationMethods?.count ?? 0 > 0 {
                            let monetizationCode:[String] = monetizationMethods?.map({ return $0.monetizationCode
                            }) as! [String]
                            
                            for code in monetizationCode {
                                if code == "subscription" {
                                    self.isUserSubscribed = false
                                    UserDefaults.standard.set("false", forKey: "subscribed")
                                    self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.", code: 0)
                                    
                                    return
                                }
                                
                                else if code == "ppv" {
                                    self.isUserSubscribed = true
                                    UserDefaults.standard.set("true", forKey: "subscribed")
                                    self.callppvListApi()
                                    
                                    return
                                }
                            }
                        }
                        
                        //self.isSubscriptionEnable(monetizationMethods: monetizationMethods)
                    }
                } else {
                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                    {
                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        
                    } else {
                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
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
    // for getting purchase details
    func getPurchaseDetails(title:String, desc:String,code:Int){
        
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
       
    }
    // checking monetization details
    func GetMonetizationDetails(title:String, desc:String,code:Int){
        self.activityIndicator.startAnimating()
        
        _ = UserDefaults.standard
        
        var is_a_guestuser = ""
        var user_id = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
            is_a_guestuser = "1"
        }
        else{
            if let c = UserDefaults.standard.object(forKey: "id"){
                user_id = c as! String
                is_a_guestuser = "0"
            }
            else{
                return
            }
        }
        //====

        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
            } else {
                self.showPurchaseAlert(code: code)
            }
        }
         
    }
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription(title:String, desc:String,code:Int){
        self.activityIndicator.startAnimating()
        
        //========
        ApiGateway.shared.getSubScriptionPlans() { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.appD.subscriptionPlans.removeAll()
                
                let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                    PlanListModel(planList: $0)
                })
                self.appD.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                
                // Get all subscription plans external ids
                let externalIds = output.subscriptionPlans?.subscriptionPlansList?.flatMap({ return
                    $0.externalPlanId
                })

                if externalIds != nil {
                    SubscriptionService.shared.externalIds = externalIds ?? []
                }
                else {
                    SubscriptionService.shared.externalIds = []
                }
                
                self.callppvListApi()
                self.sendTopaymentPage(title: title, desc: desc)
            } else {
                self.showPurchaseAlert(code: error?.errorCode ?? 0)
            }
        }
    }
    
    
    func callppvListApi(){

        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
        
        let ppvPlanListInput : PpvPlanListInput!
        if self.Isparent == "0"{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id,contentType: 1, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)

        }else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.appD.multipartUUIDDict[0] ?? "",contentType: 2, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {

                    self.activityIndicator.stopAnimating()
                    self.appD.unsubscribedPPVPlans.removeAll()
                    self.appD.subscribedPPVPlans.removeAll()
                    let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                    
                    if self.Isparent == "0" {
                        for ppvPlan in ppvPlanList{
                            let unsubscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 0}
                            let subscribePpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 0 && $0.userType == 1}
                            var subscribedPlanArr = [PPVPlanListModel]()
                            var unSubscribedPlanArr = [PPVPlanListModel]()
                            
                            if unsubscribePpvPlans!.count > 0{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: unsubscribePpvPlans![0].pricingUuid!, price_for_content: unsubscribePpvPlans![0].price!, is_show: 0, currency_id: "", country_code: unsubscribePpvPlans![0].countryCode!, currency_code: unsubscribePpvPlans![0].currencyCode!, currency_symbol: unsubscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: unsubscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                                self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if subscribePpvPlans!.count > 0{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                        }
                    }
                    
                    if self.Isparent == "1"{
                        let levelDict = self.getLevelStructure(structureUuid: self.structureUuid)
                        
                        //--Anu
                        var levelType = [Int:String]()
                        if levelDict.count == 2 {
                            levelType[0] = "_show"
                            levelType[1] = "_episode"
                        }
                        else if levelDict.count == 3 {
                            levelType[0] = "_show"
                            levelType[1] = "_season"
                            levelType[2] = "_episode"
                        }
                        for ppvPlan in ppvPlanList{
                            let parentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 0}
                            let parentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 1 && $0.userType == 1}
                            let subParentUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 0}
                            let subParentSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 2 && $0.userType == 1}
                            let childUnsubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 0}
                            let childSubPpvPlans = ppvPlan.pricing?.filter{$0.planLevel == 3 && $0.userType == 1}
                            var subscribedPlanArr = [PPVPlanListModel]()
                            var unSubscribedPlanArr = [PPVPlanListModel]()
                            
                            if parentUnsubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[0] ?? "_show") + "_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentUnsubPpvPlans![0].pricingUuid!, price_for_content: parentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: parentUnsubPpvPlans![0].countryCode!, currency_code: parentUnsubPpvPlans![0].currencyCode!, currency_symbol: parentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[0] ?? "_show") + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                                self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[0] ?? "_show") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[0] ?? "_show") + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                                self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                                self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                        }
                    }
                   
                    self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                } else if let error = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    // For sending to payment page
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
                                                preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: purchaseButtonTitle ,
                                                style: .default,
                                                handler: {(alert: UIAlertAction!) in
                                                    NSLog("OK Pressed")
                                                    
                                                    
            let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
            if self.isDownloadClicked &&  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                destination.page = "afterClickDownload"
            }
            else if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                destination.page = "guestUser"
            }
            self.appD.muvi_id = self.muvi_uniq_id
            // self.appD.season_id = self.season_id
            self.appD.stream_unique_id = ""//self.movie_stream_uniq_id
            
            destination.isMultipartContent = (self.Isparent == "0") ? false : true
            destination.contentName = self.name
            destination.singlePartUUID = self.muvi_uniq_id
            
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false)
                                                                                                    
                                                    
                                                }))
        let cancelAction = UIAlertAction(title: btnok, style:.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    func showPurchaseAlert(code: Int){
            
            
            if(code == 425){
                
                if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
                {
                 self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                }
                
                
            }
            if(self.PPVData?.code == 426){
                
                if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video")
                {
                    
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                }
            }
            if(self.PPVData?.code == 427){
                
                if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "This video is not allowed to play in your country.")
                }
                
            }
            
            if(self.PPVData?.code == 428){
                if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching"){
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.")
                    
                }
            }
            if(self.PPVData?.code == 431){
                
    //            let av = self.dataAarray[0].isADV
    //            if av == true{
    //
    //                self.view.makeToast(message: UserDefaults.standard.string(forKey: "no_content")!,backgroundColor: nil,messageColor: UIColor.toast_message_Color())
    //
    //            }
                
            }
            
            if self.PPVData?.code! == 430 || self.PPVData?.code! == 811
            {
                
                // self.dismiss(animated: false, completion: {
                if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video"){
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: con)
                    
                }
                else
                {
                    
                    
                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.")
                    
                }
                
                
            }
        }
    func playChildAudio(audioData: AudioPlayerModel) {
        
        self.appD.currentQueue.removeAll()
        
        let currentSong = QueueModel(name: self.name, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "", posterUrl: self.posterUrl, bannerUrl: self.bannerUrl, content_types_id: "2", cast: "",0, isLive: 0)

        self.appD.currentQueue.append(currentSong)
        
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        
        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")

        self.subView.isHidden = false
        self.audioMiniheight.constant = 60
        self.heightconst.constant = 62
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        initialViewcontroller.posterUrl = self.posterUrl
        initialViewcontroller.name = self.name
        initialViewcontroller.genre = self.appD.genre
        
        self.appD.nameAudioPlaerPage = self.name
        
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
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
    }
    
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - contentUuid: It identifies the stream uniq id for the video.
    /*open func getVideoDetails(_ muvi_uniq_id:String, _ contentUuid: String) {
        
    }
    */
    open func getVideoDetails(_ muvi_uniq_id:String, _ contentUuid: String)
    {
        if self.isInternetAvailable {
            
            ApiGateway.shared.getVideoMediaDetails(self.contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    //Close video player before audio player plays
                    if self.appD.pictureInPictureController != nil {
                        if self.appD.pictureInPictureController.isPictureInPictureActive {
                            self.appD.stopPIP = true
                            self.appD.pictureInPictureController.stopPictureInPicture()
                        }
                    }
                    if output.data?.mediaDetails?.contentAssetType == 2{
                        
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        audioModel?.contentUniqID = self.contentUuid
                        self.playChildAudio(audioData: audioModel ?? AudioPlayerModel())
                    } else {
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = self.contentUuid
                        
                        self.videoData = contentData
                        //                        self.videoData?.duration = self.videoDurations ?? "00:00"
                        self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? "00:00"
                        //self.videoData = contentData
                        self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.name ?? ""
                        //                        self.licenseUrl = self.videoData?.licenseUrl!
                        if UserDefaults.standard.string(forKey: "resume_watch_status") == "1"{
                            
                            self.played_length = (self.videoData?.played_length) ?? ""
                            self.isResume = true
                        }else{
                            self.played_length = "0"
                            self.isResume = false
                        }
                        
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                        
                        self.played_length = (self.videoData?.played_length)!
                        
                        if self.videoData?.thirdparty_url != "" {
                            
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))!{
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                                destination.thirdparty_url = self.videoData?.thirdparty_url
                                navCon.modalPresentationStyle = .fullScreen
                                self.present(navCon, animated: true, completion: nil)
                                
                            }
                            else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))!{
                                
                                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                                
                                vc.titleNav = "HTML Player"
                                vc.movieUrl = self.videoData?.thirdparty_url
                                
                                let navigationController = UINavigationController(rootViewController: vc)
                                navigationController.modalPresentationStyle = .fullScreen
                                self.present(navigationController, animated: true, completion: nil)
                                
                            }else{
                                if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg")
                                {
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                }else{
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                                }
                            }
                        }
                        else {
                            
                            let playerData = self.videoData
                            playerData?.parentContentName = self.name
                            playerData?.childContentName = self.name
                            //                            playerData?.duration = self.videoData?.duration ?? ""
                            playerData?.contentStory = self.story ?? ""
                            self.playVideo(with: self.videoData ?? MuviPlayerModel())
                        }
                    }
                } else {
                    
                }
            }
        }
    }
    
    /// This method is used to play the video
    /// - Parameters:
    ///   - data: Player Details Data
    ///   - isTrailer: Indicate that the video is trailer or not
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        
        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            let playerViewController = MuviPlayerViewController.shared
            playerViewController.muviPlayerData = data
            playerViewController.isComingFromOffline = false
            //           playerViewController.code = self.PPVData?.code ?? 0
            playerViewController.modalPresentationStyle = .fullScreen
            
            DispatchQueue.main.async {
                self.present(playerViewController, animated: true) {
                    playerViewController.initializePlayer()
                }
            }
            
        }
        else{
            //            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
        }
    }
        override func canAutoRotate() -> Bool {
            return false
        }
        //    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        //
        //        return self.viewAllModels.count
        //    }
        func numberOfSections(in collectionView: UICollectionView) -> Int {
            
            return 1
        }
        
        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return (collectionView == self.adminPlaylistCollectionView) ? self.adminPlayListArray.count : self.viewAllModels.count
        }
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            
            if collectionView == self.adminPlaylistCollectionView {
                let cellA = collectionView.dequeueReusableCell(withReuseIdentifier: "AdminPlayListCell", for: indexPath) as! AdminPlayListCell
                self.titleLabel.text = UserDefaults.standard.string(forKey: "playlist") ?? "Playlists"
                self.titleLabel.textColor = UIColor.textColor()
                cellA.adminPlayListimage.layer.cornerRadius = self.appD.cornerRadius
                
                cellA.adminPlayListlabel.text = self.adminPlayListArray[indexPath.row].list_name
                cellA.adminPlayListlabel.textColor = UIColor.whiteTitleColor()
                cellA.adminPlayListlabel.isHidden = true
                //=======
                
                if self.adminPlayListArray[indexPath.item].poster_playlist.contains("/no-image.") {
                    
                    cellA.adminPlayListimage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        cellA.adminPlayListimage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        cellA.adminPlayListimage.contentMode = .scaleAspectFill
                        cellA.adminPlayListimage.backgroundColor = UIColor.gray
                        cellA.adminPlayListlabel.isHidden = false
                    })
                    
                }
                else{
                    
                    cellA.adminPlayListimage.kf.setImage(with: URL(string: self.adminPlayListArray[indexPath.item].poster_playlist), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        if let error = error {
                            
                            print("Error: \(error)")
                            cellA.adminPlayListimage.backgroundColor = UIColor.gray
                            cellA.adminPlayListlabel.isHidden = false
                            cellA.adminPlayListimage.layer.cornerRadius = self.appD.cornerRadius
                        }
                        else  if image == nil {
                            
                            cellA.adminPlayListimage.backgroundColor = UIColor.gray
                            cellA.adminPlayListlabel.isHidden = false
                            
                        }
                        else if image != nil {
                            
                            
                            cellA.adminPlayListimage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cellA.adminPlayListimage.contentMode = .scaleAspectFit
                            cellA.adminPlayListimage.backgroundColor = UIColor.clear
                            
                        }
                    })
                }
                
                return cellA
            } else {
                
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ViewAllControllerCell", for: indexPath) as! ViewAllControllerCell
                
//                if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.ContentList.value) && self.viewAllModels.count == 1{
//                     self.viewAllModels.removeAll()
//                }
                if self.viewAllModels.count == 0 {
                    return cell
                }
                
                let allowedLabel = getContentLevel(structureUuid: self.viewAllModels[indexPath.item].structureuuid ?? "")
                
                if allowedLabel == 3 && self.viewAllModels[indexPath.item].contentAssetType == 2 {
                    if (self.viewAllModels[indexPath.item].isParent == 0 && self.viewAllModels[indexPath.item].contentLevel == 2) && self.viewAllModels[indexPath.item].contentParentUuid != nil {
                        cell.playIconOnCell.isHidden = false
                    } else {
                        cell.playIconOnCell.isHidden = true
                    }
                }
                else if allowedLabel == 2 && self.viewAllModels[indexPath.item].contentAssetType == 2 {
                    if self.viewAllModels[indexPath.item].isParent == 0 && self.viewAllModels[indexPath.item].contentParentUuid != nil{
                        cell.playIconOnCell.isHidden = false
                    } else {
                        cell.playIconOnCell.isHidden = true
                    }
                }
                else{
                    cell.playIconOnCell.isHidden = true
                }
                
                /*
                if self.viewAllModels[indexPath.item].isParent == 0 && self.viewAllModels[indexPath.item].contentParentUuid != nil && self.viewAllModels[indexPath.item].contentAssetType == 2{
                    cell.playIconOnCell.isHidden = false
                } else {
                    cell.playIconOnCell.isHidden = true
                }
                */
                
                cell.accessibilityIdentifier = "content" + String(indexPath.item + 1)
                cell.viewAllModel = viewAllModels[indexPath.row]
                cell.contentView.layer.cornerRadius = self.appD.cornerRadius
                cell.contentView.clipsToBounds = true
                return cell
            }
        }
        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
            
            return UIEdgeInsets(top: 3, left: 0, bottom: 3, right: 0)
        }
        
        func collectionView(_ collectionView: UICollectionView,
                            layout collectionViewLayout: UICollectionViewLayout,
                            minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
            if collectionView == self.adminPlaylistCollectionView{
                return 5
            }
            return 3
        }
        //
        func collectionView(_ collectionView: UICollectionView, layout
            collectionViewLayout: UICollectionViewLayout,
                            minimumLineSpacingForSectionAt section: Int) -> CGFloat {
            if collectionView == self.adminPlaylistCollectionView{
                return 8
            }
            return 6
        }
        
        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            if collectionView == self.adminPlaylistCollectionView{
                if self.adminPlayListArray.count > 0 {
                    return self.adminPlaylistCellSize
                }
                else{
                    return .zero
                }
                //            return CGSize(width: self.imageSizeWidth, height: self.imageSizeHeight);
            }
            if collectionView == self.myCollectionView{
                if self.viewAllModels.count > 0{
                    if self.viewAllModels[0].poster_url!.contains("/no-image."){
                        let cellSize = self.getCollectionViewCellSize(imageUrl: "https://api.muvi.com/themes/mobplay/images/No-Image-Vertical.png")
                        let width = cellSize.width
                        let height = cellSize.height
                        return CGSize(width: width, height: height);
                    }
                    else{
                        return CGSize(width: self.imageSizeWidth, height: self.imageSizeHeight)
                        //return CGSize(width: self.imageSizeWidth, height: self.imageSizeHeight);
                    }
                }
            }
            
            return CGSize(width: self.imageSizeWidth, height: self.imageSizeHeight)
            //        return CGSize(width: 100, height: 80);
        }
        
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            
            if collectionView == self.adminPlaylistCollectionView {
                if self.adminPlayListArray[indexPath.row].type == "1"{
                    let destination = PlaylistController(nibName: "PlaylistController", bundle: nil)
                    
                    destination.myPlayListvalueChecked = "true"
                    destination.list_id = self.adminPlayListArray[indexPath.row].list_id
                    destination.is_play_list = "1"
                    destination.posterurl = self.posterUrl
                    
                    destination.episodePosterUrl = adminPlayListArray[indexPath.row].poster_playlist
                    destination.list_name = self.adminPlayListArray[indexPath.row].list_name
                    destination.name = self.name
                    destination.genre = self.genre
                    
                    
                    let navBar = ActionBarNavController(rootViewController: destination)
                    navBar.modalPresentationStyle = .fullScreen
                    self.present(navBar, animated: false, completion: nil)
                }else if self.adminPlayListArray[indexPath.row].type == "2"{
                    print("Admin videoplaylist")
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "AdminVideoPlayList") as! AdminVideoPlayList
                    destination.list_id = adminPlayListArray[indexPath.row].list_id
                    destination.posterurl =  adminPlayListArray[indexPath.row].poster_playlist
                    destination.list_name =  adminPlayListArray[indexPath.row].list_name
                    let navigationController = ActionBarNavController(rootViewController: destination)
                    navigationController.modalPresentationStyle = .fullScreen
                    self.present(navigationController, animated: false, completion: nil)
                }
                
            }else{
                if self.viewAllModels.count <= 0 {
                    return
                }
                
                if self.viewAllModels[indexPath.row].isParent == 0 && self.viewAllModels[indexPath.row].contentParentUuid != nil{
                    if self.viewAllModels[indexPath.row].contentAssetType == 2{
                        
                        let allowedLabel = getContentLevel(structureUuid: self.viewAllModels[indexPath.row].structureuuid ?? "")
                        
                        //Parent content do not have child content
                        if self.viewAllModels[indexPath.row].isParent == 0 && allowedLabel == 3 && self.viewAllModels[indexPath.row].contentLevel != 2 {
                            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                            destination.Isparent = self.viewAllModels[indexPath.row].isParent
                            destination.permalink = self.viewAllModels[indexPath.row].movie_id ?? ""
                            //destination.ParentContentListForDownload = self.ParentContentList
                            destination.posterurl = self.viewAllModels[indexPath.row].bannerUrl ?? ""
                            destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                            destination.name = self.viewAllModels[indexPath.row].name ?? ""
                            // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                            self.appD.multipartUUIDDict[1] = self.viewAllModels[indexPath.row].movie_id ?? ""
                            self.navigationController?.pushViewController(destination, animated: false)
                            return
                        }
                        
                        self.playEndLevelChild(childContent: self.viewAllModels[indexPath.row])
                    }
                    else{
                        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                        let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
                        
                        let navigationController = ActionBarNavController(rootViewController: destination)
                        destination.Isparent = (self.parentContentList?.isParent)?.stringValue ?? ""
                        destination.parentPosterUrls = self.parentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                        destination.parentName = self.parentContentList?.contentName ?? ""
                        destination.parentUniqueId = self.parentContentList?.contentUuid ?? ""
                        destination.seasonName = self.parentContentList?.contentName ?? ""
                        destination.seasonPoster = self.parentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                        destination.seasonNumber = self.parentContentList?.contentUuid ?? ""
                        let permalink = self.viewAllModels[indexPath.row].permalink
                        let name = self.viewAllModels[indexPath.row].name ?? ""
                        let story = self.viewAllModels[indexPath.row].story ?? ""
                        destination.name = name
                        destination.story = story
                        destination.permalink = permalink ?? ""
                        destination.poster = self.viewAllModels[indexPath.row].poster_url
                        destination.selectedContentModels = self.viewAllModels[indexPath.row]
                    
                        //--Anu
                        if self.viewAllModels[indexPath.row].contentLevel == 2 {
                            self.appD.multipartUUIDDict[0] = self.viewAllModels[indexPath.row].rootParentUuid
                            self.appD.multipartUUIDDict[1] = self.viewAllModels[indexPath.row].contentParentUuid
                            self.appD.multipartUUIDDict[2] = self.viewAllModels[indexPath.row].permalink
                            destination.structureUuid = self.viewAllModels[indexPath.row].structureuuid ?? ""
                            destination.Isparent = "1"
                        }
                        else if self.viewAllModels[indexPath.row].contentLevel == 1 {
                            if self.viewAllModels[indexPath.row].isParent == 0 {
                                self.appD.multipartUUIDDict[0] = self.viewAllModels[indexPath.row].contentParentUuid
                                self.appD.multipartUUIDDict[1] = self.viewAllModels[indexPath.row].permalink
                            }
                            else if self.viewAllModels[indexPath.row].isParent == 1 {
                                self.appD.multipartUUIDDict[0] = self.viewAllModels[indexPath.row].rootParentUuid
                                self.appD.multipartUUIDDict[1] = self.viewAllModels[indexPath.row].contentParentUuid
                                self.appD.multipartUUIDDict[2] = self.viewAllModels[indexPath.row].permalink
                            }
                            
                            destination.structureUuid = self.viewAllModels[indexPath.row].structureuuid ?? ""
                            destination.Isparent = "1"
                        }
                        
                        destination.content_types_id = self.viewAllModels[indexPath.row].content_types_id ?? ""
                        self.navigationController?.pushViewController(destination, animated: true)
                    }
                }
                else if (self.viewAllModels[indexPath.row].contentAssetType) == 1 && (self.viewAllModels[indexPath.row].isParent) == 1{
                    DispatchQueue.main.async(execute: { () -> Void in
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
                        
//                        let navigationController = ActionBarNavController(rootViewController: destination)
                        let permalink = self.viewAllModels[indexPath.row].permalink
                        destination.permalinkForFollow = permalink ?? ""
                        let name = self.viewAllModels[indexPath.row].name ?? ""
                        
                        //  let story = self.mainContentEpisode[indexPath.row].story!
                        destination.name = name
                        destination.permalink = permalink
                        
                        self.navigationController?.pushViewController(destination, animated: true)
                    })
                }
                
                else if ((self.viewAllModels[indexPath.row].isParent == 0) && (self.viewAllModels[indexPath.row].contentLevel == 0) && (self.viewAllModels[indexPath.row].contentAssetType != 2))
                {
                    DispatchQueue.main.async(execute: { () -> Void in
                        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                        let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
                        
                        let navigationController = ActionBarNavController(rootViewController: destination)
                        destination.Isparent = (self.parentContentList?.isParent)?.stringValue ?? ""
                        destination.parentPosterUrls = self.parentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                        destination.parentName = self.parentContentList?.contentName ?? ""
                        destination.parentUniqueId = self.parentContentList?.contentUuid ?? ""
                        destination.seasonName = self.parentContentList?.contentName ?? ""
                        destination.seasonPoster = self.parentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                        destination.seasonNumber = self.parentContentList?.contentUuid ?? ""
                        let permalink = self.viewAllModels[indexPath.row].permalink
                        let name = self.viewAllModels[indexPath.row].name ?? ""
                        let story = self.viewAllModels[indexPath.row].story ?? ""
                        destination.name = name
                        destination.story = story
                        destination.permalink = permalink ?? ""
                        destination.poster = self.viewAllModels[indexPath.row].poster_url
                        destination.selectedContentModels = self.viewAllModels[indexPath.row]
                        print(self.viewAllModels[indexPath.row].contentParentUuid)
                        destination.content_types_id = self.viewAllModels[indexPath.row].content_types_id ?? ""
//                        navigationController.modalPresentationStyle = .fullScreen
//                        self.present(navigationController, animated: false, completion: nil)
                        self.navigationController?.pushViewController(destination, animated: true)
                        let backItem = UIBarButtonItem()
                        backItem.title = "Back"
                        self.navigationItem.backBarButtonItem = backItem
                    })
                }else if (self.viewAllModels[indexPath.row].contentAssetType) == 2
                {
                    let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                    
                    destination.permalink = self.viewAllModels[indexPath.row].permalink ?? ""
                    destination.content_types_id = self.viewAllModels[indexPath.row].content_types_id ?? ""
                    destination.Isparent = self.viewAllModels[indexPath.row].isParent
                    destination.posterurl = self.viewAllModels[indexPath.row].poster_url ?? ""
                    destination.endLevelChildbanner = self.viewAllModels[indexPath.row].bannerUrl ?? ""
                    destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                    //-- destination.structureUuid = self.viewAllModels[indexPath.row].structureuuid ?? ""
                    destination.name = self.viewAllModels[indexPath.row].name ?? ""
                    // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                    
                    self.navigationController?.pushViewController(destination, animated: false)
                }
                else if (self.viewAllModels[indexPath.row].is_play_list) == "1" && self.viewAllModels[indexPath.row].play_list_type == "1"{
                    let destination = PlaylistController(nibName: "PlaylistController", bundle: nil)
                    
                    destination.myPlayListvalueChecked = "true"
                    destination.list_id = self.viewAllModels[indexPath.row].list_id ?? ""
                    
                    destination.posterurl = self.viewAllModels[indexPath.row].poster_url ?? ""
                    destination.is_play_list = self.viewAllModels[indexPath.row].is_play_list ?? ""
                    // destination.episodePosterUrl = self.self.viewAllModels[indexPath.row].playlist_poster
                    destination.list_name = ""//self.viewAllModels[indexPath.row].name
                    destination.name = self.viewAllModels[indexPath.row].name ?? ""
                    destination.genre = ""//self.genre
                    // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                    
                    let navBar = ActionBarNavController(rootViewController: destination)
                    navBar.modalPresentationStyle = .fullScreen
                    self.present(navBar, animated: true, completion: nil)
                }else if (self.viewAllModels[indexPath.row].is_play_list) == "1" && self.viewAllModels[indexPath.row].play_list_type == "2"{
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "AdminVideoPlayList") as! AdminVideoPlayList
                    destination.list_id = self.viewAllModels[indexPath.row].list_id ?? ""
                    destination.posterurl = self.viewAllModels[indexPath.row].poster_url ?? ""
                    destination.list_name = self.viewAllModels[indexPath.row].name ?? ""
                    let navigationController = ActionBarNavController(rootViewController: destination)
                    navigationController.modalPresentationStyle = .fullScreen
                    self.present(navigationController, animated: false, completion: nil)
                }
                else if (self.viewAllModels[indexPath.row].content_types_id) == "3" {
                    print("Episodes multipart coming here!!!!")
                    DispatchQueue.main.async(execute: { () -> Void in
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
                        
//                        let navigationController = ActionBarNavController(rootViewController: destination)
                        let permalink = self.viewAllModels[indexPath.row].permalink
                        destination.permalinkForFollow = permalink ?? ""
                        let name = self.viewAllModels[indexPath.row].name ?? ""
                        
                        //  let story = self.mainContentEpisode[indexPath.row].story!
                        destination.name = name
                        destination.permalink = permalink
                        
                        self.navigationController?.pushViewController(destination, animated: true)
                    })
                }
            }
        }
        
        override func viewWillAppear(_ animated: Bool) {
//            self.loadCacheDataFeatureContent()
//            self.loadCacheDtaContentList()

           
            GCKCastContext.sharedInstance().sessionManager.add(self)
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
            GCKCastContext.sharedInstance().sessionManager.add(self)
            
            
            self.checkLoginFollowButton = (self.followButton)!
            //        if self.call == "2"{
            //            self.setUpFollowButton()
            //        }
            
            
            if UIDevice.current.userInterfaceIdiom == .pad{
                UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation") // editated by suraj
            }
            else{
                UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
                UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
            }
            //changed by sujit
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ViewAllController.update), userInfo: nil, repeats: true);
            if self.appD.isReadyToCast == true  &&  self.appD.playedInChromecast
            {
                
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                miniMediaViewController = context.createMiniMediaControlsViewController()
                self.subView.isHidden = true
                self.Castview.isHidden = false
                self.heightconst.constant = 130
                self.appD.activeCasting ? self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal) : self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
                
                //            self.Castview.castPlaybtn.setFATitleColor(color: UIColor.buttonColor())
                //            self.Castview.castPlaybtn.setFAIcon(icon: .FAPause, iconSize: 30, forState: .normal)
                if chromecastTimer != nil{
                    chromecastTimer.invalidate()
                }
                chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(WatchHistoryViewController.update), userInfo: nil, repeats: true);
                
            }
                
            else {
                self.Castview.isHidden = true
                if AudioPlayerManager.shared.isPlaying() {
                    self.subView.isHidden = false
                    self.audioMiniheight.constant = 60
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
                    self.audioMiniheight.constant = 0
                    self.heightconst.constant = 0
                }
            }
            if (self.appD.fromPaymentPage){
                self.appD.fromPaymentPage = false
                return
            }
            else if (self.appD.loginPlay) {
                actionAfterPayment()
            }
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
            
            self.reloadnotificationcount()
            //self.setUpFollowButton()
        }
        
        func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
            if self.call == "2"
            {
                
                if(indexPath.row == self.viewAllModels.count - 1)
                {
                    if !willStopLoading//(self.viewAllModels.count < Int(self.itemCount))
                    {
                        
                        print("coming here call 2")
                        print(indexPath.row)
                        print(self.viewAllModels.count)
                        print(self.offsetNumber)
                        self.offsetNumber += 1
                       // self.activityIndicator.startAnimating()
                        //                    self.featureContentFunc()
                        print("Normal Content Comming here\(String(describing: self.contentType))")
                        //                    let contentListOperation = BlockOperation{
                        //                        self.ContentListFunc(gen: self.geneList, order: self.orderlist)
                        //                    }
                        //                    apiQueue.addOperation(contentListOperation)
                        
                    }
                }else if(indexPath.row == self.adminPlayListArray.count - 1){
                    if !willStopLoadingAdmin
                    {
                        print("coming here call 2")
                        print(indexPath.row)
                        print(self.adminPlayListArray.count)
                        print(self.offsetNumber)
                        self.sectionOffSet += 1
                       // self.activityIndicator.startAnimating()
                        //                                              self.callAdminPlayListAPI()
                        
                        
                    }
                }
            }
        }
    func actionAfterPayment(){
        self.appD.loginPlay = false
        
        if !AudioPlayerManager.shared.isPlaying() {
            self.activityIndicator.startAnimating()
            self.checkPPVSubscription()
        }
        
        return
    }
        
        /// setResultOfBusinessLogic : BO result
        ///
        /// - Parameters:
        ///   - valueSent: String
        ///   - secondValue: String
    func setResultOfBusinessLogic(valueSent: String, secondValue: String) {
        
        if self.call == "1"
        {
            self.loadCacheDataFeatureContent()
            self.featureContentFunc()
        }
        else
        {
            if self.call == "2"
            {
                let defaults = UserDefaults.standard
                
                if defaults.string(forKey: "isChromecastEnable") == "0"{
                    self.navigationItem.setRightBarButtonItems([searchButton], animated: false)
                }
                else
                {
                    self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                }
                
                print("Normal Content Comming here\(String(describing: self.contentType))")
                
                //navigationItem.setRightBarButtonItems([button4,filterButton], animated: false)
                
                self.viewAllModels.removeAll()
                self.offsetNumber = 1
                print(valueSent)
                self.willStopLoading = false
                self.loadCacheDtaContentList()
                self.ContentListFunc(gen: valueSent, order: secondValue)
                print("valuesent:\(valueSent)")
                self.geneList = valueSent
                self.orderlist = secondValue
            }
        }
    }
        
        
        /// sessionManager : end of session
        ///
        /// - Parameters:
        ///   - sessionManager: GCKSessionManager
        ///   - session: GCKSession
        ///   - error: Error
        func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
            
            print("session end here in view all")
            guard error == nil else { return }
            // self.presentingViewController?.dismiss(animated: false, completion:nil)
            
            
            if self.miniMediaViewController != nil{
                self.miniMediaViewController.view.removeFromSuperview()
            }
            
            self.remoteClient = nil
            
            self.Castview.isHidden = true
            
            self.heightconst.constant = 0
            self.appD.isReadyToCast = false
            self.appD.playedInChromecast = false
            if self.chromecastTimer != nil{
                self.chromecastTimer.invalidate()
            }
            sessionManager.remove(self)
            
        }
        //MARK: - GCKGenericChannel Delegates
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
        
        
        /// sessionManager : session Start here
        ///
        /// - Parameters:
        ///   - sessionManager: GCKSessionManager
        ///   - session: GCKCastSession
        func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
            
            print("Session starts in viewall")
            GCKCastContext.sharedInstance().sessionManager.add(self)
            self.appD.isReadyToCast = true
            
            NotificationCenter.default.addObserver(self, selector: #selector(ViewAllController.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(ViewAllController.update), userInfo: nil, repeats: true);
            let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
            chk.delegate = self
            session.add(chk)
            
            
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
            
        }
        var subtitleIndex:Int = 1
        
        /// subtitleoffFun : for subtitle off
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
                    print("bibhu")
                    print(innn)
                    
                    self.remoteClient.setActiveTrackIDs([innn])
                    self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
                    print("papu")
                    print(self.active_track_index)
                }
            }
        }
        //
        func stringFromTime(interval: TimeInterval) -> String {
            let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
            let formatter = DateComponentsFormatter()
            formatter.allowedUnits = [.second]
            return formatter.string(from: interval)! + ".\(ms)"
        }
        
        /// update : for Updating while playing
        @objc func update()   {
            if self.remoteClient != nil{
                //self.activityIndicator.stopAnimating()
                if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                    let data = ChromeCastUtility.shared.getValue()
                    
                    //self.Castview.isHidden = false
                    self.Castview.castTitle.text = data.castTitle
                    self.Castview.castSeason.text = data.castSeason
                    let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                    let videoDuration = Double(content_duration?.streamDuration ?? 0.0)
                    let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                    print("total duration :- \( videoDuration)")
                    print("played duration :-\( playedLength)")
                    self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                    
                    self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                    //                self.Castview.castPoster.loadImage(urlString: data.castPoster, placeholderImage: UIImage()) {
                    //                    success, error in
                    //                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    //                    self.Castview.castPoster.contentMode = .scaleToFill
                    //                }
                    
                    self.Castview.castPoster.kf.setImage(with: URL(string: data.castPoster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                        self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.Castview.castPoster.contentMode = .scaleToFill
                    }
                    
                    if Controller.SubtitleModel.count > 1 {
                        
                        self.Castview.castSubTitlebtn.isHidden = false
                        self.Castview.castSubTitlebtn.backgroundColor = .clear
                        
                    }else{
                        self.Castview.castSubTitlebtn.isHidden = true
                    }
                    let context : GCKCastContext = GCKCastContext.sharedInstance()
                    let expand = context.defaultExpandedMediaControlsViewController
                    expand.editButtonItem.title = "Done"
                    expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                    expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                    expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                    // self.appD.activeCasting = true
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
                print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
                
                
            }
            
        }
        func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
            print("Disconnected Channel")
            self.miniMediaViewController = nil
            
            self.Castview.isHidden = true
            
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
            // view.tintColor = UIColor(hex: "#662D91", alpha: 1.0)
            let header = view as! UITableViewHeaderFooterView
            header.textLabel?.textColor = UIColor(red: 184/255, green: 28/255, blue: 53/255, alpha: 1.0)
        }
    }

extension ViewAllController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.menuShow = false
            self.myCollectionView.isHidden = true
            self.viewAllModels.removeAll()
            self.willStopLoading = false
            self.offsetNumber = 1
            if self.call == "1"
            {
                let defaults = UserDefaults.standard
                if defaults.string(forKey: "isChromecastEnable") == "0"{
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        self.navigationItem.setRightBarButtonItems([searchButton], animated: false)
                    }
                    else{
                        self.navigationItem.setRightBarButtonItems([searchButton], animated: false)
                    }
                    
                }
                else
                {
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                        self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                    }else{
                        self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
                    }
                }
                let featureContentOperation = BlockOperation{
                    self.viewAllModels.removeAll()
                    self.loadCacheDataFeatureContent()
                    self.featureContentFunc()
                }
                apiQueue.addOperation(featureContentOperation)
                
            }
            else {
                if self.call == "2" {
                    let defaults = UserDefaults.standard
                    if defaults.string(forKey: "isChromecastEnable") == "0"{
                        
                        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                            self.navigationItem.setRightBarButtonItems([searchButton,filterButton], animated: true)
                        }
                        else{
                            self.navigationItem.setRightBarButtonItems([searchButton,filterButton], animated: true)
                        }
                    }
                    else
                    {
                        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                            self.navigationItem.setRightBarButtonItems([searchButton,filterButton,spaceButton], animated: true)
                        }
                        else{
                            self.navigationItem.setRightBarButtonItems([searchButton,filterButton,spaceButton], animated: true)
                        }
                    }
                    //                    self.getFilterDetails()
                    print("Normal Content Comming here\(String(describing: self.contentType))")
                    let contentListOperation = BlockOperation{
                        self.loadCacheDtaContentList()
                        self.ContentListFunc(gen: self.geneList, order: self.orderlist)
                    }
                    apiQueue.addOperation(contentListOperation)
                    
                }
                else
                {
                    
                    let defaults = UserDefaults.standard
                    if defaults.string(forKey: "isChromecastEnable") == "0"{
                        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                            self.navigationItem.setRightBarButtonItems([searchButton], animated: true)
                        }
                        else{
                            self.navigationItem.setRightBarButtonItems([searchButton], animated: true)
                        }
                        
                    }
                    else
                    {
                        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                            self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                        }
                        else{
                            self.navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: true)
                        }
                    }
                    print("Episodes Comming here")
                    
                }
            }
            
            let getUnreadNotification = BlockOperation{
                self.reloadnotificationcount()
            }
            apiQueue.addOperation(getUnreadNotification)
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
