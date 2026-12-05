//
//  DetailsPage.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 03/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//https://github.com/marketplacer/Cosmos

/*view controller for getting content details for a content*/

import Foundation
import UIKit
//import NVActivityIndicatorView
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK

@objc(HGCViewController)
class DetailsPage: UIViewController, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource,ActionBarNavControllerDelegate, UIGestureRecognizerDelegate,GCKSessionManagerListener,GCKLoggerDelegate ,GCKGenericChannelDelegate,NSURLConnectionDataDelegate,AfterLoginProtocol,UICollectionViewDelegateFlowLayout
    
{
    var downloadModel : MZDownloadModel?
    //variable for trailer lisenceurl
    var licenseUrl_fortrailer = ""
    var currentConnectivityType : ConnectivityType?
    // use for download url
    var mlvTokenUrl:String = ""
    
    let apiQueue = OperationQueue()
    
    // for trailor
    var isTrail = false
    
    var parentUniqueId = ""
    // for streaming restriction
    var streaming_restriction:Int = 0
    // for navigationbar Controller
    var navController:ActionBarNavController!
    // Outlet for mini view
    @IBOutlet weak var miniView: UIView!
    // outlet for height constraints
    @IBOutlet weak var heightcontantofminiview: NSLayoutConstraint!
    
    // tap gestre
    var tapBGGesture: UITapGestureRecognizer!
    // menu show status
    var menuShow: Bool = false
    // is free content or not
    var freeContent:Int!
    //Outlet for tableview
    @IBOutlet weak var tableView: UITableView!
    // Re use identifier
    // for controller()
    var objectC = Controller()
   
    // for content Details
    var contentDetails: ContentDetails!
    // for permalink
    var permalink: String = ""
    // for name
    var name = ""
    // for story
    var story: String?
    // for genre
    var genre: String?
    // for no of views
    var viewCount: String?
    // for video duration
    var videoDurations:String?
    // for content type
    var content_types_id:String = "1"
    // is resume enable or disable
    var isResume = false
    // app deligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // activity indicator
    var activityIndicator : NVActivityIndicatorView!
    // for cast array
    var castdetails: [String] = [String]()
    // for data array
    //var dataAarray: [ContentDetails] = [ContentDetails]()
    var dataAarray: [ContentList] = [ContentList]()
    // for video data
    var videoData: MuviPlayerModel?
    //for trailerData
    var trailerData: MuviPlayerModel?
    // for PPV data
    var PPVData: PPVCheckModel?
    // for license url
    var licenseUrl:String!
    // for content type
    var content_type:String = "1"
    // for states in array
    var states : Array<Bool>!
    // unique id var
    var uniqid: String?
    // high quality check
    var isPlayHeight:Bool = false
    // ppv check
    var isPPV:Bool = false
    //index
    var index: IndexPath!
    // for player
   //Shimmer View
    var shimmer : DetailsShimmer!
    // movie url
    var movieUrl:String!
    // searchButton
    var searchButton: UIBarButtonItem!
    //NavigationBar Button
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var optionButton: UIBarButtonItem!
//    var barBu:UIBarButtonItem!
    var spaceButton:UIBarButtonItem!
    // adv check
    var is_adv:Bool!
    // video url
    var videoUrl:String!
    // third party url
    var thirdparty_url:String!
    // muvi uniq id
    var muvi_uniq_id:String!
    // movie stream uniq id
    var movie_stream_uniq_id:String!
    var isPotrait = true
    //added by Dipya
    // episode check
    var is_episode:String!
    // is selectedindex check
    var selectedIndexPath = -1
    // favourite status check
    var favourite_status:Int = 0
    //colour customise
    var inColor:Bool = false
    //click  event of fav icon
    var isClicked:Bool = false
    // movie url
    var movieUrls:String!
    
    //Fav Login Check
    var isFavCheckLogin = ""
    
    // language choose
    var langChoose:String!
    // rating
    var showrating:Int!
    
    //rating
    var rating:String!
    
    //reviews
    var reviews:String!
    
    //content_id for rating_review
    var id:String!
    // favourite button
    var checkLoginFavButton = UIButton()
    // content list array
    var contentListArray: [ContentForRate] = [ContentForRate]()
    
    //changed by Dipya for Toast and Color
    var favForColorToast:Bool = false
    
    var afterloginDownloadButtonClicked = false
    //add by durga
    // download Button
    var downloadButton: MuviDownloadButton!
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
    // alert view controller
    let alertControllerViewTag: Int = 500
    // title array
    var titles:[DataCellData] = [DataCellData]()
    // current progress
    var downloadProgress:Float!
    // response checker
    let requestIdentifier = "Download Response"
    // movie name
    var movieName = ""
    // play trailer string
    var playTraier:String!
    // is playing from download file check
    var isPlayingFromDownloadedFiles = false
    // check for offline
    var isComingFromOffline = false
    
    var ac = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    // login id check
    var isLogID: Bool = false
    
    //for airplay by dipya
    // airplay button
    var airplayButton:UIBarButtonItem!
    // airplay connected or not check
    var airplayConnected = false
    // duration check
    var totalDuration:TimeInterval = 0.0
    
    //code comment by sujit for google cast varriable
    // timer
    var timer:Timer!
    // mini view
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // remote client check
    var remoteClient:GCKRemoteMediaClient!
    // media data check
    var mediaData:String!
    // google cast button check
//    var googleCastButto:GCKUICastButton!
    // device scanner check
   // private var deviceScanner: GCKDeviceScanner
    // mediainformation
    var mediaInformation: GCKMediaInformation?
    // cast button
    var castToSwitchButton:UIButton!
    // chrome cast timer
    var chromecastTimer: Timer!
    // left bar button
    var leftBarButton: ENMBadgedBarButtonItem?
    // count variable
    var count = 0
    // notification
    var notify:String!
    // banner
    var banner = ""
    //added by sujit for chromecast
    // current track activity
    var active_track_index:String = "0"
    var posterUrl:String = ""
    var parentPosterUrls = ""
    var parentName = ""
    var Isparent = ""
    var seasonName = ""
    var seasonPoster = ""
    var seasonNumber = ""
    var structureUuid = ""
    var showPaymentPageAlert = true
    
    // Outlet for cast view
    @IBOutlet weak var Castview: ChromeCastView!
    
    var activeCasting = false
    var chromeSeason = ""
    var isUserSubscribed = false
    //variable for castdata model
    var castData: ChromcastOutputModel?
    
    var sessionId:String = ""
    var video_type:String = ""

    var fileSize = 0.0
    var isAuthorized = 0
    var series_number:String = ""
    var episodeNumber:String = ""
    var parentContentName:String = ""
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var parentPosterUrl = ""
    //AOD Miniview
    // var subView = UIView()
    
    var headerHeight = CGFloat(0.0)
    var isCacheDataShowing = false
    
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    /// This variable is used to store the related contents for a particular content.
   // var relatedcontent_array_Vod =  [RelatedContentBO]()
    var relatedcontent_array_Vod =  [RelatedContentList]()//[RelatedContentBO]()// [RelatedContentList]()//
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    var contentType:String = ""
    
    var isPotrait_vod = true
    var isPotrait_aod = true
    var alertUtility = AlertUtility()
    var video_card_enabled = 0
    var controler = Muvi6ApiController()
    
    var questionArray:[PollInfoModel] = [PollInfoModel]()
    var pollInfoArray: PollInfoModel?
    
    // Playing EndChild
    var endChildName:String = ""
    var endChildPoster:String = ""
    var endChildBanner: String = ""
    
    var cellSizeRelatedContent = CGSize(width: 0.0, height: 0.0)
    var isCellSelected = false
    var selectedContentModels:ViewAllViewModel?
    
    var isPlayVideoCalled = false

    
    @IBOutlet weak var shimmerView: UIView!
    //    var fileSize = 0.0
    
    @IBAction func sutltbutnclick(_ sender: Any) {
        DispatchQueue.main.async(execute: { () -> Void in
            if self.appD.isReadyToCast == true{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
                
                //self.SubtitleArray.append(contentsOf: )
                
                destination.SubtitleArray = Controller.SubtitleModel
                
                
                //let navigationController = Ac(rootViewController: destination)
                self.present(destination, animated: true, completion: nil)
                
            }
            else{
                print("Not connected")
            }
        })
    }
    
    
    /////
    
    
    
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appD.kGCKMediaDefaultReceiverApplicationID
    }()
    
    required init(coder aDecoder: NSCoder) {
        let filterCriteria = GCKLoggerFilter()

        super.init(coder: aDecoder)!
    }
    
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
    //data reload
    @objc func reloadContentDetails()
    {
    
        self.navController?.hideDropDownMenu()
        self.getContentDetails()
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        
        self.appD.menuShow = false
        self.navController?.hideDropDownMenu()
       
        print(UserDefaults.standard.string(forKey: "casrTrue") as Any)
        
        self.appD.allowRotate = false
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        
    }
  
    
    
    var window:UIWindow!
    var pageName: String!
    var contentParentID = ""
    var calledRootParentID = Bool()
    var parentContentUuid = ""

    override func viewDidLoad() {
        super.viewDidLoad()
     //   defaults.set("false", forKey: "subscribed")
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        //downloadButton.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        //Shimmer View
        shimmer = DetailsShimmer(frame: self.shimmerView.bounds)
        self.shimmerView.clipsToBounds = true
        self.shimmerView.addSubview(shimmer)
        self.shimmer.startShimmeringEffect()
        //self.view.addSubview(shimmer)
        setUpTableView()
        
        if UserDefaults.standard.string(forKey: "isStream") == "1"
        {
            self.streaming_restriction = 1
        }
       
        //chrome cast code
        self.Castview.castProgressbar.progress = 0.0
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        
        
//        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
//        tapBGGesture.delegate = self
//        tapBGGesture.numberOfTapsRequired = 1
//        tapBGGesture.cancelsTouchesInView = false
//        self.view.addGestureRecognizer(tapBGGesture)
        self.window = UIWindow(frame: UIScreen.main.bounds)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        if isComingFromOffline == false{
            
            actionIfPageNotComingFromOffline(rect)
            
        }
        else{
            
            self.playTraier = "playTraier"
        }
                
        setUpForNotificationObserver()
        setUpNavigationBarMenu()
        
        MuviDownloadManager.shared.delegate = self
        
        appD.contentDownloadStatus = false
    }

    
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        
        if #available(iOS 16.0, *) {
            self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
            
        } else {
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        }
        UIViewController.attemptRotationToDeviceOrientation()
        
        //if self.appD.showPIP {
        //}
        self.isPlayVideoCalled = false
        self.isDownloadClicked = false
        showPaymentPageAlert = true
        isCellSelected = false
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        GCKCastContext.sharedInstance().sessionManager.add(self)
        setUpForNotificationObserver()
        print("permalink is \(self.permalink)")
        self.getContentDetails()
        
        if (defaults.string(forKey: "Keylogin") != nil){
            if(self.isFavCheckLogin == "true"){
                self.isFavCheckLogin = "false"
                let favOperation = BlockOperation {
                    self.sendFevData(sender: self.checkLoginFavButton)
                }
                apiQueue.addOperation(favOperation)
            }
        }
        
        self.appD.allowRotate = false
       
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        
        else if (self.appD.loginPlay) {
            actionAfterPayment()
        }
        
//        if self.isDownloadClicked{
//            self.isPPVSuncsFunc(true)
//        }
        
        MuviDownloadManager.shared.delegate = self
        functionalityOfChromcastAndiniView()
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        if #available(iOS 16.0, *) {
            self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
        } else {
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        }
    }
    
    // MARK:- Initially set Table View
    fileprivate func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.tableView?.isHidden = true
        tableView.estimatedRowHeight = 44.0
        
        tableView.rowHeight = UITableView.automaticDimension

        self.tableView.register(UINib(nibName: "DetailsCell", bundle: nil), forCellReuseIdentifier: "DetailsCell")
        self.tableView.register(UINib(nibName: "DetailsPageInfo", bundle: nil), forCellReuseIdentifier: "DetailsPageInfo")
        self.tableView.register(UINib(nibName: "HeaderCell", bundle: nil), forCellReuseIdentifier: "HeaderCell")
        
        self.tableView.register(UINib(nibName: "FooterCell", bundle: nil), forCellReuseIdentifier: "FooterCell")
        
    }
    
    // MARK:- Set Up Navigation bar Items
    func setUpNavigationBarMenu() {
        self.navigationController?.navigationBar.isTranslucent = false
        
        states = [Bool](repeating: true, count: 3)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(DetailsPage.dissmiss(_:)))
        
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(DetailsPage.searchOption(_:)))
        
        searchButton.accessibilityIdentifier = "search"
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        GCKCastContext.sharedInstance().sessionManager.add(self)
//        barBu = UIBarButtonItem(customView: googleCastButto)
//        
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: googleCastButto)
//        navigationItem.leftItemsSupplementBackButton = true
        spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        
        
        let optionButton = UIButton(type: .custom)
        optionButton.setFATitleColor(color: UIColor.navBarItemColorChange())
        optionButton.setFAIcon(icon: .FABell, iconSize: 24, forState: .normal)
        optionButton.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        optionButton.addTarget(self,
                               action: #selector(DetailsPage.gotoNotification),
                               for: UIControl.Event.touchUpInside)
        
        //added by dipya for tags
        optionButton.accessibilityIdentifier = "notify_bell"
        
        let newBarButton = ENMBadgedBarButtonItem(customView: optionButton, value: "\(count)")
        newBarButton.badgeBackgroundColor = .red
        newBarButton.badgeTextColor = .white
        leftBarButton = newBarButton
        //noti_count = noti_count + 1
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            count = 0
        }
        leftBarButton?.badgeValue = "\(count)"
        
        self.getnoofunreadNotification()
        //CMS enabled by Monali
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isChromecastEnable") == "0"{
            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                navigationItem.setRightBarButtonItems([searchButton], animated: false)
            }
            else{
                navigationItem.setRightBarButtonItems([searchButton], animated: false)
            }
            
           // navigationItem.setRightBarButtonItems([leftBarButton!,searchButton], animated: false)
            
        }
        else
        {
            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
            }
            else{
                navigationItem.setRightBarButtonItems([searchButton,spaceButton], animated: false)
            }
            
           // navigationItem.setRightBarButtonItems([leftBarButton!,searchButton,barBu,spaceButton], animated: false)
            
        }
    }
    // MARK:- Call all notification observer
    fileprivate func setUpForNotificationObserver() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(DetailsPage.backButton(_:)),
                                               name: NSNotification.Name("BackButtonAction"),
                                               object: nil)
        
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(DetailsPage.PlayButtonAction(_:)),
                                               name: NSNotification.Name("PlayButtonAction"),
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(DetailsPage.AfterLoginPlay(_:)),
                                               name: NSNotification.Name("AfterLoginPlay"),
                                               object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(settingsBGTapped), name: NSNotification.Name(rawValue: "HideBar"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(settingsBGTapped), name: NSNotification.Name(rawValue: "ShowBar"), object: nil)
        
        //triggering notifiation for data reload
        NotificationCenter.default.addObserver(self, selector: #selector(reloadContentDetails), name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
        
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(DetailsPage.remoteRefreshDetails(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        //notificationIdForLogoutAll
        NotificationCenter.default.addObserver(self, selector: #selector(DetailsPage.remoteRefreshDetailsLogout(_:)), name: NSNotification.Name(rawValue: "notificationIdForLogoutAll"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.playContentAfterGuestPayment(_:)), name: NSNotification.Name(rawValue: "playContent"), object: nil)
        //Code for Badge
        NotificationCenter.default.addObserver(self, selector: #selector(reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.playVideo(_:)), name: NSNotification.Name(rawValue: "Purchase"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.Dismiss(_:)), name: NSNotification.Name(rawValue: "NoPurchase"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.getContentDetails), name: NSNotification.Name(rawValue: "reloadReview"), object: nil)
        
    }
    
    // MARK:- Initial API calls
    fileprivate func actionIfPageNotComingFromOffline(_ rect: CGRect) {
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }
        
        print("self.searchComeing:- \((self.searchComeing,self.content_types_id))")
        if self.content_types_id == "3"
        {
            if self.searchComeing == "episodeDetailsSingleTrailer"
            {
                self.movieUrls = self.trailerUrl
                self.actualUrl = URL(string: self.trailerUrl)
                self.tableView?.isHidden = false
                
                if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected{
                    print("self.appD.isReadyToCast == false / disconnented from cast/ video part")
                    
                }
                else{
                    print("streamToDevice/self.appD.isReadyToCast == true / connented from cast/ video part")
                    
                    self.streamToDevice(self.movieUrls, isTrailer: true)
                }
                
                
            }
            else
            {
                activityIndicator.startAnimating()
                print("ertyuiopertyui")
                print(self.isPPV)
                
                if self.isPPV == true
                {
                    print("self.isPPV == true")
                    self.isPPVSuncsFunc()
                }
                else
                {
                    print("self.isPPV == false")
                    self.tableView?.isHidden = true
                    
                    self.isPPVSuncsFunc()
                }
            }
        }
        else
        {
            self.getContentDetails()
        }
    }
    // MARK:- check chromecast when view will appear
    fileprivate func functionalityOfChromcastAndiniView() {
        
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(DetailsPage.update), userInfo: nil, repeats: true);
        
        
        
        if self.appD.isReadyToCast == true && self.appD.playedInChromecast
        {
             self.subView.isHidden = true
             self.audioMiniheight.constant = 0
            if  self.appD.activeCasting == true{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                
                //                self.appD.activeCasting = false
            }else{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
                //                self.appD.activeCasting = true
            }
            // self.Castview.castPlaybtn.setFAIcon(icon: .FAPause, iconSize: 40, forState: .normal)
            
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
             tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 160))
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(DetailsPage.update), userInfo: nil, repeats: true);
            
        }
            
        else {
            
            //self.Castview.castSubTitlebtn.isHidden = true
           if AudioPlayerManager.shared.isPlaying() {
                self.subView.isHidden = false
                self.audioMiniheight.constant = 60
                
                let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
                self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 65))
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
            }
            //self.Castview.isHidden = true
        }
        
        
        
        if UserDefaults.standard.string(forKey: "casrTrue") == "true"
        {
            let defa = UserDefaults.standard
            defa.setValue("false", forKey: "casrTrue")
            defa.synchronize()
        
        }
    }
    

    
    func actionAfterPayment(){
        if self.dataAarray.count > 0{
            self.appD.loginPlay = false
            self.activityIndicator.startAnimating()
            
            if appD.contentDownloadStatus {
                self.isPPVSuncsFunc(true)
                //appD.contentDownloadStatus = false
            }
            else {
                self.isPPVSuncsFunc()
            }

            return
            
                //
                //
                //                self.activityIndicator.startAnimating()
                //                return
    //            var con = false
    //            if self.dataAarray[0].freecontent == 1
    //            {
    //                con = true
    //            }else
    //            {
    //                con = false
    //            }
    //            let pv = self.dataAarray[0].isPPV
    //            let av:Bool = self.dataAarray[0].isADV!
    //
    //            if con == true{
    //
    //                self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    //                return
    //            }
    //
    //            if (con == false && pv == false && av == false){
    //
    //                self.isPPVSuncsFunc()
    //
    //
    //                self.activityIndicator.startAnimating()
    //                return
    //
    //            }
    //
    //            if(pv == true || av == true){
    //
    //                self.isPPVSuncsFunc()
    //                return
    //            }
            }
        }
   
   
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheight.constant = 60
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 65))
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheight.constant = 0
        AudioPlayerManager.shared.stop()
    }
    //playContentAfterGuestPayment
    @objc func playContentAfterGuestPayment(_ notification: NSNotification){
            if self.dataAarray.count > 0{
                
                self.isPPVSuncsFunc()
                               
                self.activityIndicator.startAnimating()
                return
                
                
    //            self.activityIndicator.startAnimating()
    //
    //            var con = false
    //            if self.dataAarray[0].freecontent == 1
    //            {
    //                con = true
    //            }else
    //            {
    //                con = false
    //            }
    //            let pv = self.dataAarray[0].isPPV
    //            let av:Bool = self.dataAarray[0].isADV!
    //
    //            if con == true{
    //
    //                self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    //                return
    //            }
    //
    //            if (con == false && pv == false && av == false){
    //
    //                self.isPPVSuncsFunc()
    //
    //
    //                self.activityIndicator.startAnimating()
    //                return
    //
    //            }
    //
    //            if(pv == true || av == true){
    //
    //                self.isPPVSuncsFunc()
    //                return
    //            }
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
        
        self.objectC.noticount(params: ["authToken": (self.appD.authToken),"device_id": deviceID], url: (self.appD.appBaseUrl) + "GetNoOfUnreadNotification") {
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
    
    
    
    
    /// startPlayingFunc : checking start of playing
    ///
    /// - Parameter notification: NSNotification
    func startPlayingFunc(_ notification: NSNotification)
    {
            self.activityIndicator.startAnimating()
            self.isPPVSuncsFunc()
            return
           // var con = false
    //        if self.dataAarray[0].freecontent == 1
    //        {
    //            con = true
    //        }else
    //        {
    //            con = false
    //        }
    //        let pv = self.dataAarray[0].isPPV
    //        let av:Bool = self.dataAarray[0].isADV!
            
    //        if con == true{
    //
    //            self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    //            return
    //        }
            
    //        if (con == false && pv == false && av == false){
    //
    //            self.isPPVSuncsFunc()
    //
    //
    //            self.activityIndicator.startAnimating()
    //            return
    //
    //        }
    //
    //        if(pv == true || av == true){
    //
    //            self.isPPVSuncsFunc()
    //            return
    //        }
        }
    
    /// This function is used to start the player playing automatically after login or register.
    ///
    /// - Parameter sender: It holds the sender Object.
    /// AfterLoginPlay : check wheather already login
    ///
    /// - Parameter sender: Any
    @objc func AfterLoginPlay(_ sender: Any){
        
        
        if isComingFromOffline == false{
        if Reachability.isConnectedToNetwork() == true {
                self.view.addSubview(activityIndicator)
                print("self.searchComeing:- \(String(describing: self.searchComeing)),\(self.content_types_id)")
                if self.content_types_id == "3"
                {
                    if self.searchComeing == "episodeDetailsSingleTrailer"
                    {
                        self.movieUrls = self.trailerUrl
                        self.actualUrl = URL(string: self.trailerUrl)
                        self.tableView?.isHidden = false
                        //  self.tableView.backgroundColor = UIColor.appbackgroundColor()
                        // self.tableView.alwaysBounceVertical = false
                        
                        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected{
                            print("self.appD.isReadyToCast == false / disconnented from cast/ video part")
                            
                            
                        }
                        else{
                            print("streamToDevice/self.appD.isReadyToCast == true / connented from cast/ video part")
                            
                            self.streamToDevice(self.movieUrls, isTrailer: true)
                        }
                        
                        
                    }
                    else
                    {
                        activityIndicator.startAnimating()
                        print("ertyuiopertyui")
                        print(self.isPPV)
                        
                        if self.isPPV == true
                        {
                            print("self.isPPV == true")
                            self.isPPVSuncsFunc()
                        }
                        else
                        {
                            print("self.isPPV == false")
                            self.tableView?.isHidden = true
                            
                            self.isPPVSuncsFunc()
                        }
                    }
                }
                else
                {
                    activityIndicator.startAnimating()
                    self.getContentDetails()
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
                self.tableView?.isHidden = true
            
                activityIndicator.stopAnimating()
                
            }
        }
        else{
            
            self.playTraier = "playTraier"
        }
        
        
        
    }
    var streamUnique = ""
    //function call
    /// reloadFavourite : favourite reload
    ///
    /// - Parameter notification: NSNotification
    @objc func reloadFavourite(_ notification: NSNotification){
        
        let dict = notification.object as! String
        print(dict)
        self.streamUnique = dict
        
        //reload page
        self.goViewFav(UIButton())
        
    }
    
    //add for ppv auto play
    /// This function is used to auto play Video.
    ///
    /// - Parameter notification: It is used for information broadcast through a notification center to all registered observers.
    
    /// playVideo : for playing video
    ///
    /// - Parameter notification: NSNotification
    @objc func playVideo(_ notification: NSNotification){
        
        
        self.tableView?.isHidden = false
        // self.tableView.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.reloadData()
        
        
        activityIndicator.startAnimating()
        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
        
    }
    
    /// This function is used todismiss the current ViewController.
    ///
    /// - Parameter notification: It is used for information broadcast through a notification center to all registered observers.
    
    @objc func Dismiss(_ notification: NSNotification){
        
        
        self.dismiss(animated: true, completion: nil)
        
    }
    
    /// This function is used to dismiss the current ViewController.
    ///
    /// - Parameter sender: It holds the sender Object.
    @objc func dissmiss(_ sender: Any)
    {
        print(isBeingPresented)
        if !isBeingPresented {
            self.dismiss(animated: true, completion: nil)
        }
        
        self.navigationController?.popViewController(animated: true)
//        DispatchQueue.main.async(execute: { () -> Void in
//
//            if self.objectC.task != nil{
//                if self.objectC.task.state == .completed || self.objectC.task.state == .running
//                {
//                    print("Satys its running")
//                    self.objectC.task.cancel()
//                }
//            }
//            //self.dismiss(animated: false, completion: nil)
//            self.navigationController?.popViewController(animated: true)
//
//        })
        
    }
    
    
    var connctn = true
    var imageView = UIImageView(frame:CGRect(x:0, y:0, width:400, height:150));
    
    /// This function is used to show the airplay button for Non-DRM Video.
    ///
    /// - Returns: It returns true while the app is connected to airplay.
    @objc func airplayChanged() -> Bool {
        
        
        if UIDevice.current.deviceType == .iPhone7
        {
            self.imageView.frame = CGRect(x:0, y:0, width:400, height:150)
        }
        else if UIDevice.current.deviceType == .iPhone6
        {
            self.imageView.frame = CGRect(x:0, y:0, width:400, height:150)
        }
        else if UIDevice.current.deviceType == .iPadAir
        {
            self.imageView.frame = CGRect(x:0, y:0, width:800, height:500)
        }
        else if UIDevice.current.deviceType == .notAvailable
        {
            if UIDevice.current.userInterfaceIdiom == .pad
            {
                self.imageView.frame = CGRect(x:0, y:0, width:800, height:500)
            }
            else
            {
                self.imageView.frame = CGRect(x:0, y:0, width:350, height:120)
            }
        }
        else if UIDevice.current.deviceType == .iPhone5S
        {
            
            self.imageView.frame = CGRect(x:0, y:0, width:350, height:120)
        }
        else{
            
            self.imageView.frame = CGRect(x:0, y:0, width:400, height:150)
        }
        
        
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        for output in currentRoute.outputs {
            
            if connctn == true{
                
                if output.portType == AVAudioSession.Port.airPlay {
                    print("Airplay Device connected with name: \(output.portName)")
                    airplayConnected = true
                    
                    imageView.image = UIImage(named:"airplay.png")
                    self.view.addSubview(imageView)
                    
                    connctn = false
                    
                }
            }
            else{
                connctn = true
                //if output.portType == AVAudioSessionPortAirPlay {
                airplayConnected = false
                
                self.imageView.removeFromSuperview()
                
                //}
            }
            
        }
        
        print("Disconnect Airplay")
        
        return airplayConnected
    }
    
    
    /// This function is used to get the number of unread notification.
    
    /// reloadnotificationcount : notification reloading
    @objc func reloadnotificationcount()  {
        let deviceID = getUniqueDeviceIdentifierAsString()
        // let deviceID = UIDevice.current.identifierForVendor!.uuidString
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
                
            })
        }
        
    }
    
    ////GetNoOfUnreadNotification
    /// noticount : notification count
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Post data in _succeeded and _msg
    func noticount(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())
        
    {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        //Data set
        
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        
        let deviceID = UIDevice.current.identifierForVendor!.uuidString//getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        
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
               
            }
        })
        
        task.resume()
    }
    
    
    
    
    /// remoteRefreshDetailsLogout : remote refresh function
    ///
    /// - Parameter no:NSNotification
    @objc func remoteRefreshDetailsLogout(_ no:NSNotification)
        
    {
        self.appD.menuShow = false
        self.activityIndicator.startAnimating()
     
        
        self.window = UIWindow(frame: UIScreen.main.bounds)
        
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
      
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.window?.rootViewController = slideMenuController
        self.window?.makeKeyAndVisible()
        mainViewController.logoutValue = true
        
        
    }
    
    
    /// This function will reload the content details in corresponding language after language is changed.
    ///
    /// - Parameter no: It is used for information broadcast through a notification center to all registered observers.
    @objc func remoteRefreshDetails(_ no:NSNotification)
        
    {
        self.appD.menuShow = false
        self.activityIndicator.startAnimating()
        
        let contentDetailsOperation = BlockOperation{
            self.getContentDetails()
        }
        apiQueue.addOperation(contentDetailsOperation)
        if(self.isFavCheckLogin == "true"){
            self.isFavCheckLogin = "false"
            let favOperation = BlockOperation {
                self.sendFevData(sender: self.checkLoginFavButton)
            }
            apiQueue.addOperation(favOperation)
        }
        
       
        
    }
    
    /// This function is used to check the subscription.
    func getContentDetailsFunc()
    {
        self.searchComeing = "detailsPagePlay"
        self.checkForSunbs()
    }
    
    func delay(_ seconds: Double, completion:@escaping ()->()) {
        let popTime = DispatchTime.now() + Double(Int64( Double(NSEC_PER_SEC) * seconds )) / Double(NSEC_PER_SEC)
        
        DispatchQueue.main.asyncAfter(deadline: popTime) {
            completion()
        }
    }
    
    
    // code comment by sujit mallick for google cast
    
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
      
        guard error == nil else { return }
       
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        
        self.remoteClient = nil
        
        // progressBarTimer.invalidate()
        self.Castview.isHidden = true
        
        
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        
        UserDefaults.standard.set(1,forKey: "indexvalue")
        sessionManager.remove(self)
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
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
    
    
    // Session Start
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session starts")
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        chk.delegate = self
        session.add(chk)
        
        GCKCastContext.sharedInstance().sessionManager.add(self)
        
        self.appD.isReadyToCast = true
        if Controller.SubtitleModel.count > 1{
            self.Castview.castSubTitlebtn.isHidden = false
            NotificationCenter.default.addObserver(self, selector: #selector(DetailsPage.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        }else{
            self.Castview.castSubTitlebtn.isHidden = true
        }
     
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
    }
    var subtitleIndex:Int = 1
    // subtitle off with notification
    @objc func subtitleoffFun(_ noti:NSNotification) {
        
        
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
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
    
    
    /// This functionis used to cast the Video on ChromeCast.
    ///
    /// - Parameters:
    ///   - urlss: It represents the Video Url or Trailer Url
    ///   - isTrailer: It represents the type of the Url whether is is a Video Url or Trailer Url.
    func streamToDevice(_ urlss:String, isTrailer:Bool) {
       
        
    }
    
    override func remoteControlReceived(with event: UIEvent?) {
        let rc = event!.subtype
        
        print("received remote control \(rc.rawValue)") // 101 = pause, 100 = play
        switch rc {
        case .remoteControlTogglePlayPause:
            NSLog("TogglePlay Pause")
            
        case .remoteControlPlay:
            NSLog("Play")
        case .remoteControlPause:
            NSLog("Pause")
            
        case .remoteControlNextTrack:
            NSLog("Next")
        default:break
        }
        
    }
    
    //Covert Time to String
    
    func stringFromTime(interval: TimeInterval) -> String {
        
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    
    // for updating nedia player
    @objc func update(){
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            self.Castview.isHidden = true
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                miniMediaViewController = context.createMiniMediaControlsViewController()
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                 let data = ChromeCastUtility.shared.getValue()
                let videoDuration = Double((content_duration?.streamDuration) ?? 0.0)//Double(data.castDuration.toSeconds())
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                
                
                self.Castview.isHidden = false
                self.Castview.castTitle.text = data.castTitle
                self.Castview.castSeason.text = data.castSeason
               
                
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
                
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                
                print("StatusMedia:- Playing")
                
                
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                
                
                self.Castview.isHidden = true
                self.Castview.castSubTitlebtn.isHidden = true
                self.miniMediaViewController = nil
                self.view.setNeedsLayout()
                // progressBarTimer.invalidate()
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                UserDefaults.standard.set(1,forKey: "indexvalue")
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                print("StatusMedia:- unknwon")
                
                
                self.Castview.castSubTitlebtn.isHidden = true
                
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
                self.appD.playedInChromecast = true
            }
            else{
                
                
                self.appD.playedInChromecast = false
                print("StatusMedia:- paused")
            }
            print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
        }
        
    }
    /// This function is used to start casting.
    ///
    /// - Parameter sender: It holds the sender Object.
    func startCasting(_ sender: AnyObject)
    {
        print("1")
        if let s = sender as? NSNotification{
            print("2")
            if  let myDict = s.userInfo as? [String:AnyObject]{
                print("3")
                if let url = myDict["url"]{
                    
                    print("Url is \(url)")
                    DispatchQueue.main.async {
                        
                        self.streamToDevice(url as! String, isTrailer: false)
                    }
                }
            }
        }
    }
    
    /// This function is used to navigate to Search ViewController for searching content.
    ///
    /// - Parameter sender: It holds the sender Object.
    @objc func searchOption(_ sender:AnyObject)
    {
        
        let defa = UserDefaults.standard
        defa.setValue("true", forKey: "casrTrue")
        defa.synchronize()
        
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        if self.appD.topViewController() != destination{
        self.navigationController?.pushViewController(destination!, animated: true)
        }
//        let navBar = UINavigationController(rootViewController: destination!)
//         navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
    }
    ///
    
    
    
    // code done by suraj... for adjusting screen orientations while playing
    
    func remoteRefresh(_ notification: NSNotification)
    {
        
        if UIDevice.current.orientation.isLandscape{
            //self.navigationController?.setNavigationBarHidden(true, animated: false)
            
            self.title = ""
            self.navigationItem.leftBarButtonItem = nil
            
            if UIDevice.current.orientation.isLandscape == true{
                self.tableView.isHidden = true
            }
            //self.player.frame.origin.y = 0
        }
        
    }
    
    
    func remoteRefresh2(_ notification: NSNotification)
    {
        if UIDevice.current.orientation.isLandscape{
            // self.title = "Details"
            let c  = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(DetailsPage.backButton(_:)))
            self.navigationItem.leftBarButtonItem =  c
        }
        
        
    }
    
    
    
    var myView:UIView!
    //santnu on dec20, 2017
    
    // Play button Action
    
    @objc func PlayButtonAction(_ sender: Any)
    {
        self.navigationController?.isNavigationBarHidden = false
        self.tableView.isScrollEnabled = true
    }
    
    var isNav:Bool! = false
    // Setting button Tapped Function
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        self.navController?.hideDropDownMenu()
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
    
   
    
    
    
    //code changed while optimising
    func logout()
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        print("login_history:\(String(describing: login_history_id))")
        
        self.objectC.callLogOut(["authToken": self.appD.authToken,"login_history_id":login_history_id!], url: self.appD.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else
                {
                    print("logout success")
                    
                    UserDefaults.standard.removeObject(forKey: "Keylogin")
                    UserDefaults.standard.removeObject(forKey: "id")
                    UserDefaults.standard.removeObject(forKey: "registeredemail")
                    UserDefaults.standard.removeObject(forKey: "subscribed")
                    UserDefaults.standard.removeObject(forKey: "loginDate")
                    UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
                    UserDefaults.standard.synchronize()
                    NSLog("Removed Key")
                    
                    //api call
                    self.getContentDetails()
                    
                }
                
            })
        }
        
    }
    
    override func canAutoRotate() -> Bool {
        
        return false
        
    }
    func formatSecondsToString(_ secounds: TimeInterval) -> String {
        let Min = Int(secounds / 60)
        let Sec = Int(secounds.truncatingRemainder(dividingBy: 60))
        return String(format: "%02d:%02d", Min, Sec)
    }
    // Outlet for backbutton
    @IBOutlet weak var backButtonItem: UIBarButtonItem!
    
    // Backbutton function
    @IBAction func backButton(_ sender: AnyObject)
    {
        

        //code by debashish
        if self.appD.isLandscape == true
        {
            UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            UIApplication.shared.setStatusBarHidden(false, with: .fade)
            UIApplication.shared.statusBarOrientation = .portrait
            self.appD.isLandscape = false
        }
        else
        {
            

            //by dipya for return from player page
            if self.isValueForBMPlayerHide == true{
                
                self.isPlayHeight = false
                self.isValueForBMPlayerHide = false
                //self.player.removeFromSuperview()
                
                
                if self.isTrail{
                    self.isPlayHeight = false
                    self.isTrail = false
                    self.tableView.reloadData()
                    // self.castConstant.constant = 30
                }
                else{
                    self.tableView.reloadData()
                    // self.dismiss(animated: false, completion: nil)
                }
                
            }
            else{
                print(isBeingPresented)
                self.dismiss(animated: false, completion: nil)
                
            }
            
        }
    }
        
    var isLiveStreamContent:Bool = false
    var playerInput:[PlayerVCInputData] = [PlayerVCInputData]()
    
    // for getting the content details
    @objc func getContentDetails()
    {
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        
        DispatchQueue.main.async { [self] in
            // Getting data from cache
            self.shimmerView.isHidden = false
            self.activityIndicator.stopAnimating()
            // self.shimmer.startShimmeringEffect()
            
            if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.ContentDetails.value + self.permalink) {
               // self.activityIndicator.startAnimating()
            }
//            let contentDetailsCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.ContentDetails.value + self.permalink)
//            if let contentDetailsData = contentDetailsCacheData  {
//                do {
//
//                    let decoder = JSONDecoder()
//                    decoder.keyDecodingStrategy = .convertFromSnakeCase
//                    let contentDetails = try decoder.decode(ContentListOutputData.self, from: contentDetailsData)
//                    let contentListResponse : ContentListOutputResponse = contentDetails.data!
//                    self.isCacheDataShowing = true
//                    self.reloadingContentDetails(contentDetailsOutput: contentListResponse)
//                } catch let myJSONError {
//                    print(myJSONError)
//                }
//            }
            
            if let contentListResponse = CacheController.shared.getContentDetailsCacheData(self.permalink) {
                self.isCacheDataShowing = true
                self.reloadingContentDetails(contentDetailsOutput: contentListResponse)
            }
            
        }
        
        ApiGateway.shared.getContentDetails(permalink) { (output, error) in
            
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.isCacheDataShowing = false
                self.reloadingContentDetails(contentDetailsOutput: output)
                
                // To get the root parent and season details
                // Without calling ppv list
                self.getRootParentId(contentUuid: self.permalink, needToCallPPVList: false) { _ in }
                
                if self.pageName == "SearchPage" {
                    //self.getRootParentId(contentUuid: self.parentContentUuid) { resultnew in
                    //Check whether content is authorized or not
                    //}
                    
                    //self.muvi_uniq_id = self.appD.contentUuid_fromSearch
                    //self.isPPVSuncsFunc(false)
                }
            } else {
                
                if error?.errorDescription == "Invalid Content"{

                    self.tableView?.isHidden = true

                    if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:con, isPushed: true)
                    }
                    else
                    {
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: "This content is not available to stream in your country", isPushed: true)
                    }
                }
                else{
                    self.tableView?.isHidden = true
                    if let con = UserDefaults.standard.string(forKey: "no_data"){
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:con, isPushed: true)
                    }
                    else
                    {
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:"No Data", isPushed: true)
                    }
                }
            }
        }
    }
    
    func reloadingContentDetails(contentDetailsOutput: ContentListOutputResponse, isCache: Bool = false) {
        self.dataAarray = contentDetailsOutput.contentList?.contentList ?? [ContentList]()
       
        //getcontentDetailsDict()
        
        self.movie_stream_uniq_id = self.dataAarray[0].videoDetails?.contentKey
        self.movieUrls = self.dataAarray[0].videoDetails?.fileUrl
        self.getRelatedContent()
        print(self.dataAarray.count)
        self.shimmerView.isHidden = true
        self.activityIndicator.stopAnimating()
        self.shimmer.stopShimmeringEffect()
        self.tableView.isHidden = false
        self.tableView.reloadData()
        
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isRatingEnable") == "1"{
            // self.ViewRatingReview()
        }
        else{
            // self.tableView.reloadData()
        }
        
//        if pageName == "SearchPage" {
//            tableView.isHidden = true
//            //self.activityIndicator.startAnimating()
//            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//                self.tableView.isHidden = false
//                self.tableView.reloadData()
//                //self.activityIndicator.stopAnimating()
//            }
//        }
//        else {
//            self.tableView.reloadData()
//        }
    }
    
    //related content fuction
    func getRelatedContent()
    {
        
        if let relatedContentResponse = CacheController.shared.getRelatedContentListCacheData(self.dataAarray[0].contentUuid ?? "") {
            self.isCacheDataShowing = true
            self.reloadingrelatedContentData(relatedContentDataOutput: relatedContentResponse)
        }
        
        ApiGateway.shared.getRelatedContentList(self.dataAarray[0].contentUuid ?? "", page: 1, perPage: 10) { (output, page, error) in
            if let output = output {
                self.reloadingrelatedContentData(relatedContentDataOutput: output)
            } else {
                if error?.errorDescription == "Invalid Content" {
                    
                    let alert = UIAlertController(title: "Alert", message:  "This content is not available to stream in your country", preferredStyle: UIAlertController.Style.alert)
                    
                    alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{ (action: UIAlertAction!) in
                        self.dismiss(animated: false, completion:nil)
                    }))
                    self.present(alert, animated: true, completion: nil)
                }
                else{
                    
                }
            }
        }
    }
    func reloadingrelatedContentData(relatedContentDataOutput: RelatedContentOutputResponse){
        
        self.relatedcontent_array_Vod = relatedContentDataOutput.relatedContentList?.relatedContentList ?? [RelatedContentList]()
        
        print("self.relatedcontent_array_Vod ::: \(self.relatedcontent_array_Vod)")
        
        if self.relatedcontent_array_Vod.count > 0{
            if self.relatedcontent_array_Vod[0].contentList.count > 0 {
                self.cellSizeRelatedContent = self.getCollectionViewCellSize(imageUrl: self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
            }
        
            if(self.cellSizeRelatedContent.width < self.cellSizeRelatedContent.height){
                self.isPotrait_vod = true
                UserDefaults.standard.set("Potrait", forKey: "CellSize_vod")
                UserDefaults.standard.synchronize()
            }
            else{
                self.isPotrait_vod = false
                UserDefaults.standard.set("Landscape", forKey: "CellSize_vod")
                UserDefaults.standard.synchronize()
            }
        
            self.tableView.reloadData()
        }
    }

    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return 3//return 5
        }else{
            return 1
        }
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
        headerView.addSubview(headerLabel)
       // headerView.backgroundColor = .red
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  nil, topConstant: 0, leftConstant: 4, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        headerLabel.font = UIFont.lblHeader()
        headerLabel.font = headerLabel.font.withSize(17)
        
        if section == 1 && relatedcontent_array_Vod.count > 0
        {
            headerLabel.text = UserDefaults.standard.string(forKey: "related_movies") ?? "Related Content(s)"
        }
    
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
       // if section == 1 || section == 2 {
       if section == 1 || section == 2 {
            return 30//44.0
        }
        return 0.0
        
    }

    
    var poster:String!
    var searchComeing:String! = ""
    var fromUGC = false
    var posterForDownload = ""
    var playButtonStatus = Bool()
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        
        let cell: UITableViewCell = UITableViewCell()
        
        if indexPath.section == 0{
            if indexPath.row == 0
            {
                let cell: HeaderCell = tableView.dequeueReusableCell(withIdentifier: "HeaderCell", for: indexPath) as! HeaderCell
                cell.delegate = self
                cell.fav_icon.setFATitleColor(color: UIColor.buttonColor())
                
                cell.playButton.accessibilityIdentifier = "play_centre"
                cell.releaseDateLabel.accessibilityIdentifier = "video_release_date"
                cell.fav_icon.accessibilityIdentifier = "favourite"
                cell.genLable.accessibilityIdentifier = "genre"
                cell.showLable.accessibilityIdentifier = "content_title"
                
                cell.playButton.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.8))
                cell.playButton.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
                
                cell.selectionStyle = .none
                cell.trailerButton.isHidden = true
                cell.trailerButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
                cell.trailerButton.backgroundColor = .buttonColor()
                cell.trailerButton.titleLabel?.numberOfLines = 2
                cell.trailerButton.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 5.0, right: 0.0)
                
                cell.trailerButton.titleLabel?.lineBreakMode = NSLineBreakMode.byWordWrapping
                cell.trailerButton.titleLabel?.textAlignment = .center
                
                
                let defaults = UserDefaults.standard
                if defaults.string(forKey: "isFavEnable") == "0"{
                    
                    cell.fav_icon.isHidden = true
                }
                else
                {
                    cell.fav_icon.isHidden = true
                }
                
                
                
                if self.dataAarray.count > 0 {
                    self.videoDurations = self.dataAarray[0].videoDetails?.duration ?? "0:00"
                    // self.releaseDate = self.dataAarray[0].contentCreatedDate!
                    
                    //                    if self.releaseDate != ""
                    //                    {
                    //                        var dat = self.releaseDate.components(separatedBy: "-")
                    //                        cell.releaseDateLabel.text = dat[0]
                    //                        cell.releaseDateLabel.font = UIFont.lblNormal()
                    //
                    //                    }
                    if self.videoDurations != ""
                    {
                        cell.durationLabel.text = self.videoDurations!
                        cell.durationLabel.font = UIFont.lblNormal()
                        
                    }
                }
                
                if self.content_types_id == "3"
                {
                    
                    if self.dataAarray.count > 0{
                        print("Favourite status coming:-\(self.favourite_status)")
                        /*  if let con = self.dataAarray[0].favourite_status
                         {
                         print("dataarrayFav:- \(self.dataAarray[0].favourite_status)")
                         if con == 1
                         {
                         cell.fav_icon.setFAIcon(icon: .FAHeart, iconSize: 30, forState: .normal)
                         
                         //changed by Dipya for Toast and Color
                         if favForColorToast{
                         self.favForColorToast = false
                         
                         }
                         }
                         else{
                         cell.fav_icon.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
                         
                         }
                         
                         }*/
                        
                    }
                    
                    self.checkLoginFavButton = (cell.fav_icon)!
                    
                    cell.trailerButton.isHidden = true
                    
                    
                    cell.headerImage.kf.setImage(with: URL(string: self.poster!))
                    
                    if self.searchComeing == "yes" || self.searchComeing == "lib"
                    {
                        cell.enabledView.isHidden = true
                        cell.headerImage.isHidden = true
                        cell.gradientOverlay.isHidden = true
                        cell.fav_icon.isHidden = true
                        cell.playButton.isHidden = true
                        cell.contentView.backgroundColor = UIColor.appbackgroundColor()
                    }
                    
                    else if self.searchComeing == "episodeDetailsSingleTrailer" && self.appD.isReadyToCast == true
                    {
                        self.tableView.isHidden = false
                        cell.showLable.text = self.name
                        cell.genLable.text = self.genre
                        cell.playButton.isHidden = true
                        cell.rating.text = self.censorRationg
                        cell.rating.font = UIFont.ratingFont()
                        cell.rating.backgroundColor = UIColor.buttonColor()
                        cell.headerImage.kf.setImage(with: URL(string: self.banner))
                        
                    } else if self.content_types_id == "3" && self.appD.isReadyToCast == false
                    {
                        cell.playButton.isHidden = true
                        
                        cell.enabledView.isHidden = true
                        cell.headerImage.isHidden = true
                        cell.gradientOverlay.isHidden = true
                        cell.fav_icon.isHidden = true
                        
                        cell.contentView.backgroundColor = UIColor.appbackgroundColor()
                    }
                    else
                    {
                        cell.playButton.isHidden = false
                    }
                    return cell
                    
                }
                else{
                    
                    if dataAarray.count > 0{
                        
                        if self.favourite_status == 1
                        {
                            cell.fav_icon.setFAIcon(icon: .FAHeart, iconSize: 30, forState: .normal)
                            
                        }
                        else{
                            cell.fav_icon.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
                            
                        }
                        
                        self.checkLoginFavButton = (cell.fav_icon)!
                        cell.fav_icon.removeTarget(nil, action: nil, for: .allEvents)
                        cell.fav_icon.addTarget(self, action: #selector(DetailsPage.goViewFav(_:)), for: .touchUpInside)
                        
                        cell.showLable.text = self.dataAarray[0].contentName
                        cell.showLable.font = UIFont.showLabel()
                        if UIDevice.current.userInterfaceIdiom == .pad
                        {
                            cell.showLable.font = cell.showLable.font.withSize(16)
                        }
                        
                        //                        if dataAarray[0].genre == "null"{
                        //                            cell.genLable.text = ""
                        //                        }
                        //                        else{
                        //                            cell.genLable.text = self.dataAarray[0].genre?.replacingOccurrences(of: ",", with: ", ")
                        //                            cell.genLable.font = UIFont.genereLabel()
                        //                        }
                        
                        //                        if cell.genLable.text == ""
                        //                        {
                        //
                        //                            cell.durationLabelTop.constant = 0
                        //
                        //                        }
                        //                        else
                        //                        {
                        //                            cell.genreLabelHeight.constant = 19
                        //                        }
                        //                        if dataAarray[0].censor_rating == "null" {
                        //                            cell.rating.text = ""
                        //                        }
                        //                        else{
                        //                            cell.rating.text = self.dataAarray[0].censor_rating
                        //                            cell.rating.font = UIFont.ratingFont()
                        //                            cell.rating.backgroundColor = UIColor.buttonColor()
                        //
                        //                        }
                        
                        if ((self.dataAarray[0].trailerDetails?.fileUrl != "") && (self.dataAarray[0].trailerDetails?.fileUrl != nil))
                        {
                            cell.trailerButton.isHidden = false
                            
                            if let con = UserDefaults.standard.string(forKey: "view_trailer"){
                                cell.trailerButton.setTitle(con, for: .normal)
                            }else{
                                cell.trailerButton.setTitle("View trailer", for: .normal)
                            }
                            cell.trailerButton.titleLabel?.font = UIFont.trailerButton()//UIFont(name: "RobotoCondensed-Bold", size: 15)
                            cell.trailerButton.layer.cornerRadius = self.appD.cornerRadius
                            cell.trailerButton.clipsToBounds = true
                            cell.trailerButton.backgroundColor = .buttonColor()
                            cell.trailerButton.titleLabel?.font = UIFont.trailerButton()
                            cell.trailerButton.layer.cornerRadius = self.appD.cornerRadius
                            cell.trailerButton.clipsToBounds = true
                            cell.trailerButton.addTarget(self, action:  #selector(DetailsPage.trailerFunc(_:)), for: .touchUpInside)
                            
                        }
                        else {
                            
                            /* if (self.dataAarray[0].isADV == false)
                             {
                             if self.dataAarray[0].is_converted == "0" && self.dataAarray[0].content_types_id == "4"
                             {
                             cell.playButton.isHidden = false
                             }
                             else if self.dataAarray[0].is_converted == "1" && self.dataAarray[0].content_types_id != "5"
                             {
                             cell.playButton.isHidden = false
                             }
                             else if self.dataAarray[0].is_converted == "1" && self.dataAarray[0].is_media_published == 1
                             {
                             cell.playButton.isHidden = false
                             }
                             else{
                             cell.playButton.isHidden = true
                             }
                             }*/
                            //                            else
                            //                            {
                            //                                cell.playButton.isHidden = true
                            //                            }
                            
                            
                            cell.trailerButton.isHidden = true
                        }
                        
                        if self.dataAarray[0].videoDetails?.fileUrl != nil && self.dataAarray[0].videoDetails?.fileUrl != "" {
                            cell.playButton.isHidden = false
                        } else {
                            cell.playButton.isHidden = true
                        }
                        
                    }
                    
                    self.tableView.alwaysBounceVertical = false
                    
                    
                    cell.enabledView.isHidden = false
                    cell.headerImage.isHidden = false
                    cell.gradientOverlay.isHidden = false
                    
                    
                    cell.contentView.backgroundColor = UIColor.appbackgroundColor()
                    
                    if UIDevice.current.orientation.isLandscape {
                        cell.headerImage.isHidden = true
                    }
                    
                    //--Anu
//                    if playButtonStatus {
//                        cell.playButton.isUserInteractionEnabled = false
//                    }
                    
                    cell.playButton.addTarget(self, action: #selector(DetailsPage.goView(_:)), for: .touchUpInside)
                    
                    
                    
                    // Comment now
                    if  self.dataAarray != nil
                    {
                        
                        if self.isPlayHeight == false
                        {
                            //code for play button hide when no video
                            if self.dataAarray.count > 0
                            {
                                //                                    cell.playButton.isHidden = false
                                //                                if (self.dataAarray[0].isADV == false)
                                //                                {
                                //                                    if self.dataAarray[0].is_converted == "0" && self.dataAarray[0].content_types_id == "4"
                                //                                    {
                                //                                        cell.playButton.isHidden = false
                                //                                    }
                                //
                                //                                    else if self.dataAarray[0].is_converted == "1" && self.dataAarray[0].is_media_published == 1 && self.dataAarray[0].content_types_id != "5"
                                //                                    {
                                //                                        cell.playButton.isHidden = false
                                //                                    }
                                //                                    else{
                                //                                        cell.playButton.isHidden = true
                                //                                    }
                                //                                }
                                //                                else
                                //                                {
                                //                                    cell.playButton.isHidden = true
                                //                                }
                            }
                            
                        }
                        
                        print("posterarray")
                        
                        if dataAarray.count > 0{
                            if self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! == ""{
                                cell.setNoImage(image: UIImage(named: "banner_preview")!)
                            }else if self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! == nil{
                                cell.setNoImage(image: UIImage(named: "banner_preview")!)
                            }
                            else{
                                
                                cell.setCustomImage(posterUrl: self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! ?? "")
                                
                                
                            }
                            //self.poster = self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl
                            self.poster = self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl
                            //                                cell.setNoImage(image: UIImage(named: "banner_preview")!)
                       /*     print("$$$$$$$$$ \(self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl) \t \(self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl)")
                            if self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! == ""{
                                
                                //named: "logo"
                                if self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl! != "" {
                                    cell.setCustomImage(posterUrl: self.dataAarray[indexPath.row].posters?.mobileApps?[0].fileUrl! ?? "")
                                } else {
                                    print("banner_preview $$$$$$$$$$")
                                    cell.setNoImage(image: UIImage(named: "banner_preview")!)
                                }
                            }
                            else{
                                
                                cell.setCustomImage(posterUrl: self.dataAarray[indexPath.row].banners?.mobileApps?[0].fileUrl! ?? "")
                                
                                
                            }*/
                            
                        }
                        
                    }
                    cell.releaseDateLabel.isHidden = true
                    cell.showLable.isHidden = true
                    cell.genLable.isHidden = true
                    cell.durationLabel.isHidden = true
                    cell.rating.isHidden = true
                    cell.releaseDateLabel.isHidden = true
                    //                    cell.trailerButton.isHidden = false
                    return cell
                }
            }
            else if indexPath.row == 1{
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "DetailsPageInfo", for: indexPath) as! DetailsPageInfo
                let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                cell.followButton.isHidden = true
                cell.nameLabel.accessibilityIdentifier = "content_title"
                cell.genreLabel.accessibilityIdentifier = "genre"
                cell.durationLabel.accessibilityIdentifier = "video_duration"
                cell.relaseYearLabel.accessibilityIdentifier = "video_release_date"
                cell.veiwTrailerButton.accessibilityIdentifier = "viewtrailer"
                
                if self.dataAarray.count > 0 {
                    self.videoDurations = self.dataAarray[0].videoDetails?.duration ?? ""
                    
                    if self.dataAarray[0].videoDetails?.isOffline == 1{
//                        if let fileUrl = self.videoData?.videoUrl,
//                           let _ = URL(string: fileUrl) {
                            cell.downloadButton.isHidden = false
//                        } else {
//                            cell.downloadButton.isHidden = true
//                        }
                        
                        if self.downloadButton != nil {
                            self.downloadButton.delegate = self
                        }

                        //======
                        let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
                        let offlineVideoContent = VideoDetailsEntity.fetchData(userId: currentUserId).first(where: {$0.movieStreamUniqueId == self.dataAarray[0].contentUuid})
                        if offlineVideoContent != nil{
                            if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
                                cell.downloadButton.status = .intermediate
                            }else{
                                cell.downloadButton.status = .downloaded
                            }
                            
                        }else{
                            cell.downloadButton.progress = 0.0
                            cell.downloadButton.status = .download
                        }
                        cell.downloadButton.movieStreamUniqueId = self.dataAarray[0].contentUuid
                        //======
                            
                    }else{
                        cell.downloadButton.isHidden = true
                    }
                    if self.videoDurations != ""
                    {
                        cell.durationLabel.isHidden = false
                        cell.durationLabel.text = self.videoDurations
                        cell.durationLabel.font = UIFont.genereLabel()
                        
                    }
                    else{
                        cell.durationLabel.isHidden = true
                    }
                    
                    if self.dataAarray[0].videoDetails != nil ||  self.dataAarray[0].videoDetails?.duration != nil{
                        cell.genreAndfollowStackView.isHidden = false
                        cell.genreLabel.isHidden = false
                    } else {
                        cell.genreAndfollowStackView.isHidden = true
                        cell.genreLabel.isHidden = true
                    }
                   
                    cell.nameLabel.text = self.dataAarray[0].contentName ?? ""
                    self.name = self.dataAarray[0].contentName ?? ""
                    cell.nameLabel.font = UIFont.headerlable().withSize(16)
                    if UIDevice.current.userInterfaceIdiom == .pad
                    {
                        cell.nameLabel.font = UIFont.headerlable().withSize(20)
                    }
                    cell.genreLabel.text = self.videoDurations
                    cell.genreLabel.backgroundColor = UIColor.clear
                }
                self.downloadButton = cell.downloadButton
                return cell
                
            }
            
            else if indexPath.row == 2 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "DetailsCell", for: indexPath) as! DetailsCell
                cell.castandcrew.accessibilityIdentifier = "cast_crew"
                
                //cell.marginConstraint.constant = 0
                // self.castConstant = cell.marginConstraint
                
                if self.dataAarray.count > 0
                {
                  
                    self.story = (self.dataAarray[0].contentDesc! as NSString).replacingOccurrences(of: "<br>", with: "")
                   
                    /*if targetName != "AeonVideo" && targetName != "ONYX"{
                     let currentSource = preparedSources(text: self.story ?? "" )[0]
                     cell.label.delegate = self
                     cell.label.setLessLinkWith(lessLink: view_less, attributes: [NSAttributedString.Key.foregroundColor:UIColor.viewMoreColor(), NSAttributedString.Key.font:UIFont.btnTitleLabel()], position: currentSource.textAlignment)
                     cell.layoutIfNeeded()
                     
                     cell.label.shouldCollapse = true
                     cell.label.textReplacementType = currentSource.textReplacementType
                     cell.label.numberOfLines = currentSource.numberOfLines
                     
                     cell.label.text = currentSource.text.htmlToString
                     }
                     else {*/
                    // cell.label.isHidden = (targetName == "MOX")
                    //cell.storyLable.isHidden = !cell.label.isHidden
                    //cell.storyLable.text = self.story
                    cell.label.text = self.story ?? ""
                    cell.label.font = UIFont.lblNormal()
                    
                    if let _ = dataAarray[0].castDetails {
                        if dataAarray[0].castDetails!.count > 0{
                            cell.castandcrew.isHidden = false
                            if let con = UserDefaults.standard.string(forKey: "cast_crew_button_title"){
                                // cell.castandcrew.backgroundColor = .buttonColor()
                                cell.castandcrew.setTitle(con, for: .normal)
                                cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                                cell.castandcrew.titleLabel?.font = UIFont.genereLabel().withSize(16)
                            }else{
                                cell.castandcrew.setTitle("Cast and Crew", for: .normal)
                                cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                                cell.castandcrew.titleLabel?.font = UIFont.genereLabel().withSize(16)
                            }
                            cell.castandcrew.removeTarget(nil, action: nil, for: .allEvents)
                            cell.castandcrew.addTarget(self, action: #selector(DetailsPage.buttonClicked), for: .touchUpInside)
                        }else{
                            cell.castandcrew.isHidden = true
                        }
                    }else{
                        cell.castandcrew.isHidden = true
                    }
                   
                    self.story = (self.dataAarray[0].contentDesc! as NSString).replacingOccurrences(of: "<br>", with: "")
                    var view_less = "View less"
                   
                    if let con = UserDefaults.standard.string(forKey: "view_less") {
                        view_less = con
                    }
                    
                    cell.label.isHidden = false
                    cell.label.font = UIFont.lblNormal()
                    cell.label.text = self.story
                    
                    if !cell.label.numoflines {
                        cell.viewLabel.isHidden = true
                    } else {
                        cell.viewLabel.isHidden = false
                    }
                   
                    if self.searchComeing == "episodeDetailsSingleTrailer" && self.appD.isReadyToCast == false {
                        cell.label.isHidden = false
                    }
                }
                
                if self.searchComeing == "episodeDetailsSingleTrailer" && self.appD.isReadyToCast == true {
                    var str1: String = self.name
                    
                    if self.story != "" {
                        str1 = self.story ?? " "
                    }
                    
                    cell.label.text = str1
                    cell.label.isHidden = false
                }
                
                let defaults = UserDefaults.standard
                if defaults.string(forKey: "isRatingEnable") == "0"{
            
                } else if self.content_types_id == "3"{
                    
                } else {
                    if self.isPlayHeight == false{
                        // cell.cosmosViewPart.isHidden = true
                    }
                   
                    //for average rating
                    if self.rating != nil{
                        if self.rating != "" {
                            let rating: Double = Double(self.rating!)!
                            // cell.cosmosViewPart.rating = rating
                        }
                        else {
                            let rating: Double = Double(0.0)
                            // cell.cosmosViewPart.rating = rating
                        }
                    }
                    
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
                        }else{
                            if let con = UserDefaults.standard.string(forKey: "add_a_review")
                            {
                                review = con
                            }else{
                                review = String("Add a Review")
                            }
                        }
                    }
                    else{
                        if let con = UserDefaults.standard.string(forKey: "add_a_review")
                        {
                            review = con
                        }else{
                            review = String("Add a Review")
                        }
                    }
                }
                
                // self.downloadButton = cell.downloadButton
                // let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.downloadContentVideo(_:)))
                //  cell.downloadButton.addGestureRecognizer(tapGesture)
                // cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
                // cell.downloadButton.isHidden = true
                
                // cell.downloadCompleteButton.isHidden = true
                if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
                    // cell.downloadButton.isHidden = true
                }
                else{
                    //isLoginAvail
                    if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1" && UserDefaults.standard.string(forKey: "isLoginAvail") == "1" {
                        if dataAarray.count > 0{
                            /* if self.dataAarray[0].download_status == 1
                             {
                             
                             if self.checkIfFileExistInOffline()
                             {
                             cell.downloadButton.isHidden = true
                             cell.downloadCompleteButton.isHidden = false
                             //                                cell.downloadCompleteButton.setFAColor(color: UIColor.buttonColor())
                             cell.downloadCompleteButton.tintColor = UIColor(hex: "#0A54A9", alpha: 1.0)
                             }
                             else{
                             cell.downloadButton.isHidden = false
                             let downStatus = self.checkDownloadStatusFromDB(streamID: self.movie_stream_uniq_id ?? "").runningStatus
                             
                             if downStatus == "Running"{
                             
                             let progress = self.checkDownloadStatusFromDB(streamID: self.movie_stream_uniq_id).currentProgress
                             
                             cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                             cell.downloadButton.setProgress(progress, animated: true)
                             }
                             
                             else if downStatus == "FINISH"{
                             cell.downloadButton.isHidden = true
                             }
                             
                             else if downStatus == "Pause"{
                             _ = self.checkDownloadStatusFromDB(streamID: self.movie_stream_uniq_id).currentProgress
                             
                             cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                             cell.downloadButton.setProgress(0.0, animated: true)
                             }
                             
                             
                             }
                             }*/
                            
                            
                        }
                    }
                    else{
                        // cell.downloadButton.isHidden = true
                    }
                }
                if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                    // cell.cosmosViewPart.isHidden = true
                }
                
               
                return cell
                //    }
            }
        }
        else if indexPath.section == 1 {
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell", for: indexPath) as! FooterCell
            let nibName = UINib(nibName: "FourthCell", bundle:nil)
            cell.myCollectionView.register(nibName, forCellWithReuseIdentifier: "FourthCell")
            cell.myCollectionView.tag = 100
            
            cell.myCollectionView.dataSource = self
            cell.myCollectionView.delegate = self
            cell.myCollectionView.reloadData()
            return cell
            
            
        }
        
        return cell
    }
    
    

    
    var isDownloadClicked = false
    @objc func showAlertForLaterPublish(){
        
        
        var video_not_published = "Video Not published yet!"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"video_not_published")
        {
            video_not_published = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: "Alert", message: video_not_published, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    

    //review button
    @objc func buttonForReview()
    {
        let defa = UserDefaults.standard
        defa.setValue("true", forKey: "casrTrue")
        defa.synchronize()
        
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "ReviewsViewController") as? ReviewsViewController
        
        destination?.id = self.id
        
        destination?.showrating = self.showrating
        
        let navigationController = UINavigationController(rootViewController: destination!)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: false, completion: nil)
        
    }
    

    //**** Calling API for View Rating ***********
    
    /// This function is used to
    func ViewRatingReview()
    {
        self.activityIndicator.startAnimating()
        
        print("View Rating Review Details Page is called")
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        
        let user_id = UserDefaults.standard.string(forKey: "id") ?? ""
        
        if self.isInternetAvailable{
            
            var contentsId:String = ""
            if let contsId = self.id
            {
                contentsId = contsId
                
            }
            self.objectC.postForRate(["authToken": self.appD.authToken,"content_id": contentsId, "user_id":user_id], url: self.appD.appBaseUrl + "ViewContentRating") { (succeeded: Bool, msg: String,_ data:[ContentForRate],_ showrating:Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    self.activityIndicator.stopAnimating()
                    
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
                        
                        self.activityIndicator.stopAnimating()
                        
                    }
                })
                
            }
        }
        else{
            self.activityIndicator.stopAnimating()
        }
        
        
    }



    
    var mlvToken = ""
    func showAlertForSuccessPayment(){
        var payment_success = "Thank you for your Payment"
        var payment_msg = "You will receive an emial with download link of the purchased content"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"payment_msg")
        {
            payment_msg = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"payment_success")
        {
            payment_success = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: payment_success, message: payment_msg  , preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    func showAlertForNoMonetisation(){
        var no_monetisation = "No Monetizzation involved with your account, please activate"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"no_monetisation")
        {
            no_monetisation = con
        }
        
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: "Alert", message: no_monetisation  , preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }

    var user_id = ""

    
    
    //by dipya for return from player page
    var isValueForBMPlayerHide = false
    
    
    // Trailor function
    @objc func trailerFunc(_ sender: UIButton)
    {
        
        self.muvi_uniq_id = self.dataAarray[0].contentUuid
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            //trilerApi called here
            self.trailerAPiCalled(self.muvi_uniq_id)
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func trailerAPiCalled(_ muvi_uniq_id:String){
        self.activityIndicator.startAnimating()
        
        self.tableView.isUserInteractionEnabled = false

        ApiGateway.shared.getTrailerMediaDetails(self.muvi_uniq_id) { (output, response) in
            if let output = output {
                self.activityIndicator.stopAnimating()
                self.tableView.isUserInteractionEnabled = true
                MuviPIPVideoPlayer.shared.destroy()
                if AudioPlayerManager.shared.isPlaying() == true{
                    AudioPlayerManager.shared.pause()
                    self.hideMiniView()
                }
                //Close video player before audio player plays
                if self.appD.pictureInPictureController != nil {
                    if self.appD.pictureInPictureController.isPictureInPictureActive {
                        self.appD.stopPIP = true
                        self.appD.pictureInPictureController.stopPictureInPicture()
                    }
                }
                let contentData = output.data?.mediaDetails.map({ return
                    MuviPlayerModel(mediadetails: $0)
                })
                self.videoData = contentData
                self.videoData?.duration = self.videoDurations ?? ""
                //  self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleDetails]()
                
                print("MYVIDEODATA:-\(self.videoData)")
                self.movieUrl = self.videoData?.hls_url
                self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                self.appD.chromeCast_title = self.dataAarray[0].contentName ?? ""
                 self.licenseUrl = self.videoData?.licenseUrl ?? ""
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
                
                self.is_offline = (self.videoData?.isOffline)!
                // self.download_status = (self.videoData?.download_status)!
                
                if self.isDownloadClicked {
                    self.isDownloadClicked = false
                    if self.videoData?.videoUrl != ""
                    {
                        self.actualUrl = URL(string: (self.videoData?.videoUrl)!)
                        if self.videoData?.isDrm == 1{
                            self.movieUrls = self.videoData?.hls_url ?? ""
                            self.video_type = "mlv"
                            
                        }
                        else{
                            self.movieUrls = self.videoData?.hls_url ?? ""
                            self.video_type = "m3u8"
                            
                        }
                        
                    }
                    return
                    
                }
                
                if self.content_types_id == "3"{
                }
                    
                else{
                    self.poster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
                }
                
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
                    playerData?.duration = self.videoDurations ?? ""
                    playerData?.contentStory = self.story ?? ""
                    self.appD.currentPlayerContentId = self.videoData?.contentUniqID ?? ""
                    self.appD.prevPlayerContentId = ""
                    self.playVideo(with: self.videoData ?? MuviPlayerModel())
                }
            } else {
                self.tableView.isUserInteractionEnabled = true
                self.activityIndicator.stopAnimating()
            }
        }
        
    }
    
    var censorRationg:String!
    var releaseDate:String!
    
    // Getting video details
    func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false) {
        
        if self.shimmerView .isHidden, !self.activityIndicator.isAnimating  {
            self.activityIndicator.startAnimating()
        }
        if self.isInternetAvailable {
            // getMediaDetails
            ApiGateway.shared.getVideoMediaDetails(self.muvi_uniq_id ?? "") { (output, error) in
                
                if let output = output {
                    self.activityIndicator.stopAnimating()
                    
                    if !isDowloadButtonclicked {
                        MuviPIPVideoPlayer.shared.destroy()
                        AudioPlayerManager.shared.pause()
                        //Close video player before audio player plays
                        if self.appD.pictureInPictureController != nil {
                            if self.appD.pictureInPictureController.isPictureInPictureActive {
                                self.appD.stopPIP = true
                                self.appD.pictureInPictureController.stopPictureInPicture()
                            }
                        }
                    }
                    if output.data?.mediaDetails?.contentAssetType == 2{
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        
                        audioModel?.contentUniqID = self.muvi_uniq_id
                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    }
                    
                    else{
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        
                        contentData?.contentUniqID = self.dataAarray[0].contentUuid!
                        self.videoData = contentData
                        
                        if isDowloadButtonclicked{
                            let downloadData = self.videoData
                            downloadData?.duration = self.videoData?.duration ?? "00:00"
                            
                            if self.videoData?.isDrm == 1{
                                self.movieUrls = self.videoData?.hls_url ?? ""
                                self.video_type = "mlv"
                            }
                            else{
                                self.movieUrls = self.videoData?.hls_url ?? ""
                                self.video_type = "m3u8"
                                
                            }
                            
                            self.checkDownloadContent(data: downloadData!)
                            
                            return
                        }
                        self.videoData?.duration = self.videoDurations ?? ""
                        //self.videoData = contentData
                        self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.dataAarray[0].contentName ?? ""
                        self.played_length = (self.videoData?.played_length) ?? ""
                        self.isResume = true
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                        
                        self.is_offline = (self.videoData?.isOffline)!
                        // self.download_status = (self.videoData?.download_status)!
                        
                        if isDowloadButtonclicked {
                            self.isDownloadClicked = false
                            let downloadData = self.videoData
                            downloadData?.duration = self.videoData?.duration ?? "00:00"
                            
                            if self.videoData?.videoUrl != ""{
                                self.actualUrl = URL(string: (self.videoData?.videoUrl)!)
                                
                                if self.videoData?.isDrm == 1{
                                    self.movieUrls = self.videoData?.hls_url ?? ""
                                    self.video_type = "mlv"
                                }
                                else{
                                    self.movieUrls = self.videoData?.hls_url ?? ""
                                    self.video_type = "m3u8"
                                }
                            }
                            
                            self.checkDownloadContent(data: downloadData!)

                            return
                            
                        } else {
                            self.isDownloadClicked = isDowloadButtonclicked
                        }
                        
                        if self.content_types_id == "3"{
                        
                        }
                        
                        else{
                            self.poster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
                        }
                        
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
                                
                            }
                            else{
                                if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg"){
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                }
                                else{
                                    self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                                }
                            }
                        }
                        else {
                            let playerData = self.videoData
                            playerData?.parentContentName = self.name
                            playerData?.childContentName = self.name
                            playerData?.duration = self.videoDurations ?? ""
                            playerData?.contentStory = self.story ?? ""
                            self.appD.currentPlayerContentId = self.videoData?.contentUniqID ?? ""
                            self.appD.prevPlayerContentId = ""
                            self.playVideo(with: self.videoData ?? MuviPlayerModel())
                        }
                    }
                }
                else {
                    print("No media data")
                    self.activityIndicator.stopAnimating()
                }
            }
        }
        else {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
            activityIndicator.stopAnimating()
        }
    }
    
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        
        if isPlayVideoCalled{
            self.tableView.isUserInteractionEnabled = true
            return
        }
        self.isPlayVideoCalled = true
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        
        MuviPIPVideoPlayer.shared.destroy()
        //Close video player before audio player plays
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        AudioPlayerManager.shared.pause()
        
        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            self.tableView.isUserInteractionEnabled = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let playerViewController = MuviPlayerViewController.shared
                playerViewController.muviPlayerData = data
                playerViewController.isComingFromOffline = false
                playerViewController.currentAudioTrack = nil
                playerViewController.code = self.PPVData?.code ?? 0
                playerViewController.modalPresentationStyle = .fullScreen
                
                DispatchQueue.main.async {
                    self.present(playerViewController, animated: true) {
                        playerViewController.initializePlayer()
                    }
                }
            }
        }
        else{
            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
        }
        
    }
    
    
    var trailerUrl:String!
    var trailerButtonClicked:String!
    var played_length:String = ""
    
    
    //changed by Satya
    
    func checkForSunbs()
    {
    //        var freeContent = 0
    //        if let con = self.dataAarray[0].freecontent{
    //            freeContent = con
    //        }
    //
    //
    //        if freeContent == 1{
    //            print("self.getVideoDetails")
    //            self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
    //            return
    //        }
            
            self.activityIndicator.startAnimating()
            self.isPPVSuncsFunc()
            return
            
        }
    
    
    // For login check
    func CheckIfUserLoggedIn(){
        let defaults = UserDefaults.standard
        
        
        let id = defaults.string(forKey: "id")
        let deviceID = UIDevice.current.identifierForVendor!.uuidString
        
        let p:Parameters = ["authToken":self.appD.authToken,"user_id":id!, "device_type":"2","device_id":deviceID]
        
        Alamofire.request(self.appD.appBaseUrl + "CheckIfUserLoggedIn", method: .post, parameters: p)
            
            .responseJSON { responds in
                debugPrint(responds)
                print(responds.result.value as Any)
                
                if let json = responds.result.value
                {
                    let dictionary:NSDictionary = json as! NSDictionary
                    
                    /*
                     {
                     "code": 200,
                     "status": "success",
                     "msg": "You have been logged out from all of our devices."
                     }
                     */
                    if dictionary["code"] as? Int == 200
                    {
                        //is_login
                        
                        if dictionary["is_login"] as? String ?? "" == "1"{
                            
                            
                            
                        }
                        else{
                            UserDefaults.standard.removeObject(forKey: "Keylogin")
                            UserDefaults.standard.removeObject(forKey: "id")
                            UserDefaults.standard.removeObject(forKey: "registeredemail")
                            UserDefaults.standard.removeObject(forKey: "subscribed")
                            UserDefaults.standard.removeObject(forKey: "loginDate")
                        }
                        
                       
                    }
                }
        }
        
    }
    
    
    
    
    //***** Button Click event to add/remove fav item ----- *******
    
    @objc func goViewFav(_ sender: UIButton)
    {
        
        if self.isInternetAvailable {
            //["permalink": permalink ?? "", "authToken": self.appD.authToken, "user_id":userId,"lang_code": (self.appD.lang)!]
            let userId = UserDefaults.standard.string(forKey: "id") ?? ""
            let jsonFileName = "getContentDetails\(permalink ?? "")\(self.appD.lang ?? "")\(userId).json"
            if Storage.fileExists(jsonFileName, in: .caches) {
                Storage.remove(jsonFileName, from: .caches)
            }
            self.sendFevData(sender: sender)
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
            self.activityIndicator.stopAnimating()
        }
   
    }
    
    //MARK:- API Call for Add To/ Remove From Favorite
    func sendFevData(sender:UIButton){
      
    }
    
    
    //****** Calling the Function ----- ******
    
    //****** Calling the Function for remove----- ******
    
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
    
    // for visiting signin Viewcontroller
    @objc func goView(_ sender: UIButton) {
        getcontentDetailsDict()
        
        appD.contentDownloadStatus = false
        
        if self.isInternetAvailable{
            self.tableView.isUserInteractionEnabled = false
            let bt = (sender as? UIButton)!
            
            UIView.animate(withDuration: 0.2 ,
                           animations: { bt.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)},
                           completion: { finish in UIView.animate(withDuration: 0.2,
                                                                  animations: {bt.transform = CGAffineTransform.identity})
            })
                
            let defaults = UserDefaults.standard
            if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
                self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                return
            }

            else{
                if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
                    self.activityIndicator.startAnimating()
                    self.muvi_uniq_id = self.dataAarray[0].contentUuid
                    
                    //Get monetization details
                    self.isPPVSuncsFunc()
                    tableView.reloadData()
                    
                    return
                }
                        
                else{
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                    
                    destination.content_types_id = String(describing: self.dataAarray[0].contentAssetType)
                    destination.permalink = self.dataAarray[0].contentParentUuid
                    destination.mainPageComing = "no"
                    destination.mainPageComing = "detailsPagePlay"
                    self.appD.muvi_id = self.dataAarray[0].videoDetails?.contentKey ?? ""
                    // self.appD.season_id = self.season_id
                    self.appD.stream_unique_id = self.dataAarray[0].videoDetails?.contentKey ?? ""
                    self.muvi_uniq_id = self.dataAarray[0].contentUuid
                    destination.muvi_uniq_id = self.dataAarray[0].contentUuid
                    destination.movie_stream_Id = self.dataAarray[0].contentParentUuid
                    // destination.isPPV = self.dataAarray[0].isPPV
                    // destination.isADV = self.dataAarray[0].isADV
                    // destination.freecontent = self.dataAarray[0].freecontent
                    destination.name = self.dataAarray[0].contentName
                    // destination.genre = self.dataAarray[0].genre
                    destination.duration = self.dataAarray[0].videoDetails?.duration
                    destination.story = self.dataAarray[0].contentDesc
                    // destination.date = self.dataAarray[0].contentCreatedDate
                    destination.rating = self.rating
                    destination.review = self.reviews
                    print("Sujit:-\(String(describing: self.showrating))")
                    destination.showrating = self.showrating
                    destination.season_id = "0"
                    
                    let navigationController = UINavigationController(rootViewController: destination)
                    navigationController.modalPresentationStyle = .fullScreen
                    present(navigationController, animated: false, completion: nil)
                }
            }
        }
        
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            
            self.tableView.isUserInteractionEnabled = true
            self.activityIndicator.stopAnimating()
        }
    }
    
    var season_id:String! = "0"
    
    // check before playing a content
    func isPPVSuncsFunc(_ isDownloadClicked: Bool = false) {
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
                    
            if isDownloadClicked {
                self.muvi_uniq_id = self.dataAarray[0].contentUuid
            }
            
            if self.muvi_uniq_id == nil {
                self.activityIndicator.stopAnimating()
                return
            }
            
            self.activityIndicator.startAnimating()
        
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.muvi_uniq_id, languageCode: "en", countryCode: "IN") { output, error in
                DispatchQueue.main.async {
                   
                    if let output = output {
                        self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                       
                        //Already purchased the content
                        if self.isAuthorized == 1{
                            self.getVideoDetails("", "", isDownloadClicked)
                        }
                        
                        //Content is not purchased
                        else if self.isAuthorized == 0 || self.isAuthorized == 2{
                            let monetizationMethods = output.data?.isAuthorized?.monetizationDetailsList?[0].monetizationMethods
                            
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
                        
                    } else if let error = error {
                            self.activityIndicator.stopAnimating()
                            if let con = UserDefaults.standard.string(forKey: "error_data_fetching"){
                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            } else {
                                self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            }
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
    
    var indexNo:Int! = 0
    // Checking current subscription
    func getSubscriptionPlans(){
        
        let param:[String:Any] = ["authToken": self.appD.authToken,"device_type":"3"]
        
        Alamofire.request("http://www.muvi.com/rest/getStudioPlanLists", parameters: param)
            .responseJSON { response in
                debugPrint(response)     // prints detailed description of all response properties
                
                if let JSON = response.result.value {
                    print("VDJSON: \(JSON)")
                    let parseJSON:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    let code = parseJSON["code"] as? Int
                    
                    if code == 424 {
                        // self.activityIndicator.stopAnimating()
                        
                        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                    }
                    if code == 457 {
                        // self.activityIndicator.stopAnimating()
                        
                        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                    }
                    if code == 200 {
                        
                        let myBoard: NSArray = parseJSON["plans"] as! NSArray
                        
                        if myBoard.count > 0{
                            
                            self.callForProfileContent()
                            self.activityIndicator.stopAnimating()
                        }
                        else{
                            
                            // self.activityIndicator.stopAnimating()
                            
                            self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                        }
                    }
                    
                }
        }
    }
    
    
    // Getting profile details
    func callForProfileContent()
    {
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        let id = defaults.string(forKey: "id")
        
        
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            self.activityIndicator.startAnimating()
            
            self.postForProfile(["authToken": appD.authToken, "email":registeredemail!, "user_id":id!], url: appD.appBaseUrl +  "getProfileDetails") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    self.activityIndicator.stopAnimating()
                    
                    if(!succeeded){
                        self.activityIndicator.stopAnimating()
                        
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            self.activityIndicator.stopAnimating()
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }
                        
                    }
                    else
                    {
                        // self.activityIndicator.stopAnimating()
                      
                        DispatchQueue.main.async(execute: { () -> Void in
                          
                            
                            self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
                            
                            
                        })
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
          
            activityIndicator.stopAnimating()
            
        }
    }
    // Post methodology for profile validation
    func postForProfile(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["email"], forHTTPHeaderField: "email")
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
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            let defaults = UserDefaults.standard
                            
                            if((parseJSON["isSubscribed"] as! Int) == 1){
                                defaults.set("true", forKey: "subscribed")
                                postCompleted(true, "Data Received")
                            }
                            else{
                                defaults.set("false", forKey: "subscribed")
                                postCompleted(false, "Data Received")
                            }
                            
                            //postCompleted(true, "Data Received")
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

    //button click for cast and crew
    @objc func buttonClicked()
    {
        
        let defa = UserDefaults.standard
        defa.setValue("true", forKey: "casrTrue")
        defa.synchronize()
                
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destination = storyboard.instantiateViewController(withIdentifier: "CastViewController") as! CastViewController
        destination.castData = self.dataAarray[0].castDetails?.map({ return
                   CastViewModel(castModel: $0)
               }) ?? [CastViewModel]()
//        destination.permalink = self.permalink!
//        destination.muvi_uniq_id = self.dataAarray[0].contentUuid
//        destination.rating = self.rating
//        destination.reviews = self.reviews
//        print(self.showrating ?? "")
//        destination.showrating = self.showrating
        
//        let navigationController = ActionBarNavController(rootViewController: destination)
//        navigationController.modalPresentationStyle = .fullScreen
//        self.present(navigationController, animated: false, completion: nil)
        self.navigationController?.pushViewController(destination, animated: true)
    }
    
    func playEndLevelChild(content: ContentList) {
        //--Anu
        //2-level content
        if content.contentLevel == 2 {
            self.Isparent = "1"
            self.appD.multipartUUIDDict[0] = content.rootParentUuid
            self.appD.multipartUUIDDict[1] = content.contentParentUuid
            self.appD.multipartUUIDDict[2] = content.contentUuid
            self.structureUuid = content.structureUuid ?? ""
        }
        //1-level content
        else if content.contentLevel == 1 {
            self.Isparent = "1"
            self.appD.multipartUUIDDict[0] = content.contentParentUuid
            self.appD.multipartUUIDDict[1] = content.contentUuid
            self.structureUuid = content.structureUuid ?? ""
        }
        
        self.content_types_id = String(describing: content.contentAssetType)
        self.muvi_uniq_id = content.contentUuid ?? ""
        let contentUuid = content.contentUuid ?? ""
        self.endChildName = content.contentName ?? ""
        self.endChildPoster = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.endChildBanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = content.banners?.mobileApps?[0].fileUrl ?? ""
        
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid ?? "")
            return
        }
            
        else{
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                DispatchQueue.main.async {
                    
                    self.activityIndicator.startAnimating()
                    //self.checkPPVSubscriptionForEndChild(contentUuid:  self.muvi_uniq_id)
                    self.isPPVSuncsFunc()
                    return
                }
            }
            else{
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                
                destination.mainPageComing = "FromRelatedContent"
                destination.muvi_uniq_id = contentUuid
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

            self.activityIndicator.startAnimating()
            
            if contentUuid == nil {
                return
            }
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: contentUuid, languageCode: "en", countryCode: "IN") { output, error in
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
                    if let output = output {
                        
                        let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                        
                        if isAuthorized == 1{
                            self.getVideoDetailsForEndChild("", contentUuid)
                        }else{
                            self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code: 0)
                        }
                        
                    //postCompleted(true, "Data Received")
                    } else if let error = error {
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        } else {
                            self.activityIndicator.stopAnimating()
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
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
    
    func playRelatedContentAudio(audioData: AudioPlayerModel) {
        
        self.appD.currentQueue.removeAll()
        
        let currentSong = QueueModel(name: self.endChildName, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "" , posterUrl: self.endChildPoster, bannerUrl: self.endChildBanner , content_types_id: "2", cast: "", 0, isLive: audioData.isLive ?? 0)
       
        self.appD.currentQueue.append(currentSong)
        
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        
        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
        
        self.subView.isHidden = false
        self.audioMiniheight.constant = 60
        // self.heightconst.constant = 62
        
        self.appD.nameAudioPlaerPage = self.endChildName
        
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        initialViewcontroller.posterUrl = self.endChildPoster
        initialViewcontroller.name = self.endChildName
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
                if let output = output {
                    self.activityIndicator.stopAnimating()
                    
                    //let x = MuviPlayerModel()
                    MuviPIPVideoPlayer.shared.destroy()
                    // AudioPlayerManager.shared.pause()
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
                        audioModel?.contentUniqID = contentUuid
                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    }else {
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = contentUuid
                        
                        self.videoData = contentData
                        //                        self.videoData?.duration = self.videoDurations ?? "00:00"
                        self.videoData?.duration = output.data?.mediaDetails?.videoDetails?.duration ?? ""
                        //self.videoData = contentData
                        self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.endChildName ?? ""
                                               self.licenseUrl = self.videoData?.licenseUrl ?? ""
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
                            playerData?.parentContentName = self.endChildName
                            playerData?.childContentName = self.endChildName
                            //                            playerData?.duration = self.videoData?.duration ?? ""
                            playerData?.contentStory = self.story ?? ""
                            self.appD.currentPlayerContentId = self.videoData?.contentUniqID ?? ""
                            self.appD.prevPlayerContentId = ""
                            self.playVideo(with: self.videoData ?? MuviPlayerModel())
                        }
                    }
                } else {
                    
                }
            }
             
        }
    }
    
    func startPlaying(_ sender:Notification)  {
        
        self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id)
        
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if indexPath.section == 0{
            if indexPath.row == 0 {
               //return headerHeight
                return UIScreen.main.bounds.size.width * 9/16
            }
            else if indexPath.row == 1{
//                if UIDevice.current.userInterfaceIdiom == .pad{
//                     return 70
//                }
//                else{
//                     return 60
//                }
                return UITableView.automaticDimension
            }
            else if indexPath.row == 2{
                if self.dataAarray.count > 0{
                    if self.dataAarray[0].contentDesc == "" && self.dataAarray[0].castDetails == nil{
                        return 0
                    }
                    return UITableView.automaticDimension
                }
                 return UITableView.automaticDimension
            }
        }else if indexPath.section == 1{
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
            
        }
        
        return .zero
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
        }else if collectionView.tag == 101{
            if self.isPotrait_aod{
                width = 120
                height = 164
            }
            else{
                width = 170
                height = 95
            }
        }
        return self.cellSizeRelatedContent
//        return CGSize(width: width, height: height);
        
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath:IndexPath)->UICollectionViewCell
    {
        
        let cell: FourthCell = collectionView.dequeueReusableCell(withReuseIdentifier: "FourthCell", for: indexPath) as! FourthCell
        cell.label.isHidden = true
        cell.label.text = self.relatedcontent_array_Vod[0].contentList[0].contentName ?? ""
        cell.image.layer.cornerRadius = self.appD.cornerRadius
        cell.image.clipsToBounds = true
        
        //self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
        cell.label.text = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentName ?? ""
        print("relatedcontent_array_Vod ::: \(relatedcontent_array_Vod)")
        if (self.relatedcontent_array_Vod.count > numOfRelatedContentToShow) && (indexPath.item == numOfRelatedContentToShow-1){
            cell.accessibilityIdentifier = "View_all_rc"
            cell.viewAllView.isHidden = false
            cell.viewAllView.backgroundColor = UIColor.gray
            cell.viewAllView.layer.cornerRadius = self.appD.cornerRadius
            cell.viewAllView.layer.masksToBounds = true
            cell.viewAllView.clipsToBounds = true
            
            cell.viewAllLabel.textColor = UIColor.white
            cell.viewAllLabel.font = .btnTitleLabel()
            cell.playIconOnCell.isHidden = true
        } else {
            cell.accessibilityIdentifier = ""
            cell.viewAllView.isHidden = true
            
            let allowedLabel = getContentLevel(structureUuid: self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? "")
            
            if allowedLabel == 3 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2 {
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
        
        cell.image.layer.cornerRadius = self.appD.cornerRadius
        cell.image.clipsToBounds = true
        cell.layer.cornerRadius = self.appD.cornerRadius
        return cell
    }
            
    var numOfRelatedContentToShow = 0
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        let rcListCount =  self.relatedcontent_array_Vod.count ?? 0
        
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
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        //if !isCellSelected{
        self.appD.multipartUUIDDict.removeAll()
        isCellSelected = true
        appD.contentDownloadStatus = false
        
        let cell = collectionView.cellForItem(at: indexPath)
        if cell?.accessibilityIdentifier == "View_all_rc" {
            //navigate to viewall page
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
            destination.permalink = self.dataAarray[0].contentUuid ?? ""
            destination.call = "4"
            destination.titleName = "Related Content(s)"
            destination.relatedContentList = self.relatedcontent_array_Vod
            self.appD.loginPlay = false
//            let navBar = ActionBarNavController(rootViewController: destination)
//            navBar.modalPresentationStyle = .fullScreen
//            self.present(navBar, animated: false)
            self.navigationController?.pushViewController(destination, animated: true)
            return
        }
        if self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid != nil {
            if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2{
                
                let allowedLabel = getContentLevel(structureUuid: self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? "")
                
                //Parent content do not have child content
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && allowedLabel == 3 && self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel != 2 {
                    let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                    destination.Isparent = self.relatedcontent_array_Vod[indexPath.item].contentList[0].isParent ?? 0
                    destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    //destination.ParentContentListForDownload = self.ParentContentList
                    destination.posterurl = self.relatedcontent_array_Vod[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl ?? ""
                    destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
                    destination.name = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentName ?? ""
                    // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
                    self.appD.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    self.navigationController?.pushViewController(destination, animated: false)
                    return
                }
                
                //Play Direct
                self.playEndLevelChild(content: self.relatedcontent_array_Vod[indexPath.item].contentList[0])
            }else{
                
                print("Play Direct")
                let destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                
                //--Anu
                //2-level content
                if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 2 {
                    destination?.Isparent = "1"
                    self.appD.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid
                    self.appD.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid
                    self.appD.multipartUUIDDict[2] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                    destination?.structureUuid =  self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                }
                //1-level content
                else if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 1 {
                    destination?.Isparent = "1"
                    self.appD.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentParentUuid
                    self.appD.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                    destination?.structureUuid =  self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                }
                
                self.navigationController?.pushViewController(destination!, animated: true)
            }
        }
        else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 && relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 &&
            relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 1 {
            let destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
            destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
            self.navigationController?.pushViewController(destination!, animated: true)
        }
        else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 && relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0 && relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2 {
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            destination.list_id = ""//self.allPlayList[indexPath.row].list_id
            destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
            destination.content_types_id = ""
            destination.posterurl = ""//self.posterUrl
            destination.episodePosterUrl = ""//self.allPlayList[indexPath.row].playlist_poster
            destination.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
            destination.name = self.name
            destination.genre = ""//self.genre
            
            self.navigationController?.pushViewController(destination, animated: false)
        }
        else if ((relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 1) && (relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 1)){
            let destination = self.storyboard!.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
            destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
            destination?.parentContentName = self.parentContentName

            //--Anu
            //Root parent
            if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 {
                self.appD.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                self.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                self.Isparent = "1"
            }
            //Sub parent
            else if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 1 {
                self.appD.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid
                self.appD.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                self.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                self.Isparent = "1"
            }
            
            self.navigationController?.pushViewController(destination!, animated: false)
        }
        else if ((relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 1) && (relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2)){
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            destination.list_id = ""
            destination.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
            destination.content_types_id = ""
            destination.posterurl = ""
            destination.episodePosterUrl = ""
            destination.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
            destination.name = self.name
            destination.genre = ""
            
            //--Anu
            //Root parent
            if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 {
                self.appD.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                destination.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                destination.Isparent = 1
            }
            //Sub parent
            else if self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 1 {
                self.appD.multipartUUIDDict[0] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].rootParentUuid
                self.appD.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                destination.structureUuid = self.relatedcontent_array_Vod[indexPath.item].contentList[0].structureUuid ?? ""
                destination.Isparent = 1
            }
            
            self.navigationController?.pushViewController(destination, animated: false)
        }
      //}
    }
    
    //
    // MARK: ExpandableLabel Delegate
    //
    
    func willExpandLabel(_ label: ExpandableLabel) {
        tableView.beginUpdates()
    }
    
    func didExpandLabel(_ label: ExpandableLabel) {
        let point = label.convert(CGPoint.zero, to: tableView)
        
        if let indexPath = tableView.indexPathForRow(at: point) as IndexPath? {
            states[indexPath.row] = false
        }
        tableView.endUpdates()
    }
    
    func willCollapseLabel(_ label: ExpandableLabel) {
        tableView.beginUpdates()
    }
    
    func didCollapseLabel(_ label: ExpandableLabel) {
        let point = label.convert(CGPoint.zero, to: tableView)
        if let indexPath = tableView.indexPathForRow(at: point) as IndexPath? {
            states[indexPath.row] = true
        }
        tableView.endUpdates()
    }
    
    
    func shouldCollapseLabel(_ label: ExpandableLabel) -> Bool {
        return true
    }
    
    // for getting purchase details
    func getPurchaseDetails(title:String, desc:String,code:Int){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
    }
    
   // var monetizationMethods: [MoneTisationModel] = [MoneTisationModel]()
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

        
        ApiGateway.shared.getMonetizationDetails("") { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    self.activityIndicator.stopAnimating()
                } else if let error = error {
                    self.activityIndicator.stopAnimating()
                    
                   self.showPurchaseAlert(code: code)
                }
            }
        }
        
    }
   
    func isSubscriptionEnable(monetizationMethods : [MonetizationMethods]?){
        
        ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
            DispatchQueue.main.async {
                if let output = output {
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
                            }
                            else if methods.monetizationCode ?? "" == "ppv"{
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
               
                print("---> \(self.structureUuid) == \(levelStructures?.structureUuid)")
                if self.structureUuid == levelStructures?.structureUuid{
                   for j in 0..<(levelStructures?.levelStructureDetail?.count)!{
                       print("--- \(levelDict[(levelStructures?.levelStructureDetail?[j].level)!]) == \(levelStructures?.levelStructureDetail?[j].levelName)")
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
                                    self.calledRootParentID = true
                                    
                                    //MARK: call ppv for root parent UUID
                                    if needToCallPPVList {
                                        self.callppvListApi()
                                    }
                                }
                            }
                        }
                        
                        self.activityIndicator?.stopAnimating()
                    
                } else if let error = error {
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
                        CacheData.saveCacheData(with: CacheOperation.cacheAPIName.childList.value + self.contentParentID, cacheJson: response)
                    }
                    
                    if let dataDict = response["data"] as? NSDictionary,
                       let childListDict = dataDict.object(forKey: "childList") as? NSDictionary,
                       let childList = childListDict.object(forKey: "child_list") as? NSDictionary {
                        
                        self.parentName = (childList.object(forKey: "content_name") as? String) ?? ""
                        self.parentUniqueId = (childList.object(forKey: "root_parent_uuid") as? String) ?? ""
                        if let parentPosters = childList.object(forKey: "posters") as? NSDictionary,
                           let mobileAppPosters = parentPosters.object(forKey: "mobile_apps") as? [NSDictionary],
                           let currentParentPoster = mobileAppPosters.first {
                            self.parentPosterUrls = (currentParentPoster.object(forKey: "file_url") as? String) ?? ""
                        }
                        
                        if let childContent = childList.object(forKey: "child_content") as? NSArray,
                           let filterContent: NSDictionary = childContent.filter({ ($0 as? NSDictionary)?.object(forKey: "content_uuid") as? String == self.dataAarray[0].contentParentUuid }).first as? NSDictionary {
                            self.seasonName = (filterContent.object(forKey: "content_name") as? String) ?? ""
                            self.seasonPoster = (filterContent.object(forKey: "file_url") as? String) ?? ""
                            self.seasonNumber = (filterContent.object(forKey: "content_uuid") as? String) ?? ""
                        }
                    }
                
                    if self.structureUuid.isEmpty {
                        postCompleted(false)
                    }
                    postCompleted(true)
                } else if let error = error {
                    postCompleted(false)
                }
            }
        }
    }
    
    func updateContentData() {
        if appD.fromSearchPage == true {
            //Parent Content - level 1
            if appD.isParent_fromSearch == "1" && !appD.rootPath.isEmpty && appD.contentParentUuid_fromSearch == appD.rootParentUuid_fromSearch {
                print("Parent Content - level 1")
                self.Isparent = "1"
                self.appD.multipartUUIDDict[0] = appD.rootParentUuid_fromSearch
                self.appD.multipartUUIDDict[1] = appD.contentUuid_fromSearch
            }
            //Child Content - level 2
            else if appD.isParent_fromSearch == "0" && !appD.rootPath.isEmpty && appD.contentParentUuid_fromSearch != appD.rootParentUuid_fromSearch {
                print("Child Content - level 2")
                self.Isparent = "1"
                self.appD.multipartUUIDDict[0] = appD.rootParentUuid_fromSearch
                self.appD.multipartUUIDDict[1] = appD.contentParentUuid_fromSearch
                self.appD.multipartUUIDDict[2] = appD.contentUuid_fromSearch
                self.structureUuid = appD.structureUuid_fromSearch
            }
        }
    }
    
    func callppvListApi(){

        var countryCode = "IN"
        
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
       
        var ppvPlanListInput : PpvPlanListInput!
       
        //Update content data if page navigated from search page
        updateContentData()
        
        if self.Isparent == "0" || self.Isparent == ""{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id ?? "", contentType: 1, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
        else{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.appD.multipartUUIDDict[0] ?? "", contentType: 2, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
        }
                
        ApiGateway.shared.getPPVPlans(input: ppvPlanListInput) { output, error in
            DispatchQueue.main.async {
                if let output = output {

                        self.activityIndicator.stopAnimating()
                        self.appD.unsubscribedPPVPlans.removeAll()
                        self.appD.subscribedPPVPlans.removeAll()
                        let ppvPlanList:[PpvPlansList] = (output.ppvPlans?.ppvPlansList)!
                        if self.Isparent == "0" || self.Isparent == "" {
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
                                }
                                if subscribePpvPlans!.count > 0{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + "_sub"
                                    
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: ppvPlan.planName ?? "", pricing_id: subscribePpvPlans![0].pricingUuid!, price_for_content: subscribePpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subscribePpvPlans![0].countryCode!, currency_code: subscribePpvPlans![0].currencyCode!, currency_symbol: subscribePpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid!: "",planLevel: subscribePpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subscribedPlanArr.count > 0{
                                    self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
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
                                }
                                if parentSubPpvPlans!.count > 0 && levelDict[0] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[0] ?? "_show") + "_sub"
                                    
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[0]!, pricing_id: parentSubPpvPlans![0].pricingUuid!, price_for_content: parentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: parentSubPpvPlans![0].countryCode!, currency_code: parentSubPpvPlans![0].currencyCode!, currency_symbol: parentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: parentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[0] ?? "_show") + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subParentUnsubPpvPlans!.count > 0 && levelDict[1] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_unsub"
                                    
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentUnsubPpvPlans![0].pricingUuid!, price_for_content: subParentUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: subParentUnsubPpvPlans![0].countryCode!, currency_code: subParentUnsubPpvPlans![0].currencyCode!, currency_symbol: subParentUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if subParentSubPpvPlans!.count > 0 && levelDict[1] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[1] ?? "_season") + "_sub"
                                   
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[1]!, pricing_id: subParentSubPpvPlans![0].pricingUuid!, price_for_content: subParentSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: subParentSubPpvPlans![0].countryCode!, currency_code: subParentSubPpvPlans![0].currencyCode!, currency_symbol: subParentSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: subParentSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[1] ?? "_season") + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if childUnsubPpvPlans!.count > 0 && levelDict[2] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_unsub"
                                  
                                    let unSubPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childUnsubPpvPlans![0].pricingUuid!, price_for_content: childUnsubPpvPlans![0].price!, is_show: 0, currency_id: "", country_code: childUnsubPpvPlans![0].countryCode!, currency_code: childUnsubPpvPlans![0].currencyCode!, currency_symbol: childUnsubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childUnsubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_unsub" : "")
                                    unSubscribedPlanArr.append(unSubPpvPlan)
                                }
                                if childSubPpvPlans!.count > 0 && levelDict[2] != nil{
                                    let ppvPlanUuid = (ppvPlan.externalPlanUuid ?? "") + (levelType[2] ?? "_episode") + "_sub"
                                   
                                    let subPpvPlan = PPVPlanListModel(id: ppvPlan.planUuid ?? "", title: levelDict[2]!, pricing_id: childSubPpvPlans![0].pricingUuid!, price_for_content: childSubPpvPlans![0].price!, is_show: 0,currency_id: "", country_code: childSubPpvPlans![0].countryCode!, currency_code: childSubPpvPlans![0].currencyCode!, currency_symbol: childSubPpvPlans![0].currencySymbol!, externalProductId: ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "",planLevel: childSubPpvPlans![0].planLevel!, outSourcePlanId: ppvPlanUuid)
                                    SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! + (levelType[2] ?? "_episode") + "_sub" : "")
                                    subscribedPlanArr.append(subPpvPlan)
                                }
                                if subscribedPlanArr.count > 0{
                                    self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                            }
                            
                        }
                        if self.showPaymentPageAlert{
                            self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                        }
                    
                } else if let _ = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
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
    
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription(title:String, desc:String,code:Int){
        self.activityIndicator.startAnimating()
        
        var countryCode = "IN"
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
         
        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
                if let output = output {
                        self.activityIndicator.stopAnimating()
                        self.appD.subscriptionPlans.removeAll()
                        SubscriptionService.shared.externalIds.removeAll()
                        
                        let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                            PlanListModel(planList: $0)
                        })
                    
                        self.appD.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                  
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
                       
                        // Get all ppv plans
                        self.callppvListApi()
                    
                        if self.showPaymentPageAlert{
                            self.sendTopaymentPage(title: title, desc: desc)
                        }
                } else if let error = error {
                        self.activityIndicator.stopAnimating()
                        self.showPurchaseAlert(code: error.errorCode)
                }
            }
        }
    }
    
    // For sending to payment page
    func sendTopaymentPage(title:String, desc:String){
        self.tableView.isUserInteractionEnabled = true
        
        self.showPaymentPageAlert = false
        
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
            
            destination.isMultipartContent = (self.Isparent == "" || self.Isparent == "0") ? false : true
            destination.singlePartUUID = self.muvi_uniq_id
            destination.contentName = self.name
            destination.structureUuid = self.structureUuid

//            if self.appD.multipartUUIDDict.count >= 2{
//                self.appD.multipartUUIDDict[2] = self.dataAarray[0].contentUuid
//            }else if self.appD.multipartUUIDDict.count == 1{
//                self.appD.multipartUUIDDict[1] = self.dataAarray[0].contentUuid
//            }else{
//                self.appD.multipartUUIDDict[0] = self.dataAarray[0].contentUuid
//            }
           
            self.appD.muvi_id = self.muvi_uniq_id
            self.appD.season_id = self.season_id
            self.appD.stream_unique_id = ""//self.movie_stream_uniq_id
            
            
            let navBar = UINavigationController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false)
                                                  
        }))
        let cancelAction = UIAlertAction(title: btnok, style:.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            self.showPaymentPageAlert = true
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    
    func getPPVSubscription(){
        
    }
    
    func randomString(length: Int) -> String {
        
        let letters : NSString = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let len = UInt32(letters.length)
        
        var randomString = ""
        
        for _ in 0 ..< length {
            let rand = arc4random_uniform(len)
            var nextChar = letters.character(at: Int(rand))
            randomString += NSString(characters: &nextChar, length: 1) as String
        }
        
        return randomString
    }

    // Alert Show After download
//    func showMessage(msg:String){
//
//        if msg == ""{
//
//            self.alertUtility.showAlertDefault(vc: self, message: "Your video has been downloaded successfully.")
//
//
//        }
//        else{
//            self.alertUtility.showAlertDefault(vc: self, message: msg)
//
//        }
//    }
    func getCurrentMillis()->Int64 {
        return Int64(Date().timeIntervalSince1970 * 1000)
    }
    
    func setAfterLoginPlay(valueSent: String){
        
        print(valueSent)
        
    }
}
//MARK:-Extension of String which allow to Display HTML data in a label or textView
//Author:Monali
extension String {
    var htmlToAttributedString: NSAttributedString? {
        guard let data = data(using: .utf8) else { return NSAttributedString() }
        do {
            return try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding:String.Encoding.utf8.rawValue], documentAttributes: nil)
        } catch {
            return NSAttributedString()
        }
    }
    var htmlToString: String {
        return htmlToAttributedString?.string ?? ""
    }
}


extension DetailsPage: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.menuShow = false
            self.activityIndicator.startAnimating()
            
            
            let contentDetailsOperation = BlockOperation{
                self.getContentDetails()
            }
            apiQueue.addOperation(contentDetailsOperation)
            
            let getUnreadNotification = BlockOperation{
                self.getnoofunreadNotification()
            }
            apiQueue.addOperation(getUnreadNotification)
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
    
    
}



//MARK:- Download Feature Started
extension DetailsPage{
    
    @objc func downloadContentVideo()  {
        print("download button working")
        if self.isInternetAvailable{
            if (defaults.string(forKey: "Keylogin") != nil){
                self.afterloginDownloadButtonClicked = true
                self.isDownloadClicked = true
                self.appD.contentDownloadStatus = true
                self.afterCheckWifiDownload(index: 0)
                
            }else{
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                destination.content_types_id = self.dataAarray[0].contentUuid
                destination.mainPageComing = "no"
                let navigationController = UINavigationController(rootViewController: destination)
                self.isDownloadClicked = true
                navigationController.modalPresentationStyle = .fullScreen
                present(navigationController, animated: false, completion: nil)
            }
        }else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func afterCheckWifiDownload(index: Int){
        getcontentDetailsDict()
        
        self.muvi_uniq_id = self.dataAarray[0].contentUuid
        self.streamUnique = self.dataAarray[0].contentUuid ?? ""
        self.movie_stream_uniq_id = self.dataAarray[0].contentUuid
        self.movieUrls = self.dataAarray[0].videoDetails?.hlsPath
        self.permalink = self.dataAarray[0].contentUuid ?? ""
        self.posterForDownload = self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? ""
        self.story = self.dataAarray[0].contentDesc
        self.videoDurations = self.dataAarray[0].videoDetails?.duration
        self.name = self.dataAarray[0].contentName ?? ""
        
//        let con = self.dataAarray[0].freecontent
//        self.appD.isContentFree = con ?? 0
//        let pv = self.dataAarray[0].isPPV
//        let av = self.dataAarray[0].isADV
        
        let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})
        
        if let downloadInex = currentDownloadIndex{
            let currentDownloadData = CurrentDownloadEntity.fetchData()[downloadInex]
            cancelDownloadAction(data: currentDownloadData)
        }
        else{
            self.isPPVSuncsFunc(true)
            
            self.activityIndicator.startAnimating()
            return
        }
    }
    func checkDownloadContent(data: MuviPlayerModel){
          // Check if user is logged in as guest user then while clicking download button we will show a alert
          if  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil  {
              self.afterloginDownloadButtonClicked = false
              self.showAlertForSuccessPayment()
          }else{
              //Show Download POP Up Here
              if data.licenseUrl != ""{
                  
                  
                  self.appD.videoDetailsModel.removeAll()
                  self.appD.videoDetailsModel = M3U8Parser.parse(url: data.hls_url ?? "")
              }else{
                  self.appD.videoDetailsModel.removeAll()
                  self.appD.videoDetailsModel = data.videoResolution?.map({ (resolution) -> videoDetails in
                    return videoDetails(resolution: resolution.resolution ?? "", url: resolution.url ?? "")
                  }) ?? [videoDetails]()
              }
              if self.appD.videoDetailsModel.count == 0{
                  print("No resolutions found !!!")
                  return
              }
              if self.appD.videoDetailsModel.count > 0 {
                  let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                  let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
                  destination.delegate = self
                  destination.currentVideoData = data
                  self.present(destination, animated: false, completion: nil)
              }
          }
      }
    
    func downloadVideo(resolution: videoDetails, videoData: MuviPlayerModel){
        var downloadContent = ContentDetailsEntityModel()
        if (self.dataAarray[0].isParent?.stringValue == "" || self.dataAarray[0].isParent?.stringValue == "0"), self.dataAarray[0].contentLevel == 0 {
            downloadContent.parentName = self.dataAarray[0].contentName
            downloadContent.permalink = self.dataAarray[0].contentUuid
            downloadContent.contentLevel = self.dataAarray[0].contentLevel
            downloadContent.contentParentUuid = self.dataAarray[0].contentParentUuid
            downloadContent.movieUniqueId = self.dataAarray[0].contentUuid
            downloadContent.movieStreamUniqueId = self.dataAarray[0].contentUuid
            downloadContent.parentPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
            downloadContent.chromeCastPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
            downloadContent.isParent = (self.dataAarray[0].isParent)?.stringValue
            downloadContent.parentBanner =  self.dataAarray[0].banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = self.dataAarray[0].contentDesc
            downloadContent.contentTypesId = "\(String(describing: self.dataAarray[0].contentAssetType ?? 0))"
        }else{
            downloadContent.parentName = (self.parentName == "") ? self.dataAarray[0].path : self.parentName
            downloadContent.permalink = self.dataAarray[0].contentUuid
            downloadContent.contentLevel = self.dataAarray[0].contentLevel
            downloadContent.contentParentUuid = self.dataAarray[0].contentParentUuid
            downloadContent.movieUniqueId = self.parentUniqueId
            downloadContent.movieStreamUniqueId = self.dataAarray[0].contentUuid
            downloadContent.parentPoster = self.parentPosterUrls
            downloadContent.isParent = (self.dataAarray[0].contentLevel?.stringValue == "1") ? "2": "1"
            downloadContent.chromeCastPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
            downloadContent.parentBanner = self.dataAarray[0].banners?.mobileApps?[0].fileUrl
            downloadContent.parentStory = self.dataAarray[0].contentDesc
            downloadContent.seasonName = self.dataAarray[0].path ?? self.seasonName
            
            downloadContent.childName = self.dataAarray[0].contentName
            downloadContent.childPoster = self.dataAarray[0].posters?.mobileApps?[0].fileUrl
            downloadContent.childStory = self.dataAarray[0].contentDesc
            downloadContent.contentTypesId = "\(String(describing: self.dataAarray[0].contentAssetType ?? 0))"
            downloadContent.seasonNumber = self.seasonNumber
            //downloadContent.seasonName = self.seasonName
            downloadContent.seasonPoster = self.seasonPoster
            downloadContent.episodeNumber = self.dataAarray[0].contentUuid
        }
        downloadContent.userId = UserDefaults.standard.string(forKey: "id")
        
        let subTitleData = videoData.subtitleData?.map({ (subtitle) -> SubtitleDetailsEntityModel in
            let currentSubtitle = SubtitleDetailsEntityModel(movieStreamUniqueId: self.dataAarray[0].contentUuid ?? "", subtitleName: subtitle.subtitleName ?? "", subtitleLangCode: subtitle.languageCode ?? "", subtitleURL: subtitle.subtitleUrl ?? "", languageType: subtitle.languageType ?? "")
            return currentSubtitle
        }) ?? [SubtitleDetailsEntityModel]()
        
        let actualFileSize = Int64(resolution.videoSize) ?? 0
        if !MuviDownloadUtility.isSpaceAvailabelforDownload(currentFileSize: actualFileSize){
            let alertController = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: "No free space available to download this content.", preferredStyle: .alert)
            let okButton = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default, handler: nil)
            alertController.addAction(okButton)
            self.present(alertController, animated: false, completion: nil)
            return
            
        }
        
        self.downloadButton.status = .intermediate
        MuviDownloadManager.shared.addDownloadTask(data: downloadContent, videoUrl: resolution.url, subtitleData: subTitleData, videoDuration: self.dataAarray[0].videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "", bandwidth: resolution.bandWidth)
        //addDownloadTask(data: downloadContent, videoUrl: resolution.url, subtitleData: subTitleData, videoDuration: self.dataAarray[0].videoDetails?.duration ?? "0:00", fileSize: resolution.videoSize, licenseToken: videoData.drmTokenForOffline ?? "" )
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
            
            CurrentDownloadEntity.deleteData(with: data)
            let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
            if let currentVideoIndex = VideoDetailsEntity.fetchData(userId: currentUserId).firstIndex(where: {$0.movieStreamUniqueId == data.contentDetails?.movieStreamUniqueId}) {
//                let currentVideo = VideoDetailsEntity.fetchData()[currentVideoIndex]
//                VideoDetailsEntity.deleteData(with:currentVideo)
            }
            MuviDownloadManager.shared.cancelDownload()
            self.downloadButton.status = .download
            self.tableView.reloadData()
        }
        let cancelAction = UIAlertAction(title: no, style: .cancel, handler: nil)
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
        
    }
    
}



        /*if self.dataAarray[0].is_media_published == 0{
            self.showAlertForLaterPublish()
            return
        }
        let defaults = UserDefaults.standard
    
        if self.isInternetAvailable{
            
            
            if (defaults.string(forKey: "Keylogin") != nil) ||  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                
                self.afterloginDownloadButtonClicked = true
                if UserDefaults.standard.bool(forKey: "download_only_wifi") {
                    if self.currentConnectivityType == ConnectivityType.wifi {
                        self.afterCheckWifiDownload(index: 0)
                    }
                    else{
                        let alertController = UIAlertController(title: "Alert", message: "Wifi not available", preferredStyle: .alert)
                        
                        // Create the actions
                        let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                            UIAlertAction in
                            NSLog("OK Pressed")
                            // self.dismiss(animated: true, completion: nil)
                        }
                        
                        
                        // Add the actions
                        alertController.addAction(okAction)
                        
                        
                        // Present the controller
                        self.present(alertController, animated: true, completion: nil)
                    }
                }
                else{
                    self.afterCheckWifiDownload(index: 0)
                }
                
                
            }
            else{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                destination.content_types_id = self.dataAarray[0].content_types_id
                destination.permalink = self.dataAarray[0].permalink
                destination.mainPageComing = "no"
                destination.mainPageComing = "detailsPagePlay"
                destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
                destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
                destination.isPPV = self.dataAarray[0].isPPV
                destination.isADV = self.dataAarray[0].isADV
                destination.freecontent = self.dataAarray[0].freecontent
                destination.name = self.dataAarray[0].name
                destination.genre = self.dataAarray[0].genre
                destination.duration = self.dataAarray[0].video_duration
                destination.story = self.dataAarray[0].story
                destination.date = self.dataAarray[0].release_date
                destination.rating = self.rating
                destination.review = self.reviews
                self.isDownloadClicked = true
                print("Sujit:-\(String(describing: self.showrating))")
                destination.showrating = self.showrating
                
                destination.season_id = "0"
                
                let navigationController = UINavigationController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                present(navigationController, animated: false, completion: nil)
                
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            //self.activityIndicator.stopAnimating()
        }
        
    }
    

    
    func getDownloadDataForDrmContent(data: MuviPlayerModel){
        
        
        let parameters: Parameters = ["authToken": self.appD.authToken,"stream_unique_id":data.streamUniqID]
        
        
        Alamofire.request(self.appD.appBaseUrl + "getMarlinBBOffline", method: .get, parameters: parameters)
            
            .responseJSON { response in
                debugPrint(response)
                //self.writeBBTokenFile()
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    
                    if dictionary["code"] as? Int == 200{
                        
                        let dataDict = dictionary["data"] as? NSDictionary ?? NSDictionary()
                        
                        let mlvUrl = dataDict["file"] as? String ?? ""
                        let token = dataDict["token"] as? String ?? ""
                        let multipleResolutions = dataDict["multiple_resolution"] as? NSArray ?? NSArray()
                        var finalMultipleResolutions    = [videoDetails]()
                        if multipleResolutions.count > 0{
                            for index in 0..<multipleResolutions.count{
                                let currentVideoResolutionData = videoDetails()
                                let currentResolution = multipleResolutions[index] as? NSDictionary ?? NSDictionary()
                                
                                if let resolution = currentResolution["resolution"] as? String{
                                    currentVideoResolutionData.resolution = resolution
                                }else if let resolution = currentResolution["resolution"] as? Int{
                                    currentVideoResolutionData.resolution = String(resolution)
                                }
                                currentVideoResolutionData.url = currentResolution["url"] as? String ?? ""
                                finalMultipleResolutions.append(currentVideoResolutionData)
                            }
                        }else{
                            let currentVideoResolutionData = videoDetails()
                            currentVideoResolutionData.resolution = "BEST"
                            currentVideoResolutionData.url = mlvUrl
                            finalMultipleResolutions.append(currentVideoResolutionData)
                        }
                        
                        self.appD.videoDetailsModel.removeAll()
                        self.appD.videoDetailsModel = finalMultipleResolutions.map({ (resolution) -> videoDetails in
                            return videoDetails(resolution: resolution.resolution, url: resolution.url)
                        })
                        
                        data.drmTokenForOffline = token
                        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                        let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
                        destination.delegate = self
                        destination.currentVideoData = data
                        self.present(destination, animated: false, completion: nil)
                    }
                    else{
                        let alertController = UIAlertController(title: "Alert", message: "No such content found", preferredStyle: .alert)
                        let okAction = UIAlertAction(title: "Yes", style: UIAlertAction.Style.default) {
                            UIAlertAction in
                            NSLog("OK Pressed")
                        }
                        
                        alertController.addAction(okAction)
                        self.present(alertController, animated: true, completion: nil)
                    }
                    
                }
                
        }
        
        
        
        
    }
    
    
    func checkDownloadContent(data: MuviPlayerModel){
        if  UserDefaults.standard.string(forKey: "UserIdForGuest") != nil && self.afterloginDownloadButtonClicked {
            self.afterloginDownloadButtonClicked = false
            self.showAlertForSuccessPayment()
        }else if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            return
        }else{
            //Show Download POP Up Here
            if data.licenseUrl != ""{
                getDownloadDataForDrmContent(data: data)
                print("DRM Video URL: \(data.videoUrl ?? "") \n \(data.chromecastLicenseUrl)")
            }else{
                self.appD.videoDetailsModel.removeAll()
                self.appD.videoDetailsModel = data.videoResolution?.map({ (resolution) -> videoDetails in
                    return videoDetails(resolution: resolution.resolution, url: resolution.url)
                }) ?? [videoDetails]()
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
                destination.delegate = self
                destination.currentVideoData = data
                self.present(destination, animated: false, completion: nil)
            }
        }
    }
    
    

    
    func cancelDownloadAction(data: CurrentDownloadEntityModel){
        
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
            
            CurrentDownloadEntity.deleteData(with: data)
            MuviDownloadManager.shared.cancelDownload()
            self.tableView.reloadData()
        }
        let cancelAction = UIAlertAction(title: no, style: .cancel, handler: nil)
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
        
    }
}*/

extension DetailsPage: VideoResolutionViewControllerDelegate{
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        if (resolution != nil && videoData != nil){
            downloadVideo(resolution: resolution!, videoData: videoData!)
        }else{
            print("data not found to download")
        }
        
    }
    
}

extension DetailsPage: MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        if dataAarray.count > 0{
            if dataAarray[0].contentUuid == content.contentDetails?.movieStreamUniqueId{
               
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

// MARK:- MuviDownloadButton Delegates
extension DetailsPage : MuviDownloadButtonDelegate{
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            print(state)
            downloadContentVideo()
            break
        case .downloading, .intermediate:
            print(state)
            if (CurrentDownloadEntity.fetchData().count > 0){
                if let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == sender.movieStreamUniqueId}) {
                    let currentDownload = CurrentDownloadEntity.fetchData()[currentDownloadIndex]
                    cancelDownloadAction(data: currentDownload)
                }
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
// Download Feature End

// Mark:- Handle Header Cell Height Dynamically

extension DetailsPage: HeaderCellDelegate{

    func updateTableView() {
        self.headerHeight = UITableView.automaticDimension
        self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    }
}

extension DetailsPage {
   
    func getcontentDetailsDict() {
        //MARK: 3-level content
        if self.dataAarray[0].contentLevel == 2 {
            self.appD.multipartUUIDDict.removeAll()
            self.appD.multipartUUIDDict[0] = self.dataAarray[0].rootParentUuid
            self.appD.multipartUUIDDict[1] = self.dataAarray[0].contentParentUuid
            self.appD.multipartUUIDDict[2] = self.dataAarray[0].contentUuid
            self.structureUuid = self.dataAarray[0].structureUuid ?? ""
            self.Isparent = "1"
        }
        //MARK: 2-level content
        else if self.dataAarray[0].contentLevel == 1 {
            self.appD.multipartUUIDDict.removeAll()
            self.appD.multipartUUIDDict[0] = self.dataAarray[0].rootParentUuid
            self.appD.multipartUUIDDict[1] = self.dataAarray[0].contentUuid
            self.structureUuid = self.dataAarray[0].structureUuid ?? ""
            self.Isparent = "1"
        }
        //MARK: Single part content
        else if self.dataAarray[0].contentLevel == 0 {
            self.appD.multipartUUIDDict.removeAll()
            self.appD.multipartUUIDDict[0] = self.dataAarray[0].contentUuid
            self.structureUuid = self.dataAarray[0].structureUuid ?? ""
            self.Isparent = "0"
        }
    }
}
                                                                                                                                                          
