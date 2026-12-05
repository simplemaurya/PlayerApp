//
//  AppDelegate.swift
//  AppStoreCollectionViewLayout-Demo
//
//  Created by Pitiphong Phongpattranont on 7/26/2016.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
import Foundation
import UserNotifications
import Firebase
import FirebaseMessaging
import FBSDKCoreKit
import FBSDKLoginKit
import StoreKit
import CoreData
import Muvi6APISDK
import MediaPlayer
import AVKit
import MuviPlayer
import GoogleInteractiveMediaAds
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseCrashlytics
import FirebaseCore
import GoogleSignIn
import IQKeyboardManager

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UITabBarControllerDelegate {
    
    /// String Variables
    var chillingAmbienceListCatUuid: String = ""
    var currentDownloadContent = ""
    var token: String!
    var streamMsg: String?
    var played_length = "0"
    var log_temp_id: String = "0"
    var log_id: String = "0"
    var labelText = ""
    var retryButtonTitle = ""
    var lang: String = "en"
    var ip: String!
    var country = "UK"
    var audioCastName: String = ""
    var currentAudioPlayingId: String?
    var currentVideoPlayingId: String?
    var playingPlaylistId: String?
    var myPlayListvalueChecked: String = "false"
    var list_id: String = ""
    var content_uniq_id: String = ""
    var stream_uniq_id: String = ""
    var selectPaymentType = ""
    var nameAudioPlaerPage: String = ""
    var posterUrl: String = ""
    var genre: String = ""
    var paymentErrorMessage = ""
    var appBaseUrl = ""
    var appDomainName = ""
    var documentUrl = ""
    var authToken = ""
    var currentPlayingPlaylist = ""
    var permalink = ""
    var name = ""
    var isExpFastForwardSecond: String = ""
    var poster = ""
    var structureUuid = ""
    var contentParentUuid = ""
    var rootParentUuid = ""
    var parentid = ""
    var path = ""
    var rootPath = ""
    var rootParentUuid_fromSearch = ""
    var contentParentUuid_fromSearch = ""
    var isParent_fromSearch = ""
    var contentUuid_fromSearch = ""
    var structureUuid_fromSearch = ""
    var currentVC = ""
    var contentName = ""
    var rootParentName = ""
    var playerLogoUrl = ""
    var defaultBannerImage = ""
    var autoPlayNonDRMURL = ""
    var fcmToken = ""
    var timeStamp: String = ""
    var deeplink = ""
    var currentPlayerContentId = ""
    var prevPlayerContentId = ""
    var defaultAmbienceSelectedFileurl = ""
    var tempAmbienceSelectedIndexUUid = ""
    var restoreProduct = ""
    var selectedPlan = ""
    var selectedPlanID = ""
    var outsourcePlanID = ""
    var planID = ""
    var pricingId = ""
    var currencyID = ""
    var contentPrice = ""
    var selectedPricingUuid = ""
    var videoResolution: String = ""
    var muvi_id = ""
    var season_id = ""
    var stream_unique_id = ""
    var sourceID = ""
    var playedLengthPIP = "0.0"
    var restoreClick = ""
    var audioBannerUrl = ""
    var videoUrl:[String] = [String]()
    var geoBlockErrorMsg : String = ""
    var currentVideoContentUuid : String = ""
    var chromeCast_title: String  = ""
    var currentlySelectedContentUuid = ""
    var selectedContentUUID = String()
    var selectedStructureUUID = String()
    var User_id:String!
    
    /// Integer Variables
    var posterWidth = 0
    var posterHeight = 0
    var bannerWidth = 0
    var bannerHeight = 0
    var statusView = 0
    var streaming_restriction: Int = 0
    var isContentFree = 0
    var themeType: Int = 0
    var check_index: Int = 0
    var index_sec = 0
    var selectedIndex: Int = 0
    var currentIndex: Int = 0
    var is_selected_index = 0
    var isSeekDetailsPageTag: Int = 0
    var contentType = 0
    var adminVideoSelectedIndex = 0
    var logOutStatus: Int = 0
    var appKillStatus = 0
    var taskID: Int!
    var length: Int!
    var selectedAudioIndex = -1
    var tempAmbienceSelectedIndex: Int = 9999
    var userMaturityAge = 0
    var relatedContentCount = 0
    var sleepTimerTime = 0
    var selectedTotalTime = 0
    
    /// Double / Float Variables
    var sliderTouchCancelTime: Double = 0
    var urlSize: Int64 = 0
    var strtTime = 0.0
    var aod_resumeTime = Double()
    var videoLogTime = 30.0
    var audioLogTime = 30.0
    var mediaPlayedLength = 0.0
    var mediaTotalPlayedLength = 0.0
    var ntwspeed = 1.0
    var textfieldCornorRadious: Float = 23
    var imageCornorRadioud: Float = 6
    var radius: CGFloat = 3.0
    var cornerRadius: CGFloat = 6.0
    var headerHeight: CGFloat = 0.0
    var deviceBrightness = UIScreen.main.brightness
    var playerBrightness = UIScreen.main.brightness
    
    
    /// Bool Variables
    var uploadVideoStatus = false
    var uploadContentStatus = false
    var pageComingFromSetting = false
    var fromSettingToRegister = false
    var isGoogleLoginEnabled = false
    var isConnected = false
    var isTokenSend = false
    var pageDismissAfterPurchase = false
    var loginPlay = false
    var loginPlaySingle = false
    var loginPlayDetails = false
    var logout_value = false
    var comingFromChildContent = false
    var loginfromrelatedcontent = false
    var fromPaymentPage = false
    var showPlanList = false
    var fromMyPlan = false
    var is_purchase = false
    var isLiveStreamContent = false
    var isComingFromOffline = false
    var isLandscape = false
    var airplayConnected = false
    var isAirPlayConnected = false
    var playedInChromecast = false
    var isComingFromOfflineSubtitle = false
    var isSearch = false
    var activeCasting = false
    var lastseen = false
    var allowRotate = false
    var resumePlay = false
    var itemselected = false
    var seeking = false
    var isRepeatAll = false
    var isRepeatone = false
    var isSuffle = false
    var isAudioPlaying = false
    var isMiniPlayerRunning = false
    var resetHomeTableView = false
    var itemSelected = false
    var isAudioAddonPlaying = false
    var isAudioChannelPlaying = false
    var startOverVOD = false
    var seasonChangedFromStartOver = false
    var startOverAOD = false
    var isAudioPlayerStartOver = false
    var playAll = false
    var playAllPlayList = false
    var isRestarted = false
    var playRestartedAfterClearQueue = false
    var isPlaying = false
    var epsisloginPlay = false
    var playbackStarted = false
    var forPlaylist = false
    var forqueue = false
    var isReadyToCast: Bool! = false
    var aodEpisodeDetails = false
    var isPlayerPlaying = false
    var isResolutionClicked = false
    var isPIPEnabled = false
    var watchHistoryEnabled = 0
    var favouriteContentEnabled = false
    var isSleepTimerEnable = false
    var isAutoPlayEnable = true
    var isOfflineDownloadEnabled = false
    var isPreviousAvailable = false
    var isNextAvailable = false
    var isNextButtonClicked = false
    var isPreviousButtonClicked = false
    var isFullScreen = false
    var adminPlaylistPlayall = false
    var isSelectFromQueue: Bool = false
    var isrefreshTokenPass = true
    var isVdPass = false
    var hasRestorablePurchases = false
    var isStartAnimating = false
    var isGeoBlockRestricted = true
    var fromBackground = false
    var menuShow: Bool = false
    var isPipActive = false
    var isPlaylistEnable : Bool = false
    var isReviewEnabled = false
    var isRatingEnabled = false
    var isLikeEnabled = false
    var isLikeCountEnabled = false
    var isDislikeEnabled = false
    var isDislikeCountEnabled = false
    var endUserPlayListEnable: Bool = false
    var shareContentEnable: Bool = true
    var isChannelEnabled: Bool = false
    var stopPIP = Bool()
    var comingFromSingleDetails = Bool()
    var comingFromMultiDetails = Bool()
    var comingFromVideoPlaylistDetails = Bool()
    var comingFromDownloads = Bool()
    var comingFromEpgDetails = Bool()
    var comingEndUserFromVideoPlaylist = Bool()
    var comingFromSingleVODAddon = Bool()
    var comingFromMultiVODAddon = Bool()
    var comingFromSingleAODAddon = Bool()
    var comingFromMultiAODAddon = Bool()
    var comingFromSingleDOCAddon = Bool()
    var comingFromMultiDOCAddon = Bool()
    var reloadTableView : ((Bool)-> ())?
    var isPlayerPausedDueToInterruption = false
    var comingFromChildVc = true
    var fromSearchPage = Bool()
    var moveToSearchPage = Bool()
    var aodPlaying = Bool()
    var aodNextContentSelected = Bool()
    var pipPlayerIsPaused = Bool()
    var pipPlayerIsPlay = Bool()
    var contentDownloadStatus = false
    var isAudioPostRollPlaying = false
    var isExpPlaybackSpeedEnable: Bool = true
    var isExpPictureInPicture: Bool = true
    var isExpFastForward: Bool = true
    var isExpSkipIntro: Bool = true
    var pipFromBackground = false
    var fromBack = false
    var expandViewShowing = false
    var partnerPortalEnabled = false
    var loginRequiredFreeContent = false
    var pickerViewSelected = false
    var fromMiniTabbar = false
    var fromMiniPlayer = false
    var isTrailerPlaying = false
    var isMaturityRatingEnabled = false
    var showPlayerLogo = false
    var wasPIPPlaying: Bool?
    var isRestorePurchase = false
    var aodDeeplink = false
    var showForceUpdateAlert = true
    var comingFromLoginPage = false
    var initialLaunchNotify = false
    var notificationDidTap = false
    var isAudioNotificationTapped = false
    var notificationReceived = false
    var fromAddon = false
    var fromViewAll = false
    var bulkDownload = false
    var ambienceSoundIsPlaying = false
    var isChillingAudioPlayingBefore = false
    var isChiilingAmbienceChangedWhenPaused = false
    var homeViewLoaded = false
    var miniIsMuted = false
    var isVerticalPlayer = false
    var isVerticalFullPlayer = false
    var isAnyControlSelect = false
    var isContentAuthComplete = true
    var selectedRelatedChildAod = false
    var isPollFeatureEnabled : Bool = false

    /// String Arrays
    var totalContent: [String] = []
    var mySectionId: [String] = []
    var mySectionList: [String] = []
    var myList: [String] = []
    var footer_menuDis: [String] = []
    var footer_menuPer: [String] = []
    var staticPage: [String] = []
    var staticPage_permalink: [String] = []
    var staticPage_link_type: [String] = []
    var settingPage_permalink: [String] = []
    var settingPage: [String] = []
    var myPermalinkList: [String] = []
    var myContentTypesList: [String] = []
    var myfootorlist: [String] = []
    var myPermalinkList1: [String] = []
    var langCodeList: [String] = []
    var langNameList: [String] = []
    var mylists: [String] = []
    var subMenuTitle: [String] = []
    var subMenuPermalink: [String] = []
    var ppvPlanList: [String] = []
    var ppvPlanPriceList: [String] = []
    var price_array: [String] = []
    var description_array: [String] = []
    var name_array: [String] = []
    var duration_array: [String] = []
    var planId_array: [String] = []
    var currency_array: [String] = []
    var trial_array: [String] = []
    var externalID: [String] = []
    var myBannerUrl: [String] = []
    var myPlayListName: [String] = []
    var myPlayListGenre: [String] = []
    var myPlayListImage: [String] = []
    var myPlayListMuvi_Uniq_id: [String] = []
    var myPlayListStream_Uniq_id: [String] = []
    var selectedSubtitleLanguage: [String] = []
    var castName: [String] = [String]()
    var currentListTitles: [String] = []
    
    /// Model / Object Arrays
    var mainArray = [NSArray]()
    var homePageData = [NSArray]()
    var SubtitleArray: [Subtitle] = []
    var videoDetailsModel: [videoDetails] = []
    var trailerDetailsModel: [videoDetails] = []
    var options: [Subscription] = []
    var subscriptionPlans = [PlanListModel]()
    var subscribedPPVPlans = [String: [PPVPlanListModel]]()
    var unsubscribedPPVPlans = [String: [PPVPlanListModel]]()
    var currentList: [SongList] = []
    var currentQueue: [QueueModel] = []
    var listsModelArray: [listsModel] = []
    var prevMedia = [MediaQueueModel]()
    var nextMedia = [MediaQueueModel]()
    var currentResolutionModel: [videoDetails] = []
    var adminVideolistsModelArray: [AdminVideoPlaylistControlViewModel] = []
    var currentSubtitleModel: [SubtitleInfoModel] = []
    var partnerDetailArr = [ContentPartnerModel]()
    var audioContentData = [ContentList]()
    var relatedContent = [RelatedContentList]()
    var addOnArray: [AddOnList] = []
    var bannerDeatils = [BannerSection]()
    var offlineDataAudio = [OfflineDataModel]()
    
    /// Nested Arrays
    var subMenuTitleMain = [[String]]()
    var subMenuPermalinkMain = [[String]]()
    
    /// Dictionary
    var multipartUUIDDict = [Int: String]()
    var pushNotificationData = [String: String]()
    
    /// Timer
    var timer: Timer?
    var sleepTimer: Timer?
    var timerObj: Timer?
    var chromecastTimer: Timer?
    
    /// UIKit / AVFoundation Objects
    var utility: Utility?
    var objectC: Controller?
    var activityIndicator: NVActivityIndicatorView!
    var window: UIWindow?
    var pictureInPictureController: AVPictureInPictureController!
    var pictureInPictureProxy: IMAPictureInPictureProxy!
    var currentWindowPIP = UIApplication.shared.keyWindow
    let app = UIApplication.shared
    let notificationCenter = UNUserNotificationCenter.current()
    var audioPlayer: AVAudioPlayer!
    var audioEngine = AVAudioEngine()
    let ambiencePlayer1 = AudioPlayerManager()
    let ambiencePlayer2 = AudioPlayerManager()
    var tappedNotificationData = NotificationModel()
    var homeAodData:ContentList?
    var mediaCustomData = MediaLogCustomData()
    var channelDetails: ChannelModel?
    var selectedContentDetails: MuviPlayerModel? = MuviPlayerModel()
    var muviPlayerWaterMark: MuviPlayerModel = MuviPlayerModel()
    
    /// Networking
    let apiQueue = OperationQueue()
    var connection: NSURLConnection!
    var backgroundSessionCompletionHandler: (() -> Void)?
    var backgroundTask: UIBackgroundTaskIdentifier!
    
    /// Cache / User Defaults
    let cache = NSCache<AnyObject, AnyObject>()
    let defauls = UserDefaults.standard
    
    /// Date
    var startTime: NSDate!
    var startTimeG: Date!
    
    /// CGSize
    var size = CGSize()
    
    /// UI / Orientation
    var statusBarStyle: UIStatusBarStyle = .lightContent
    private var deviceOrientation: UIInterfaceOrientationMask = .portrait
    var restrictRotation: UIInterfaceOrientationMask {
        get { return self.deviceOrientation }
        set (newOrientation) { self.deviceOrientation = newOrientation }
    }
    
    /// Constants
    var ThanthiOneLiveTvUUID = "c5647031db63404383955db88f9e032f"
    let ThanthiLiveTvCategoryUUID = "f1794896537e456dbc64804068eefdcd"
    var imgefortopbanner = "1"
    let ipArray = [
        "111.93.166.194",
        "111.93.165.17",
        "111.93.165.18",
        "111.93.165.19",
        "111.93.165.20",
        "111.93.165.22",
        "182.74.0.134"
    ]
    
    var kGCKMediaDefaultReceiverApplicationID = "ED977411"
    let gcmMessageIDKey = "gcm.Message_ID"
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    var templateId: String = "phoenix"
    
    lazy var navigationController: UINavigationController = {
        return UINavigationController(rootViewController: IntentnetViewControllert())
    }()
    
    /// Another persistent container for BulkDownload
    lazy var bulkPersistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "BulkDownload") // Use the name of your second .xcdatamodeld file
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        return container
    }()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MuviDownloadManager")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        /// Set App Version
        Utility.shared.setAppversion()
        
        /// Set App Name
        Utility.shared.setAppName()
        
        /// Set Device Uuid
        Utility.shared.setDeviceUuid()
        
        /// Initialize the Google Mobile Ads SDK
        AdmobManager.shared.initializeAdMob()
        
        /// Remote notification
        let opX = BlockOperation {
            SKPaymentQueue.default().add(self)
            SubscriptionService.shared.loadSubscriptionOptions()
            
            if #available(iOS 10.0, *) {
                UNUserNotificationCenter.current().delegate = self
                
                let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                UNUserNotificationCenter.current().requestAuthorization(
                    options: authOptions,
                    completionHandler: {granted, error in})
            } else {
                let settings: UIUserNotificationSettings =
                UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
                application.registerUserNotificationSettings(settings)
            }
            
        }
        apiQueue.addOperation(opX)
        application.registerForRemoteNotifications()
        
        /// Get all delivered notifications that are not opened
        PushNotification.shared.getAllDeliveredNotification()
        
        /// Push notification
        FirebaseApp.configure()
        
        /// Messaging
        Messaging.messaging().delegate = self
        showForceUpdateAlert = true
        
        /// Check If Google Login IS Enabled
        self.checkGoogleLoginInfo()
        
        self.setupNavigationBarColor()
        
        let udid = UIDevice.current.identifierForVendor?.uuidString
        UserDefaults.standard.set(udid, forKey: "UDIDKEY")
        if UserDefaults.standard.string(forKey:"jwtToken") == nil || UserDefaults.standard.string(forKey:"jwtToken") == ""{}
        UserDefaults.standard.removeObject(forKey: "showMini")
        if UserDefaults.standard.string(forKey: "NotificationSettingChanged") == nil{
            UserDefaults.standard.set(true, forKey: "notificationStaus")
        }
        if UserDefaults.standard.string(forKey: "ResolutionSettingChanged") == nil{
            UserDefaults.standard.setValue(true, forKey: "always_play_best")
        }
        if UserDefaults.standard.string(forKey: "MobileDataSettingChanged") == nil{
            UserDefaults.standard.setValue(true, forKey: "notify_internet_change")
        }
        
        let isInternetAvailable = Reachability.isConnectedToNetwork()
        
        ///Go to Phoenix App
       /// goToPhoenixApp()
       
        if UserDefaults.standard.string(forKey: "logout_update") != nil{}
        else{
            if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                let defaults = UserDefaults.standard
                defaults.set("YES", forKey: "logout_update")
                
                UserDefaults.standard.removeObject(forKey: "Keylogin")
                UserDefaults.standard.removeObject(forKey: "id")
                UserDefaults.standard.removeObject(forKey: "registeredemail")
                UserDefaults.standard.removeObject(forKey: "subscribed")
                UserDefaults.standard.removeObject(forKey: "loginDate")
            } else{
                let defaults = UserDefaults.standard
                defaults.set("YES", forKey: "logout_update")
            }
        }
        
        setupAudioSession()
        
        utility = Utility.shared
        
        airplayConnected = defauls.bool(forKey: "isAirplayConnected")
        self.airplayConnectionChanged()
        
        do {
            try AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {}
        
        ///chromecast by sujit for background mode
        GCKLogger.sharedInstance().delegate = self
        let options = GCKCastOptions(receiverApplicationID: kGCKMediaDefaultReceiverApplicationID)
        options.suspendSessionsWhenBackgrounded = false
        GCKCastContext.setSharedInstanceWith(options)
        GCKCastContext.sharedInstance().useDefaultExpandedMediaControls = true
        
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
        
        self.currentWindowPIP = UIApplication.shared.keyWindow
        
        /// Setup chromecast
        self.setUpChromecast(receiverID: Chromecast.shared.kReceiverAppID)
        
        UserDefaults.standard.removeObject(forKey: "notification_tapped")
        
        IQKeyboardManager.shared().isEnabled = false
        IQKeyboardManager.shared().isEnableAutoToolbar = false
        
        return true
    }

    
    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        backgroundSessionCompletionHandler = completionHandler
    }
    
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask  {
        if let topVC = topViewController(),
           topVC is MuviPlayerViewController
            || topVC is OfflineExpressPlayViewController
            || topVC is UIAlertController || topVC is PhoenixDetailsPageViewController || topVC is PhoenixMultipartDetailsViewController || topVC is PhoenixAudioDetailsPageViewController || topVC is PhoenixMultipartAudioDetailsViewController || topVC is PhoenixDocumentDetailsViewController || topVC is PhoenixMultipartDocumentDetailsViewController || topVC is PhoenixOfflineExpressPlayViewController || topVC is PhoenixPlayerViewController || topVC is PhoenixMyDownloadViewController || topVC is NonDRMOfflineViewController || topVC is PhoenixVideoPlaylistViewController || topVC is EPGDetailsPageViewController || topVC is VideoUserPlaylistDetailsViewController || topVC is RaidenVideoUserPlaylistViewController || topVC is RaidenSinglePartVideoViewController || topVC is RaidenMultipartVideoViewController || topVC is RaidenVideoPlaylistViewController || topVC is RaidenOfflineExpressPlayViewController ||  topVC is RaidenSinglepartAudioViewController || topVC is RaidenMultipartAudioViewController || topVC is RaidenSinglePartDocumentViewController || topVC is RaidenMultiPartDocumentViewController || topVC is EPGDetailsRaidenViewController{
            return restrictRotation
        }
        
        return UIInterfaceOrientationMask.portrait
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        pipPlayerIsPaused = false
        pipPlayerIsPlay = false
        fromBackground = true
        
        if pictureInPictureController != nil {
            pipFromBackground = true
            if !pictureInPictureController.playerLayer.player!.isPlaying {
                pipPlayerIsPaused = true
            }
            else {
                pipPlayerIsPlay = true
            }
        }
       
        NotificationCenter.default.post(name:Notification.Name(rawValue: "updateBiometric"), object: nil)
        NotificationCenter.default.post(name: Notification.Name(rawValue: "playPausePlayer"), object: nil)
        NotificationCenter.default.post(name: Notification.Name(rawValue: "playPauseMinisPlayer"), object: nil)
        
        if !self.airplayConnected {
            NotificationCenter.default.post(name: Notification.Name(rawValue: "playPausePlayer"), object: nil)
        }
        
        PushNotification.shared.pendingNotification = UserDefaults.standard.value(forKey: "notification_count") as? Int
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        MuviDownloadManager.shared.restoreInterruptedDownloads()
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
            if UIApplication.topViewController()?.restorationIdentifier == "PhoenixHomeViewController" ||
                UIApplication.topViewController()?.restorationIdentifier == "RaidenHomeViewController" {
                let notificationViewModel = NotificationViewModel()
                
                notificationViewModel.getUnreadNotificationCount { unread_count in
                    DispatchQueue.main.async {
                        PushNotification.shared.unreadCount = unread_count
                        PushNotification.shared.pendingNotification = (unread_count > 0) ? 1 : 0
                        NotificationCenter.default.post(name:Notification.Name(rawValue: "update_notification_icon"), object: nil)
                    }
                }
            }
        }
        
        fromBackground = false
        application.applicationIconBadgeNumber = 0///code for dont show notification
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        NotificationCenter.default.post(name: Notification.Name(rawValue: "playPausePlayer"), object: nil)
        
        if !self.airplayConnected {
            NotificationCenter.default.post(name: Notification.Name(rawValue: "playPausePlayer"), object: nil)
        }
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "updateNotificationStatus"), object: nil)
        
        if let notification_url = UserDefaults.standard.value(forKey: "notification_url") as? String,  let url = URL(string: notification_url) {
          UIApplication.shared.open(url, options: [:]) { success in }
          UserDefaults.standard.removeObject(forKey: "notification_url")
        }
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        if isTrailerPlaying{
            if let topvc = self.topViewController(),topvc is PhoenixDetailsPageViewController || topvc is PhoenixMultipartDetailsViewController{
                isTrailerPlaying = false
                self.pictureInPictureController = nil
                
                if topvc is PhoenixDetailsPageViewController{
                    (topvc as! PhoenixDetailsPageViewController).backButtonTabbed()
                }else if topvc is PhoenixMultipartDetailsViewController{
                    (topvc as! PhoenixMultipartDetailsViewController).backButtonTabbed()
                }
            }
        }
        
        if pictureInPictureController == nil {
            NotificationCenter.default.post(name: Notification.Name(rawValue: "pausePlayer"), object: nil)
        }
        
        NotificationCenter.default.post(name: Notification.Name(rawValue: "pauseMinisPlayer"), object: nil)
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        UIScreen.main.brightness = self.playerBrightness
       
        SubscriptionService.shared.activePlanInfo = nil
        
        self.backgroundTask = app.beginBackgroundTask() {
            self.app.endBackgroundTask(self.backgroundTask)
            self.backgroundTask = .invalid
        }
        
        /// Audio plays background while chromecast is connected.
        self.chromecastTimer?.invalidate()
        self.chromecastTimer = nil
        self.chromecastTimer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: #selector(self.chromecastTime), userInfo: nil, repeats: true)
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        Storage.clear(.caches)
        self.appKillStatus = 1
        
        UserDefaults.standard.removeObject(forKey: "airplayConnected")
        UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
        UserDefaults.standard.removeObject(forKey: "currentAudioPlayingIndex")
        UserDefaults.standard.removeObject(forKey: "currentAudioPlayingUuid")
        UserDefaults.standard.removeObject(forKey: "isPlayingTrack")
        UserDefaults.standard.removeObject(forKey: "showMini")
        UserDefaults.standard.removeObject(forKey: "appLaunch")
        
        SubscriptionService.shared.activePlanInfo = nil
        
        // Keep the persisted download queue so interrupted work can resume on launch.

        UserDefaults.standard.setValue(PushNotification.shared.pendingNotification, forKey: "notification_count")
    }
    
    func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any) -> Bool {
        if x == 1 {
            return ApplicationDelegate.shared.application(application, open: url, sourceApplication: sourceApplication, annotation: annotation)
        }
        else if x == 2 {}
        
        return false
    }
    
    /// Core Data Saving support
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {

        let configuration = UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )

        configuration.delegateClass = SceneDelegate.self

        return configuration
    }
}
