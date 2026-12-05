   //
   //  AppStoreCollectionViewLayoutDemoViewController.swift
   //  AppStoreCollectionViewLayout
   //
   //  Created by Pitiphong Phongpattranont on 7/26/2016.
   //  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
   //
   
   import UIKit
   //import CollectionViewShelfLayout
   import StoreKit
   import KFSwiftImageLoader
   private let reuseIdentifier = "Cell"
   //import NVActivityIndicatorView
   import CLabsImageSlider
   
   import Firebase
   //import FirebaseInstanceID
   import FirebaseMessaging
   import Alamofire
   
   ///satya
   protocol AppStoreCollectionSectionHeaderViewDelegate: class {
    func sectionHeaderViewDidTappedButton(_ view: AppStoreCollectionSectionHeaderView)
   }
   
   class AppStoreCollectionSectionHeaderView: UICollectionReusableView {
    
    let label: UILabel = UILabel()
    let button: UIButton = UIButton()
    let appD = UIApplication.shared.delegate as! AppDelegate
    var indexPath: IndexPath?
    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        
        self.indexPath = layoutAttributes.indexPath
    }
    
    weak var delegate: AppStoreCollectionSectionHeaderViewDelegate?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        isUserInteractionEnabled = true
        
        backgroundColor = UIColor.appbackgroundColor()
        label.translatesAutoresizingMaskIntoConstraints = false
        button.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        addSubview(button)
        
        label.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor).isActive = true
        label.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
        
        button.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor).isActive = true
        button.lastBaselineAnchor.constraint(equalTo: label.lastBaselineAnchor).isActive = true
        
        button.leadingAnchor.constraint(greaterThanOrEqualTo: label.trailingAnchor, constant: 8.0).isActive = true
        button.addTarget(self, action: #selector(AppStoreCollectionSectionHeaderView.buttonTapped), for: .touchUpInside)
        
        
    }
    
    @objc func buttonTapped() {
        
        delegate?.sectionHeaderViewDidTappedButton(self)
    }
    
    
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
   }
   
   //main class
   
   class AppStoreCollectionViewLayoutDemoViewController: UICollectionViewController, UIGestureRecognizerDelegate,UICollectionViewDelegateFlowLayout,ActionBarNavControllerDelegate,
    GCKSessionManagerListener, GCKDeviceScannerListener,GCKDeviceManagerDelegate,GCKGenericChannelDelegate,AACarouselDelegate
   {
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String) {
        print("chrome cast")
    }
    
    
    var codeExecuted = false
    var HeaderName = String()
    var token: String!  // for google fcm token key
    let appD = UIApplication.shared.delegate as! AppDelegate
    var navController:ActionBarNavController!
    var tapBGGesture: UITapGestureRecognizer!
    
    var window:UIWindow!
    
    enum Section: String {
        case Messaging
        case Internet
        case Productivity
        case Utility
    }
    
    @IBOutlet var myCollectionView: UICollectionView!
    @IBOutlet weak var bottomView: UIView!
    
    
    var isSearchOn:Bool = false
    // Pull Push Here
    var sectionOffSet = 1
    var sectionId = [String]()
    var sectionList = [String]()
    var totalContent = [String]()
    //var sectionId = 0
    var taskID:Int!
    var connection:NSURLConnection!
    var length:Int!
    var startTime:Date!
    var internetSpeed:Double!
    var lang = ""
    var logoutValue:Bool = false
    
    @IBOutlet weak var autoHeight: NSLayoutConstraint!
    
    
    @IBOutlet weak var bannerHeight: NSLayoutConstraint!
    
    @IBOutlet weak var bannerTrailing: NSLayoutConstraint!
    
    @IBOutlet weak var headerClabView: CLabsImageSlider!
    
    //For Showing Upper Banner
    @IBOutlet weak var bannerView: AACarousel!
    
    var mainArray = [[ContentData]]()
    var objectC = Controller()
    var optionmenu = OptionMenu()
    var offset = 1
    //var itemCount:String!
    @IBOutlet weak var bannerDescView: UIView!
    @IBOutlet weak var firstHeader: UILabel!
    @IBOutlet weak var secondHeader: UILabel!
    @IBOutlet weak var thirdHeader: UILabel!
    var limitNo = 3
    var activityIndicator :NVActivityIndicatorView!
    var i = 0
    var content_types_id:String!
    var permalink:String!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    @IBOutlet weak var subtltview: UIView!
    @IBOutlet weak var subtlt: UIButton!
    @IBOutlet var headerView: UIView!
    @IBOutlet weak var headerScrollView: UIScrollView!
    @IBOutlet weak var tapView: UIButton!
    // For No of Item
    var itemCount:Int!
    // Title Content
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
    var genre:String!
    var release_date:String!
    //var content_types_id:String!
    var is_converted:String!
    var is_ppv:Int!
    // video duration
    var video_duration:String!
    // token send status
    var isTokenSend:Bool = false
    // token
   
    // timer
    var timer:Timer?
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
   
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    var remoteClient:GCKRemoteMediaClient!
    var mediaData:String!
//    var googleCastButto:GCKUICastButton!
    private var deviceScanner: GCKDeviceScanner
    var mediaInformation: GCKMediaInformation?
    var castToSwitchButton:UIButton!
    
    var leftBarButton: ENMBadgedBarButtonItem?
    var count = 0
    var notify:String!
    var initialLoadIPhone = 3
    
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
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appd.kGCKMediaDefaultReceiverApplicationID
    }()
    
    required init(coder aDecoder: NSCoder) {
        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
            kGCKMediaDefaultReceiverApplicationID)
        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
        super.init(coder: aDecoder)!
    }
    override func canAutoRotate() -> Bool {
        return false
    }
    override func didRotate(from fromInterfaceOrientation: UIInterfaceOrientation) {
        collectionView?.reloadData()
        
    }
    
    override func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        // headerScrollView.auk.startAutoScroll(delaySeconds: 2)
    }
    
    
    
    /*code commented by santanu on may 30,2017 */
    //uncommented by dipya as there was crash in express play for ip
    
    
    /// callForIPAddress : For Getting IPAdress of current Device
    /// - Returns: Void
    func callForIPAddress()
    {
        self.postForIp(params: ["authToken": appd.authToken], url: "https://api.ipify.org/?format=json") { (succeeded: Bool, msg: String) -> () in
            
            
            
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
    var ip:String!
    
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
        
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        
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
                                
                                //self.ip = "67.45.172.164"
                                self.ip = myBoard
                                
                                print("scvghcbjDNcjknxzd")
                                print(self.ip)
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
    
    
    //test func here by suraj for background mode
    var player : AVAudioPlayer?
    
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
    
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end in home page")
        guard error == nil else { return }
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        
        self.remoteClient = nil
        
        self.miniMediaViewController = nil
        self.subtltview.isHidden = true
        self.subtlt.isHidden = true
        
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
        
        
    }
    
    func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
        print("Disconnected Channel")
        
        if self.chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        
    }
    
    //    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String) {
    //
    //        print("Naruto")
    //
    //    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        if let refreshedToken =  {
//            print("InstanceID token: \(refreshedToken)")
            self.token = FIRInstanceID.instanceID().token()
       // }
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        //        let statusBar: UIView = UIApplication.shared.value(forKey: "statusBar") as! UIView
        //        statusBar.isHidden = false
        if Storage.fileExists("getAppHomeFeature\(UserDefaults.standard.integer(forKey: "HomePageSecOffset"))\(self.appD.lang ?? "en").json", in: .caches) {
            self.sectionOffSet = UserDefaults.standard.integer(forKey: "HomePageSecOffset")
        }
        
        self.bannerView.isHidden = true
        self.bottomView.isHidden = true
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        sectionId = [String]()
        sectionList = [String]()
        totalContent = [String]()
       
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        let op1 = BlockOperation {
            self.getMenuList()
        }
        apiQueue.addOperation(op1)
        //self.getBannerSectionlist()
        let op2 = BlockOperation {
            self.getLangTranslate()
        }
        apiQueue.addOperation(op2)
        let op3 = BlockOperation {
            self.contentList(index: 0)
        }
        apiQueue.addOperation(op3)
        // For getting target Name
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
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
        
       // self.token = FIRInstanceID.instanceID().token()
        print("token:\(token)")
        myCollectionView.delegate = self
        self.navigationController?.navigationBar.isTranslucent = false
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
        self.collectionView!.register(NSClassFromString("FooterSectionCell"),forCellWithReuseIdentifier:"FooterSectionCell")
        self.navigationController!.navigationBar.tintColor = UIColor.white;
        if let layout = collectionView?.collectionViewLayout as? CollectionViewShelfLayout {
            layout.cellSize = CGSize(width: 140, height: 200)
            
            //Deleted Code By Sagar
            collectionView?.register(AppStoreCollectionSectionHeaderView.self, forSupplementaryViewOfKind: ShelfElementKindSectionHeader, withReuseIdentifier: "Header")
            
            let button2 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(AppStoreCollectionViewLayoutDemoViewController.searchOption(_:)))
            
            //added by dipya for tags
            button2.accessibilityIdentifier = "search"
            
//            googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//            googleCastButto.tintColor = UIColor.navBarItemColorChange()
//            GCKCastContext.sharedInstance().sessionManager.add(self)
//            let barBu:UIBarButtonItem = UIBarButtonItem(customView: googleCastButto)
//            
//            self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: googleCastButto)
            
            navigationItem.leftItemsSupplementBackButton = true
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
                              action: #selector(AppStoreCollectionViewLayoutDemoViewController.gotoNotification),
                              for: UIControl.Event.touchUpInside)
            
            //added by dipya for tags
            button3.accessibilityIdentifier = "notify_bell"
            let con = UserDefaults.standard.integer(forKey: "countt")
            
            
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
                    navigationItem.setRightBarButtonItems([leftBarButton!, button2], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([button2], animated: false)
                }
                
                
            }
            else
            {
                if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
                    navigationItem.setRightBarButtonItems([leftBarButton!, button2,spaceButton], animated: false)
                }
                else{
                    navigationItem.setRightBarButtonItems([button2,spaceButton], animated: false)
                }
                
                
            }
            
            
        }
        
        headerView.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.width * 0.5625)
        self.appd.headerHeight = self.view.frame.width * 0.5625
        // 9/16 = 0.5625
        headerView.accessibilityIdentifier = "banner_image"
        self.bottomView.backgroundColor = UIColor.buttonColor()
        
        activityIndicator.startAnimating()
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefreshDetailsLogout(_:)), name: NSNotification.Name(rawValue: "notificationIdForLogoutAll"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefresh(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        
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
        self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
       // self.registerFcmDevice()
    }
    /// checkFcmToken : for token
    @objc func checkFcmToken(){
        
        if let c = FIRInstanceID.instanceID().token(){
            
            self.token = c
            
            if self.isTokenSend == false{
                
                self.timer?.invalidate()
                self.isTokenSend = true
                self.registerFcmDevice()
                
            }
            
            
        }
    }
    @objc func registerFcmDevice() {
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
         self.token = FIRInstanceID.instanceID().token()
//        if let refreshedToken = FIRInstanceID.instanceID().token() {
//            print("InstanceID token: \(refreshedToken)")
//            self.token = String(refreshedToken)
//        }
        print("token:\(token)")
        
        
        //////////////////////////////////////
        self.sendFcmToken(params: ["authToken": (appd.authToken),"device_id": deviceID,"device_type":"2","fcm_token":self.token,"user_id":userId], url: (self.appd.appBaseUrl) + "RegisterMyDevice") { (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                // MBProgressHUD.hideAllHUDsForView(self.view, animated: true)
                
                if(!succeeded){
                    
                    print("error in seding")
                    
                }
                else
                {
                    
                    
                    print("sucessfully sent")
                }
            })
        }
    }
    /// getUniqueDeviceIdentifierAsString : function for device mngmnt
    /// - Returns: String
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
    
    //var token:String = ""
    /// sendFcmToken : post token
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: _succeeded and _msg
    func sendFcmToken( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        if let refreshedToken = FIRInstanceID.instanceID().token() {
            print("InstanceID token: \(refreshedToken)")
            self.token = String(refreshedToken)
        }
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.setValue("2", forHTTPHeaderField: "device_type")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(self.token, forHTTPHeaderField: "fcm_token")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("ResponseIPP: \(String(describing: response))")
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if json != nil {
                    postCompleted(true, "Wrong")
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
    /// remoteRefreshDetailsLogout : remote refresh function
    ///
    /// - Parameter no:NSNotification
    @objc func remoteRefreshDetailsLogout(_ no:NSNotification)
        
    {
        self.willStop = false
        self.getSectionList()
        
    }
    
    /// This function is used to go to notification page
    @objc func gotoNotification(){
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "Notificationn") as! Notificationn
        let navigationController = UINavigationController(rootViewController: destination)
        self.present(navigationController, animated: false, completion: nil)
    }
    
    /// loadBanner : For Loding Banner Image
    /// - Returns: Void
    
    func loadBanner()  {
        bannerView.delegate = self
        UserDefaults.standard.set(self.appD.myBannerUrl, forKey: "BannerUrl")
        if self.appD.myBannerUrl.count > 1
        {
            
            self.bannerView.isHidden = false
            self.bottomView.isHidden = false
            self.bannerView.setCarouselData(paths: self.appD.myBannerUrl, describedTitle: [""], isAutoScroll: true, timer: 5.0, defaultImage: "")
            //optional method
            bannerView.setCarouselOpaque(layer: true, describedTitle: true, pageIndicator: false)
            bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: nil, layerColor: nil)
        }
        else if self.appD.myBannerUrl.count > 0{
            
            self.bannerView.isHidden = false
            self.bottomView.isHidden = false
            self.bannerView.setCarouselData(paths: self.appD.myBannerUrl, describedTitle: [""], isAutoScroll: false, timer: 5.0, defaultImage: "")
            //optional method
            bannerView.setCarouselOpaque(layer: true, describedTitle: true, pageIndicator: true)
            bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: nil, layerColor: nil)
            
        }
        else
        {
            self.bannerView.isHidden = true
            self.bottomView.isHidden = true
        }
    }
    /// downloadImages : function for downloading Image for BannerView
    /// - Parameter _url: Allows Url
    /// - Parameter _index: Allows Int
    /// - Returns: Void
    func downloadImages(_ url: String, _ index:Int) {
        
        let imageView = UIImageView()
        imageView.kf.setImage(with: URL(string: url)!, placeholder: UIImage(), options: [.transition(.fade(1))], progressBlock: nil, completionHandler: { (downloadImage, error, cacheType, url) in
            
            if let con = downloadImage {
                self.bannerView.images[index] = downloadImage!
            }
            
        })
        
    }
    /// callBackFirstDisplayView : function for loading Image for Sliding in Banner
    /// - Returns: Void
    func callBackFirstDisplayView(_ imageView: UIImageView, _ url: [String], _ index: Int) {
        
        imageView.kf.setImage(with: URL(string: url[index]), placeholder: UIImage(), options: [.transition(.fade(1))], progressBlock: nil, completionHandler: nil)
        
    }
    
    /// startAutoScroll : function for starting Auto Scrolling of Banner
    /// - Returns: Void
    func startAutoScroll() {
        //optional method
        self.bannerView.startScrollImageView()
        
    }
    /// stopAutoScroll : function for closing Auto Scrolling of Banner
    /// - Returns: Void
    func stopAutoScroll() {
        //optional method
        self.bannerView.stopScrollImageView()
    }
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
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
                    
                    
                    /////////////
                    
                    
                    
                }
                
            })
        }
        
    }
    
    
    
    
    
    /*
     
     1-Login :new parameter(device_id , google_id ,device_type)
     2-CheckIfUserLoggedIn : parameter (authToken,user_id,device_type,device_id)
     3-LogoutAll : Parameter(device_type,authToken,email_id)
     4-UpdateGoogleid : parameter (authToken,user_id,google_id,device_id)
     5-RegisterUser : new parameter ( device_id, google_id, device_type )
     
     */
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
        
        //        var p:Parameters = ["authToken":self.appD.authToken,"user_id":id, "google_id":self.token,"device_id":deviceID]
        //
        //        Alamofire.request(self.appD.appBaseUrl + "UpdateGoogleid", method: .post, parameters: p)
        //
        //            .responseJSON { responds in
        //                debugPrint(responds)
        //                print(responds.result.value)
        //
        //                if let json = responds.result.value
        //                {
        //                    var dictionary:NSDictionary = json as! NSDictionary
        //
        //                    /*
        //                     {
        //                     "code": 200,
        //                     "status": "success",
        //                     "msg": "You have been logged out from all of our devices."
        //                     }
        //                     */
        //                    if dictionary["code"] as? Int == 200
        //                    {
        //                        //do some-thing
        //                    }
        //                }
        //        }
        
        
        //aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        
        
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
        
        
        //////////////////////////////////////////////////////////
        
    }
    
    
    @IBOutlet weak var trailingWidth: NSLayoutConstraint!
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
                            self.alertUtility.showAlertDefault(vc: self, message: con)
                        }else{
                            
                            self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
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
            
            self.navController.setMenuList([UserDefaults.standard.string(forKey: "login"),UserDefaults.standard.string(forKey: "btn_register"), UserDefaults.standard.string(forKey: "language_popup_language")])
            
        }
    }
    
    //added by sujit for autogenerated featured content
    var User_id:String!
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
        self.activityIndicator.startAnimating()
        self.view.addSubview(activityIndicator)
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
                        let op3 = BlockOperation {
                            self.contentList(index: 0)
                        }
                        self.apiQueue.addOperation(op3)
                        
                    }
                    
                })
            }
        }
        
    }
    
    
    
    
    //**************************option menu
    /// showMenu : For Calling ShowMenu
    /// - Parameter _sender: AnyObject
    /// - Returns: Void
    @objc func showMenu(_ sender:AnyObject)  {
        
        print("Called")
        //BY santanu for optimising showMenu function.
        if self.appD.menuShow == false {
            self.optionmenu.rightMenu(controller: self.navController, menuShow: self.appD.menuShow)
            self.appD.menuShow = true
        }
        else{
            self.navController.hideDropDownMenu()
            self.appD.menuShow = false
        }
    }
    
    
    /// actionBarDropDownChosenItem : For Submenu in Dropdown of MenuContent
    /// - Parameter _chosenItem: String
    /// - Returns: Void
    func actionBarDropDownChosenItem(_ chosenItem: String!) {
        
        self.optionmenu.menuAction(chosenItem: chosenItem, vc: self, controller: self.navController, showMenu: self.appD.menuShow)
        
    }
    /// logout : For user LogOut
    /// - Returns: Void
    func logout()
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        self.objectC.callLogOut(["authToken": self.appD.authToken,"login_history_id":login_history_id!], url: self.appD.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else
                {
                    self.getSectionList()
                    print("logout success")
                    var alert:String = ""
                    var sign_out_warning:String = ""
                    if let con = UserDefaults.standard.string(forKey: "sign_out_warning")
                    {
                        sign_out_warning = con
                    }else
                    {
                        sign_out_warning = "Are you sure you want to sign out ?"
                    }
                    if let con = UserDefaults.standard.string(forKey: "alert")
                    {
                        alert = con
                    }else
                    {
                        alert = "Alert"
                    }
                    var btncancel:String = ""
                    if let con = UserDefaults.standard.string(forKey: "btn_cancel")
                    {
                        btncancel = con
                    }else
                    {
                        btncancel = "Cancel"
                    }
                    var logout:String = ""
                    if let con = UserDefaults.standard.string(forKey: "logout")
                    {
                        logout = con
                    }else
                    {
                        logout = "Logout"
                    }
                    let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
                    
                    //Create and add the Cancel action
                    let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
                        //Do some stuff
                    }
                    actionSheetController.addAction(cancelAction)
                    //Create and an option action
                    let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
                        
                        
                        
                        UserDefaults.standard.removeObject(forKey: "Keylogin")
                        UserDefaults.standard.removeObject(forKey: "id")
                        UserDefaults.standard.removeObject(forKey: "registeredemail")
                        UserDefaults.standard.removeObject(forKey: "subscribed")
                        UserDefaults.standard.removeObject(forKey: "loginDate")
                        UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
                        UserDefaults.standard.synchronize()
                        NSLog("Removed Key")
                        
                    }
                    
                    actionSheetController.addAction(nextAction)
                    //Add a text field
                    
                    self.navController.hideDropDownMenu()
                    
                    self.present(actionSheetController, animated: true, completion: nil)
                    
                    
                }
                
            })
        }
        
    }
    
    /// searchOption : For SearchBar
    /// - Returns: Void
    @objc func searchOption(_ sender:AnyObject)
    {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        
        
        let navBar = UINavigationController(rootViewController: destination!)
        self.present(navBar, animated: false, completion: nil)
        
    }
    
    // MARK: - Image description
    
    /// getBannerSectionlist : For Getting the List Of Banners
    /// - Returns: Void
    func getBannerSectionlist()
    {
        //   //UIApplication.shared.beginIgnoringInteractionEvents()
        
        self.postForBannerList(params: ["authToken": appd.authToken], url: self.appd.appBaseUrl + "getBannerSectionList") { (succeeded: Bool, msg: String) -> () in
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
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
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
    
    
    
    
    
    //changed by santanu for getting feature content according to selected language
    /// contentList : For Getting the Feature Content according to selected Language
    /// - Retuns: Void
    
    func contentList(index:Int)
    {
        self.navigationItem.rightBarButtonItem?.isEnabled = true
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            self.appD.lang = c
            print("Default Language:-\(c)")
        }
        
        if Reachability.isConnectedToNetwork() == true ||
            Storage.fileExists("getAppHomeFeature\(sectionOffSet)\(self.appD.lang ?? "en").json", in: .caches) {
            
            //  if self.appD.mySectionId.count > 0 && index < self.appd.mySectionId.count{
            
            // //UIApplication.shared.beginIgnoringInteractionEvents()
            self.activityIndicator.startAnimating()
            
            if let con = UserDefaults.standard.string(forKey: "Keylogin")
            {
                self.User_id = UserDefaults.standard.string(forKey: "id")
            }else{
                self.User_id = ""
            }
            self.objectC.getAppHomeFeature(["authToken":self.appD.authToken,
                                            "lang_code": (self.appD.lang)!,
                                            "sectionOffSet": "\(sectionOffSet)",
                "Index":String(index),
                "user_id": self.User_id],url: self.appD.appBaseUrl + "getAppHomeFeature")
            { (succeeded: Bool, msg: String,_ data:[[ContentData]], totalSection: Int) -> () in
                
                DispatchQueue.main.async(execute: { () -> Void in
                    //     //UIApplication.shared.endIgnoringInteractionEvents()
                    
                    print("endFeature:- \(Date())")
                    if (!succeeded)
                    {
                        //   //UIApplication.shared.endIgnoringInteractionEvents()
                        self.collectionView?.isHidden = false
                        self.willStop = true
                        self.activityIndicator.stopAnimating()
                        
                    }
                    else
                    {
                        self.activityIndicator.stopAnimating()
                        
                        if (!self.codeExecuted)
                        {
                            self.loadBanner()
                            self.codeExecuted = true
                        }
                        if data.count > 0{
                            
                            self.itemCount = Int(totalSection)
                            self.mainArray.append(contentsOf: data)
                            self.sectionId.append(contentsOf: self.appD.mySectionId)
                            self.sectionList.append(contentsOf: self.appD.mySectionList)
                            self.totalContent.append(contentsOf: self.appD.totalContent)
                            
                            UserDefaults.standard.set(self.sectionId, forKey: "sectionId")
                            UserDefaults.standard.set(self.sectionList, forKey: "sectionList")
                            UserDefaults.standard.set(self.totalContent, forKey: "totalContent")
                            
                            
                            //self.appD.homePageData.append(data)
                            self.collectionView?.isHidden = false
                            self.collectionView?.reloadData()
                            
                        }
                    }
                    
                })
            }
            
        }
        else{
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                self.alertUtility.showAlertDefault(vc: self, message: con)
            }else{
                
                self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
            }
            self.collectionView?.isHidden = true
            //self.tableView.backgroundColor = UIColor.white
            activityIndicator.stopAnimating()
        }
    }
    
    // code changed
    override func viewWillDisappear(_ animated: Bool) {
        self.appD.menuShow = false
        self.navController.hideDropDownMenu()
        // GCKCastContext.sharedInstance().sessionManager.remove(self)
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        print("viewDidAppear")
    }
    override func viewWillAppear(_ animated: Bool) {
        //        let statusBar: UIView = UIApplication.shared.value(forKey: "statusBar") as! UIView
        //        statusBar.isHidden = false
        self.getNoOfunreadNotification()
        self.appd.allowRotate = false
        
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
            
            if let c = UserDefaults.standard.string(forKey: "login"){
                
                self.navController.setMenuList([UserDefaults.standard.string(forKey: "login") as Any,UserDefaults.standard.string(forKey: "btn_register") as Any, UserDefaults.standard.string(forKey: "language_popup_language") as Any])
                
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
        
        if UserDefaults.standard.string(forKey: "ip") != nil
        {
            
        }
        else{
            //commented by santanu
            self.callForIPAddress()
        }
        self.setNavigationBarItem()
        
    }
    
    
    /// getMenuList : For Getting the menu List
    /// - Retuns: Void
    
    func getMenuList() {
        
        self.objectC.getmenulist(["authToken": (self.appD.authToken),"lang_code": (self.appD.lang)!], url: (self.appD.appBaseUrl) + "getAppMenu") {
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                if(!succeeded){
                    //    alert.show()
                    
                    self.activityIndicator.stopAnimating()
                    
                }
                else
                {
                    //self.activityIndicator.stopAnimating()
                    self.setNavigationBarItem()
                    
                    
                }
                //self.collectionView?.reloadData()
                
            })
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
                            bt.backgroundColor = UIColor.buttonColor()
                            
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
    // MARK: UICollectionViewDataSource
    
    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        print("mainArrayCount:-\(mainArray.count)")
        if mainArray.count == 0 {
            //mainArray = self.appD.homePageData
            return 0
        }
        else {
            return mainArray.count
        }
        
    }
    
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        //return appData[sections[section]]?.count ?? 0
        
        if mainArray.count > 0{
            
            return mainArray[section].count
            //    print("mainArrayCount///")
            //  print(mainArray[section].count) //Sagar (UnRunning Code)
            
        }
        else
        {
            return 0
        }
        
    }
    
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: reuseIdentifier, for: indexPath) as! AppStoreCollectionViewCell
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        //added by dipya for tags
        cell.accessibilityIdentifier = "content" + String(describing:indexPath.row + 1)
        
        if targetName == "Yesflix" || targetName == "Matas" || targetName == "Leasy" || targetName == "Euroman" || targetName == "Coolshop" || targetName == "Lumiere" || targetName == "Yodha" || targetName == "Indie Cine" || targetName == "Nuhbe TV"
        {
            
            cell.appNameLabel.isHidden = true
            cell.gradient.isHidden = true
            
        }
        else{
            
            
            cell.appNameLabel.isHidden = false
            cell.gradient.isHidden = false
        }
        
        //        var arr = mainArray[indexPath.section] as! [Content]
        if mainArray.count > 0{
            var arr = mainArray[indexPath.section] as! [ContentData]
            
            //changed by dipya for gabe
            
            
            if targetName == "Gabe"
            {
                cell.appNameLabel.text = ""
                
            }
            else
            {
                cell.appNameLabel.text = arr[indexPath.item].name
                
            }
            
            
            cell.appNameLabel.numberOfLines = 2
            // cell.genreName.isHidden = true
            
            //cell.appNameLabel.font = UIFont(name: "RobotoCondensed-Bold", size: 15)
            
            cell.appNameLabel.font = UIFont.btnViewAll()
            
            self.permalink = arr[indexPath.item].permalink
            self.content_types_id = arr[indexPath.item].content_types_id
            
            
            if targetName == "Gabe"
            {
                
                
                cell.appIconImageView.kf.setImage(with: URL(string: arr[indexPath.item].poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.appIconImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.appIconImageView.contentMode = .scaleAspectFit
                })
            }
            else if targetName == "Lumiere"{
                
                cell.appIconImageView.kf.setImage(with: URL(string: arr[indexPath.item].poster_url!), placeholder: UIImage(named: "logo"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.appIconImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.appIconImageView.contentMode = .scaleAspectFit
                })
            }
            else if targetName == "Matas" || targetName == "Euroman" || targetName == "Leasy"{
                
                cell.appIconImageView.kf.setImage(with: URL(string: arr[indexPath.item].poster_url!), placeholder: UIImage(named: "matasplace"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.appIconImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.appIconImageView.contentMode = .scaleAspectFit
                })
            }
                
            else{
                
                cell.appIconImageView.kf.setImage(with: URL(string: arr[indexPath.item].poster_url!), placeholder: UIImage(named: "logo"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    cell.appIconImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    
                    cell.appIconImageView.contentMode = .scaleAspectFit
                })
                
                
            }
            
            
        }
        
        cell.appIconImageView.clipsToBounds = true
        cell.appNameLabel.isHidden = true
        cell.gradient.isHidden = true
        cell.contentView.layer.cornerRadius = self.appD.cornerRadius
        cell.contentView.clipsToBounds = true
        cell.layer.cornerRadius = self.appD.cornerRadius
        cell.clipsToBounds = true
        return cell
    }
    
    override func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if indexPath.section == self.mainArray.count - 1{
            if !willStop
            {
                print("Section Offset: \(self.sectionOffSet)")
                self.sectionOffSet += 1
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = true
                }
                if self.isInternetAvailable{
                    self.contentList(index: 0)
                }
                else{
                    if self.noInternetView != nil{
                        self.noInternetView.isHidden = false
                    }
                }
                
            }
        }
        
    }
    
    override func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        let view = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "Header", for: indexPath)
        if mainArray.count <= 0 {
            return view
        }
        print("called santanu")
        view.backgroundColor = UIColor.clear
        //print(indexPath.section
        
        if let view = view as? AppStoreCollectionSectionHeaderView {
            if (indexPath as NSIndexPath).section >= self.sectionList.count {
                return view
            }
            let section_name = self.sectionList[(indexPath as NSIndexPath).section]
            view.label.text = " " + section_name
            
            view.label.textColor = UIColor.textColor()
            view.label.accessibilityIdentifier = String(describing: indexPath)
            
            if UIDevice.current.userInterfaceIdiom == .phone{
                
                view.label.font = UIFont.lblHeader()
                view.label.font = view.label.font.withSize(17)
            }
            else if UIDevice.current.userInterfaceIdiom == .pad
            {
                view.label.font = UIFont.lblHeader()
                view.label.font = view.label.font.withSize(20)
            }
            else{
                
                view.label.font = UIFont.lblHeader()
                view.label.font = view.label.font.withSize(15)
            }
            
            view.button.accessibilityLabel = self.sectionId[(indexPath as NSIndexPath).section]
            view.button.accessibilityIdentifier = "viewall" + String((indexPath as NSIndexPath).section + 1)
            view.label.accessibilityIdentifier = "sectiontitle" + String((indexPath as NSIndexPath).section + 1)
            view.label.accessibilityLabel = (self.sectionList[(indexPath as NSIndexPath).section])
            view.button.setTitleColor(UIColor.white, for: UIControl.State())
            view.button.titleLabel!.font =  UIFont.btnTitleLabel()//UIFont(name: "RobotoCondensed-Bold", size: 13)
            view.button.layer.cornerRadius = self.appD.cornerRadius
            view.button.clipsToBounds = true
            
            print(self.mainArray[(indexPath as NSIndexPath).section].count)
            
            view.button.backgroundColor = UIColor.clear//buttonColor()
            
            view.button.contentEdgeInsets = UIEdgeInsets(top: 5, left: 15, bottom: 5, right: 15)
            view.button.heightAnchor.constraint(equalToConstant: 40)
            if let c = UserDefaults.standard.string(forKey: "view_more"){
                view.button.setTitle("\(c) >", for: UIControl.State())
            }
            else{
                view.button.setTitle("View More >", for: UIControl.State())
            }
            view.button.setTitleColor(UIColor.buttonColor(), for: UIControl.State())
            var checkSec = 5
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            if(targetName == "Sango TV"){
                checkSec = 10
            }
            else{
                checkSec = 5
            }
            
            if Int(self.totalContent[(indexPath as NSIndexPath).section])! > checkSec{
                view.button.isHidden = false
            }
            else{
                view.button.isHidden = true
            }
            view.delegate = self
            
            view.button.accessibilityIdentifier = String(describing: indexPath)
        }
        
        return view
    }
    
    
    
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if self.mainArray.count <= 0 {
            return
        }
        var array = self.mainArray[indexPath.section] as! [ContentData]
        print("ContentTypes:-\(String(describing: array[indexPath.item].content_types_id))")
        print("count:-\(array.count)")
        
        if array.count > 0{
            
            if array[indexPath.row].content_types_id! == "1" || array[indexPath.row].content_types_id! == "2" ||   array[indexPath.row].content_types_id! == "4"
            {
                print("xxxx")
                //DetailsView.......
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
                //navigationController?.pushViewController(destination, animated: true)
                //self.presentViewController(destination, animated: true, completion: nil)
                
                
                var array = self.mainArray[indexPath.section] as! [ContentData]
                destination.permalink = array[indexPath.row].permalink
                destination.name = array[indexPath.row].name ?? ""
                print(array[indexPath.row].poster_url as Any)
                destination.poster = array[indexPath.row].poster_url
                if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected
                {
                    print("google cast connected")
                    destination.appD.isReadyToCast = true
                }
                else{
                    destination.appD.isReadyToCast = false
                }
                
                let navigationController = ActionBarNavController(rootViewController: destination)
                present(navigationController, animated: false, completion: nil)
                
                
            }
            
            if  array[indexPath.row].content_types_id! == "3"
            {
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
                
                let navigationController = ActionBarNavController(rootViewController: destination)
                present(navigationController, animated: false, completion: nil)
                
                var array = self.mainArray[indexPath.section] as! [ContentData]
                destination.permalink = array[indexPath.row].permalink
                destination.permalinkForFollow = array[indexPath.row].permalink ?? ""
                destination.name = array[indexPath.row].name ?? ""
                
            }
        }
    }
    @objc func update()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                print("StatusMedia:- Playing")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                
                
                self.appD.isReadyToCast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                print("StatusMedia:- unknwon")
                
                self.appD.isReadyToCast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
                self.appd.playedInChromecast = true
            }
            else{
                self.appD.playedInChromecast = false
                
                
            }
            //print("StatusMedia:-\(self.remoteClient.mediaStatus)")
            
            
        }
        
    }
    
    // for internet speed
    /// callforImageDownload : for internet speed
    /// - Retuns: Void
    func callforImageDownload()
    {
        
        UserDefaults.standard.set("continue", forKey: "internetSpeedCheckStatus")
        UserDefaults.standard.synchronize()
        
        //////////////////////////////////////
        self.postForImage(["authToken": appd.authToken], url: self.appd.appBaseUrl + "GetImageForDownload") { (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                
                if(!succeeded){
                    
                    UserDefaults.standard.set("0.0", forKey: "InternetSpeed")
                    UserDefaults.standard.set("true", forKey: "internetSpeedCheckStatus")
                    UserDefaults.standard.synchronize()
                    // self.tableView.hidden = false
                    //self.switchToDataTab()
                    
                    
                }
                else
                {
                    
                    self.testDownloadSpeed(msg)
                    
                }
            })
        }
    }
    
    func testDownloadSpeed(_ urlx:String) {
        
        
        // let request = NSURLRequest(URL: url,
        //cachePolicy: .ReloadIgnoringLocalCacheData, timeoutInterval: 10.5)
        self.startTime = Date()
        self.length = 0
        taskID = beginBackgroundUpdateTask().rawValue
        let url = URL(string: urlx)
        let request = URLRequest(url: url!)
        
        let session = URLSession.shared
        
        let startTime = Date()
        
        let task =  session.dataTask(with: request) { (data, resp, error) in
            
            guard error == nil && data != nil else{
                
                print("connection error or data is nill")
                
                return
            }
            
            guard resp != nil else{
                
                print("respons is nill")
                return
            }
            
            
            let length  = CGFloat( (resp?.expectedContentLength)!) / 1000000.0
            
            print(length)
            
            
            
            let elapsed = CGFloat( Date().timeIntervalSince(startTime))
            
            print("elapsed: \(elapsed)")
            let speed = length/elapsed
            print("Speed: \(length/elapsed) Mb/sec")
            UserDefaults.standard.set(speed, forKey: "InternetSpeed")
            UserDefaults.standard.set("true", forKey: "internetSpeedCheckStatus")
            UserDefaults.standard.synchronize()
            
            
        }
        
        
        task.resume()
        
    }
    
    func beginBackgroundUpdateTask() -> UIBackgroundTaskIdentifier {
        return UIApplication.shared.beginBackgroundTask(expirationHandler: {})
    }
    func endBackgroundUpdateTask(_ taskID: UIBackgroundTaskIdentifier) {
        UIApplication.shared.endBackgroundTask(taskID)
    }
    
    
    func postForImage(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        //  var err: NSError?
        
        request.setValue(appd.authToken, forHTTPHeaderField: "authToken")
        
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
            let json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "Sorry, you have crossed the maximum limit of watching this content.")
                            
                        }
                        else
                        {
                            
                            postCompleted(true, (parseJSON["image_url"] as? String)!)
                            
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error in Data Fetching")
            }
        })
        
        task.resume()
    }
    
    
    
   }
   
   
   
   
   extension AppStoreCollectionViewLayoutDemoViewController: AppStoreCollectionSectionHeaderViewDelegate
   {
    
    func sectionHeaderViewDidTappedButton(_ view: AppStoreCollectionSectionHeaderView)
    {
        
        DispatchQueue.main.async(execute: { () -> Void in
            
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            print(targetName)
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
            
            destination.content_types_id = self.content_types_id
            destination.permalink = view.button.accessibilityLabel
            
            destination.call = "1"
            
            destination.titleName = view.label.accessibilityLabel
            
            let nabvar = ActionBarNavController(rootViewController: destination)
            self.present(nabvar, animated: false)
            
        })
        
        
        
        
    }
    
    
    
   }
   
   // MARK: - This delegate method is used to handle the no internet connection
   extension AppStoreCollectionViewLayoutDemoViewController: NoInternetConnectionViewDelegate{
    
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
            
            let op2 = BlockOperation {
                self.getLangTranslate()
            }
            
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
