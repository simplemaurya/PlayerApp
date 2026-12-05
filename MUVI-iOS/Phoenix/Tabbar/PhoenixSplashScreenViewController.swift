//
//  PhoenixSplashScreenViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 08/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
//import FirebaseInstanceID
//import FirebaseMessaging

class PhoenixSplashScreenViewController: UIViewController {
    
    @IBOutlet weak var lblWelcome: UILabel!
    @IBOutlet weak var imgBackground: UIImageView!
    
    //Video Details Variables

    var splashScreenViewModel = SplashScreenViewModel()
    var isInternetAvailable: Bool = false
    var noInternetView : PhoenixNoInternetView!
    var appD = UIApplication.shared.delegate as? AppDelegate
    var isRetryButtonPressed = false
    var isConnected:Bool = false
    
    var statusBarHidden: Bool = true {
        didSet {
            UIView.animate(withDuration: 0.5) { () -> Void in
                self.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }
    
    
    
    //MARK: Lifecycle function
    
    override func viewDidLoad() {
        super.viewDidLoad()
        UserDefaults.standard.removeObject(forKey: "TimerValue")
        
        print("SPLASH viewDidLoad")
        print("VIEW FRAME:", view.frame)
        print("VIEW BACKGROUND:", view.backgroundColor as Any)
        view.backgroundColor = .red

    }
    
    @available(iOS 13.0.0, *)
    func measureNetworkSpeedForImage(urlString: String, completion: @escaping (Double?) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        let startTime = Date()  // Start time before download
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            let endTime = Date()  // End time after download

            guard let data = data, error == nil else {
                print("Error downloading image: \(error?.localizedDescription ?? "Unknown error")")
                completion(nil)
                return
            }
            
            let dataSizeInBytes = Double(data.count)  // Size of the downloaded image in bytes
            let timeTaken = endTime.timeIntervalSince(startTime)  // Time taken for download in seconds

            // Debugging: Print file size and time taken
            print("Downloaded file size: \(dataSizeInBytes) bytes")
            print("Time taken for download: \(timeTaken) seconds")
            
            if timeTaken > 0 {
                // Speed in bytes per second
                let speedInBytesPerSecond = dataSizeInBytes / timeTaken
                print("Speed (bytes per second): \(speedInBytesPerSecond)")
                
                // Convert bytes to megabits per second (Mbps)
                let speedInMbps = (speedInBytesPerSecond * 8) / (1024 * 1024)  // Convert bytes to bits, then bits to Mbps
                print("Speed (Mbps): \(speedInMbps) Mbps")
                
                completion(speedInMbps)
            } else {
                completion(nil)
            }
        }
        
        task.resume()
    }

    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if self.appD?.initialLaunchNotify == false {
            if MuviTemplate.shared.activeTemplate == .Raiden {
                let playerViewController = RaidenPlayerViewController.shared
                if self.appD?.targetName != "Sigma", self.appD?.isExpPictureInPicture == true {
                    playerViewController.setupPictureInPicture()
                }
            } else {
                let playerViewController = PhoenixPlayerViewController.shared
                if self.appD?.targetName != "Sigma", self.appD?.isExpPictureInPicture == true {
                    playerViewController.setupPictureInPicture()
                }
            }
            
            statusBarHidden = true
            setUpInternetView()
            setUpSplashScreen()
            setupCallBack()
            
            //Enable the Sleep Timer only for Offline Playback
            if Reachability.isConnectedToNetwork() == false {
                self.appD?.isSleepTimerEnable = true
            }
            
            Utility.shared.setBaseUrl { baseurl in
                print("************BASE URL -> \(baseurl)************")
                Utility.shared.baseUrl = baseurl
                ApiGateway.shared.setBaseURL(url: baseurl)
                
                self.initialCallFunction()
                //Checking if internet is Available
                if Reachability.isConnectedToNetwork() == false {
                    //If the user is Logged in and have download files -> Then it navigate to the Donwnload Page
                    if let name = UserDefaults.standard.string(forKey: "Keylogin"), UserDefaults.standard.string(forKey: "require_registration") == "1" {
                        CoreDataHelper.fetchData { data in
                            if data.count > 0 {
                                //Go To Download Page
                                DispatchQueue.main.async {
                                    self.goToHomePage()
                                    // self.goToMyDownloads()
                                }
                            }
                            else {
                                //Showing the No Internet Page
                                self.noInternetView.isHidden = false
                            }
                        }
                    }
                    else {
                        //Showing the No Internet Page
                        self.noInternetView.isHidden = false
                    }
                    
//                    if let name = UserDefaults.standard.string(forKey: "Keylogin"), CoreDataHelper.fetchData().count > 0,  UserDefaults.standard.string(forKey: "require_registration") == "1" {
//                        //Go To Download Page
//                        DispatchQueue.main.async {
//                            self.goToHomePage()
//                            // self.goToMyDownloads()
//                        }
//                    } else {
//                        //Showing the No Internet Page
//                        self.noInternetView.isHidden = false
//                    }
                }
            }
        }
    }
    
    
    //MARK: System Override Functions
    override var prefersStatusBarHidden: Bool {
        return statusBarHidden
    }
    override func canAutoRotate() -> Bool {
        return false
    }
    
    //MARK: Initial Setup Functions
    func initialCallFunction(){
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if Target.targetName == Target.MUVI_ONYX{
            splashScreenViewModel.callMandatoryApisParallel()
        } else {
            //Phoenix Call Here
          if UserDefaults.standard.string(forKey: "Keylogin") != nil{
              splashScreenViewModel.callforRefreshToken()
          } else{
              splashScreenViewModel.callforAcessToken()
          }
        }
      NotificationCenter.default.addObserver(self, selector: #selector(self.showGeoBlockRestriction), name: NSNotification.Name(rawValue: "showGeoBlockRestriction"), object: nil)
      if self.appD?.isGeoBlockRestricted == false {
          self.showGeoBlockRestriction()
      }
      //  splashScreenViewModel.fetchMaturilyList()
    }

  //MARK: - Setup Call Backs
  func setupCallBack(){
    splashScreenViewModel.goToHomePage = { isLoggedIn in
      self.goToHomePage(isLoggedIn: isLoggedIn)
    }
    splashScreenViewModel.showAlert = { alert in
      self.present(alert, animated: true, completion: nil)
    }
    splashScreenViewModel.goToPaymentPage = { isPayment in
      self.goToHomePage(isPayment: isPayment)
    }
    splashScreenViewModel.makeToast = { message in
        self.view.makeToast(message: message,
                            backgroundColor: nil,
                            messageColor: UIColor.toast_message_Color())
    }
  }

  //MARK: - Phoenix No Internet View
  func setUpInternetView(){
    self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
    self.view.addSubview(noInternetView)
    self.noInternetView.isHidden = true
    self.noInternetView.delegate = self
    self.isInternetAvailable = Reachability.isConnectedToNetwork()
    self.imgBackground.isHidden = false
  }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
    }

    
    //MARK: - Setup Splash Screen
    fileprivate func setUpSplashScreen() {
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        if targetName == "MecaTVNetwork" || targetName == "Starrrt App" || targetName == "Lauluhuone" || targetName == "YOADREANNE!" || targetName == "Dambe Warriors" || targetName == "Rabboni TV" || targetName == "Wave CVx" || targetName == "Julius Plus" || targetName == "IROKOtv" || targetName == "Samuh Bhutan" || targetName == "Curedemy" || targetName == "TevyNow Network" || targetName == "ThanthiOne" || targetName == "Bloss Africa" || targetName == "Saint Michaels Fight Promotions" || targetName == "GO TV" || targetName == "BritAsia TV" || targetName == "AFG" || targetName == "Red Eye Valley" || targetName == "Chilling" || targetName == "Almasrah" || targetName == "BOM PIC" || targetName == "Sigma" || targetName == "Stripes TV" || targetName == "VuMeLivePPV" || targetName == "USHUB TV" || targetName == Target.TribeDigitalTV || targetName == Target.Doiing || targetName == Target.Vicaflix || targetName == Target.Pica || targetName == Target.BearSense || targetName == Target.LATIVATV || targetName == Target.AlhilalSCTV{
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                let yourImage: UIImage = UIImage(named: "BackgroundImageI") ?? UIImage()
                self.imgBackground.image = yourImage
            } else {
                self.imgBackground.image = UIImage(named: "BackgroundImageIphone")
                if targetName == "AFG" || targetName == "Stripes TV" || targetName == "VuMeLivePPV" || targetName == "USHUB TV" || targetName == Target.TribeDigitalTV || targetName == Target.Doiing || targetName == Target.Vicaflix || targetName == Target.Pica || targetName == Target.BearSense || targetName == Target.LATIVATV || targetName == Target.AlhilalSCTV{
                    imgBackground.contentMode = .scaleToFill
                } else {
                    imgBackground.contentMode = .scaleAspectFill
                }
            }
            return
        }

        imgBackground.backgroundColor = UIColor.appbackgroundColor()
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            let yourImage: UIImage = UIImage(named: "BackgroundImageI") ?? UIImage()
            self.imgBackground.image = yourImage
        }
        else if (Device.IS_IPHONE_X){
            self.imgBackground.image = UIImage(named: "Default-Portrait_iphoneX.png") ?? UIImage(named: "BackgroundImageIphone")
        }
        else{
            if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 {
                self.imgBackground.image = UIImage(named: "Default-iPhone6.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else if UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus {
                self.imgBackground.image = UIImage(named: "Default-iPhone6Plus.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
            {
                self.imgBackground.image = UIImage(named: "Default-568h@2x-1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else{
                self.imgBackground.image = UIImage(named: "Default-iPhone6Plus.png") ?? UIImage(named: "BackgroundImageIphone")
            }
        }

    }
    
    //MARK: Page Navigation function
    func goToHomePage(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
        if Reachability.isConnectedToNetwork() == true && (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") && UDConstant.getStringFromDefaults(key: UDKey.REQUIRE_REGISTRATION) == "1" && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let viewController : MultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
            let navC = UINavigationController(rootViewController: viewController)
            navC.modalPresentationStyle = .fullScreen
            self.present(navC, animated: false)
        }
        else{
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
//            if targetName == "Chilling"{
//                self.goToPhoenixTemplate(isLoggedIn: isLoggedIn, isPayment: isPayment, needToOpenDownloads: needToOpenDownloads)
//                return
//            }
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME))
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: UDConstant.getStringFromDefaults(key: "registeredemail"))

            self.appD?.templateId = UserDefaults.standard.string(forKey: "templateId") ?? "phoenix"
            MuviTemplate.shared.updateTemplateFromAPI(themeID: self.appD?.templateId ?? "phoenix")
            if let templateId = UserDefaults.standard.string(forKey: "templateId"), templateId == "raiden" {
                self.goToRaidenTemplate(isLoggedIn: isLoggedIn, isPayment: isPayment, needToOpenDownloads: needToOpenDownloads)
            } else {
                self.goToPhoenixTemplate(isLoggedIn: isLoggedIn, isPayment: isPayment, needToOpenDownloads: needToOpenDownloads)
            }
        }
    }
    
    //MARK: - Go Show Geo Block
    @objc func showGeoBlockRestriction() {
      let geoBlockViewController = GeoBlockViewController(nibName: "GeoBlockViewController", bundle: nil)
      geoBlockViewController.modalPresentationStyle = .fullScreen
      self.present(geoBlockViewController, animated: true, completion: nil)
      geoBlockViewController.messageLabel?.text = self.appD?.geoBlockErrorMsg ?? ""
    }

    //MARK: - Go To Raiden
    func goToRaidenTemplate(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
        let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
        let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
        viewController.delegate = self
        viewController.isLoggedIn = isLoggedIn
        viewController.isPayment = isPayment
        // EPG Hide and Show
        if let isChannelContentTypeEnabled = UserDefaults.standard.value(forKey: UDKey.IS_DISPLAY_EPG_DETAILS_ENABLED) as? String {
            if isChannelContentTypeEnabled != "1" {
                viewController.viewControllers?.remove(at: 1)
            }
        } else {
            viewController.viewControllers?.remove(at: 1)
        }
        
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false)
    }


    //MARK: - Go To Phoenix
    func goToPhoenixTemplate(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
        let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
        viewController.delegate = self
        viewController.isLoggedIn = isLoggedIn
        viewController.isPayment = isPayment
        
        
        // EPG Hide and Show
        if let isChannelContentTypeEnabled = UserDefaults.standard.value(forKey: UDKey.IS_DISPLAY_EPG_DETAILS_ENABLED) as? String {
            if isChannelContentTypeEnabled != "1" {
                viewController.viewControllers?.remove(at: 1)
            }
        } else {
            viewController.viewControllers?.remove(at: 1)
        }
        
      viewController.modalPresentationStyle = .fullScreen
      self.present(viewController, animated: false)
    }
    
    //MARK: - My Downloads
    func goToMyDownloads() {
        
        let storyboard1 = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let downloadVc = storyboard1.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_VIEWCONTROLLER) as! PhoenixMyDownloadViewController
        downloadVc.isNoInternet = true
        downloadVc.hidesBottomBarWhenPushed = true
        downloadVc.internetRestored = { _ in
            downloadVc.dismiss(animated: false)
            self.initialCallFunction()
        }
        let navC = UINavigationController(rootViewController: downloadVc)
        navC.modalPresentationStyle = .fullScreen

        self.present(navC, animated: false)
    }
}


extension PhoenixSplashScreenViewController: NoInternetConnectionViewDelegate{
    
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = true
          self.isRetryButtonPressed = true
        }
        //Phoenix Call Here
        if UserDefaults.standard.string(forKey: "Keylogin") != nil{
            splashScreenViewModel.callforRefreshToken()
        }else{
            splashScreenViewModel.callforAcessToken()
        }
      }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.isConnected = isInternetAvailable
    }
    
}

extension PhoenixSplashScreenViewController : UITabBarControllerDelegate{
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        print("tabbar")

//        playerViewController.isComingFromPIP = false
//         
//       // playerViewController.playerView.player.replaceCurrentItem(with: nil)
//        if (self.appD?.pictureInPictureController?.isPictureInPictureActive ?? false){
//            self.appD?.pipFromBackground = false
//            playerViewController.maximize_Player = false
//            self.appD?.pictureInPictureController.stopPictureInPicture()
//            self.appD?.pictureInPictureController = nil
//        }
    }
}
