//
//  RaidenHomeViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import SafariServices
import StoreKit
import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import Muvi6APISDK

class RaidenHomeViewController: UIViewController {

  //MARK: - IBoutlets and Variables
  @IBOutlet weak var homePageTableView: UITableView!
  @IBOutlet weak var homeCategoryCollectionView: UICollectionView!
    @IBOutlet weak var homeCategoryHeightConst: NSLayoutConstraint!
    
  var isForMyDownloads: Bool = false // To open my downloads
  let appD = UIApplication.shared.delegate as! AppDelegate
  var window: UIWindow!
  var refreshControll : UIRefreshControl = UIRefreshControl()
  let useAutosizingCells = true
  var linearLoader: LinearProgressView!
  var shimmer: RaidenHomePageShimmer!
  var noInternetView : PhoenixNoInternetView!
  var isInternetAvailable: Bool = false
  let apiQueue = OperationQueue()
  var token: String!
  var count = 0
  var logoutValue:Bool = false
  var bannerUrl:[String] = [String]()
  var currentPage = 1
  var firstLoad: Bool = true
  var featureSections: Int = 2
  var currentSection: Int = 0
  var willStop: Bool = false
  var active_track_index:String = "0"
  var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
  var playerInput:[PlayerVCInputData] = [PlayerVCInputData]()
  var videoData:MuviPlayerModel?
  var licenseUrl:String = ""
  var played_length:String = ""
  var playTraier:String = ""
  var movieUrls:String!
  var isResume:Bool = false
  var content_type:String = ""
  var isLiveStreamContent:Bool = false
  var timer:Timer!
  var navController:ActionBarNavController!
  var alertUtility = AlertUtility()
  var notify:String!
  var notificationBarButton: ENMBadgedBarButtonItem?
  var content_types_id:String!
  var permalink:String!
  var sectionData: FeatureContentListModel!
  var movie_stream_uniq_id:String!
  var movie_id:String!
  var movie_stream_id:String!
  var ppv_plan_id:String!
  var full_movie:String!
  var genre:String = ""
  var release_date:String!
  var name = ""
  var poster = ""
  var banner = ""
  var story:String!
  var rightBarButton: ENMBadgedBarButtonItem?
  var bannerText = [String]()
  var textOfButtonOnBanner = [String]()

  var selectedCategoryIndex:Int = 0
  var selectedCateUuid : String?
  var bannerView:AACarousel!

  //View Model
  let homePageViewModel = HomePageViewModel()

  var showPaymentPageAlert = true

  var statusBarStyle: UIStatusBarStyle = .lightContent

  var xOffsets: [IndexPath: CGFloat] = [:]
  var downloadProgress: Float = 0.0
    
  let targetName = Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? ""

  //Audio
  var currentAudioPlayingUuid : String?
  var isDownloadClicked = false

  var googleCastButton = GCKUICastButton()
  var playerViewController = RaidenPlayerViewController.shared
  //Notification
  let notificationButton = ButtonWithBadge()

  static let shared = PhoenixHomeViewController()
    
  var adBannerViews: [Int: UIView] = [:]
    
  //MARK: - Life Cycle Methods
  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    self.initialSetUp()
    self.setUpNotificationObserver()
    self.setUpView()
    self.setCallBacks()
    self.setChromeCast()
    self.setNotificationButton()
    self.setupFloatyButton(action: #selector(floatyButtonTapped))
    UserDefaults.standard.set(LanguageTranslation.shared.getLangCode(), forKey: "previous_language_code")
      
    //MARK: Update tabbar items based on config data
    if !self.appD.homeViewLoaded {
        self.appD.homeViewLoaded = true
        self.getCMSLoginRegStatus()
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateTabbarItems(notification:)), name: Notification.Name("tabbaritem"), object: nil)
    }
    
      NotificationCenter.default.addObserver(self, selector: #selector(self.updateCastButton), name:Notification.Name(rawValue: "update_cast"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(self.castMediaLoaded), name:Notification.Name(rawValue: "CastMediaLoded"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(self.failedCastingMedia), name:Notification.Name(rawValue: "failed_cast"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(self.deliveredNotification), name:Notification.Name(rawValue: "delivered_notification"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(self.updateNotificationIcon), name:Notification.Name(rawValue: "update_notification_icon"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(self.deeplinkForAodChild), name:Notification.Name(rawValue: "deeplink_observer"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(self.openRegisterPage), name:Notification.Name(rawValue: "referred_code"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(handleAudioMiniCloseNotification(_:)), name:Notification.Name(rawValue: "audioMiniOpen"), object: nil)
      NotificationCenter.default.addObserver(self,
                                             selector: #selector(handleAudioMiniCloseNotification(_:)),
                                             name: Notification.Name("audioMiniClose"),
                                             object: nil)
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
      ContentSupport.shared.checkAppVersion { success in
          if success {
              if !self.appD.showForceUpdateAlert { return }
              if self.presentedViewController is UIAlertController { return }
              self.showForceUpdateAlert()
          }
      }
    //MARK: Push Notification
    PushNotification.shared.getAllDeliveredNotification()
    self.setRightBarBtnItems()
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
      
//    if !Reachability.isConnectedToNetwork(),
//       let _ = UserDefaults.standard.string(forKey: "Keylogin"),
//       CoreDataHelper.fetchData().count > 0 {
//        self.isForMyDownloads = true
//    } else {
//        self.isForMyDownloads = false
//    }
      
      if !Reachability.isConnectedToNetwork(), let _ = UserDefaults.standard.string(forKey: "Keylogin") {
          // Step 1: Fetch the data asynchronously using the completion handler
          CoreDataHelper.fetchData { fetchedData in
              // Step 2: Check if there is data in Core Data and call openMyDownloads if necessary
              if fetchedData.count > 0 {
                  self.isForMyDownloads = true
              }
              else {
                  self.isForMyDownloads = false
              }
          }
      }
      else {
          self.isForMyDownloads = false
      }
      
    if self.appD.targetName != Target.Chilling{
   //       self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    }
    showPaymentPageAlert = true
    self.appD.allowRotate = false
    self.homePageViewModel.isDownloadClicked = self.isDownloadClicked

    if (self.appD.fromPaymentPage){
        self.appD.fromPaymentPage = false
        return
    }
    else if (self.appD.loginPlay){
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.homePageViewModel.actionAfterPayment()
    }
    else if self.isDownloadClicked{
        //self.homePageViewModel.isPPVSuncsFunc(true)
    }
      
      if self.appD.resetHomeTableView {
        AudioPlayerManager.shared.pause()
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
          self.homePageViewModel.subCategoryDataCount = 0
          self.homePageViewModel.categoryDataCount = 0
          self.selectedCategoryIndex = 0
          xOffsets.removeAll()

          self.homePageViewModel.perPage = 10
          self.homePageViewModel.currentPage = 1
          self.homePageViewModel.contentList(refreshControllIsrefreshing: self.refreshControll.isRefreshing)

          self.homeCategoryCollectionView.reloadData()
          self.appD.resetHomeTableView = false
      } else {
          let previous_language_code: String = UserDefaults.standard.value(forKey: "previous_language_code") as? String ?? "en"
          let current_language_code: String = UserDefaults.standard.value(forKey: "language_code") as? String ?? "en"
          
        //  if previous_language_code != current_language_code && !self.refreshControll.isRefreshing {
              UserDefaults.standard.set(current_language_code, forKey: "previous_language_code")
//              self.homePageViewModel.currentPage = 1
//              self.homePageViewModel.perPage = 10
              self.homePageViewModel.contentList(refreshControllIsrefreshing: self.refreshControll.isRefreshing)
        //  }
      }
      
    if UIDevice.current.userInterfaceIdiom == .pad{
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
    }
    else{
        UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
    }

    UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
    self.navigationController?.navigationBar.isTranslucent = false
    self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()

    if #available(iOS 13.0, *) {
        self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
    } else {
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
    }
    if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
      tabBarController.updateAudioStricyPlayerPortion(viewController: self)
    }
      self.adjustFloatyPositionVC()
      let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
      if targetName == "ThanthiOne" || targetName == "Starrrt App" {
          self.hideFloatyButton()
      } else {
          if UserDefaults.standard.value(forKey: "mini_status") == nil {
              self.hideFloatyButton()
          } else if UserDefaults.standard.value(forKey: "mini_status") != nil {
              if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                  self.hideFloatyButton()
              }
          } else {
              self.showFloatyButton()
          }
      }
  }

  override func viewDidAppear(_ animated: Bool) {
      super.viewDidAppear(animated)
      //MARK: - Check For Update
      if let tabBarController = self.tabBarController as? RaidenTabbarViewController{
          tabBarController.updateAudioStricyPlayerPortion(viewController: self)
      }
      
      //MARK: Push Notification
      self.setAodMiniForNotification()
      if UserDefaults.standard.value(forKey: "appLaunch") == nil && (!self.appD.tappedNotificationData.contentUuid.isEmpty || !self.appD.tappedNotificationData.customUrl.isEmpty || !self.appD.tappedNotificationData.playlistUuid.isEmpty) {
        UserDefaults.standard.setValue(true, forKey: "appLaunch")
        let AgeAsInt:Int = Int(self.appD.tappedNotificationData.maturityRating)
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.value(forKey: UDKey.MULTIPLE_PROFILE) as? String == "1" && AgeAsInt > 0 {
          if self.appD.userMaturityAge != 0 && self.appD.userMaturityAge < AgeAsInt {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_LOAD_THIS_CONTENT), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
            }
        }
        
          ProgressIndicator.shared.show()
          navigateFromNotification(self.appD.tappedNotificationData)
      }
     UserDefaults.standard.setValue(true, forKey: "appLaunch")
      // Share
      self.setDeeplink()
    
      //Referral Link
      if Deeplink.shared.fromReferralLink && UserDefaults.standard.string(forKey: "require_registration") == "1"{
        self.setReferralLink()
      }
  }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if targetName == "BeaconTV"{
            if let shimmerview = self.shimmer{
                shimmerview.stopShimmeringEffect()
            }
        }
        
    }
    

  private func initialSetUp(){
    self.navigationController?.navigationBar.isTranslucent = false
    self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
    self.setBackgroundColor()
    self.navigationItem.leftBarButtonItem = self.setNavigation(title:targetName)
      self.navigationItem.removeBarButtonGlass()
    self.changeStatusBarStyle()
    self.tableViewSetup()
      if self.appD.targetName == "Starrrt App" || VDHomePageData.shared.mainMenuArray.count == 0{
          self.homeCategoryCollectionView.isHidden = true
          self.homeCategoryHeightConst.constant = 0.0
      }
    // Shimmer View
    shimmer = RaidenHomePageShimmer(frame: self.view.bounds)
    self.view.addSubview(shimmer)

    //Register Collection Views - (Category)
    self.homeCategoryCollectionView.delegate = self
    self.homeCategoryCollectionView.dataSource = self
    self.homeCategoryCollectionView.backgroundColor = UIColor.appbackgroundColor()
    self.homePageViewModel.getCategoriesList()
      
      if self.appD.targetName == Target.Chilling{
          if defaults.string(forKey: "selected_ambience_track") == "" || defaults.string(forKey: "selected_ambience_track") == nil{
              
              if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
                  
                  self.callForProfileContent()
              }
              
          }else{
              self.appD.defaultAmbienceSelectedFileurl = defaults.string(forKey: "selected_ambience_track") ?? ""
              
          }
      }
      
      
  }
    
    func callForProfileContent(){
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        
        let id = defaults.string(forKey: "id")
        
        ApiGateway.shared.getUserDetails { (output, error) in
            if let output = output {
                //                    print("success :: \(output.data?.getUserDetails)")
                let myBoard = output.data?.getUserDetails as! [UserDetails]
                
                if myBoard[0].customFields != ""{
                    let jsonString = myBoard[0].customFields ?? ""
                    
                    if let jsonData = jsonString.data(using: .utf8) {
                        do {
                            // Step 2: Deserialize JSON data into a dictionary
                            if let jsonDictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                                // Step 3: Access the default_ambience value
                                if let defaultAmbience = jsonDictionary["default_ambience"] as? [String] {
                                    print("default_ambience value: \(defaultAmbience)")
                                    if defaultAmbience.count != 0{
                                        
                                        ApiGateway.shared.getVideoMediaDetails(defaultAmbience.first ?? "") { (output, error) in
                                            if let output = output {
                                                defaults.set(output.data?.mediaDetails?.audioDetails?.fileUrl ?? "", forKey: "selected_ambience_track")
                                                self.appD.defaultAmbienceSelectedFileurl = defaults.string(forKey: "selected_ambience_track") ?? ""
                                            }
                                        }
                                    }
                                    
                                } else {
                                    
                                    print("default_ambience key not found or not a string")
                                }
                            } else {
                                print("Failed to cast JSON object as dictionary")
                            }
                        } catch {
                            print("Error deserializing JSON: \(error.localizedDescription)")
                        }
                    } else {
                        print("Failed to convert JSON string to Data")
                    }
                    
                }
                
            } else {
                
            }
        }
    }

  private func tableViewSetup() {
    self.homePageTableView.delegate = self
    self.homePageTableView.dataSource = self
    self.homePageTableView.tableFooterView?.isHidden = true
    self.homePageTableView.tableFooterView = UIView()
    self.homePageTableView.backgroundColor = .clear
    self.homePageTableView.separatorColor = UIColor.clear
    if #available(iOS 15.0, *) {
        self.homePageTableView.sectionHeaderTopPadding = 0
        self.homePageTableView.sectionFooterHeight = 0
        self.homePageTableView.estimatedSectionHeaderHeight = 0
        self.homePageTableView.estimatedSectionFooterHeight = 0
     }

    // Add Refresh Control to Table View
    if #available(iOS 10.0, *) {
        homePageTableView.refreshControl = refreshControll
    } else {
        homePageTableView.addSubview(refreshControll)
    }
    // Configure Refresh Control
    self.refreshControll.addTarget(self, action: #selector(refreshHomePageData), for: .valueChanged)
    
    refreshControll.tintColor = UIColor.buttonColor()
    self.appD.myBannerUrl.removeAll()
    if useAutosizingCells && homePageTableView.responds(to: #selector(getter: UIView.layoutMargins)) {
        homePageTableView.estimatedRowHeight = 144.5
        homePageTableView.rowHeight = UITableView.automaticDimension
    }
    homePageTableView.infiniteScrollIndicatorMargin = 0
    // Set custom trigger offset
    homePageTableView.infiniteScrollTriggerOffset = 500
    homePageTableView.addInfiniteScroll { [weak self] (tableView) -> Void in
        if self?.selectedCategoryIndex == 0 {
            self?.homePageViewModel.contentList(refreshControllIsrefreshing: self?.refreshControll.isRefreshing ?? false)
        } else {
            self?.homePageViewModel.getCategoryWiseContentList(categoryUuid: self?.selectedCateUuid ?? "", refreshControllIsrefreshing: self?.refreshControll.isRefreshing ?? false)
        }
    }
    //Load Initial Data
    homePageTableView.beginInfiniteScroll(false)
    self.homePageTableView.isUserInteractionEnabled = true

    //Banner Cell
    self.homePageTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_BANNER_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_BANNER_TV_CELL)

    //Category Cell
    self.homePageTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_CONTENTCATEGORY_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_CONTENTCATEGORY_TV_CELL)

    //Feature Section Cell
    self.homePageTableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_FEATURE_SECTION_TV_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_FEATURE_SECTION_TV_CELL)
  }

  //MARK: - Setup Views
  func setUpView() {
      if !Reachability.isConnectedToNetwork(), let _ = UserDefaults.standard.string(forKey: "Keylogin") {
          CoreDataHelper.fetchData { fetchedData in
              if fetchedData.count > 0 {
                  self.openMyDownloads()
                  return
              }
              else {
                  self.setSubviews()
              }
          }
      }
      else {
          self.setSubviews()
      }
      
      
//    if !Reachability.isConnectedToNetwork(),
//       let _ = UserDefaults.standard.string(forKey: "Keylogin"),
//       CoreDataHelper.fetchData().count > 0 {
//        self.openMyDownloads()
//        return
//    }
  }
    
    func setSubviews() {
        //Add The No Internet Views Over the Window
        if UIApplication.shared.keyWindow != nil {
          let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self

        self.isInternetAvailable = Reachability.isConnectedToNetwork()

        let opGetStudioPlanList = BlockOperation {
            self.homePageViewModel.getPurchaseDetailsSubscriptionsForStudio()
        }
        apiQueue.addOperation(opGetStudioPlanList)
        let op2 = BlockOperation {
            self.homePageViewModel.getLangTranslate()
        }
        apiQueue.addOperation(op2)

        //for UDID
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        //for token
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
    }

  //MARK: - Call Backs For Home Page
  func setCallBacks(){
    //MARK: - Reload Home Table View
    homePageViewModel.reloadTableview = { success in
        DispatchQueue.main.async {
            self.prepareBannerAds()
            self.homePageTableView.reloadData()
        }
    }

    //MARK: - Show and Hide Shimmer Call Back
    homePageViewModel.shimmeringEffect = { success in
        if success {
            self.shimmer.startShimmeringEffect()
        } else{
            self.shimmer.stopShimmeringEffect()
        }
    }

    //MARK: - Start and Stop Activity Indicator
    homePageViewModel.showActivityIndicator = { suceess in
        DispatchQueue.main.async {
            if suceess {
                ProgressIndicator.shared.show()
                self.tabBarController?.tabBar.isUserInteractionEnabled = false
            } else {
                hideOverlay()
                ProgressIndicator.shared.hide()
                self.tabBarController?.tabBar.isUserInteractionEnabled = true
            }
        }
    }
    //MARK: - End Refresh
    homePageViewModel.endRefreshing = { success in
        self.refreshControll.endRefreshing()
    }

    //MARK: - Category Collection View Reload Call Back
    homePageViewModel.reloadCategoryCollectionView = { success in
        self.homeCategoryCollectionView.reloadData()
    }

    //MARK: - Finish Infinite Scroll Call Back
    homePageViewModel.finishInfiniteScroll = { success in
        self.homePageTableView.finishInfiniteScroll()
    }

    //MARK: - Show Alert Call Back
    homePageViewModel.showAlert = { message in
        self.alertUtility.showAlertDefault(vc: self, message: message)
    }

    //MARK: - Show Toast call Back
    homePageViewModel.makeToast = { message in
        self.view.makeToast(message: message,
                            backgroundColor: nil,
                            messageColor: UIColor.toast_message_Color())
    }

    //MARK: - Go To Login Page Call Back
    homePageViewModel.goToLoginPage = { success in
      if success {
        self.gotoLoginPage()
      }
    }

    //MARK: - Show Audio Mini View Call Back
    homePageViewModel.showAudioMiniView = { success, audiodata, audioinfo, audioadinfo in
        if success {
            if self.appD.expandViewShowing{
                return
            }
                
            //Push Notification
            self.appD.homeAodData = audiodata
          
            let viewcontroller =  PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
            self.appD.isComingFromOffline = false
            self.appD.isAudioAddonPlaying = false
            viewcontroller.posterUrl = self.homePageViewModel.endChildPoster
            viewcontroller.name = self.homePageViewModel.endChildName
            viewcontroller.rootParentUuid = audiodata?.rootParentUuid
            viewcontroller.maturityRatingMinAge = audioinfo?.maturityRating ?? 0
            
            //Custom data for media log
            viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
            viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
            viewcontroller.customData.contentName = self.homePageViewModel.endChildName
            viewcontroller.customData.contentCreatedBy = audiodata?.contentCreatedBy ?? ""
            viewcontroller.customData.userType = audiodata?.userType ?? ""
          
            //MARK: Audio ad
            viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
            viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
            AudioAd.shared.isAudioAdPlaying = false
            AudioAd.shared.currentTrackInfo = nil
            AudioAd.shared.isSliderSeeking = false
            AudioAd.shared.currentAudioURL = audioinfo?.audioUrl
            AudioAd.shared.currentAudioResumeTime = audioinfo?.resumeTime ?? 0.0
            NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
            self.appD.isAudioPostRollPlaying = false

            //MARK: Repeat & shuffle
            Audio.shared.nextShuffleSet.removeAll()
            Audio.shared.shuffleLoop.removeAll()
            
            self.appD.mediaCustomData = viewcontroller.customData
          
            let def = UserDefaults.standard
            def.setValue("Yes", forKey: "showMini")
            def.synchronize()
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                return
            }
          
            //MARK: Audio ad
            tabBarController.audioStickyPlayer.isHidden = true
          
            //MARK: Audio Bitrate
            viewcontroller.audioBitrates.removeAll()
            viewcontroller.selectedBitrate = -1
            
            if audiodata?.audioDetails?.isFeed == true {
                let hlsPath = audiodata?.audioDetails?.hlsPath
                viewcontroller.currentURL = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                Audio.shared.url = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
            } else {
                viewcontroller.currentURL = audiodata?.audioDetails?.fileUrl ?? ""
                Audio.shared.url = audiodata?.audioDetails?.fileUrl ?? ""
            }
            
            viewcontroller.tabBarControllerRef = tabBarController
            viewcontroller.phoenixAudioPlayerDelegate = self
            
           
            if tabBarController.audioStickyPlayer.isHidden == false {
                if !tabBarController.audioStickyPlayer.subviews.contains(viewcontroller.view) {
                    tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                    viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                        viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                        viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                        viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                    ])
                    viewcontroller.didMove(toParent: self)
                }
            }
            else {
                tabBarController.audioStickyPlayer.isHidden = false
                tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                    viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                    viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                    viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                ])
                viewcontroller.didMove(toParent: self)
            }
            self.adjustFloatyPositionVC()
        }
    }

    //MARK: - Payment Page
    homePageViewModel.sendToPaymentViewController = { output in
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
      let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
      paymentVc.page = output
      paymentVc.isMultipartContent = true

      if self.homePageViewModel.contentLevel == 2 {
        self.appD.selectedContentUUID = self.homePageViewModel.rootParentUuid
        paymentVc.multiPartContentUUIDs.append(self.homePageViewModel.rootParentUuid)
        paymentVc.multiPartContentUUIDs.append(self.homePageViewModel.contentParentUuid)
        paymentVc.multiPartContentUUIDs.append(self.homePageViewModel.selectedContentUuid)
      }
      else if self.homePageViewModel.contentLevel == 1 {
        self.appD.selectedContentUUID = self.homePageViewModel.rootParentUuid
        paymentVc.multiPartContentUUIDs.append(self.homePageViewModel.rootParentUuid)
        paymentVc.multiPartContentUUIDs.append(self.homePageViewModel.selectedContentUuid)
      }
      paymentVc.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    homePageViewModel.showDefalutAlertController = { alert in
      self.present(alert, animated: true, completion: nil)
    }
      
      Chromecast.shared.response = { sessionend in
          self.setChromeCast()
      }
  }

  //MARK: - Observer For Home VC
  func setUpNotificationObserver(){
      NotificationCenter.default.addObserver(self, selector: #selector(self.showGeoBlockRestriction), name: NSNotification.Name(rawValue: "showGeoBlockRestriction"), object: nil)
      NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
  }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    return statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appD.themeType {
    case 0: statusBarStyle = .lightContent
    case 1: statusBarStyle = .default
    default: break
    }
    setNeedsStatusBarAppearanceUpdate()
  }

  //MARK: - Load Banner Carasoul
    func loadBanner(bannerView: AACarousel, bannerTopView: UIView){
      bannerView.delegate = self
      
      // Banner Redirection
      bannerTopView.isHidden = true
      let bannerDetails:[VDBannerDetailsModel] = VDHomePageData.shared.bannerDataModel
      let bannerImages = bannerDetails.map({ data in data.file_url })
      bannerView.bannerDetails = bannerDetails
      
      if VDHomePageData.shared.bannerDataModel.count > 1 {
          bannerView.isHidden = false
          bannerView.setCarouselData(paths: bannerImages, describedTitle: self.bannerText, isAutoScroll: true, timer: 5.0, defaultImage: "", buttonTitle: self.textOfButtonOnBanner)

          //Optional method
          bannerView.setCarouselOpaque(describedTitle: false, pageIndicator: MuviTemplate.shared.activeTemplate == .Phoenix ? true : false)
          bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: UIColor.bannerTextColor(), layerColor: UIColor.black.withAlphaComponent(0.7))
      }
      else if VDHomePageData.shared.bannerDataModel.count > 0{
          bannerView.isHidden = false
          bannerView.setCarouselData(paths: bannerImages, describedTitle: self.bannerText, isAutoScroll: false, timer: 5.0, defaultImage: "",buttonTitle: self.textOfButtonOnBanner)
          //optional method
          bannerView.setCarouselOpaque( describedTitle: false, pageIndicator: MuviTemplate.shared.activeTemplate == .Phoenix ? true : false)
          bannerView.setCarouselLayout(displayStyle: 0, pageIndicatorPositon: 2, pageIndicatorColor: UIColor.buttonColor(), describedTitleColor: UIColor.bannerTextColor(), layerColor: UIColor.black.withAlphaComponent(0.7))
      }
      else {
          bannerView.isHidden = true
          bannerTopView.isHidden = false
          bannerTopView.backgroundColor = UIColor(hex: "#808080", alpha: 1.0)
      }
  }

  //MARK: - Home Air Play
  @objc func startAirPlay(){
      //TODO: Need to add Air play
      print("TODO: Need to add Air play")
  }

  //MARK: - Pull to refresh function Table View
  @objc func refreshHomePageData(){
      print("pull to refresh")
      refreshControll.beginRefreshing()
      currentPage = 1
      self.homePageViewModel.currentPage = 1
      self.homePageViewModel.catPerPage = 10
      self.homePageViewModel.catCurrPage = 1
      self.homePageViewModel.catPerPageContent = 20
      self.homePageViewModel.catPageContent = 1
      self.bannerUrl.removeAll()
      self.homePageTableView.addInfiniteScroll {(tableView) -> Void in
          if self.selectedCategoryIndex == 0 {
              self.homePageViewModel.contentList(refreshControllIsrefreshing: self.refreshControll.isRefreshing )
          } else {
              self.homePageViewModel.getCategoryWiseContentList(categoryUuid: self.selectedCateUuid ?? "", refreshControllIsrefreshing: self.refreshControll.isRefreshing )
          }
      }
    self.homePageTableView.beginInfiniteScroll(true)
      self.homePageTableView.isUserInteractionEnabled = true
  }
    
   @objc func appDidBecomeActive() {
       //MARK: - Check For Update
       ContentSupport.shared.checkAppVersion { success in
           if success {
               if !self.appD.showForceUpdateAlert { return }
               if self.presentedViewController is UIAlertController { return }
               self.showForceUpdateAlert()
           }
       }
   }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

  //RemoteRefresh : For getting featureContent according to selected Language
  /// - Parameter _notification: NSNotification
  /// - Returns: Void
  @objc func remoteRefresh(_ notification: NSNotification) {
      self.navigationItem.rightBarButtonItem?.isEnabled = false
      self.navigationItem.removeBarButtonGlass()
      self.appD.menuShow = false
      self.firstLoad = true
      self.featureSections = 2
      self.currentSection = 0
      self.willStop = false

      self.homePageViewModel.getSectionList()
      if let c = UserDefaults.standard.string(forKey: "login"){
          self.navController.setMenuList([UserDefaults.standard.string(forKey: "login"),UserDefaults.standard.string(forKey: "btn_register"), UserDefaults.standard.string(forKey: "language_popup_language") ?? ""])
      }
  }

  //MARK: - Geo Block Reastriction
  @objc func showGeoBlockRestriction() {
      let geoBlockViewController = GeoBlockViewController(nibName: "GeoBlockViewController", bundle: nil)
      geoBlockViewController.modalPresentationStyle = .fullScreen
      // Present View "Modally"
      let navigationController = self.navigationController as! CustomNavigationController
      navigationController.present(geoBlockViewController, animated: true)
      //self.present(geoBlockViewController, animated: true, completion: nil)
      geoBlockViewController.messageLabel.text = self.appD.geoBlockErrorMsg
  }


  //MARK: Button Action
  @objc func secHeaderButtonTapped(sender: UIButton) {
    DispatchQueue.main.async {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_HOME, bundle: nil)
        let contentListingVC = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIEWALL_VC) as! RaidenViewAllViewController
        contentListingVC.permalink = sender.accessibilityLabel
        contentListingVC.call = "1"
        contentListingVC.selectedIndex = self.selectedCategoryIndex
        contentListingVC.recentlyWatchedSection = (self.homePageViewModel.featureSectionData[sender.tag].featureCriteriaUuid == self.homePageViewModel.recentWatchFeatureSectionId)
      
        if self.homePageViewModel.featureSectionData[sender.tag].isMiniFeature == 1 {
            contentListingVC.isMiniFature = 1
        }
        else {
            contentListingVC.isMiniFature = 0
        }
        contentListingVC.titleName = self.homePageViewModel.featureSectionData[sender.tag].featureSectionName ?? ""
        contentListingVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(contentListingVC, animated: true)
    }
  }

  //MARK: - Open Download Page
  func openMyDownloads() {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_PROFILE, bundle: nil)
      let downloadVc = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MYDOWNLOAD_VC) as! RaidenMyDownloadViewController
      downloadVc.isNoInternet = true
      downloadVc.hidesBottomBarWhenPushed = true
      downloadVc.internetRestored = { _ in
          downloadVc.dismiss(animated: false)
          // self.initialCallFunction()
      }
      let navC = UINavigationController(rootViewController: downloadVc)
      navC.modalPresentationStyle = .fullScreen
      self.navigationController?.pushViewController(downloadVc, animated: false)
  }
    
    func stopCurrentPlayer(){
        RaidenPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
    func showactivityIndicator(show:Bool){
        DispatchQueue.main.async {
            if show {
                ProgressIndicator.shared.show()
                self.tabBarController?.tabBar.isUserInteractionEnabled = false
            } else {
                hideOverlay()
                ProgressIndicator.shared.hide()
                self.tabBarController?.tabBar.isUserInteractionEnabled = true
            }
            
        }
    }

  //MARK: - Go To Register Page
  func gotoRegisterPage(){
      self.stopCurrentPlayer()
      let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
      let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
      viewController.mainTabbar = self.tabBarController
      viewController.selectedIndex = 1
      viewController.modalPresentationStyle = .fullScreen
      self.present(viewController, animated: false, completion: nil)
  }
  
  //MARK: - Login Page Func
  func gotoLoginPage(){
    self.stopCurrentPlayer()
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
    let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
      viewController.mainTabbar = self.tabBarController
      viewController.modalPresentationStyle = .fullScreen
      self.present(viewController, animated: false, completion: nil)
  }
}

//MARK: - TableView Setup
extension RaidenHomeViewController : UITableViewDelegate, UITableViewDataSource {
  func numberOfSections(in tableView: UITableView) -> Int {
      if isForMyDownloads { return 0 }
      return self.homePageViewModel.featureSectionData.count + 2
  }
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
      return 1
  }
  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
      if section != 0 || section != 1 {
          return getSectionTitle(tableView, viewForHeaderInSection: section)
      }
      return UIView()
  }
  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    if (section == 0){
      return 0
    } else if (section == 1) {
      return 0
    } else {
        let index = section - 2
        
        if index >= 0,
           index < homePageViewModel.featureSectionData.count,
           let count = homePageViewModel.featureSectionData[index].sectionContentList?.contentList?.count,
           count > 0 {
            return homePageViewModel.featureSectionData[index].cellSize.height > 0 ? 36 : 0
        } else {
            return 0
        }
    }
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
      if indexPath.section == 0{
          return configBannerCell(tableView, cellForRowAt: indexPath)
      } else if indexPath.section == 1 {
          return configCategoryContentCell(tableView, cellForRowAt: indexPath)
      } else {
          return configFeatureSectionCell(tableView, cellForRowAt: indexPath)
      }
  }

  func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
      if indexPath.section == 0 {
        if #available(iOS 13.0, *) {
          return (self.view.window?.windowScene?.screen.bounds.height ?? 0) * 0.507
        } else {
          return UIScreen.main.bounds.height * 0.507
          // Fallback on earlier versions
        }
        //return self.view.bounds.height * 0.507
        //return tableView.frame.width * 1.139
      }
      else if indexPath.section == 1 {
          if ((self.homePageViewModel.categoryContents ?? [ContentList]()).count == 0){
              return 0
          } else {
              return UITableView.automaticDimension
          }
      } else {
        if self.homePageViewModel.featureSectionData.count > 0 && (self.homePageViewModel.featureSectionData[indexPath.section-2].sectionContentList?.contentList?.count) ?? 0 > 0 {
          return self.homePageViewModel.featureSectionData[indexPath.section - 2].cellSize.height + 20
        }else{
          return 0
        }
      }
  }

  //MARK: - Section Title
  func getSectionTitle(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView{
      let index = section - 2

      if index >= 0,
         index < self.homePageViewModel.featureSectionData.count,
         (self.homePageViewModel.featureSectionData[index].sectionContentList?.contentList?.count ?? 0) > 0 {
      let headerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 36))
      let headerLabel = UILabel()
      let headerButton = UIButton()
      headerView.addSubview(headerLabel)
      headerView.addSubview(headerButton)

      headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 6, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
      headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 6, leftConstant: 8, bottomConstant: 6, rightConstant: 0, widthConstant: 0, heightConstant: 0)
      headerView.backgroundColor = .clear
      headerLabel.text = self.homePageViewModel.featureSectionData[section-2].featureSectionName ?? ""
      headerLabel.textColor = UIColor.textColor()
      headerLabel.accessibilityIdentifier = String(describing: section)
      if UIDevice.current.userInterfaceIdiom == .pad{
          headerLabel.font = UIFont.lblHeader().withSize(20)
      }else{
          headerLabel.font = UIFont.lblHeader().withSize(14)
      }
      headerButton.tag = section - 2
      headerButton.accessibilityIdentifier = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEWALL))\(section-2)"
      headerLabel.accessibilityIdentifier = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.SECTION_TITLE))\(section-2)"
      headerButton.accessibilityLabel = self.homePageViewModel.featureSectionData[section-2].featureSectionUuid
      headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
      headerButton.clipsToBounds = true
      headerButton.backgroundColor = UIColor.clear
      headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 16, bottom: 5, right: 4)

      //View All Button Icon Image
      let viewAllOriginalImg = UIImage(named: "Icon_viewall")
      let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
      headerButton.setImage(viewAllTintedImage , for: .normal)
      headerButton.tintColor = UIColor.textColor()
      headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
      headerButton.imageView?.contentMode = .scaleAspectFill

      //Show the Icon if the Content List is Greater than 10
      if self.selectedCategoryIndex == 0 {
        let totalCountForSection = self.homePageViewModel.featureSectionData[section-2].sectionContentList?.pageInfo?.totalCount ?? 0
        let totalContentForEachSection = self.homePageViewModel.featureSectionData[section-2].sectionContentList?.contentList?.count ?? 0
        if max(totalCountForSection, totalContentForEachSection) > 10 {
            headerButton.isHidden = false
        } else {
            headerButton.isHidden = true
        }
      } else {
        let totalCountForSection = self.homePageViewModel.featureSectionData[section-2].sectionContentList?.pageInfo?.totalCount ?? 0
        let totalContentForEachSection = self.homePageViewModel.featureSectionData[section-2].sectionContentList?.contentList?.count ?? 0
        if max(totalCountForSection, totalContentForEachSection) > 10 {
          headerButton.isHidden = false
        } else {
          headerButton.isHidden = true
        }
      }
      headerButton.accessibilityIdentifier = "\(section-2)"
          headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
      headerView.backgroundColor = .appbackgroundColor()
      return headerView
    } else {
      return UIView()
    }
  }

  func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
      xOffsets[indexPath] = 0.0
  }

  func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
    (cell as? RaidenHomeFeatureSectionTableViewCell)?.featureSectionCollectionView.contentOffset.x = xOffsets[indexPath] ?? 0
  }


  //MARK: - Config Banner Cell
  func configBannerCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenHomeBannerTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_BANNER_TV_CELL, for: indexPath) as! RaidenHomeBannerTableViewCell
    self.bannerView = cell.homeBannerView
    cell.backgroundColor = UIColor.clear
    loadBanner(bannerView: cell.homeBannerView, bannerTopView: cell.bannerTopView)
    return cell
  }

  //MARK: - Category Section Cell
  func configCategoryContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)-> RaidenCategoryContentListTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_CONTENTCATEGORY_TV_CELL, for: indexPath) as! RaidenCategoryContentListTableViewCell
      cell.delegateDetailsPage = self
      cell.contentList = self.homePageViewModel.categoryContents
      cell.backgroundColor = UIColor.clear
      return cell
  }

  //MARK: - Feature Section Cell
  func configFeatureSectionCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenHomeFeatureSectionTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_FEATURE_SECTION_TV_CELL, for: indexPath) as! RaidenHomeFeatureSectionTableViewCell
      cell.selectionStyle = .none
      cell.selectedCategoryIndex = selectedCategoryIndex
      cell.featureSectionCollectionView.tag = indexPath.section
      if self.homePageViewModel.featureSectionData.count >= (indexPath.section - 1){
          cell.fillData(sectionData: self.homePageViewModel.featureSectionData[indexPath.section-2])
          cell.delegateDetailsPage = self
          self.currentSection = (indexPath.section-2)
          cell.currentSection = (indexPath.section-2)
          if(self.homePageViewModel.featureSectionData[indexPath.section-2].sectionContentList?.contentList?.count) ?? 0 > 0{
              self.permalink = self.homePageViewModel.featureSectionData[indexPath.section-2].sectionContentList?.contentList?[indexPath.item].contentPermalink
              self.content_types_id = String(describing: self.homePageViewModel.featureSectionData[indexPath.section-2].sectionContentList?.contentList?[indexPath.item].contentAssetType)
          }else{
              self.permalink = ""
              self.content_types_id = ""
          }
      }
      return cell
  }
}


//MARK: - Collection View Setup
extension RaidenHomeViewController : UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UICollectionViewDataSource {
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
      return VDHomePageData.shared.mainMenuArray.count
  }
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      return configPhoenixHomeCategoryCell(collectionView, cellForItemAt: indexPath)
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      let categoryName = VDHomePageData.shared.mainMenuArray[indexPath.row].menuName.uppercased()
      let itemSize = (categoryName).size(withAttributes: [ NSAttributedString.Key.font : UIFont.normalText().withSize(12.0) ])
      return CGSize(width: itemSize.width + 20, height: VDHomePageData.shared.mainMenuArray.count  > 0 ? 35 : 0)
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
      self.menuAction(index: indexPath.row)
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      return 0
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      return 0
  }


  //MARK: CollectionView configuration functions
  func configPhoenixHomeCategoryCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> RaidenHomeCategoryCollectionViewCell{
    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_HOME_CATEGORY_NAME_CV_CELL, for: indexPath) as! RaidenHomeCategoryCollectionViewCell
      cell.categoryLabel.layer.cornerRadius = 16
      cell.categoryLabel.layer.masksToBounds = true
      cell.categoryLabel.baselineAdjustment = .alignCenters
      
      let backgroundColor = UIColor.clear
      let font = UIFont.normalText().withSize(12.0)
      let categoryName = VDHomePageData.shared.mainMenuArray[indexPath.row].menuName.uppercased()
      
//      if selectedCategoryIndex == indexPath.row{
//          cell.categoryLabel.setLabelDefaultProperty(text: categoryName,
//                                                     font: UIFont.lblBold().withSize(12.0), textAlignment: .center,
//                                                     backgroundColor: backgroundColor)
//
//          cell.selectedView.isHidden = false
//          cell.selectedView.backgroundColor = .buttonColor()
//      } else {
          cell.categoryLabel.setLabelDefaultProperty(text: categoryName,
                                                     font: font,textAlignment: .center,
                                                     backgroundColor: backgroundColor)
          cell.selectedView.isHidden = true
          if indexPath.row != VDHomePageData.shared.mainMenuArray.count-1{
              cell.seperatorView.isHidden = false
              cell.seperatorView.backgroundColor = UIColor.textColor()
          }else{
              cell.seperatorView.isHidden = true
          }
      
 //     }
      return cell
  }
}

extension RaidenHomeViewController : CellSelectionDelegate {
  func goToShortsPlayer(contentList:ContentList,sectionId:String) {
        let shortsInputModel = ShortsInputModel(context: contentList)
        shortsInputModel.screen = .HOME
        shortsInputModel.contentParentUuid = sectionId
        ShortsPlayerManager.shared.validatePlayerNavigation(self, input: shortsInputModel, sectionUuid: sectionId)
  }

  func gotoDetailsPage(destination: ActionBarNavController) {

  }

  func gotoDetailsPage(destination: UIViewController) {
    if self.appD.topViewController() != destination{
        //playerViewController.isComingFromPIP = false
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
  }

  func handleChildContentClick(index: Int, section: Int) {
    if let contentDetails = homePageViewModel.featureSectionData[section].sectionContentList?.contentList?[index] {
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.homePageViewModel.playEndLevelChild(content: contentDetails)
    }
  }

  func handleChildContentClickForCategoryCell(content: Muvi6APISDK.ContentList) {
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    self.homePageViewModel.playEndLevelChild(content: content)
  }

  func gotoMiniPlayerPage(destination: UIViewController) {
      destination.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(destination, animated: true)
  }

  func showAlertMessage(msg: String) {
    let alertController = UIAlertController(title: msg, message: "", preferredStyle: .alert)
    let okAction = UIAlertAction(title: "OK", style:.cancel) {
        UIAlertAction in
    }
    alertController.addAction(okAction)
    self.present(alertController, animated: true, completion: nil)
  }

  func showNoVideoMessage() {
    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
  }

  @objc func showAlertForLaterPublish(){
      var video_not_published = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_NOT_PUBLISHED_YET)
      var ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
      let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: video_not_published, preferredStyle: .alert)
      // Create the actions
      let okAction = UIAlertAction(title: ok, style:.cancel) {
          UIAlertAction in
      }
      // Add the actions
      alertController.addAction(okAction)
      // Present the controller
      self.present(alertController, animated: true, completion: nil)
  }
}

extension RaidenHomeViewController : NoInternetConnectionViewDelegate {
  func refreshCurrentViewController(sender: UIButton) {
    if Reachability.isConnectedToNetwork() == true {
      self.willStop = false
      if self.noInternetView != nil{
          self.noInternetView.isHidden = true
      }
      self.homePageTableView.isScrollEnabled = true
      self.homePageTableView.isUserInteractionEnabled = true
      //After the Internet - Retry Button Tap
      //Call the API if the Selected Index is 0 or Other
      // Shimmer View
      if self.selectedCategoryIndex == 0 {
          self.homePageViewModel.contentList(refreshControllIsrefreshing: self.refreshControll.isRefreshing )
      } else {
          self.homePageViewModel.getCategoryWiseContentList(categoryUuid: self.selectedCateUuid ?? "", refreshControllIsrefreshing: self.refreshControll.isRefreshing )
      }
    }
  }

  func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
    self.isInternetAvailable = isInternetAvailable
  }
}


extension RaidenHomeViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
            self.adjustFloatyPositionVC()
        }
    }

    func isAudioPlaying(status: Bool) {

    }

    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {

    }
    
    @objc private func handleAudioMiniCloseNotification(_ notification: Notification) {
        if let userInfo = notification.userInfo,
           let data = userInfo["data"] as? Bool {
            if data {
                self.adjustFloatyPositionVC()
            }
        }
    }
}


//MARK: - Chromecast
extension RaidenHomeViewController {
    func setChromeCast() {
        if self.appD.pictureInPictureController != nil {
            // Hide cast button if video is playing and cast not connected
            if self.playerViewController.playingInNormalPlayer && GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                self.googleCastButton.isHidden = true
                return
            }
            else if self.appD.isPipActive && GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState != GCKConnectionState.connected {
                self.googleCastButton.isHidden = true
                return
            }
            else {
                self.googleCastButton.isHidden = false
            }
        }
        
        self.setCastBtn()
    }
    
    func setCastBtn() {
        // Set chromecast session
        self.googleCastButton.isHidden = false
        self.googleCastButton = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 24, height: 24))
        self.googleCastButton.tintColor = UIColor.textColor()
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: self.googleCastButton)
        self.navigationItem.removeBarButtonGlass()
        Chromecast.shared.setCastSession(vc: self)
    }
    
    @objc func updateCastButton(_ notification : Notification) {
        self.setCastBtn()
    }
    
    @objc func castMediaLoaded(_ notification : Notification) {
        ProgressIndicator.shared.hide()
    }
    
    @objc func failedCastingMedia(_ notification : Notification) {
        ProgressIndicator.shared.hide()
        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.FAILED_TO_LOAD_MEDIA), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
}

//MARK: - Share
extension RaidenHomeViewController {
  func setReferralLink(){
    
    if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
      Deeplink.shared.fromReferralLink = false
      let keyWindow = UIApplication.shared.connectedScenes
          .compactMap { $0 as? UIWindowScene }
          .flatMap { $0.windows }
          .first { $0.isKeyWindow }
      keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK_CAN_BE_FOR_NEW_USER), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }
    else{
      self.gotoRegisterPage()
    }
  }
  
    func setDeeplink() {
        if let deeplink = UserDefaults.standard.value(forKey: "deeplink") as? Bool, deeplink == true {
            UserDefaults.standard.setValue(false, forKey: "deeplink")
            Deeplink.shared.handleDeeplink(Deeplink.shared.query)
        }
        
        else if UserDefaults.standard.string(forKey: "Keylogin") != nil && Deeplink.shared.fromDeeplink == true {
            Deeplink.shared.handleDeeplink(Deeplink.shared.query)
        }
    }
    
    @objc func deeplinkForAodChild() {
        hideOverlay()
        ProgressIndicator.shared.hide()
        self.gotoLoginPage()
    }
  
   @objc func openRegisterPage() {
     if UserDefaults.standard.string(forKey: "require_registration") == "1"{
       hideOverlay()
       ProgressIndicator.shared.hide()
       if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
         self.gotoRegisterPage()
       }else{
         let keyWindow = UIApplication.shared.connectedScenes
           .compactMap { $0 as? UIWindowScene }
           .flatMap { $0.windows }
           .first { $0.isKeyWindow }
         keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK_CAN_BE_FOR_NEW_USER), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
         Deeplink.shared.fromReferralLink = false
       }
     }
   }
}


//MARK: - Mini
extension RaidenHomeViewController {
    @objc private func floatyButtonTapped() {
        
        guard (UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil) else {
            self.appD.fromMiniTabbar = true
            self.gotoLoginPage()
            return
        }
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
}

extension RaidenHomeViewController: UITabBarControllerDelegate {
    @objc func updateTabbarItems(notification: Notification) {
        self.getCMSLoginRegStatus()
    }
    
    func getCMSLoginRegStatus() {
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "ThanthiOne" || targetName == "Starrrt App" {
            print("Thanti One Clicked")
        } else {
            let requireRegistration = UserDefaults.standard.value(forKey: "require_registration") as? String
            
            guard requireRegistration != "1" else {
                self.setUpTabbaritems(registration: true)
                return
            }
            
            self.setUpTabbaritems(registration: false)
        }
    }
    
    func setUpTabbaritems(registration: Bool = false) {
        DispatchQueue.main.async {
            let channelStatus = UserDefaults.standard.value(forKey: UDKey.IS_DISPLAY_EPG_DETAILS_ENABLED) as? String
            print("Channel Status ::::: \(channelStatus)")
            if channelStatus != "1" {
                if self.tabBarController?.viewControllers?.count == 5 {
                    print("Channel Status 1 :::")
                    let index = [1]
                    index.forEach{self.tabBarController?.viewControllers?.remove(at: $0)}
                } else {
                    print("Channel Status 2 :::")
                }
            } else if channelStatus == "1" {
                if self.tabBarController?.viewControllers?.count != 5 {
                    print("Channel Status 3 :::")
                    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
                    let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
                    viewController.delegate = self
                    viewController.modalPresentationStyle = .fullScreen
                    viewController.dismiss(animated: false)
                    self.present(viewController, animated: false)
                } else {
                    print("Channel Status 4 :::")
                }
            }
            
            //MARK: CMS driven login & registration
            //If disabled -> Change account settings icon to hamburger menu
           if !registration {
              if channelStatus != "1"{
                if let tabBarController = self.tabBarController {
                  let tabBarItem = tabBarController.tabBar.items?[3]
                  
                  if let icon = UIImage(named: "Icon_menu")?
                      .withRenderingMode(.alwaysTemplate) {

                      tabBarItem?.image = icon
                      tabBarItem?.selectedImage = icon
                  }
                }
              }else{
                if let tabBarController = self.tabBarController {
                  let tabBarItem = tabBarController.tabBar.items?[4]
                  
                  if let icon = UIImage(named: "Icon_menu")?
                      .withRenderingMode(.alwaysTemplate) {

                      tabBarItem?.image = icon
                      tabBarItem?.selectedImage = icon
                  }
                  
                }
              }
            }
          
          let shortsEnabled = UserDefaultsManager.shared.isShortsEnabled
          if !shortsEnabled{
            if channelStatus != "1"{
                let index = [1]
                index.forEach{self.tabBarController?.viewControllers?.remove(at: $0)}
            }else if channelStatus == "1"{
              let index = [2]
              index.forEach{self.tabBarController?.viewControllers?.remove(at: $0)}
          }
         }
        }
    }
}
