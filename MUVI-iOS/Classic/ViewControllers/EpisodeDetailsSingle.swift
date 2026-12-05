//
//  EpisodeDetailsSingle.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 20/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import UserNotifications
import Muvi6APISDK

class  EpisodeDetailsSingle : UIViewController, UITableViewDataSource, UITableViewDelegate, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, ActionBarNavControllerDelegate, UIGestureRecognizerDelegate,
    GCKSessionManagerListener,GCKGenericChannelDelegate, NSURLConnectionDataDelegate
{
    var currentConnectivityType : ConnectivityType?
    // movie name
    var movieName = ""
    var sessionId:String = ""
    // use for download url
    var mlvTokenUrl:String = ""
    var video_type:String = ""
    // movie url
    var movieUrl:String!
    // alert view controller
    let alertControllerViewTag: Int = 500
    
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
    var downloadFileName = ""
    // my data
    var myData:NSMutableData = NSMutableData()
    //follow status
    var isFollowStatus:Int?
    var ac = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    // login id check
    var isLogID: Bool = false
    var followButton = UIButton()
    var isTrail = false
    var permalinkForFollow = ""
    //Shimmer view
    var shimmer: VodMultiPartShimmer!
    // var subView = UIView()
    @IBOutlet weak var subView: UIView!
    /// This variable is used to store the related contents for a particular content.
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    var relatedcontent_array_Vod =  [RelatedContentList](){
        didSet{
            self.tableView.reloadData()
        }
    }
    var levelConfigHeading: LevelConfigData?
    //checking content is free or not
    var lastseen = false
    //lastSeen variables
    var latseen_stream_uniq_id = ""
    var lastseen_series_no = "0"
    var completd_status = 0
    var stream_unique_id_Array:[StreamUniquId] = [StreamUniquId]()
    var play_all_button_clicked = false
    
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    var alertUtility = AlertUtility()
    
    //variable used for download
    var parentContentName:String = ""
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var episodeNumber = ""
    var parentPosterUrl = ""
    var fileSize = 0.0
    var isCacheDataShowing = false
    var isAuthorized = 0
    var isUserSubscribed = false
    var contentUuid = ""
    /// Level Name
    var levelName = ""
    /// This variable is used to start a queue operation
    let apiQueue = OperationQueue()
    /// This variable is used as an indicator for 1st time load
    var firstTimeLoad: Bool = false
    var pageName: String!
    
    @IBOutlet weak var widthforccbutton: NSLayoutConstraint!
    @IBOutlet weak var shimmerView: UIView!
    
    /// cast : Used for Cast
    ///
    /// - Parameters:
    ///   - channel: GCKGenericChannel
    ///   - message: String
    ///   - protocolNamespace: String
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String) {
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
        
        //channel.sendTextMessage(<#T##message: String##String#>, error: <#T##AutoreleasingUnsafeMutablePointer<GCKError?>?#>)
    }
    /// castChannelDidDisconnect : Called when cast disconnected
    ///
    /// - Parameter channel: GCKGenericChannel
    
    func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
        print("Disconnected Channel")
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        self.remoteClient = nil
        self.Castview.isHidden = true
        self.miniMediaViewController = nil
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
        
    }
    
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    // Variable used for separate page
    var libComming:String! = "no"
    // Variable used for NavigationController
    var navController:ActionBarNavController!
    // Variable used for Tapgesture
    var tapBGGesture: UITapGestureRecognizer!
    // Variable used for Menu Showing
    var menuShow: Bool = false
    // Variable used for collectionView
    var  myCollection: UICollectionView!
    // Outlet of Tableview
    @IBOutlet weak var tableView: UITableView!
    // Variable used for reuseidentifier
    var reuseIdentifier = "HeaderCell"
    // Variable used for accessing Controller()
    var objectC = Controller()
    
    // Variable used for accessing ContentDetails
    var contentDetails: ContentDetails!
    // Variable used for permalink as String
    var permalink: String?
    var structureUuid: String?
    
    // Variable used for storing trailerName
    var trailerName = ""
    // Variable used for storing finalString
    var final:String!
    //Outlet used for MiniView
    @IBOutlet weak var miniView: UIView!
    // Variable used for storing story
    var story: String?{
        didSet{
            self.tableView.reloadData()
        }
    }
    // Variable used for storing genre
    var genre: String?
    // Variable used for storing no of views
    var viewCount: String?
    // Variable used for storing videoDuration
    var videoDurations:String?
    // Variable used for storing content_types
    var content_types_id:String?
    // Variable used for storing content_types
    var content_types_id_for_relatedcontent:String?
    // Variable used for accessing Downpicker
    var picker:DownPicker!
    // Variable used as a uitextfield
    var myTextInstance:UITextField!
    // Variable used for accessing delegate class
    let appD = UIApplication.shared.delegate as! AppDelegate
    // Variable used for activityIndicator
    var activityIndicator : NVActivityIndicatorView!
    // Variable used for storing dataArray
    var dataAarray: [ContentList] = [ContentList]()
    var ParentContentList: ParentContentList?
    // var dataAarray: [ContentDetails] = [ContentDetails]()
    // Variable used for storing states array
    var states : Array<Bool>!
    // Variable used as tailer button
    var trailerB:UIButton!
    // Variable used for Navigation butoon
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // Variable used for storing language
    var langChoose:String!
    // Variable used for getting bool value for showing specfic content
    var isshowing: Bool = false
    // Variable used for stroing sesson array
    var seasonArray:[String] = [String]()
    // Variable used for castedetails array
    var castDetails:[String] = [String]()
    // Variable used for checking episode loaded or not
    var episodeLoaded = 0
    // Variable used for getting limit count
    var limitNo = 4
    // Variable used for offset
    var offset = 1
    // Variable used for getting maincontentEpisode array
//    var mainContentEpisode:[EpisodeDetailsViewModel] = [EpisodeDetailsViewModel]()
    // Variable used for getting serial number value
    var series_number:String! = ""
    // Variable used for appending data
    var appendData:Int!
    // Variable used for getting timer
    var timer:Timer!
    // Variable used for accessing minimediaViewController
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // Variable used for accessing remoteclient
    var remoteClient:GCKRemoteMediaClient!
    // Variable used for accessing mediadata
    var mediaData:String!
    // Variable used for accessing googleCastButton
//    var googleCastButto:GCKUICastButton!
    // Variable used for accessing devicescanner
    // private var deviceScanner: GCKDeviceScanner
    // Variable used for getting media information
    var mediaInformation: GCKMediaInformation?
    // Variable used for creating castToSwitchButton
    var castToSwitchButton:UIButton!
    // Variable used for getting if it coming from details page ?
    var ComeingFromDetails:String = "no"
    
    
    //variable for trailer lisenceurl
    var licenseUrl_fortrailer = ""
    //added by Dipya
    // Variable used for getting favourite status
    var favourite_status:Int!
    // Variable used for colour customise
    var inColor:Bool = false
    // Variable used for click  event of fav icon
    var isClicked:Bool = false
    //Fav Login Check
    var isFavCheckLogin = "false"
    // rating show/hide
    var showrating:Int!
    //Follow Login Check
    var isFollowCheckLogin = "false"
    // response checker
    let requestIdentifier = "Download Response"
    
    //rating
    var rating:String!
    
    //reviews
    var reviews:String!
    
    //content_id for rating_review
    var id:String!
    // Variable used for checking fav Button
    var checkLoginFavButton = UIButton()
    //Variable used for checking follow button
    var checkLoginFollowButton = UIButton()
    // Variable used for getting video status
    var isPlayHeight:Bool = false
    // Variable used for getting content list array
    var contentListArray: [ContentForRate] = [ContentForRate]()
    // Variable used for getting episode value
    var is_episode:String!
    // Variable used for checking wheather its a free content or not
    var isFreeContent:Int = 0
    // Variable used for getting censor rating
    var censorRationg = ""
    // Variable used for getting  release date
    var releaseDate:String!
    //for trailerData
    var trailerData: MuviPlayerModel?
    //for trailerData
    var lastseenData: LastSeenModel?
    //changed by Dipya for Toast and Color
    // Variable used for favourite toast color
    var favForColorToast:Bool = false
    // Variable used for knowing ppv or not
    var isPPV:Bool!
    // Variable used for getting muvi_uniq_id
    var muvi_uniq_id:String = ""
    // Variable used for getting  movie_stream_uniq_id
    var movie_stream_uniq_id:String = ""
    // Variable used for getting session_id
    var season_id = "0"
    // Variable used for getting poster details
    var poster = ""
    // Variable used for getting serach coming string
    var searchComeing:String! = "no"
    // Variable used for getting leftbarButton
    var leftBarButton: ENMBadgedBarButtonItem?
    // Variable used for getting notification
    var notify:String!
    // Variable used for getting count value
    var count = 0
    // Variable used for getting wheather it comes from watch mode or not ?
    var isComingFromWatch = false
    
    var ParentContentListForDownload: ParentContentList?
    
    // Variable used for chromecasttimer value
    var chromecastTimer:Timer!
    // Variable used for getting active_track index value
    var active_track_index:String = "0"
    // outlet for layoutconstraints
    @IBOutlet weak var heightconsubtlt: NSLayoutConstraint!
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    /// This variable is used to hold the total number of episodes in a list
    var itemCount:Int = 0
    //change by sujit for chromecast cast and play
    //chrome cast new player
    @IBOutlet weak var Castview: ChromeCastView!
    var castData: ChromcastOutputModel?
    //var for Cromecast playpause
    var activeCasting = false
    var chromeSeason = ""
    // Variable used for stroing streamid array
    var StreamidArray:[String] = [String]()
    var video_card_enabled = 0
    //=====
    /// It holds the status for view more button; 0-> Hide, 1-> UnHide (View More), 2-> UnHide (ViewLess)
    var viewMoreButtonStatus: Int = 1
    
    var willAutoLoadEnabled: Bool = false
    
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    
    var cellSizeChild = CGSize(width: 0.0, height: 0.0)
    var cellSizeRelatedContent = CGSize(width: 0.0, height: 0.0)
    
    //name from language of follow and unfollow button
    let followTitle = UserDefaults.standard.string(forKey: "follow") ?? "Follow"
    let UnfollowTitle = UserDefaults.standard.string(forKey: "following") ?? "Following"
    // for name
    var name = ""
    
    var isPotrait_vod = true
    var isPotrait_aod = true
    var isPotrait_child = true
    /// Playing EndLevel Child
    var endLevelChildName:String = ""
    var endLevelChildPoster:String = ""
    var endLevelChildBanner:String = ""
    var rootParentUUIDDict = ""
    var Isparent = ""
    
    // outlet for subtitle button click
    @IBAction func sutltbutnclick(_ sender: Any) {
        DispatchQueue.main.async(execute: { () -> Void in
            if self.appD.isReadyToCast == true{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
                
                //self.SubtitleArray.append(contentsOf: )
                
                destination.SubtitleArray = Controller.SubtitleModel
                
                //let navigationController = Ac(rootViewController: destination)
                self.present(destination, animated: true, completion: nil)
            }else{
                print("Not connected")
            }
        })
    }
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
    
    
    
    override func canAutoRotate() -> Bool {
        return false
    }
    
    
    
    var window:UIWindow!
    
    override func viewWillAppear(_ animated: Bool) {
        //        let statusBar: UIView = UIApplication.shared.value(forKey: "statusBar") as! UIView
        //        statusBar.isHidden = false
        self.isDownloadClicked = false
        self.reloadnotificationcount()
        
        self.appD.allowRotate = false
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        GCKCastContext.sharedInstance().sessionManager.add(self)
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        self.tableView.layoutIfNeeded()
        ///Uncomment this code when we implement last seen
        //        if self.appD.lastseen == true {
        //
        //            self.appD.loginPlaySingle = false
        //            self.callGetLastSeenDetilsApi(self.muvi_uniq_id)
        //
        //            return
        //        }
        //this condition is used for dismiss when we click on download then make payment (only for guest user)
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            self.isPPVSuncsFunc()
            return
        }
        else if (self.appD.loginPlaySingle) {
            self.appD.loginPlaySingle = false
           
            self.isPPVSuncsFunc()
            
           // self.activityIndicator.startAnimating()
//            if dataAarray.count > 0 {
//                //let con = self.dataAarray[0].freecontent
//
//                var pv = 0
//                if self.dataAarray[0].isPPV == true
//                {
//                    pv = 1
//                }else
//                {
//                    pv = 0
//                }
//                var av = 0
//
//                if self.dataAarray[0].isADV == true
//                {
//                    av = 1
//                }else
//                {
//                    av = 0
//                }
//
//                if con == 1{
//                    print("self.getVideoDetails")
//                    self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id, self.isDownloadClicked)
//                    return
//                }
//
//                if (con == 0 && pv == 0 && av == 0){
//
//                    self.isPPVSuncsFunc(self.isDownloadClicked)
//
//
//                    self.activityIndicator.startAnimating()
//                    return
//
//                }
//
//                if(pv == 1 || av == 1){
//                    print("SuncSunc")
//
//                    self.isPPVSuncsFunc(self.isDownloadClicked)
//                    return
//                }
//
//            }
            
        }
        
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
      //  chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(EpisodeDetailsSingle.update), userInfo: nil, repeats: true);
        if self.appD.isReadyToCast == true && self.appD.playedInChromecast{
            self.subView.isHidden = true
            self.audioMiniheight.constant = 0
            if  self.appD.activeCasting == true{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                
                //                self.appD.activeCasting = false
            }else{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
                //                self.appD.activeCasting = true
            }
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(EpisodeDetailsSingle.update), userInfo: nil, repeats: true);
            
        }
            
        else {
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
            self.Castview.isHidden = true
            self.Castview.castSubTitlebtn.isHidden = true
            if AudioPlayerManager.shared.isPlaying() {
                self.subView.isHidden = false
                self.audioMiniheight.constant = 60
                self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 65))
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
            }
        }
        
        UserDefaults.standard.removeObject(forKey: "casrTrue")
        if self.myCollection != nil{
            self.myCollection.reloadData()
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
            
            //            self.appD.activeCasting = false
        }else{
            if self.remoteClient != nil {
                
                self.remoteClient.pause()
                self.Castview.castPlaybtn.setImage(UIImage(named: "castplaybtn"), for: .normal)
                
                //                self.appD.activeCasting = true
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
       
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        UserDefaults.standard.set(true, forKey: "isSerialNumber")
        if Storage.fileExists("episodeDetails\(permalink ?? "")\(self.series_number ?? "")\(String(self.offset) )\(self.langChoose ?? "").json", in: .caches) {
            
            self.offset = UserDefaults.standard.integer(forKey: "episodeDetails\(permalink ?? "")\(self.appD.lang ?? "")")
        }
        
        //self.window = UIWindow(frame: UIScreen.main.bounds)
        self.view.window?.backgroundColor = UIColor.appbackgroundColor()
        // self.navigationController?.navigationBar.tintColor = UIColor.white
        GCKCastContext.sharedInstance().sessionManager.add(self)
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for:
            UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.Castview.castSeason.font = UIFont.showLabel()
        self.tableView.tag = 0
        self.tableView.isHidden = true
        self.navigationController?.navigationBar.isTranslucent = false
        
        // self.navigationController?.navigationBar.tintColor = UIColor.navBarColor()
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        //navController.setMenuList(["LogIn", "Register", "Language"])
        
        states = [Bool](repeating: true, count: 3)
       
        tableView.estimatedRowHeight = 44.0
        tableView.rowHeight = UITableView.automaticDimension
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 8
        } else {
            // Fallback on earlier versions
        }
        
        self.tableView.register(UINib(nibName: "DetailsCell", bundle: nil), forCellReuseIdentifier: "DetailsCell")
        self.tableView.register(UINib(nibName: "DetailsPageInfo", bundle: nil), forCellReuseIdentifier: "DetailsPageInfo")
        self.tableView.register(UINib(nibName: "HeaderCell", bundle: nil), forCellReuseIdentifier: "HeaderCell")
                
        self.tableView.register(UINib(nibName: "FooterCells", bundle: nil), forCellReuseIdentifier: "FooterCells")
        self.tableView.register(UINib(nibName: "FooterCell", bundle: nil), forCellReuseIdentifier: "FooterCell")
        NotificationCenter.default.addObserver(self, selector: #selector(self.playContentAfterGuestPayment(_:)), name: NSNotification.Name(rawValue: "playContent"), object: nil)
     
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(EpisodeDetailsSingle.dissmiss(_:)))
        
        navigationItem.setLeftBarButton(button2, animated: false)
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
       // activityIndicator.startAnimating()
        //ShimmerView
        shimmer = VodMultiPartShimmer(frame: self.shimmerView.bounds)
        self.shimmerView.clipsToBounds = true
        self.shimmerView.addSubview(shimmer)
        self.shimmer.startShimmeringEffect()
        //self.view.addSubview(shimmer)
        
        if self.searchComeing == "lib" || self.searchComeing == "watch"{
            self.isPPVSuncsFunc()
        }
        else{
            self.getContentDetails()
            
        }
        
        
//        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
//        tapBGGesture.delegate = self
//        tapBGGesture.numberOfTapsRequired = 1
//        tapBGGesture.cancelsTouchesInView = false
//        self.view.addGestureRecognizer(tapBGGesture)
        
        //        button4 = UIBarButtonItem(image: UIImage(named: "option"), style: .plain, target: self, action: #selector(EpisodeDetailsSingle.showMenu(_:)))
        button1 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(EpisodeDetailsSingle.searchOption(_:)))
        
        //added by dipya for tags
        button1.accessibilityIdentifier = "search"
        
        
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: googleCastButto)
//        
//        //added by dipya for tags
//        //        barBu.accessibilityLabel = "chromecast"
//        
//        
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: googleCastButto)
//        navigationItem.leftItemsSupplementBackButton = true
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        
        let button4 = UIButton(type: .custom)
        button4.setFATitleColor(color: UIColor.navBarItemColorChange())
        button4.setFAIcon(icon: .FABell, iconSize: 24, forState: .normal)
        button4.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        button4.addTarget(self,
                          action: #selector(EpisodeDetailsSingle.gotoNotification),
                          for: UIControl.Event.touchUpInside)
        
        //added by dipya for tags
        button4.accessibilityIdentifier = "notify_bell"
        
        
        let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(count)")
        newBarButton.badgeBackgroundColor = .red
        newBarButton.badgeTextColor = .white
        leftBarButton = newBarButton
        //count = count + 1
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
            count = 0
        }
        leftBarButton?.badgeValue = "\(count)"
        
        //CMS enabled by Monali
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isChromecastEnable") == "0"{
            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                navigationItem.setRightBarButtonItems([button1], animated: false)
            }
            else{
                navigationItem.setRightBarButtonItems([button1], animated: false)
            }
            
            
        }
        else
        {
            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                navigationItem.setRightBarButtonItems([button1,spaceButton], animated: false)
            }
            else{
                navigationItem.setRightBarButtonItems([button1,spaceButton], animated: false)
            }
            
            
        }
        //triggering notifiation for data reload
        NotificationCenter.default.addObserver(self, selector: #selector(reloadContentDetails), name: NSNotification.Name(rawValue: "dismiss"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        NotificationCenter.default.addObserver(self, selector: #selector(EpisodeDetailsSingle.remoteRefresh(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(EpisodeDetailsSingle.remoteRefreshDetailsLogout(_:)), name: NSNotification.Name(rawValue: "notificationIdForLogoutAll"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(startPlayingEpisodePageFunc), name: NSNotification.Name(rawValue: "startPlayingEpisode Page"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.getContentDetails), name: NSNotification.Name(rawValue: "reloadReview"), object: nil)
        
        
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        self.firstTimeLoad = true
        self.viewMoreButtonStatus = 0
        
        if UserDefaults.standard.integer(forKey: "logOutStatus") == 1{
            UserDefaults.standard.removeObject(forKey: "FollowStatusForMultiPart\(self.id ?? "")")
            UserDefaults.standard.synchronize()
        }

        if #available(iOS 15.0, *) {
            self.tableView .sectionHeaderTopPadding = 0.0
        } else {
            // Fallback on earlier versions
        }
    }
    
    //playContentAfterGuestPayment
    @objc func playContentAfterGuestPayment(_ notification: NSNotification){
        self.activityIndicator.startAnimating()

    }

    
    
    var posterUrl:String = ""
    //var name:String = ""
    //var genre:String = ""
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheight.constant = 60
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheight.constant = 0
        AudioPlayerManager.shared.stop()
    }
    
    /// This function is used to go to notification page
    @objc func gotoNotification(){
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "Notificationn") as! Notificationn
        let navigationController = UINavigationController(rootViewController: destination)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: false, completion: nil)
    }
    
    /// This function is used to dismiss the current View Controller.
    ///
    /// - Parameter sender: It holds the sender object.
    @objc func dissmiss(_ sender: Any)
    {
        appD.fromBack = true
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @objc func startPlayingEpisodePageFunc()
    {
        
    }
    
    /// This function is used to get the Purchase Details.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the Description for Alert.
    ///   - code: It is used to set the Code.
    func getPurchaseDetails(title:String, desc:String,code:Int){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
        // self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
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
        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.isSubscriptionEnable(title: title, desc: desc, code: code)
             //   self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)

            } else {
                self.showPurchaseAlert(code: code)
            }
        }
   
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))

        headerView.addSubview(headerLabel)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  nil, topConstant: 0, leftConstant: 4, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        headerLabel.font = UIFont.lblHeader()
        headerLabel.font = headerLabel.font.withSize(17)
        if (section == 3) && (self.ParentContentList?.childContent?.count) ?? 0 > 0 {
            
            if self.ParentContentList?.contentLevel == 0{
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
                                if level == 1 && self.ParentContentList?.structureUuid == levelStructures?.structureUuid{
                                    print("level number ::\(levelStructures?.levelStructureDetail?[j].levelName)")
                                    headerLabel.text = " " + (levelStructures?.levelStructureDetail?[j].levelName)!
                                    levelName = (levelStructures?.levelStructureDetail?[j].levelName)!
                                }else{
                                    //headerLabel.text = " " +  "Season"
                                }
                            }
//                            for j in 0..<(self.levelConfigHeading?.levelStructures![i].levelStructureDetail?.count)!{
//                                print("level number ::\(levelConfigHeading?.levelStructures?[i].levelName)")
//                            }
//                            if level == 1{
//                                // let hh = levelConfigHeading?.levelConfigDtos?[i].levelName
//                                print("level number ::\(levelConfigHeading?.levelStructures?[i].levelName)")
//                                headerLabel.text = " " + (levelConfigHeading?.levelStructures?[i].levelName)!
//                                levelName = (levelConfigHeading?.levelStructures?[i].levelName)!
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
        if section == 4 && relatedcontent_array_Vod.count > 0
        {
            headerLabel.text = "Related Content(s)"//UserDefaults.standard.string(forKey: "related_movies") ?? "Related Content(s)"
            headerLabel.textColor = UIColor.textColor()
            headerLabel.font = UIFont.lblHeader()
            headerLabel.font = headerLabel.font.withSize(17)
        }

        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 4 || section == 3 {
            return 30.0//44.0
        }
        return 0.0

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
    
    func isSubscriptionEnable(title:String, desc:String,code:Int){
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
                    if (output.data?.isSubscriptionEnabled?.isSubscriptionEnabled ?? true) && !(output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false) {
                        self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
                    }
                   else if (output.data?.isSubscriptionEnabled?.isUserSubscribed ?? false){
                        self.callppvListApi()
                    }else{
                        self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
                    }
                    
                } else if let error = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    func callppvListApi() {
        
        var countryCode = "IN"
        
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
       
        var ppvPlanListInput : PpvPlanListInput!
        
        if self.Isparent == "0" || self.Isparent == ""{
            ppvPlanListInput = PpvPlanListInput.init(contentUuid: self.muvi_uniq_id, contentType: 1, isSubscribed: self.isUserSubscribed, languageCode: "en", countryCode: countryCode, account_type: 3, device_type: 3, outputString: DataModel.ppvPlans)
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
                                //SubscriptionService.shared.externalIds.append(ppvPlan.externalPlanUuid != "" ? ppvPlan.externalPlanUuid! : "")
                                if subscribedPlanArr.count > 0{
                                    self.appD.subscribedPPVPlans.updateValue(subscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                                if unSubscribedPlanArr.count > 0{
                                    self.appD.unsubscribedPPVPlans.updateValue(unSubscribedPlanArr, forKey: ppvPlan.planName!)
                                }
                            }
                        }
                    
                        if self.Isparent == "1"{
                            let levelDict = self.getLevelStructure(structureUuid: self.structureUuid ?? "")
                            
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
                            
                            // let levelDict = self.callContentSettingsAPI()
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
                            
                        self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                } else if let _ = error {
                        self.activityIndicator.stopAnimating()
                }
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
                    
                        //if self.showPaymentPageAlert{
                        self.sendTopaymentPage(title: title, desc: desc)
                        //}
                } else if let error = error {
                        self.activityIndicator.stopAnimating()
                        self.showPurchaseAlert(code: error.errorCode)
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
            self.appD.season_id = self.season_id
            self.appD.stream_unique_id = ""//self.movie_stream_uniq_id
            destination.isMultipartContent = true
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

    

    
    

    
    var PPVData: PPVCheckModel?
    var isApv:Int = 0
    
    /// This function is used to check for PPV Subscription.
  /*  func isPPVSuncsFunc(_ isDowloadButtonclicked : Bool = false)
    {
        if self.isInternetAvailable{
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
            self.objectC.checkPPVSubscription(["authToken": self.appD.authToken, "user_id": user_id, "movie_id":self.muvi_uniq_id, "season_id":self.season_id, "episode_id":self.movie_stream_uniq_id,"purchase_type": "episode","country":UserDefaults.standard.object(forKey: "countryRestrictionValue") as! String], url: appD.appBaseUrl + "isContentAuthorized") { (succeeded: Bool, msg: String,_ data:PPVCheckModel) -> () in
                
                
                // Move to the UI thread
                print("played length here")
                print(self.played_length)
                
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert\
                    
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
                        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                        print(targetName)//NewThought
                        
                        
                        
                        
                        self.PPVData = data
                        if(self.PPVData?.code == 425){
                            
                            if(self.targetName == "Sapphire" || self.targetName == "The ON! Channel" || self.targetName == "BeisbolPlay" || self.targetName == "Sango TV" || self.targetName == "Gabe") || self.targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud" || targetName == "Sala Virtual de Cine" || targetName == "Kinomaniak" || targetName == "IAII"  {
                                
                                if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
                                {
                                    //add by durga
                                    
                                    self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert")!, desc: con,code:(self.PPVData?.code)!)
                                    //self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert")!, desc: con)
                                    
                                    
                                }
                                else
                                {
                                    
                                    self.getPurchaseDetails(title: "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code:(self.PPVData?.code)!)
                                    
                                    
                                    
                                }
                                
                            }
                            else
                            {
                                
                                //  self.dismiss(animated: false, completion: {
                                
                                if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
                                {
                                    
                                    
                                    
                                    self.alertUtility.showAlertDefault(vc: self,message: con)
                                    
                                }
                                else
                                {
                                    
                                    self.alertUtility.showAlertDefault(vc: self,message: "You are not authorized to view this content.Please activate your subscription to watch video.")
                                }
                                
                            }
                            
                            
                            
                        }
                        if(self.PPVData?.code == 426){
                            
                            
                            if(self.targetName == "Sapphire" || self.targetName == "BeisbolPlay" || self.targetName == "The ON! Channel" || self.targetName == "Sango TV" || self.targetName == "Gabe") || self.targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud" || targetName == "Sala Virtual de Cine" || targetName == "Kinomaniak" || targetName == "IAII"  {
                                if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video")
                                {
                                    
                                    
                                    //add by durga
                                    self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert")!, desc: con,code:(self.PPVData?.code)!)
                                    
                                    
                                }
                                else
                                {
                                    
                                    self.getPurchaseDetails(title: "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code:(self.PPVData?.code)!)
                                    
                                }
                            }
                            else{
                                //   self.dismiss(animated: false, completion: {
                                if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video")
                                {
                                    
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                }
                                else
                                {
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.Please activate your subscription to watch video.")
                                    
                                }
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
                            
                            if(self.targetName == "Sapphire" || self.targetName == "BeisbolPlay" || self.targetName == "The ON! Channel" || self.targetName == "Sango TV" || self.targetName == "Gabe") || self.targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud" || targetName == "Sala Virtual de Cine" || targetName == "Kinomaniak" || targetName == "IAII"  {
                                if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching")
                                {
                                    
                                    
                                    //add by durga
                                    self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert")!, desc: con,code:(self.PPVData?.code)!)
                                    
                                    
                                }
                                else
                                {
                                    
                                    self.getPurchaseDetails(title: "Alert", desc: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.",code:(self.PPVData?.code)!)
                                    
                                }
                            }  else {
                                if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching"){
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                }
                                else
                                {
                                    self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.")
                                    
                                }
                            }
                        }
//                        if(self.PPVData?.code == 431){
//
//                            let av = self.dataAarray[0].isADV
//                            if av == true{
//
//                                self.view.makeToast(message: UserDefaults.standard.string(forKey: "no_content")!,backgroundColor: nil,messageColor: UIColor.toast_message_Color())
//
//                            }
//
//                        }
                        
                        if self.PPVData?.code! == 429 || self.PPVData?.code! == 430 || self.PPVData?.code! == 811
                        {
                            print("Status :- \(String(describing: self.PPVData?.status))")
                            
                            if(self.PPVData?.status! == "OK" && self.PPVData?.code! == 429 || self.PPVData?.code! == 811)
                            {
                                
                                
                                if self.isDownloadClicked && self.PPVData?.code! == 811{
                                    self.isDownloadClicked = false
                                    
                                    if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video"){
                                        
                                        
                                        self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert")!, desc: con,code:(self.PPVData?.code)!)
                                        
                                    }
                                    else
                                    {
                                        
                                        self.getPurchaseDetails(title: "Alert", desc: "You are not authorized to view this content.",code:(self.PPVData?.code)!)
                                        
                                    }
                                    
                                    return
                                }
                                
                                
                                self.tableView?.isHidden = false
                                // self.tableView.backgroundColor = UIColor.appbackgroundColor()
                                self.tableView.reloadData()
                                // self.tableView.alwaysBounceVertical = false
                                
                                self.getVideoDetails(self.muvi_uniq_id, self.movie_stream_uniq_id, self.isDownloadClicked)
                                
                                
                            }
                            else
                            {
                                if(self.targetName == "Sapphire" || self.targetName == "BeisbolPlay" || self.targetName == "The ON! Channel" || self.targetName == "Sango TV" || self.targetName == "Gabe") || self.targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud" || targetName == "Sala Virtual de Cine" || targetName == "Kinomaniak" || targetName == "IAII"  {
                                    if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video"){
                                        
                                        
                                        self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert")!, desc: con,code:(self.PPVData?.code)!)
                                        
                                        // self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert")!, desc: con)
                                        
                                    }
                                    else
                                    {
                                        
                                        self.getPurchaseDetails(title: "Alert", desc: "You are not authorized to view this content.",code:(self.PPVData?.code)!)
                                        //self.sendTopaymentPage(title: "Alert", desc: "You are not authorized to view this content.")
                                        
                                    }
                                    
                                }
                                else{
                                    if let con = UserDefaults.standard.string(forKey: "activate_subscription_watch_video"){
                                        
                                        
                                        self.alertUtility.showAlertDefault(vc: self, message: con)
                                        
                                    }
                                    else
                                    {
                                        self.alertUtility.showAlertDefault(vc: self, message: "You are not authorized to view this content.")
                                        
                                        
                                    }
                                }
                                
                                
                                
                            }
                        }
                    }
                })
            }
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
        
    }*/
    
    //==========
    func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    
    func resume_Time_Value(currentTime: Double) -> String{
        
        let (h,m,s) = secondsToHoursMinutesSeconds(seconds: Int(currentTime))
        
        return (String(format:"%02i:%02i:%02i", h, m, s))
    }
    //=============
    var videoData:MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    
    
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    
    func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String, _ isDowloadButtonclicked: Bool = false)
    {
        if self.isInternetAvailable {
            
            ApiGateway.shared.getVideoMediaDetails(self.contentUuid ?? "") { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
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
                        audioModel?.contentUniqID = self.contentUuid
                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    }else{
                        
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = self.ParentContentList?.contentUuid!
                        self.videoData = contentData
                        //var downloadData = output.data?.mediaDetails?.videoDetails
                        self.videoData?.duration = self.videoDurations ?? ""
                        //  self.checkDownloadContent(data: self.videoData ?? MuviPlayerModel())
                        return self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleInfoModel]()
                        
                        print("MYVIDEODATA:-(self.videoData)")
                        self.movieUrl = self.videoData?.hls_url
                        self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                        self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.ParentContentList?.contentName ?? ""
                        
                        self.played_length = (self.videoData?.played_length) ?? ""
                        self.isResume = true
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        let defauls = UserDefaults.standard
                        defauls.set(self.videoData?.download_status, forKey: "download_status")
                        defauls.synchronize()
                        
                        self.is_offline = (self.videoData?.isOffline)!
                        
                        if self.isDownloadClicked {
                            self.isDownloadClicked = false
                            if self.videoData?.videoUrl != ""
                            {
                                self.actualUrl = URL(string: (self.videoData?.videoUrl)!)
                                if self.videoData?.studioApprovedUrl != ""{
                                    self.movieUrls = self.videoData?.studioApprovedUrl ?? ""
                                    self.video_type = "mlv"
                                }
                                else{
                                    self.movieUrls = self.videoData?.videoUrl ?? ""
                                    self.video_type = "mp4"
                                }
                            }
                            return
                        }
                        
                        if self.content_types_id == "3"{
                        }
                        else {
                            self.poster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                        }
                        self.played_length = (self.videoData?.played_length)!
                        
                        if self.videoData?.thirdparty_url != "" {
                            
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                                destination.thirdparty_url = self.videoData?.thirdparty_url
                                navCon.modalPresentationStyle = .fullScreen
                                self.present(navCon, animated: true, completion: nil)
                                
                            } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                                
                                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                                
                                vc.titleNav = "HTML Player"
                                vc.movieUrl = self.videoData?.thirdparty_url
                                
                                let navigationController = UINavigationController(rootViewController: vc)
                                navigationController.modalPresentationStyle = .fullScreen
                                self.present(navigationController, animated: true, completion: nil)
                                
                            } else {
                                if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg")
                                {
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                } else {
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
                } else {
                    
                }
            }
            
        }
    }
        func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
            
            AudioPlayerManager.shared.pause()
            
            if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
                
                if self.appD.pictureInPictureController != nil {
                    if self.appD.pictureInPictureController.isPictureInPictureActive {
                        self.appD.pictureInPictureController.stopPictureInPicture()
                    }
                }
                
                /// Watermark
                //if UserDefaults.standard.string(forKey: "water_mark_status") == "1" {
                //    playerViewController.muviPlayerData?.waterMark = WaterMarkModel(status: 1, email: 1, ip: 1, date: 1)
                //}
                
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
            else{
               
                self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
                
            }
            
        }
//    /// This method is used to play the video
//    /// - Parameters:
//    ///   - data: Player Details Data
//    ///   - isTrailer: Indicate that the video is trailer or not
//    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
//
//        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
//            let playerViewController = MuviPlayerViewController(nibName: "MuviPlayerViewController", bundle: nil)
//            playerViewController.muviPlayerData = data
//            playerViewController.code = self.PPVData?.code ?? 0
//            playerViewController.modalPresentationStyle = .fullScreen
//            self.present(playerViewController, animated: true, completion: nil)
//
//        }
//        else{
//            self.appD.chromeCast_title = self.dataAarray[0].contentName ?? ""
//            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
//        }
//
//    }
    
    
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
    
    //chromecast code
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session starts episode single")
        //GCKCastContext.sharedInstance().sessionManager.add(self)
        // self.Castview.isHidden = false
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        chk.delegate = self
        session.add(chk)
        self.appD.isReadyToCast = true
        NotificationCenter.default.addObserver(self, selector: #selector(EpisodeDetailsSingle.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end here episode single")
        guard error == nil else { return }
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        self.remoteClient = nil
        self.Castview.isHidden = true
        
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
        sessionManager.remove(self)
        
        
    }
    var subtitleIndex:Int = 1
    
    /// subtitleoffFun : Used for subtitle off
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
    
    /// streamToDevice : This functionis used to cast the Video on ChromeCast.
    ///
    /// - Parameters:
    ///   - urlss: It represents the Video Url or Trailer Url
    ///   - isTrailer: It represents the type of the Url whether is is a Video Url or Trailer Url.
    func streamToDevice(_ urlss:String, isTrailer:Bool) {
        UserDefaults.standard.set(1,forKey: "indexvalue")
        print("Urls:- \(urlss)")
        print(isTrailer)
        
        if AudioPlayerManager.shared.isPlaying(){
            AudioPlayerManager.shared.pause()
            self.hideMiniView()
            
        }
        self.subView.isHidden = true
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(EpisodeDetailsSingle.update), userInfo: nil, repeats: true);
        
        var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
        
        if self.searchComeing == "watch" {
            self.tableView.isHidden = false
        }
        
        //if self.content_types_id == "3"{
        
        // if self.remoteClient == nil{
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let metadata = GCKMediaMetadata()
        if isTrailer == true{
            print("isTrailer true")
            self.content_type = "2"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.name  + " - Trailer"
                //chromeCastUtility?.castTitle = self.name ?? "" + " - Trailer"
                metadata.setString(self.name + " - Trailer", forKey: kGCKMetadataKeyTitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.dataAarray[0].contentName ?? "" + " - Trailer"
                metadata.setString(self.dataAarray[0].contentName ?? "" + " - Trailer", forKey: kGCKMetadataKeyTitle)
            }
        }
        else{
            
            self.content_type = "1"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.dataAarray[0].contentName ?? ""
                metadata.setString(self.dataAarray[0].contentName ?? "" , forKey: kGCKMetadataKeyTitle)
            }
            
        }
        print("metadata above part")
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.series_number + " E " + self.episodeNumber
            metadata.setString(self.story ?? "",
                               forKey:kGCKMetadataKeySubtitle)
        }
        else{
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.series_number + " E " + self.episodeNumber
            metadata.setString(self.dataAarray[0].contentDesc ?? "",
                               forKey:kGCKMetadataKeySubtitle)
        }
        var url:NSURL!
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.poster
            if self.poster != ""{
                print("Print banner Image:- \(self.poster)")
                url = NSURL(string:self.poster)
            }
            
        }else{
            if self.dataAarray[0].posters?.mobileApps?[0].fileUrl != ""{
                print("Print banner Image:- \(String(describing: self.dataAarray[0].posters?.mobileApps?[0].fileUrl))")
                url = NSURL(string:(self.dataAarray[0].posters?.mobileApps?[0].fileUrl!)!)
            }
        }
        metadata.addImage(GCKImage(url: url! as URL, width: 280, height: 160))
        if isTrailer == true{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.videoDurations ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }else{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.videoDurations ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }
        
        if Controller.SubtitleModel.count > 0{
            for i in 1..<Controller.SubtitleModel.count{
                
                let captionsTrack = GCKMediaTrack(identifier: i - 1,
                                                  contentIdentifier: Controller.SubtitleModel[i].url,
                                                  
                                                  contentType: "text/vtt",
                                                  type: GCKMediaTrackType.text,
                                                  textSubtype: GCKMediaTextTrackSubtype.subtitles,
                                                  name: Controller.SubtitleModel[i].language,
                                                  languageCode: Controller.SubtitleModel[i].code,
                                                  customData: nil)
                
               // tracks.append(contentsOf: [captionsTrack])
            }
        }
        if urlss.hasPrefix(".m3u8"){
            print("sujit")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.live,
                contentType: "application/vnd.apple.mpegurl",
                metadata: metadata,
                streamDuration: TimeInterval(FP_INFINITE),
                mediaTracks: nil,
                textTrackStyle: nil,
                customData: nil
            )
        }
        else if urlss.contains(".mpd"){
            print("sujit cast")
            print(self.appD.streaming_restriction)
            
            let jsonObject:NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.name, forKey: "description")
            if isTrailer {
                jsonObject.setValue(self.trailerData?.chromecastLicenseUrl, forKey: "licenseUrl")
            }else{
                jsonObject.setValue(self.videoData?.chromecastLicenseUrl, forKey: "licenseUrl")
            }
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "movie_id")
            
            jsonObject.setValue(self.movie_stream_uniq_id, forKey: "episode_id")
            print("Final Played_length\(self.played_length)")
            jsonObject.setValue("0", forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue(self.appD.streaming_restriction, forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue("0", forKey: "start_time")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("0", forKey: "log_unique_id")
            jsonObject.setValue("0", forKey: "location")
            jsonObject.setValue("mped_dash", forKey: "video_type")
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            //changed by Dipya in video url
            print("sujit cast")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.buffered,
                contentType: "application/dash+xml",
                metadata: metadata,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
            
        else{
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            if self.searchComeing == "yes"
            {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else if self.searchComeing == "episodeDetailsSingleTrailer" {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else if self.searchComeing == "no" {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else if self.searchComeing == "lib" {
                jsonObject.setValue(self.name, forKey: "description")
            }
            else{
                jsonObject.setValue(self.dataAarray[0].contentName, forKey: "description")
            }
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
            jsonObject.setValue(self.movie_stream_uniq_id, forKey: "episode_id")
            jsonObject.setValue(self.played_length, forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue("0", forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "start_time")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            //jsonObject.setValue("first_time", forKey: "seek_status")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("", forKey: "log_unique_id")
            jsonObject.setValue("location", forKey: "location")
            jsonObject.setValue("", forKey: "video_type")
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.buffered,
                contentType: "video/mp4",
                metadata: metadata,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
        
        
        //code for resume casting
        
        // self.remoteClient.loadMedia(mediaInformation!, autoplay: true)  //code reverted nothing for resume casting
        
        print("Played length is \(self.played_length)")
        if self.isResume {
            let cc:Int32  = 600;
            let cmt:CMTime = CMTime(seconds: Double(self.played_length)!, preferredTimescale: cc)
            
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: CMTimeGetSeconds(cmt))
            self.appD.playedInChromecast = true
            self.appD.activeCasting = true
        }
        else{
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true)
            self.appD.playedInChromecast = true
            self.appD.activeCasting = true
        }
        //code for resume casting
        
        
        let context : GCKCastContext = GCKCastContext.sharedInstance()
        
        if self.searchComeing == "lib"
        {
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            self.Castview.isHidden = false
            
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text =  self.chromeSeason
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            self.Castview.castPoster.layer.cornerRadius = 5
            self.Castview.castPoster.clipsToBounds = true
            
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
        }
        else if self.searchComeing == "no"
        {
            //code for expand the mini view [ChromeCast]
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            self.Castview.isHidden = false
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text = self.chromeSeason
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            self.Castview.castPoster.layer.cornerRadius = 5
            self.Castview.castPoster.clipsToBounds = true
            
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            //self.view.addSubview(self.miniMediaViewController.view)
        }
        else{
            
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            self.Castview.isHidden = false
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text = self.chromeSeason
            
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            self.Castview.castPoster.layer.cornerRadius = 5
            self.Castview.castPoster.clipsToBounds = true
            //            self.Castview.castPoster.loadImage(urlString: self.poster, placeholderImage: UIImage()) {
            //                success, error in
            //                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            //                self.Castview.castPoster.contentMode = .scaleToFill
            //            }
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            
        }
        print("enter into remote part")
        
        //}
        
        print("doen not enter into remote part")
        
    }
    
  
    
    var streamUnique = ""
    //function call
    /// reloadFavourite : Used for reloading
    ///
    /// - Parameter notification: NSNotification
    @objc func reloadFavourite(_ notification: NSNotification){
        
        let dict = notification.object as! String
        print(dict)
        self.streamUnique = dict
        
        //reload page
        self.goViewFav(UIButton())
        
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        self.appD.menuShow = false
        self.navController.hideDropDownMenu()
        GCKCastContext.sharedInstance().sessionManager.remove(self)
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        
    }
    
    /// remoteRefreshDetailsLogout : Used for refresh after logout
    ///
    /// - Parameter notification: NSNotification
    @objc func remoteRefreshDetailsLogout(_ notification: NSNotification)
    {
        self.appD.menuShow = false
        self.activityIndicator.startAnimating()
        self.view.addSubview(activityIndicator)
        
        //self.getContentDetails()
        
        self.window = UIWindow(frame: UIScreen.main.bounds)
        
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        // start from here now
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        
        // leftViewController. = nvc
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.window?.rootViewController = slideMenuController
        self.window?.makeKeyAndVisible()
        mainViewController.logoutValue = true
    }
    
    /// This function will reload the content details in corresponding language after language is changed.
    ///
    /// - Parameter notification: It is used for information broadcast through a notification center to all registered observers.
    
    @objc func remoteRefresh(_ notification: NSNotification)
    {
        self.appD.menuShow = false
        self.activityIndicator.startAnimating()
        self.view.addSubview(activityIndicator)
        
        if appD.currentVC == "detailsPagePlay" {
            appD.currentVC == ""
            return
        }
        let contentDetailsOperation = BlockOperation{
            self.getContentDetails()
        }
        apiQueue.addOperation(contentDetailsOperation)
        if(self.isFavCheckLogin == "true"){
            self.isFavCheckLogin = "false"
            let favOperation = BlockOperation {
                //self.sendFevData(sender: self.checkLoginFavButton)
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
        /*let viewRatingsOperation = BlockOperation{
         self.ViewRatingReview()
         }
         apiQueue.addOperation(viewRatingsOperation)*/
        
        /* self.window = UIWindow(frame: UIScreen.main.bounds)
         
         let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
         // start from here now
         
         let mainViewController = storyboard.instantiateViewController(withIdentifier: "AppStoreCollectionViewLayoutDemoViewController") as! AppStoreCollectionViewLayoutDemoViewController
         
         let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
         
         let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
         
         // leftViewController. = nvc
         
         let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
         //slideMenuController.automaticallyAdjustsScrollViewInsets = true
         self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
         self.window?.rootViewController = slideMenuController
         self.window?.makeKeyAndVisible() */
    }
    
    /// This function is used to get the number of unread notifications when notification fires.
    @objc func reloadnotificationcount()  {
        
        let deviceID = self.objectC.getUniqueDeviceIdentifierAsString()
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
    
    
    
    
    
    
    /// This function is used to reload the content details after language change.
    @objc func reloadContentDetails()
    {
        self.activityIndicator.startAnimating()
        self.view.addSubview(activityIndicator)
        self.navController.hideDropDownMenu()
        self.getContentDetails()
        
    }
    
    
    
    /// This function is used to hide the Option Menu when tapped outside it's area.
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        self.navController.hideDropDownMenu()
        self.appD.menuShow = false
        
        
    }
//    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
//        if touch.view == self.trailerB{
//            return false
//        }
//        return true
//    }
//    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
//        if self.appD.menuShow == true{
//            return true
//        }
//        return false
//    }
     
    
    /// This function is used to present SearchViewController
    ///
    /// - Parameter sender: It hold the sender object.
    @objc func searchOption(_ sender:AnyObject)
    {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        self.navigationController?.pushViewController(destination!, animated: true)
        
//        let navBar = UINavigationController(rootViewController: destination!)
//        navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
    }
    
    @IBAction func backButton(_ sender: AnyObject)
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    /// This function is used to get the Content Details.
    @objc func getContentDetails()
    {
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        DispatchQueue.main.async {
            // Getting data from cache
            self.shimmerView.isHidden = false
            self.activityIndicator.stopAnimating()
            
            if !CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + self.permalink!) {
                
            }
          
            if CacheData.hasCacheData(with: CacheOperation.cacheAPIName.childList.value + (self.permalink ?? "")) {
                if let chldListResponse = CacheController.shared.getAllChildContentListCacheData(parentUuid: self.permalink ?? "") {
                    self.isCacheDataShowing = true
                    self.reloadingChildDetails(allChildOutput: chldListResponse)
                }
            }
        }
      
        ApiGateway.shared.getAllChildContentList(parentUuid: permalink ?? "", page: 1) { output, response, currentPage, error in
            if let output = output {
                self.isCacheDataShowing = false
                self.reloadingChildDetails(allChildOutput: output)
            } else {
                self.shimmerView.isHidden = true
                self.activityIndicator.stopAnimating()
                self.shimmer.stopShimmeringEffect()
                
                if error?.errorDescription == "Invalid Content"{
                    self.tableView?.isHidden = true
                    
                    if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:con)
                    } else {
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: "This content is not available to stream in your country")
                    }
                }
                else{
                    self.tableView?.isHidden = true
                    if let con = UserDefaults.standard.string(forKey: "no_data"){
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:con)
                    } else {
                        self.alertUtility.showAlertDefaultWithDismiss(vc: self, message:"No Data")
                    }
                }
            }
        }
        
//        if self.isInternetAvailable //|| Storage.fileExists("getContentDetails\(permalink ?? "")\(self.langChoose ?? "")\(userId).json", in: .caches)
//        {
//            if self.noInternetView != nil{
//                self.noInternetView.isHidden = true
//            }
//
//            var url = "?" + "permalink" + "=" + (permalink ?? "")
//            url = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
//
//
//        }
//        else{
//            if self.noInternetView != nil{
//                self.noInternetView.isHidden = false
//            }
//        }
    }
    
    func reloadingChildDetails(allChildOutput: ChildListOutputResponse){
        self.ParentContentList = allChildOutput.childList?.childList ?? self.ParentContentList
        self.story = ((self.ParentContentList?.contentDesc! ?? "") as NSString).replacingOccurrences(of: "<br>", with: "")
       
        //--Anu
        if self.ParentContentList?.isParent == 1 {
            self.appD.multipartUUIDDict[0] = self.ParentContentList?.rootParentUuid ?? ""
            self.rootParentUUIDDict = self.ParentContentList?.rootParentUuid ?? ""
        }
        
        if self.ParentContentList?.childContent?.count ?? 0 > 0 {
            
            cellSizeChild = self.getCollectionViewCellSize(imageUrl: self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? "")
        }
        
        if(cellSizeChild.width < cellSizeChild.height){
            self.isPotrait_child = true
            UserDefaults.standard.set("Potrait", forKey: "CellSize_child")
            UserDefaults.standard.synchronize()
        }
        else{
            self.isPotrait_child = false
            UserDefaults.standard.set("Landscape", forKey: "CellSize_child")
            UserDefaults.standard.synchronize()
        }
        //self.tableView.reloadData()
        //        self.tableView.reloadSections(IndexSet(integer: 3), with: .none)
        //    }
        
        self.isFollowStatus = UserDefaults.standard.integer(forKey: "FollowStatusForMultiPart\(self.id ?? "")")
        
        
        //self.seasonArray = self.dataAarray[0].contentLevel
        if UserDefaults.standard.string(forKey: "resume_watch_last_seen_status") == "1" && UserDefaults.standard.string(forKey: "Keylogin") != nil{
            self.shimmerView.isHidden = true
            self.activityIndicator.stopAnimating()
            self.shimmer.stopShimmeringEffect()
        }
        else{
            print(self.seasonArray.count)
            if self.seasonArray.count == 0{
                //                                  self.isshowing = true
                //                                  self.tableView.isHidden = true
                let relatedContentOperation = BlockOperation{
                    self.getRelatedContent()
                }
                self.apiQueue.addOperation(relatedContentOperation)
            }else{
                
                self.series_number = self.seasonArray[0]
            }
            
            self.tableView.backgroundColor = UIColor.clear
            
            let defaults = UserDefaults.standard
            if defaults.string(forKey: "isRatingEnable") == "1"{
                
                // self.ViewRatingReview()
                
            }

            if self.firstTimeLoad
            {
                self.firstTimeLoad = false
                if self.episodeLoaded == 0{
                    if self.seasonArray.count > 0{
                        self.offset = 1
                        
                    }else{
                        
                        self.tableView.isHidden = false
                        self.isshowing = true
                    }
                }
            }
            print("--> childdet end", pageName)
            
           
            tableView.isHidden = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.tableView.isHidden = false
                self.tableView.reloadData()
                self.tableView.layoutIfNeeded()
                self.shimmerView.isHidden = true
                self.activityIndicator.stopAnimating()
                self.shimmer.stopShimmeringEffect()
            }
        }
    }
        //related content fuction
    func getRelatedContent()
    {
        
        
        if let relatedContentResponse = CacheController.shared.getRelatedContentListCacheData(self.ParentContentList?.contentUuid ?? "") {
            self.isCacheDataShowing = true
            self.reloadingrelatedContentData(relatedContentDataOutput: relatedContentResponse)
        }
        
        ApiGateway.shared.getRelatedContentList(self.ParentContentList?.contentUuid ?? "", page: 1, perPage: 10) { (output, page, error) in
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
        DispatchQueue.main.async {
            self.relatedcontent_array_Vod = relatedContentDataOutput.relatedContentList?.relatedContentList ?? [RelatedContentList]()
            //            var cellSize_vod = CGSize(width: 0.0, height: 0.0)
            if self.relatedcontent_array_Vod.count > 0 {
                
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
            //self.tableView.reloadData()
            print("--> childdet sec")
            self.tableView.reloadSections(IndexSet(integer: 4), with: .none)
        }
        
    }
    
     
    func numberOfSections(in tableView: UITableView) -> Int {
        return 5//tableView.tag == 1 ? 1 : 4
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return 1//self.ParentContentList?.childContent?.count ?? 0 + 1 : 1
        
    }
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    /// This function is used to refresh the episode list according to the series selected from dropdown.
    ///
    /// - Parameter dp: It holds the sender Object.
    @objc func dp_Selected(_ dp: Any) {
        
        //self.tableView.sectio
        self.series_number = self.myTextInstance.text
        if let g = UserDefaults.standard.string(forKey: "season"){
            
            final =  " " + g  + " " + self.series_number!
        }else{
            
            final = " Season" + " " + self.series_number!
        }
        self.myTextInstance.text = final
        self.myTextInstance.font = UIFont.textSeason()
        //self.tableView.reloadSections(IndexSet(integersIn: 3...6), with: UITableView.RowAnimation.bottom)
        //UIFont(name: "RobotoCondensed-Bold", size: 16)
        //        self.myTextInstance.textColor = UIColor.bottomHeaderColor()
        viewMoreButtonStatus = 0
        self.tableView.reloadSections(IndexSet(integersIn: 4...6) as IndexSet, with: UITableView.RowAnimation.bottom)
        willAutoLoadEnabled = false
        
        self.offset = 1

    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        switch indexPath.section{
        case 0:
            let cell: HeaderCell = tableView.dequeueReusableCell(withIdentifier: "HeaderCell", for: indexPath) as! HeaderCell
            
            cell.fav_icon.isHidden = true
            cell.fav_icon.setFATitleColor(color: UIColor.buttonColor())
            cell.backgroundColor = UIColor.clear
            cell.trailerButton.setTitleColor(UIColor.textColor(), for: .normal)
            cell.trailerButton.addTarget(self, action:  #selector(self.trailerFunc(_:)), for: .touchUpInside)
     
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            let defaults = UserDefaults.standard
            
            if defaults.string(forKey: "isFavEnable") == "0" {
                cell.fav_icon.isHidden = true
            }
            else {
                cell.fav_icon.isHidden = true
            }
            
            if dataAarray.count > 0 {
                if self.favourite_status == 1 {
                    cell.fav_icon.setFAIcon(icon: .FAHeart, iconSize: 30, forState: .normal)
                    
                    if favForColorToast {
                        self.favForColorToast = false
                        self.activityIndicator.stopAnimating()
                    }
                }
                else{
                    cell.fav_icon.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
                    
                }
                
                self.activityIndicator.stopAnimating()
                self.checkLoginFavButton = (cell.fav_icon)!
                cell.fav_icon.addTarget(self, action: #selector(EpisodeDetailsSingle.goViewFav(_:)), for: .touchUpInside)
                cell.durationLabel.accessibilityIdentifier = "video_duration"
                cell.showLable.text = self.ParentContentList?.contentName ?? ""//self.dataAarray[0].contentName
                self.trailerName = self.ParentContentList?.contentName ?? ""
                cell.showLable.font = UIFont.showLabel()
                cell.releaseDateLabel.text = self.releaseDate
                cell.durationLabel.text = self.videoDurations
                cell.releaseDateLabel.font = .ratingFont()
                cell.durationLabel.font = .ratingFont()
            }
            else{
               // cell.rating.text = ""
            }
            
            if self.ParentContentList != nil{
                if ((self.ParentContentList?.trailerDetails?.fileUrl != nil) && (self.ParentContentList?.trailerDetails?.fileUrl != "")) {
                    cell.trailerButton.isHidden = false
                    cell.trailerButton.backgroundColor = UIColor.buttonColor()
                }
                else {
                    cell.trailerButton.isHidden = true
                }
            }
            
            if let con = UserDefaults.standard.string(forKey: "view_trailer"){
               // cell.trailerButton.setTitle(con, for: .normal)
            }
            else{
               // cell.trailerButton.setTitle("View trailer", for: .normal)
            }
            
            if  self.dataAarray != nil {
                if UserDefaults.standard.string(forKey: "resume_watch_last_seen_status") == "1" {
                    cell.playButton.isHidden = false
                    cell.playButton.setFATitleColor(color: UIColor.buttonColor())
                    cell.playButton.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
                    // cell.playButton.addTarget(self, action: #selector(EpisodeDetailsSingle.getLastSeenDetils(_:)), for: .touchUpInside)
                }
                else{
                    // cell.playButton.isHidden = true
                }
                
                if self.ParentContentList != nil{
                    if self.ParentContentList?.videoDetails?.fileUrl != nil || self.ParentContentList?.videoDetails?.fileUrl != ""{
                        cell.playButton.isHidden = true
                    }
                    else{
                        cell.playButton.isHidden = false
                    }
                    
                    if self.ParentContentList?.banners?.mobileApps?[0].fileUrl == ""{
                        cell.setNoImage(image: UIImage(named: "banner_preview")!)
                    }
                    else {
                        if self.ParentContentList?.banners?.mobileApps?[0].fileUrl == nil {
                            cell.setNoImage(image: UIImage(named: "banner_preview")!)
                        }
                        else{
                            print(self.ParentContentList?.banners?.mobileApps?[0].fileUrl!)
                            cell.setCustomImage(posterUrl: self.ParentContentList?.banners?.mobileApps?[0].fileUrl! ?? "")
                        }
                    }
                }
                else{
                    cell.setCustomImage(posterUrl: self.ParentContentList?.banners?.mobileApps?[0].fileUrl! ?? "")
                }
            }
            else{
                print(self.poster)
                if self.searchComeing == "lib" || self.searchComeing == "watch"{
                    cell.headerImage.isHidden = false
                    
                    cell.headerImage.kf.setImage(with: URL(string: (self.ParentContentList?.banners?.mobileApps?[0].fileUrl)!), placeholder: UIImage(named: "logo"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        cell.headerImage.autoresizingMask = [.flexibleBottomMargin,
                                                             .flexibleHeight,
                                                             .flexibleRightMargin,
                                                             .flexibleLeftMargin,
                                                             .flexibleTopMargin,
                                                             .flexibleWidth]
                        cell.headerImage.contentMode = .scaleAspectFit
                        cell.headerImage.clipsToBounds = true
                    })
                }
            }
             
            cell.showLable.isHidden = true
            cell.releaseDateLabel.isHidden = true
            cell.genLable.isHidden = true
            // cell.rating.isHidden = true
            cell.durationLabel.isHidden = true
            
            return cell
            
        case 1:
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailsPageInfo", for: indexPath) as! DetailsPageInfo
            cell.nameLabel.accessibilityIdentifier = "content_title"
            cell.genreLabel.accessibilityIdentifier = "genre"
            cell.durationLabel.accessibilityIdentifier = "video_duration"
            cell.relaseYearLabel.accessibilityIdentifier = "video_release_date"
            cell.genreAndfollowStackView.isHidden = true
            cell.followButton.isHidden = true
            
            /*
            cell.followButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
            cell.followButton.accessibilityIdentifier = "viewtrailer"
            cell.followButton.titleLabel?.numberOfLines = 2
            cell.followButton.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 5.0, right: 0.0)
            cell.followButton.addTarget(self, action:  #selector(self.followButtonClicked(_:)), for: .touchUpInside)
            cell.followButton.titleLabel?.lineBreakMode = NSLineBreakMode.byWordWrapping
            cell.followButton.titleLabel?.textAlignment = .center
            self.followButton = cell.followButton
            let defaults = UserDefaults.standard
            if defaults.string(forKey: "isFollow") == "1" && defaults.string(forKey: "can_follow_mpp") == "1"{

                cell.followButton.isHidden = false
            }
            else
            {
                cell.followButton.isHidden = true
            }
            */
            
            if self.ParentContentList != nil {
                self.videoDurations = self.ParentContentList?.videoDetails?.duration ?? ""
               // self.releaseDate = self.dataAarray[0].release_date!
                
//                if self.releaseDate != ""
//                {
//                    var dat = self.releaseDate.components(separatedBy: "-")
//                    cell.relaseYearLabel.text = dat[0]
//                    cell.relaseYearLabel.font = UIFont.lblNormal()
//                    cell.relaseYearLabel.isHidden = false
//                    
//                }
//                else{
//                    cell.relaseYearLabel.isHidden = true
//                }
                if self.videoDurations != ""
                {
                    cell.durationLabel.isHidden = false
                    cell.durationLabel.text = self.videoDurations
                    cell.durationLabel.font = UIFont.lblNormal()
                }
                else{
                    cell.durationLabel.isHidden = true
                }
                /// Check follow status
                if UserDefaults.standard.integer(forKey: "logOutStatus") == 1 {
                    UserDefaults.standard.removeObject(forKey: "FollowStatusForMultiPart\(self.id ?? "")")
                    UserDefaults.standard.synchronize()
                }
                self.isFollowStatus = UserDefaults.standard.integer(forKey: "FollowStatusForMultiPart\(self.id ?? "")")
                
                if self.isFollowStatus == 0{
                    cell.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                    cell.followButton.setFAText(prefixText: "", icon: .FAPlus,
                                                postfixText: "  " + followTitle, size: 15, forState: .normal)
                }else{
                    
                    cell.followButton.setFATitleColor(color: UIColor.buttonTextColor())
                    cell.followButton.setFAText(prefixText: "", icon: .FACheck,
                                                postfixText: "  " + UnfollowTitle, size: 15, forState: .normal)
                    
                }
                cell.followButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
                self.checkLoginFollowButton = (cell.followButton)!
                cell.nameLabel.text = self.ParentContentList?.contentName ?? ""
                cell.nameLabel.font = UIFont.showLabel()
                
               
                cell.genreLabel.backgroundColor = UIColor.clear
                
            }
            
            if (cell.durationLabel.text != "" && cell.censorRatingLabel.text != "") || (cell.durationLabel.text != "" && cell.relaseYearLabel.text != ""){
                cell.durationLabel.text = cell.durationLabel.text! + " | "
            }
            
            if cell.censorRatingLabel.text != "" && cell.relaseYearLabel.text != ""{
                cell.censorRatingLabel.text = cell.censorRatingLabel.text! + " | "
            }
            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil{
                cell.followButton.isHidden = true
                
            }
            return cell
        
        case 2:
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailsCell", for: indexPath) as! DetailsCell
            cell.castandcrew.accessibilityIdentifier = "cast_crew"
            
            if self.ParentContentList != nil{
                if self.ParentContentList?.castDetails != nil{
                    if (self.ParentContentList?.castDetails?.count) ?? 0 > 0{
                        cell.castandcrew.isHidden = false
                        if let con = UserDefaults.standard.string(forKey: "cast_crew_button_title"){
                            cell.castandcrew.setTitle(con, for: .normal)
                            cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                            cell.castandcrew.titleLabel?.font = UIFont.genereLabel().withSize(16)

                        }else{
                            cell.castandcrew.setTitle("Cast and Crew", for: .normal)
                            cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                            cell.castandcrew.titleLabel?.font = UIFont.genereLabel().withSize(16)

                        }
                        cell.castandcrew.addTarget(self, action: #selector(EpisodeDetailsSingle.buttonClicked), for: .touchUpInside)
                    }else{
                        cell.castandcrew.isHidden = true
                    }
                }else{
                    cell.castandcrew.isHidden = true
                }
                
//                self.story = ((self.ParentContentList?.contentDesc! ?? "") as NSString).replacingOccurrences(of: "<br>", with: "")
                
                cell.label.font = UIFont.lblNormal()
                
                if !cell.label.numoflines {
                    cell.viewLabel.isHidden = true
                }else{
                    cell.viewLabel.isHidden = false
                }
    
                cell.label.isHidden = (targetName == "MOX")
                cell.label.text = (targetName == "MOX") ? "" : self.story ?? ""
                
                let defaults = UserDefaults.standard
                if defaults.string(forKey: "isRatingEnable") == "0"{

                }else{
                    let tap = UITapGestureRecognizer(target: self, action: #selector(self.buttonForReview))
                    tap.numberOfTapsRequired = 1
                    var review:String = ""
                
                    if (self.showrating) != nil{
                        if self.showrating == 0{
                            if let con = UserDefaults.standard.string(forKey: "reviews"){
                                review = String(con + "(" + self.reviews + ")")
                            }else{
                                review = String("Reviews" + "(" + self.reviews + ")")
                            }
                        }else{
                            if let con = UserDefaults.standard.string(forKey: "add_a_review"){
                                review = con
                            }else{
                                review = String("Add a Review")
                            }
                        }
                    }else{
                        if let con = UserDefaults.standard.string(forKey: "add_a_review"){
                            review = con
                        }else{
                            review = String("Add a Review")
                        }
                    }
                }
            }else{
                if self.searchComeing == "watch" {
//                    self.story = (self.story! as NSString).replacingOccurrences(of: "<br>", with: "")
                    cell.label.text = self.releaseDate! + self.videoDurations! + "\n" + self.story!
                    cell.label.font = UIFont.lblNormal()
                    cell.label.textColor = UIColor.textColor()
                }
            }
            
            if self.story == ""{
                cell.label.isHidden = true
            }else{
                cell.label.isHidden = false
            }
            
            if ((self.story == "") && ((self.ParentContentList?.castDetails?.count ?? 0) == 0)){
                cell.castandcrewstackview.isHidden = true
            }else{
                cell.castandcrewstackview.isHidden = false
            }
            
            return cell
        case 3:
            // Child content
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell", for: indexPath) as! FooterCell
            let nibName = UINib(nibName: "FourthCell", bundle:nil)
            
            cell.myCollectionView.register(nibName, forCellWithReuseIdentifier: "FourthCell")
            cell.myCollectionView.tag = 101
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .vertical
            cell.myCollectionView.collectionViewLayout = layout
            
            cell.myCollectionView.dataSource = self
            cell.myCollectionView.delegate = self
            cell.myCollectionView.reloadData()
            return cell
            
        case 4:
            // Related content
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell", for: indexPath) as! FooterCell
            let nibName = UINib(nibName: "FourthCell", bundle:nil)
                        
            cell.selectionStyle = .none
            cell.myCollectionView.register(nibName, forCellWithReuseIdentifier: "FourthCell")
            cell.myCollectionView.tag = 100
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .vertical
            cell.myCollectionView.collectionViewLayout = layout
            
            cell.myCollectionView.dataSource = self
            cell.myCollectionView.delegate = self
            cell.myCollectionView.reloadData()
            return cell

        default:
            let cell = UITableViewCell()
//            cell.backgroundColor = .orange
            return cell
            
        }
    }
    @objc func followButtonClicked(_ sender: UIButton){
        self.folowStatusChange(sender: sender)
    }
    //Playall button clicked
   /* @objc func getLastSeenDetils(_ sender: UIButton){
        self.play_all_button_clicked = true
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                if self.appD.isReadyToCast == false{
                    let opContentAuthorize = BlockOperation {
                        self.isPPVSuncsFunc()
                    }
                    let opMediaQueue = BlockOperation {
                        self.getMediaQueue(stream_uniq_id: self.movie_stream_uniq_id)
                    }
                    
                    apiQueue.addOperation(opContentAuthorize)
                    
                    if UserDefaults.standard.bool(forKey: "is_autoplay_enabled") && self.appD.isAutoPlayEnable{
                        apiQueue.addOperation(opMediaQueue)
                    }
                    
                    
                }else{
                    if let con = UserDefaults.standard.string(forKey:"play_all_cast_msg")
                    {
                        
                        
                        self.alertUtility.showAlertDefault(vc: self, message: con)
                        
                    }else{
                        
                        self.alertUtility.showAlertDefault(vc: self, message: "Please disconnect the chromecast before play")
                    }
                }
            }else{
                let destination = self.storyboard!.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                destination.mainPageComing = "episodeDetailsSignle"
                self.appD.lastseen = true
                destination.modalPresentationStyle = .fullScreen
                self.present(destination, animated: false, completion: nil)
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
        
    }*/
    
   /* func getMediaQueue(stream_uniq_id: String){
        
        
        self.objectC.getmediaqueueWebService(["authToken": self.appD.authToken,"stream_uniq_id": stream_uniq_id, "lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getmediaqueue") { (succeeded: Bool, msg: String, prevMedia: MediaQueueModel, nextMedia: MediaQueueModel)  -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                
                
                if(!succeeded){
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }else{
                    self.appD.prevMedia.removeAll()
                    self.appD.nextMedia.removeAll()
                    if prevMedia.content_uniq_id != "" {
                        self.appD.prevMedia.append(prevMedia)
                        self.isContentAuthorized(muvi_uniq_id: prevMedia.content_uniq_id, muvi_stream_uniq_id: prevMedia.stream_uniq_id, isPrev: true)
                    }
                    if nextMedia.content_uniq_id != "" {
                        self.appD.nextMedia.append(nextMedia)
                        self.isContentAuthorized(muvi_uniq_id: nextMedia.content_uniq_id, muvi_stream_uniq_id: nextMedia.stream_uniq_id, isPrev: false)
                    }
                }
            })
        }
        
    }*/
    
    func isPPVSuncsFunc(_ isDownloadClicked: Bool = false)
    {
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
            
            if self.contentUuid.isEmpty {
                self.contentUuid = appD.selectedContentDetails?.contentUniqID ?? ""
            }
            
            self.activityIndicator.startAnimating()
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                print("output", output)
                
                if let output = output {
                    self.isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                    // self.isAuthorized = true
                    
                    if self.isAuthorized == 1{
                        self.getVideoDetails("", "", isDownloadClicked)
                    }
                   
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
    
    func getVideoDetailsAutoPlay(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        self.activityIndicator.startAnimating()
        self.objectC.getVideoDetailsApi(["authToken": appD.authToken,"content_uniq_id": muvi_uniq_id, "stream_uniq_id": muvi_stream_uniq_id,"internet_speed":UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0","lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String,_ data:VideoDetailsModel, _ resolutionData: [videoDetails]) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                }
                    
                else
                    
                {
                    print("MYVIDEODATA:-\(data)")
                    var videoUrl = data.videoUrl
                    self.video_card_enabled = data.video_card_enabled
                    _ = data.licenceUrl
                    _ =  UserDefaults.standard.string(forKey: "resume_watch_status") == "1" ? (data.playedLength) : "0"
                    _ = data.videoResolution
                    if data.studio_approved_url != ""{
                        videoUrl = data.studio_approved_url
                    }
                    if let indexPrev = self.appD.prevMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                        self.appD.prevMedia[indexPrev].videoUrl = videoUrl ?? ""
                        self.appD.prevMedia[indexPrev].video_card_enabled = self.video_card_enabled
                        self.appD.prevMedia[indexPrev].videoResolution = resolutionData
                    }
                    if let indexNext = self.appD.nextMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                        self.appD.nextMedia[indexNext].videoUrl = videoUrl ?? ""
                        self.appD.nextMedia[indexNext].video_card_enabled = self.video_card_enabled
                        self.appD.nextMedia[indexNext].videoResolution = resolutionData
                    }
                }
                
            })
        }
        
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
    func showAlertForNoMonetisation(){
        var no_monetisation = "No Monetizzation involved with your account, please activate"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"no_monetisation")
        {
            no_monetisation = con
        }
        
        
        if let con = UserDefaults.standard.string(forKey:"ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: "Alert", message: no_monetisation, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    
    @objc func viewAllButtonFunc(_ sender: UIButton)
    {
        if self.viewMoreButtonStatus == 2{
            /*offset = 1
             self.viewMoreButtonStatus = 1
             self.mainContentEpisode.removeAll()*/
            self.willAutoLoadEnabled = false
            let indexPath = IndexPath(row: 0, section: 0)//4
            tableView.scrollToRow(at: indexPath, at: .top, animated: true)
        }
    }
 
    func singleTapping(tapGestureRecognizer: UIGestureRecognizer) {
        print("Image clicked")
        
    }
    
    /// This function is used to navigate to ReviewsViewController for rating and review.
    @objc func buttonForReview()
    {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "ReviewsViewController") as? ReviewsViewController
        destination?.id = self.id
        destination?.showrating = self.showrating
        
        let navigationController = UINavigationController(rootViewController: destination!)
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: false, completion: nil)
        
    }
    /// This function is called when follow button clicked.
    @objc func folowStatusChange(sender:UIButton)
    {
        
        let defaults = UserDefaults.standard
        if let name = defaults.string(forKey: "Keylogin"){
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
            self.objectC.getFollowstatus(["authToken": self.appD.authToken,"follow_type": "3", "user_id":UserDefaults.standard.string(forKey: "id") ?? "","unique_id": self.id], url: self.appD.appBaseUrl + apiName ){ (succeeded: Bool, code: Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    // //UIApplication.shared.endIgnoringInteractionEvents()
                    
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
                })
                
            }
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
    /// This function is used to get the rating and the number of reviews for a MultiPart Parent
    
    func ViewRatingReview()
    {
        self.activityIndicator.startAnimating()
        print("View Rating Review Details Page is called")
        
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.langChoose = c
        }
        
        
        if Reachability.isConnectedToNetwork() == true {
            
            // activityIndicator.startAnimating()
            
            
            print(self.appD.authToken)
            
            
            var contentsId:String = ""
            if let contsId = self.id
            {
                contentsId = contsId
                print("Dipya's ContentsId:-\(contsId)")
            }
            
            
            var user_id:String = ""
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                user_id = con
                print("Dipya's UserId:-\(con)")
            }
            
            
            self.objectC.postForRate(["authToken": self.appD.authToken,"content_id": contentsId, "user_id":user_id], url: self.appD.appBaseUrl + "ViewContentRating") { (succeeded: Bool, msg: String,_ data:[ContentForRate],_ showrating:Int) -> () in
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    print("Coming here for Rate Review in Details page........")
                    
                    
                    self.activityIndicator.stopAnimating()
                    
                    if (!succeeded)
                    {
                        
                    }
                    else
                    {
                        
                        self.contentListArray.append(contentsOf: data)
                        print("Content Array :-\(self.contentListArray.count)")
                        self.showrating = showrating
                        print("Showing Rating:-\(String(describing: self.showrating))")
                        
                        self.tableView?.isHidden = false
                        
                        self.activityIndicator.stopAnimating()
                        
                        //                        }
                    }
                    self.tableView.reloadData()
                    self.tableView.layoutIfNeeded()
                })
                
            }
        }
    }
    //end ****************
    
    /// This function is used to add or remove the content to/from the favourite list.
    ///
    /// - Parameter sender: It holds the sender object.
    @objc func goViewFav(_ sender: UIButton)
    {
        let userId = UserDefaults.standard.string(forKey: "id") ?? ""
        let jsonFileName = "getContentDetails\(permalink ?? "")\(self.appD.lang ?? "")\(userId).json"
        if Storage.fileExists(jsonFileName, in: .caches) {
            Storage.remove(jsonFileName, from: .caches)
        }
        //self.sendFevData(sender: sender)
        
    }
    
    /// This function is used to add or remove the content to/from the favourite list according to current favourite status.
    ///
    /// - Parameter sender: It holds the sender Button.
//    func sendFevData(sender:UIButton){
//
//        /*let bt : UIButton = (sender as? UIButton)!
//         var apiName = ""*/
//
//
//
//        if self.dataAarray.count > 0{
//
//           // print("dataarrayFavList1:- \(String(describing: self.dataAarray[0].favourite_status))")
//
//            //****** Calling the API for Adding Favourite action click function ----- Created by Dipya on 8/6/2017 *******
//
//            let defaults = UserDefaults.standard
//
//            if let name = defaults.string(forKey: "Keylogin"){
//                var apiName = ""
//                if self.favourite_status == 0{
//                    apiName = "AddtoFavlist"
//                }
//                else{
//                    apiName = "DeleteFavList"
//                }
//                self.activityIndicator.startAnimating()
//                self.is_episode = self.dataAarray[0].is_episode
//
//                self.objectC.getFav(["authToken": self.appD.authToken,"movie_uniq_id": self.streamUnique, "content_type":self.dataAarray[0].is_episode,"user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appD.appBaseUrl + apiName ) { (succeeded: Bool, msg: String) -> () in
//
//
//                    DispatchQueue.main.async(execute: { () -> Void in
//
//                        //UIApplication.shared.endIgnoringInteractionEvents()
//
//                        self.activityIndicator.stopAnimating()
//
//                        if (!succeeded)
//                        {
//
//                            self.activityIndicator.stopAnimating()
//                            if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
//                            {
//                                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                            }else{
//                                self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                            }
//
//
//                        }
//                        else
//                        {
//
//
//
//                            if apiName == "AddtoFavlist"{
//                                if msg != "alreadyAdded"
//                                {
//                                    let addToFavmsg = (UserDefaults.standard.string(forKey: "added_to_fav")) ?? "Added to Favorites"
//                                    self.view.makeToast(message: addToFavmsg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                                }
//                                self.inColor = true
//                                self.favForColorToast = true
//                                self.favourite_status = 1
//
//                            }
//                            else{
//
//                                self.inColor = false
//                                self.favForColorToast = false
//                                //                                    bt.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
//
//                                let removemsg = (UserDefaults.standard.string(forKey: "content_remove_favourite")) ?? "Content Removed from favourite list successfully"
//                                self.view.makeToast(message: removemsg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                                self.favourite_status = 0
//
//                            }
//                            NotificationCenter.default.post(name: Notification.Name(rawValue: "viewFavoriteList"), object: nil)
//                            // self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
//                            self.tableView.reloadData()
//                            self.tableView.layoutIfNeeded()
//
//                        }
//                    })
//
//                }
//
//            }
//
//            else{
//
//                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
//                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
//
//                destination.content_types_id = String(describing: self.dataAarray[0].contentAssetType)
//                destination.permalink = self.dataAarray[0].contentParentUuid
//                destination.mainPageComing = "no"
//                destination.mainPageComing = "detailsPagePlay"
//                self.appD.muvi_id = self.dataAarray[0].videoDetails?.contentKey ?? ""
//                // self.appD.season_id = self.season_id
//                self.appD.stream_unique_id = self.dataAarray[0].videoDetails?.contentKey ?? ""
//                destination.muvi_uniq_id = self.dataAarray[0].contentUuid
//                destination.movie_stream_Id = self.dataAarray[0].contentParentUuid
//               // destination.isPPV = self.dataAarray[0].isPPV
//               // destination.isADV = self.dataAarray[0].isADV
//               // destination.freecontent = self.dataAarray[0].freecontent
//                destination.name = self.dataAarray[0].contentName
//               // destination.genre = self.dataAarray[0].genre
//                destination.duration = self.dataAarray[0].videoDetails?.duration
//                destination.story = self.dataAarray[0].contentDesc
//               // destination.date = self.dataAarray[0].contentCreatedDate
//                destination.rating = self.rating
//                destination.review = self.reviews
//                print("Sujit:-\(String(describing: self.showrating))")
//                destination.showrating = self.showrating
//
//                destination.season_id = "0"
//
//                let navigationController = UINavigationController(rootViewController: destination)
//                navigationController.modalPresentationStyle = .fullScreen
//                present(navigationController, animated: false, completion: nil)
//
//            }
//
//        }
//    }*/
    
    func stringFromTime(interval: TimeInterval) -> String {
        
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    
    /// update : Used for Updating while playig or pausing and etc..
    @objc func update()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                let data = ChromeCastUtility.shared.getValue()
                self.Castview.isHidden = false
                self.Castview.castTitle.text = data.castTitle
                self.Castview.castSeason.text = data.castSeason
                
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                
                let videoDuration = Double((content_duration?.streamDuration) ?? 0.0)
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                
                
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
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                
                self.Castview.isHidden = true
                
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                UserDefaults.standard.set(1,forKey: "indexvalue")
                
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
                self.appD.playedInChromecast = true
            }
            else{
                print("StatusMedia:- paused")
                
                self.appD.playedInChromecast = false
            }
            print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
        }
        
    }
    
    
    
    
    //****** Calling the Function ----- ******
    
    /// getFav : used for getting favourite button click
    ///
    /// - Parameters:
    ///   - params:Dictionary
    ///   - url: String
    ///   - postCompleted: used for getting respone as _ succeeded and msg value
    ///   -Returns: String
    func getFav(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(appD.authToken, forHTTPHeaderField: "authToken")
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
                        if success == 200{
                            postCompleted(true, "successful")
                            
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
    
    //****** Calling the Function for remove----- ******
    
    /// removingFavData : function for Remove
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: For getting the response in _ succeeded and _msg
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
    
    
    
    /// This function is used to play the trailer.
    ///
    /// - Parameter sender: It holds the sender Object.
    @objc func trailerFunc(_ sender: UIButton)
    {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.trailerAPiCalled(self.muvi_uniq_id)
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
       
    }
    //Mark trailerApi called by sujit
    
    func trailerAPiCalled(_ muvi_uniq_id:String){
        self.activityIndicator.startAnimating()
        //==========
        self.tableView.isUserInteractionEnabled = false
        ApiGateway.shared.getTrailerMediaDetails(self.ParentContentList?.contentUuid ?? "") { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.tableView.isUserInteractionEnabled = true
                MuviPIPVideoPlayer.shared.destroy()
                //Close video player before audio player plays
                if self.appD.pictureInPictureController != nil {
                    if self.appD.pictureInPictureController.isPictureInPictureActive {
                        self.appD.stopPIP = true
                        self.appD.pictureInPictureController.stopPictureInPicture()
                    }
                }
                if AudioPlayerManager.shared.isPlaying() == true{
                    AudioPlayerManager.shared.pause()
                    self.hideMiniView()
                }
                let contentData = output.data?.mediaDetails.map({ return
                    MuviPlayerModel(mediadetails: $0)
                })
                self.videoData = contentData
                
                self.videoData?.duration = self.videoDurations ?? ""
                //  self.appD.currentSubtitleModel = self.videoData?.subtitleData ?? [SubtitleDetails]()
                
                print("MYVIDEODATA:-(self.videoData)")
                self.movieUrl = self.videoData?.hls_url
                self.videourl_for_chromecast = self.videoData?.videoUrl ?? ""
                self.chromecast_licenseUrl = self.videoData?.chromecastLicenseUrl ?? ""
               // self.appD.chromeCast_title = self.videoData?.contentName ?? ""
                // self.licenseUrl = self.videoData?.licenseUrl!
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
                        if self.videoData?.studioApprovedUrl != ""{
                            self.movieUrls = self.videoData?.studioApprovedUrl ?? ""
                            self.video_type = "mlv"
                        }
                        else{
                            self.movieUrls = self.videoData?.videoUrl ?? ""
                            self.video_type = "mp4"
                            
                        }
                    }
                    return
                }
                
                if self.content_types_id == "3" {
                    
                } else{
                    self.poster = self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? ""
                }
                
                self.played_length = (self.videoData?.played_length)!
                
                if self.videoData?.thirdparty_url != "" {
                    
                    if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                        
                        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                        let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                        let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                        destination.thirdparty_url = self.videoData?.thirdparty_url
                        navCon.modalPresentationStyle = .fullScreen
                        self.present(navCon, animated: true, completion: nil)
                        
                    } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                        
                        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                        let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                        
                        vc.titleNav = "HTML Player"
                        vc.movieUrl = self.videoData?.thirdparty_url
                        
                        let navigationController = UINavigationController(rootViewController: vc)
                        navigationController.modalPresentationStyle = .fullScreen
                        self.present(navigationController, animated: true, completion: nil)
                        
                    } else {
                        if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg")
                        {
                            self.alertUtility.showAlertDefault(vc: self, message: con)
                        } else {
                            self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                        }
                    }
                }
                else {
                    let playerData = self.videoData
                    playerData?.parentContentName = self.name
                    playerData?.childContentName = self.name
                    playerData?.duration = output.data?.mediaDetails?.trailerDetails?.duration//self.videoDurations ?? ""
                    playerData?.contentStory = self.story ?? ""
                    self.appD.currentPlayerContentId = self.videoData?.contentUniqID ?? ""
                    self.appD.prevPlayerContentId = ""
                    self.playVideo(with: self.videoData ?? MuviPlayerModel())
                }
            } else {
                self.tableView.isUserInteractionEnabled = true
            }
        }
    }
    
    
    /// goView : used for sending to Signin Viewcontroller
    ///
    /// - Parameter sender: Int
//    @objc func goView(_ sender: Int)
//    {
//
//        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
//        let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
//
//        destination.video_URL = self.mainContentEpisode[sender].video_url
//        destination.muvi_uniq_id = self.dataAarray[0].contentUuid
//        destination.movie_stream_Id = self.mainContentEpisode[sender].movie_stream_uniq_id
//        destination.content_types_id = "3"
//        //destination.censorRationg = self.dataAarray[0].censor_rating ?? ""
//        destination.poster = self.mainContentEpisode[sender].poster_url ?? ""
//        destination.permalink = self.mainContentEpisode[sender].permalink
//
//        destination.name = self.mainContentEpisode[sender].episode_title
//       // destination.genre = self.dataAarray[0].genre
//        destination.duration = self.mainContentEpisode[sender].video_duration
//        destination.story = self.mainContentEpisode[sender].episode_story
//        destination.date = self.mainContentEpisode[sender].episode_date
//        destination.mainPageComing = "mainPage"
//
//
//    }
    
    
    /// getSubscriptionPlans : This function is used to get the list of plans for the studio.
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
                        self.activityIndicator.stopAnimating()
                        //  self.playButton()
                        
                    }
                    if code == 457 {
                        self.activityIndicator.stopAnimating()
                        //  self.playButton()
                    }
                    if code == 200 {
                        
                        let myBoard: NSArray = parseJSON["plans"] as! NSArray
                        
                        if myBoard.count > 0{
                            
                            self.callForProfileContent()
                            self.activityIndicator.stopAnimating()
                        }
                        else{
                            
                            self.activityIndicator.stopAnimating()
                            //  self.playButton()
                        }
                    }
                }
        }
    }
    
    /// callForProfileContent : This function is used to get the profile details of an user.
    func callForProfileContent()
    {
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        let id = defaults.string(forKey: "id")
        
        
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            self.activityIndicator.startAnimating()
            //            self.registerUser()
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
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }
                        
                    }
                    else
                    {
                        self.activityIndicator.stopAnimating()
                        
                        //self.playButton()
                        
                        
                        // JLToast.makeText("User data retrieved successfully", duration: 2.5).show()
                        DispatchQueue.main.async(execute: { () -> Void in
                            // Show the alert
                            
                            
                            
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
            // Connect to internet and and choose any sorting option to reload.
            
            //            self.view.makeToast("No internet connection. Please try again.", backgroundColor: nil, messageColor: nil)
            activityIndicator.stopAnimating()
            
        }
    }
    
    
    
    /// postForProfile : webservice calld call for getting whether the user is subsrcibed or not
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: Getting response as _ succeeded and _msg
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
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            NSLog("3")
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
    /////////************************************************
    
    /// viewAll : for sending viewallViewcontroller
    ///
    /// - Parameter sender: UIButton
    func viewAll(_ sender: UIButton)
    {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
        
        navigationController?.pushViewController(destination, animated: true)
        
        let barItem = UIBarButtonItem()
        barItem.title = ""
        navigationItem.backBarButtonItem = barItem
    }
    /// buttonClicked : This function is used to navigate to CastViewController to show the cast and crew.
    @objc func buttonClicked()
    {
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "CastViewController") as! CastViewController
        destination.castData = self.ParentContentList?.castDetails?.map({ return
                   CastViewModel(castModel: $0)
               }) ?? [CastViewModel]()
        //navigationController?.pushViewController(destination, animated: true)
        //self.presentViewController(destination, animated: true, completion: nil)
       // destination.permalink = self.ParentContentList?.contentUuid
        //destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
       // print("muviuinqid:\(String(describing: self.dataAarray[0].muvi_uniq_id))")
//        let navigationController = ActionBarNavController(rootViewController: destination)
//        navigationController.modalPresentationStyle = .fullScreen
//        present(navigationController, animated: true, completion: nil)
        self.navigationController?.pushViewController(destination, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if tableView.tag == 1{
            return 130
        }
        else{
            switch indexPath.section{
            case 0:
                
               // return UITableView.automaticDimension
                return UIScreen.main.bounds.width * 9/16
            case 1:
                return 31//UITableView.automaticDimension
            case 2:
                if ((self.story == "") && ((self.ParentContentList?.castDetails?.count ?? 0) == 0)){
                    return 0
                }
                else{
                    return UITableView.automaticDimension
                }
            case 3:
    
                
                if let sizeTxt = UserDefaults.standard.object(forKey: "CellSize_child") as? String {
                    if sizeTxt == "Potrait" {
                        
                        if UIDevice.current.userInterfaceIdiom == .pad {
                            
                            if self.ParentContentList?.childContent?.count ?? 0 > 5{
                                return (cellSizeChild.height * 2)+20
                            } else {
                                return cellSizeChild.height + 10
                            }
                            
                        } else {
                            if self.ParentContentList?.childContent?.count ?? 0 > 3{
                                return (cellSizeChild.height * 2)+20
                            } else {
                                return cellSizeChild.height + 10
                            }
                        }
                        
                    }
                    else{
                        
                        if UIDevice.current.userInterfaceIdiom == .pad {
                            
                            if self.ParentContentList?.childContent?.count ?? 0 > 3{
                                return (cellSizeChild.height * 2)+20
                            } else {
                                return cellSizeChild.height + 10
                            }
                            
                        } else {
                            if self.ParentContentList?.childContent?.count ?? 0 > 2{
                                return (cellSizeChild.height * 2)+20
                            } else {
                                return cellSizeChild.height + 10
                            }
                        }
                    }
                }
                else {
                    return 0
                }
                
            case 4:
                
                if self.relatedcontent_array_Vod.count == 0{
                    return 0
                } else {
                    return cellSizeRelatedContent.height + 6
                }
                
                if let sizeTxt = UserDefaults.standard.object(forKey: "CellSize_vod") as? String{
                    if sizeTxt == "Potrait"{
                        return (self.relatedcontent_array_Vod.count == indexPath.row) ? 140 : 200
                        
                        
                    }
                    else{
                        return (self.relatedcontent_array_Vod.count == indexPath.row) ? 164 : 100.5
                        
                        
                    }
                    
                }
                else {
                    return 0
                }
                

            default:
                return 0
            }
        }
        
    }
    var numOfItemToShow = 0
    var numOfRelatedContentToShow = 0
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 101{
            let childListCount =  self.ParentContentList?.childContent?.count ?? 0
            
            if childListCount > 0 {
                if self.cellSizeChild.width > cellSizeChild.height {
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        if childListCount >= 6{
                            numOfItemToShow = 6
                            return 6
                        } else {
                            numOfItemToShow = childListCount
                            return childListCount
                        }
                        
                    } else {
                        if childListCount > 4{
                            numOfItemToShow = 4
                            return 4
                        } else {
                            numOfItemToShow = childListCount
                            return childListCount
                        }
                    }
                } else {
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        if childListCount >= 10{
                            numOfItemToShow = 10
                            return 10
                        } else {
                            numOfItemToShow = childListCount
                            return childListCount
                        }
                        
                    } else {
                        if childListCount > 6{
                            numOfItemToShow = 6
                            return 6
                        } else {
                            numOfItemToShow = childListCount
                            return childListCount
                        }
                    }
                }
            }
            
        } else if collectionView.tag == 100{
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

        }
        return 0//(self.ParentContentList?.childContent?.count)!
        
    }
   
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell: FourthCell = collectionView.dequeueReusableCell(withReuseIdentifier: "FourthCell", for: indexPath) as! FourthCell
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        switch collectionView.tag {
        case 101:
            if (self.ParentContentList?.childContent?.count ?? 0 > numOfItemToShow) && (indexPath.item == numOfItemToShow-1){
                cell.accessibilityIdentifier = "View_all_child"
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
                cell.image.isHidden = false
                cell.playIconOnCell.isHidden = true
                
                if self.ParentContentList?.childContent?[indexPath.item].posters?.mobileApps != nil{
                    if (self.ParentContentList?.childContent?[indexPath.item].posters?.mobileApps?[0].fileUrl!)! == ""{
                        cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.image.contentMode = .scaleAspectFit
                            cell.image.backgroundColor = UIColor.gray
                            cell.image.layer.cornerRadius = self.appD.cornerRadius
                            cell.image.layer.masksToBounds = true
                            cell.image.clipsToBounds = true
                            cell.label.text = self.ParentContentList?.childContent?[indexPath.item].contentName
                        })
                        
                    } else {
                        cell.label.isHidden = true
                        
                        cell.image.kf.setImage(with: URL(string: self.ParentContentList?.childContent?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.image.contentMode = UIView.ContentMode.scaleAspectFit
                            cell.image.layer.cornerRadius = self.appD.cornerRadius
                            cell.image.clipsToBounds = true
                            cell.image.layer.masksToBounds = true
                            cell.image.backgroundColor = UIColor.clear
                        })
                    }
                } else{
                    cell.label.isHidden = false
                    
                    cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        cell.image.contentMode = .scaleAspectFit
                        cell.image.backgroundColor = UIColor.gray
                        cell.image.layer.cornerRadius = self.appD.cornerRadius
                        //cell.image.layer.masksToBounds = true
                        //cell.image.clipsToBounds = true
                        cell.label.text = self.ParentContentList?.childContent?[indexPath.item].contentName
                    })
                }
            }
            
        case 100:
            cell.accessibilityIdentifier = ""
            cell.viewAllView.isHidden = true
            cell.playIconOnCell.isHidden = true
            cell.label.text = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentName
            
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
                                cell.label.isHidden = true
                                cell.image.clipsToBounds = true
                                cell.image.backgroundColor = UIColor.clear
                            }
                        })
                    } else {
                        
                        cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.image.contentMode = .scaleAspectFit
                            cell.image.clipsToBounds = true
                            cell.image.backgroundColor = UIColor.gray
                            cell.label.isHidden = false
                            
                        })
                    }
                } else {
                    cell.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        cell.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        cell.image.contentMode = .scaleAspectFit
                        cell.image.clipsToBounds = true
                        cell.image.backgroundColor = UIColor.gray
                        cell.label.isHidden = false
                        
                    })
                }
                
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
            }
            
        default: break
            
        }
        return cell
    }
    
    @objc func playAction(){
        if (UserDefaults.standard.string(forKey: "Keylogin") != nil){
         self.isPPVSuncsFunc()
        }else{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                           
                            destination.mainPageComing = "no"
                            destination.mainPageComing = "episodeDetailsSignle"
           
                            destination.rating = self.rating
                            destination.review = self.reviews
                            print("Sujit:-\(String(describing: self.showrating))")
                            self.isDownloadClicked = true
                            destination.showrating = self.showrating
                            
                            destination.season_id = "0"
            
                            let navigationController = UINavigationController(rootViewController: destination)
                            navigationController.modalPresentationStyle = .fullScreen
                            present(navigationController, animated: false, completion: nil)
        }
    }
    override func didRotate(from fromInterfaceOrientation: UIInterfaceOrientation) {
        
        self.tableView.reloadData()
        self.tableView.layoutIfNeeded()
        
    }
    //Okay Here Now
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView.tag == 100{
            self.appD.multipartUUIDDict.removeAll()
            let cell = collectionView.cellForItem(at: indexPath)
            if cell?.accessibilityIdentifier == "View_all_rc" {
                //navigate to viewall page
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
                destination.permalink = self.ParentContentList?.contentUuid
                destination.call = "4"
                destination.titleName = "Related Content(s)"
                destination.relatedContentList = self.relatedcontent_array_Vod
                self.appD.loginPlay = false
                
//                let navBar = ActionBarNavController(rootViewController: destination)
//                navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false)
                self.navigationController?.pushViewController(destination, animated: true)
                return
            }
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
                            self.appD.multipartUUIDDict[1] = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                            self.navigationController?.pushViewController(destination, animated: false)
                            return
                        }
                    }
                    
                    self.playEndLevelChild(content: self.relatedcontent_array_Vod[indexPath.item].contentList[0])
                }else{
                    let destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                    destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                    destination?.parentContentName = self.parentContentName
                    self.navigationController?.pushViewController(destination!, animated: true)
                    
                }
            }
            else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentLevel == 0 && relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 0{
                let destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid ?? ""
                self.navigationController?.pushViewController(destination!, animated: true)
            }

            else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 1 && relatedcontent_array_Vod[indexPath.item].contentList[0].isParent == 1{
                let destination = self.storyboard!.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].contentList[0].contentUuid
                self.navigationController?.pushViewController(destination!, animated: true)
            }else if relatedcontent_array_Vod[indexPath.item].contentList[0].contentAssetType == 2{
                let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
                
                // destination.myPlayListvalueChecked = "true"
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
            
        }else if collectionView.tag == 101 {
            let cell = collectionView.cellForItem(at: indexPath)
            if cell?.accessibilityIdentifier == "View_all_child" {
                //navigate to viewall page
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
                destination.permalink = self.permalink ?? ""
                destination.call = "3"
                destination.titleName = levelName
                destination.parentContentList = self.ParentContentList
                self.navigationController?.pushViewController(destination, animated: true)
                return
            }
            //Fix it
            if self.ParentContentList?.childContent?[indexPath.item].isParent == 0 && self.ParentContentList?.childContent?[indexPath.item].contentParentUuid != nil {
                let destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                
                if self.ParentContentListForDownload == nil {
                    self.ParentContentListForDownload = self.ParentContentList
                }
                destination?.Isparent = (self.ParentContentList?.isParent)?.stringValue ?? ""
                destination?.parentPosterUrls = self.ParentContentListForDownload?.posters?.mobileApps?[0].fileUrl ?? ""
                destination?.parentName = self.ParentContentListForDownload?.contentName ?? ""
                destination?.parentUniqueId = self.ParentContentListForDownload?.contentUuid ?? ""
                destination?.seasonName = self.ParentContentList?.contentName ?? ""
                destination?.seasonPoster = self.ParentContentList?.posters?.mobileApps?[0].fileUrl ?? ""
                destination?.seasonNumber = self.ParentContentList?.contentUuid ?? ""
                destination?.permalink =  self.ParentContentList?.childContent?[indexPath.item].contentUuid ?? ""
                destination?.structureUuid = self.ParentContentList?.childContent?[indexPath.item].structureUuid ?? ""
               
                if self.ParentContentList?.childContent?[indexPath.item].contentLevel == 2 {
                    if self.ParentContentList?.childContent?[indexPath.item].rootParentUuid == nil {
                        self.appD.multipartUUIDDict[0] = self.rootParentUUIDDict
                    }
                    else {
                        self.appD.multipartUUIDDict[0] = self.ParentContentList?.childContent?[indexPath.item].rootParentUuid
                    }
                   
                    self.appD.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.item].contentParentUuid
                    self.appD.multipartUUIDDict[2] = self.ParentContentList?.childContent?[indexPath.item].contentUuid
                    destination?.structureUuid = self.ParentContentList?.childContent?[indexPath.item].structureUuid ?? ""
                    destination?.Isparent = "1"
                }
                else {
                    if self.ParentContentList?.childContent?[indexPath.item].contentLevel == 0{
                        self.appD.multipartUUIDDict[0] = self.ParentContentList?.childContent?[indexPath.item].contentUuid
                    }else if self.ParentContentList?.childContent?[indexPath.item].contentLevel == 1{
                        self.appD.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.item].contentUuid
                    }
                }

                self.navigationController?.pushViewController(destination!, animated: true)
            }else{
                let destination = self.storyboard!.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
                destination?.ParentContentListForDownload = self.ParentContentList
                destination?.permalink = self.ParentContentList?.childContent?[indexPath.item].contentUuid
                destination?.parentContentName = self.ParentContentList?.contentName ?? ""
                destination?.structureUuid = self.ParentContentList?.structureUuid
                
                if self.ParentContentList?.childContent?[indexPath.item].contentLevel == 0{
                    self.appD.multipartUUIDDict[0] = self.ParentContentList?.childContent?[indexPath.item].contentUuid
                }
                else if self.ParentContentList?.childContent?[indexPath.item].contentLevel == 1{
                    self.appD.multipartUUIDDict[0] = self.ParentContentList?.childContent?[indexPath.item].contentParentUuid ?? ""
                    self.appD.multipartUUIDDict[1] = self.ParentContentList?.childContent?[indexPath.item].contentUuid
                    destination?.structureUuid = self.ParentContentList?.childContent?[indexPath.item].structureUuid
                }
                
                self.navigationController?.pushViewController(destination!, animated: true)
            }
        }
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
            
            return self.cellSizeRelatedContent
            
        }else if collectionView.tag == 101{
            
            if(self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl!) == ""{
                
                return CGSize(width: cellSizeChild.width, height: cellSizeChild.height)//CGSize(width: width, height: height);
            }
            else if self.isPotrait_child{
                
                return cellSizeChild
            }
            else{
                let cellSize = self.getCollectionViewCellSize(imageUrl: self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? "")
                
                return cellSizeChild//CGSize(width: width, height: height);
                
            }
        }
        return CGSize(width: width, height: height);
        
    }
    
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
    
    var selectedIndex = 0
    var user_id = ""
   
    var mlvToken = ""
    var afterloginDownloadButtonClicked = false
    func showAlertForSuccessPayment(){
        var payment_success = "Thank you for your Payment"
        var payment_msg = "Already a link sent to your mail id"
        
        
        if let con = UserDefaults.standard.string(forKey:"payment_msg")
        {
            payment_msg = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"payment_success")
        {
            payment_success = con
        }
        
        
        
        let alertController = UIAlertController(title: "Alert", message: payment_msg  , preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: payment_success, style:.cancel) {
            UIAlertAction in
            self.dismiss(animated: true, completion: nil)
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    
    /// Playing end child from related content
    func playEndLevelChild(content: ContentList) {
        self.content_types_id = String(describing: content.contentAssetType)
        self.contentUuid = content.contentUuid ?? ""
        self.endLevelChildName = content.contentName ?? ""
        self.endLevelChildPoster = content.posters?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = content.banners?.mobileApps?[0].fileUrl ?? ""
        self.endLevelChildBanner = content.banners?.mobileApps?[0].fileUrl ?? ""
        
        //--Anu
        let selectedContentLevel = getContentLevel(structureUuid: content.structureUuid ?? "")
        
        //3-level
        if selectedContentLevel == 3 {
            //Root parent content
            if content.contentLevel == 0 {
                self.appD.multipartUUIDDict[0] = content.rootParentUuid
                self.structureUuid =  content.structureUuid
                self.Isparent = "1"
            }
            //Parent content
            else if content.contentLevel == 1 {
                self.appD.multipartUUIDDict[0] = content.rootParentUuid
                self.appD.multipartUUIDDict[1] = content.contentUuid
                self.structureUuid =  content.structureUuid
                self.Isparent = "1"
            }
            //Child content
            else if content.contentLevel == 2 {
                self.appD.multipartUUIDDict[0] = content.rootParentUuid
                self.appD.multipartUUIDDict[1] = content.contentParentUuid
                self.appD.multipartUUIDDict[2] = content.contentUuid
                self.structureUuid = content.structureUuid
                self.Isparent = "1"
            }
        }
        
        //2-level
        if selectedContentLevel == 2 {
            //Parent content
            if content.contentLevel == 0 {
                self.appD.multipartUUIDDict[0] = content.rootParentUuid
                self.structureUuid = content.structureUuid
                self.Isparent = "1"
            }
            //Child content
            else if content.contentLevel == 1 {
                self.appD.multipartUUIDDict[0] = content.rootParentUuid
                self.appD.multipartUUIDDict[1] = content.contentUuid
                self.structureUuid = content.structureUuid
                self.Isparent = "1"
            }
        }
        
        //Single part content
        if selectedContentLevel == 1 {
            self.appD.multipartUUIDDict[0] = content.contentUuid
            self.structureUuid = content.structureUuid
            self.Isparent = "1"
        }
        
        self.contentUuid = content.contentUuid ?? ""
        
        
//        if content.isParent == 0 {
//            if content.contentLevel == 2 {
//                self.appD.multipartUUIDDict[0] = content.rootParentUuid
//                self.appD.multipartUUIDDict[1] = content.contentParentUuid
//                self.appD.multipartUUIDDict[2] = content.contentUuid
//                self.structureUuid = content.structureUuid
//                self.Isparent = "1"
//            }
//
//        }
        
//        }else{
//            self.appD.audioBannerUrl = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
//            self.endLevelChildBanner = self.ParentContentList?.banners?.mobileApps?[0].fileUrl ?? ""
//        }
        // self.season_id = stories[section].contentList?[index].contentSeason ?? ""
        
        //        if  childMediaPublish == 0{
        //            self.showAlertForLaterPublish()
        //            return
        //        }
        
        
//        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
//            self.getVideoDetailsForEndChild(muvi_uniq_id ?? "", contentUuid ?? "")
//            return
//        }
            ///This will be implement later
            /*
             else if isFreeContent == "1" && UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "0"
             {
             self.objectOfHome.getVideoDetails(muvi_uniq_id ?? "", contentUuid ?? "" )
             return
             }
             */
//        else{
        // if (defaults.string(forKey: "Keylogin") != nil)
            if UserDefaults.standard.string(forKey: "Keylogin") != nil {
                DispatchQueue.main.async {
                    self.activityIndicator.startAnimating()
                    self.isPPVSuncsFunc()
                    //self.checkPPVSubscriptionForEndChild(contentUuid: self.contentUuid)
                    return
                }
            }
            else
            {
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                
                destination.mainPageComing = "episodeDetailsSignle"
                let navigationController = ActionBarNavController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                self.present(navigationController, animated: false)
            }
//        }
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
            self.activityIndicator.startAnimating()
            
            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.contentUuid) { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                   // isAuthorized = true
                    if isAuthorized == 1{
                        self.getVideoDetails("", "", self.isDownloadClicked)
                    }else{
                        self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code: 0)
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
                    // AudioPlayerManager.shared.pause()
                    //Close video player before audio player plays
                    if self.appD.pictureInPictureController != nil {
                        if self.appD.pictureInPictureController.isPictureInPictureActive {
                            self.appD.stopPIP = true
                            self.appD.pictureInPictureController.stopPictureInPicture()
                        }
                    }
                    
                    if output.data?.mediaDetails?.contentAssetType == 2 {
                        
                        let audioModel = output.data?.mediaDetails.map({ return
                            AudioPlayerModel(mediadetails: $0)
                        })
                        audioModel?.contentUniqID = contentUuid
                        self.playRelatedContentAudio(audioData: audioModel ?? AudioPlayerModel())
                    } else {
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
                        self.appD.chromeCast_title = self.endLevelChildName ?? ""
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
                            
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))! {
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                                destination.thirdparty_url = self.videoData?.thirdparty_url
                                navCon.modalPresentationStyle = .fullScreen
                                self.present(navCon, animated: true, completion: nil)
                                
                            } else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))! {
                                
                                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                                
                                vc.titleNav = "HTML Player"
                                vc.movieUrl = self.videoData?.thirdparty_url
                                
                                let navigationController = UINavigationController(rootViewController: vc)
                                navigationController.modalPresentationStyle = .fullScreen
                                self.present(navigationController, animated: true, completion: nil)
                                
                            } else {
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
    
    func playRelatedContentAudio(audioData: AudioPlayerModel) {
        
        self.appD.currentQueue.removeAll()
        
        let currentSong = QueueModel(name: self.endLevelChildName, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "", posterUrl: self.endLevelChildPoster, bannerUrl: self.endLevelChildBanner, content_types_id: "2", cast: "",0, isLive: 0)
       
        self.appD.currentQueue.append(currentSong)
         
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        
        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
        self.subView.isHidden = false
        self.audioMiniheight.constant = 60
        // self.heightconst.constant = 62
        
        self.appD.nameAudioPlaerPage = self.endLevelChildName
        
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        initialViewcontroller.posterUrl = self.endLevelChildPoster
        initialViewcontroller.name = self.endLevelChildName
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


}

extension EpisodeDetailsSingle: NoInternetConnectionViewDelegate{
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


extension String {
    mutating func deleteCharactersInRange(_ range: NSRange) -> String {
        let mutableSelf = NSMutableString(string: self)
        mutableSelf.deleteCharacters(in: range)
        self = mutableSelf as String
        return self
    }
}
