//
//  EpsisodeDetailsViewController.swift
//  Projection
//
//  Created by MUVI on 07/06/17.
//  Copyright © 2017 MUVI. All rights reserved.
//

import UIKit

import MediaPlayer
import Alamofire
import MZDownloadManager
import UserNotifications
import Muvi6APISDK

class EpsisodeDetailsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource,ActionBarNavControllerDelegate,UIGestureRecognizerDelegate,NSURLConnectionDataDelegate,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    
   
    @IBOutlet weak var tableViewButtomConstraint: NSLayoutConstraint!
    @IBOutlet weak var gradientHeightContraint: NSLayoutConstraint!
    @IBOutlet weak var gradientImage: UIImageView!
    @IBOutlet weak var backImage: UIImageView!
    @IBOutlet weak var favButton: UIButton!
    @IBOutlet weak var playAllButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var myImageView: UIImageView!
    @IBOutlet weak var myTableView: UITableView!
    @IBOutlet weak var myheaderView: UIView!
    var content_types_id:String = ""
//    var episodeDetailsArray:[EpisodeDetailsViewModel] = [EpisodeDetailsViewModel]()
    var dataAarray: [ContentList] = [ContentList]()
    var childList: [ContentList] = [ContentList]()
    var ParentContentList: ParentContentList?
    var ParentContentListForDownload: ParentContentList?
    
    // To store all types of child (subparent and end level child)
    var allTypesAudioChildList = [ContentList]()
    
   // var SubParentContentList: ParentContentList?
    // Shimmer View
    var shimmer: AodMultiPartShimmer!
    //var childList: ParentContentList?
    
    var castName:[String] = [String]()
    var notify:String!
   let gradientLayer = CAGradientLayer()
    @IBOutlet weak var titles: UILabel!
    var navController:ActionBarNavController!
    //var subView = UIView()
    @IBOutlet weak var subView: UIView!
    var posterurl:String = ""
    var name:String = ""
    var genre:String = ""
    var episodePosterUrl:String = ""
    var activityIndicator:NVActivityIndicatorView!
    var objectAPI = Controller()
    var episodeName:String = ""
    var item_count:String = ""
    var muvi_uniq_id:String = ""
    var isPotrait = true
    var myPlayListvalueChecked:String = ""
    var allPlayList:[playlistModel] = [playlistModel]()
    var listsModelArray:[listsModel] = [listsModel]()
    var list_id:String = ""
    //Fav Login Check
    var isFavCheckLogin = ""

    
    // Variable used for storing states array
    var states : Array<Bool>!
    var audioUrls: [String] = [String]()//This variable is used for storing the audio urls while choosing play all function
    var firstLoad: Bool = true
    /// This variable is used to start a queue operation
    let apiQueue = OperationQueue()
    // Variable used for checking episode loaded or not
    var episodeLoaded = 0
    var willStop: Bool = false
    var currentIndex: Int = 0
    var menuShow: Bool = false
    var leftBarButton: ENMBadgedBarButtonItem?
    var numberOfSongs = ""
    var titleText = ""
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var currentConnectivityType : ConnectivityType?
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    //content_id for rating_review
    var id:String!
    // rating
    var showrating:Int!

    //rating
    var rating:String!
    var controler = Muvi6ApiController()
    //reviews
    var reviews:String!

    // current progress
    var downloadProgress:Float!
    // download Button
    var downloadButton: MuviDownloadButton!
    var yetTodownloadButton: MuviDownloadButton!
    // Constraint for cast
    var castConstant:NSLayoutConstraint!
    // checking downloading status
    var isDownloading = 0
    // wheather download started or not
    var startedDownloading = false
    // Actual url
    var actualUrl:URL!
    // Update time
    var updateTimer:Timer!
    // Timer check
    var checkTimer:Timer!
    // name of the file
    var fileName:String!
    // my data
    var myData:NSMutableData = NSMutableData()
    //follow status
    var isFollowStatus:Int?
    var ac = ""
    // Variable used for getting bool value for showing specfic content
    var isshowing: Bool = false
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    var selectedIndex = 0
    var isDownloadClicked = false
    var series_number:String = ""
    var episode_date:String = ""
    var episode_story:String = ""
    var poster_url:String = ""
    var poster:String = ""
    var story:String = ""
    var video_duration:String = ""
    var movie_stream_id: String = ""
    // alert view controller
    let alertControllerViewTag: Int = 500
    // movie name
    var movieName = ""
    var sessionId:String = ""
    var videoDurations:String = ""
    var Isparent = 0
    var structureUuid = ""
    
    var followButton = UIButton()
    //Variable used for checking follow button
    var checkLoginFollowButton = UIButton()
    //Follow Login Check
    var isFollowCheckLogin = "false"
    
    var censorRationg:String = ""
    var releaseDate:String = ""
    // Variable used for getting count value
    var count = 0
    var movieUrls:String = ""
    var video_type:String = "mp3"
    var user_id:String = ""
    // content list array
    var contentListArray: [ContentForRate] = [ContentForRate]()
    //colour customise
    var inColor:Bool = false
    //changed by Dipya for Toast and Color
    var favForColorToast:Bool = false
    // favourite button
    var checkLoginFavButton = UIButton()
    // use for download url
    var mlvTokenUrl:String = ""
    /// This variable is used to store the related contents for a particular content.
   // var relatedcontent_array_Vod =  [RelatedContentBO]()
    var relatedcontent_array_Aod =  [RelatedContentList]() {
        didSet{
            self.tableView.reloadData()
        }
    }
    var relatedcontent_array_Vod =  [RelatedContentList]() {
        didSet{
            tableView.reloadData()
        }
    }
    
    //name from language of follow and unfollow button
    let followTitle = UserDefaults.standard.string(forKey: "follow") ?? "Follow"
    let UnfollowTitle = UserDefaults.standard.string(forKey: "following") ?? "Following"
    
    var purchase_type = ""
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    var contentType:String = ""
    //check potrait or landscape
    var isPotrait_vod = true
    var isPotrait_aod = true
    var isPotraitSubparent = false
    var viewMoreButtonStatus: Int = 1
    /// This variable is used as an indicator for 1st time load
    var firstTimeLoad: Bool = false
    var willAutoLoadEnabled: Bool = false
    // Variable used for getting limit count
    var limitNo = 4
    // Variable used for offset
    var offset = 1
    /// This variable is used to hold the total number of episodes in a list
    var itemCount:Int = 0
    var isCacheDataShowing = false
    var allowedLabel = 0
    //variable used for download
    var parentContentName:String = ""
    var episodeNumber = ""
    var parentPosterUrl = ""
    var fileSize = 0.0
    var isAuthorized = 0
    var showPaymentPageAlert = true
    var alertUtility = AlertUtility()
    @IBOutlet weak var headerHeight: NSLayoutConstraint!
    /// downloadManager : download manager
    
    // for video data
    var videoData: MuviPlayerModel?
    var played_length:String = ""
    var isResume = false
    // movie url
    var movieUrl:String!
    var chromecast_licenseUrl:String = ""
    var videourl_for_chromecast = ""
    
    /// Playing End level child
    var endLevelChildName:String = ""
    var endLevelChildPoster:String = ""
    var endLevelChildbanner:String = ""
    var childListCurrentIndex = 0
    var levelConfigHeading: LevelConfigData?
    var isUserSubscribed = false
    
    /// Level Name
    var levelName = ""
    var cellSizeRelatedContent = CGSize(width: 0.0, height: 0.0)
    
    /// Pagination
    var contentCurrentPage = 1
    var contentsTotalCount = 0
    
    /// 0 ----- View more hidden
    /// 1 ----- ViewMore visible, but not tapped
    /// 2 ----- view more tapped
    var viewMoreStatus = 0
    var initialChildToShow = 5
    var pageName: String!
    @IBOutlet weak var shimmerView: UIView!
    
    var isForEndChild: (Bool, contentUuid: String) = (false, "")
    var aodContentIndex = 0
    var aodDownloadStatus = false
    var aodRootParentUUID = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        _ = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        self.appd.aodEpisodeDetails = true
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor.indicatorColor())
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        self.view.addSubview(activityIndicator)
        
        //Shimmer View
        shimmer = AodMultiPartShimmer(frame: self.shimmerView.bounds)
        self.shimmerView.clipsToBounds = true
        self.shimmerView.addSubview(shimmer)
        self.shimmer.startShimmeringEffect()
        //self.view.addSubview(shimmer)
        
        self.appd.contentDownloadStatus = false
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height))
        self.view.addSubview(noInternetView)
        //self.tableViewButtomConstraint.constant = 0
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        states = [Bool](repeating: true, count: 4)
        tableView.estimatedRowHeight = 44.0
        tableView.rowHeight = UITableView.automaticDimension
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 8
        } else {
            // Fallback on earlier versions
        }
        //navigationController?.navigationBar.barStyle = UIColor.navBarColor()
        navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        //tableViewcell register here
        self.tableView.dataSource = self
        self.tableView.delegate = self
        self.tableView.register(UINib(nibName: "DetailsPageInfoAudio", bundle: nil), forCellReuseIdentifier: "DetailsPageInfoAudio")
        self.tableView.register(UINib(nibName:"ListingPageTableViewCell",bundle:nil), forCellReuseIdentifier: "ListingPageTableViewCell")
        self.tableView.register(UINib(nibName:"HeaderAudioCell",bundle:nil), forCellReuseIdentifier: "HeaderAudioCell")
        self.tableView.register(UINib(nibName: "FooterCell", bundle: nil), forCellReuseIdentifier: "FooterCell")

        self.tableView.register(UINib(nibName: "TableViewCellDetailsAudio", bundle: nil), forCellReuseIdentifier: "TableViewCellDetailsAudio")
         self.tableView.register(UINib(nibName: "SubparentCell", bundle: nil), forCellReuseIdentifier: "SubparentCell")
        //        let sideMenuButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"menu"), style: .plain, target: self, action: "sideMnuFunc")
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(self.dismissVC))
        bakButton.tintColor = UIColor.navBarItemColorChange()

        let search:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"searchnew"), style: .plain, target: self, action: #selector(self.searchFunc))
        search.tintColor = UIColor.navBarItemColorChange()

        self.followButton.isHidden = true
        
        let button4 = UIButton(type: .custom)
        button4.setFATitleColor(color: UIColor.navBarItemColorChange())
        button4.setFAIcon(icon: .FABell, iconSize: 24, forState: .normal)
        button4.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        button4.addTarget(self,
                          action: #selector(self.gotoNotification),
                          for: UIControl.Event.touchUpInside)
        
        //added by dipya for tags
        button4.accessibilityIdentifier = "notify_bell"
        var count = UserDefaults.standard.integer(forKey: "countt")
        let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(count)")
        newBarButton.badgeBackgroundColor = .red
        newBarButton.badgeTextColor = .white
        leftBarButton = newBarButton
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            count = 0
        }
        leftBarButton?.badgeValue = "\(count)"
        //self.navigationItem.setRightBarButtonItems([leftBarButton!,search], animated: false)
        self.navigationItem.setRightBarButtonItems([search], animated: false)
        
        //set Actionbar In navigationbar controller
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        self.firstTimeLoad = true
        self.viewMoreButtonStatus = 0
        
        //assign button to navigationbar
        
        self.navigationItem.leftBarButtonItem = bakButton
        
        self.navigationController?.navigationBar.tintColor = UIColor.white
        
        self.tableView.backgroundColor = UIColor.clear//ContentBackground()
        
        self.playAllButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.playAllButton.setTitle(UserDefaults.standard.string(forKey: "play_all")?.uppercased(), for: .normal)//"Play All".uppercased()
        self.playAllButton.backgroundColor = UIColor.buttonColor()
        self.playAllButton.layer.cornerRadius = self.appd.cornerRadius
        self.playAllButton.clipsToBounds = true
        self.playAllButton.isHidden = true
        self.favButton.tintColor = UIColor.buttonTextColor()
        
        
        self.favButton.setTitleColor(UIColor.buttonColor(), for: .normal)
        
        if self.myPlayListvalueChecked == "true"
        {
            self.appd.videoUrl.removeAll()
            self.favButton.isHidden = true
            self.AudioUserPlayListDetailFunc()
        }else
        {
            self.getContentDetails()
        }
        
        self.myImageView.kf.setImage(with: URL(string: self.episodePosterUrl), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
            self.myImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.myImageView.contentMode = UIView.ContentMode.scaleAspectFill//scaleAspectFit
            self.myImageView.clipsToBounds = true
        }
        
       if AudioPlayerManager.shared.isPlaying() {
            self.tableViewButtomConstraint.constant = 60
            self.subView.isHidden = false

            navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterurl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appd.genre
            initialViewcontroller.structureUuid = self.structureUuid
            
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
            
        }else{
            self.subView.isHidden = true
        }
       
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.getContentDetails), name: NSNotification.Name(rawValue: "reloadReview"), object: nil)
       
        NotificationCenter.default.addObserver(self, selector: #selector(reloadContentDetails), name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
        
        //set Actionbar In navigationbar controller
         self.viewMoreButtonStatus = 0
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        
        //TapGesture for HideNavigationBar
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.tappedGesture))
//        tapGesture.delegate = self
//        self.tableView.addGestureRecognizer(tapGesture)
        
        //notificationcelnter register here for addToqueue now
        
        self.numberOfSongs = ""
        self.view.backgroundColor = UIColor.appbackgroundColor()//headerColor()

        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefresh(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        self.favButton.isHidden = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Woody Shaw - Stream Music" || targetName == "BeatsRX"{
            self.backImage.isHidden = true
            self.view.backgroundColor = UIColor.placeHolderColor()
        }
        MuviDownloadManager.shared.delegate = self
        //appd.selectedAudioIndex = -1
        self.allowedLabel = getContentLevel(structureUuid: self.structureUuid)
    }
    
  

    //data reload
    @objc func reloadContentDetails()
    {
      
        self.navController.hideDropDownMenu()
        self.getContentDetails()
        
    }
    
    /// This function is used to go to notification page
    @objc func gotoNotification(){
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "Notificationn") as! Notificationn
        let navigationController = UINavigationController(rootViewController: destination)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: false, completion: nil)
    }
    
    /// getnoofunreadNotification : get number of unread notification
    func getnoofunreadNotification(){
        let deviceID = getUniqueDeviceIdentifierAsString()
        // let deviceID = UIDevice.current.identifierForVendor!.uuidString
        self.objectAPI.noticount(params: ["authToken": (self.appd.authToken),"device_id": deviceID], url: (self.appd.appBaseUrl) + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
//            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    
                }
                else
                {
                    var con = 0
                    
                    con = UserDefaults.standard.integer(forKey: "countt")
                    //count = count + con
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
                
//            })
        }
        
    }
    /// getUniqueDeviceIdentifierAsString : getting device identifier
    ///
    /// - Returns: string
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
    
   
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.menuShow == true{
            return true
        }
        return false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.navigationBar.isTranslucent = false
        //navigationController?.navigationBar.barStyle = .black
        let indexPath = IndexPath(row: 0, section: 0)
        if let index = tableView.indexPathsForVisibleRows?.firstIndex(of: indexPath as IndexPath){
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
        
        
    }
    @objc func reloadnotificationcount()
    {
        let deviceID = self.objectAPI.getUniqueDeviceIdentifierAsString()
        self.objectAPI.noticount(params: ["authToken": (self.appd.authToken),"device_id": deviceID,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: (self.appd.appBaseUrl) + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
//            DispatchQueue.main.async(execute: { () -> Void in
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
                    //count = count + con
                    self.leftBarButton?.badgeValue = "\(con)"
                    
                    print("Notifications: \(con)")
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
                
//            })
        }
        
    }
    
    
    @objc func remoteRefresh(_ notification: NSNotification){
        
        if self.myPlayListvalueChecked == "true"
        {
            self.appd.videoUrl.removeAll()
            self.favButton.isHidden = true
            self.AudioUserPlayListDetailFunc()
        }else
        {
            
            if UserDefaults.standard.string(forKey: "myFav") == "1"
            {
                self.favButton.isHidden = false
            }
            else
            {
                self.favButton.isHidden = true
            }
            
            self.getContentDetails()
                
//            let contentDetailsOperation = BlockOperation{
//                self.getContentDetails()
//            }
//            apiQueue.addOperation(contentDetailsOperation)
            if(self.isFavCheckLogin == "true"){
                self.isFavCheckLogin = "false"
                let favOperation = BlockOperation {
                    if self.isFavBool == false
                    {
                        self.isFavAPIName = "AddtoFavlist"
                       // self.isFavAddedFunc()
                    }else
                    {
                        self.isFavAPIName = "DeleteFavList"
                       // self.isFavAddedFunc()
                    }
                }
                apiQueue.addOperation(favOperation)
            }
            if(self.isFollowCheckLogin == "true"){
                self.isFollowCheckLogin = "false"
                let followOperation = BlockOperation {
                    self.folowStatusChange(sender: self.checkLoginFollowButton)
                }
                apiQueue.addOperation(followOperation)
            }
            //self.getContentDetails()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        showPaymentPageAlert = true
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        self.reloadnotificationcount()
        MuviDownloadManager.shared.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.callAddToQueueEpisodeDetailsSingleVCFunc(_:)), name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: nil)
       
        self.getRootParentId(contentUuid: self.permalink, needToCallPPVList: false) { _ in }

        //if self.appd.epsisloginPlay || self.appd.loginPlay || (self.isDownloadClicked && UserDefaults.standard.string(forKey: "id") != nil){
        if self.appd.epsisloginPlay || self.appd.loginPlay {
            self.appd.epsisloginPlay = false
            self.appd.loginPlay = false
            
            if !AudioPlayerManager.shared.isPlaying() {
                print(aodContentIndex)
                if self.aodDownloadStatus {
                    self.aodDownloadStatus = false
                    self.isForEndChild.0 = false
                    self.isContentAuthorized(index: aodContentIndex, isForEndChild: self.isForEndChild)
                }
                else {
                    self.isContentAuthorized(index: 0, isForEndChild: self.isForEndChild)
                }
            }
            
            self.isForEndChild = (false, "")
        }
        if AudioPlayerManager.shared.isPlaying() == true{
            self.subView.isHidden = false
            self.tableViewButtomConstraint.constant = 62
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.poster_url
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appd.genre
            initialViewcontroller.structureUuid = self.structureUuid
            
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
          self.tableViewButtomConstraint.constant = 0
        }
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        //Debashish
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: nil)
    }
   
    
    @objc func optionMenuFunc()
    {
        if self.menuShow == false
        {
            let valueOfPurchaseHistory = UserDefaults.standard.string(forKey: "purchase_history_status")
            let valueOfMyPlans = UserDefaults.standard.string(forKey: "my_plan_status")
            var optionMenus: [String] = [String]()
            if UserDefaults.standard.integer(forKey: "LangCount") > 1
            {
                optionMenus.append(UserDefaults.standard.string(forKey: "language_popup_language") ?? "Language")
            }
            if valueOfPurchaseHistory == "1"{
                let playListMenu = UserDefaults.standard.string(forKey: "purchase_history") ?? "Purchase History"
                optionMenus.append(playListMenu)
            }
            if valueOfMyPlans == "1"{
                let playListMenu = UserDefaults.standard.string(forKey: "my_plan") ?? "My Plans"
                optionMenus.append(playListMenu)
            }
            if UserDefaults.standard.string(forKey: "isPlayList") == "1"
            {
                let playListMenu = UserDefaults.standard.string(forKey: "my_playlist") ?? "My Playlist"
                optionMenus.append(playListMenu)
            }
            if UserDefaults.standard.string(forKey: "myFav") == "1"
            {
                let favMenu = UserDefaults.standard.string(forKey: "my_favourite") ?? "My Favorites"
                optionMenus.append(favMenu)
            }
            if UserDefaults.standard.integer(forKey: "is_notification_enabled") == 1
            {
                let con = UserDefaults.standard.integer(forKey: "countt")
                let notifications = con > 0 ? ("(\(con))") : ""
                let notificationMenu = (UserDefaults.standard.string(forKey: "notification_title") ?? "Notification") + " \(notifications)"
                optionMenus.append(notificationMenu)
            }
            
            self.navController.setMenuList(optionMenus)
            
            self.menuShow = true
            self.navController.showDropDownMenu()
        }
        else
        {
            self.menuShow = false
            self.navController.hideDropDownMenu()
        }
    }

    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if (touch.view?.isDescendant(of: self.tableView))!
        {
            if self.menuShow == true{
                return true
            }
            return false
            
        }else{
            return false
        }
    }
    
    @objc func tappedGesture()
    {
        self.navController.hideDropDownMenu()
        self.menuShow = false
    }
    
    @objc func showMiniView()
    {
        
       self.tableViewButtomConstraint.constant = 62
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }
        self.subView.isHidden = false
       
        
    }
    
    @objc func searchFunc()
    {
        self.navController.hideDropDownMenu()
        self.menuShow = false
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
//        if self.content_types_id == "5"{
//            destination.posterUrl = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
//            destination.name = self.dataAarray[0].contentName ?? ""
//            destination.genre = self.castName.joined(separator: ",")
//        }
//        else{
//            destination.posterUrl = self.posterurl
//            destination.name = self.name
//            destination.genre = self.castName.joined(separator: ",")
//        }
        self.navigationController?.pushViewController(destination, animated: true)
//        let navBar = UINavigationController(rootViewController: destination)
//        navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
    }
    //called when no AudioUrl found for content
    @objc func hideMiniView()
    {
        navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        self.subView.isHidden = true
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }
        AudioPlayerManager.shared.stop()
    }
    @objc func dismissVC()
    {
        self.appd.aodEpisodeDetails = false
//        self.dismiss(animated: false, completion: nil)
        self.navigationController?.popViewController(animated: true)
    }
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var permalink:String = ""
    
    // for getting the content details
    @objc func getContentDetails()
    {
        
        if self.contentsTotalCount > 0 {
            if (self.contentCurrentPage > Int(ceil((Double(self.contentsTotalCount)/1.0)))) {
                return
            }
        }
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        self.shimmer.startShimmeringEffect()
        self.activityIndicator.stopAnimating()
        
        //                DispatchQueue.main.async {
        // Getting data from cache
//        if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + self.permalink) {
//
//           // self.activityIndicator.startAnimating()
//        }
//
//        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + self.permalink) && (self.contentCurrentPage == 1) {
//            let childListDetailsCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.childList.value + self.permalink)
//            if let childListDetailsData = childListDetailsCacheData  {
//                do {
//                    //                let featureContentCacheJson =  try JSONSerialization.jsonObject(with: featureContentCacheData!, options: .allowFragments)// first of all convert json to the data
//                    //                print("featureContentCacheJson :::::: \(featureContentCacheJson)")
//
//                    let decoder = JSONDecoder()
//                    decoder.keyDecodingStrategy = .convertFromSnakeCase
//                    let childListDetailsData = try decoder.decode(ChildListOutputData.self, from: childListDetailsData)
//                    self.isCacheDataShowing = true
//                    let chldListResponse : ChildListOutputResponse = childListDetailsData.data!
//                    self.reloadingChildDetails(allChildOutput: chldListResponse)
//                } catch let myJSONError {
//                    print(myJSONError)
//                }
//            }
//        }
        
        if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + self.permalink) && (self.contentCurrentPage == 1) {
            if let chldListResponse = CacheController.shared.getAllChildContentListCacheData(parentUuid: self.permalink) {
                self.isCacheDataShowing = true
                self.reloadingChildDetails(allChildOutput: chldListResponse)
            }
        }
        
        
        if self.isInternetAvailable
        {
            
            //===========
            
            ApiGateway.shared.getAllChildContentList(parentUuid: permalink, page: self.contentCurrentPage) { output, response, page, error in
                if let output = output {
                    self.activityIndicator.stopAnimating()
                    self.contentsTotalCount = output.childList?.pageInfo?.totalCount ?? 0
                    if page == 1 {
                        self.allTypesAudioChildList.removeAll()
                    }
                    self.isCacheDataShowing = false
                    self.reloadingChildDetails(allChildOutput: output)
                } else {
                    self.shimmerView.isHidden = true
                    self.shimmer.stopShimmeringEffect()
                    self.activityIndicator.stopAnimating()
                    if error?.errorDescription == "Invalid Content" {
                        
                        self.tableView?.isHidden = true
                        
                        if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                            
                            let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message: con, preferredStyle: .alert)
                            
                            alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                                self.self.dismiss(animated: false, completion:nil)
                            }))
                            self.present(alert, animated: true, completion: nil)
                        }
                        else
                        {
                            let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message:  "This content is not available to stream in your country", preferredStyle: .alert)
                            
                            alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                                self.self.dismiss(animated: false, completion:nil)
                            }))
                            self.present(alert, animated: true, completion: nil)
                        }
                    }
                    else{
                        self.tableView?.isHidden = true
                        if let con = UserDefaults.standard.string(forKey: "no_data"){
                            
                            
                            let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", message: con, preferredStyle: .alert)
                            
                            alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "ok", style: .default, handler:{ (action: UIAlertAction!) in
                                self.self.dismiss(animated: false, completion:nil)
                            }))
                            self.present(alert, animated: true, completion: nil)
                        }
                        else
                        {
                            let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", message:  "No Data", preferredStyle: .alert)
                            
                            alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "ok", style: .default, handler:{ (action: UIAlertAction!) in
                                self.self.dismiss(animated: false, completion:nil)
                            }))
                            self.present(alert, animated: true, completion: nil)
                        }
                    }
                }
            }
        } else {
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
            }
        }
        
    }
    //This function is written for Single part Audio which is comming as a parent
    //from API
    func SingleAudioAddition(){
        var singleAudio: ContentList = ContentList()
        singleAudio.contentUuid = self.ParentContentList?.contentUuid
        singleAudio.contentName = self.ParentContentList?.contentName
        singleAudio.contentAssetType = self.ParentContentList?.contentAssetType
        singleAudio.audioDetails = self.ParentContentList?.audioDetails
        singleAudio.posters = self.ParentContentList?.posters
        singleAudio.banners = self.ParentContentList?.banners
            singleAudio.isParent = self.ParentContentList?.isParent
            self.allTypesAudioChildList.append(singleAudio)
    }
    
    func reloadingChildDetails(allChildOutput: ChildListOutputResponse){
        //        self.ParentContentList = allChildOutput.data?.childList ?? self.ParentContentList
        
        self.activityIndicator.stopAnimating()
       
        self.ParentContentList = allChildOutput.childList?.childList ?? self.ParentContentList
        self.structureUuid = self.ParentContentList?.structureUuid ?? ""
        self.appd.selectedStructureUUID = self.structureUuid
        
        //--Anu
        if self.ParentContentList?.isParent == 1 {
            self.appd.multipartUUIDDict[0] = self.ParentContentList?.rootParentUuid ?? ""
            aodRootParentUUID = self.ParentContentList?.rootParentUuid ?? ""
        }
        
//        if self.appd.multipartUUIDDict.count >= 2{
//            self.appd.multipartUUIDDict[2] = self.ParentContentList?.contentUuid ?? ""
//        }else if self.appd.multipartUUIDDict.count == 1{
//            self.appd.multipartUUIDDict[1] = self.ParentContentList?.contentUuid ?? ""
//        }else{
//            self.appd.multipartUUIDDict[0] = self.ParentContentList?.contentUuid ?? ""
//        }
        
        self.muvi_uniq_id = self.ParentContentList?.contentUuid ?? ""
        self.name = self.ParentContentList?.contentName ?? ""
        if self.ParentContentList?.isParent == 0 && self.ParentContentList?.contentLevel == 0{
            self.SingleAudioAddition()
        }
        
        if let childListAudio = self.ParentContentList?.childContent {
            self.allTypesAudioChildList.append(contentsOf: childListAudio)
        }
        
        if (self.allTypesAudioChildList.count > initialChildToShow) && (self.contentCurrentPage == 1) {
            self.viewMoreStatus = 1 // view more needs to show
        }
        
        var cellSizeSubparent = CGSize(width: 0.0, height: 0.0)
        
        if self.allTypesAudioChildList.count > 0{
            self.dataAarray = self.allTypesAudioChildList.filter({ $0.isParent == 1 })
            self.childList = self.allTypesAudioChildList.filter({ $0.isParent == 0 && (($0.audioDetails?.fileUrl) != nil)})
            
            
            
            if self.allTypesAudioChildList.count ?? 0 > 0{
                if self.allTypesAudioChildList[0].posters?.mobileApps?[0].fileUrl == ""{
                    self.isPotraitSubparent = true
                }else{
                    cellSizeSubparent = self.getCollectionViewCellSize(imageUrl: self.allTypesAudioChildList[0].posters?.mobileApps?[0].fileUrl ?? "")
                    
                    if(cellSizeSubparent.width < cellSizeSubparent.height){
                        self.isPotraitSubparent = true
                        //UserDefaults.standard.set("Potrait", forKey: "CellSize_vod")
                        //UserDefaults.standard.synchronize()
                        // self.tableView.reloadData()
                    }
                    else{
                        self.isPotraitSubparent = false
                        //UserDefaults.standard.set("Landscape", forKey: "CellSize_vod")
                        //UserDefaults.standard.synchronize()
                        // self.tableView.reloadData()
                    }
                }
                //self.titleText = self.ParentContentList?.contentName ?? ""
            }
            //            DispatchQueue.main.async {
            //            self.tableView.reloadData()
            //            }
        }else{
          
            self.movieName = self.ParentContentList?.contentName ?? ""
            self.getRelatedContent()
            self.myheaderView.clipsToBounds = true 
            self.myImageView.clipsToBounds = true
            
            
            self.view.layoutIfNeeded()
            
            
            var notrack: String = ""
            self.titleText = self.ParentContentList?.contentName ?? ""
            let x = self.dataAarray.count
            notrack = x.stringValue as? String ?? ""
            
            self.numberOfSongs =  notrack + " Track"//"\(x)" + " Track"
            print(self.dataAarray.count)
           
            self.tableView.isHidden = false
            let defaults = UserDefaults.standard
            
        }
        self.getRelatedContent()
        
        if pageName == "SearchPage" {
            self.tableView.isHidden = false
            self.tableView.reloadData()
            self.shimmerView.isHidden = true
            self.shimmer.stopShimmeringEffect()
            self.activityIndicator.stopAnimating()
        }
        else {
            self.tableView.reloadData()
            self.shimmerView.isHidden = true
            self.shimmer.stopShimmeringEffect()
            self.activityIndicator.stopAnimating()
        }
        
    }
   
    //**** Calling API for View Rating ***********
    
    /// This function is used to
    func ViewRatingReview()
    {
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
        }

        let user_id = UserDefaults.standard.string(forKey: "id") ?? ""
        
        if self.isInternetAvailable{
            
            var contentsId:String = ""
            if let contsId = self.id
            {
                contentsId = contsId
                
            }
            self.objectAPI.postForRate(["authToken": self.appd.authToken,"content_id": contentsId, "user_id":user_id], url: self.appd.appBaseUrl + "ViewContentRating") { (succeeded: Bool, msg: String,_ data:[ContentForRate],_ showrating:Int) -> () in
                
                
//                DispatchQueue.main.async(execute: { () -> Void in
                    
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
                }
                    
                    if (!succeeded)
                    {
                        
                        
                        self.tableView?.reloadData()
                        
                    }
                    else
                    {
                        self.contentListArray.append(contentsOf: data)
                        print("Content Array :-\(self.contentListArray.count)")
                        
                        
                        //show rating
                        self.showrating = showrating
                        
                        self.tableView?.isHidden = false
                        self.tableView?.reloadData()
                        
                        DispatchQueue.main.async {
                            self.activityIndicator.stopAnimating()
                        }
                        
                    }
//                })
                
            }
        }
        else{
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
            }
        }
        
        
    }
    //related content fuction
    func getRelatedContent()
    {
        
        if let relatedContentResponse = CacheController.shared.getRelatedContentListCacheData(self.ParentContentList?.contentUuid ?? "") {
            self.reloadingrelatedContentData(relatedContentDataOutput: relatedContentResponse)
        }
        //=============
        ApiGateway.shared.getRelatedContentList(self.ParentContentList?.contentUuid ?? "", page: 1, perPage: 10) { (output, page, error) in
            if let output = output {
                self.reloadingrelatedContentData(relatedContentDataOutput: output)
            } else {
                self.shimmerView.isHidden = true
                self.shimmer.stopShimmeringEffect()
                
                if error?.errorDescription == "Invalid Content"{
                    
                    let alert = UIAlertController(title: "Alert", message:  "This content is not available to stream in your country", preferredStyle: UIAlertController.Style.alert)
                    
                    alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{ (action: UIAlertAction!) in
                        self.dismiss(animated: false, completion:nil)
                    }))
                    self.present(alert, animated: true, completion: nil)
                    
                } else{
                    
                }
            }
        }
    }
    
    func reloadingrelatedContentData(relatedContentDataOutput: RelatedContentOutputResponse){
        
//      self.relatedcontent_array_Vod = relatedContentDataOutput.data?.relatedContent as! [RelatedContentList] ?? [RelatedContentList]()
        self.relatedcontent_array_Vod = relatedContentDataOutput.relatedContentList?.relatedContentList as? [RelatedContentList] ?? [RelatedContentList]()
        
//        var cellSize_vod = CGSize(width: 0.0, height: 0.0)
        if self.relatedcontent_array_Vod.count > 0 {
            
            self.cellSizeRelatedContent = self.getCollectionViewCellSize(imageUrl: self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
        }
        
        if(self.cellSizeRelatedContent.width < self.cellSizeRelatedContent.height){
            self.isPotrait_vod = true
            UserDefaults.standard.set("Potrait", forKey: "CellSize_vod")
            UserDefaults.standard.synchronize()
//            self.tableView.reloadData()
        }
        else{
            self.isPotrait_vod = false
            UserDefaults.standard.set("Landscape", forKey: "CellSize_vod")
            UserDefaults.standard.synchronize()
//            self.tableView.reloadData()
        }

        self.tableView.reloadData()
    }
    
    var listUrl:[String] = [String]()
    
    func AudioUserPlayListDetailFunc()
    {
        
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
        }
        self.objectAPI.AudioUserPlayListDetail(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id") ?? "","list_id":self.list_id], url: self.appd.appBaseUrl + "AudioUserPlayListDetail")
        {
            (success:Bool, msg:String,data:[listsModel]) -> () in
            
//            DispatchQueue.main.async {
                
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
            }
                
                if (!success)
                {
                    //errror
                    self.playAllButton.isHidden = true
                    
                }else
                {
                    self.listsModelArray = data
              
                    
                    for index:Int in 0 ..< self.listsModelArray.count
                    {
                        self.listUrl.append(self.listsModelArray[index].url)
                    }
                    
                    if data.count == 0
                    {
                        self.view.makeToast(message: (UserDefaults.standard.string(forKey: "no_data") ?? "No Data"), backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    
                    DispatchQueue.main.async {
                        self.tableView.reloadData()
                    }
                }
//            }
        }
    }
    
    var cast:[String] = [String]()
    
    @objc func viewMoreAction(sender: LoadingButton) {
        
        if sender.tag == 1 {
            print("viewMoreAction")
//            sender.setLoader(with: "Loading")
            contentCurrentPage += 1
            self.viewMoreStatus = 2
//            self.getContentDetails()
            self.tableView.reloadData()
        } else {
            print("goToTopAction")
            self.tableView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
        }
    }
    
    @objc func goToTopAction(sender: UIButton) {
        print("goToTopAction")
        self.tableView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
    }
    
    // MARK: - Table view data source
    
    func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 6
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
       
        if section == 0{
            return 1//self.dataAarray.count > 0 ? 1 : (self.listsModelArray.count > 0 ? 1 : 0)
        }else if section == 1{
            return 1
        }
        else if section == 2{
            return 1
        }
        else if section == 3{
//            let numberRows = self.ParentContentList?.childContent?.count ?? 0
//            if self.ParentContentList?.childContent?.count ?? 0 > 0{
//                return self.ParentContentList?.childContent?.count ?? 0
//            }else{
//                return 1
//            }
            if self.viewMoreStatus == 1 { // View more is shown, not tapped yet
                return initialChildToShow + 1
            } else if self.viewMoreStatus == 2 { // View more is tapped
                return self.allTypesAudioChildList.count + 1
            }else {
                return self.allTypesAudioChildList.count
            }
        }else if section == 4{
            
                return 1
            
        }
            else if section == 5{
                return 1
            }
        else{
            
            if (self.ParentContentList?.childContent?.count)! > 0
            {
                if self.ParentContentList?.childContent?[0].contentAssetType == 2
                {
                    return (self.ParentContentList?.childContent?.count)! + 1
                }
                else if self.ParentContentList?.childContent?[0].contentAssetType == 2
                {
                    return self.ParentContentList?.childContent?.count ?? 0
                }
            }
            else
            {
                return (self.ParentContentList?.childContent?.count)!
            }
            return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell? = nil
        if indexPath.section == 0{
            let cell = tableView.dequeueReusableCell(withIdentifier: "HeaderAudioCell", for: indexPath) as! HeaderAudioCell
            var bannerImageUrl = ""
            
            if self.ParentContentList != nil{
            
                bannerImageUrl = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
                if bannerImageUrl == ""{
                    cell.setAudioBannerNoImage(image: UIImage(named: "banner_preview")!)
                    
//                    if self.ParentContentList?.posters?.mobileApps?[0].fileUrl! != "" {
//                        cell.setCustomImage(posterUrl: self.ParentContentList?.posters?.mobileApps?[0].fileUrl! ?? "")
                    //}
                
                    
                } else {
                    cell.setCustomImage(posterUrl: bannerImageUrl)
                }
                
            }
            
            
            cell.favoriteButton.tintColor = UIColor.buttonColor()
            cell.favoriteButton.setFATitleColor(color: UIColor.buttonColor())
            
            cell.favoriteButton.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
            if self.myPlayListvalueChecked == "true"
            {
                cell.favoriteButton.isHidden = true
            }else
            {
                
                if UserDefaults.standard.string(forKey: "isFavEnable") == "1"
                {
                    cell.favoriteButton.isHidden = true
                }
                else
                {
                    cell.favoriteButton.isHidden = true
                }
            }
            
            self.checkLoginFavButton = (cell.favoriteButton)!
            cell.favoriteButton.removeTarget(nil, action: nil, for: .allEvents)
            
            cell.favoriteButton.addTarget(self, action: #selector(self.addToFavButtonFunc(_:)), for: .touchUpInside)
            
            if self.allTypesAudioChildList.count ?? 0 > 1{
                cell.playAllButton.isHidden = true
            }else{
                cell.playAllButton.isHidden = true
            }
            cell.playAllButton.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.8))
            cell.playAllButton.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
            // cell.playAllButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
            // cell.playAllButton.setTitle(UserDefaults.standard.string(forKey: "play_all")?.uppercased(), for: .normal)//"Play All".uppercased()
            //cell.playAllButton.backgroundColor = UIColor.buttonColor()
            // cell.playAllButton.layer.cornerRadius = self.appd.cornerRadius
            // cell.playAllButton.clipsToBounds = true
            cell.playAllButton.addTarget(self, action: #selector(self.playAllFunc(_:)), for: .touchUpInside)
            
            return cell
        }
        else if indexPath.section == 1{
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailsPageInfoAudio", for: indexPath) as! DetailsPageInfoAudio
            _ = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            cell.followButton.isHidden = true
            // cell.nameLabel.accessibilityIdentifier = "content_title"
            cell.genreLabel.accessibilityIdentifier = "genre"
            cell.durationLabel.accessibilityIdentifier = "video_duration"
            cell.relaseYearLabel.accessibilityIdentifier = "video_release_date"
            let defaults = UserDefaults.standard
            
            if self.ParentContentList != nil {
                self.titleText = self.ParentContentList?.contentName ?? ""
                cell.nameLabel.text = self.titleText
                cell.nameLabel.font = UIFont.showLabel()
                cell.nameLabel.lineBreakMode = .byWordWrapping
                cell.nameLabel.numberOfLines = 5
                cell.nameLabel.adjustsFontSizeToFitWidth = true
                cell.followButton.isHidden = true
            
                if self.ParentContentList?.childContent?[0].contentAssetType == 2{
                    cell.followButton.isHidden = true
                    
                }
                else if defaults.string(forKey: "isFollow") == "1" && defaults.string(forKey: "can_follow_mpp") == "1"{
                    cell.followButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
                    // cell.followButton.accessibilityIdentifier = "viewtrailer"
                    cell.followButton.titleLabel?.numberOfLines = 2
                    cell.followButton.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 3.0, right: 0.0)
                    cell.followButton.addTarget(self, action:  #selector(self.followButtonClicked(_:)), for: .touchUpInside)
                    cell.followButton.titleLabel?.lineBreakMode = NSLineBreakMode.byWordWrapping
                    cell.followButton.titleLabel?.textAlignment = .center
                    self.followButton = cell.followButton
                    let defaults = UserDefaults.standard
                    
                    if defaults.string(forKey: "isFollow") == "1" && defaults.string(forKey: "can_follow_mpp") == "1"{
                        cell.followButton.isHidden = true
                    }
                    else {
                        cell.followButton.isHidden = true
                    }
               
                }
            }
    
            if self.ParentContentList != nil {
                self.videoDurations = self.ParentContentList?.childContent?[0].audioDetails?.duration ?? ""
                let x = self.ParentContentList?.childContent?.count ?? 0
                if x != 0 {
                    cell.numberOfSongs.text = (x.stringValue as? String ?? "") + " Item(s)"
                }
            }
            
            cell.genreAndfollowStackView.isHidden = true
            
            return cell
        }
        
        else if indexPath.section == 2{
           
            let cell = tableView.dequeueReusableCell(withIdentifier: "TableViewCellDetailsAudio", for: indexPath) as! TableViewCellDetailsAudio
            cell.castandcrew.accessibilityIdentifier = "cast_crew"
            cell.cosmosViewPart.accessibilityIdentifier = "rating"
            cell.cosmosViewPart.isHidden = true
            cell.downloadButton.isHidden = true
           // cell.ratingLabelConstraint.constant = 0
            cell.ratingStackview.isHidden = true
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            if self.ParentContentList != nil
            {
                
                if self.ParentContentList?.castDetails?.count ?? 0 > 0{
                    cell.castandcrew.isHidden = false
                    if let con = UserDefaults.standard.string(forKey: "cast_crew_button_title"){
                        cell.castandcrew.setTitle(con, for: .normal)
                        cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                        cell.castandcrew.titleLabel?.font = UIFont.genereLabel().withSize(16)
                        cell.castandcrew.titleEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 10, right: 0);
                        
                        
                    }else{
                        cell.castandcrew.setTitle("Cast and Crew", for: .normal)
                        cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                        cell.castandcrew.titleLabel?.font = UIFont.genereLabel().withSize(16)
                        cell.castandcrew.titleEdgeInsets = UIEdgeInsets(top: 5, left: 0, bottom: 10, right: 0);
                        
                    }
                    cell.castandcrew.addTarget(self, action: #selector(EpsisodeDetailsViewController.buttonClicked), for: .touchUpInside)
                }
                else{
                    cell.catcrewStackview.isHidden = true
                    cell.castandcrew.isHidden = true
                   
                }
                
                
//                var gen:String = self.dataAarray[0].genre!
//
//                if gen == "null"
//                {
//                    gen = ""
//                }
                
                self.videoDurations = self.ParentContentList?.videoDetails?.duration ?? ""
              
                self.story = ((self.ParentContentList?.contentDesc!)! as NSString).replacingOccurrences(of: "<br>", with: "")
                
                var view_less = "View less"
                if let con = UserDefaults.standard.string(forKey: "view_less") {
                    view_less = con
                }
                if self.story == ""{
                    cell.descrriptionStackview.isHidden = true
                }else{
                    cell.label.font = UIFont.lblNormal()
                    cell.label.text = self.story
                    cell.descrriptionStackview.isHidden = false
                    
                }
                
            
                
                print(targetName)
                
                
                
                if(targetName == "plusNet") || (targetName == "Monetiser") || (targetName == "Lumiere") || (targetName == "Matas") || (targetName == "Yesflix") || (targetName == "Coolshop")
                {
                    
                    cell.cosmosViewPart.isHidden = true
                    
                   
                }
                    
                else{
                    
                    
                    let defaults = UserDefaults.standard
                    if defaults.string(forKey: "isRatingEnable") == "0"{
                        
                        cell.cosmosViewPart.isHidden = true
                        
                       // cell.ratingInvisibleConstraint.constant = 5
                    }
                        
                    else
                    {
                        
                        cell.cosmosViewPart.isHidden = true
                        let tap = UITapGestureRecognizer(target: self, action: #selector(self.buttonForReview))
                        tap.numberOfTapsRequired = 1
                        cell.cosmosViewPart.isUserInteractionEnabled = true
                        cell.cosmosViewPart.addGestureRecognizer(tap)
                        
//                        if self.rating != "" {
//                            let rating: Double = Double(self.rating!)!
//                            cell.cosmosViewPart.rating = rating
//                        }
//                        else {
//                            let rating: Double = Double(0.0)
//                            cell.cosmosViewPart.rating = rating
//                        }
                        
                        
                        //review button
                        var review:String = ""
                        
                        if (self.showrating) != nil{
                            if self.showrating == 0 {
                                if let con = UserDefaults.standard.string(forKey: "reviews")
                                {
                                    review = String(con + "(" + self.reviews + ")")
                                }else{
                                    review = String("Reviews" + "(" + self.reviews + ")")
                                }
                            }
                            else
                            {
                                if let con = UserDefaults.standard.string(forKey: "add_a_review")
                                {
                                    review = con
                                }else{
                                    review = String("Add a Review")
                                }
                            }
                        }
                        else
                        {
                            if let con = UserDefaults.standard.string(forKey: "add_a_review")
                            {
                                review = con
                            }else{
                                review = String("Add a Review")
                            }
                        }
                        
                    }
                }
            }
            else{

            }
            
           
            return cell
        } else if indexPath.section == 3 {
            
            if (self.viewMoreStatus == 1 && indexPath.row == initialChildToShow) || (self.viewMoreStatus == 2 && self.allTypesAudioChildList.count == indexPath.row){
            
                let cell = UITableViewCell(style: .default, reuseIdentifier: "viewCell")
                cell.backgroundColor = .clear
                cell.selectionStyle = .none
                
                let viewMoreButton = LoadingButton(frame: CGRect(x: 20, y: 5, width: 200, height: 40))
//                viewMoreButton.frame = CGRect(x: 20, y: 5, width: 150, height: 40)
                viewMoreButton.center = CGPoint(x: tableView.bounds.size.width/2, y: 30)
                viewMoreButton.titleLabel?.font = UIFont.btnTitleLabel()
                viewMoreButton.backgroundColor = .clear
                viewMoreButton.buttonTintColor = UIColor.buttonColor()
                
                if (self.allTypesAudioChildList.count == self.contentsTotalCount) && (self.viewMoreStatus == 2) {
                    // After all content loaded
                    viewMoreButton.tag = 2
//                    viewMoreButton.setTitle("Go to Top", for: .normal)
                    viewMoreButton.setImage(UIImage(named: "UpArrow"), with: "Go to Top")
                } else {
                    // Still more contents to load
                    viewMoreButton.tag = 1
                    viewMoreButton.setText(text: "View More")
                }
                
                viewMoreButton.layer.cornerRadius = 5
                viewMoreButton.layer.borderWidth = 1.0
                viewMoreButton.layer.borderColor = UIColor.buttonColor().cgColor
                viewMoreButton.addTarget(self, action: #selector(viewMoreAction(sender:)), for: .touchUpInside)
                cell.contentView.addSubview(viewMoreButton)
                
                return cell
            }
            
            if self.allTypesAudioChildList.count ?? 0 > 0{
                if self.allowedLabel != 2 && (self.allTypesAudioChildList[indexPath.row].isParent == 1 || (self.allTypesAudioChildList[indexPath.row].isParent == 0 && self.allTypesAudioChildList[indexPath.row].contentLevel == 1)) {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "SubparentCell", for: indexPath) as! SubparentCell

                    if ((self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl) == nil || (self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl) == ""){
                        cell.headerImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            cell.headerImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.headerImage.contentMode = .scaleAspectFill
                            cell.headerImage.backgroundColor = UIColor.gray
                            // cell.label.isHidden = false
                            
                        })
                    }else{
                        cell.headerImage.kf.setImage(with: URL(string: self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                            cell.headerImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.headerImage.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                            cell.headerImage.clipsToBounds = true
                        }
                        
                    }
//                    if self.ParentContentList?.childContent?.count ?? 0 == indexPath.row{
//                        cell.separatorView.backgroundColor = UIColor.appbackgroundColor()
//                    }else{
                    cell.separatorView.backgroundColor = UIColor.bottomviewColor()
                   // }
                    cell.label.text = self.allTypesAudioChildList[indexPath.row].contentDesc//self.numberOfSongs
                    cell.showLabel.text = self.allTypesAudioChildList[indexPath.row].contentName
                    return cell
                }else{
                    let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell
                    
                    cell.downloadButton.tag = indexPath.row
                    cell.downloadButton.isHidden = true
                    cell.optionButton.isHidden = true
                    cell.downloadCompleteButton.isHidden = true
                    cell.downloadButton.progressColor = UIColor.buttonColor()
                    cell.downloadButton.outlineColor = UIColor.textColor()
                    cell.downloadButton.progressTextColor = UIColor.buttonColor()
                    cell.downloadButton.downloadImageColor = UIColor.buttonColor()
                    cell.bottomView.isHidden = true
                    cell.downloadButton.progress = 0.0
//                    cell.downloadButton.status = .download
                    cell.downloadButton.downloadImage = UIImage(named: "download")
                    cell.downloadButton.downloadingImage = UIImage(named: "downloading")
                    cell.downloadButton.downloadCompleteImage = UIImage(named: "downloadComplete")
                    cell.downloadButton.showProgress = true
                     cell.downloadButton.delegate = self
                    cell.selectionStyle = .none
                    cell.optionButton.tintColor = .textColor()
                    cell.downloadButton.isHidden = true
                    //            if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
                    //
                    //                cell.downloadButton.isHidden = true
                    //            }
                    
                    //if self.dataAarray.count > 0
                    if self.childList.count > 0
                    {
                        cell.songName.text = self.allTypesAudioChildList[indexPath.row].contentName
                        cell.bottomView.isHidden = false
                        //                for castName in..< self.dataAarray[0].castDetails.count{
                        //
                        //                }
                        //var castNamee = ""
                        if self.childList[0].castDetails?.count ?? 0 > 0{
                            for casts in (self.childList[0].castDetails)! {
                                // for casts in self.dataAarray[0].castDetails! {
                                //castNamee += casts.castName ?? "" + ","
                                if self.castName.count < (self.allTypesAudioChildList[0].castDetails)!.count{
                                    self.castName.append(casts.castName ?? "")
                                }
                            }
                           // cell.ganre.text = self.castName.joined(separator: ", ")
                            // cell.ganre.text = self.dataAarray[0].castDetails?[0].castName
                            if UserDefaults.standard.string(forKey: "isPlayList") == "0" && UserDefaults.standard.integer(forKey: "isQueue") == 0
                            {
                                cell.optionButton.isHidden = true
                            }
                        }
                        if self.allTypesAudioChildList[indexPath.row].contentAssetType == 2
                        {
                            if self.allTypesAudioChildList[indexPath.row].audioDetails?.isOffline == 1{
                                cell.downloadButton.isHidden = false
                                let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
                                let offlineVideoContent = VideoDetailsEntity.fetchData(userId: currentUserId).first(where: {$0.movieStreamUniqueId == self.allTypesAudioChildList[indexPath.row].contentUuid})
                                if offlineVideoContent != nil{
                                    if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
                                        
                                        if let _ = CurrentDownloadEntity.fetchData(with: offlineVideoContent?.movieStreamUniqueId ?? "", parentUuid: "") {
                                            cell.downloadButton.status = .intermediate

                                        } else {
                                            VideoDetailsEntity.deleteData(with: offlineVideoContent?.movieStreamUniqueId ?? "", parentUuid: "")
                                            cell.downloadButton.status = .downloaded
                                        }
                                        
                                    }else{
                                        cell.downloadButton.status = .downloaded
                                    }

                                }else{
                                    cell.downloadButton.progress = 0.0
                                    cell.downloadButton.status = .download
                                }
//                                if let currentContentDownloadStatus = CurrentDownloadEntity.fetchData(with: self.ParentContentList?.contentUuid ?? ""){
//                                    if currentContentDownloadStatus.downloadStatus == DownloadStatus.downloading{
//                                        cell.downloadButton.status = .downloading
//                                        self.downloadButton = cell.downloadButton
//
//                                    }else{
//                                        cell.downloadButton.status = .intermediate
//                                    }
//
//                                }else{
//                                    if let _ = ContentDetailsEntity.fetchData(with: self.ParentContentList?.contentUuid ?? ""){
//
//                                        cell.downloadButton.status = .downloaded
//
//                                    }else{
//                                        cell.downloadButton.progress = 0.0
//                                        cell.downloadButton.status = .download
//                                    }
//                                }
                                cell.downloadButton.movieStreamUniqueId = self.allTypesAudioChildList[indexPath.row].contentUuid
                            }else{
                              
                                    cell.downloadButton.isHidden = true
                            }
                            
                            let tap = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
                            cell.downloadButton.superview?.addGestureRecognizer(tap)
                                                   
 if (self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl) == "" || (self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl) == nil{
                                cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                    
                                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                    cell.images.contentMode = .scaleAspectFill
                                    cell.images.backgroundColor = UIColor.gray
                                    // cell.label.isHidden = false
                                    
                                })
                            }else{
                                cell.images.kf.setImage(with: URL(string: self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                    cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                                    cell.images.clipsToBounds = true
                                }
                                
                            }
                            
                        }
                        
                    }
                    else
                    {
                        //
                    }
                    if self.childList.count > 0{
                      
                         if (((self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl) == nil) || (self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl) == ""){
                            cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = .scaleAspectFill
                                cell.images.backgroundColor = UIColor.gray
                                // cell.label.isHidden = false
                                
                            })
                        }else{
                            cell.images.kf.setImage(with: URL(string: self.allTypesAudioChildList[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                                cell.images.clipsToBounds = true
                            }
                            
                        }
                    }
                    let str = cell.songName.text ?? ""
                    cell.songName.text = str
                    
                    return cell
                }
            }else{
                
                    let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell
                    
                    cell.downloadButton.tag = indexPath.row
                    cell.downloadButton.isHidden = true
                    cell.optionButton.isHidden = true
                    cell.downloadCompleteButton.isHidden = true
                    cell.downloadButton.progressColor = UIColor.buttonColor()
                    cell.downloadButton.outlineColor = UIColor.textColor()
                    cell.downloadButton.progressTextColor = UIColor.buttonColor()
                    cell.downloadButton.downloadImageColor = UIColor.buttonColor()
                    cell.bottomView.isHidden = true
                    cell.downloadButton.progress = 0.0
                
                    
                    cell.downloadButton.downloadImage = UIImage(named: "download")
                    cell.downloadButton.downloadingImage = UIImage(named: "downloading")
                    cell.downloadButton.downloadCompleteImage = UIImage(named: "downloadComplete")
                    cell.downloadButton.showProgress = true
                     cell.downloadButton.delegate = self
                    cell.selectionStyle = .none
                    cell.optionButton.tintColor = .textColor()
                    cell.downloadButton.isHidden = true
                   
                if self.ParentContentList != nil
                    {
                        cell.songName.text = self.ParentContentList?.contentName
                        cell.bottomView.isHidden = false
                        
                        if self.ParentContentList?.castDetails?.count ?? 0 > 0{
                            for casts in (self.ParentContentList?.castDetails)! {
                                // for casts in self.dataAarray[0].castDetails! {
                                //castNamee += casts.castName ?? "" + ","
                                if self.castName.count < (self.ParentContentList?.castDetails)!.count{
                                    self.castName.append(casts.castName ?? "")
                                }
                            }
                           // cell.ganre.text = self.castName.joined(separator: ", ")
                            // cell.ganre.text = self.dataAarray[0].castDetails?[0].castName
                            if UserDefaults.standard.string(forKey: "isPlayList") == "0" && UserDefaults.standard.integer(forKey: "isQueue") == 0
                            {
                                cell.optionButton.isHidden = true
                            }
                        }
                        if self.ParentContentList?.contentAssetType == 2
                        {
                       
                     if (self.ParentContentList?.posters?.mobileApps?[0].fileUrl) == ""{
                                cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                    
                                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                    cell.images.contentMode = .scaleAspectFill
                                    cell.images.backgroundColor = UIColor.gray
                                    // cell.label.isHidden = false
                                    
                                })
                     } else if self.ParentContentList?.posters?.mobileApps != nil{
                                cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                    
                                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                    cell.images.contentMode = .scaleAspectFill
                                    cell.images.backgroundColor = UIColor.gray
                            })
                            }
                     else{
                                cell.images.kf.setImage(with: URL(string: self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                    cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                                    cell.images.clipsToBounds = true
                                }
                                
                            }
                            
                        }
                        
                    }
                    else
                    {
                        //
                    }
                    if self.ParentContentList != nil{
                        
                         if (self.ParentContentList?.posters?.mobileApps?[0].fileUrl) == ""{
                            cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = .scaleAspectFill
                                cell.images.backgroundColor = UIColor.gray
                                // cell.label.isHidden = false
                                
                            })
                         } else if self.ParentContentList?.posters?.mobileApps != nil{
                            cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = .scaleAspectFill
                                cell.images.backgroundColor = UIColor.gray
                        })
                        }
                         else{
                            cell.images.kf.setImage(with: URL(string: self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                                cell.images.clipsToBounds = true
                            }
                            
                        }
                    }
                    let str = cell.songName.text ?? ""
                    cell.songName.text = str
                   
                    return cell
                }
            
            
        }
        else if indexPath.section == 4{
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell

            cell.downloadButton.tag = indexPath.row
            cell.downloadButton.isHidden = true
            cell.optionButton.isHidden = true
            cell.downloadCompleteButton.isHidden = true
            cell.downloadButton.progressColor = UIColor.buttonColor()
            cell.downloadButton.outlineColor = UIColor.textColor()
            cell.downloadButton.progressTextColor = UIColor.buttonColor()
            cell.downloadButton.downloadImageColor = UIColor.buttonColor()
            cell.bottomView.isHidden = false
            cell.downloadButton.progress = 0.0
            
            cell.downloadButton.downloadImage = UIImage(named: "download")
            cell.downloadButton.downloadingImage = UIImage(named: "downloading")
            cell.downloadButton.downloadCompleteImage = UIImage(named: "downloadComplete")
            cell.downloadButton.showProgress = true
            cell.downloadButton.delegate = self
            cell.selectionStyle = .none
            cell.optionButton.tintColor = .textColor()
           // cell.downloadButton.isHidden = true
//            if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
//
//                cell.downloadButton.isHidden = true
//            }

            //if self.dataAarray.count > 0
            //=========
            if self.ParentContentList != nil
                {
                    cell.songName.text = self.ParentContentList?.contentName
                    cell.bottomView.isHidden = false
                    
                    if self.ParentContentList?.castDetails?.count ?? 0 > 0{
                        for casts in (self.ParentContentList?.castDetails)! {
                            // for casts in self.dataAarray[0].castDetails! {
                            //castNamee += casts.castName ?? "" + ","
                            if self.castName.count < (self.ParentContentList?.castDetails)!.count{
                                self.castName.append(casts.castName ?? "")
                            }
                        }
                       // cell.ganre.text = self.castName.joined(separator: ", ")
                        // cell.ganre.text = self.dataAarray[0].castDetails?[0].castName
                        if UserDefaults.standard.string(forKey: "isPlayList") == "0" && UserDefaults.standard.integer(forKey: "isQueue") == 0
                        {
                            cell.optionButton.isHidden = true
                        }
                    }
                    if self.ParentContentList?.contentAssetType == 2
                    {
                        
                        if self.ParentContentList?.audioDetails?.isOffline == 1{
                            cell.downloadButton.isHidden = false
                            self.movie_stream_id = self.ParentContentList?.contentUuid ?? ""
                            
                            if let currentContentDownloadStatus = CurrentDownloadEntity.fetchData(with: self.ParentContentList?.contentUuid ?? "", parentUuid: ""){
                                if currentContentDownloadStatus.downloadStatus == DownloadStatus.downloading{
                                    cell.downloadButton.status = .downloading
                                    self.downloadButton = cell.downloadButton
                                    
                                }else{
                                    cell.downloadButton.status = .intermediate
                                }
                                
                            }else{
//                                if let _ = CoreDataHelper.fetchModelsForUniqueId(with: self.ParentContentList?.contentUuid ?? ""){
//                                    
//                                    cell.downloadButton.status = .downloaded
//                                    
//                                }else{
//                                    cell.downloadButton.progress = 0.0
//                                    cell.downloadButton.status = .download
//                                }
                            }
                            cell.downloadButton.movieStreamUniqueId = self.ParentContentList?.contentUuid

                        }else{
                            cell.downloadButton.isHidden = true
                        }
                        
                        
                        if (self.ParentContentList?.posters?.mobileApps?[0].fileUrl) == "" || (self.ParentContentList?.posters?.mobileApps?[0].fileUrl) == nil{
                            cell.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                                
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = .scaleAspectFill
                                cell.images.backgroundColor = UIColor.gray
                                // cell.label.isHidden = false
                                
                            })
                        }
                        else{
                            cell.images.kf.setImage(with: URL(string: self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                                cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                                cell.images.clipsToBounds = true
                            }
                            
                        }
                        
                    }
                    
                }
            
            let str = cell.songName.text ?? ""
            let nsString = str as NSString
            let length = UIDevice.current.deviceType == .iPad ? 50 : 20
           
            if nsString.length >= length
            {
                cell.songName.text = nsString.substring(with: NSRange(location: 0, length: nsString.length > length ? length : nsString.length))
                cell.songName.text = (cell.songName.text ?? "") + "..."
            }
            else{
                cell.songName.text = str
            }
            return cell
        }
        else if indexPath.section == 5{
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell", for: indexPath) as! FooterCell
            let nibName = UINib(nibName: "FourthCell", bundle:nil)
            cell.myCollectionView.register(nibName, forCellWithReuseIdentifier: "FourthCell")
            cell.myCollectionView.tag = 100
            cell.selectionStyle = .none

            cell.myCollectionView.dataSource = self
            cell.myCollectionView.delegate = self
            DispatchQueue.main.async {
                cell.myCollectionView.reloadData()
            }
    
            return cell
        }

        return cell!
    }
    
    @objc func handleTap(_ sender: UITapGestureRecognizer) {
        print("tap")
    }
//    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
////        if self.willAutoLoadEnabled && self.viewMoreButtonStatus != 2{
////            if(indexPath.row == self.episodeDetailsArray.count - 1){
////                if(self.episodeDetailsArray.count < self.itemCount) {
////
////                    offset += 1
////                    self.episodeDetails()
////                }
////            }
////        }
//
//    }
    
    @objc func viewAllButtonFunc(_ sender: UIButton)
    {
        if self.viewMoreButtonStatus == 2{
            let indexPath = IndexPath(row: 0, section: 0)//4
            tableView.scrollToRow(at: indexPath, at: .top, animated: true)
        }
        else if self.viewMoreButtonStatus == 1{
           // offset += 1
            offset = 0
            self.limitNo = self.itemCount
            self.willAutoLoadEnabled = false
            offset = 0
            self.limitNo = self.itemCount
            DispatchQueue.main.async {
                self.activityIndicator.startAnimating()
            }
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 25))
        headerView.addSubview(headerLabel)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  nil, topConstant: 0, leftConstant: 4, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        headerView.backgroundColor = UIColor.appbackgroundColor()
        headerLabel.font = UIFont.lblHeader().withSize(17)
        
//        if section == 3 && (self.ParentContentList?.childContent?.count) ?? 0 > 0 {
//            if (self.ParentContentList?.childContent?[0].contentAssetType) == 2{
//                headerLabel.accessibilityIdentifier = "tracks"
//                headerLabel.text = " " + (UserDefaults.standard.string(forKey: "tracks") ?? "Tracks")
//            }
//
//         }
        if (section == 3) && (self.ParentContentList?.childContent?.count) ?? 0 > 0 {
            
            if self.ParentContentList?.contentLevel == 0{
                let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
                if let levelConfigData = levelConfigCacheData  {
                    do {
                      
                        
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                        
                       
                        self.levelConfigHeading = levelConfigData.data?.contentSettings
                        for i in 0..<(self.levelConfigHeading?.levelStructures!.count)!{
                            let levelStructures = self.levelConfigHeading?.levelStructures![i]
                            for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                                let level = levelStructures?.levelStructureDetail?[j].level
                                if level == 1 && self.ParentContentList?.structureUuid == levelStructures?.structureUuid{
                                    print("level number ::\(levelStructures?.levelStructureDetail?[j].levelName)")
                                    headerLabel.text = " " + (levelStructures?.levelStructureDetail?[j].levelName)!
                                    levelName = (levelStructures?.levelStructureDetail?[j].levelName)!
                                }else{
                                    //headerLabel.text = " " +  "Season"
                                }
                            }
                            
//                            if level == 1{
//                                // let hh = levelConfigHeading?.levelConfigDtos?[i].levelName
//                                print("level number ::\(levelConfigHeading?.levelConfiguration?.levelConfigDtos?[i].levelName)")
//
//                                headerLabel.text = " " + (levelConfigHeading?.levelConfiguration?.levelConfigDtos?[i].levelName)!
//                                levelName = (levelConfigHeading?.levelConfiguration?.levelConfigDtos?[i].levelName)!
//                            }else{
//                                //headerLabel.text = " " +  "Season"
//                            }
                        }
                        
                    } catch let myJSONError {
                        print(myJSONError)
                    }
                }
                // headerLabel.text = " " +  "Season"
            }
            else if self.ParentContentList?.contentLevel == 1{
                let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
                if let levelConfigData = levelConfigCacheData  {
                    do {
                        //                let featureContentCacheJson =  try JSONSerialization.jsonObject(with: featureContentCacheData!, options: .allowFragments)// first of all convert json to the data
                        //                print("featureContentCacheJson :::::: \(featureContentCacheJson)")
                        
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                        
                        // self.isCacheDataShowing = true
                        //self.reloadingContentDetails(contentDetailsOutput: contentDetailsData)
                        self.levelConfigHeading = levelConfigData.data?.contentSettings
                        for i in 0..<(self.levelConfigHeading?.levelStructures!.count)!{
                            let levelStructures = self.levelConfigHeading?.levelStructures![i]
                            for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                                let level = levelStructures?.levelStructureDetail?[j].level
                                if level == 2 && self.ParentContentList?.structureUuid == levelStructures?.structureUuid{
                                    print("level number ::\(levelStructures?.levelStructureDetail?[j].levelName)")
                                    headerLabel.text = " " + (levelStructures?.levelStructureDetail?[j].levelName)!
                                    levelName = (levelStructures?.levelStructureDetail?[j].levelName)!
                                }else{
                                    //headerLabel.text = " " +  "Season"
                                }
                            }
//                            if level == 2{
//                                // let hh = levelConfigHeading?.levelConfigDtos?[i].levelName
//                                print("level number ::\(levelConfigHeading?.levelConfiguration?.levelConfigDtos?[i].levelName)")
//                                headerLabel.text = " " + (levelConfigHeading?.levelConfiguration?.levelConfigDtos?[i].levelName)!
//                                levelName = (levelConfigHeading?.levelConfiguration?.levelConfigDtos?[i].levelName)!
//                            }else{
//                                // headerLabel.text = " " +  "Season"
//                            }
                        }
                        
                    } catch let myJSONError {
                        print(myJSONError)
                    }
                }
            }else {
                //  headerLabel.text = " " +  "Season"
            }
            
            //episodes
        }
        if section == 5 && relatedcontent_array_Vod.count > 0
        {
            headerLabel.accessibilityIdentifier = "related_content"
            headerLabel.text = UserDefaults.standard.string(forKey: "related_movies") ?? "Related Content(s)"
        }

        return headerView
    }
   
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 3, left: 0, bottom: 3, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 3.0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6.0
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        var width:CGFloat!
        var height:CGFloat!
        
        if collectionView.tag == 100{
            if self.isPotrait_vod{
                width = 120
                height = 164
            }
            else{
                width = 170
                height = 95
            }
        }
        
        return self.cellSizeRelatedContent
        
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell: FourthCell = collectionView.dequeueReusableCell(withReuseIdentifier: "FourthCell", for: indexPath) as! FourthCell
        cell.label.isHidden = true
        cell.label.text = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentName ?? ""

        if collectionView.tag == 100 {
            cell.accessibilityIdentifier = ""
            cell.viewAllView.isHidden = true
            cell.playIconOnCell.isHidden = true
            cell.label.text = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentName
            
            if (self.relatedcontent_array_Vod.count > numOfRelatedContentToShow) && (indexPath.item == numOfRelatedContentToShow-1){
                cell.accessibilityIdentifier = "View_all_rc_audio"
                cell.viewAllView.isHidden = false
                cell.viewAllView.backgroundColor = UIColor.gray
                cell.viewAllView.layer.cornerRadius = self.appd.cornerRadius
                cell.viewAllView.layer.masksToBounds = true
                cell.viewAllView.clipsToBounds = true
                
                cell.viewAllLabel.textColor = UIColor.white
                cell.viewAllLabel.font = .btnTitleLabel()
                cell.playIconOnCell.isHidden = true
            } else {
                cell.accessibilityIdentifier = ""
                cell.viewAllView.isHidden = true
                
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid != nil {
                    cell.playIconOnCell.isHidden = true
                } else {
                    cell.playIconOnCell.isHidden = true
                }
                
                if let _ = self.relatedcontent_array_Vod[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl {
                    
                    if self.relatedcontent_array_Vod[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl != ""
                    {
                        cell.image.kf.setImage(with: URL(string:(relatedcontent_array_Vod[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl!)!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            if let error = error {
                                
                                print("Error: \(error)")
                                cell.image.backgroundColor = UIColor.gray
                                cell.label.isHidden = false
                            }else  if image == nil {
                                
                                cell.image.backgroundColor = UIColor.gray
                                cell.label.isHidden = false
                                
                            } else {
                                cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                cell.image.contentMode = .scaleAspectFit
                                cell.image.clipsToBounds = true
                                //                    cell.image.layer.cornerRadius = self.appD.cornerRadius
                                cell.image.contentMode = .scaleAspectFill
                                cell.image.clipsToBounds = true
                                cell.image.backgroundColor = UIColor.clear
                            }
                        })
                    } else {
                        
                        cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.image.contentMode = .scaleAspectFill
                            cell.image.clipsToBounds = true
                            cell.image.backgroundColor = UIColor.gray
                            cell.label.isHidden = false
                            
                        })
                    }
                } else {
                    cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        cell.image.contentMode = .scaleAspectFill
                        cell.image.clipsToBounds = true
                        cell.image.backgroundColor = UIColor.gray
                        cell.label.isHidden = false
                        
                    })
                }
            }

        } else {
            
            cell.accessibilityIdentifier = ""
            cell.viewAllView.isHidden = true
            if (self.relatedcontent_array_Aod[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl!.contains("/no-image."))! {
                
                cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.image.contentMode = .scaleAspectFit
                    cell.image.backgroundColor = UIColor.gray
                    cell.label.isHidden = false
                })
                
            }else{
                
                cell.image.kf.setImage(with: URL(string:(relatedcontent_array_Aod[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl!)!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.image.contentMode = .scaleAspectFit
                    //                    cell.image.layer.cornerRadius = self.appd.cornerRadius
                    cell.image.contentMode = .scaleAspectFit
                    cell.image.clipsToBounds = true
                    cell.image.backgroundColor = UIColor.clear
                    
                })
            }
        }
        
        let allowedLabel = getContentLevel(structureUuid: self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? "")
        
        if (self.relatedcontent_array_Vod.count > numOfRelatedContentToShow) && (indexPath.item == numOfRelatedContentToShow-1) {
            cell.playIconOnCell.isHidden = true
        }
        
        else if allowedLabel == 3 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2 {
            if (self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 2) && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid != nil {
                cell.playIconOnCell.isHidden = false
            } else {
                cell.playIconOnCell.isHidden = true
            }
        }
        else if allowedLabel == 2 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2 {
            if self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid != nil{
                cell.playIconOnCell.isHidden = false
            } else {
                cell.playIconOnCell.isHidden = true
            }
        }
        else{
            cell.playIconOnCell.isHidden = true
        }
        
        /*
        if self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid != nil && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2{
            cell.playIconOnCell.isHidden = false
        } else {
            cell.playIconOnCell.isHidden = true
        }
        */
        
        return cell
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.appd.multipartUUIDDict.removeAll()
        if collectionView.tag == 100{
            let cell = collectionView.cellForItem(at: indexPath)
            if cell?.accessibilityIdentifier == "View_all_rc_audio" {
                //navigate to viewall page
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
                destination.permalink = self.ParentContentList?.contentUuid ?? ""
                destination.call = "4"
                destination.titleName = "Related Content(s)"
                destination.relatedContentList = self.relatedcontent_array_Vod
                destination.muvi_uniq_id = self.muvi_uniq_id
                self.appd.loginPlay = false
                let navBar = ActionBarNavController(rootViewController: destination)
                navBar.modalPresentationStyle = .fullScreen
                self.present(navBar, animated: false)
                return
            }
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            if self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid != nil {
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2{
                    
                    let allowedLabel = getContentLevel(structureUuid: self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? "")

                    //Parent content do not have child content
                    if allowedLabel == 3 {
                        if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel != 2 {
                            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                            destination.Isparent = self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent ?? 0
                            destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                            destination.ParentContentListForDownload = self.ParentContentList
                            destination.posterurl = self.relatedcontent_array_Vod[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl ?? ""
                            destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                            destination.name = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentName ?? ""
                            // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                            self.appd.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                            self.navigationController?.pushViewController(destination, animated: false)
                            return
                        }
                    }
                    
                    //Play Direct
                    //self.appd.content_uniq_id = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    self.playEndLevelChild(content: self.relatedcontent_array_Vod[indexPath.item].contentList[0])
                }else{
               
                let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 2 {
                    self.appd.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid
                    self.appd.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid
                    self.appd.multipartUUIDDict[2] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                    self.appd.selectedStructureUUID = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                    destination?.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                    destination?.Isparent = "1"
                }
                    
                let navbar = ActionBarNavController(rootViewController: destination!)
                navbar.modalPresentationStyle = .fullScreen
                self.present(navbar, animated: false, completion: nil)
                }
               // self.playEndLevelChild(content: self.relatedcontent_array_Vod[indexPath.item].contentList[0])
            }
            else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 && relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0{
                
                if relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2 {
                    let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                    // destination.myPlayListvalueChecked = "true"
                    destination.list_id = ""//self.allPlayList[indexPath.row].list_id
                    destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    destination.content_types_id = ""
                    destination.posterurl = ""//self.posterUrl
                    destination.episodePosterUrl = ""//self.allPlayList[indexPath.row].playlist_poster
                    destination.name = self.name
                    destination.genre = ""//self.genre
                    
                    //--Anu
                    if self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid != self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid {
                        self.appd.selectedStructureUUID = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                        destination.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                        destination.Isparent = 1
                        self.appd.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid
                    }
                    
                    self.navigationController?.pushViewController(destination, animated: false)
                }
                else {
                    let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                    destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    self.navigationController?.pushViewController(destination!, animated: true)
                }
            }else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2 {
                let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                // destination.myPlayListvalueChecked = "true"
                destination.list_id = ""//self.allPlayList[indexPath.row].list_id
                destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                destination.content_types_id = ""
                destination.posterurl = ""//self.posterUrl
                destination.episodePosterUrl = ""//self.allPlayList[indexPath.row].playlist_poster
                destination.name = self.name
                destination.genre = ""//self.genre
                
                //--Anu
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid != self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid {
                    self.appd.selectedStructureUUID = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                    destination.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                    destination.Isparent = 1
                    self.appd.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid
                }
                
                self.navigationController?.pushViewController(destination, animated: false)
            }else{
                let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                destination?.parentContentName = self.parentContentName
                
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 {
                    self.appd.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    self.appd.selectedStructureUUID = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                    destination?.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid
                }
                
                self.navigationController?.pushViewController(destination!, animated: false)
            }
        }else if collectionView.tag == 101{
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            
            destination.list_id = ""
            
            destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
            destination.content_types_id = ""
            
            destination.posterurl = ""
            
            destination.episodePosterUrl = ""
            
            destination.name = self.name
            destination.genre = ""
            
            self.navigationController?.pushViewController(destination, animated: false)
        }
    }
    
    func playEndLevelChild(content: ContentList) {
        //--Anu
        if content.rootParentUuid != content.contentUuid {
            if content.contentLevel == 1 {
                self.appd.selectedStructureUUID = content.structureUuid ?? ""
                self.structureUuid = content.structureUuid ?? ""
                self.Isparent = 1
                self.appd.multipartUUIDDict[0] = content.rootParentUuid
                self.appd.multipartUUIDDict[1] = content.contentUuid
            }
            else if content.contentLevel == 2 {
                self.appd.selectedStructureUUID = content.structureUuid ?? ""
                self.structureUuid = content.structureUuid ?? ""
                self.Isparent = 1
                self.appd.multipartUUIDDict[0] = content.rootParentUuid
                self.appd.multipartUUIDDict[1] = content.contentParentUuid
                self.appd.multipartUUIDDict[2] = content.contentUuid
            }
        }
        
        self.movie_stream_id = content.contentUuid ?? ""
        self.muvi_uniq_id = content.contentUuid ?? ""
        
        self.content_types_id = String(describing: content.contentAssetType)
        
        self.appd.content_uniq_id = content.contentUuid ?? ""
        let contentUuid = content.contentUuid ?? ""
        self.endLevelChildName = content.contentName ?? ""
        self.endLevelChildPoster = content.posters?.mobileApps?[0].fileUrl ?? ""
        if content.banners?.mobileApps?[0].fileUrl == ""{
            self.endLevelChildbanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
        }else{
            self.endLevelChildbanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        }
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid ?? "")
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
                self.checkPPVSubscriptionForEndChild(contentUuid: contentUuid)
                return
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
    func checkPPVSubscriptionForEndChild(contentUuid: String) {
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
           
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                   // isAuthorized = true
                    if isAuthorized == 1{
                        self.getVideoDetailsForEndChild("", contentUuid)
                    }else{
                        self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code: 0)
                        self.isForEndChild = (true, contentUuid)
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
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
            }
        }
    }
    
    func playRelatedContentAudio(audioData: AudioPlayerModel) {
        
        self.appd.currentQueue.removeAll()
        
        let currentSong = QueueModel(name: self.endLevelChildName, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "", posterUrl: self.endLevelChildPoster, bannerUrl: self.endLevelChildbanner, content_types_id: "2", cast: "", 0, isLive: 0)
        //        let currentSong = QueueModel(name: self.ParentContentList?.childContent?[0].contentName ?? "", permalink: self.ParentContentList?.childContent?[0].contentUuid ?? "", movieStreamID: self.ParentContentList?.childContent?[0].contentUuid ?? "", movieStreamUniqID: self.ParentContentList?.childContent?[0].contentUuid ?? "", uniq_id: self.ParentContentList?.childContent?[0].contentUuid ?? "", posterUrl: self.ParentContentList?.childContent?[0].posters?.website?[0].fileUrl ?? "",content_types_id: "2",cast: self.castName.joined(separator: ", "))
        self.appd.currentQueue.append(currentSong)
        
        self.appd.content_uniq_id = audioData.contentUniqID ?? ""
        self.appd.stream_uniq_id = audioData.contentUniqID ?? ""
        
        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
        
        self.subView.isHidden = false
//        self.audioMiniheight.constant = 60
        self.tableViewButtomConstraint.constant = 60
        
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        initialViewcontroller.posterUrl = self.endLevelChildPoster
        //initialViewcontroller.b = self.endLevelChildbanner
        initialViewcontroller.name = self.endLevelChildName
        initialViewcontroller.genre = self.appd.genre
        initialViewcontroller.structureUuid = self.structureUuid
        
        self.appd.nameAudioPlaerPage = self.endLevelChildName
        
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
    
    open func getVideoDetailsForEndChild(_ muvi_uniq_id:String, _ contentUuid: String)
    {
        if self.isInternetAvailable {
            ApiGateway.shared.getVideoMediaDetails(contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    //Close video player before audio player plays
                    if self.appd.pictureInPictureController != nil {
                        if self.appd.pictureInPictureController.isPictureInPictureActive {
                            self.appd.stopPIP = true
                            self.appd.pictureInPictureController.stopPictureInPicture()
                        }
                    }
                    if output.data?.mediaDetails?.contentAssetType == 2{
                        
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        
                        audioModel?.contentUniqID = contentUuid
                        
                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    }else {
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = contentUuid
                        
                        self.videoData = contentData
                        //                        self.videoData?.duration = self.videoDurations ?? "00:00"
                        self.videoData?.duration = output.data?.mediaDetails?.audioDetails?.duration ?? "00:00"
                        //self.videoData = contentData
                        self.appd.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appd.chromeCast_title = self.endLevelChildName ?? ""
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
                            playerData?.parentContentName = self.endLevelChildName
                            playerData?.childContentName = self.endLevelChildName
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
    
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        
        if self.appd.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            
            let playerViewController = MuviPlayerViewController.shared
            playerViewController.muviPlayerData = data
            playerViewController.isComingFromOffline = false

            /// Watermark
            //            if UserDefaults.standard.string(forKey: "water_mark_status") == "1" {
            //                playerViewController.muviPlayerData?.waterMark = WaterMarkModel(status: 1, email: 1, ip: 1, date: 1)
            //            }
            
//            playerViewController.code = self.PPVData?.code ?? 0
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
    
    //follow buttonclicked
    @objc func followButtonClicked(_ sender: UIButton){
        self.folowStatusChange(sender: sender)
    }
    /// This function is called when follow button clicked.
    @objc func folowStatusChange(sender:UIButton)
    {
        
        let defaults = UserDefaults.standard
        if let name = defaults.string(forKey: "Keylogin") {
            var apiName = ""
            self.isFollowStatus = UserDefaults.standard.integer(forKey: "FollowStatusForMultiPart\(self.id ?? "")")
            if self.isFollowStatus == 0{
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
            
            // self.activityIndicator.startAnimating()
            self.objectAPI.getFollowstatus(["authToken": self.appd.authToken,"follow_type": "3", "user_id":UserDefaults.standard.string(forKey: "id") ?? "","unique_id": self.id], url: self.appd.appBaseUrl + apiName ){ (succeeded: Bool, code: Int) -> () in
                
                
//                DispatchQueue.main.async(execute: { () -> Void in
                    
                    ////UIApplication.shared.endIgnoringInteractionEvents()
                    
                    // self.activityIndicator.stopAnimating()
                    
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
                        DispatchQueue.main.async {
                            self.activityIndicator.stopAnimating()
                        }
                        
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
                            
                            self.inColor = true
                            self.favForColorToast = true
                            self.isFollowStatus = 1
                            UserDefaults.standard.set(self.isFollowStatus, forKey: "FollowStatusForMultiPart\(self.id ?? "")")
                            
                            
                        }
                        else{
                            
                            self.inColor = false
                            
                            
                            
                            
                            self.isFollowStatus = 0
                            UserDefaults.standard.set(self.isFollowStatus, forKey: "FollowStatusForMultiPart\(self.id ?? "")")
                            
                        }
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "FollowList"), object: nil)
                        self.tableView.reloadRows(at: [IndexPath(row: 0, section: 1)], with: .none)
                        self.tableView.layoutIfNeeded()
                        
                    }
//                })
                
            }
        }
        else{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
          
            destination.mainPageComing = "FromMultipartAudio"
//            destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
//            destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
//            destination.isPPV = self.dataAarray[0].isPPV
//            destination.isADV = self.dataAarray[0].isADV
//            destination.freecontent = self.dataAarray[0].freecontent
//            destination.poster = self.dataAarray[0].poster
//            destination.genre = self.dataAarray[0].genre
//            destination.name = self.dataAarray[0].name
//            destination.story = self.dataAarray[0].story
//            destination.date = self.dataAarray[0].release_date
//            destination.duration = self.dataAarray[0].video_duration
//
//            destination.rating = self.dataAarray[0].rating
//            destination.review = self.dataAarray[0].reviews
//            destination.showrating = self.showrating
            
            
            self.isFollowStatus = 0
            self.isFollowCheckLogin = "true"
            UserDefaults.standard.set(self.isFollowStatus, forKey: "FollowStatusForMultiPart\(self.id ?? "")")
            destination.season_id = "0"
            
            
            let navigationController = UINavigationController(rootViewController: destination)
             navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
            
        }
    }
    //review button
    @objc func buttonForReview()
    {
        let defa = UserDefaults.standard
        defa.setValue("true", forKey: "casrTrue")
        defa.synchronize()

        //review button
        //        let defaults = UserDefaults.standard
        //        if let name = defaults.string(forKey: "Keylogin"){

        let storyBoard = UIStoryboard(name: "Main", bundle: nil)

        let destination = storyBoard.instantiateViewController(withIdentifier: "ReviewsViewController") as? ReviewsViewController
        destination?.id = self.id
        destination?.showrating = self.showrating

        let navigationController = UINavigationController(rootViewController: destination!)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: false, completion: nil)
        
    }
    
    //button click for cast and crew
    @objc func buttonClicked()
    {
        let defa = UserDefaults.standard
        defa.setValue("true", forKey: "casrTrue")
        defa.synchronize()
                
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destination = storyboard.instantiateViewController(withIdentifier: "CastViewController") as! CastViewController
        
       // destination.permalink = self.dataAarray[0].contentUuid
//        destination.muvi_uniq_id = self.dataAarray[0].contentUuid
//        destination.rating = self.rating
//        destination.reviews = self.reviews
        destination.castData = self.ParentContentList?.castDetails?.map({ return
                          CastViewModel(castModel: $0)
                      }) ?? [CastViewModel]()
       // destination.showrating = self.showrating
        
//        let navigationController = ActionBarNavController(rootViewController: destination)
//          navigationController.modalPresentationStyle = .fullScreen
//        self.present(navigationController, animated: false, completion: nil)
        self.navigationController?.pushViewController(destination, animated: true)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath.section{
        case 0:
           return UITableView.automaticDimension
          
        case 1 :
            if self.ParentContentList?.childContent?.count ?? 0 > 0 {
               
                if self.ParentContentList?.childContent?[0].contentAssetType == 2{
                    return UITableView.automaticDimension
                }else{
                    return 0
                }

            }else{
                return UITableView.automaticDimension

            }
           
        case 2:
            if self.ParentContentList?.contentDesc == ""{
                return 0
            }else{
                return UITableView.automaticDimension
            }
        case 3:
            
            if (self.viewMoreStatus == 1 && indexPath.row == initialChildToShow) || (self.viewMoreStatus == 2 && self.allTypesAudioChildList.count == indexPath.row){
                return 60
            }
            
            if self.allTypesAudioChildList.count == indexPath.row {
                return 60
            }
            
            if self.allTypesAudioChildList.count > 0{
                if self.allowedLabel != 2 && (self.allTypesAudioChildList[indexPath.row].isParent == 1 || (self.allTypesAudioChildList[indexPath.row].isParent == 0 && self.allTypesAudioChildList[indexPath.row].contentLevel == 1)){
                    if self.isPotraitSubparent == true{
                        return 160
                    }else{
                        return 120
                    }
                }else if self.allTypesAudioChildList[indexPath.row].isParent == 0, self.allTypesAudioChildList[indexPath.row].audioDetails?.fileUrl != nil{
                    return 80
                }else{
                    return 0
                }
            }else{
                return 80
            }
            
        case 4:
            return 0
        case 5:
            if self.relatedcontent_array_Vod.count == 0{
                return 0
            } else {
                return cellSizeRelatedContent.height + 6
            }
            if let sizeTxt = UserDefaults.standard.object(forKey: "CellSize_vod") as? String{
                if sizeTxt == "Potrait"{
                    return (self.relatedcontent_array_Vod.count == indexPath.row) ? 140 : 200//(CGFloat(130 * self.mainContentEpisode.count + 60))//(130 * 4 + 60)
                }
                else{
                    return (self.relatedcontent_array_Vod.count == indexPath.row) ? 164 : 100.5//(CGFloat(130 * self.mainContentEpisode.count + 60))//(130 * 4 + 60)
                }
            }
            else{
                return 0
            }

        default:
            return 0
            
        }
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {

        if section == 3{
            if (self.ParentContentList?.childContent?.count ?? 0 > 0){
                
                return (self.ParentContentList?.childContent?[0].contentAssetType == 2) ? 25 : 0
            }
            else{
                return 0
            }
        } else if section == 5{

            if relatedcontent_array_Vod.count > 0 {
                return 44
            }
            return 0
        }
        return 0.0
//
   }
    var numOfRelatedContentToShow = 0
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 100{
            let rcListCount =  self.relatedcontent_array_Vod.count ?? 0
            print("------- init rcListCount", rcListCount)
            if rcListCount > 0 {
                if self.cellSizeRelatedContent.width > cellSizeRelatedContent.height {
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        if rcListCount >= 3{
                            numOfRelatedContentToShow = 3
                            return 3
                        } else {
                            numOfRelatedContentToShow = rcListCount
                            return rcListCount
                        }
                        
                    } else {
                        if rcListCount > 2{
                            numOfRelatedContentToShow = 2
                            return 2
                        } else {
                            numOfRelatedContentToShow = rcListCount
                            return rcListCount
                        }
                    }
                } else {
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        if rcListCount >= 5{
                            numOfRelatedContentToShow = 5
                            return 5
                        } else {
                            numOfRelatedContentToShow = rcListCount
                            return rcListCount
                        }
                        
                    } else {
                        if rcListCount > 3{
                            numOfRelatedContentToShow = 3
                            return 3
                        } else {
                            numOfRelatedContentToShow = rcListCount
                            return rcListCount
                        }
                    }
                }
            }

//            return relatedcontent_array_Vod.count
        }
        //        }else if collectionView.tag == 101{
        //            return relatedcontent_array_Aod.count
        //        }
        return 0
        
    }
    var selectedIndexPath:Int! = 0
    var addIndex:Int = 0
    @objc func callAddToQueueEpisodeDetailsSingleVCFunc(_ notification:NSNotification)
    {
        let indexPath:Int = notification.object as? Int ?? 0
        let def = UserDefaults.standard
        def.setValue("false", forKey: "comingNow")
        def.synchronize()
        if self.dataAarray.count > 0
        {
            print("Content Types id: \(String(describing: self.dataAarray[0].contentAssetType))")
            
            if self.dataAarray[0].contentAssetType == 2
            {
                if self.appd.currentQueue.count > 0
                {
                    let currentSong = QueueModel(name: self.dataAarray[0].contentName ?? "", permalink: self.dataAarray[0].contentPermalink ?? "", movieStreamID: self.dataAarray[0].contentUuid ?? "", movieStreamUniqID: self.dataAarray[0].contentUuid ?? "", uniq_id: self.dataAarray[0].contentUuid ?? "",posterUrl: self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: self.dataAarray[0].banners?.mobileApps?[0].fileUrl ?? "",content_types_id : "2",cast: "", 0, isLive: 0)
                    if !self.appd.currentQueue.contains{ $0 == currentSong } {
                        self.appd.currentQueue.append(currentSong)
                        
                        if let con = UserDefaults.standard.string(forKey: "added_to_queue")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        else
                        {
                            self.view.makeToast(message: "Added To queue successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                    }
                    else{
                        
                        if let con = UserDefaults.standard.string(forKey: "already_added_to_queue")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        else
                        {
                            self.view.makeToast(message: "Already Added To queue", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        
                    }
                    
                }
                else
                {
                    self.appd.currentIndex = 0
                    let currentSong = QueueModel(name: self.dataAarray[0].contentName ?? "", permalink: self.dataAarray[0].contentPermalink ?? "", movieStreamID: self.dataAarray[0].contentUuid ?? "", movieStreamUniqID: self.dataAarray[0].contentUuid ?? "", uniq_id: self.dataAarray[0].contentUuid ?? "", posterUrl: self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: self.dataAarray[0].banners?.mobileApps?[0].fileUrl ?? "",content_types_id: "2",cast: self.appd.genre, 0, isLive: 0)
                    self.appd.currentQueue.append(currentSong)
                    
                    self.appd.stream_uniq_id = self.dataAarray[0].contentUuid ?? ""
                    self.appd.content_uniq_id = self.dataAarray[0].contentUuid ?? ""
                    
                    self.appd.content_uniq_id = self.dataAarray[0].contentUuid ?? ""
                    self.appd.stream_uniq_id = self.dataAarray[0].contentUuid ?? ""
                    
                    
                    
                    self.isContentAuthorized(index: self.appd.currentIndex)
                    
                    if let con = UserDefaults.standard.string(forKey: "added_to_queue")
                    {
                        self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    else
                    {
                        self.view.makeToast(message: "Added To queue successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    
                    
                }
                
            }
                }
        
    }
    
    var selectedIndexValue:Int = 0
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 || indexPath.section == 1 || indexPath.section == 2 {
            return
        }
                
        if (indexPath.section == 3) && ((self.viewMoreStatus == 1 && indexPath.row == initialChildToShow) || (self.viewMoreStatus == 2 && self.allTypesAudioChildList.count == indexPath.row)) {
            return
        }
        
        if  ((self.ParentContentList?.childContent?.count ?? 0 == 0) && (self.ParentContentList?.contentLevel == 0)){
            self.isPlayAll = false
            //audioMiniView here
            print("did select called")
            
            self.selectedIndexPath = indexPath.row
            UserDefaults.standard.set(String(indexPath.row), forKey: "indexValue")
            self.appd.playAll = false
            //**************
            //changed for R1 only
            self.appd.currentIndex = 0//indexPath.row
            self.appd.currentList.removeAll()
            self.appd.currentListTitles.removeAll()
            self.appd.videoUrl.removeAll()
            
            self.navController.hideDropDownMenu()
            self.menuShow = false
            
            UserDefaults.standard.set("false", forKey: "comingNow")
            UserDefaults.standard.synchronize()
            if self.appd.isReadyToCast {
                self.alertUtility.showAlertDefault(vc: self, message: "Please disconnect chromeCast")
                return
            }
            
            self.appd.currentQueue.removeAll()
            self.isDownloadClicked = false
            
            self.endLevelChildbanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
            self.appd.audioBannerUrl = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
            let currentSong = QueueModel(name: self.ParentContentList?.contentName ?? "", permalink: self.ParentContentList?.contentUuid ?? "", movieStreamID: self.ParentContentList?.contentUuid ?? "", movieStreamUniqID: self.ParentContentList?.contentUuid ?? "", uniq_id: self.ParentContentList?.contentUuid ?? "", posterUrl: self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: self.endLevelChildbanner,content_types_id: "2",cast: self.castName.joined(separator: ", "), 0, isLive: 0)
            self.appd.currentQueue.append(currentSong)
            
            self.movie_stream_id = self.ParentContentList?.contentUuid ?? ""
            self.appd.content_uniq_id = self.ParentContentList?.contentUuid ?? ""
            self.appd.stream_uniq_id = self.ParentContentList?.contentUuid ?? ""
            
            //--Anu
            print("---------- self.ParentContentList", self.ParentContentList)
            if self.ParentContentList?.rootParentUuid == self.ParentContentList?.contentUuid {
                self.Isparent = 0
                self.appd.multipartUUIDDict[0] = self.movie_stream_id
                self.structureUuid = self.ParentContentList?.childContent?[indexPath.row].structureUuid ?? ""
                self.appd.selectedStructureUUID = self.structureUuid
            }
            
            if UserDefaults.standard.string(forKey: "Keylogin") != nil {
                if appd.aodPlaying {
                    appd.aodNextContentSelected = true
                }
                self.isContentAuthorized(index: 0)
                
            }else{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                
                destination.content_types_id = "2"//self.dataAarray[0].content_types_id
                destination.permalink = self.ParentContentList?.contentPermalink
                destination.mainPageComing = "no"
                destination.mainPageComing = "epsisodeDetailsview_Audio"
                destination.muvi_uniq_id = self.ParentContentList?.contentUuid
                destination.movie_stream_Id = self.ParentContentList?.contentUuid
                // destination.isPPV = self.dataAarray[0].isPPV
                //destination.isADV = self.dataAarray[0].isADV
                //destination.freecontent = self.dataAarray[0].freecontent
                destination.name = self.ParentContentList?.contentName
                destination.genre = ""//self.dataAarray[0].genre
                destination.duration = self.ParentContentList?.audioDetails?.duration
                destination.story = self.ParentContentList?.contentDesc
                //destination.date = self.dataAarray[0].release_date
                destination.rating = self.rating
                destination.review = self.reviews
                
                destination.showrating = self.showrating
                self.appd.logout_value = false
                destination.season_id = "0"
                
                let navigationController = UINavigationController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                present(navigationController, animated: false, completion: nil)
                
            }
        }
        
        else if self.ParentContentList?.childContent?.count ?? 0 > 0{
            if self.ParentContentList?.childContent?[indexPath.row].isParent == 1{
                let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                destination.Isparent = self.ParentContentList?.childContent?[indexPath.row].isParent ?? 0
                destination.permalink = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                destination.ParentContentListForDownload = self.ParentContentList
                destination.posterurl = self.ParentContentList?.childContent?[indexPath.row].banners?.mobileApps?[0].fileUrl ?? ""
                destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                destination.name = self.ParentContentList?.childContent?[indexPath.row].contentName ?? ""
                // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                self.appd.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                self.navigationController?.pushViewController(destination, animated: false)
            }
            else{
                let allowedLabel = getContentLevel(structureUuid: self.ParentContentList?.childContent?[indexPath.row].structureUuid ?? "")
                
                //Parent content do not have child content
                if self.ParentContentList?.childContent?[indexPath.row].isParent == 0 && allowedLabel == 3 && self.ParentContentList?.childContent?[indexPath.row].contentLevel != 2 {
                    //self.alertUtility.showAlertDefault(vc: self, message: "No details available")
                    let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                    destination.Isparent = self.ParentContentList?.childContent?[indexPath.row].isParent ?? 0
                    destination.permalink = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                    destination.ParentContentListForDownload = self.ParentContentList
                    destination.posterurl = self.ParentContentList?.childContent?[indexPath.row].banners?.mobileApps?[0].fileUrl ?? ""
                    destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                    destination.name = self.ParentContentList?.childContent?[indexPath.row].contentName ?? ""
                    // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                    self.appd.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                    self.navigationController?.pushViewController(destination, animated: false)
                    return
                }
                
                //2-level
                if self.ParentContentList?.childContent?[indexPath.row].contentLevel == 1 {
                    if self.ParentContentList?.childContent?[indexPath.row].rootParentUuid != self.ParentContentList?.childContent?[indexPath.row].contentUuid {
                        self.structureUuid = self.ParentContentList?.childContent?[indexPath.row].structureUuid ?? ""
                        self.appd.selectedStructureUUID = self.ParentContentList?.childContent?[indexPath.row].structureUuid ?? ""
                        self.appd.multipartUUIDDict[0] = self.ParentContentList?.childContent?[indexPath.row].contentParentUuid
                        self.appd.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.row].contentUuid
                        self.Isparent = 1
                    }
                }
                //3-level
                else if self.ParentContentList?.childContent?[indexPath.row].contentLevel == 2 {
                    if self.ParentContentList?.childContent?[indexPath.row].rootParentUuid != self.ParentContentList?.childContent?[indexPath.row].contentUuid {
                        self.structureUuid = self.ParentContentList?.childContent?[indexPath.row].structureUuid ?? ""
                        self.appd.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.row].contentParentUuid
                        self.appd.multipartUUIDDict[2] = self.ParentContentList?.childContent?[indexPath.row].contentUuid
                        self.appd.selectedStructureUUID = self.ParentContentList?.childContent?[indexPath.row].structureUuid ?? ""
                        self.Isparent = 1
                    }
                }
                
                print("------------ self.appd.multipartUUIDDict", self.appd.multipartUUIDDict)
                
                self.isPlayAll = false
                //audioMiniView here
                print("did select called")
                
                self.selectedIndexPath = indexPath.row
                
                //--Anu
//                if appd.selectedAudioIndex == self.selectedIndexPath {
//                    return
//                }
//                appd.selectedAudioIndex = self.selectedIndexPath
                
                UserDefaults.standard.set(String(indexPath.row), forKey: "indexValue")
                self.appd.playAll = false
                self.appd.currentIndex = 0//indexPath.row
                self.appd.currentList.removeAll()
                self.appd.currentListTitles.removeAll()
                self.appd.videoUrl.removeAll()
                
                self.navController.hideDropDownMenu()
                self.menuShow = false
                
                UserDefaults.standard.set("false", forKey: "comingNow")
                UserDefaults.standard.synchronize()
                if self.appd.isReadyToCast {
                    self.alertUtility.showAlertDefault(vc: self, message: "Please disconnect chromeCast")
                    return
                }
                if self.ParentContentList?.childContent?.count ?? 0 > 0
                {
                    
                    self.appd.currentQueue.removeAll()
                    self.isDownloadClicked = false
                    if self.ParentContentList?.childContent?[indexPath.row].contentAssetType == 2
                    {
                        self.endLevelChildbanner = self.ParentContentList?.childContent?[indexPath.row].banners?.mobileApps?[0].fileUrl ?? ""
                        self.appd.audioBannerUrl = self.ParentContentList?.childContent?[indexPath.row].banners?.mobileApps?[0].fileUrl ?? ""
                        self.movie_stream_id = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                        self.appd.content_uniq_id = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                        self.appd.stream_uniq_id = self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""
                        //=======
                        for index: Int in 0 ..< self.childList.count
                        {
                            if self.childList[index].contentUuid ?? "" == self.movie_stream_id{
                                self.childListCurrentIndex = index
                                self.appd.currentIndex = index
                            }
                            let currentSong = QueueModel(name: self.childList[index].contentName ?? "", permalink: self.childList[index].contentPermalink ?? "", movieStreamID: self.childList[index].contentUuid ?? "", movieStreamUniqID: self.childList[index].contentUuid ?? "", uniq_id: self.childList[index].contentUuid ?? "",posterUrl: self.childList[index].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: self.childList[index].banners?.mobileApps?[0].fileUrl ?? "", content_types_id: "2" ,cast:self.castName.joined(separator: ", "), 0, isLive: 0)
                            // self.selectedIndexPath = index
                            self.appd.currentQueue.append(currentSong)
                            
                        }
                        //======
                        /* let currentSong = QueueModel(name: self.ParentContentList?.childContent?[indexPath.row].contentName ?? "", permalink: self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? "", movieStreamID: self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? "", movieStreamUniqID: self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? "", uniq_id: self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? "", posterUrl: self.ParentContentList?.childContent?[indexPath.row].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: self.endLevelChildbanner,content_types_id: "2",cast: self.castName.joined(separator: ", "))
                         self.appd.currentQueue.append(currentSong)*/
                        
                        
                        if self.ParentContentList?.childContent?[indexPath.row].videoDetails?.encodingStatus == "0"{
                            let ok = UserDefaults.standard.string(forKey:"btn_ok") ?? "OK"
                            
                            let alertController = UIAlertController(title: "Sorry!", message: "No Details Available ", preferredStyle: .alert)
                            
                            let okAction = UIAlertAction(title: ok, style:.cancel) {
                                UIAlertAction in
                                NSLog("OK Pressed")
                                
                                
                            }
                            // Add the actions
                            alertController.addAction(okAction)
                            
                            // Present the controller
                            self.present(alertController, animated: true, completion: nil)
                            
                        }
                        let defaults = UserDefaults.standard
                        //                let freeContent = 1// self.dataAarray[0].freecontent
                        //                if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
                        //                    self.getVideoDetails(0, 0)
                        //                    return
                        //                }
                        //                else if freeContent == 1 && UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "0"
                        //                {
                        //                    self.getVideoDetails(0, 0)
                        //                    return
                        //                }
                        
                        if UserDefaults.standard.string(forKey: "Keylogin") != nil {
                            
                            
                            self.isContentAuthorized(index: 0)
                            
                        }
                        else{
                            
                            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                            
                            destination.content_types_id = "2"//self.dataAarray[0].content_types_id
                            destination.permalink = self.ParentContentList?.childContent?[indexPath.row].contentPermalink
                            destination.mainPageComing = "no"
                            destination.mainPageComing = "epsisodeDetailsview_Audio"
                            destination.muvi_uniq_id = self.ParentContentList?.childContent?[indexPath.row].contentUuid
                            destination.movie_stream_Id = self.ParentContentList?.childContent?[indexPath.row].contentUuid
                            // destination.isPPV = self.dataAarray[0].isPPV
                            //destination.isADV = self.dataAarray[0].isADV
                            //destination.freecontent = self.dataAarray[0].freecontent
                            destination.name = self.ParentContentList?.childContent?[indexPath.row].contentName
                            destination.genre = ""//self.dataAarray[0].genre
                            destination.duration = self.ParentContentList?.childContent?[indexPath.row].audioDetails?.duration
                            destination.story = self.ParentContentList?.childContent?[indexPath.row].contentDesc
                            //destination.date = self.dataAarray[0].release_date
                            destination.rating = self.rating
                            destination.review = self.reviews
                            
                            destination.showrating = self.showrating
                            self.appd.logout_value = false
                            destination.season_id = "0"
                            
                            let navigationController = UINavigationController(rootViewController: destination)
                            navigationController.modalPresentationStyle = .fullScreen
                            present(navigationController, animated: false, completion: nil)
                            
                        }
                        // self.isContentAuthorized()
                        
                    }
                }
                
            }
            
        }
        else
        {
            
            self.appd.currentQueue.removeAll()
            let currentSong = QueueModel(name: self.listsModelArray[indexPath.row].title, permalink: self.listsModelArray[indexPath.row].permalink, movieStreamID: self.listsModelArray[indexPath.row].movie_stream_id, movieStreamUniqID: self.listsModelArray[indexPath.row].stream_uniq_id, uniq_id: self.listsModelArray[indexPath.row].movie_uniq_id, posterUrl: self.listsModelArray[indexPath.row].poster, bannerUrl: self.listsModelArray[indexPath.row].poster,content_types_id : "",cast: self.appd.genre, 0, isLive: 0)
            self.appd.currentQueue.append(currentSong)
            
            self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
            self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
            if self.dataAarray[0].videoDetails?.encodingStatus == "0"{
                
                self.alertUtility.showAlertDefault(vc: self, message: "No Details Available")
            }
            else
            {
                self.isContentAuthorized(index: indexPath.row)
            }
        }
    }
    
    func isContentAuthorized(index: Int, isForEndChild: (Bool, contentUuid: String) = (false, ""))
    {
        if self.ParentContentList?.childContent?[self.selectedIndexPath].contentAssetType == 2{
            self.purchase_type = "show"
        }else{
            self.purchase_type = "episode"
        }
        
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
        }
        
        //--Anu
        ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.movie_stream_id) { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
               
                if self.isAuthorized == 1{
                    if isForEndChild.0 {
                        self.getVideoDetailsForEndChild("", isForEndChild.contentUuid)
                        self.isForEndChild = (false, "")
                    } else {
                        self.getVideoDetails(0,index)
                    }
                }
                else if self.isAuthorized == 0 || self.isAuthorized == 2{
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
            }
            else {
                if let con = UserDefaults.standard.string(forKey: "error_data_fetching") {
                    self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                else {
                    self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
            }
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
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
        }
        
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
        
        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.activityIndicator.stopAnimating()
                self.isContentAuthorized(index: 0, isForEndChild: self.isForEndChild)
              //  self.isSubscriptionEnable(title: title, desc: desc, code: code)
              //  self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
            } else {
                self.showPurchaseAlert(code: code)
            }
        }
    }
    
    func isSubscriptionEnable(monetizationMethods : [MonetizationMethods]?){
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let output = output {
                    
                    self.activityIndicator.stopAnimating()
                    self.isUserSubscribed = output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false
                    if self.isUserSubscribed == true{
                        defaults.set("true", forKey: "subscribed")
                    }else{
                        defaults.set("false", forKey: "subscribed")
                    }
                    if monetizationMethods?.count ?? 0 > 0{
                        for methods in monetizationMethods!{
                            if methods.monetizationCode ?? "" == "subscription"{
                                self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.", code: 0)
                            }else if methods.monetizationCode ?? "" == "ppv"{
                                self.callppvListApi()
                            }
                        }
                    }
                } else if let _ = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    func callContentSettingsAPI() -> [Int:String]{
        var levelDict = [Int:String]()
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        if let levelConfigData = levelConfigCacheData  {
        do {
           let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
            
            let levelConfigHeading = levelConfigData.data?.contentSettings
            for i in 0..<(levelConfigHeading?.levelStructures!.count)!{
                let levelStructures = levelConfigHeading?.levelStructures![i]
                if self.structureUuid == levelStructures?.structureUuid{
                   for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                  
                    print("level number ::\(levelStructures?.levelStructureDetail?[j].levelName)")
                       levelDict[(levelStructures?.levelStructureDetail?[j].level)!] = levelStructures?.levelStructureDetail?[j].levelName
                    }
                }
            }
                
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return levelDict
    }
    
    func updateContentData() {
        if appd.fromSearchPage == true {
            //Parent Content - level 1
            if appd.isParent_fromSearch == "1" && !appd.rootParentUuid_fromSearch.isEmpty && !appd.contentUuid_fromSearch.isEmpty {
                print("Parent Content - level 1")
                self.Isparent = 1
                self.appd.multipartUUIDDict[0] = appd.rootParentUuid_fromSearch
                self.appd.multipartUUIDDict[1] = appd.contentUuid_fromSearch
            }
            //Child Content - level 2
            else if appd.isParent_fromSearch == "1" && !appd.rootParentUuid_fromSearch.isEmpty && !appd.contentParentUuid_fromSearch.isEmpty && !appd.contentUuid_fromSearch.isEmpty {
                print("Child Content - level 2")
                self.Isparent = 1
                self.appd.multipartUUIDDict[0] = appd.rootParentUuid_fromSearch
                self.appd.multipartUUIDDict[1] = appd.contentParentUuid_fromSearch
                self.appd.multipartUUIDDict[2] = appd.contentUuid_fromSearch
                self.structureUuid = appd.structureUuid_fromSearch
                self.appd.selectedStructureUUID = self.structureUuid
            }
        }
    }
    
    func callppvListApi(){

        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
        
        updateContentData()
        
        let ppvPlanListInput : PpvPlanListInput!
        if self.Isparent == 0{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id,contentType: 1, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)

        }else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.appd.multipartUUIDDict[0] ?? "",contentType: 2, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {

                    self.activityIndicator.stopAnimating()
                    self.appd.unsubscribedPPVPlans.removeAll()
                    self.appd.subscribedPPVPlans.removeAll()
                    let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                    
                    if self.Isparent == 0 {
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
                                print("Unsubscribed ppv data :: \(unSubscribedPlanArr)")
                                self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if subscribePpvPlans!.count > 0{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            
                        }
                        
                    }
                    
                    if self.Isparent == 1{
                        let levelDict = self.getLevelStructure(structureUuid: self.structureUuid)
                        print("levelDict", levelDict, levelDict.count)
                        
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
                                self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[0] ?? "_show") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[0] ?? "_show") + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                                self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_unsub"
                                
                                let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_unsub" : "")
                                unSubscribedPlanArr.append(unSubPpvPlan)
                                self.appd.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                            if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_sub"
                                
                                let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_sub" : "")
                                subscribedPlanArr.append(subPpvPlan)
                                self.appd.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                            }
                        }
                    }
                    if self.showPaymentPageAlert{
                        self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    }
                } else if let error = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    /// This function is used to get the Plan List for a particular studio.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the description for Alert.
    ///   - code: It is used to set the code.
    func getPurchaseDetailsSubscription(title: String,desc: String,code:Int) {
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
        }
        
        ApiGateway.shared.getSubScriptionPlans() { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.appd.subscriptionPlans.removeAll()
                
                let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                    PlanListModel(planList: $0)
                })
                self.appd.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())

                // Get all subscription plans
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
                
                if self.showPaymentPageAlert{
                    self.sendTopaymentPage(title: title, desc: desc)
                }
                
            } else {
                self.showPurchaseAlert(code: error?.errorCode ?? 0)
            }
        }
    }
    
    // For sending to payment page
    /// This function is used to redirecting to In-App Purchase
    ///
    /// - Parameters:
    ///   - code: code which is comming from the "isContentAuthorisation API" , used for showing the alert accordingly.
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
            // self.appd.muvi_id =  self.dataAarray[0].muvi_uniq_id
            destination.isMultipartContent = (self.Isparent == 0) ? false : true
            destination.contentName = self.name
            destination.singlePartUUID = self.muvi_uniq_id
            
            self.appd.stream_unique_id = self.movie_stream_id
            self.appd.season_id = "1"
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false)
        }))
        
        let cancelAction = UIAlertAction(title: btnok, style:.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            self.showPaymentPageAlert = true
            self.aodDownloadStatus = false
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    /// This function is used to show the Alert
    ///
    /// - Parameters:
    ///   - code: code which is comming from the "isContentAuthorisation API" , used for showing the alert accordingly.
    func showPurchaseAlert(code: Int){
        
        
        if(code == 425 || code == 426 || code == 430){
            
            if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
            {
                
                 self.alertUtility.showAlertDefault(vc: self, message: con)            }
            else
            {
                
               
                 self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
            }
        }
        
        
        if(code == 427){
            
            if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                self.alertUtility.showAlertDefault(vc: self, message: con)
            }
            else
            {
               
                self.alertUtility.showAlertDefault(vc: self, message: "This video is not allowed to play in your country.")
            }
            
            
        }
        
        if(code == 428){
            
            if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching"){
                self.alertUtility.showAlertDefault(vc: self, message: con)
            }
            else
            {
                self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.")
            }
            
        }
        if(code == 431){
            
            if let con = UserDefaults.standard.string(forKey: "already_purchase_this_content"){
                
                self.alertUtility.showAlertDefault(vc: self, message: con)
            }
            else
            {
                self.alertUtility.showAlertDefault(vc: self, message: "Sorry, you have already purchased this content earlier.")
                
            }
            
        }
    }
    
    func getVideoDetails(_ IndexPath: Int, _ index: Int)
    {
        //        self.appD.videoUrl.removeAll()
        print(self.appd.content_uniq_id)
        print(self.appd.stream_uniq_id)
        print(self.appd.authToken)
        self.activityIndicator.startAnimating()
       
        ApiGateway.shared.getVideoMediaDetails(self.appd.content_uniq_id ?? "") { (output, error) in
            self.activityIndicator.stopAnimating()
            
            if let output = output {
                
                if !self.isDownloadClicked {
                    
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    //Close video player before audio player plays
                    if self.appd.pictureInPictureController != nil {
                        if self.appd.pictureInPictureController.isPictureInPictureActive {
                            self.appd.stopPIP = true
                            self.appd.pictureInPictureController.stopPictureInPicture()
                        }
                    }
                }
                
                print("self.appD.videoUrl")
                print(self.appd.videoUrl.count)
                print(self.appd.videoUrl)

                self.movieUrls = output.data?.mediaDetails?.audioDetails?.fileUrl ?? ""
                if output.data?.mediaDetails?.audioDetails?.fileUrl != nil && output.data?.mediaDetails?.audioDetails?.fileUrl != ""{
                    if self.isDownloadClicked {
                        self.isDownloadClicked = false
                        if self.movieUrls != ""
                        {
                            self.permalink = ""
                            self.appd.stream_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
                            self.movie_stream_id = self.allTypesAudioChildList[index].contentUuid ?? ""
                            self.poster = ""
                            self.story = self.allTypesAudioChildList[index].contentDesc ?? ""
                            self.videoDurations = self.allTypesAudioChildList[index ].audioDetails?.duration ?? "0.0" as! String
                            self.name = ""
                            // self.parentContentName = self.allTypesAudioChildList[index].contentName ?? ""
                            self.content_types_id = "5"
                            // self.parentPosterUrl = self.allTypesAudioChildList[index].posters?.mobileApps?[0].fileUrl ??  ""
                            self.episodeNumber = ""
                             }
                             self.downloadAudio(index: index)
                        
                             return
                    }else{
                        let cc:Int32  = 600;
                        let cmt:CMTime = CMTime(seconds: Double(self.played_length) ?? 0.0, preferredTimescale: cc)
                        AudioPlayerManager.shared.play(urlString: self.videoData?.videoUrl ?? "")
                        self.appd.itemselected = false
                        if UserDefaults.standard.integer(forKey: "resume_watch_status") == 1 {
                            self.appd.resumePlay = true
                            AudioPlayerManager.shared.seek(toTime: cmt)
                        }
                        do {
                            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                            
                            MPNowPlayingInfoCenter.default().nowPlayingInfo = [:]
                            
                        } catch {
                            debugPrint("Error: \(error)")
                        }
                        
                        self.appd.playAll = false
                        self.appd.aod_resumeTime = Double(output.data?.mediaDetails?.audioDetails?.resumeTime ?? 0.0)
                        
                        if Float(output.data?.mediaDetails?.audioDetails?.resumeTime ?? 0.0) >=
                            Float(output.data?.mediaDetails?.audioDetails?.duration?.secondFromString ?? Int(0.0)) {
                            self.appd.aod_resumeTime = 0.0
                        }
                        
                        let aodResumeTime = self.appd.aod_resumeTime
                        if aodResumeTime > 0.0 {
                            self.appd.resumePlay = true
                        }
                        self.appd.aodPlaying = true
                        
                        //Close video player before audio player plays
                        if self.appd.pictureInPictureController != nil {
                            if self.appd.pictureInPictureController.isPictureInPictureActive {
                                self.appd.stopPIP = true
                                self.appd.pictureInPictureController.stopPictureInPicture()
                            }
                        }
                        
                        AudioPlayerManager.shared.play(urlString: output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")
                        
                        if self.isPlayAll{
                            self.audioUrls.append(output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")
                            self.appd.playAll = true
                            print("videoUrl: \(output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")")
                            print("Array: \(self.audioUrls)")
                            print("ArrayCount: \(self.audioUrls.count)")
                            self.appd.currentIndex = 0
                            AudioPlayerManager.shared.play(urlString:output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")
                        }
                        else {
                            self.appd.playAll = false
                            AudioPlayerManager.shared.play(urlString: output.data?.mediaDetails?.audioDetails?.fileUrl ?? "")
                        }
                    }
                       
                    }
                    
                    
                    let miniViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
                    miniViewcontroller.appd.myPlayListvalueChecked = "false"
                    miniViewcontroller.structureUuid = self.structureUuid
                
                    if self.ParentContentList?.childContent?.count ?? 0 > 0
                    {
                        if self.ParentContentList?.childContent?[self.selectedIndexPath].contentAssetType == 2
                        {
                            if self.childListCurrentIndex < self.childList.count {
                                miniViewcontroller.name = self.childList[self.childListCurrentIndex].contentName ?? "" //self.ParentContentList?.childContent?[self.selectedIndexPath].contentName ?? ""
                                self.name = self.childList[self.childListCurrentIndex].contentName ?? "" //self.ParentContentList?.childContent?[self.selectedIndexPath].contentName ?? ""
                            } else {
                                miniViewcontroller.name = ""
                                self.name = ""
                            }
                            
                            miniViewcontroller.posterUrl = self.ParentContentList?.childContent?[self.selectedIndexPath].banners?.mobileApps?[0].fileUrl ?? ""
                            // miniViewcontroller.genre = self.castName.joined(separator: ", ")
                            
                            self.posterurl = self.ParentContentList?.childContent?[self.selectedIndexPath].banners?.mobileApps?[0].fileUrl ?? ""
                            //self.genre = self.castName.joined(separator: ",")
                            
                            self.appd.nameAudioPlaerPage = self.ParentContentList?.childContent?[self.selectedIndexPath].contentName ?? ""
                            self.appd.posterUrl = self.ParentContentList?.childContent?[self.selectedIndexPath].posters?.mobileApps?[0].fileUrl ?? ""
                            self.appd.audioBannerUrl = self.ParentContentList?.childContent?[self.selectedIndexPath].banners?.mobileApps?[0].fileUrl ?? ""
                            //self.appd.genre = self.castName.joined(separator: ", ")
                        }
                    }
                    else {
                        miniViewcontroller.name = self.ParentContentList?.contentName as! String
                        miniViewcontroller.posterUrl = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                        miniViewcontroller.genre = self.castName.joined(separator: ", ")
                        
                        self.posterurl = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""//self.listsModelArray[IndexPath].poster
                        self.name = self.ParentContentList?.contentName as! String//self.listsModelArray[IndexPath].title
                        self.genre = self.castName.joined(separator: ", ")
                        self.appd.audioBannerUrl = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
                        self.appd.nameAudioPlaerPage = self.ParentContentList?.contentName as! String//self.listsModelArray[IndexPath].title
                        self.appd.posterUrl = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""//self.listsModelArray[IndexPath].poster
                        self.appd.genre = self.castName.joined(separator: ", ")
                    }
                
                    //self. page value assign hiere
                    miniViewcontroller.Episodepermalink = self.permalink
                    miniViewcontroller.selectedIndexPath = 0
                    miniViewcontroller.isPlay = true
                    self.appd.isPlaying = true
                    self.addChild(miniViewcontroller)
                    
                    miniViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                    
                    self.subView.addSubview(miniViewcontroller.view)
                    
                    NSLayoutConstraint.activate([
                        miniViewcontroller.view.leadingAnchor.constraint(equalTo: self.subView.leadingAnchor),
                        miniViewcontroller.view.trailingAnchor.constraint(equalTo: self.subView.trailingAnchor),
                        miniViewcontroller.view.topAnchor.constraint(equalTo: self.subView.topAnchor),
                        miniViewcontroller.view.bottomAnchor.constraint(equalTo: self.subView.bottomAnchor)
                    ])
                    
                    miniViewcontroller.didMove(toParent: self)
                    //self.subView.isHidden = false
                    self.tableViewButtomConstraint.constant = 60
                    self.tableView.layoutIfNeeded()
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
                    self.activityIndicator.stopAnimating()
                }else{
                    self.activityIndicator.stopAnimating()
                    self.alertUtility.showAlertDefault(vc: self, message: "No details available")
                }
            }
        }
       // let downloadStatus = self.isDownloadClicked ? "1" : "0"
    
    
//    func testDownloadSpeed(){
//        let request_new:NSMutableURLRequest = NSMutableURLRequest(url: NSURL(string: self.movieUrls)! as URL)
//        request_new.httpMethod = "HEAD"
//
//        var _:NSURLConnection = NSURLConnection(request: request_new as URLRequest, delegate: self)!
//    }
    
    @objc func optionFunc(_ sender:UIButton)
    {
  
        
    }

    var isIndexCalled:Bool = false
    var isPlayAll: Bool = false
//    @objc func playAllFunc(_ sender: Any){
//
//    }
    @IBAction func playAllFunc(_ sender: Any)
    {
        self.isPlayAll = true
        print(self.content_types_id)
        self.tableViewButtomConstraint.constant = 62
          self.appd.isRestarted = AudioPlayerManager.shared.isPlaying()
          self.playAllButton.isSelected = true
          self.appd.currentList.removeAll()
          self.appd.currentListTitles.removeAll()
          self.appd.videoUrl.removeAll()
          self.appd.currentIndex = 0
          UserDefaults.standard.set("false", forKey: "comingNow")
          UserDefaults.standard.synchronize()
          self.appd.currentQueue.removeAll()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        //=======
        for index: Int in 0 ..< self.childList.count{
            let currentSong = QueueModel(name: self.childList[index].contentName ?? "", permalink: self.childList[index].contentUuid ?? "", movieStreamID: self.childList[index].contentUuid ?? "", movieStreamUniqID: self.childList[index].contentUuid ?? "", uniq_id: self.childList[index].contentUuid ?? "",posterUrl: self.childList[index].posters?.mobileApps?[0].fileUrl ?? "", bannerUrl: self.childList[index].banners?.mobileApps?[0].fileUrl ?? "", content_types_id: "",cast: self.castName.joined(separator: ","), 0, isLive: 0)
       self.appd.currentQueue.append(currentSong)
        }
        if self.appd.currentQueue.count > 0{
            self.appd.content_uniq_id = self.appd.currentQueue[0].uniq_id
            
            self.appd.stream_uniq_id = self.appd.currentQueue[0].movieStreamUniqID
            if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                
                self.isContentAuthorized(index: 0)
                
            }else{
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                destination.mainPageComing = "no"
                destination.mainPageComing = "epsisodeDetailsview_Audio"
                let navigationController = UINavigationController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                present(navigationController, animated: false, completion: nil)
            }
     //====
      
    }
    }

    func startPlayingAudio(_ sender:Notification)  {
        self.getVideoDetails(0,0)
    }
    var isFavAPIName:String = ""
    var isFavBool:Bool = false
    
    
    @IBAction func addToFavButtonFunc(_ sender: Any)
    {
       
    }
    
}


extension UIImageView{
    func createGradientLayer(firstColor: UIColor, secondColor: UIColor) {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = self.bounds
        gradientLayer.colors = [firstColor.cgColor, secondColor.cgColor]
//        self.layer.insertSublayer(gradientLayer, at: 0)
        self.layer.addSublayer(gradientLayer)
    }
}
extension EpsisodeDetailsViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.episodeLoaded = 0
            self.getContentDetails()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
    
    
}
extension Int {
    var stringValue:String {
        return "\(self)"
    }
}

extension String {
   
    func specialPriceAttributedStringWith(_ color: UIColor) -> NSMutableAttributedString {
        let attributes = [NSAttributedString.Key.strikethroughStyle: NSNumber(value: NSUnderlineStyle.single.rawValue as Int),
                          .foregroundColor: color, .font: fontForPrice()]
        return NSMutableAttributedString(attributedString: NSAttributedString(string: self, attributes: attributes))
    }
    
    func priceAttributedStringWith(_ color: UIColor) -> NSAttributedString {
        let attributes = [NSAttributedString.Key.foregroundColor: color, .font: fontForPrice()]
        
        return NSAttributedString(string: self, attributes: attributes)
    }
    
    func priceAttributedString(_ color: UIColor) -> NSAttributedString {
        let attributes = [NSAttributedString.Key.foregroundColor: color]
        
        return NSAttributedString(string: self, attributes: attributes)
    }
    
    fileprivate func fontForPrice() -> UIFont {
        return UIFont(name: "Helvetica-Neue", size: 10) ?? UIFont()
    }
    
}

extension EpsisodeDetailsViewController{
    
    
    func downloadAudio(index: Int){
    
        var downloadContent = ContentDetailsEntityModel()
        if self.ParentContentList?.isParent == 0{
            downloadContent.parentName = self.allTypesAudioChildList[index].contentName
            downloadContent.permalink = self.allTypesAudioChildList[index].contentUuid
            downloadContent.movieUniqueId = self.appd.content_uniq_id
            if self.allTypesAudioChildList[index].contentAssetType == 2{
                downloadContent.movieStreamUniqueId = self.allTypesAudioChildList[index].contentUuid
            }else{
                downloadContent.movieStreamUniqueId = self.allTypesAudioChildList[index].contentUuid
            }
            
            downloadContent.parentPoster = self.allTypesAudioChildList[index].posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = self.allTypesAudioChildList[index].banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = self.allTypesAudioChildList[index].contentDesc
            downloadContent.isParent = (self.allTypesAudioChildList[index].isParent)?.stringValue
            downloadContent.contentTypesId = (self.allTypesAudioChildList[index].contentAssetType)?.stringValue
            
            downloadContent.childName = self.name
            downloadContent.childPoster = self.poster
            downloadContent.childStory = self.story
            downloadContent.seasonNumber = ""
            downloadContent.seasonPoster = ""
            downloadContent.episodeNumber = self.episodeNumber
            
        }else if self.ParentContentList?.isParent == 1 && self.ParentContentList?.contentLevel == 1{
            downloadContent.parentName = self.ParentContentListForDownload?.contentName ?? self.parentContentName
            downloadContent.permalink = self.ParentContentListForDownload?.contentUuid ?? self.aodRootParentUUID
            downloadContent.movieUniqueId = self.ParentContentListForDownload?.contentUuid ?? self.aodRootParentUUID
            downloadContent.movieStreamUniqueId = self.allTypesAudioChildList[index].contentUuid
            
            downloadContent.parentPoster = self.ParentContentListForDownload?.posters?.mobileApps?[0].fileUrl ?? self.parentPosterUrl
            downloadContent.parentBanner = self.ParentContentListForDownload?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = self.ParentContentList?.contentDesc
            downloadContent.isParent = ((self.ParentContentList?.isParent)?.stringValue == "1") ? "2" : "1"
            downloadContent.contentTypesId =  (self.ParentContentList?.contentAssetType)?.stringValue
            
            downloadContent.childName = self.allTypesAudioChildList[index].contentName
            downloadContent.childPoster = self.allTypesAudioChildList[index].posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.allTypesAudioChildList[index].contentDesc
            downloadContent.seasonNumber = self.ParentContentList?.contentUuid
            downloadContent.seasonName = self.ParentContentList?.contentName
            downloadContent.seasonPoster =  self.ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.episodeNumber = self.episodeNumber
        }else{
            downloadContent.parentName = self.ParentContentList?.contentName ?? self.parentContentName
            downloadContent.permalink = self.ParentContentList?.contentUuid ?? self.aodRootParentUUID
            downloadContent.movieUniqueId = self.ParentContentList?.contentUuid ?? self.aodRootParentUUID
            downloadContent.movieStreamUniqueId = self.allTypesAudioChildList[index].contentUuid
            downloadContent.parentPoster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? self.parentPosterUrl
            downloadContent.parentBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = self.ParentContentList?.contentDesc
            downloadContent.isParent = (self.ParentContentList?.isParent)?.stringValue
            downloadContent.contentTypesId =  (self.ParentContentList?.contentAssetType)?.stringValue
            downloadContent.childName = self.childList[index].contentName
            downloadContent.childPoster = self.allTypesAudioChildList[index].posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.childList[index].contentDesc
            downloadContent.seasonNumber = self.ParentContentList?.contentUuid
            downloadContent.seasonName = self.ParentContentList?.contentName
            downloadContent.seasonPoster =  self.ParentContentList?.posters?.mobileApps?[0].fileUrl
            downloadContent.episodeNumber =  self.childList[index].contentName
        }
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")

        guard let audioFileUrl = self.allTypesAudioChildList[index].audioDetails?.fileUrl,
              let audioURL = URL(string: audioFileUrl) else{
            print("Invalid URL")
            return
        }
        
        let size_txt = UserDefaults.standard.string(forKey:"file_size") ?? "File Size"
        let msg  = UserDefaults.standard.string(forKey:"want_to_download") ?? "Want to download"
        let yes = UserDefaults.standard.string(forKey:"btn_save") ?? "Save"
        let no = UserDefaults.standard.string(forKey:"btn_cancel") ?? "Cancel"
        
        MuviDownloadUtility.fetchContentLength(for: audioURL, completionHandler: { contentLength in
            
            DispatchQueue.main.async(execute: {
                
                let actualFileSize = Int64(contentLength) ?? 0
                if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
                    let alertController = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: "No free space available to download this content.", preferredStyle: .alert)
                    let okButton = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default, handler: nil)
                    alertController.addAction(okButton)
                    self.present(alertController, animated: false, completion: nil)
                    return
                    
                }
                
                let alertController = UIAlertController(title: size_txt + ":\(MuviDownloadUtility.contentDataSize(contentLength: Int64(contentLength) ?? 0))", message: msg, preferredStyle: .alert)
                
                let okAction = UIAlertAction(title: yes, style: .default) { (alertAction) in
                    self.yetTodownloadButton.status = .intermediate
                    
                    
                    if ((self.childList.count > 0) || (self.allTypesAudioChildList.count > 0)){
                        
                        if (self.allTypesAudioChildList.count > 0){
                            if let currentContentIndex = self.allTypesAudioChildList.firstIndex(where: {$0.contentUuid == downloadContent.movieStreamUniqueId}){
                                let currentIndexPath = IndexPath(row: currentContentIndex, section: 3)
                                
                                if let currentCell = self.tableView.cellForRow(at: currentIndexPath) as? ListingPageTableViewCell{
                                    currentCell.downloadButton.status = .intermediate
                                }
                            }
                        }
                        else if self.allTypesAudioChildList.count > 0{
                            if let currentContentIndex = self.childList.firstIndex(where: {$0.contentUuid == downloadContent.movieStreamUniqueId}){
                                let currentIndexPath = IndexPath(row: currentContentIndex, section: 3)
                                if let currentCell = self.tableView.cellForRow(at: currentIndexPath) as? ListingPageTableViewCell{
                                    currentCell.downloadButton.status = .intermediate
                                }
                            }
                        }
                        
                    }
                    
                    MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: audioFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: self.videoDurations, fileSize: contentLength)
                    self.tableView.reloadData()
                }
                    
//                let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.cancel) {_ in }
//
//                alertController.addAction(okAction)
//                alertController.addAction(cancelAction)
//
//                self.present(alertController, animated: true, completion: nil)

                MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: audioFileUrl, subtitleData: [SubtitleDetailsEntityModel](), videoDuration: self.videoDurations, fileSize: contentLength)
                self.tableView.reloadData()

            })
            
        })
        
        
    }
    
    
    /* */func downloadContentVideo(index: Int){
        print("Index: \(index)")
        
        self.isDownloadClicked = true
        self.appd.contentDownloadStatus = true
        
        if self.allTypesAudioChildList[index].contentAssetType == 2{
            self.appd.stream_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.appd.content_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.movie_stream_id = self.allTypesAudioChildList[index].contentUuid ?? ""
        }else{
            self.appd.stream_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.appd.content_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.movie_stream_id = self.allTypesAudioChildList[index].contentUuid ?? ""
        }
        if self.isInternetAvailable{
            if defaults.string(forKey: "Keylogin") != nil  ||  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                
                if UserDefaults.standard.bool(forKey: "download_only_wifi") {
                    if self.currentConnectivityType == ConnectivityType.wifi {
                        afterCheckWifiDownload(index: index)
                    }
                    else{
                        let alertController = UIAlertController(title: "Alert", message: "Wifi not available", preferredStyle: .alert)
                        let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil)
                        alertController.addAction(okAction)
                        self.present(alertController, animated: true, completion: nil)
                    }
                }
                else{
                    afterCheckWifiDownload(index: index)
                }
            }
            else{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                destination.content_types_id = (self.allTypesAudioChildList[index].contentAssetType)?.stringValue
                destination.permalink = self.allTypesAudioChildList[index].contentPermalink
                destination.mainPageComing = "no"
                destination.mainPageComing = "episodeDetailsSignle"
                destination.muvi_uniq_id = self.allTypesAudioChildList[index].contentUuid
                destination.movie_stream_Id = self.allTypesAudioChildList[index].contentUuid
                // destination.isPPV = self.dataAarray[0].isPPV
                // destination.isADV = self.dataAarray[0].isADV
                //destination.freecontent = self.dataAarray[0].freecontent
                destination.name = self.allTypesAudioChildList[index].contentName
                // destination.genre = self.allTypesAudioChildList[index].co
                destination.duration = self.allTypesAudioChildList[index].audioDetails?.duration
                destination.story = self.allTypesAudioChildList[index].contentDesc
                //destination.date = self.allTypesAudioChildList[0].release_date
                destination.rating = self.rating
                destination.review = self.reviews
                print("Sujit:-\(String(describing: self.showrating))")
                destination.showrating = self.showrating
                
                destination.season_id = "0"
                self.isDownloadClicked = true
                self.download_index = index
                let navigationController = UINavigationController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                present(navigationController, animated: false, completion: nil)
                
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
    }
    
    func afterCheckWifiDownload(index: Int){
        print("Index1: \(index)")
       
        if self.allTypesAudioChildList[index].contentAssetType == 2{
            self.appd.stream_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.appd.content_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.movie_stream_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            /// con = self.dataAarray[0].freecontent
            //pv = self.dataAarray[0].isPPV ?? false
            //av = self.dataAarray[0].isADV ?? false
        }else{
            self.appd.stream_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.appd.content_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.movie_stream_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            //  con = self.episodeDetailsArray[index].is_free ?? 0
            // pv = self.episodeDetailsArray[index].is_ppv
            //av = self.episodeDetailsArray[index].is_adv
        }
        
        if let currentDownloadData = CurrentDownloadEntity.fetchData(with: self.movie_stream_id, parentUuid: ""){
            cancelDownloadAction(data: currentDownloadData)
        }
        else{
            if self.ParentContentList?.childContent?.count ?? 0 > 0 {
                if self.ParentContentList?.childContent?[index].isParent == 1{
                }
                else {
                    if self.appd.multipartUUIDDict.count >= 2{
                        self.appd.multipartUUIDDict[2] = self.ParentContentList?.childContent?[index].contentUuid ?? ""
                    }else if self.appd.multipartUUIDDict.count == 1{
                        self.appd.multipartUUIDDict[1] = self.ParentContentList?.childContent?[index].contentUuid ?? ""
                    }
                }
            }
            
            self.muvi_uniq_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            self.movie_stream_id = self.allTypesAudioChildList[index].contentUuid ?? ""
            
            aodContentIndex = index
            aodDownloadStatus = true
            getcontentDetailsDict(contentData: self.allTypesAudioChildList[index])
            self.isContentAuthorized(index: index)
        }
    }
    
    
    func cancelDownloadAction(data: CurrentDownloadEntityModel){
        if self.downloadButton.status == .downloaded{ return }
        var yes:String = "Yes"
        var no:String = "No"
        var cancel:String = "Cancel Download"
        var msg:String = "Do you want to cancel the download?"
        if let con = UserDefaults.standard.string(forKey:"yes")
        {
            yes = con
        }
        if let con = UserDefaults.standard.string(forKey:"no")
        {
            no = con
        }
        if let con = UserDefaults.standard.string(forKey:"download_cancelled")
        {
            cancel = con
        }
        if let con = UserDefaults.standard.string(forKey:"want_download_cancel")
        {
            msg = con
        }
        let alertController = UIAlertController(title: "", message: msg, preferredStyle: .alert)
        let okAction = UIAlertAction(title: yes, style: .destructive) { (alertAction) in
            
            let currentDownloadStatus = data.downloadStatus ?? DownloadStatus.pending
            if currentDownloadStatus == DownloadStatus.downloading{
                MuviDownloadManager.shared.cancelDownload()
            }
            CurrentDownloadEntity.deleteData(with: data)
            if let currentVideoEntity = VideoDetailsEntity.fetchData(with: data.contentDetails?.movieStreamUniqueId ?? "", parentUuid: "") {
                //VideoDetailsEntity.deleteData(with: currentVideoEntity)
            }
            self.tableView.reloadData()
        }
        let cancelAction = UIAlertAction(title: no, style: .cancel, handler: nil)
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
}

extension EpsisodeDetailsViewController: MuviDownloadButtonDelegate{

    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        print("Sender Tag: \(sender.tag)")
//        let currentIndexPath = IndexPath(row: sender.tag, section: 3)
        print("Sender State: \(sender.status)")
        switch state {
        case .download:
            print(state)
            self.yetTodownloadButton = sender
//            if self.ParentContentList?.contentAssetType == 2 {
//                downloadAudio(index: sender.tag)
//                break
//            }
            downloadContentVideo(index: sender.tag)
            break
        case .downloading:
            print(state)
            self.downloadButton = sender
            if (CurrentDownloadEntity.fetchData().count > 0){
                let currentDownload = CurrentDownloadEntity.fetchData()[0]
                self.cancelDownloadAction(data: currentDownload)
            } else {
                sender.status = .download
            }
            break
        case .intermediate:
            print(state)
            if (CurrentDownloadEntity.fetchData().count > 0){
                let currentContentMuviStreamUniqueID = (self.allTypesAudioChildList[sender.tag].contentAssetType == 2) ? self.allTypesAudioChildList[sender.tag].contentUuid : self.allTypesAudioChildList[sender.tag].contentUuid
                guard let currentDownload = CurrentDownloadEntity.fetchData(with: currentContentMuviStreamUniqueID ?? "", parentUuid: "") else{
                    print("No Such content found")
                    return
                }
                cancelDownloadAction(data: currentDownload)
            } else {
                sender.status = .download
            }
            break
        case .downloaded:
            print(state)
            break
        }
    }
}


extension EpsisodeDetailsViewController: MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        print("# current progress: \(progress)")
        if (allTypesAudioChildList.count > 0){
            
            if (allTypesAudioChildList.count > 0){
                if let currentContentIndex = allTypesAudioChildList.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}){
                    let currentIndexPath = IndexPath(row: currentContentIndex, section: 3)
                    print("# current progress: \(progress)")
                    if let currentCell = tableView.cellForRow(at: currentIndexPath) as? ListingPageTableViewCell{
                        print("# current progress1: \(progress)")
                        self.downloadButton = currentCell.downloadButton
                        self.downloadButton.progress = Float(progress)
                        if progress == 1.0{
                            self.downloadButton.status = .downloaded
                        }else{
                            self.downloadButton.status = .downloading
                        }
                    }
                }
            }
            else if dataAarray.count > 0{
                if let currentContentIndex = allTypesAudioChildList.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}){
                    let currentIndexPath = IndexPath(row: currentContentIndex, section: 3)
                    if let currentCell = tableView.cellForRow(at: currentIndexPath) as? ListingPageTableViewCell{
                        self.downloadButton = currentCell.downloadButton
                        self.downloadButton.progress = Float(progress)
                        if progress == 1.0{
                            self.downloadButton.status = .downloaded
                        }else{
                            self.downloadButton.status = .downloading
                        }
                    }
                }
            }

        }
    }
}

extension String{
    var integer: Int {
        return Int(self) ?? 0
    }

    var secondFromString : Int{
        var components: Array = self.components(separatedBy: ":")
        var hours = 0
        var minutes = 0
        var seconds = 0
        
        if components.count == 3 {
            hours = components[0].integer
            minutes = components[1].integer
            seconds = components[2].integer
        }
        
        return Int((hours * 60 * 60) + (minutes * 60) + seconds)
    }
}

extension EpsisodeDetailsViewController {
    /*
    override func getContentLevel(structureUuid: String) -> Int{
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        var allowedLavel = 0
        
        if let levelConfigData = levelConfigCacheData {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                let levelConfigHeading = levelConfigData.data?.contentSettings
    
                levelConfigHeading?.levelStructures?.map({
                    if  $0.structureUuid == structureUuid{
                        allowedLavel = $0.allowedLevel ?? 0
                    }
                })
                
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return allowedLavel
    }*/
    
    func getcontentDetailsDict(contentData: ContentList) {
        //MARK: 3-level content
        if contentData.contentLevel == 2 {
            self.appd.multipartUUIDDict.removeAll()
            self.appd.multipartUUIDDict[0] = aodRootParentUUID //contentData.rootParentUuid
            self.appd.multipartUUIDDict[1] = contentData.contentParentUuid
            self.appd.multipartUUIDDict[2] = contentData.contentUuid
            self.structureUuid = contentData.structureUuid ?? ""
            self.Isparent = 1
        }
        //MARK: 2-level content
        else if contentData.contentLevel == 1 {
            self.appd.multipartUUIDDict.removeAll()
            if contentData.rootParentUuid != nil {
                self.appd.multipartUUIDDict[0] = contentData.rootParentUuid
            }
            else {
                self.appd.multipartUUIDDict[0] = contentData.contentParentUuid
            }
            self.appd.multipartUUIDDict[1] = contentData.contentUuid
            self.structureUuid = contentData.structureUuid ?? ""
            self.Isparent = 1
        }
        //MARK: Single part content
        else if contentData.contentLevel == 0 {
            self.appd.multipartUUIDDict.removeAll()
            self.appd.multipartUUIDDict[0] = contentData.contentUuid
            self.structureUuid = contentData.structureUuid ?? ""
            self.Isparent = 0
        }
    }
    
    //MARK: Get Root Parent UUID
    func getRootParentId(contentUuid: String?, needToCallPPVList: Bool = true,
                         completion: @escaping UploadReceiptCompletionNew){
        
        let rootParentIdInput = ParentUuidInput.init(contentUuid: contentUuid ?? "")
        
        ApiGateway.shared.getRootParentId(input: rootParentIdInput) { output, error in
            self.activityIndicator?.startAnimating()
            
            DispatchQueue.main.async {
                if let output = output {
                    if output.code == 200{
                        completion(.succ(("Success", "")))
                        
                        let output = output
                        let rootParentData = output.data?.contentParentUuid
                        
                        //MARK: get structure UUID based on root parent id
                        self.getStructureUuid(rootParentUuid: rootParentData ?? "") { status in
                            if status {
                                
                                //MARK: call ppv for root parent UUID
                                if needToCallPPVList {
                                    self.callppvListApi()
                                }
                            }
                        }
                    }
                    
                    self.activityIndicator?.stopAnimating()
                } else if let _ = error {
                    self.activityIndicator?.stopAnimating()
                    completion(.fail(("Fail", "")))
                }
            }
        }
    }
    
    func getStructureUuid(rootParentUuid: String, postCompleted: @escaping (Bool) -> Void) {
        ApiGateway.shared.getAllChildContentList(parentUuid: rootParentUuid, page: 1, perPage: Utility.shared.perPageContent) { output, response, currentPage, error in
            DispatchQueue.main.async {
                if let output = output, let response = response {
                    self.structureUuid = output.childList?.childList?.structureUuid ?? ""
                    if currentPage == 1 {
                        //CacheData.saveCacheData(with: CacheOperation.cacheAPIName.childList.value + self.contentParentID, cacheJson: response)
                    }
                    
                    if let dataDict = response["data"] as? NSDictionary,
                       let childListDict = dataDict.object(forKey: "childList") as? NSDictionary,
                       let childList = childListDict.object(forKey: "child_list") as? NSDictionary {
                        
                        
                        self.parentContentName = (childList.object(forKey: "content_name") as? String) ?? ""
                        self.aodRootParentUUID = (childList.object(forKey: "root_parent_uuid") as? String) ?? ""
                        if let parentPosters = childList.object(forKey: "posters") as? NSDictionary,
                           let mobileAppPosters = parentPosters.object(forKey: "mobile_apps") as? [NSDictionary],
                           let currentParentPoster = mobileAppPosters.first {
                            self.parentPosterUrl = (currentParentPoster.object(forKey: "file_url") as? String) ?? ""
                        }
                        
                    }
                    
                    if self.structureUuid.isEmpty {
                        postCompleted(false)
                    }
                    postCompleted(true)
                    
                } else if let _ = error {
                    postCompleted(false)
                }
            }
        }
    }
    
}

    
    
    
    

    
