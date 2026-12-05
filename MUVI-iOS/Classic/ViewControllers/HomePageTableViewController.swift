//
//  HomePageTableViewController.swift
//
//  Copyright (c) 2019 Muvi. All rights reserved.
//

import UIKit
import SafariServices
import StoreKit

import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import Alamofire

import AuthenticationServices

import Muvi6APISDK

private let reuseIdentifier = "Cell"
private let useAutosizingCells = true

class HomePageTableViewController: UIViewController {
    var alertUtility = AlertUtility()
    
   // fileprivate var stories = [HomePageData]()
    fileprivate var stories = [FeatureContentListModel]()
    @IBOutlet weak var audioMiniview: UIView!
    @IBOutlet weak var tableView: UITableView!
    var codeExecuted = false
    var HeaderName = String()
    var token: String!  // for google fcm token key
    let appD = UIApplication.shared.delegate as! AppDelegate
    var navController:ActionBarNavController!
    var tapBGGesture: UITapGestureRecognizer!
    var window:UIWindow!
    var isSearchOn:Bool = false
    var sectionOffSet = 1
    var sectionId = [String]()
    var sectionList = [String]()
    var totalContent = [String]()
    var taskID:Int!
    var connection:NSURLConnection!
    var length:Int!
    var startTime:Date!
    var internetSpeed:Double!
    var lang = ""
    var logoutValue:Bool = false
    var mainArray = [[ContentData]]()
    var objectC = Controller()
    
    var offset = 1
    var limitNo = 3
    var activityIndicator :NVActivityIndicatorView!
    var linearLoader: LinearProgressView! // Updated loader
    var i = 0
    var content_types_id:String!
    var permalink:String!
    
    /// Stores the total number of  feature sections
    var featureSectionCount: Int = 0
    
    fileprivate var perPage = 5
    fileprivate var currentPage = 1
    fileprivate var numPages = 0
        
    var itemCount:Int!
    var titles:[Content] = [Content]()
    // uniq_id
    var muvi_uniq_id:String!
    // Story Content
    var story:String!
    //embeddedUrl String
    var embeddedUrl:String!
    //
    var movie_stream_uniq_id:String!
    var movie_id:String!
    var movie_stream_id:String!
    var ppv_plan_id:String!
    var full_movie:String!
    var genre:String = ""
    var release_date:String!
    //var content_types_id:String!
    var is_converted:String!
    var is_ppv:Int!
    // video duration
    var video_duration:String!
    
    var is_episode:String!
    //var overbutton : ASJOverflowButton!
    var arr: Array<Any>!
    
    var banner_url:[String] = [String]()
    
    var original:String!
    var mobile_view:String!
    var bannerList:[BannerListModel] = [BannerListModel]()
    var bannerUrl:[String] = [String]()
    
    var StaticBanner = ["banner.jpg"]
    /*comment by sujit for google chrome cast*/
    var chromecastTimer:Timer!
    var timer:Timer!
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    var remoteClient:GCKRemoteMediaClient!
    var mediaData:String!
//    var googleCastButto:GCKUICastButton!
   // private var deviceScanner: GCKDeviceScanner
    var mediaInformation: GCKMediaInformation?
    var castToSwitchButton:UIButton!
    //var subView = UIView()
    var leftBarButton: ENMBadgedBarButtonItem?
    var count = 0
    var notify:String!
    var initialLoadIPhone = 3
    // Outlet for cast view
       @IBOutlet weak var Castview: ChromeCastView!
    //Feature Section: Debashish
    var firstLoad: Bool = true
    var featureSections: Int = 2
    var currentSection: Int = 0
    var willStop: Bool = false
    let apiQueue = OperationQueue()
    var active_track_index:String = "0"
    var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var playerInput:[PlayerVCInputData] = [PlayerVCInputData]()
    var videoData:MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    
    // movie url
    var movieUrl:String!
    // Actual url
    var actualUrl:URL!
    // Variable used for getting serach coming string
    var searchComeing:String! = "no"
    var poster = ""
    var banner = ""
    var season_id = ""
    var castData: ChromcastOutputModel?
    //var for Cromecast playpause
    var activeCasting = false
    var chromeSeason = ""
    var episodeNumber = ""
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var ip:String!
    var player : AVAudioPlayer?
    var User_id:String!
    var name = ""
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    var actionToPerform = ""
    var bannerText = [String]()
    var video_card_enabled = 0
    var refreshControll : UIRefreshControl = UIRefreshControl()
    var controler = Muvi6ApiController()
    var buttonType = [Int]()
    var firstBannerText = [String]()
    var textOfButtonOnBanner = [String]()
    
    // Shimmer View
    var shimmer: HomeShimmer!
    ///
    var isPullToRefreshActive : Bool = false
    
    //sub menu
         var myList :[String] = []
         var myPermalinkList :[String] = []
         var sectionArray:[String] = []
         var subMenuTitle :[String] = []
         var subMenuPermalink :[String] = []
         var subMenuTitleMain = [[String]]()
         var subMenuPermalinkMain = [[String]]()
    
    static var bannerRegisterClicked = false
    enum Section: String {
        case Messaging
        case Internet
        case Productivity
        case Utility
    }
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appD.kGCKMediaDefaultReceiverApplicationID
    }()
    var bottomView = UIView()
    var bannerView: AACarousel!
    
    @IBOutlet weak var subtltview: UIView!
    @IBOutlet weak var subtlt: UIButton!
    @IBOutlet var headerView: UIView!
    @IBOutlet weak var headerScrollView: UIScrollView!
    @IBOutlet weak var tapView: UIButton!
    @IBOutlet weak var shimmerView: UIView!
    
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    required init?(coder: NSCoder) {
       super.init(coder: coder)
     
     }
//    required init(coder aDecoder: NSCoder) {
//
//        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
//            kGCKMediaDefaultReceiverApplicationID)
//        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
//        super.init(coder: aDecoder)!
//    }
    
    var isUserSubscribed = false
    var Isparent = ""
    var structureUuid = ""
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        print("inside viewdidload Homepage")
        self.appD.currentWindowPIP = UIApplication.shared.keyWindow
        
        // Add Refresh Control to Table View
        if #available(iOS 10.0, *) {
            tableView.refreshControl = refreshControll
        } else {
            tableView.addSubview(refreshControll)
        }
        // Configure Refresh Control
        self.refreshControll.addTarget(self, action: #selector(RefreshHomePageData), for: .valueChanged)
        refreshControll.tintColor = UIColor.navBarColor()
        
        
        self.appD.myBannerUrl.removeAll()
        // self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        if useAutosizingCells && tableView.responds(to: #selector(getter: UIView.layoutMargins)) {
            tableView.estimatedRowHeight = 144.5
            tableView.rowHeight = UITableView.automaticDimension
        }
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        //activityIndicator.startAnimating()
        
        // Linear Loader
        linearLoader = LinearProgressView(frame: CGRect(x: 0, y: self.view.bounds.size.height - 5, width: 300, height: 10))
//        linearLoader.backgroundColor = .red
//        linearLoader.backgroundProgressBarColor = .green
        linearLoader.progressBarColor = .textColor()
        linearLoader.heightForLinearBar = 5
        linearLoader.autoresizingMask = [.flexibleTopMargin]
        self.view.addSubview(linearLoader)
        // Shimmer View
        shimmer = HomeShimmer(frame: self.shimmerView.bounds)
        self.shimmerView.clipsToBounds = true
        self.shimmerView.addSubview(shimmer)
        self.shimmerView.backgroundColor = UIColor.appbackgroundColor()
        //self.view.addSubview(shimmer)
        
        // Set custom indicator
//        tableView.infiniteScrollIndicatorView = CustomInfiniteIndicator(frame: CGRect(x: -100, y: 0, width: 0, height: 0))
//        tableView.infiniteScrollIndicatorView?.isHidden = true
        // Set custom indicator margin
        tableView.infiniteScrollIndicatorMargin = 0
        
        // Set custom trigger offset
        tableView.infiniteScrollTriggerOffset = 500
        
        // Add infinite scroll handler
        tableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            self?.contentList()
        }
//        contentList()
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
                
        // load initial data
        tableView.beginInfiniteScroll(false)
        self.tableView.isUserInteractionEnabled = true
        setUpView()
        
        /// Geo block restriction
        NotificationCenter.default.addObserver(self, selector: #selector(self.showGeoBlockRestriction), name: NSNotification.Name(rawValue: "showGeoBlockRestriction"), object: nil)
        
        if !self.appD.isGeoBlockRestricted {
            self.showGeoBlockRestriction()
        }
        
    }
    
    @objc func showGeoBlockRestriction() {
        print("showGeoBlockRestriction")
        
        let geoBlockViewController = GeoBlockViewController(nibName: "GeoBlockViewController", bundle: nil)
        geoBlockViewController.modalPresentationStyle = .fullScreen
        // Present View "Modally"
        self.present(geoBlockViewController, animated: true, completion: nil)
        geoBlockViewController.messageLabel.text = self.appD.geoBlockErrorMsg
    }
    
    ///MARK:- THIS FUNCTION CALLS WHEN WE REFRESH THE PAGE
    @objc func RefreshHomePageData(){
        
        print("pull to refresh")
        refreshControll.beginRefreshing()
        currentPage = 1
        
        self.bannerUrl.removeAll()
//        self.stories.removeAll()
//        self.tableView.reloadData()
        tableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            self?.contentList()
        }
//        self.contentList()
        tableView.beginInfiniteScroll(true)
        self.tableView.isUserInteractionEnabled = true
    }
    func stringFromTime(interval: TimeInterval) -> String {
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    
    func playChildAudio(audioData: AudioPlayerModel) {
        
        self.appD.currentQueue.removeAll()
        
        let currentSong = QueueModel(name: self.name, permalink: audioData.contentUniqID ?? "", movieStreamID: audioData.contentUniqID ?? "", movieStreamUniqID: audioData.contentUniqID ?? "", uniq_id: audioData.contentUniqID ?? "", posterUrl: self.poster, bannerUrl: self.banner, content_types_id: "2", cast: "", 0, isLive: audioData.isLive ?? 0)
        //        let currentSong = QueueModel(name: self.ParentContentList?.childContent?[0].contentName ?? "", permalink: self.ParentContentList?.childContent?[0].contentUuid ?? "", movieStreamID: self.ParentContentList?.childContent?[0].contentUuid ?? "", movieStreamUniqID: self.ParentContentList?.childContent?[0].contentUuid ?? "", uniq_id: self.ParentContentList?.childContent?[0].contentUuid ?? "", posterUrl: self.ParentContentList?.childContent?[0].posters?.website?[0].fileUrl ?? "",content_types_id: "2",cast: self.castName.joined(separator: ", "))
        self.appD.currentQueue.append(currentSong)
        
        self.appD.content_uniq_id = audioData.contentUniqID ?? ""
        self.appD.stream_uniq_id = audioData.contentUniqID ?? ""
        AudioPlayerManager.shared.play(urlString: audioData.audioUrl ?? "")
        if audioData.resumeTime ?? 0.0 > 0 && UserDefaults.standard.string(forKey: "Keylogin") != nil{
            let time = CMTimeMake(value: Int64((audioData.resumeTime!)), timescale: 1)
            self.appD.resumePlay = true
            AudioPlayerManager.shared.seek(toTime: time)
        }
        self.audioMiniview.isHidden = false
        self.audioMiniheight.constant = 60
//        self.heightconst.constant = 62
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        initialViewcontroller.posterUrl = self.poster
        initialViewcontroller.name = self.name
        initialViewcontroller.genre = self.appD.genre
        
        self.appD.nameAudioPlaerPage = self.name
        
        let def = UserDefaults.standard
        def.setValue("no", forKey: "comingNow")
        
        def.synchronize()
        
        addChild(initialViewcontroller)
        
        initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        self.audioMiniview.addSubview(initialViewcontroller.view)
        
        NSLayoutConstraint.activate([
            initialViewcontroller.view.leadingAnchor.constraint(equalTo: audioMiniview.leadingAnchor),
            initialViewcontroller.view.trailingAnchor.constraint(equalTo: audioMiniview.trailingAnchor),
            initialViewcontroller.view.topAnchor.constraint(equalTo: audioMiniview.topAnchor),
            initialViewcontroller.view.bottomAnchor.constraint(equalTo: audioMiniview.bottomAnchor)
        ])
        
        initialViewcontroller.didMove(toParent: self)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
    }
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    
    open func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String)
    {
        if self.isInternetAvailable {
            ApiGateway.shared.getVideoMediaDetails(self.movie_stream_uniq_id) { (output, error) in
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
                        if output.data?.mediaDetails?.audioDetails?.fileUrl == nil{
                            self.alertUtility.showAlertDefault(vc: self, message: "No details available")
                        }else{
                            let audioModel = output.data?.mediaDetails.map({ return
                                AudioPlayerModel(mediadetails: $0)
                            })
                            audioModel?.contentUniqID = self.movie_stream_uniq_id
                            self.playChildAudio(audioData: audioModel ?? AudioPlayerModel())
                        }
                    } else {
                        
                        let contentData = output.data?.mediaDetails.map({ return
                            MuviPlayerModel(mediadetails: $0)
                        })
                        contentData?.contentUniqID = self.movie_stream_uniq_id
                        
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
                                    
                                } else {
                                    self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                                }
                            }
                        }else if self.movieUrls == ""{
                            self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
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

    /// This function is used to check for PPV Subscription.
    func isPPVSuncsFunc() {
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
            
            if self.muvi_uniq_id == nil {
                self.activityIndicator.stopAnimating()
                return
            }
            
            self.activityIndicator.startAnimating()
        
            let contentAuthorizationInput = ContentAuthorizationInput.init(userUuid: user_id, contentUuid: self.muvi_uniq_id, languageCode: "en", countryCode: "IN")
            
            ApiGateway.shared.isContentAuthorized(userUuid: contentAuthorizationInput.userUuid, contentUuid: contentAuthorizationInput.contentUuid, languageCode: contentAuthorizationInput.languageCode, countryCode: contentAuthorizationInput.countryCode) { output, error in
                DispatchQueue.main.async {
                   
                    if let output = output {
                        let isAuthorized = output.data?.isAuthorized?.authorized ?? 0
                       
                        //Already purchased the content
                        if isAuthorized == 1{
                            self.getVideoDetails("", "")
                        }
                        
                        //Content is not purchased
                        else if isAuthorized == 0 || isAuthorized == 2{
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
    
    func callppvListApi(){
        var countryCode = "IN"
        
        if UserDefaults.standard.value(forKey: "country_code") != nil {
            countryCode = UserDefaults.standard.value(forKey: "country_code") as? String ?? ""
        }
        
        var ppvPlanListInput : PpvPlanListInput!
        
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
                       
                        self.sendTopaymentPage(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.")
                    
                } else if let _ = error {
                    self.activityIndicator.stopAnimating()
                }
            }
        }
    }
    
    //{
//        if self.isInternetAvailable {
//            if self.noInternetView != nil{
//                self.noInternetView.isHidden = true
//            }
//            var user_id = ""
//            if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
//                user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
//            }
//            else{
//                if let c = UserDefaults.standard.object(forKey: "id"){
//                    user_id = c as! String
//                }
//                else{
//                    return
//                }
//            }
//
//            var purchaseType = "show"
//
//            if self.content_types_id == "3"{
//                purchaseType = "episode"
//            }
//            self.activityIndicator.startAnimating()
//            //=========
//
//            ApiGateway.shared.isContentAuthorized(userUuid: user_id, contentUuid: self.movie_stream_uniq_id ?? "") { (output, error) in
//                self.activityIndicator.stopAnimating()
//                if let output = output {
//                    let isAuthorized = output.data?.isContentAuthorized?.authorized ?? 0
//                   // isAuthorized = true
//                    if isAuthorized == 1{
//                        self.getVideoDetails("", "")
//                    }else{
//                        self.getPurchaseDetails(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert", desc: "You are not authorized to view this content.Please activate your subscription to watch video.",code: 0)
//                    }
//                } else {
//                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
//                    {
//                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//
//                    } else {
//                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                    }
//                }
//            }
//        }
//        else{
//            if self.noInternetView != nil{
//                self.noInternetView.isHidden = false
//            }
//            self.activityIndicator.stopAnimating()
//        }
//
//    }
    
    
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
        }
        self.audioMiniview.isHidden = true
        self.audioMiniheight.constant = 0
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
                metadata.setString(self.name  + " - Trailer", forKey: kGCKMetadataKeyTitle)
            }
            
        }
        else{
            print("isTrailer false")
            self.content_type = "1"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
            }
        }
        print("metadata above part")
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.season_id + " E " + self.episodeNumber
            metadata.setString(self.story ?? "",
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
        }
        if isTrailer == true{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.video_duration ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }else{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.video_duration ?? "")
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
            jsonObject.setValue(self.videoData?.chromecastLicenseUrl, forKey: "licenseUrl")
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
                jsonObject.setValue(self.name, forKey: "description")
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
        
        
        let _ : GCKCastContext = GCKCastContext.sharedInstance()
        
        if self.searchComeing == "lib"
        {
            
            let _ : GCKCastContext = GCKCastContext.sharedInstance()
            
        }
        else if self.searchComeing == "no"
        {
            //            //code for expand the mini view [ChromeCast]
            let _ : GCKCastContext = GCKCastContext.sharedInstance()
            
        }
        else{
            
            
            
        }
        print("enter into remote part")
        
        //}
        
        print("doen not enter into remote part")
        
    }
    ///MARK:- Code for in-app piurchase
    /// This function is used to get the Purchase Details.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the Description for Alert.
    ///   - code: It is used to set the Code.
    func getPurchaseDetails(title:String, desc:String,code:Int){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        
        self.GetMonetizationDetails(title: title, desc: desc, code: code)
        // self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
        
    }
    
    /// This function is used to get the MonetizationDetails.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the Description for Alert.
    ///   - code: It is used to set the Code.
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
        //======
        ApiGateway.shared.getMonetizationDetails("") { (output, error) in
            self.activityIndicator.stopAnimating()
            if let output = output {
                self.getPurchaseDetailsSubscription(title: title, desc: desc, code: code)
            } else {
                self.showPurchaseAlert(code: code)
            }
        }
         
    }
    func showAlertForNoMonetisation(){
        
        var no_monetisation = "No Monetizzation involved with your account, please activate"
        
        if let con = UserDefaults.standard.string(forKey:"no_monetisation")
        {
            no_monetisation = con
        }
        self.alertUtility.showAlertDefault(vc: self, message: no_monetisation)
    }
    
    /// This function is used to get the Plan List for a particular studio.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the description for Alert.
    ///   - code: It is used to set the code.
    func getPurchaseDetailsSubscription(title:String, desc:String,code:Int){
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
            
            ApiGateway.shared.getSubScriptionPlans() { (output, error) in
                self.activityIndicator.stopAnimating()
                if let output = output {
                    self.appD.subscriptionPlans.removeAll()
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
                    
                    self.callppvListApi()
                    
                    self.sendTopaymentPage(title: title, desc: desc)
                } else {
                    self.showPurchaseAlert(code: error?.errorCode ?? 0)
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
            
            
        }
        
        if self.PPVData?.code! == 430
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
    
    
    
    /// This function is used to show an alert with the option for Payment Page.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the Description for Alert.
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
                                                preferredStyle: UIAlertController.Style.alert)
        
        alertController.addAction(UIAlertAction(title:  purchaseButtonTitle,
                                                style: UIAlertAction.Style.default,
                                                handler: {(alert: UIAlertAction!) in
                                                    NSLog("OK Pressed")
                                                    
                                                    
                let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                
                if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
                    destination.page = "guestUser"
                }
    
                destination.isMultipartContent = (self.Isparent == "" || self.Isparent == "0") ? false : true
                destination.singlePartUUID = self.muvi_uniq_id
                destination.contentName = self.name
                destination.structureUuid = self.structureUuid
           
                self.appD.muvi_id = self.muvi_uniq_id
                self.appD.season_id = self.season_id
                self.appD.stream_unique_id = ""
            
                let navBar = UINavigationController(rootViewController: destination)
                navBar.modalPresentationStyle = .fullScreen
                self.present(navBar, animated: false)
                                                    
        }))
        let cancelAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            //self.dismiss(animated: false, completion:nil)
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    var PPVData: PPVCheckModel?
    var isApv:Int = 0
    
    
    override func viewWillAppear(_ animated: Bool) {
        let sectionCount = stories.count + 1
        if sectionCount >= 2 {
            for i in 1...sectionCount-1 {
                let indexPath = IndexPath(row: 0, section: i)
                if let cell = self.tableView.cellForRow(at: indexPath) as? CategoryRow {
                    cell.collectionView.isUserInteractionEnabled = true
                }
            }
            
        }
        
        if UserDefaults.standard.string(forKey: "Keylogin") == "YES" || UserDefaults.standard.string(forKey: "subscribed") == "true" {
           // self.setUpbuttonOnBanner()
            if self.bannerView != nil{
//                 loadBanner()
            }
           
        }
        
         if (self.appD.fromPaymentPage){
             self.appD.fromPaymentPage = false
             return
         }
         else if (self.appD.loginPlay) {
             print("fromBack", appD.fromBack)
             
             if !appD.fromBack {
                 actionAfterPayment()
             }
             appD.fromBack = false
         }
        
        //put as per discuss with somya
        UIBarButtonItem.appearance().tintColor = UIColor.navBarItemColorChange()
        
        //self.audioMiniview.isHidden = true
        if actionToPerform == "bannerpaymentclick"{
            actionToPerform = ""
            if UserDefaults.standard.string(forKey: "Keylogin") != "YES"{
                
            }
            else{
               // self.setUpbuttonOnBanner()
                if UserDefaults.standard.string(forKey: "freeUser") == "1"{
                    
                }
                else if UserDefaults.standard.string(forKey: "subscribed") == "true"  {
                    self.view.makeToast(message: UserDefaults.standard.string(forKey: "banner_subscription") ?? "You have already subscribed", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                else{
                    if self.appD.planId_array.count > 0{
                        let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                        let navBar = UINavigationController(rootViewController: destination)
                        navBar.modalPresentationStyle = .fullScreen
                        self.present(navBar, animated: false)
                        
                    }
                    else{
                        self.view.makeToast(message: self.appD.paymentErrorMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                }
            }
        }
        //        let statusBar: UIView = UIApplication.shared.value(forKey: "statusBar") as! UIView
        //        statusBar.isHidden = false
        
        
        
        self.getNoOfunreadNotification()
        self.appD.allowRotate = false
        if self.appD.comingFromChildContent == true
        {
            self.appD.comingFromChildContent = false
            let getSectionListOperation = BlockOperation{
                self.getSectionList()
            }
            apiQueue.addOperation(getSectionListOperation)
            let isPPVSuncsFuncOperation = BlockOperation{
                self.isPPVSuncsFunc()
            }
            apiQueue.addOperation(isPPVSuncsFuncOperation)
        }
        if AudioPlayerManager.shared.isPlaying()  {
            
            self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 60))
            
            self.audioMiniview.isHidden = false
            self.audioMiniheight.constant = 60
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appD.genre
            
            let def = UserDefaults.standard
            def.setValue("no", forKey: "comingNow")
            
            def.synchronize()
            
            addChild(initialViewcontroller)
            
            initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            self.audioMiniview.addSubview(initialViewcontroller.view)
            
            NSLayoutConstraint.activate([
                initialViewcontroller.view.leadingAnchor.constraint(equalTo: audioMiniview.leadingAnchor),
                initialViewcontroller.view.trailingAnchor.constraint(equalTo: audioMiniview.trailingAnchor),
                initialViewcontroller.view.topAnchor.constraint(equalTo: audioMiniview.topAnchor),
                initialViewcontroller.view.bottomAnchor.constraint(equalTo: audioMiniview.bottomAnchor)
                ])
            
            initialViewcontroller.didMove(toParent: self)
            
            
            
        }else
        {
            //self.subView.isHidden = true
            self.audioMiniview.isHidden = true
            self.audioMiniheight.constant = 0
        }
        GCKCastContext.sharedInstance().sessionManager.add(self)
        if self.appD.logout_value {
            
            // self.navigationItem.rightBarButtonItem?.isEnabled = false
            self.navigationItem.rightBarButtonItem?.isEnabled = true
            self.appD.menuShow = false
            self.firstLoad = true
            self.featureSections = 2
            self.currentSection = 0
            self.willStop = false
            // self.getSectionList()
            
            if UserDefaults.standard.string(forKey: "login") != nil{
                
                self.navController.setMenuList([UserDefaults.standard.string(forKey: "login") as Any,UserDefaults.standard.string(forKey: "btn_register") as Any, UserDefaults.standard.string(forKey: "language_popup_language") as Any])
            }
        }
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        if self.remoteClient == nil {
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.update), userInfo: nil, repeats: true);
        _ = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation") // editated by suraj
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        
        if UserDefaults.standard.string(forKey: "ip") != nil
        {
            
        }
        else{
            //commented by santanu
            self.callForIPAddress()
        }
        self.setNavigationBarItem()
    }
    
    // code changed
    override func viewWillDisappear(_ animated: Bool) {
        self.appD.menuShow = false
        self.navController.hideDropDownMenu()
        // GCKCastContext.sharedInstance().sessionManager.remove(self)
        
    }
    
    func getPurchaseDetailsSubscription()
    {
//        self.activityIndicator.startAnimating()
        
        let parameters: Parameters = ["authToken": self.appD.authToken,"device_type":"3"]
        
        
        Alamofire.request(self.appD.appBaseUrl + "getStudioPlanLists", method: .get, parameters: parameters)
            
            .responseJSON { response in
                //debugPrint(response)
                
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    print("BBMarlin\(dictionary)")
                    self.appD.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                    self.activityIndicator.stopAnimating()
                    if dictionary["code"] as? Int == 200{
                        self.activityIndicator.stopAnimating()
                        print("Status code:200")
                        
                        if let c = dictionary["plans"] as? NSArray{
                            
                            self.appD.price_array = [String]()
                            self.appD.name_array = [String]()
                            self.appD.description_array = [String]()
                            self.appD.planId_array = [String]()
                            self.appD.trial_array = [String]()
                            self.appD.subscriptionPlans.removeAll()
                            let myBoard: NSArray = c
                            if myBoard.count > 0{
                                for i in 0..<myBoard.count {
                                    let myResolutions = myBoard.object(at: i) as! NSDictionary
                                    if let c = myResolutions["price"] as? String{
                                        
                                        let currency = myResolutions["currency"] as? NSDictionary ?? NSDictionary()
                                        self.appD.price_array.append((myResolutions["price"] as? String)!)
                                        self.appD.name_array.append((myResolutions["name"] as? String)!)
                                        self.appD.description_array.append((myResolutions["short_desc"]
                                            as? String)!)
                                        self.appD.planId_array.append((myResolutions["unique_id"] as? String)!)
                                        self.appD.duration_array.append((myResolutions["frequency"] as? String)! + " " + (myResolutions["recurrence"] as? String)!)
                                        let currentPlan = PlanListModel(id: myResolutions["id"] as? String ?? "",price: myResolutions["price"] as? String ?? "", name: myResolutions["name"] as? String ?? "", short_desc: myResolutions["short_desc"] as? String ?? "", unique_id: myResolutions["unique_id"] as? String ?? "", frequency: (myResolutions["frequency"] as? String ?? ""), recurrence: (myResolutions["recurrence"] as? String ?? ""), symbol: (currency["symbol"] as? String ?? ""), trial_recurrence: (myResolutions["trial_recurrence"] as? String ?? ""), trial_period: (myResolutions["trial_period"] as? String ?? ""), isSelected: (myResolutions["id"] as? String ?? "" == myResolutions["default_plan"] as? String ?? ""),externalProductId:myResolutions["external_product_id"] as? String ?? "",currency_id:(currency["id"] as? String ?? ""))
                                        self.appD.subscriptionPlans.append(currentPlan)
                                    }
                                    else{
                                        
                                        
                                    }
                                    
                                }
                                
                                //add
                               // self.sendTopaymentPage(title: title, desc: desc)
                                
                            }
                            else{
                                //self.showPurchaseAlert(code: code)
                            }
                            
                        }
                        
                    }
                    else{
                       // self.showPurchaseAlert(code: code)
                    }
                    
                }
                
        }
        
    }
    
    // ViewAll button function
    /// viewAll : ViewAll button function
    /// - Retuns: Void
    @IBAction func viewAll(_ sender: UIButton)
    {
        
        // var bt : UIButton = (sender as? UIButton)!
        let bt = UIButton(type: .system) //Changed By Sagar
        UIView.animate(withDuration: 0.2 ,
                       animations: {
                        bt.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
                        bt.backgroundColor = UIColor.buttonSelectColor()
                        
        },
                       completion: { finish in
                        UIView.animate(withDuration: 0.2, animations: {
                            bt.transform = CGAffineTransform.identity
                            bt.backgroundColor = UIColor.navBarColor()
                            
                        })
        })
        
        if self.content_types_id == "1"
        {
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
            navigationController?.pushViewController(destination, animated: true)
            destination.content_types_id = self.content_types_id
            //destination.permalink = self.mainArray[0].
            
            
        }
        if self.content_types_id == "2"
        {
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
            navigationController?.pushViewController(destination, animated: true)
            destination.content_types_id = self.content_types_id
            destination.permalink = self.permalink
        }
        
    }
    
    /// getMenuList : For Getting the menu List
    /// - Retuns: Void
    
    func getMenuList() {
        //==========
        return
        let appMenuInput = AppMenuInput(languageCode: "", countryCode: "", outputString: DataModel.appMenu)
        ApiGateway.shared.getAppMenu(input: appMenuInput) { output, error in
            if let output = output {
                DispatchQueue.main.async {
                    self.myList = [String]()
                    self.myPermalinkList = [String]()
                    self.appD.myList.removeAll()
                    self.appD.myPermalinkList.removeAll()
                    self.appD.myList =  [String]()
                    self.appD.mylists.removeAll()
                    self.appD.mylists = [String]()
                    self.appD.myPermalinkList = [String]()
                    self.appD.footer_menuDis = [String]()
                    self.appD.footer_menuPer = [String]()
                    self.appD.subMenuTitleMain.removeAll()
                    self.appD.subMenuPermalinkMain.removeAll()
                    self.appD.footer_menuDis.removeAll()
                    self.appD.footer_menuPer.removeAll()
                    self.appD.staticPage.removeAll()
                    self.appD.staticPage_permalink.removeAll()
                    self.appD.staticPage_link_type.removeAll()
                    self.appD.settingPage_permalink.removeAll()
                    self.appD.settingPage.removeAll()
                    guard let myBoard = output.data else {
                        return
                    }
                    for index:Int in 0  ..< myBoard.count {
                        let lojson = myBoard[index]
                        if lojson.linkType == 0 || (lojson.linkType == 3 && (lojson.permalink == "faqs" || lojson.permalink == "blog" || lojson.permalink == "muvikart" || lojson.permalink == "playout")) {
                            
                            self.myPermalinkList.append(lojson.permalink ?? "")
                            self.myList.append(lojson.title ?? "")
                            self.appD.staticPage_link_type.append(String(describing: lojson.linkType))
                            if lojson.child != nil {
                                guard var childPart = lojson.child else {
                                    return
                                }
                                self.subMenuTitle.removeAll()
                                self.subMenuPermalink.removeAll()
                                if childPart.count > 0{
                                    for index:Int in 0 ..< childPart.count
                                    {
                                        let submenu = childPart[index]
                                        if submenu.linkType == 0{
                                            self.subMenuTitle.append(submenu.title ?? "")
                                            self.subMenuPermalink.append(submenu.permalink ?? "")
                                        }
                                    }
                                    self.appD.subMenuTitleMain.append(self.subMenuTitle)
                                    self.appD.subMenuPermalinkMain.append(self.subMenuPermalink)
                                }
                                else{
                                    let arr:[String] = [String]()
                                    self.appD.subMenuTitleMain.append(arr)
                                    self.appD.subMenuPermalinkMain.append(arr)
                                }
                            }
                            else{
                                self.appD.subMenuTitle = []
                                self.appD.subMenuPermalink = []
                                self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                                self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            }
                        }else if lojson.linkType == 1 || lojson.linkType == 2  {
                            
                            if((lojson.permalink ?? "").contains("about-us") || (lojson.permalink ?? "").contains("terms")){
                                
                                self.appD.settingPage_permalink.append(lojson.permalink ?? "")
                                self.appD.settingPage.append(lojson.title ?? "")
                                
                            }
                            else{
                                self.appD.staticPage_permalink.append(lojson.permalink ?? "")
                                self.appD.staticPage.append(lojson.title ?? "")
                                self.appD.footer_menuPer.append(String(describing: lojson.linkType))
                                self.appD.subMenuTitle = []
                                self.appD.subMenuPermalink = []
                                self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                                self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            }
                            
                        }
                        
                    }
                    if UserDefaults.standard.string(forKey: "Keylogin") != nil
                    {
                        self.appD.mylists.append(contentsOf: self.myList)
                        self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                        self.appD.myList.append(contentsOf: self.myList)
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                    }
                    else
                    {
                        self.appD.mylists.append(contentsOf: self.myList)
                        self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                        self.appD.myList.append(contentsOf: self.myList)
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                        
                    }
                    
                    self.setNavigationBarItem()
                }
                
            } else if let _ = error {
                self.activityIndicator.stopAnimating()
            }
        }
    }

    
    func actionAfterPayment(){
        // if self.dataAarray.count > 0{
        self.appD.loginPlay = false
        self.activityIndicator.startAnimating()
        self.isPPVSuncsFunc()
        return
        // }
    }
    var posterUrl:String = ""
    // var name:String = ""
    //var genre:String = ""
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.audioMiniview.isHidden = false
        self.audioMiniheight.constant = 60
        
    }
    
    @objc func hideMiniView()
    {
        self.audioMiniview.isHidden = true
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
    
    /// remoteRefreshDetailsLogout : remote refresh function
    ///
    /// - Parameter no:NSNotification
    @objc func remoteRefreshDetailsLogout(_ no:NSNotification)
        
    {
        self.willStop = false
        let getSectionListOperation = BlockOperation{
            self.getSectionList()
        }
        apiQueue.addOperation(getSectionListOperation)
        
    }
    
    
    @objc func reloadnotificationcount()
    {
        print("reloadnotificationcount called")
        self.getNoOfunreadNotification()
    }
    /// getNoOfunreadNotification : function for number of Notification
    /// - Returns: Void
    func getNoOfunreadNotification(){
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
                
            })
        }
    }
    /// CheckIfUserLoggedIn : function for Checking User Loggen in
    /// - Returns: Void
    func CheckIfUserLoggedIn(){
        let defaults = UserDefaults.standard
        
        
        let id = defaults.string(forKey: "id")
        let deviceID = UIDevice.current.identifierForVendor!.uuidString
        
        
        self.objectC.checkIfUserLoggedIn(params: ["authToken":self.appD.authToken,"user_id":id!, "device_type":"2","device_id":deviceID], url: self.appD.appBaseUrl + "CheckIfUserLoggedIn") {
            (succeeded: Bool, msg: String) -> () in
            
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    //    alert.show()
                    
                    
                    
                }
                else
                {
                    
                    if msg == "loggedin"{
                        
                    }
                    else{
                        //UserDefaults.standard.removeObject(forKey: "Keylogin")
                        UserDefaults.standard.removeObject(forKey: "id")
                        UserDefaults.standard.removeObject(forKey: "registeredemail")
                        UserDefaults.standard.removeObject(forKey: "subscribed")
                        UserDefaults.standard.removeObject(forKey: "loginDate")
                    }
                    
                    
                }
                
            })
        }
        
    }
    /// UpdateGoogleid : function for GoogleId Updation
    /// - Returns: Void
    func UpdateGoogleid(){
        let defaults = UserDefaults.standard
        
        let id = defaults.string(forKey: "id")
        let deviceID = UIDevice.current.identifierForVendor!.uuidString
        self.objectC.updateGoogleid(params: ["authToken":self.appD.authToken,"user_id":id!, "google_id":self.token,"device_id":deviceID], url: self.appD.appBaseUrl + "UpdateGoogleid") {
            (succeeded: Bool, msg: String) -> () in
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    //    alert.show()
                }
                else
                {
                }
                
            })
        }
    }
    /// settingsBGTapped : Setting Button Tappedfunction
    /// - Returns: Void
    @objc func settingsBGTapped()  {
        
        self.navController.hideDropDownMenu()
        self.appD.menuShow = false
        //self.headerView.isUserInteractionEnabled = true
        
    }
    override var shouldAutorotate: Bool{
        return false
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
    /// getLangTranslate : For Getting the Language Choose Option
    /// - Retuns: Void
    /// getLangTranslate : Function for Language Translate
    /// - Returns: Void
    func getLangTranslate(){
        
        _ = UserDefaults.standard
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.lang = c
        }
        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
            _ = Storage.retrieve("textTranslation\(self.lang)App.json", from: .caches, as: Data())
        }
        else {
            self.objectC.langTextPost(params: ["authToken": self.appD.authToken, "lang_code": self.lang], url: self.appD.appBaseUrl + "textTranslation") {
                (succeeded: Bool, msg: String) -> () in
                
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    if(!succeeded){
                        if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
                        {
//                            self.alertUtility.showAlertDefault(vc: self, message: con)
                        }else{
                            /// Commenting for demo purpose. Need to umcomment later
//                            self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
                        }
                        
                    }
                    else
                    {
                        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
                            Storage.remove("textTranslation\(self.lang)App.json", from: .caches)
                        }
                        if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                            Storage.addObject(Data(), to: .caches, as: "textTranslation\(self.lang)App.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                        }
                    }
                    
                })
            }
        }
    }
    
    /// changed by Santanu while optimisation for featurecontent according to selected language
    /// remoteRefresh : For getting featureContent according to selected Language
    /// - Parameter _notification: NSNotification
    /// - Returns: Void
    @objc func remoteRefresh(_ notification: NSNotification)
    {
        self.navigationItem.rightBarButtonItem?.isEnabled = false
        self.appD.menuShow = false
        self.firstLoad = true
        self.featureSections = 2
        self.currentSection = 0
        self.willStop = false
        
        self.getSectionList()
        
        
        
        if let c = UserDefaults.standard.string(forKey: "login"){
            
            self.navController.setMenuList([UserDefaults.standard.string(forKey: "login"),UserDefaults.standard.string(forKey: "btn_register"), UserDefaults.standard.string(forKey: "language_popup_language") ?? ""])
            
        }
    }
    //comingFromLogin
    @objc func comingFromLogin(_ notification: NSNotification)
    {
        self.navigationItem.rightBarButtonItem?.isEnabled = false
        self.appD.menuShow = false
        self.firstLoad = true
        self.featureSections = 2
        self.currentSection = 0
        self.willStop = false
        let getSectionListOperation = BlockOperation{
            self.getSectionList()
        }
        apiQueue.addOperation(getSectionListOperation)
        let isPPVSuncsFuncOperation = BlockOperation{
            self.isPPVSuncsFunc()
        }
        apiQueue.addOperation(isPPVSuncsFuncOperation)
    }
    
    /// getSectionList : For getting sectionList
    /// - Returns: Void
    func getSectionList(){
        sectionId = [String]()
        sectionList = [String]()
        totalContent = [String]()
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.appD.lang = c
            print("Default Language:-\(c)")
        }
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.User_id = UserDefaults.standard.string(forKey: "id")
        }else{
            self.User_id = ""
        }
        
        self.mainArray.removeAll()
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        UserDefaults.standard.removeObject(forKey: "sectionId")
        UserDefaults.standard.removeObject(forKey: "sectionList")
        UserDefaults.standard.removeObject(forKey: "totalContent")
        Storage.clear(.caches)
        //self.myCollectionView.reloadData()
        self.willStop = false
        self.sectionOffSet = 1
        
        let op1 = BlockOperation {
            self.getMenuList()
        }
        let op2 = BlockOperation {
            self.getLanguageTranslate()
        }
        apiQueue.addOperation(op1)
        apiQueue.addOperation(op2)
        
        self.navigationItem.rightBarButtonItem?.isEnabled = true
        
    }
    /// getLanguageTranslate : For Getting the Language Choose Option
    /// - Retuns: Void
    /// getLanguageTranslate : Function for Language Translate
    /// - Returns: Void
    func getLanguageTranslate(){
        
        _ = UserDefaults.standard
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.lang = c
        }
        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
            _ = Storage.retrieve("textTranslation\(self.lang)App.json", from: .caches, as: Data())
        }
        else {
            self.objectC.langTextPost(params: ["authToken": self.appD.authToken, "lang_code": self.lang], url: self.appD.appBaseUrl + "textTranslation") {
                (succeeded: Bool, msg: String) -> () in
                
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    if(!succeeded){
                        //    alert.show()
                        
                        
                    }
                    else
                    {
                        if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
                            Storage.remove("textTranslation\(self.lang)App.json", from: .caches)
                        }
                        if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                            Storage.addObject(Data(), to: .caches, as: "textTranslation\(self.lang)App.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                        }
//                        let op3 = BlockOperation {
////                            self.contentList()
//                        }
//                        self.apiQueue.addOperation(op3)
                        
                    }
                    
                })
            }
        }
        
    }
    
    /// searchOption : For SearchBar
    /// - Returns: Void
    @objc func searchOption(_ sender:AnyObject)
    {
        if !appD.moveToSearchPage {
            appD.moveToSearchPage = true
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
            self.navigationController?.pushViewController(destination!, animated: true)
        }
    }
    // MARK: - Image description
    
    /// getBannerSectionlist : For Getting the List Of Banners
    /// - Returns: Void
    func getBannerSectionlist()
    {
        //   //UIApplication.shared.beginIgnoringInteractionEvents()
        
        self.postForBannerList(params: ["authToken": appD.authToken], url: self.appD.appBaseUrl + "getBannerSectionList") { (succeeded: Bool, msg: String) -> () in
            print("StartBanner:- \(Date())")
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                print("endBanner:- \(Date())")
                //  //UIApplication.shared.endIgnoringInteractionEvents()
                if(!succeeded){
                    
                    /*if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                     {
                     self.view.makeToast(message: con, backgroundColor: nil, messageColor: nil)
                     
                     }else{
                     self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: nil)
                     
                     }*/
                    
                    
                }
                else
                {
                    print("self.bannerUrl.count:\(self.bannerUrl)")
                    
                    
                    
                }
            })
        }
    }
    
    /// postForBannerList : Post for BannerList
    /// - Parameter params: Allows Dictionary
    /// - Parameter url: String Url
    /// - Parameter postCompleted: Getting response Details
    /// - Returns: Void
    func postForBannerList( params : Dictionary<String, String>, url : String, postCompleted : @escaping (  _ succeeded: Bool,  _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        //        let jsonParameter: [String: Any] = ["authToken": self.appD.authToken]
        //
        //        do {
        //            request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
        //        } catch let error {
        //
        //            print(error.localizedDescription)
        //
        //        }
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
                        NSLog("2")
                        
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "Sorry, Something Wrong.")
                            
                        }
                        else
                        {
                            let myBoard: NSArray = (parseJSON["banner_url"] as? NSArray)!
                            
                            for index:Int in 0  ..< myBoard.count {
                                
                                _ = myBoard[index] as! String
                            }
                            
                            print("fdghsjkal")
                            print(self.banner_url.count)
                            print(self.banner_url)
                            
                            let myBoards:NSArray = (parseJSON["banners"] as? NSArray)!
                            
                            for indexx:Int in 0  ..< myBoards.count {
                                
                                let jsons = myBoards[indexx] as! NSDictionary
                                
                                if let original = jsons["original"] as? String
                                {
                                    self.original = original
                                }
                                else
                                {
                                    self.original = ""
                                }
                                if let mobile_view = jsons["mobile_view"] as? String
                                {
                                    self.bannerUrl.append(mobile_view)
                                }
                                else
                                {
                                    self.mobile_view = ""
                                }
                                
                            }
                            postCompleted(true, "Data Received")
                        }
                        
                    }
                        
                    else {
                        postCompleted(false, "Wrong")
                    }
                }
                else
                {
                    postCompleted(false, "Wrong")
                }
            }
            catch {
                postCompleted(false, "Wrong")
            }
        })
        
        task.resume()
        
    }
 /*   func setUpbuttonOnBanner(){
        self.textOfButtonOnBanner.removeAll()
        self.buttonType.removeAll()
        if self.stories.count > 0 {
            print("self.textOfButtonOnBanner before\(self.textOfButtonOnBanner)")
            let myBoardBannerText = self.stories[0].banner_section_list ?? []
            for index:Int in 0  ..< myBoardBannerText.count {
                let lojson = myBoardBannerText[index]
                self.buttonType.append(lojson.button_type ?? 0)
            }
            for index:Int in 0  ..< myBoardBannerText.count {
                let lojson = myBoardBannerText[index]
                if self.buttonType[index] == 2 {
//                    if UserDefaults.standard.string(forKey: "isFree") != "1" && (UserDefaults.standard.string(forKey: "subscribed") != "true" && self.appD.price_array.count > 0) {
//                         self.textOfButtonOnBanner.append("")
//                    }
                    if (UserDefaults.standard.string(forKey: "subscribed") != "true" && self.appD.price_array.count > 0) && UserDefaults.standard.string(forKey: "freeUser") != "1"   {
                       self.textOfButtonOnBanner.append(lojson.button_text == "" ? "Subscribe Now" : (lojson.button_text ?? "Subscribe Now"))
                   }else{
                      self.textOfButtonOnBanner.append("")
                    }
                   
                }
                else if self.buttonType[index] == 1{
                    if UserDefaults.standard.string(forKey: "Keylogin") != "YES"{
                    self.textOfButtonOnBanner.append(lojson.button_text == "" ? "Register" : (lojson.button_text ?? "Register") )
                    }else{
                         self.textOfButtonOnBanner.append("")
                    }
                }
                else{
                    self.textOfButtonOnBanner.append("")
                }
            }
             print("self.textOfButtonOnBanner after\(self.textOfButtonOnBanner)")
        }

    }*/
    
   
    func getContentSize(of featureContentList: inout [FeatureContentListModel]) {
        print("featureContentList.count =========\(featureContentList.count)")
        if featureContentList.count > 0 {
            for index in 0..<featureContentList.count {
                let posterUrl = featureContentList[index].sectionContentList?.contentList?[0].posters?.mobileApps?[0].fileUrl ?? ""
                
                if posterUrl == "" {
                    featureContentList[index].cellSize = CGSize(width: 140, height: 200)
                }
                else {
                    let urlString = featureContentList[index].sectionContentList?.contentList?[0].posters?.mobileApps?[0].fileUrl ?? ""
                    
                    if urlString == "" {
                        featureContentList[index].cellSize = CGSize(width: 140, height: 200)
                    }
                    else {
                        let url = URL(string: urlString)
                        let nsd = NSData(contentsOf: url!)
                        
                        if nsd != nil {
                            let image = UIImage(data: nsd! as Data)
                            let h = image?.size.height ?? 0
                            let w = image?.size.width ?? 0
                           
                            if w>h {
                                featureContentList[index].cellSize =  CGSize(width: 170, height: 95)
                            }
                            else {
                                featureContentList[index].cellSize =  CGSize(width: 140, height: 200)
                            }
                        }
                    }
                }
            }
        }
    }

    func reloadingFeatureContent(featureContentsListOutput: FeatureContentsListOutputResponse, isCache: Bool = false) {
        
        
        var featureContentArr: [FeatureContentListModel] = featureContentsListOutput.featuredContentList?.featuredContentList?.map({
            return FeatureContentListModel(featureSectionName: $0.featureSectionName, featureSectionType: $0.featureSectionType, featureSectionUuid: $0.featureSectionUuid, sectionContentList: $0.sectionContentList, cellSize: CGSize.zero)
        }) ?? [FeatureContentListModel]()
        
        if isCache {
            for i in 0..<featureContentArr.count {
                featureContentArr[i].cellSize = ImageSize.getImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)")
            }
            
        } else {
            //calculate 1st content width/height
            self.getContentSize(of: &featureContentArr)
            
            for i in 0..<featureContentArr.count {
                ImageSize.saveImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)", size: featureContentArr[i].cellSize)
            }
        }
            
        self.stories.append(contentsOf: featureContentArr)
        
//        self.currentPage += 1
        
//        let indexPath = IndexPath(item: 0, section: 0)
//        // update table view
//        self.tableView.beginUpdates()
//        //self.tableView.insertRows(at: indexPaths, with: .automatic)
//        self.tableView.insertSections(indexSet, with: .fade)
//        self.tableView.reloadRows(at: [indexPath], with: UITableView.RowAnimation.fade)
//        self.tableView.endUpdates()
        self.tableView.reloadData()
        self.refreshControll.endRefreshing()
        self.tableView.finishInfiniteScroll()
        self.shimmerView.isHidden = true
        self.shimmer.stopShimmeringEffect()
        
    }
    //changed by santanu for getting feature content according to selected language
    /// contentList : For Getting the Feature Content according to selected Language
    /// - Retuns: Void
    func contentList(fun: String = #function)
    {
        print("fun Name === \(fun)")
        
        if featureSectionCount > 0 {
            if (self.currentPage > Int(ceil((Double(self.featureSectionCount)/Double(self.perPage))))) {
//                print("##### \(self.currentPage), \(Int(ceil((Double(self.featureSectionCount)/Double(self.perPage)))))")
                self.tableView.finishInfiniteScroll()
                return
            }
        }
        
        self.navigationItem.rightBarButtonItem?.isEnabled = true
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.appD.lang = c
            print("Default Language:-\(c)")
        }
                
        if Reachability.isConnectedToNetwork() == true //|| Storage.fileExists("getAppHomeFeature\(sectionOffSet)\(self.appD.lang ?? "en").json", in: .caches) {
        {
            if self.currentPage == 1{
                self.shimmerView.isHidden = false
                self.shimmer.startShimmeringEffect()
            }
            if let con = UserDefaults.standard.string(forKey: "Keylogin")
            {
                self.User_id = UserDefaults.standard.string(forKey: "id")
            }else{
                self.User_id = ""
            }
            // Getting data from cache
            let apiName = "\(CacheOperation.cacheAPIName.FeatureContentsList.value)"
            if CacheData.hasCacheData(with: apiName) && (self.currentPage == 1){
                if let featureContentsListResp = CacheController.shared.getFeatureContentsListCacheData() {
                    self.reloadingFeatureContent(featureContentsListOutput: featureContentsListResp, isCache: true)
                } else {
                    if (!self.refreshControll.isRefreshing){
                        // self.linearLoader.startAnimation()
                    }
                }
            } else {
                if (!self.refreshControll.isRefreshing){
                   // self.linearLoader.startAnimation()
                }
            }
            
            self.refreshControll.endRefreshing()
            //============
            if self.shimmerView.isHidden {
                self.activityIndicator.startAnimating()
            }
            
            ApiGateway.shared.getFeatureContentsList(page: currentPage, perPage: perPage) { (output, page, error) in
                self.refreshControll.endRefreshing()
                self.tableView.finishInfiniteScroll()
                if let output = output {
                    self.featureSectionCount = output.featuredContentList?.pageInfo?.totalCount ?? 0
                    //=========
                    var featureContentArr: [FeatureContentListModel] = (output.featuredContentList?.featuredContentList?.map({
                        return FeatureContentListModel(featureSectionName: $0.featureSectionName, featureSectionType: $0.featureSectionType, featureSectionUuid: $0.featureSectionUuid, sectionContentList: $0.sectionContentList, cellSize: .zero)
                    }))!
                    //calculate 1st content width/height
                    self.getContentSize(of: &featureContentArr)
                    if page == 1 {
                        for i in 0..<featureContentArr.count {
                            ImageSize.saveImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)", size: featureContentArr[i].cellSize)
                        }
                        self.stories.removeAll()
                        self.currentPage = 1
                    }
                    self.stories.append(contentsOf: featureContentArr)
                    self.currentPage += 1
                    self.tableView.reloadData()
                    self.shimmerView.isHidden = true
                    self.shimmer.stopShimmeringEffect()
                    self.activityIndicator.stopAnimating()
                } else {
                    self.activityIndicator.stopAnimating()
                    self.shimmerView.isHidden = true
                    self.shimmer.stopShimmeringEffect()
                }
            }
               
        }
        else{
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                self.alertUtility.showAlertDefault(vc: self, message: con)
            } else {
                self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
            }
        }
    }
    
    func setUpView() {
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        
        ///MARK : - show status bar in ios 13
//        if #available(iOS 13.0, *) {
//
//            let statusBarView = UIView(frame: UIApplication.shared.statusBarFrame)
//            UIApplication.shared.keyWindow?.addSubview(statusBarView)
//            statusBarView.backgroundColor = UIColor.navBarColor()
//             
//
//        } else {
//            let statusBar = UIApplication.shared.value(forKeyPath: "statusBarWindow.statusBar") as? UIView
//            statusBar?.backgroundColor = UIColor.navBarColor()
//        }
      
        if Storage.fileExists("getAppHomeFeature\(UserDefaults.standard.integer(forKey: "HomePageSecOffset"))\(self.appD.lang ?? "en").json", in: .caches) {
            self.sectionOffSet = UserDefaults.standard.integer(forKey: "HomePageSecOffset")
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        sectionId = [String]()
        sectionList = [String]()
        totalContent = [String]()
        
        let opGetStudioPlanList = BlockOperation {
            self.getPurchaseDetailsSubscription()
        }
        apiQueue.addOperation(opGetStudioPlanList)
        let op1 = BlockOperation {
            self.getMenuList()
        }
        apiQueue.addOperation(op1)
        //self.getBannerSectionlist()
        let op2 = BlockOperation {
            self.getLangTranslate()
        }
        apiQueue.addOperation(op2)
        //        let op3 = BlockOperation {
        //            self.contentList()
        //        }
        //        apiQueue.addOperation(op3)
        // For getting target Name
        // String Url
        let urlstring = "http://radio.spainmedia.es/wp-content/uploads/2015/12/tailtoddle_lo4.mp3"
        let url = NSURL(string: urlstring)
        print("the url = \(url!)")
        self.play(url: url! as URL)
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        //for UDID
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        self.navigationItem.accessibilityLabel = "page_title"
        self.title = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
        
        
        //for token
        
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
        print("token:\(String(describing: token))")
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
//        self.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
//        self.navigationController?.navigationBar.shadowImage = UIImage()
//        self.navigationController?.navigationBar.isTranslucent = true
//        self.navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        
        self.navController = (self.navigationController as? ActionBarNavController)
        //self.navController.actionBarDelegate = self
        self.navController.actionBarDelegate = self
        if UIDevice.current.userInterfaceIdiom == .phone{
            if UIDevice.current.deviceType == .iPhone7{
                let slide = slideMenuController()
                slide?.changeLeftViewWidth(245)
            }
            else if UIDevice.current.deviceType == .iPhone7Plus || UIDevice.current.deviceType == .iPhone8Plus{
                let slide = slideMenuController()
                slide?.changeLeftViewWidth(UIScreen.main.bounds.width * 0.68)
            }
            else{
                let slide = slideMenuController()
                slide?.changeLeftViewWidth(245)
            }
        }
        else{
            let slide = slideMenuController()
            slide?.changeLeftViewWidth(300)
        }
        self.navigationController!.navigationBar.tintColor = UIColor.white;
        //Deleted Code By Sagar
        let button2 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(self.searchOption(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "search"
        
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        GCKCastContext.sharedInstance().sessionManager.add(self)
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: googleCastButto)
//        
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: googleCastButto)
        
//        navigationItem.leftItemsSupplementBackButton = true
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        
        //dipya--- for nav bar item color
        
        //Badge Notification added by Debashish
        let button3 = UIButton(type: .custom)
        button3.setFATitleColor(color: UIColor.navBarItemColorChange())
        button3.setFAIcon(icon: .FABell, iconSize: 24, forState: .normal)
        button3.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        
        button3.addTarget(self,
                          action: #selector(self.gotoNotification),
                          for: UIControl.Event.touchUpInside)
        
        //added by dipya for tags
        button3.accessibilityIdentifier = "notify_bell"
        
        let newBarButton = ENMBadgedBarButtonItem(customView: button3, value: "\(count)")
        newBarButton.badgeBackgroundColor = .red
        newBarButton.badgeTextColor = .white
        leftBarButton = newBarButton
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            count = 0
        }
        leftBarButton?.badgeValue = "\(count)"
        
        //CMS enabled by Dipya
        let defaults = UserDefaults.standard
        print("Defaults:\(String(describing: defaults.string(forKey: "isChromecastEnable")))")
        if defaults.string(forKey: "isChromecastEnable") == "0"{
            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"
            {
                navigationItem.setRightBarButtonItems([button2], animated: false)
            }
            else{
                navigationItem.setRightBarButtonItems([button2], animated: false)
            }
            
            
        }
        else
        {
            if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                navigationItem.setRightBarButtonItems([button2,spaceButton], animated: false)
            }
            else{
                navigationItem.setRightBarButtonItems([button2,spaceButton], animated: false)
            }
            
            
        }
        
        //activityIndicator.startAnimating()
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefreshDetailsLogout(_:)), name: NSNotification.Name(rawValue: "notificationIdForLogoutAll"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefresh(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.comingFromLogin(_:)), name: NSNotification.Name(rawValue: "FromHomePage"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        //if self.appD.menuShow == true{
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        GCKCastContext.sharedInstance().sessionManager.add(self)
        if self.logoutValue == true{
            if let con = UserDefaults.standard.string(forKey: "logout_success")
            {
                self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                
            }else{
                
                self.view.makeToast(message: "Logout Success", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
        
    }
    fileprivate func showAlertWithError(_ error: Error) {
        let alert = UIAlertController(title: NSLocalizedString("tableView.errorAlert.title", comment: ""),
                                      message: error.localizedDescription,
                                      preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: NSLocalizedString("tableView.errorAlert.dismiss", comment: ""),
                                      style: .cancel,
                                      handler: nil))
        
        alert.addAction(UIAlertAction(title: NSLocalizedString("tableView.errorAlert.retry", comment: ""),
                                      style: .default,
                                      handler: { _ in self.contentList() }))
        
        present(alert, animated: true, completion: nil)
    }
    
    override func canAutoRotate() -> Bool {
        return false
    }
    override func didRotate(from fromInterfaceOrientation: UIInterfaceOrientation) {
        tableView?.reloadData()
        
    }
    
    /// callForIPAddress : For Getting IPAdress of current Device
    /// - Returns: Void
    func callForIPAddress()
    {
        self.postForIp(params: ["authToken": appD.authToken], url: "https://api.ipify.org/?format=json") { (succeeded: Bool, msg: String) -> () in
                        
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                //self.collectionView.hidden = false
                if(!succeeded){
                    
                }
                else
                {
                    let defaults = UserDefaults.standard
                    defaults.set(self.ip, forKey: "ip")
                    defaults.synchronize()
                }
            })
        }
    }
    
    /// postForIp : For Sending post Request
    /// - Parameter params: Dictionary Value as String
    /// - Parameter url: String Url
    /// - Parameter postCompleted: returning Succeeded and Message
    /// - Returns: numerous values
    func postForIp( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "GET"
        var _: NSError?
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        
        //request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            // println("Response: \(response)")
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                if let parseJSON = json {
                    
                    if parseJSON["ip"] != nil
                    {
                        if let success = parseJSON["ip"] as? String {
                            NSLog("2")
                            //println("Succes: \(success)")
                            let isEqual = (success != "")
                            if isEqual == false{
                                NSLog("3")
                                postCompleted(false, "Authentication Failure")
                            }
                            else
                            {
                                let myBoard: String = parseJSON["ip"] as! String
                              
                                self.ip = myBoard
                              
                                postCompleted(true, "Data Received")
                            }
                            
                        }
                        return
                    }
                    else {
                        
                        postCompleted(false, "Wrong")
                    }
                }
                else
                {
                    postCompleted(false, "Wrong")
                }
            }
            catch {
                postCompleted(false, "Wrong")
            }
        })
        
        task.resume()
    }
    //function to swipe the banner
    /// tappedSwipe : function to swipe the banner
    /// - Returns: Void
    
    @objc func tappedSwipe()
    {
        print("swipe banner")
        //        print(self.appD.myBannerUrl[0])
        
        // self.bottomView.isHidden = false
        
        for _:Int in 0 ..< self.appD.myBannerUrl.count//self.bannerUrl.count
        {
            
            if self.appD.myBannerUrl.count > 1
            {
                
            }
        }
    }
    /// play : function for play
    /// - Parameter url: Allows Url
    /// - Returns: Void
    func play(url: URL) {
        print("playing \(url)")
        
        do {
            self.player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: Bundle.main.path(forResource: "01 Shugal Laga Le - Chef (Raghu Dixit) 190Kbps", ofType: "mp3")!), fileTypeHint:nil)
            
            player?.prepareToPlay()
            player?.volume = 0.0
            player?.play()
            player?.numberOfLoops = -1
        } catch let error as NSError {
            //self.player = nil
            print(error.localizedDescription)
        } catch {
            print("AVAudioPlayer init failed")
        }
    }
    
    @objc func secHeaderButtonTapped(sender: UIButton) {
         
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
        destination.permalink = sender.accessibilityLabel
        destination.call = "1"
        destination.titleName = stories[sender.tag].featureSectionName ?? ""
//        let nabvar = ActionBarNavController(rootViewController: destination)
//        nabvar.modalPresentationStyle = .fullScreen
//        self.present(nabvar, animated: false)
        if self.appD.topViewController() != destination{
        self.navigationController?.pushViewController(destination, animated: false)
        }
    }
}

// MARK: - Actions
extension HomePageTableViewController {
    
    @IBAction func handleRefresh() {
//        tableView.beginInfiniteScroll(true)
    }
}
// MARK: - UITableViewDataSource & UITableViewDelegate

extension HomePageTableViewController: UITableViewDelegate,UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return stories.count + 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "BannerCell") as! BannerCell
            self.bannerView = cell.bannerImageView
            self.bottomView = cell.bottomView
//            cell.backgroundColor = UIColor.buttonColor()
            
            self.bottomView.backgroundColor = UIColor.navBarColor()
            loadBanner()
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell") as! CategoryRow
        
            if stories.count >= indexPath.section{
                if (stories[indexPath.section-1].sectionContentList?.contentList?.count) ?? 0 > 0{
                    self.permalink = stories[indexPath.section-1].sectionContentList?.contentList?[indexPath.item].contentPermalink
                   
                    self.content_types_id = String(describing: stories[indexPath.section-1].sectionContentList?.contentList?[indexPath.item].contentAssetType)
            cell.currentSection = (indexPath.section-1)
            cell.fillData(sectionData: stories[indexPath.section-1])
            cell.delegateDetailsPage = self
                }
            }
            return cell
        }
        
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
         
        if section == 0 {
            return UIView()
        }
        else {
            let headerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 36))
            let headerLabel = UILabel()
            let headerButton = UIButton()
            headerView.addSubview(headerLabel)
            headerView.addSubview(headerButton)
            headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  nil, topConstant: 12, leftConstant: 4, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
            headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
            headerView.backgroundColor = .clear
            let section_name = stories[section-1].featureSectionName
            headerLabel.text = section_name ?? ""
            headerLabel.textColor = UIColor.textColor()
            headerLabel.accessibilityIdentifier = String(describing: section)
            
            if UIDevice.current.userInterfaceIdiom == .phone {
                headerLabel.font = UIFont.lblHeader()
                headerLabel.font = headerLabel.font.withSize(17)
            }
            else if UIDevice.current.userInterfaceIdiom == .pad {
                headerLabel.font = UIFont.lblHeader()
                headerLabel.font = headerLabel.font.withSize(20)
            }
            else {
                headerLabel.font = UIFont.lblHeader()
                headerLabel.font = headerLabel.font.withSize(15)
            }
            
            headerButton.accessibilityLabel = stories[section-1].featureSectionUuid
            headerButton.tag = section - 1
            headerButton.accessibilityIdentifier = "viewall\(section-1)"
            headerLabel.accessibilityIdentifier = "sectiontitle\(section-1)"
            headerLabel.accessibilityLabel = stories[section-1].featureSectionName
            headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
            headerButton.layer.cornerRadius = self.appD.cornerRadius
            headerButton.clipsToBounds = true
            headerButton.backgroundColor = UIColor.clear //buttonColor()
            headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 15, bottom: 5, right: 15)
            
            headerButton.setFATitleColor(color: UIColor.textColor())
            headerButton.setFAIcon(icon: .FAAngleRight, iconSize: 30, forState: .normal)
            headerButton.isHidden = true
            headerButton.accessibilityIdentifier = "\(section-1)"
            headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
            headerView.backgroundColor = .appbackgroundColor()
            
            let totalCountForSection = stories[section-1].sectionContentList?.pageInfo?.totalCount ?? 0
            let totalContentForEachSection = stories[section-1].sectionContentList?.contentList?.count ?? 0
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                if totalContentForEachSection > 10 {
                    headerButton.isHidden = false
                }
            }
            else if UIDevice.current.userInterfaceIdiom == .phone{
                if totalContentForEachSection > 5 {
                    headerButton.isHidden = false
                }
            }

            return headerView
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 0
        }
        else {
            guard stories[section - 1].sectionContentList != nil else { return 0 }
            return 36
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return tableView.frame.width * 0.5625
        }
        else {
            guard stories[indexPath.section - 1].sectionContentList != nil else { return 0 }
            return stories[indexPath.section - 1].cellSize.height + 10
            
        }
        return 200
    }
}
extension HomePageTableViewController: ActionBarNavControllerDelegate, UIGestureRecognizerDelegate, GCKSessionManagerListener,GCKGenericChannelDelegate, AACarouselDelegate {
    func bannerImageAction(index: Int) {
        
    }
    
    func bannerAction(index: Int, bannerType: VDType) {
        
    }
    
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String) {
        print("chrome cast")
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end in home page")
        guard error == nil else { return }
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        
        self.remoteClient = nil
        
        self.miniMediaViewController = nil
        //        self.subtltview.isHidden = true
        //        self.subtlt.isHidden = true
        
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
    }
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session bgjhfghfhg")
        self.appD.isReadyToCast = true
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let channel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        channel.delegate = self
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        jsonObject.setValue("https://www.planwallpaper.com/static/images/abstraction_light_neon_glitter_97687_1920x1080.jpg", forKey: "splash_image")
        
        
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonObject)
            if let json = String(data: jsonData, encoding: .utf8) {
                channel.sendTextMessage(json, error: nil)
                session.add(channel)
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        //chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(AppStoreCollectionViewLayoutDemoViewController.update), userInfo: nil, repeats: true);
    }
    //MARK: - GCKGenericChannel Delegates
    func castChannelDidConnect(_ channel: GCKGenericChannel) {
        
        print("Connected Channel")
        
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
        self.appD.isReadyToCast == true
    }
    func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
        print("Disconnected Channel")
        
        if self.chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        
    }
    
    @objc func update()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let _ : GCKCastContext = GCKCastContext.sharedInstance()
                let data = ChromeCastUtility.shared.getValue()
                
                
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                
                let videoDuration = Double((content_duration?.streamDuration) ?? 0.0)
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                
               // self.Castview.castSeason.text = data.castSeason
                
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
    
    //MARK: - BannerView Delegates
    /// downloadImages : function for downloading Image for BannerView
    /// - Parameter _url: Allows Url
    /// - Parameter _index: Allows Int
    /// - Returns: Void
    func downloadImages(_ url: String, _ index:Int) {
        
        let imageView = UIImageView()
        imageView.kf.setImage(with: URL(string: url)!, placeholder: UIImage(), options: [.transition(.fade(1))], progressBlock: nil, completionHandler: { (downloadImage, error, cacheType, url) in
            
            if let con = downloadImage {
                self.bannerView.images[index] = con
            }
            
        })
        
    }
    // MARK:- Click Action of button on banner
    func didSelectButtonOnBanner(_ view: AACarousel, _ index: Int) {
        
    }
    func didSelectCarouselView(_ view: AACarousel, _ index: Int) {
        

    }
    /// callBackFirstDisplayView : function for loading Image for Sliding in Banner
    /// - Returns: Void
    func callBackFirstDisplayView(_ imageView: UIImageView, _ url: [String], _ index: Int) {
        
        imageView.kf.setImage(with: URL(string: url[index]), placeholder: UIImage(), options: [.transition(.fade(1))], progressBlock: nil, completionHandler: nil)
        
    }
    
    /// loadBanner : For Loding Banner Image
    /// - Returns: Void
    
    func loadBanner()  {
        bannerView?.delegate = self
//        UserDefaults.standard.set(VDHomePageData.shared.bannerModel.bannerArray, forKey: "BannerUrl")
        
        if VDHomePageData.shared.bannerModel.bannerArray.count > 1
        {
            
            bannerView.isHidden = false
            bottomView.isHidden = false
            bannerView.setCarouselData(paths: VDHomePageData.shared.bannerModel.bannerArray, describedTitle: self.bannerText, isAutoScroll: true, timer: 5.0, defaultImage: "", buttonTitle: self.textOfButtonOnBanner)
            //optional method
            bannerView.setCarouselOpaque(describedTitle: false, pageIndicator: false)
            bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: UIColor.bannerTextColor(), layerColor: UIColor.black.withAlphaComponent(0.7))
        }
        else if VDHomePageData.shared.bannerModel.bannerArray.count > 0{
            
            bannerView.isHidden = false
            bottomView.isHidden = false
            bannerView.setCarouselData(paths: VDHomePageData.shared.bannerModel.bannerArray, describedTitle: self.bannerText, isAutoScroll: false, timer: 5.0, defaultImage: "",buttonTitle: self.textOfButtonOnBanner)
            //optional method
            bannerView.setCarouselOpaque( describedTitle: false, pageIndicator: true)
            bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: UIColor.bannerTextColor(), layerColor: UIColor.black.withAlphaComponent(0.7))
        }
        else
        {
            bannerView?.isHidden = true
//            bottomView.isHidden = true
        }
    }
    
    func bannerButtonAction(index: Int) {}
    
}

// MARK: - This delegate method is used to handle the no internet connection
extension HomePageTableViewController: NoInternetConnectionViewDelegate{
    
    func refreshCurrentViewController(sender: UIButton) {
        
        if self.isInternetAvailable{
            self.noInternetView.isHidden = true
            self.willStop = false
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            let op1 = BlockOperation {
                self.getMenuList()
            }
            apiQueue.addOperation(op1)
            
//            let op2 = BlockOperation {
//                self.getLangTranslate()
//            }
//            apiQueue.addOperation(op2)
            
            let getSectionList = BlockOperation{
                self.getSectionList()
            }
            apiQueue.addOperation(getSectionList)
            
            let getUnreadNotification = BlockOperation{
                self.getNoOfunreadNotification()
            }
            apiQueue.addOperation(getUnreadNotification)
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        
        self.isInternetAvailable = isInternetAvailable
    }
    
}

extension HomePageTableViewController: CellSelectionDelegate {
  func goToShortsPlayer(contentList:ContentList,sectionId:String){}

    func showNoVideoMessage() {
        
    }
    
    func showAlertMessage(msg: String) {
        
    }
    
    func gotoMiniPlayerPage(destination: UIViewController) {
        
    }
    
    func handleChildContentClickForCategoryCell(content: Muvi6APISDK.ContentList) {
        
    }
    
    func gotoDetailsPage(destination: ActionBarNavController) {
        
        if Reachability.isConnectedToNetwork() {
            present(destination, animated: false, completion: nil)
        } else {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func gotoDetailsPage(destination: UIViewController) {
        if self.appD.topViewController() != destination{
           self.navigationController?.pushViewController(destination, animated: false)
        }
        
//        if Reachability.isConnectedToNetwork() {
//            self.navigationController?.pushViewController(destination, animated: true)
//        } else {
//            if self.noInternetView != nil{
//                self.noInternetView.isHidden = false
//            }
//        }
    }
    
    func handleChildContentClick(index: Int,section: Int) {
        
        self.content_types_id = String(describing: stories[section].sectionContentList?.contentList?[index].contentAssetType)
        //  _ = stories[section].contentList?[index].contentEpisode
        
        // let is_converted = stories[section].contentList?[index].videoDetails?.encodingStatus
        // let childMediaPublish = stories[section].contentList?[index].is_media_published
        // self.muvi_uniq_id = stories[section].contentList?[index].muvi_uniq_id
        self.movie_stream_uniq_id = stories[section].sectionContentList?.contentList?[index].contentUuid
        self.name = stories[section].sectionContentList?.contentList?[index].contentName ?? ""
        self.story = stories[section].sectionContentList?.contentList?[index].contentDesc ?? ""
        self.poster = stories[section].sectionContentList?.contentList?[index].posters?.mobileApps?[0].fileUrl ?? ""
        self.banner = stories[section].sectionContentList?.contentList?[index].banners?.mobileApps?[0].fileUrl ?? ""
        self.appD.audioBannerUrl = stories[section].sectionContentList?.contentList?[index].banners?.mobileApps?[0].fileUrl ?? ""
       
        let sectionCount = stories.count + 1
        if sectionCount >= 2 {
            for i in 1...sectionCount-1 {
                let indexPath = IndexPath(row: 0, section: i)
                if let cell = self.tableView.cellForRow(at: indexPath) as? CategoryRow {
                    cell.collectionView.isUserInteractionEnabled = true
                }
            }
            
        }
        
        let allowedLabel = getContentLevel(structureUuid: stories[section].sectionContentList?.contentList?[index].structureUuid ?? "")
        
        //Parent content do not have child content
        if stories[section].sectionContentList?.contentList?[index].isParent == 0 && allowedLabel == 3 && stories[section].sectionContentList?.contentList?[index].contentLevel != 2 {
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            destination.Isparent = stories[section].sectionContentList?.contentList?[index].isParent ?? 0
            destination.permalink = stories[section].sectionContentList?.contentList?[index].contentUuid ?? ""
            //destination.ParentContentListForDownload = ""
            destination.posterurl = stories[section].sectionContentList?.contentList?[index].banners?.mobileApps?[0].fileUrl ?? ""
            destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
            destination.name = stories[section].sectionContentList?.contentList?[index].contentName ?? ""
            // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
            self.appD.multipartUUIDDict[1] = stories[section].sectionContentList?.contentList?[index].contentUuid ?? ""
            self.navigationController?.pushViewController(destination, animated: false)
            return
        }
        
        if stories[section].sectionContentList?.contentList?[index].isParent == 0 {
            //3-Level content
            if stories[section].sectionContentList?.contentList?[index].contentLevel == 2 {
                self.appD.multipartUUIDDict[0] = stories[section].sectionContentList?.contentList?[index].rootParentUuid
                self.appD.multipartUUIDDict[1] = stories[section].sectionContentList?.contentList?[index].contentParentUuid
                self.appD.multipartUUIDDict[2] = stories[section].sectionContentList?.contentList?[index].contentUuid
                self.structureUuid = stories[section].sectionContentList?.contentList?[index].structureUuid ?? ""
                self.Isparent = "1"
            }
            //2-Level content
            else if stories[section].sectionContentList?.contentList?[index].contentLevel == 1 {
                self.appD.multipartUUIDDict[0] = stories[section].sectionContentList?.contentList?[index].rootParentUuid
                self.appD.multipartUUIDDict[1] = stories[section].sectionContentList?.contentList?[index].contentUuid
                self.structureUuid = stories[section].sectionContentList?.contentList?[index].structureUuid ?? ""
                self.Isparent = "1"
            }
        }
        
        self.muvi_uniq_id = stories[section].sectionContentList?.contentList?[index].contentUuid
        
        if stories[section].sectionContentList?.contentList?[index].isParent == 0 && stories[section].sectionContentList?.contentList?[index].contentParentUuid != nil{
            if stories[section].sectionContentList?.contentList?[index].contentAssetType == 2{
                if UserDefaults.standard.string(forKey: "Keylogin") != nil || UserDefaults.standard.string(forKey: "UserIdForGuest") != nil
                {
                    
                    DispatchQueue.main.async {
                        
                        self.isPPVSuncsFunc()
                        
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
            }else{
                let destination = storyboard?.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
                destination.permalink = stories[section].sectionContentList?.contentList?[index].contentUuid ?? ""
                destination.name = stories[section].sectionContentList?.contentList?[index].contentName ?? ""
                destination.banner = stories[section].sectionContentList?.contentList?[index].banners?.mobileApps?[0].fileUrl ?? ""
                // destination.permalink = stories[0].banner_section_list?[index].banner_permalink
//                let navigationController = ActionBarNavController(rootViewController: destination)
//                navigationController.modalPresentationStyle = .fullScreen
                self.gotoDetailsPage(destination: destination)
                
            }
        }
        else{
            
            
            let destination = storyboard?.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            destination.permalink = stories[section].sectionContentList?.contentList?[index].contentUuid ?? ""
            destination.name = stories[section].sectionContentList?.contentList?[index].contentName ?? ""
            destination.banner = stories[section].sectionContentList?.contentList?[index].banners?.mobileApps?[0].fileUrl ?? ""
            // destination.permalink = stories[0].banner_section_list?[index].banner_permalink
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
            self.gotoDetailsPage(destination: destination)
            
        }
    }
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
}

//extension Muvi6APISDK.FeatureContentList {
//
//    var cellSize : CGSize? {
//
////        get {
////            return .zero
////        }
////        set {
////            print("cellSize")
//////            cellSize = newValue
////        }
//
//
//    }
//
//}


public struct FeatureContentListModel {
    //title
    var featureSectionName : String? = nil
    
    /// featureSectionType
    var featureSectionType: Int?
    
    /// featureSectionUuid
    var featureSectionUuid: String? = nil
    
//    /// app_token
//    var appToken: String? = nil
    
    /// app_token
//    var productKey: String? = nil
    
    var sectionContentList: SectionContentList?
//    var contentList:[ContentList]?
    
    var cellSize: CGSize = .zero
    
    var isMiniFeature: Int?
  
    var isRecentWatchSection: Bool?
    
    var showRanking: Bool?
  
    var featureCriteriaUuid: String?
}
