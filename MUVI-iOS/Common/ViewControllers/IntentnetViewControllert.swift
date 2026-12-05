//
//  IntentnetViewControllert.swift
//  MuviStudio
//
//  Created by Arun on 24/08/16.
//  Copyright © 2016 Muvi. All rights reserved.
// find FRPadichi for country

import Foundation
import UIKit
//import FirebaseInstanceID
import FirebaseMessaging
import Alamofire
import Muvi6APISDK
import CoreMedia

class IntentnetViewControllert: UIViewController,MessagingDelegate
{
    // retry button
    @IBOutlet var retryButton: UIButton!
    
    // SignIN button for On Channel
    @IBOutlet var preSignInButton: UIButton!
    // my label outlet
    @IBOutlet weak var myLabel: UILabel!
    // Image view outlet
    @IBOutlet weak var conImage: UIImageView!
    // image view inside image view
    @IBOutlet weak var imageInsideView: UIImageView!
    // token send status
    var isTokenSend:Bool = false
    // token
    var token: String = ""
    // timer
    var timer:Timer?
    // ip value in array
    let ipArray = ["111.93.166.194", "111.93.165.17", "111.93.165.18", "111.93.165.19", "111.93.165.20", "111.93.165.22", "182.74.0.134" ]
    // conrtroller()
    var objectC = Controller()
    // connection check
    var isConnected:Bool = false
    // main array
    var mainArray = [[ContentX]]()
    // appdeligate
    var appD = UIApplication.shared.delegate as? AppDelegate
    // window
    var window: UIWindow?
    // activityindicator
    var activityIndicator :NVActivityIndicatorView!
    //
    var new_version_available = ""
    var new_version_available_update_latest_version = ""
    var update = ""
    var later  = ""
    let apiQueue = OperationQueue()
    var labelText = ""
    var retryButtonTitle = ""
    var isRetryButtonPressed = false
    
    //forced update
    var currentVersion = ""
    var upgradeAvailable = false
    var UpdateLinkUrl = ""
    let controller = Muvi6ApiController()
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
   
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        print("inside viewdidload Intentnet...")
        self.retryButton.accessibilityIdentifier = "retry"
        
        self.initialAPICalls()
    }
    
    func initialAPICalls() {
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Muvi Onyx"{
            self.doActionsAccordingToInternetStatus()
            self.callAPIForMobileVD()
            self.getIPAddress()
            self.checkForlogin()
        } else {
            if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                callforRefreshToken()

            }else{
                callforAcessToken()
            }
        }
        
    }
    
    func callforAcessToken(){
        ApiGateway.shared.getTokenDetails() { output, response, error in
            DispatchQueue.main.async {
                if let response = response {
                    let data = response.value(forKey: "data") as? NSDictionary
                    if data?["app_token"] != nil {
                        UserDefaults.standard.setValue(data?["app_token"], forKey: "app_token")
                    }
                    self.preSignInButton.isHidden = true
                    self.doActionsAccordingToInternetStatus()
                    self.callAPIForMobileVD()
                    self.getIPAddress()
                    self.checkForlogin()
                } else if let _ = error {
                    self.noInternetView.isHidden = false
                    self.noInternetView.bodyLabel.text = Constant.OOPS_SOMETHING_WRONG
                    if self.activityIndicator != nil, self.activityIndicator.isAnimating {
                        self.activityIndicator.stopAnimating()
                    }
                }
            }
        }
    }

    func callforRefreshToken(){
        ApiGateway.shared.refreshToken() { output, error in
            DispatchQueue.main.async {
                if let output = output {
                    UserDefaults.standard.set(output.response?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.response?.refreshToken, forKey: "refreshToken")
                    NotificationCenter.default.addObserver(self, selector: #selector(self.applicationDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
                    self.preSignInButton.isHidden = true
                    self.doActionsAccordingToInternetStatus()
                    self.callAPIForMobileVD()
                    self.getIPAddress()
                    self.checkForlogin()
                } else if let _ = error {
                    self.appD?.isrefreshTokenPass = false
                }
            }
        }
    }
    func privacyPolicy(){
        ApiGateway.shared.getPrivacyPolicyURL()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.appD?.setupNavigationBarColor()

        print("inside viewWillAppear Intentnet...")
        statusBarHidden = true // show statusBar, animated, by triggering didSet block
        //goToHomePage()
        Messaging.messaging().delegate = self
         
         self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
         self.view.addSubview(noInternetView)
         self.noInternetView.isHidden = true
         self.noInternetView.delegate = self
         self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
         self.navigationController?.navigationBar.isTranslucent = false
         self.navigationController?.setNavigationBarHidden(true, animated: false)
         self.imageInsideView.isHidden = false
         setUpSplashScreen()
        
        createOfflineDirectories()

        self.retryButton.isHidden = true
        self.myLabel.isHidden = true
        if self.isInternetAvailable == false{
            self.noInternetView.isHidden = false
            self.noInternetView.bodyLabel.text = Constant.No_INTERNET_MSG
        }
      
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if self.isInternetAvailable == false, self.noInternetView.isHidden == false {
            self.openDownloadsIfNoInternet()
        }

    }
    /// This method is to create the offline folders for videos, images and subtitles separately.
    fileprivate func createOfflineDirectories(){
        DispatchQueue.global(qos: .utility).async {
            if !(DownloadDirectory.videos?.isExist ?? false){
                MuviDownloadUtility.documentDirectoryURL?.createFolder(folderName: "videos")
            }
            
            if !(DownloadDirectory.subtitles?.isExist ?? false){
                MuviDownloadUtility.documentDirectoryURL?.createFolder(folderName: "subtitles")
            }
            
            if !(DownloadDirectory.images?.isExist ?? false){
                MuviDownloadUtility.documentDirectoryURL?.createFolder(folderName: "images")
            }
            
            if !(DownloadDirectory.tokens?.isExist ?? false){
                MuviDownloadUtility.documentDirectoryURL?.createFolder(folderName: ".tokens")
            }
        }
    }
    
    func openDownloadsIfNoInternet() {
        
        if let name = UserDefaults.standard.string(forKey: "Keylogin") {
            CoreDataHelper.fetchData { coredata in
                if coredata.count > 0 {
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
                    destination.isComingFromInternetPage = true
                    let navigationController = ActionBarNavController(rootViewController: destination)
                    navigationController.modalPresentationStyle = .fullScreen
                    self.present(navigationController, animated: false, completion: nil)
                }
                else {
                    self.noInternetView.isHidden = false
                }
            }
        }
        else {
            self.noInternetView.isHidden = false
        }
        
//        if let name = UserDefaults.standard.string(forKey: "Keylogin"), CoreDataHelper.fetchData().count > 0
//        {
//            
//            // if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1" {
//                
//                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
//                let destination = storyboard.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
//                destination.isComingFromInternetPage = true
//                let navigationController = ActionBarNavController(rootViewController: destination)
//                navigationController.modalPresentationStyle = .fullScreen
//                present(navigationController, animated: false, completion: nil)
//            // }
//        } else {
//            self.noInternetView.isHidden = false
//        }
        
    }
    
    func getIPAddress()
    {
        let url: String = "https://api.ipify.org/?format=json"
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "GET"
        var _: NSError?
        
        let task = session.dataTask(with: request) { (data, response, error) in
            guard let data = data else {
                return
            }
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJSON = json {
                    
                    if let ipAddr = parseJSON["ip"] as? String {
                        print("ipAddr === \(ipAddr)")
                        let defaults = UserDefaults.standard
                        defaults.set(ipAddr, forKey: "ip")
                        
                        defaults.synchronize()
                        
                        self.callForCheckGeoBlock()
                    }
                    return
                }
            } catch {
                print("error")
            }
        }
        task.resume()
    }
    
    func callForCheckGeoBlock() {
        ApiGateway.shared.checkGeoBlock { _ in }
    }
    
    func showGeoBlockAlert(msg: String) {
        let alert = UIAlertController(title: "Alert!", message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
    fileprivate func setUpSplashScreen() {
        if UIDevice.current.userInterfaceIdiom == .pad {
            
            let yourImage: UIImage = UIImage(named: "BackgroundImageI") ?? UIImage()
            self.imageInsideView.image = yourImage
        }
        else if (Device.IS_IPHONE_X){
            self.imageInsideView.image = UIImage(named: "Default-Portrait_iphoneX.png") ?? UIImage(named: "BackgroundImageIphone")
        }
        else{
            if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 {
                self.imageInsideView.image = UIImage(named: "Default-iPhone6.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else if UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus {
                self.imageInsideView.image = UIImage(named: "Default-iPhone6Plus.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
            {
                self.imageInsideView.image = UIImage(named: "Default-568h@2x-1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else{
                self.imageInsideView.image = UIImage(named: "Default-iPhone6Plus.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            
            
        }
    }
    
    fileprivate func doActionsAccordingToInternetStatus() {
        if self.isInternetAvailable == true{
            appUpdateAvailable()
            self.imageInsideView.isHidden = false
            self.retryButton.isHidden = true
            self.myLabel.isHidden = true
        }
        else
        {
//            if let name = UserDefaults.standard.string(forKey: "Keylogin")
//            {
//                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
//                    let destination = storyboard.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
//                    let navigationController = ActionBarNavController(rootViewController: destination)
//                    navigationController.modalPresentationStyle = .fullScreen
//                    present(navigationController, animated: false, completion: nil)
//
//            }else{
                self.imageInsideView.isHidden = true
                self.retryButton.isHidden = true
                self.myLabel.isHidden = true
                
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                }
                
                retryButton.titleLabel?.font = UIFont.btnTitleLabel()
                
                retryButton.setTitleColor(UIColor.buttonColor(), for: .normal)
                myLabel.textColor = UIColor.buttonColor()
                
                myLabel.font = UIFont.btnTitleLabel()
                
                if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
                {
                    myLabel.text = con
                }
                else{
                    myLabel.text = "No Internet Connection."
                }
                if let con = UserDefaults.standard.string(forKey: "try_again")
                {
                    retryButton.setTitle(con, for: .normal)
                }
                else{
                    retryButton.setTitle("Retry", for: .normal)
                }

//            }
            
            
        }
        self.retryButton.isHidden = true
        self.myLabel.isHidden = true
    }
    ///forced updated version
    func appUpdateAvailable()
    {
        let bundleid = Bundle.main.bundleIdentifier
        let storeInfoURL: String = "http://itunes.apple.com/tr/lookup?bundleId=" + bundleid!
        // let storeInfoURL: String = "http://itunes.apple.com/lookup?bundleId=" + "com.release.Lumiere"
        print(storeInfoURL)
        // Get the main bundle of the app so that we can determine the app's version number
        let bundle = Bundle.main
        if let infoDictionary = bundle.infoDictionary {
            // The URL for this app on the iTunes store uses the Apple ID for the  This never changes, so it is a constant
            let urlOnAppStore = NSURL(string: storeInfoURL)
            if let dataInJSON = NSData(contentsOf:urlOnAppStore! as URL) {
                // Try to deserialize the JSON that we got
                if let dict: NSDictionary = try? JSONSerialization.jsonObject(with: dataInJSON as Data, options: JSONSerialization.ReadingOptions.allowFragments) as! [String: AnyObject] as NSDictionary {
                    if let results:NSArray = dict["results"] as? NSArray {
                        if results.count == 0{
                            retrycalled()
                        }else{
                            for index:Int in 0  ..< results.count {
                                
                                let json = results[index] as? NSDictionary ?? NSDictionary()
                                let version = json["version"] as? String ?? ""
                                UpdateLinkUrl = json["trackViewUrl"] as? String ?? ""
                                //trackViewUrl
                                currentVersion = infoDictionary["CFBundleShortVersionString"] as? String ?? ""
                                if version > self.currentVersion {
                                    self.popupUpdateDialogue()
                                    self.upgradeAvailable = true
                                }else{
                                    retrycalled()
                                }
                            }
                        }
                    }
                    else {
                        retrycalled()
                    }
                }
                else {
                    retrycalled()
                }
            }
            else {
                retrycalled()
            }
        }
        else {
            retrycalled()
        }
    }
    
    @objc func applicationDidBecomeActive(notification: NSNotification) {
        // Application is back in the foreground
        print("applicationDidBecomeActive ######")
        if self.upgradeAvailable == true{
            self.popupUpdateDialogue()
        }
    }
    
    //for Geo-block code
    //*************************************************************************************
    
    //******************************************
    func popupUpdateDialogue(){
        
        if let con = UserDefaults.standard.string(forKey: "new_version_available")
        {
            self.new_version_available = con
        }
        else
        {
            self.new_version_available = "New Version Available!"
        }
        if let con = UserDefaults.standard.string(forKey: "new_version_available_update_latest_version")
        {
            self.new_version_available_update_latest_version = con
        }
        else
        {
            self.new_version_available_update_latest_version = "A new version of your app is available,Please update to latest version."
            
        }
        if let con = UserDefaults.standard.string(forKey: "update")
        {
            self.update = con
        }
        else
        {
            self.update = "Update"
            
        }
        if let con = UserDefaults.standard.string(forKey: "later")
        {
            self.later = con
        }
        else
        {
            self.later = "Later"
            
        }
        //let alertMessage = "A new version of Mobikul Magento2 Application is available,Please update to version "
        
        let alert = UIAlertController(title: self.new_version_available, message: self.new_version_available_update_latest_version, preferredStyle: UIAlertController.Style.alert)
        
        let noBtn = UIAlertAction(title:self.later , style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            self.retrycalled()
        })
        let okBtn = UIAlertAction(title: self.update, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            //give the itunes link for your responding application
            if let url = URL(string: self.UpdateLinkUrl),
                UIApplication.shared.canOpenURL(url){
                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                } else {
                    UIApplication.shared.openURL(url)
                }
            }
        })
        alert.addAction(noBtn)
        alert.addAction(okBtn)//okBtn
        
        self.present(alert, animated: true, completion: nil)
        
    }
    
    
    
    /// callForCountry : Used for Fetching all Country Details
    func callForCountry(fName: String = #function)
    {
        print("fName :: \(fName)")
        self.objectC.postForCountry(params: ["authToken": (self.appD?.authToken)!], url: "https://api.ipify.org/?format=json") { (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                
                if(!succeeded){
                    
                    
                    let date = NSDate()
                    
                    let formatter: DateFormatter = DateFormatter()
                    formatter.dateFormat = "MM-dd-yyyy"
                    //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                    
                    let defaults = UserDefaults.standard
                    defaults.set("active", forKey: "countryRestrictionTest")
                    defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                    if let c = self.appD?.country{
                        defaults.set(c, forKey: "countryRestrictionValue")
                    }
                    else
                    {
                        //FRPadichi
                        defaults.set("UK", forKey: "countryRestrictionValue")
                    }
                    
                    defaults.synchronize()
                    
                }
                else
                {
                    let defaults = UserDefaults.standard
                    if self.ipArray.contains((self.appD?.ip)!) {
                        
                        let date = NSDate()
                        let formatter: DateFormatter = DateFormatter()
                        formatter.dateFormat = "MM-dd-yyyy"
                        //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                        
                        defaults.set("active", forKey: "countryRestrictionTest")
                        defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                        defaults.set("IN", forKey: "countryRestrictionValue")
                        
                        defaults.synchronize()
                        
                        if UserDefaults.standard.object(forKey: "internetSpeedCheckStatus") != nil{
                            //========================  //change for languagelist call date 7.08.2020====================
                            let op6 = BlockOperation {
                                self.checkForlogin()
                            }
                            self.apiQueue.addOperation(op6)
                            DispatchQueue.main.async {
                                // self.goToHomePage()
                            }
                            //============************ =========================
                            let op3 = BlockOperation {
                                // self.language()
                                self.levelConfig()
                            }
                            self.apiQueue.addOperation(op3)
                        }
                        else
                        {
                            let op2 = BlockOperation {
                                self.callforImageDownload()
                            }
                            self.apiQueue.addOperation(op2)
                        }
                        
                    }
                    else {
                        // let op4 = BlockOperation {
                        //========================  //change for languagelist call date 7.08.2020====================
                        let op6 = BlockOperation {
                            self.checkForlogin()
                        }
                        self.apiQueue.addOperation(op6)
                        DispatchQueue.main.async {
                            // self.goToHomePage()
                        }
                        //============************ =========================
                        // self.language()
                        //self.checkForCountryRestriction()
                        // }
                        //self.apiQueue.addOperation(op4)
                    }
                    self.navigationController?.navigationBar.isHidden = false
                }
            })
        }
    }
    func levelConfig(){
        ApiGateway.shared.getLevelConfig() { output, response, error in
            DispatchQueue.main.async {
                if var output = output {
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.levelConfig.value, cacheJson: response ?? [:])
                    if let isFavEnable = output.data?.contentSettings?.contentFavouriteSettings?.isEnabled {
                        self.appD?.favouriteContentEnabled = isFavEnable
                    }
                    if let isPlayList = output.data?.contentSettings?.playlistSettings?.isEnabled {
                        self.appD?.isPlaylistEnable  = isPlayList
                    }
                    self.goToHomePage()
                } else if let _ = error {
                    self.goToHomePage()
                }
            }
        }
    }
    var statusBarHidden: Bool = true {
        didSet {
            UIView.animate(withDuration: 0.5) { () -> Void in
                self.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return statusBarHidden
    }
  
    /// checkForCountryRestriction : Used for Checking all the Restricted Countries
    func checkForCountryRestriction()
    {
       
      /*  let checkGeoblocking = CheckGeoBlockInput.init(appToken: "", productKey: "", storeKey: "", countryCode: "", ip: "", languageCode: "", outputString: DataModel.checkGeoBlock)
         
        
         controller.checkGeoBlock(input: checkGeoblocking) { (result ) in
             switch result {
             case .success(let output, let response):
                 print("success :: \(output.country)")
                 self.appD?.country = output.country ?? "US"
                 UserDefaults.standard.setValue(output.country, forKey: "countryRestrictionValue")
                
                
             case .failure(let msg):
                 print("msffff :::: \(msg.errorDescription)")
                 if msg.errorDescription == "failure"{
                    if let con = UserDefaults.standard.string(forKey: "app_expired")
                    {
                        print(con)
                        self.myLabel.text = con
                    }
                    else
                    {
                        self.myLabel.text = "Sorry, This app is no longer active."
                    }
                 }
                 else
                 {
                     if let con = UserDefaults.standard.string(forKey: "geo_blocked_alert")
                     {
                         self.myLabel.text = con
                     }
                     else
                     {
                         self.myLabel.text = "Sorry, this app is not available in your country."
                     }
                 }
                 break
             }
         }*/
        
       self.objectC.postrestrictForCountry(params: ["authToken": self.appD!.authToken], url: (self.appD?.appBaseUrl)! + "checkGeoBlock") { (succeeded: Bool, msg: String) -> () in
            
        
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                    self.myLabel.isHidden = false
                    
                    if msg == "failure"
                    {
                           if let con = UserDefaults.standard.string(forKey: "app_expired")
                            {
                                print(con)
                                self.myLabel.text = con
                            }
                            else
                            {
                                self.myLabel.text = "Sorry, This app is no longer active."
                            }
                            
                      
                        
                        
                    }
                    else
                    {
                        if let con = UserDefaults.standard.string(forKey: "geo_blocked_alert")
                        {
                            self.myLabel.text = con
                        }
                        else
                        {
                            self.myLabel.text = "Sorry, this app is not available in your country."
                        }
                    }
                    
                    
                    
                    
                }
                else
                {
                    let date = NSDate()
                    let formatter: DateFormatter = DateFormatter()
                    formatter.dateFormat = "MM-dd-yyyy"
                    //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                    
                    let defaults = UserDefaults.standard
                    defaults.set("active", forKey: "countryRestrictionTest")
                    defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                    if let c = self.appD?.country{
                        defaults.set(self.appD?.country, forKey: "countryRestrictionValue")
                    }
                    else
                    {
                        defaults.set("US", forKey: "countryRestrictionValue")
                    }
                    defaults.synchronize()
                    if UserDefaults.standard.object(forKey: "internetSpeedCheckStatus") != nil{
                        //========================  //change for languagelist call date 7.08.2020====================
                                        let op6 = BlockOperation {
                                            self.checkForlogin()
                                        }
                                        self.apiQueue.addOperation(op6)
                                        DispatchQueue.main.async {
                                            self.goToHomePage()
                                        }
                        //============************ =========================
                        let op3 = BlockOperation {
                           // self.language()
                        }
                        self.apiQueue.addOperation(op3)
                    }
                    else
                    {
                        let op2 = BlockOperation {
                           // self.callforImageDownload()
                        }
                        self.apiQueue.addOperation(op2)
                    }
                    
                }
                
                
            })
        }
    }
    
    
    
    /// switchToDataTab : switching to data
    func switchToDataTab(){
        
        
        //*************GetMenuList*******************
        //========================  //change for languagelist call date 7.08.2020====================
                        let op6 = BlockOperation {
                            self.checkForlogin()
                        }
                        self.apiQueue.addOperation(op6)
                        DispatchQueue.main.async {
                            self.goToHomePage()
                        }
        //============************ =========================
        let op3 = BlockOperation {
            //self.language()
        }
        apiQueue.addOperation(op3)
        
    }
    
    
    /// callforImageDownload : for image downloading
    func callforImageDownload()
    {
        UserDefaults.standard.set("continue", forKey: "internetSpeedCheckStatus")
        UserDefaults.standard.synchronize()
        
        //////////////////////////////////////
        self.objectC.postForImage(params: ["authToken": self.appD!.authToken], url: (self.appD?.appBaseUrl)! + "GetImageForDownload") { (succeeded: Bool, msg: String) -> () in
            let alert = UIAlertView(title: "Success!", message: msg, delegate: nil, cancelButtonTitle: "Okay.")
            
            if(succeeded) {
                alert.title = "Success!"
                alert.message = msg
                
            }
            else {
                alert.title = "Invalid Credentials : ("
                alert.message = msg
            }
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                // MBProgressHUD.hideAllHUDsForView(self.view, animated: true)
                
                if(!succeeded){
                    
                    UserDefaults.standard.set("0.0", forKey: "InternetSpeed")
                    UserDefaults.standard.set("true", forKey: "internetSpeedCheckStatus")
                    UserDefaults.standard.synchronize()
                    // self.tableView.hidden = false
                   self.switchToDataTab()
                    
                    
                }
                else
                {
                    
                    self.testDownloadSpeed(urlx: msg)
                    self.switchToDataTab()
                }
            })
        }
    }
    
    func beginBackgroundUpdateTask() -> UIBackgroundTaskIdentifier {
        return UIApplication.shared.beginBackgroundTask(expirationHandler: {})
    }
    func endBackgroundUpdateTask(taskID: UIBackgroundTaskIdentifier) {
        UIApplication.shared.endBackgroundTask(taskID)
    }
    
    /// testDownloadSpeed : download speed test
    ///
    /// - Parameter urlx: String
    func testDownloadSpeed(urlx:String) {
        
        self.appD?.startTime = NSDate() as NSDate?
        self.appD?.length = 0
        self.appD?.taskID = beginBackgroundUpdateTask().rawValue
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
    
    /// language : language choose
    func language(){
        ApiGateway.shared.getLanguageList { output, error in
            if let output = output {
                UserDefaults.standard.setValue(output.data?.getLanguageList?.defaultLanguage, forKey: "LangChoose")
                self.appD?.lang = (output.data?.getLanguageList?.defaultLanguage)!
                self.appD?.langCodeList = [String]()
                self.appD?.langNameList = [String]()
                guard let myBoard = output.data?.getLanguageList?.list else {
                    return
                }
                if myBoard.count == 1{
                    defaults.setValue("1", forKey: "lang_count")
                    defaults.synchronize()
                }
                for index:Int in 0  ..< myBoard.count {
                    let lojson = myBoard[index]
                    self.appD?.langCodeList.append(lojson.code ?? "")
                    self.appD?.langNameList.append(lojson.language ?? "")
                }
                let op6 = BlockOperation {
                    self.checkForlogin()
                }
                self.apiQueue.addOperation(op6)
                DispatchQueue.main.async {
                    self.goToHomePage()
                }
                
                self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
            }
        }
      
        
     /*  self.objectC.getLanguageList(params: ["authToken": (self.appD?.authToken)!], url: (self.appD?.appBaseUrl)! + "getLanguageList") {
            (succeeded: Bool, msg: String) -> () in
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    //    alert.show()
                }
                else
                {
                    print("Language coming")
                    
                    if let c = UserDefaults.standard.string(forKey: "LangChoose")
                    {
                        self.appD?.lang = c
                        print("Default Language:-\(c)")
                    }
      
                   
                    
                    let op6 = BlockOperation {
                        self.getnoofunreadNotification()
                    }
                    
                    self.apiQueue.addOperation(op6)
                   
                    self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
                    self.getSectionList()
                    //for notification count
                  
                    }
                
            })
        }*/
    }
    

    
    /// checkFcmToken : for token
    @objc func checkFcmToken(){
        

         if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
            
            if self.isTokenSend == false{
                
                self.timer?.invalidate()
                self.isTokenSend = true
               // self.registerFcmDevice()
                
            }
            
            
        
    }
    
    /// getnoofunreadNotification : unread notification
    func getnoofunreadNotification(){
        ApiGateway.shared.getUnreadNotification { output, error in
            if let output = output {
                defaults.set(output.data?.count, forKey: "countt")
                let con = UserDefaults.standard.integer(forKey: "countt")
                if con == 0{
                    let notify = "Notification"
                    defaults.setValue(notify, forKey: "notify")
                }else{
                    let notify = "Notification (\(con))"
                    defaults.setValue(notify, forKey: "notify")
                }
            } else if let _ = error { }
        }
    }
    
    
    /// noticount : GetNoOfUnreadNotification
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: _succeeded and _msg
    func noticount(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        //Data set
        request.setValue(self.appD?.authToken, forHTTPHeaderField: "authToken")
        
        let deviceID = getUniqueDeviceIdentifierAsString()//UIDevice.current.identifierForVendor?.uuidString
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
       
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else{
                postCompleted(false, "No Data")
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
                            defaults.set(parseJSON["count"] as? String ?? "", forKey: "countt") //Int
                            
                            let con = UserDefaults.standard.integer(forKey: "countt")
                            //count = count + con
                            if con == 0{
                                let notify = "Notification"
                                defaults.setValue(notify, forKey: "notify")
                            }else{
                                let notify = "Notification (\(con))"
                                defaults.setValue(notify, forKey: "notify")
                            }
                            defaults.synchronize()
                            postCompleted(true, "Data Received")
                            return
                        }else{
                            postCompleted(false, "Data Received")
                            return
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
    
    //API for Notification (register device)
    /// registerFcmDevice : API for Notification (register device)
    @objc func registerFcmDevice() {
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
              if let token = Messaging.messaging().fcmToken {
                 self.token = token
              }
        
              let addMydeviceInput = AddDeviceInput.init(token: "", userUuid: userId, deviceIdentifierNumber: deviceID, fcmToken: self.token, deviceType: "2", deviceInfo: deviceID, languageCode: "en", countryCode: "IN", outputString: DataModel.addDevice)
               
                controller.addDeviceDataTask(addMydeviceInput) { (result ) in
                    switch result {
                    case .success(let output, let response):
                        print("success :: \(output.message)")
                       
                    case .failure(let error):
                        print("error :::: \(error.errorDescription)")
                        break
                    }
                }
          
        
        //////////////////////////////////////
      /* self.sendFcmToken(params: ["authToken": (appD?.authToken)!,"device_id": deviceID,"device_type":"2","fcm_token":self.token ?? "","user_id":userId], url: (self.appD?.appBaseUrl)! + "RegisterMyDevice") { (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
              
                if(!succeeded){
                    
                    print("error in seding")
                    
                }
                else
                {
                    
                    
                    print("sucessfully sent")
                }
            })
        }*/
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
        
       if let token = Messaging.messaging().fcmToken {
          self.token = token
       }
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        request.setValue(self.appD?.authToken, forHTTPHeaderField: "authToken")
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
    //added by sujit for autogenerated featured content
    var User_id:String!
    
    //new API implementation by DIpya
    /// getSectionList : get section list
    func getSectionList(){
        print("lanncerrerr")
        print(self.appD?.lang as Any)
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.User_id = UserDefaults.standard.string(forKey: "id")
        }else{
            self.User_id = ""
        }
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        self.activityIndicator.stopAnimating()
//        if (UserDefaults.standard.string(forKey: "plan_SpecificContent_Restriction_enabled") == "1") && targetName == "Discipleship Central"{
//            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
//            // start from here now
//
//            let mainViewController = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
//
//            //                      let mainViewController = Pre_SignInVIewControllerViewController(nibName: "Pre_SignInVIewControllerViewController", bundle: nil)
//
//            let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
//            mainViewController.mainPageComing = "fromSplash"
//            let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
//            nvc.modalPresentationStyle = .fullScreen
//
//
//            let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
//            //slideMenuController.automaticallyAdjustsScrollViewInsets = true
//            self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
//            self.appD?.window?.rootViewController = slideMenuController
//            self.appD?.window?.makeKeyAndVisible()
//        }else{
        
        let signup_step = UserDefaults.standard.string(forKey: "signup_step")
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        
        if ( signup_step == "1" && payment_intigration_phase == "0" ) || ( signup_step == "2" && payment_intigration_phase == "0" ){
            
            if let con = UserDefaults.standard.string(forKey: "Keylogin"){
               
                    if UserDefaults.standard.string(forKey: "isFree") == "1"{
                        self.goToHomePage()
                    }
                    else
                    {
                       self.callForProfileContent()
                    }
             
                
            }
            else{
                
                let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                
                if targetName == "The ON! Channel" {
                    
                   self.preSignINSetup()
                }
                else{
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                     // start from here now
                     
                     let mainViewController = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                    
                     let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                     mainViewController.mainPageComing = "fromSplash"
                     let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                     nvc.modalPresentationStyle = .fullScreen
                    
                     
                     let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                     //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                     self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                      self.appD?.window?.rootViewController = slideMenuController
                      self.appD?.window?.makeKeyAndVisible()
                }
                
              /*  */
                
            }
            
            
        }
        else if ( signup_step == "1" && payment_intigration_phase == "1" ) || ( signup_step == "2" && payment_intigration_phase == "1" ){
            
           self.goToHomePage()
            
        }
        else{
             if let con = UserDefaults.standard.string(forKey: "Keylogin"){
            self.goToHomePage()
             }else{
                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                 // start from here now
                 
                 let mainViewController = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                
                 let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                 mainViewController.mainPageComing = "fromSplash"
                 let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                 nvc.modalPresentationStyle = .fullScreen
                
                 
                 let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                 //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                 self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                  self.appD?.window?.rootViewController = slideMenuController
                  self.appD?.window?.makeKeyAndVisible()
            }
        }
    }
    //}
    func preSignINSetup(){
        
        
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            
            let yourImage: UIImage = UIImage(named: "BackgroundImageI") ?? UIImage()
            self.imageInsideView.image = yourImage
        }
        else if (Device.IS_IPHONE_X){
            self.imageInsideView.image = UIImage(named: "Default-Portrait_iphoneX_1.png") ?? UIImage(named: "BackgroundImageIphone")
        }
        else{
            if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 {
                self.imageInsideView.image = UIImage(named: "Default-iPhone6_1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else if UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus {
                self.imageInsideView.image = UIImage(named: "Default-iPhone6Plus_1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
            {
                self.imageInsideView.image = UIImage(named: "Default-568h@2x-1_1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            else{
                self.imageInsideView.image = UIImage(named: "Default-iPhone6Plus_1.png") ?? UIImage(named: "BackgroundImageIphone")
            }
            
            
        }
        
        self.preSignInButton.isHidden = false
        self.preSignInButton.backgroundColor = UIColor.buttonColor()
        self.preSignInButton.layer.cornerRadius = self.appD?.cornerRadius ?? 5.0
        self.preSignInButton.clipsToBounds = true
        self.preSignInButton.titleLabel?.font = UIFont.btnTitleLabel()
        
        if let c = UserDefaults.standard.string(forKey:"login") {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            print("loginbutton comming here ")
            print(c)
            self.preSignInButton.setTitle(UserDefaults.standard.string(forKey: "login")!, for: .normal)
            self.preSignInButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
            
        }
        else{
            print("loginbutton comming here else")
            self.preSignInButton.setTitle("Login", for: .normal)
            self.preSignInButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        }
        
    }
    
    @IBAction func preSignInButtonAction(_ sender: AnyObject) {
        
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        // start from here now
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
        
        // let mainViewController = Pre_SignInVIewControllerViewController(nibName: "Pre_SignInVIewControllerViewController", bundle: nil)
        
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        // mainViewController.mainPageComing = "fromPreSign"
        mainViewController.mainPageComing = "fromSplash"
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        nvc.modalPresentationStyle = .fullScreen
        
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.appD?.window?.rootViewController = slideMenuController
        self.appD?.window?.makeKeyAndVisible()
        
    }
    func goToHomePage(funcName: String = #function){
        print("funcName ::: \(funcName)")
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        // start from here now
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        //mainViewController.mainArray = self.mainArray
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        
        // leftViewController. = nvc
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.appD?.window?.rootViewController = slideMenuController
        self.appD?.window?.makeKeyAndVisible()
    }
    
    // Getting profile details
    func callForProfileContent()
    {
        let defaults = UserDefaults.standard
        
        if Reachability.isConnectedToNetwork() == true {
           //===========
            ApiGateway.shared.getIsSubscriptionEnabled() { output, response, error in
                DispatchQueue.main.async {
                    if let output = output {
                        
                        if((output.data?.isSubscriptionEnabled?.isSubscriptionEnabled) == true && (output.data?.isSubscriptionEnabled?.isUserSubscribed) == true){
                            defaults.set("true", forKey: "subscribed")
                            
                        }
                        else{
                            defaults.set("false", forKey: "subscribed")
                            
                        }
                        
                    } else if let error = error {
                        self.getPurchaseDetailsSubscription()
                    }
                }
            }
            
            
           //=============
          /*   self.objectC.isSubscribed(["authToken":  (self.appD?.authToken)!, "email":registeredemail!, "user_id":id!], url: (self.appD?.appBaseUrl)! +  "getProfileDetails") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    if(!succeeded){
                         self.getPurchaseDetailsSubscription()
                    }
                    else
                    {
                        
                        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                        // start from here now
                        
                        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                        //mainViewController.mainArray = self.mainArray
                        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                        
                        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                        
                        // leftViewController. = nvc
                        
                        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                        self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                        self.appD?.window?.rootViewController = slideMenuController
                        self.appD?.window?.makeKeyAndVisible()
                        

                    }
                    
                })
            }*/
            
            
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
    
    // Post methodology for profile validation
    func postForProfile(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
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
    //title:String, desc:String,code:Int
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription() {

        ApiGateway.shared.getSubScriptionPlans() { output, error in
            DispatchQueue.main.async {
                self.activityIndicator.startAnimating()
                if let output = output {

                    self.appD?.subscriptionPlans.removeAll()
                    SubscriptionService.shared.externalIds.removeAll()

                    let currentPlan = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                        PlanListModel(planList: $0)
                    })
                    self.appD?.subscriptionPlans.append(contentsOf: currentPlan ?? [PlanListModel]())
                    
                    SubscriptionService.shared.externalIds = output.subscriptionPlans?.subscriptionPlansList?.map({ return
                        $0.externalPlanId
                    
                    }) as! [String]
                    self.activityIndicator.stopAnimating()
                    let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                    
                    let navBar = UINavigationController(rootViewController: destination)
                    navBar.modalPresentationStyle = .fullScreen
                    destination.page = "fromSplash"
                    
                    self.present(navBar, animated: false)
                    
                } else if let error = error {
                    self.activityIndicator.stopAnimating()
                    
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    // start from here now
                    
                    let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                    let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                    
                    let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                                        
                    let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                    //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                    self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                    self.appD?.window?.rootViewController = slideMenuController
                    self.appD?.window?.makeKeyAndVisible()
                }
            }
        }
        
        
        //===================
        /*  let parameters: Parameters = ["authToken": (self.appD?.authToken)!,"device_type":"3"]
         let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
         
         Alamofire.request((self.appD?.appBaseUrl)! + "getStudioPlanLists", method: .get, parameters: parameters)
         
         .responseJSON { response in
         //debugPrint(response)
         //self.writeBBTokenFile()
         if let JSON = response.result.value {
         let dictionary:NSDictionary = JSON as! NSDictionary
         print("BBMarlin\(dictionary)")
         // self.activityIndicator.stopAnimating()
         if dictionary["code"] as? Int == 200{
         self.activityIndicator.stopAnimating()
         print("Status code:200")
         if let c = dictionary["plans"] as? NSArray{
         
         self.appD?.price_array = [String]()
         self.appD?.name_array = [String]()
         self.appD?.description_array = [String]()
         self.appD?.planId_array = [String]()
         self.appD?.currency_array = [String]()
         self.appD!.trial_array = [String]()
         self.appD!.subscriptionPlans.removeAll()
         let myBoard: NSArray = c
         if myBoard.count > 0{
         for i in 0..<myBoard.count {
         let myResolutions = myBoard.object(at: i) as! NSDictionary
         if let c = myResolutions["price"] as? String{
         
         let currency = myResolutions["currency"] as? NSDictionary ?? NSDictionary()
         /*
         "currency": {
         "id": "68",
         "country_code": "IN",
         "code": "INR",
         "title": "Indian Rupee",
         "symbol": "₹",
         "iso_num": "356",
         "is_zero_decimal": "0"
         }
         */
         self.appD!.price_array.append((myResolutions["price"] as? String)!)
         self.appD!.name_array.append((myResolutions["name"] as? String)!)
         self.appD!.description_array.append((myResolutions["short_desc"]
         as? String)!)
         self.appD!.planId_array.append((myResolutions["unique_id"] as? String)!)
         self.appD!.duration_array.append((myResolutions["frequency"] as? String)! + " " + (myResolutions["recurrence"] as? String)!)
         let currentPlan = PlanListModel(id: myResolutions["id"] as? String ?? "",price: myResolutions["price"] as? String ?? "", name: myResolutions["name"] as? String ?? "", short_desc: myResolutions["short_desc"] as? String ?? "", unique_id: myResolutions["unique_id"] as? String ?? "", frequency: (myResolutions["frequency"] as? String ?? ""), recurrence: (myResolutions["recurrence"] as? String ?? ""), symbol: (currency["symbol"] as? String ?? ""), trial_recurrence: (myResolutions["trial_recurrence"] as? String ?? ""), trial_period: (myResolutions["trial_period"] as? String ?? ""), isSelected: (myResolutions["id"] as? String ?? "" == myResolutions["default_plan"] as? String ?? ""),externalProductId:myResolutions["external_product_id"] as? String ?? "",currency_id:(currency["id"] as? String ?? ""))
         self.appD!.subscriptionPlans.append(currentPlan)
         }
         else{
         
         
         }
         
         }
         
         //add
         // self.sendTopaymentPage(title: title, desc: desc)
         
         //   let viewCon:UIViewController = self.presentingViewController!
         
         if(targetName == "Sapphire" || targetName == "BeisbolPlay" || targetName == "The ON! Channel" || targetName == "Sango TV" || targetName == "Gabe" || targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud") {
         
         //if
         let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
         
         let navBar = UINavigationController(rootViewController: destination)
         navBar.modalPresentationStyle = .fullScreen
         destination.page = "fromSplash"
         
         self.present(navBar, animated: false)
         
         
         
         
         }else{
         let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
         // start from here now
         
         let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
         //mainViewController.mainArray = self.mainArray
         let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
         
         let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
         
         // leftViewController. = nvc
         
         let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
         //slideMenuController.automaticallyAdjustsScrollViewInsets = true
         self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
         self.appD?.window?.rootViewController = slideMenuController
         self.appD?.window?.makeKeyAndVisible()
         }
         
         }
         
         }
         else{
         let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
         // start from here now
         
         let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
         //mainViewController.mainArray = self.mainArray
         let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
         
         let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
         
         // leftViewController. = nvc
         
         let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
         //slideMenuController.automaticallyAdjustsScrollViewInsets = true
         self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
         self.appD?.window?.rootViewController = slideMenuController
         self.appD?.window?.makeKeyAndVisible()
         }
         
         }
         else{
         self.appD?.paymentErrorMessage = dictionary["msg"] as? String ?? ""
         let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
         // start from here now
         
         let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
         //mainViewController.mainArray = self.mainArray
         let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
         
         let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
         
         // leftViewController. = nvc
         
         let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
         //slideMenuController.automaticallyAdjustsScrollViewInsets = true
         self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
         self.appD?.window?.rootViewController = slideMenuController
         self.appD?.window?.makeKeyAndVisible()
         }
         
         }
         else {
         let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
         // start from here now
         
         let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
         //mainViewController.mainArray = self.mainArray
         let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
         
         let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
         
         // leftViewController. = nvc
         
         let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
         //slideMenuController.automaticallyAdjustsScrollViewInsets = true
         self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
         self.appD?.window?.rootViewController = slideMenuController
         self.appD?.window?.makeKeyAndVisible()
         }
         
         }*/
    }
    
    
    /// getMenuList : getting menu list
    func getMenuList() {
        print(self.appD?.lang as Any)
       
        self.objectC.getmenulist(["authToken": (self.appD?.authToken)!,"lang_code": (self.appD?.lang)!], url: (self.appD?.appBaseUrl)! + "getAppMenu") {
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                self.activityIndicator.stopAnimating()
                if(!succeeded){
                    //    alert.show()
                    
                    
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
                    
                }
                else
                {
                    print("LangPost success")
                    print("menu is coming according to language")
                    
                    self.window = UIWindow(frame: UIScreen.main.bounds)
                    
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    // start from here now
                    
                    let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                    // mainViewController.mainArray = self.mainArray
                    let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                    
                    let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                    
                    // leftViewController. = nvc
                    
                    let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                    
                    //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                    self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                    self.window?.rootViewController = slideMenuController
                    self.window?.makeKeyAndVisible()
                    
                }
                
            })
        }
        
    }
    /// getUniqueDeviceIdentifierAsString : device identifier
    ///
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
    
    
    /// checkForlogin : login check
    func checkForlogin(funcc :String = #function) {
        //============
        ApiGateway.shared.getAllConfig(){ output, error in
            DispatchQueue.main.async {
                if let output = output {
                    let defaults = UserDefaults.standard
                    //ENABLE OR DISABLE API DATA CACHING
                    defaults.set(true, forKey: "APIDataCaching")
                    defaults.set(60 * 60000, forKey: "APIDataCachingExpireTime")
                    self.setAllConfigData(configData: output.data!)
                } else if let _ = error { }
            }
        }
    }
    
    func setAllConfigData(configData: AllConfigDataOutput) {
        
//        print("configData ::: \(configData.sections)")
        
        if configData.sections!.count > 0 {
            for sectionData in configData.sections! {
                
                switch sectionData.code! {
                case "contactus":
                    print("contactus xxxxxxx (sectionData.groups)")
                case "billing":
//                    print("billing xxxxxxx (sectionData.groups)")
                    self.setAllConfigForBilling(groupData: sectionData.groups ?? [GroupsData]())
                case "login":
                    print("login xxxxxxx (sectionData.groups)")
                case "register":
                    print("register xxxxxxx (sectionData.groups)")
                case "forgot-password":
                    print("forgot-password xxxxxxx (sectionData.groups)")
                case "player":
                    //                    print("player xxxxxxx \(sectionData.groups)")
                    self.setAllConfigForPlayer(groupData: sectionData.groups ?? [GroupsData]())
                default:
                    print("default")
                    UserDefaults.standard.setValue("Clear Queue", forKey: "clear_queue")

                    self.setAllConfigForDefault()
                }
            }
        }
        
    }
    
    func setAllConfigForPlayer(groupData : [GroupsData]) {
        
        for group in groupData {
            //old
            /*
            if group.code == "pone" {
                
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "watch_history" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "watch_status")
                    } else if eachNode.nodeCode == "add_water_mark" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "water_mark_status")
                    }
                }
                
            }
            */
            
            //new
            if group.code == "security" {
                
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "watch_history" {
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "watch_status")
                    } else if eachNode.nodeCode == "add_water_mark" {
                        appD?.muviPlayerWaterMark.waterMark?.status = Int(eachNode.nodeValue ?? "0")
                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "water_mark_status")
                    } else if eachNode.nodeCode == "security_user_email" {
                        appD?.muviPlayerWaterMark.waterMark?.email = Int(eachNode.nodeValue ?? "0")
                    } else if eachNode.nodeCode == "security_phone_no" {
                        appD?.muviPlayerWaterMark.waterMark?.phoneNumber = Int(eachNode.nodeValue ?? "0")
                    } else if eachNode.nodeCode == "security_ip_address" {
                        appD?.muviPlayerWaterMark.waterMark?.ip = Int(eachNode.nodeValue ?? "0")
                    } else if eachNode.nodeCode == "current_date" {
                        appD?.muviPlayerWaterMark.waterMark?.date = Int(eachNode.nodeValue ?? "0")
                    }
                    
                }
                
            }
            
            else if group.code == "subtitle_setting" {
                
            }
            print("sectionData.groups \(group)")
        }
    }
    
    func setAllConfigForBilling(groupData : [GroupsData]) {
        
        for group in groupData {
            
            if group.code == "monetization" {
                
                for eachNode in group.nodes! {
                    if eachNode.nodeCode == "monetization_mod_prio" {
                        guard let nodeValue = eachNode.nodeValue else {
                            return
                        }
                        do {
                            if let jsonDict = try JSONSerialization.jsonObject(with: (nodeValue.data(using: .utf8))!, options : .allowFragments) as? Dictionary<String,Any>
                            {
                                print("jsonDict xxxxx \(jsonDict)") // use the json here
                                
                                let sortOrderDataArr = jsonDict["sort_order_data"] as! NSArray
                                for i in 0..<sortOrderDataArr.count{
                                    let sortOrderDict = sortOrderDataArr[i] as! Dictionary<String, String>
                                    if sortOrderDict["label"] == "Subscription" {
                                        print("Subscription === \(sortOrderDict["key"])")
                                    }
                                }
                                
                            } else {
                                print("bad json")
                            }
                        } catch let error as NSError {
                            print(error)
                        }
                        
//                        UserDefaults.standard.set(eachNode.nodeValue, forKey: "watch_status")
                    }
                }
                
            }
        }
    }
    
    func setAllConfigForDefault() {
        
        let defaults = UserDefaults.standard

        //check if seasonpage enable from cms
        
        // is_season_available
//        defaults.set(parseJSON["is_season_available"] as? Int ?? 0, forKey: "is_season_available")
        
        //let is_login_required_for_freecontent = 1
        //rating enable from CMS
//        defaults.set(parseJSON["isRating"] as? Int, forKey: "isRatingEnable")
        
        // is_login_required_for_freecontent from CMS
//        var is_login_required_for_freecontent = parseJSON["is_login_required_for_freecontent"] as? Int ?? 0
//        if is_login_required_for_freecontent == 1{
//            defaults.set("1", forKey: "is_login_required_for_freecontent")
//        } else{
//            defaults.set("0", forKey: "is_login_required_for_freecontent")
//        }
        
        //favourite enable from CMS
        // defaults.set(parseJSON["has_favourite"] as? String, forKey: "isFavEnable")
        
        
        //chromecast enable from CMS
//        defaults.set(parseJSON["chromecast"] as? Int, forKey: "isChromecastEnable")
        
        
        //offline enable from CMS
        //  defaults.set(parseJSON["is_offline"] as? Int, forKey: "isOfflineEnable")
        
        
        print("LoginNOTAvail")
        let login_avail = 1//parseJSON["is_login"] as? Int ?? 0
//        let lib = parseJSON["isMylibrary"] as? Int
//
//        let deviceRestrict = parseJSON["isRestrictDevice"] as? Int
//        let streamRestrict = parseJSON["is_streaming_restriction"] as? Int
//        let watch_history = parseJSON["watch_history"] as? Int
//        let resume_watch_status = parseJSON["resume_watch_status"] as? Int ?? 1
//        let resume_watch_last_seen_status = parseJSON["resume_watch_last_seen_status"] as? Int ?? 0
//        let is_autoplay_enabled = parseJSON["is_autoplay_enabled"] as? Int
//        let playout = parseJSON["playout"] as? Int
//        let favourite = parseJSON["has_favourite"] as? Int
        let isOfflineEnable = 1 //parseJSON["is_offline"] as? Int
//
//        let fb_dic = parseJSON["facebook"] as? NSDictionary
//        let google_dic = parseJSON["google"] as? NSDictionary
//
//        let fb_status = fb_dic!["status"] as? Int
//        let google_status = google_dic!["status"] as? Int
//        let isChromecastEnable = parseJSON["chromecast"] as? Int
//        let chromecast_splash_image_url = parseJSON["chromecast_splash_image_url"] as? String
//
//
//
//        //is_ugc_enabled
//
//        let is_ugc_enabled = parseJSON["is_ugc_enabled"] as? Int
//
//        //is_a_guestuser
//        let is_a_guestuser = parseJSON["is_a_guestuser"] as? Int ?? 0
//        defaults.set(is_a_guestuser, forKey: "is_a_guestuser")
//
//        self.appD?.posterWidth = parseJSON["vertical_poster_width"] as? Int ?? 0
//
//        self.appD?.posterHeight = parseJSON["vertical_poster_height"] as? Int ?? 0
//
//        self.appD?.bannerWidth = parseJSON["banner_width"] as? Int ?? 0
//
//        self.appD?.bannerHeight = parseJSON["banner_height"] as? Int ?? 0
//
//        // will be removed later
//
//        var signUpStep = 0
//        //1-srtep/2-step
//        if login_avail == 1{
//            signUpStep = parseJSON["signup_step"] as? Int ?? 1
//            if signUpStep == 1{
//                if targetName == "The ON! Channel"{
//                    let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
//                    defaults.set(String(val), forKey: "payment_intigration_phase")
//                    defaults.set("1", forKey: "signup_step")
//                }else{
//                    let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
//                    defaults.set(String(val), forKey: "payment_intigration_phase")
//                    defaults.set("1", forKey: "signup_step")
//                }
//
//            }
//            else if signUpStep == 2 || signUpStep == 0 {
//                let val = parseJSON["payment_intigration_phase"] as? Int ?? 1 //1
//                defaults.set(String(val), forKey: "payment_intigration_phase")
//                defaults.set("2", forKey: "signup_step")
//            }
//            else{
//                // defaults.set("0", forKey: "signup_step")
//                let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
//                defaults.set(String(val), forKey: "payment_intigration_phase")
//                defaults.set("0", forKey: "signup_step")
//            }
//
//        }
//
//        else{
//            signUpStep = 0
//            defaults.set("0", forKey: "signup_step")
//        }
//
//        if is_ugc_enabled == 1 {
//
//            defaults.set("1", forKey: "is_ugc_enabled")
//
//        }
//
//        else{
//
//            defaults.set("0", forKey: "is_ugc_enabled")
//
//        }
//
//        // is_notifiactionEnabled
//        let is_notification_enabled = parseJSON["is_notification_enabled"] as? Int
//        if is_notification_enabled == 1{
//            defaults.set("1", forKey: "is_notification_enabled")
//        }
//        else{
//            defaults.set("0", forKey: "is_notification_enabled")
//        }
//        //plan restricted contents
//        let plan_SpecificContent_Restrict = parseJSON["plan_SpecificContent_Restrict"] as? Int ?? 1
//        if plan_SpecificContent_Restrict == 1{
//            defaults.set("1", forKey: "plan_SpecificContent_Restriction_enabled")
//        }else{
//            defaults.set("0", forKey: "plan_SpecificContent_Restriction_enabled")
//        }
//
        //is_registration_enabled
//        let is_registration_enabled = parseJSON["is_registration_enabled"] as? Int ?? 1
        let is_registration_enabled = 1

        if is_registration_enabled == 1{
            defaults.set("1", forKey: "is_registration_enabled")
        }
        else{
            defaults.set("1", forKey: "is_registration_enabled")
        }

        ///is Purchase History Enabled
        let purchase_History = 1//parseJSON["purchase_history_status"] as? Int ?? 1

        if purchase_History == 1{
            defaults.set("1", forKey: "purchase_history_status")
        }
        else{
            defaults.set("0", forKey: "purchase_history_status")
        }
//        if let con = parseJSON["isPlayList"] as? Int
//        {
//            defaults.setValue(con, forKey: "isPlayList")
//        }else
//        {
//            defaults.setValue("0", forKey: "isPlayList")
//        }
//
//        if let con = parseJSON["isQueue"] as? Int
//        {
//            defaults.setValue(con, forKey: "isQueue")
//        }else
//        {
//            defaults.setValue("0", forKey: "isQueue")
//        }
//
//        ///is My Plans Enabled
//        let my_Plans = parseJSON["my_plan_status"] as? Int ?? 1
//
//        if my_Plans == 1{
//            defaults.set("1", forKey: "my_plan_status")
//        }
//        else{
//            defaults.set("0", forKey: "my_plan_status")
//        }
//        ///is follow enable
//        let isFollow = parseJSON["isFollow"] as? Int ?? 0
//        let can_follow_cast = parseJSON["can_follow_cast"] as? Int ?? 0
//        let can_follow_mpp = parseJSON["can_follow_mpp"] as? Int ?? 0
//        let can_follow_category = parseJSON["can_follow_category"] as? Int ?? 0
//        if isFollow == 1{
//            defaults.set("1", forKey: "isFollow")
//        }
//        else{
//            defaults.set("0", forKey: "isFollow")
//        }
//        if can_follow_cast == 1{
//            defaults.set("1", forKey: "can_follow_cast")
//        }
//        else{
//            defaults.set("0", forKey: "can_follow_cast")
//        }
//        if can_follow_mpp == 1{
//            defaults.set("1", forKey: "can_follow_mpp")
//        }
//        else{
//            defaults.set("0", forKey: "can_follow_mpp")
//        }
//        if can_follow_category == 1{
//            defaults.set("1", forKey: "can_follow_category")
//        }
//        else{
//            defaults.set("0", forKey: "can_follow_category")
//        }
//        if isChromecastEnable == 1{
//            defaults.set(chromecast_splash_image_url, forKey: "chromecast_splash_image_url")
//        }
//        else{
//            defaults.set("", forKey: "chromecast_splash_image_url")
//        }
//
        if login_avail == 1{
            defaults.set("1", forKey: "isLoginAvail")
        }
        else{
            defaults.set("1", forKey: "isLoginAvail")
        }
        if isOfflineEnable == 1{
            defaults.set("1", forKey: "isOfflineEnable")
        }
        else{
            defaults.set("0", forKey: "isOfflineEnable")
        }

    }
    
    

    
    

    
    /// makeThumbnailFromText : thumb nail from text
    ///
    /// - Parameter text: String
    /// - Returns: Uiimage
    func makeThumbnailFromText(_ text: String) -> UIImage {
        // some variables that control the size of the image we create, what font to use, etc.
        
        struct LineOfText {
            var string: String
            var size: CGSize
        }
        
        let imageSize = CGSize(width: 80, height: 80)
        let fontSize: CGFloat = 13.0
        let fontName = "OpenSans"
        let font = UIFont(name: fontName, size: fontSize)!
        let lineSpacing = fontSize * 1.2
        
        // set up the context and the font
        
        UIGraphicsBeginImageContextWithOptions(imageSize, false, 0)
        let attributes = [NSAttributedString.Key.font: font]
        
        // some variables we use for figuring out the words in the string and how to arrange them on lines of text
        
        let words = text.components(separatedBy: " ")
        var lines = [LineOfText]()
        var lineThusFar: LineOfText?
        
        // let's figure out the lines by examining the size of the rendered text and seeing whether it fits or not and
        // figure out where we should break our lines (as well as using that to figure out how to center the text)
        
        for word in words {
            let currentLine = lineThusFar?.string == nil ? word : "\(lineThusFar!.string) \(word)"
            let size = currentLine.size(withAttributes: attributes)
            if size.width > imageSize.width && lineThusFar != nil {
                lines.append(lineThusFar!)
                lineThusFar = LineOfText(string: word, size: word.size(withAttributes: attributes))
            } else {
                lineThusFar = LineOfText(string: currentLine, size: size)
            }
        }
        if lineThusFar != nil { lines.append(lineThusFar!) }
        
        // now write the lines of text we figured out above
        
        let totalSize = CGFloat(lines.count - 1) * lineSpacing + fontSize
        let topMargin = (imageSize.height - totalSize) / 2.0
        
        for (index, line) in lines.enumerated() {
            let x = (imageSize.width - line.size.width) / 2.0
            let y = topMargin + CGFloat(index) * lineSpacing
            line.string.draw(at: CGPoint(x: x, y: y), withAttributes: attributes)
        }
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image!
    }
    override func canAutoRotate() -> Bool {
        return false
    }
    func retrycalled(){
        if self.isInternetAvailable == true
        {
            print("Internet connection OK")
            
            
            let rect = CGRect(
                origin: CGPoint(x: 0, y: 0),
                size: CGSize(width: 60,height: 60)
            )
            activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
            activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
            
            if isRetryButtonPressed == false {
                
            }
            else {
                self.initialAPICalls()
                self.view.addSubview(self.activityIndicator)
                self.activityIndicator.startAnimating()
                self.isRetryButtonPressed = false
            }
            /// Commenting now to prevent multiple calling , need to uncomment
            //self.checkForlogin()
//            let op2 = BlockOperation {
//                self.callAPIForMobileVD()
//            }
//            if self.appD?.isVdPass == false{
//                       callAPIForMobileVD()
//                }
       //  apiQueue.addOperation(op2)
//            let op1 = BlockOperation {
//
//                self.callForCountry()
//            }
//            apiQueue.addOperation(op1)
            
//            let opX = BlockOperation {
//                self.checkForlogin()
//            }
//            let op6 = BlockOperation {
//                self.getnoofunreadNotification()
//            }
           // self.apiQueue.addOperation(opX)
           // self.apiQueue.addOperation(op6)
            
            self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
            
        }
        else {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    // retry outlet
    @IBAction func retryButton(_ sender: AnyObject) {
        if self.appD?.isVdPass == false{
            callAPIForMobileVD()
        }
//        else if self.appD?.isrefreshTokenPass == false{
//            callRefreshAuthorisationToken()
//        }
        else{
        isRetryButtonPressed = true
        self.retrycalled()
        }
    }
    
    func getHardcodedMobileVDResponseString() -> String {
        
        let staticJsonString = "{\"code\":200,\"status\":\"Success\",\"message\":\"Successful\",\"data\":{\"theme\":{\"headercolor\":\"#0cb9f2\",\"backgroundcolor\":\"#000000\",\"texticoncolor\":\"#ffffff\",\"descriptioncolor\":\"#999999\",\"buttoncolor\":\"#0cb9f2\"},\"font\":{\"fontid\":\"2\",\"name\":\"\\\"Roboto\\\", sans-serif\"},\"apppages\":[{\"homepage\":{\"childelements\":[{\"widgetid\":\"header\",\"datasrc\":[\"BANNER_DATA\"]},{\"widgetid\":\"banner\",\"datasrc\":[\"BANNER_DATA\"],\"content\":[{\"file_url\":\"https://d250n7duzgh7t2.cloudfront.net/9EpYPGo5qFEgTH0T2r7Hz8F0oJQ13rxz/3D28C83C85544F0D9517DD2E7C7EEDAA/il/00706B7F439647E0BB8452D01E229F57/New-Project_1555493458_1600x900-1612181310613.png\",\"file_name\":\"\",\"file_uuid\":\"defult\"},{\"file_url\":\"https://dawkijsu20ml4.cloudfront.net/intranet/er/131770/1617776805_Banner_2.png\",\"file_name\":\"\",\"file_uuid\":\"defult\",\"banner_video\":\"\"},{\"file_url\":\"https://dawkijsu20ml4.cloudfront.net/intranet/er/131770/1617776807_1614610326_Banner-2.png\",\"file_name\":\"\",\"file_uuid\":\"defult\",\"banner_video\":\"\"}]},{\"widgetid\":\"feature_section\"}]}}],\"menu\":{\"mainmenu\":[{\"title\":\"Video\",\"categoryuuid\":\"e6ca3174cd74426da63431351915aee9\",\"setting\":\"\",\"id\":\"904525762\"},{\"title\":\"Songs\",\"categoryuuid\":\"66caaf4e0f1441ed8b336a0b5c14d7a3\",\"setting\":\"\",\"id\":\"1624431393137\"}],\"staticpage\":[{\"iscustom\":\"\",\"title\":\"Static Page\",\"url\":\"\",\"id\":\"800012576\"},{\"iscustom\":\"\",\"title\":\"contacts\",\"url\":\"https://youtube.com\",\"id\":\"1626344801713\"}]}}}"

        return staticJsonString
    }

    func callAPIForMobileVD() {
                
        ApiGateway.shared.getVDData() { _,_,_ in
            DispatchQueue.main.async {
                //switch result {
                //case .success(var output, let response):
                    
                    /////////////////////////////////////////////////////////////////////////////////////////////JSON Response/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
                    let staticJsonString = "{\"code\":200,\"status\":\"Success\",\"message\":\"Successful\",\"data\":{\"theme\":{\"headercolor\":\"#0cb9f2\",\"backgroundcolor\":\"#000000\",\"texticoncolor\":\"#ffffff\",\"descriptioncolor\":\"#999999\",\"buttoncolor\":\"#0cb9f2\"},\"font\":{\"fontid\":\"2\",\"name\":\"\\\"Roboto\\\", sans-serif\"},\"apppages\":[{\"homepage\":{\"childelements\":[{\"widgetid\":\"header\",\"datasrc\":[\"BANNER_DATA\"]},{\"widgetid\":\"banner\",\"datasrc\":[\"BANNER_DATA\"],\"content\":[{\"file_url\":\"https://d250n7duzgh7t2.cloudfront.net/9EpYPGo5qFEgTH0T2r7Hz8F0oJQ13rxz/3D28C83C85544F0D9517DD2E7C7EEDAA/il/00706B7F439647E0BB8452D01E229F57/New-Project_1555493458_1600x900-1612181310613.png\",\"file_name\":\"\",\"file_uuid\":\"defult\"},{\"file_url\":\"https://dawkijsu20ml4.cloudfront.net/intranet/er/131770/1617776805_Banner_2.png\",\"file_name\":\"\",\"file_uuid\":\"defult\",\"banner_video\":\"\"},{\"file_url\":\"https://dawkijsu20ml4.cloudfront.net/intranet/er/131770/1617776807_1614610326_Banner-2.png\",\"file_name\":\"\",\"file_uuid\":\"defult\",\"banner_video\":\"\"}]},{\"widgetid\":\"feature_section\"}]}}],\"menu\":{\"mainmenu\":[{\"title\":\"Video\",\"categoryuuid\":\"e6ca3174cd74426da63431351915aee9\",\"setting\":\"\",\"id\":\"904525762\"},{\"title\":\"Songs\",\"categoryuuid\":\"66caaf4e0f1441ed8b336a0b5c14d7a3\",\"setting\":\"\",\"id\":\"1624431393137\"}],\"staticpage\":[{\"iscustom\":\"\",\"title\":\"Static Page\",\"url\":\"\",\"id\":\"800012576\"},{\"iscustom\":\"\",\"title\":\"contacts\",\"url\":\"https://youtube.com\",\"id\":\"1626344801713\"}]}}}"
          
                       if let data = staticJsonString.data(using: .utf8) {
                           do {
                               let json = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? NSDictionary//[String:Any]
                               let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
                               let decoder = JSONDecoder()
                               let parseModel = try decoder.decode(Muvi6APISDK.VDOutputResponse.self, from: data)
                               let output: VDOutputModel = parseModel.data!
                               print("output:", output)
                               
                               VDColor.standard.buttonColor = output.theme?.buttoncolor!
                               VDColor.standard.descriptionTextColor = output.theme?.descriptioncolor!
                               VDColor.standard.navigationBarColor = output.theme?.headercolor ?? "456789"
//                               VDColor.standard.navBarButtonItemColor = output.theme?.texticoncolor ?? "ff00ff"
                               VDColor.standard.navigationBarColor = output.theme?.headercolor!
//                               VDColor.standard.navBarButtonItemColor = output.theme?.texticoncolor!
                               VDColor.standard.placeHolderColor = output.theme?.backgroundcolor!
                               VDColor.standard.appBackgroundColor = output.theme?.backgroundcolor!
                               VDColor.standard.textColor = output.theme?.texticoncolor ?? "ff00ff"
                               
                               self.appD?.setVDColorTheme()
                               self.appD?.isVdPass = true
                               //// Font
                               VDFont.shared.setVDFontWith(fontId: output.font?.fontid ?? "", name: output.font?.name ?? "")
                               
                               /// Menu
                               if let menu = output.menu {
                                   self.appD?.manipulateVDForMenu(menu: menu)
                               }
                               
                               /// Banner
                               self.appD?.parseVDForPages(json: json?.value(forKey: "data") as? NSDictionary ?? [:])
                               //self.callRefreshAuthorisationToken()
                               let op2 = BlockOperation {
                                   self.levelConfig()
                               }
                               self.apiQueue.addOperation(op2)
                               
                               let op3 = BlockOperation {
                                   self.privacyPolicy()
                               }
                               self.apiQueue.addOperation(op3)
                               
                           } catch {
                               print("vdAPIDataTask: Something went wrong")
                           }
                       }
                    
                    
                /*
                switch result {
                case .success(var output, let response, let apppagesData):
                    
//                    if let data = self.getHardcodedMobileVDResponseString().data(using: .utf8) {
//                        do {
//                            let json = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? NSDictionary//[String:Any]
//                            let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
//                            let decoder = JSONDecoder()
//                            let parseModel = try decoder.decode(Muvi6APISDK.VDOutputResponse.self, from: data)
//                            let output: VDOutputModel = parseModel.data!
//                            print("output:", output)
                            
                            VDColor.standard.buttonColor = output.theme?.buttoncolor!
                            VDColor.standard.descriptionTextColor = output.theme?.descriptioncolor!
                            VDColor.standard.navigationBarColor = output.theme?.headercolor ?? "0cb9f2"
                            VDColor.standard.navBarButtonItemColor = output.theme?.texticoncolor ?? "ff00ff"
                            VDColor.standard.navigationBarColor = output.theme?.headercolor!
                            VDColor.standard.navBarButtonItemColor = output.theme?.texticoncolor!
                            VDColor.standard.contentBackgroundColor = output.theme?.backgroundcolor!
                            VDColor.standard.appBackgroundColor = output.theme?.backgroundcolor!
                            VDColor.standard.textColor = output.theme?.texticoncolor ?? "ff00ff"
                            VDColor.standard.textColor = output.theme?.texticoncolor!
                            
                    UserDefaults.standard.set(VDColor.standard.navigationBarColor, forKey: "navigationBarColor")
                    UserDefaults.standard.set(VDColor.standard.buttonColor, forKey: "buttonColor")
                    UserDefaults.standard.set(VDColor.standard.descriptionTextColor, forKey: "descriptionTextColor")
                    UserDefaults.standard.set(VDColor.standard.appBackgroundColor, forKey: "appBackgroundColor")
                    UserDefaults.standard.set(VDColor.standard.textColor, forKey: "textColor")
                    UserDefaults.standard.synchronize()
                    
                            self.appD?.setupNavigationBarColor()
                            self.appD?.isVdPass = true
                            //// Font
//                            VDFont.shared.setVDFontWith(fontId: output.font?.fontid ?? "", name: output.font?.name ?? "")
                            Utility.setVDFont(fontId: output.font?.fontid ?? "2")
                            
                            /// Menu
                            if let menu = output.menu {
                                self.appD?.manipulateVDForMenu(menu: menu)
                            }
                            
                            /// Banner
                            self.appD?.parseVDForPages(json: apppagesData /*json?.value(forKey: "data") as? NSDictionary*/ ?? [:])
                            
                            //self.callRefreshAuthorisationToken()
                            let op2 = BlockOperation {
                                self.levelConfig()
                            }
                            self.apiQueue.addOperation(op2)
                            
                            let op3 = BlockOperation {
                                self.privacyPolicy()
                            }
                            self.apiQueue.addOperation(op3)
                            
//                        } catch {
//                            print("vdAPIDataTask: Something went wrong")
//                        }
//                    }
                                       
                case .failure(let error):
                    self.appD?.isVdPass = false
                    print("vd error :::: \(error.errorDescription)")
                    self.imageInsideView.isHidden = true
                    self.retryButton.isHidden = true
                    self.myLabel.isHidden = true

                    if self.noInternetView != nil{
                        self.openDownloadsIfNoInternet()
                    }

                    self.retryButton.titleLabel?.font = UIFont.btnTitleLabel()

                    self.retryButton.setTitleColor(UIColor.buttonColor(), for: .normal)


                    if let con = UserDefaults.standard.string(forKey: "try_again")
                    {
                        self.retryButton.setTitle(con, for: .normal)
                    }
                    else{
                        self.retryButton.setTitle("Retry", for: .normal)
                    }
                    break

                }*/
            }
        }
    }
    
}

extension IntentnetViewControllert: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
                self.isRetryButtonPressed = true
            }
            self.retrycalled()
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.isConnected = isInternetAvailable
    }
    
    
}
