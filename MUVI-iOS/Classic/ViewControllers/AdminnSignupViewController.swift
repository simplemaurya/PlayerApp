//
//  AdminnSignupViewController.swift
//  iOn Sport
//
//  Created by MUVI on 24/03/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import FirebaseInstanceID
import FirebaseMessaging
import Alamofire
import MediaPlayer
import Muvi6APISDK

class AdminnSignupViewController: UIViewController,UITextFieldDelegate,NVActivityIndicatorViewable
{
    
    
    @IBOutlet weak var pass_view: UIView!
    @IBOutlet weak var email_view: UIView!
    @IBOutlet weak var siggggggnup: UIButton!
    @IBOutlet weak var forgotPassword: UIButton!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var password: UITextField!
    @IBOutlet weak var backImage: UIImageView!
    var activityIndicator :NVActivityIndicatorView!
    var video_URL:String!
    var nameWithTitle:String!
    var isPPV:Bool!
    var content_types_id:String!
    var permalink:String!
    var muvi_uniq_id:String!
    var movie_stream_Id:String!
    var poster:String!
    var censorRationg:String!
    var season_id:String!
    var isADV:Bool!
    var freecontent:Int!
    var isRetryButtonPressed = false
    let apiQueue = OperationQueue()
    var name:String!
    var genre:String!
    var date:String!
    var story:String!
    var duration:String!
    var fromdel:String!
    let ipArray = ["111.93.166.194", "111.93.165.17", "111.93.165.18", "111.93.165.19", "111.93.165.20", "111.93.165.22", "182.74.0.134" ]
    var objectC = Controller()
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var appD = UIApplication.shared.delegate as? AppDelegate
    var mainArray = [NSArray]()
    var timer:Timer?
    var token: String = ""
    var isTokenSend:Bool = false
    var mainPageComing:String!
    var lang = ""
    var alertUtility = AlertUtility()
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    // connection check
    var isConnected:Bool = false
    //    override func canAutoRotate() -> Bool {
    //        return false
    //    }
    //Now
    var window: UIWindow!
    var UpdateLinkUrl = ""
    var currentVersion = ""
    var new_version_available = ""
    var new_version_available_update_latest_version = ""
    var update = ""
    var later  = ""
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        
        return .lightContent
    }
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        Utility.shared.setBaseUrl { baseurl in
            print("************BASE URL for onyx -> \(baseurl)************")
            Utility.shared.baseUrl = baseurl
            ApiGateway.shared.setBaseURL(url: baseurl)
        }
        
        self.window = UIWindow(frame: UIScreen.main.bounds)
        self.window.backgroundColor = UIColor.white
        self.view.backgroundColor = UIColor.black
        self.view.window?.backgroundColor = UIColor.white
        //=====
        if UIDevice.current.userInterfaceIdiom == .pad {
            
            // let yourImage: UIImage = UIImage(named: "ipad.png") ?? UIImage(named: "logbackImage")
            self.backImage.image = UIImage(named: "ipad.png") ?? UIImage(named: "logbackImage")
            
        }
        else if (Device.IS_IPHONE_X){
            self.backImage.image = UIImage(named: "iphoneX.png") ?? UIImage(named: "logbakiphone")
        }
        else{
            if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 {
                self.backImage.image = UIImage(named: "iPhone6.png") ?? UIImage(named: "logbakiphone")
            }
            else if UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus {
                self.backImage.image = UIImage(named: "iPhone6Plus.png") ?? UIImage(named: "logbakiphone")
            }
            else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
            {
                self.backImage.image = UIImage(named: "568h@2x.png") ?? UIImage(named: "logbakiphone")
            }
            else{
                self.backImage.image = UIImage(named: "iPhone6Plus.png") ?? UIImage(named: "logbakiphone")
            }
            
            
        }
        //====
        // self.backImage.image = UIImage(named: "")
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        self.navigationController?.navigationBar.barTintColor = .white
        //self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.isNavigationBarHidden = true
        
        
        self.navigationItem.title = "LogIn"
        self.password.delegate = self
        self.email.delegate = self
        self.email.keyboardType = .emailAddress
        
        email_view.backgroundColor = UIColor.gray
        pass_view.backgroundColor = UIColor.gray
        
        
        email.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
        password.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
        
        //_ = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 50,height: 50)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        //activityIndicator.description = ""
        self.view.addSubview(activityIndicator)
        
        self.view.window?.backgroundColor = UIColor.black
        let gesture = UITapGestureRecognizer(target: self, action: #selector(AdminnSignupViewController.dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        
        let defaultsLang = UserDefaults.standard
        if defaultsLang.string(forKey: "text_email") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let lg = defaultsLang.string(forKey: "text_email")!
            print("lg:\(lg)")
            email.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
            
            print("email placeholder comming here")
            
        }
        else{
            print("coiming to else part login")
            
            email.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
            
        }
        
        if defaultsLang.string(forKey: "text_password") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let pw = defaultsLang.string(forKey: "text_password")!
            password.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
            
        }
        else{
            
            password.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
        }
        
        
        if let c = defaultsLang.string(forKey:"login") {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            print("loginbutton comming here ")
            print(c)
            self.signInButton.setTitle(defaultsLang.string(forKey: "login")!, for: .normal)
            // self.signupButton.setTitle("लेखन", forState: .Normal)
            // self.signupButton.setTitle("लेखन", forState: .Normal)
            
        }
        else{
            print("loginbutton comming here else")
            self.signInButton.setTitle("Login", for: .normal)
        }
        
        self.signInButton.layer.cornerRadius = self.appd.radius
        self.signInButton.clipsToBounds = true
        
        
        
        if defaultsLang.string(forKey:"btn_register") != nil {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.siggggggnup.setTitle(defaultsLang.string(forKey:"btn_register")!, for: .normal)
            
        }
        else{
            print("sign_in text comming here else")
            
            self.siggggggnup.setTitle("Register", for: .normal)
        }
        
        createOfflineDirectories()
        clearEndUserData()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if Reachability.isConnectedToNetwork() == true {
            self.appUpdateAvailable()
        }
        self.view.bindToKeyboard()
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.view.removeKeyboard()
    }
    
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
                        }else{
                            for index:Int in 0  ..< results.count {
                                
                                let json = results[index] as? NSDictionary ?? NSDictionary()
                                let version = json["version"] as? String ?? ""
                                UpdateLinkUrl = json["trackViewUrl"] as? String ?? ""
                                //trackViewUrl
                                currentVersion = infoDictionary["CFBundleShortVersionString"] as? String ?? ""
                                if version > self.currentVersion {
                                    self.popupUpdateDialogue()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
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
    
    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool // called when 'return' key pressed. return NO to ignore.
    {
        textField.resignFirstResponder()
        return true;
    }
    
    /// This method is to create the offline folders for videos, images and subtitles separately.
    fileprivate func createOfflineDirectories(){
        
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
    
    fileprivate func clearEndUserData(){
        AudioPlayerManager.shared.stop(clearQueue: true)
        self.appD?.currentQueue.removeAll()
        AudioPlayerManager.shared.stop()
        AudioPlayerManager.shared.pause()
        CurrentDownloadEntity.deleteAll()
        ContentDetailsEntity.deleteAll()
        UserDefaults.standard.removeObject(forKey: "Keylogin")
        AudioPlayerManager.shared.stop(clearQueue: true)
        
        UserDefaults.standard.removeObject(forKey: "Keylogin")
        UserDefaults.standard.removeObject(forKey: "id")
        UserDefaults.standard.removeObject(forKey: "registeredemail")
        UserDefaults.standard.removeObject(forKey: "subscribed")
        UserDefaults.standard.removeObject(forKey: "loginDate")
        UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
        UserDefaults.standard.removeObject(forKey: "AuthToken_onyx")
        UserDefaults.standard.removeObject(forKey: "getAuthToken_onyx")
        UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
        Storage.clear(.caches)
        MuviPIPVideoPlayer.shared.destroy()
        UIApplication.shared.endReceivingRemoteControlEvents()
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [:]
        self.appD?.subscriptionPlans.removeAll()
        self.appD?.subscribedPPVPlans.removeAll()
        self.appD?.unsubscribedPPVPlans.removeAll()
        UserDefaults.standard.synchronize()
        NSLog("Removed Key")
    }
    @IBAction func signIn(_ sender: UIButton)
    {
        
        let defaultsLang = UserDefaults.standard
        
        
        let bt : UIButton = (sender as UIButton)
        
        
        
        
        if email.text!.isEmpty  {
            shakeView(email)
            if defaultsLang.string(forKey: "text_email") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "text_email")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            else{
                self.view.makeToast(message: "Enter your email",
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            
            return
        }
        if password.text!.isEmpty  {
            shakeView(password)
            if defaultsLang.string(forKey: "text_password") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "text_password")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
            }
            else{
                self.view.makeToast(message: "Password is required.",
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
            }
            
            return
        }
        else
        {
            self.email.resignFirstResponder()
            self.password.resignFirstResponder()
            
            if self.validateEmail(email.text!){
                
                if Reachability.isConnectedToNetwork() == true {
                    
                    if self.appD?.isStartAnimating == false {
                        self.componentHidden(status: true)
                        startAnimating(CGSize(width: 50, height:50), message: "Building \n your app",type: .circleStrokeSpin, color: UIColor.buttonColor())
                    }
                    else {
                        self.view.addSubview(activityIndicator)
                        self.activityIndicator.startAnimating()
                        self.componentHidden(status: false)
                    }
                    
                    
                    self.getUserLogin(["email":email.text ?? "",
                                       "password":password.text ?? "",
                                       "access": "ROLE_ENDUSER",
                                       "product_key" : Utility.shared.productKey], url: "\(BaseURL.production.rawValue)user-login") { (succeeded: Bool, msg: String) -> () in
                        
                        
                        
                        DispatchQueue.main.async(execute: { [self] in
                            
                            
                            if(!succeeded){
                                self.activityIndicator.stopAnimating()
                                self.stopAnimating()
                                self.shakeView(self.email)
                                self.shakeView(self.password)
                                self.componentHidden(status: false)
                                if defaultsLang.string(forKey: "email_password_invalid") != nil {
                                    
                                    //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                                    
                                    let lg = defaultsLang.string(forKey: "email_password_invalid")!
                                    print("lg:\(lg)")
                                    
                                    self.view.makeToast(message: lg,
                                                        backgroundColor: nil,
                                                        messageColor: UIColor.red)
                                }
                                else{
                                    self.view.makeToast(message: "Email or Password is invalid!",
                                                        backgroundColor: nil,
                                                        messageColor: UIColor.red)
                                }
                                
                            }
                            else
                            {
                                UserDefaults.standard.set(true, forKey: "isGetStarted")
                                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
                                let viewController : PhoenixSplashScreenViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_SPLASH_SCREENVIEW_CONTROLLER) as! PhoenixSplashScreenViewController
                                self.window = UIWindow(frame: UIScreen.main.bounds)
                                self.window.backgroundColor = UIColor.black
                                self.window.rootViewController = viewController
                                self.window.makeKeyAndVisible()
                                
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
                
                
            }
            else
            {
                shakeView(email)
                //JLToast.makeText("Email is not valid.", duration: 1).show()
                self.view.makeToast(message:"Oops! Invalid Email",
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
            }
        }
    }
    func componentHidden(status: Bool = true){
        self.email.isHidden = status
        self.email_view.isHidden = status
        self.password.isHidden = status
        self.pass_view.isHidden = status
        self.signInButton.isHidden = status
    }
    func setUpApiCall()
    {
        
        if Reachability.isConnectedToNetwork() == true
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
                //self.view.addSubview(activityIndicator)
                //self.activityIndicator.startAnimating()
            }
            let op1 = BlockOperation {
                self.callForCountry()
            }
            apiQueue.addOperation(op1)
            
            let opX = BlockOperation {
                self.checkForlogin()
            }
            let op6 = BlockOperation {
                self.getnoofunreadNotification()
            }
            self.apiQueue.addOperation(opX)
            self.apiQueue.addOperation(op6)
            
            self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
    }
    func shakeView(_ sender:UITextField){
        let shake:CABasicAnimation = CABasicAnimation(keyPath: "position")
        shake.duration = 0.1
        shake.repeatCount = 2
        shake.autoreverses = true
        
        let from_point:CGPoint = CGPoint(x: sender.center.x - 5, y: sender.center.y)
        let from_value:NSValue = NSValue(cgPoint: from_point)
        
        let to_point:CGPoint = CGPoint(x: sender.center.x + 5, y: sender.center.y)
        let to_value:NSValue = NSValue(cgPoint: to_point)
        
        shake.fromValue = from_value
        shake.toValue = to_value
        sender.layer.add(shake, forKey: "position")
    }
    
    func validateEmail(_ enteredEmail:String) -> Bool
    {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        return emailPredicate.evaluate(with: enteredEmail)
    }
    
    func getUserLogin(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        guard let httpBody = try? JSONSerialization.data(withJSONObject: params, options: []) else {
            return
        }
        request.httpBody = httpBody
        //request.setValue(postLength as String, forHTTPHeaderField: "Content-Length")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard data != nil else {
                postCompleted(false, error?.localizedDescription ?? "")
                return
            }
            
            do {
                let json =  try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary ?? NSDictionary()
                print(json)
                let code = (json["code"] as? Int ?? 0)
                if code == 200 {
                    let response = json["response"] as? NSDictionary ?? NSDictionary()
                    UserDefaults.standard.set(response["refresh_token"] as? String ?? "", forKey: "refreshToken")
                    UserDefaults.standard.set(response["refresh_token"] as? String ?? "", forKey: "adminRefreshToken")
                    UserDefaults.standard.set(response["access_token"] as? String ?? "", forKey: "jwtToken")
                    let responseData = json["data"] as? NSDictionary ?? NSDictionary()
                    if responseData["email"] != nil {
                      UserDefaults.standard.setValue(responseData["email"], forKey: "store_email")
                    }
                    UserDefaults.standard.synchronize()
                    postCompleted(true, json["message"] as? String ?? "")
                }else{
                    postCompleted(false, json["message"] as? String ?? "")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == email{
            email_view.backgroundColor = UIColor.buttonColor()
        }else{
            email_view.backgroundColor = UIColor.gray
        }
        
        if textField == password{
            pass_view.backgroundColor = UIColor.buttonColor()
        }else{
            pass_view.backgroundColor = UIColor.gray
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        let border = CALayer()
        let width = CGFloat(1.0)
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        border.borderColor = UIColor.darkGray.cgColor
        
        if textField == email{
            email_view.backgroundColor = UIColor.gray
        }else if textField == password{
            pass_view.backgroundColor = UIColor.gray
        }
        
    }
    
    //MARK: - getAPPHomeFeature
    
    func callForCountry()
    {
        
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
                    
                    //                    NSLog("After data received from country")
                    //                    if let c = UserDefaults.standard.object(forKey: "internetSpeedCheckStatus"){
                    //                        self.switchToDataTab()
                    //
                    //                    }
                    //                    else
                    //                    {
                    //                        let op2 = BlockOperation {
                    //                            self.callforImageDownload()
                    //                        }
                    //                        self.apiQueue.addOperation(op2)
                    //                    }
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
                            let op3 = BlockOperation {
                                self.language()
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
                        let op4 = BlockOperation {
                            self.checkForCountryRestriction()
                        }
                        self.apiQueue.addOperation(op4)
                    }
                    self.navigationController?.navigationBar.isHidden = false
                }
            })
        }
    }
    func checkForCountryRestriction()
    {
        let defaults = UserDefaults.standard
        self.objectC.postrestrictForCountry(params: ["authToken": self.appD!.authToken], url: (self.appD?.appBaseUrl)! + "checkGeoBlock") { (succeeded: Bool, msg: String) -> () in
            // let alert = UIAlertView(title: "Success!", message: msg, delegate: nil, cancelButtonTitle: "Okay.")
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                    
                    if msg == "failure"
                    {
                        //  self.myLabel.text = "Sorry, This app is no longer active."
                        //Thanks for visiting Plusnights. The trial has now ended, but keep your eyes peeled for more information coming later this year. Thanks, and we hope you enjoyed your film!
                        
                        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                        print(targetName)
                        
                        var msg = ""
                        if let con = UserDefaults.standard.string(forKey: "app_expired")
                        {
                            msg = con
                        }
                        else
                        {
                            msg = "Sorry, This app is no longer active."
                        }
                        
                        let alert = UIAlertController(title: "", message: msg, preferredStyle: .alert)
                        
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        alert.addAction(UIAlertAction(title: "CANCEL", style: .cancel, handler: nil))
                        
                        self.present(alert, animated: true)
                        
                        
                    }
                    else
                    {
                        var msg = ""
                        
                        if let con = UserDefaults.standard.string(forKey: "geo_blocked_alert")
                        {
                            msg = con
                        }
                        else
                        {
                            msg = "Sorry, this app is not available in your country."
                        }
                        let alert = UIAlertController(title: "", message: msg, preferredStyle: .alert)
                        
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        alert.addAction(UIAlertAction(title: "CANCEL", style: .cancel, handler: nil))
                        
                        self.present(alert, animated: true)
                    }
                    
                    
                    
                    
                }
                else
                {
                    
                    
                    if(msg == "Data Received"){
                        let date = NSDate()
                        
                        var formatter: DateFormatter = DateFormatter()
                        formatter.dateFormat = "MM-dd-yyyy"
                        //defaults.setObject(formatter.stringFromDate(date), forKey: "loginDate")
                        
                        
                        defaults.set("active", forKey: "countryRestrictionTest")
                        defaults.set(formatter.string(from: date as Date), forKey: "countryRestrictionTestDate")
                        defaults.set(self.appD?.country, forKey: "countryRestrictionValue")
                        
                        defaults.synchronize()
                        
                        NSLog("After data received from country")
                        if let c = UserDefaults.standard.object(forKey: "internetSpeedCheckStatus"){
                            self.switchToDataTab()
                            
                        }
                        else
                        {
                            self.callforImageDownload()
                        }
                        
                        
                    }
                    else
                    {
                        
                        let date = NSDate()
                        
                        var formatter: DateFormatter = DateFormatter()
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
                        
                        NSLog("After data received from country")
                        if let c = UserDefaults.standard.object(forKey: "internetSpeedCheckStatus"){
                            self.switchToDataTab()
                            
                        }
                        else
                        {
                            self.callforImageDownload()
                        }
                    }
                    
                }
                
                
            })
        }
    }
    func checkForlogin() {
        
        
        self.isRegistrationEnabled(params: ["authToken": (self.appD?.authToken)!], url: (self.appD?.appBaseUrl)! + "isRegistrationEnabled/authToken/" + (self.appD?.authToken)!) {
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                }
                else
                {
                    print("Logincheck success")
                }
                
            })
        }
        
        
    }
    /// isRegistrationEnabled : registrartion enable or disable check
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: _succeeded and _msg
    
    func isRegistrationEnabledOffline(data: Data) -> (Bool, String) {
        do {
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            if let parseJSON = json {
                // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                if let success = parseJSON["code"] as? Int {
                    print("Succes: \(success)")
                    
                    let defaults = UserDefaults.standard
                    
                    //ENABLE OR DISABLE API DATA CACHING
                    defaults.set(true, forKey: "APIDataCaching")
                    defaults.set(60 * 60000, forKey: "APIDataCachingExpireTime")
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    
                    if success == 455 || success == 200 {
                        
                        //check if seasonpage enable from cms
                        // is_season_available
                        defaults.set(parseJSON["is_season_available"] as? Int ?? 0, forKey: "is_season_available")
                        defaults.set(true, forKey: "biometric_enabled")
                        //let is_login_required_for_freecontent = 1
                        //rating enable from CMS
                        defaults.set(parseJSON["isRating"] as? Int, forKey: "isRatingEnable")
                        var is_login_required_for_freecontent = parseJSON["is_login_required_for_freecontent"] as? Int ?? 0
                        
                        // is_login_required_for_freecontent from CMS
                        //                        defaults.set(parseJSON["is_login_required_for_freecontent"] as? Int ?? 0, forKey: "is_login_required_for_freecontent")
                        if is_login_required_for_freecontent == 1{
                            defaults.set("1", forKey: "is_login_required_for_freecontent")
                        } else{
                            defaults.set("0", forKey: "is_login_required_for_freecontent")
                        }
                        
                        //favourite enable from CMS
                        // defaults.set(parseJSON["has_favourite"] as? String, forKey: "isFavEnable")
                        
                        
                        //chromecast enable from CMS
                        defaults.set(parseJSON["chromecast"] as? Int, forKey: "isChromecastEnable")
                        
                        
                        //offline enable from CMS
                        //  defaults.set(parseJSON["is_offline"] as? Int, forKey: "isOfflineEnable")
                        
                        
                        print("LoginNOTAvail")
                        let login_avail = parseJSON["is_login"] as? Int ?? 0
                        let lib = parseJSON["isMylibrary"] as? Int
                        
                        let deviceRestrict = parseJSON["isRestrictDevice"] as? Int
                        let streamRestrict = parseJSON["is_streaming_restriction"] as? Int
                        let watch_history = parseJSON["watch_history"] as? Int
                        let resume_watch_status = parseJSON["resume_watch_status"] as? Int ?? 1
                        let resume_watch_last_seen_status = parseJSON["resume_watch_last_seen_status"] as? Int ?? 0
                        let is_autoplay_enabled = parseJSON["is_autoplay_enabled"] as? Int
                        let playout = parseJSON["playout"] as? Int
                        let favourite = parseJSON["has_favourite"] as? Int
                        let isOfflineEnable = parseJSON["is_offline"] as? Int
                        
                        let fb_dic = parseJSON["facebook"] as? NSDictionary
                        let google_dic = parseJSON["google"] as? NSDictionary
                        
                        let fb_status = fb_dic!["status"] as? Int
                        let google_status = google_dic!["status"] as? Int
                        let isChromecastEnable = parseJSON["chromecast"] as? Int
                        let chromecast_splash_image_url = parseJSON["chromecast_splash_image_url"] as? String
                        
                        
                        
                        //is_ugc_enabled
                        
                        let is_ugc_enabled = parseJSON["is_ugc_enabled"] as? Int
                        
                        //is_a_guestuser
                        let is_a_guestuser = parseJSON["is_a_guestuser"] as? Int ?? 0
                        defaults.set(is_a_guestuser, forKey: "is_a_guestuser")
                        
                        self.appD?.posterWidth = parseJSON["vertical_poster_width"] as? Int ?? 0
                        
                        self.appD?.posterHeight = parseJSON["vertical_poster_height"] as? Int ?? 0
                        
                        self.appD?.bannerWidth = parseJSON["banner_width"] as? Int ?? 0
                        
                        self.appD?.bannerHeight = parseJSON["banner_height"] as? Int ?? 0
                        
                        // will be removed later
                        
                        var signUpStep = 0
                        //1-srtep/2-step
                        if login_avail == 1{
                            signUpStep = parseJSON["signup_step"] as? Int ?? 1
                            if signUpStep == 1{
                                if targetName == "The ON! Channel"{
                                    let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
                                    defaults.set(String(val), forKey: "payment_intigration_phase")
                                    defaults.set("1", forKey: "signup_step")
                                }else{
                                    let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
                                    defaults.set(String(val), forKey: "payment_intigration_phase")
                                    defaults.set("1", forKey: "signup_step")
                                }
                                
                            }
                            else if signUpStep == 2 || signUpStep == 0 {
                                let val = parseJSON["payment_intigration_phase"] as? Int ?? 1 //1
                                defaults.set(String(val), forKey: "payment_intigration_phase")
                                defaults.set("2", forKey: "signup_step")
                            }
                            else{
                                // defaults.set("0", forKey: "signup_step")
                                let val = parseJSON["payment_intigration_phase"] as? Int ?? 0
                                defaults.set(String(val), forKey: "payment_intigration_phase")
                                defaults.set("0", forKey: "signup_step")
                            }
                            
                        }
                        
                        else{
                            signUpStep = 0
                            defaults.set("0", forKey: "signup_step")
                        }
                        
                        if is_ugc_enabled == 1 {
                            
                            defaults.set("1", forKey: "is_ugc_enabled")
                            
                        }
                        
                        else{
                            
                            defaults.set("0", forKey: "is_ugc_enabled")
                            
                        }
                        
                        // is_notifiactionEnabled
                        let is_notification_enabled = parseJSON["is_notification_enabled"] as? Int
                        if is_notification_enabled == 1{
                            defaults.set("1", forKey: "is_notification_enabled")
                        }
                        else{
                            defaults.set("0", forKey: "is_notification_enabled")
                        }
                        //plan restricted contents
                        let plan_SpecificContent_Restrict = parseJSON["plan_SpecificContent_Restrict"] as? Int ?? 1
                        if plan_SpecificContent_Restrict == 1{
                            defaults.set("1", forKey: "plan_SpecificContent_Restriction_enabled")
                        }else{
                            defaults.set("0", forKey: "plan_SpecificContent_Restriction_enabled")
                        }
                        
                        // mobile_no_required
                        let mobile_no_required = parseJSON["mobile_no_required"] as? Int
                        defaults.set(mobile_no_required, forKey: "mobile_no_required")
                        
                        // is_playbackspeed_enabled
                        let is_playbackspeed_enabled = parseJSON["is_playbackspeed_enabled"] as? Int
                        defaults.set(is_playbackspeed_enabled, forKey: "is_playbackspeed_enabled")
                        
                        //is_registration_enabled
                        let is_registration_enabled = parseJSON["is_registration_enabled"] as? Int ?? 0
                        
                        if is_registration_enabled == 1{
                            defaults.set("1", forKey: "is_registration_enabled")
                        }
                        else{
                            defaults.set("0", forKey: "is_registration_enabled")
                        }
                        
                        ///is Purchase History Enabled
                        let purchase_History = parseJSON["purchase_history_status"] as? Int ?? 1
                        
                        if purchase_History == 1{
                            defaults.set("1", forKey: "purchase_history_status")
                        }
                        else{
                            defaults.set("0", forKey: "purchase_history_status")
                        }
                        if let con = parseJSON["isPlayList"] as? Int
                        {
                            defaults.setValue(con, forKey: "isPlayList")
                        }else
                        {
                            defaults.setValue("0", forKey: "isPlayList")
                        }
                        
                        if let con = parseJSON["isQueue"] as? Int
                        {
                            defaults.setValue(con, forKey: "isQueue")
                        }else
                        {
                            defaults.setValue("0", forKey: "isQueue")
                        }
                        
                        ///is My Plans Enabled
                        let my_Plans = parseJSON["my_plan_status"] as? Int ?? 1
                        
                        if my_Plans == 1{
                            defaults.set("1", forKey: "my_plan_status")
                        }
                        else{
                            defaults.set("0", forKey: "my_plan_status")
                        }
                        ///is follow enable
                        let isFollow = parseJSON["isFollow"] as? Int ?? 0
                        let can_follow_cast = parseJSON["can_follow_cast"] as? Int ?? 0
                        let can_follow_mpp = parseJSON["can_follow_mpp"] as? Int ?? 0
                        let can_follow_category = parseJSON["can_follow_category"] as? Int ?? 0
                        if isFollow == 1{
                            defaults.set("1", forKey: "isFollow")
                        }
                        else{
                            defaults.set("0", forKey: "isFollow")
                        }
                        if can_follow_cast == 1{
                            defaults.set("1", forKey: "can_follow_cast")
                        }
                        else{
                            defaults.set("0", forKey: "can_follow_cast")
                        }
                        if can_follow_mpp == 1{
                            defaults.set("1", forKey: "can_follow_mpp")
                        }
                        else{
                            defaults.set("0", forKey: "can_follow_mpp")
                        }
                        if can_follow_category == 1{
                            defaults.set("1", forKey: "can_follow_category")
                        }
                        else{
                            defaults.set("0", forKey: "can_follow_category")
                        }
                        if isChromecastEnable == 1{
                            defaults.set(chromecast_splash_image_url, forKey: "chromecast_splash_image_url")
                        }
                        else{
                            defaults.set("", forKey: "chromecast_splash_image_url")
                        }
                        
                        if login_avail == 1{
                            defaults.set("1", forKey: "isLoginAvail")
                        }
                        else{
                            defaults.set("0", forKey: "isLoginAvail")
                        }
                        if isOfflineEnable == 1{
                            defaults.set("1", forKey: "isOfflineEnable")
                        }
                        else{
                            defaults.set("0", forKey: "isOfflineEnable")
                        }
                        
                        if favourite == 1{
                            defaults.set("1", forKey: "isFavEnable")
                        }
                        else{
                            defaults.set("0", forKey: "isFavEnable")
                        }
                        if deviceRestrict == 1{
                            defaults.set("1", forKey: "deviceRestrict")
                        }
                        else{
                            defaults.set("0", forKey: "deviceRestrict")
                        }
                        
                        if lib == 1{
                            defaults.set("1", forKey: "isMyLib")
                        } else{
                            defaults.set("0", forKey: "isMyLib")
                        }
                        if streamRestrict == 1{
                            defaults.set("1", forKey: "isStream")
                        } else{
                            defaults.set("0", forKey: "isStream")
                        }
                        
                        if watch_history == 1{
                            defaults.set("1", forKey: "watch_status")
                        } else{
                            defaults.set("0", forKey: "watch_status")
                        }
                        if resume_watch_status == 1{
                            defaults.set("1", forKey: "resume_watch_status")
                        } else{
                            defaults.set("0", forKey: "resume_watch_status")
                        }
                        if resume_watch_last_seen_status == 1{
                            defaults.set("1", forKey: "resume_watch_last_seen_status")
                        } else{
                            defaults.set("0", forKey: "resume_watch_last_seen_status")
                        }
                        if is_autoplay_enabled == 1{
                            defaults.set(true, forKey: "is_autoplay_enabled")
                        } else{
                            defaults.set(false, forKey: "is_autoplay_enabled")
                        }
                        self.appD?.isAutoPlayEnable = UserDefaults.standard.bool(forKey: "is_autoplay_enabled")
                        if playout == 1{
                            defaults.set("1", forKey: "playout")
                        } else{
                            defaults.set("0", forKey: "playout")
                        }
                        if fb_status == 1{
                            defaults.set("1", forKey: "fb_status")
                        } else{
                            defaults.set("0", forKey: "fb_status")
                        }
                        if google_status == 1{
                            defaults.set("1", forKey: "google_status")
                        } else{
                            defaults.set("0", forKey: "google_status")
                        }
                        
                    }
                    
                    
                    else{
                        return (false, "Error")
                    }
                    
                }
                return (false, "Error")
            }
            else {
                
                return (false, "Error")
            }
        }
        catch {
            return (false, "Error")
        }
    }
    
    
    func isRegistrationEnabled( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        //var request = URLRequest(url:myUrl!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            let dataArray = self.isRegistrationEnabledOffline(data: data)
            if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                Storage.addObject(data, to: .caches, as: "isRegistrationEnabled.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
            }
            postCompleted(dataArray.0, dataArray.1)
        })
        
        task.resume()
        
    }
    func switchToDataTab(){
        let op3 = BlockOperation {
            self.language()
        }
        apiQueue.addOperation(op3)
    }
    //API for Notification (register device)
    @objc func registerFcmDevice() {
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        //self.token = FIRInstanceID.instanceID().token()!
        print("token:\(token)")
        
        
        //////////////////////////////////////
        self.sendFcmToken(params: ["authToken": (appD?.authToken)!,"device_id": deviceID,"device_type":"2","fcm_token":self.token], url: (self.appD?.appBaseUrl)! + "RegisterMyDevice") { (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                // MBProgressHUD.hideAllHUDsForView(self.view, animated: true)
                
                if(!succeeded){
                    
                    print("error in seding")
                    
                }
                else
                {
                    self.timer?.invalidate()
                    
                    print("sucessfully sent")
                }
            })
        }
    }
    func language(){
        print("coming here for lang")
        self.objectC.getLanguageList(params: ["authToken": (self.appD?.authToken)!], url: (self.appD?.appBaseUrl)! + "getLanguageList") {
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
                    // method called for checking whther "isregistration","get section name","get menulist" is enable or not in partcular studio.
                    // code by santanu on june 5,2017
                    let op1 = BlockOperation {
                        self.getLangTranslate()
                    }
                    self.apiQueue.addOperation(op1)
                    
                    // self.getSectionList()
                    
                    //for notification count
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    print(targetName)
                    
                    
                    
                    
                    //self.tableView.reloadData()
                }
                
            })
        }
    }
    func getLangTranslate(){
        DispatchQueue.main.async {
            
            
            _ = UserDefaults.standard
            if let c = UserDefaults.standard.string(forKey: "LangChoose")
            {
                self.lang = c
            }
            if Storage.fileExists("textTranslation\(self.lang)App.json", in: .caches) {
                _ = Storage.retrieve("textTranslation\(self.lang)App.json", from: .caches, as: Data())
                print("calll here\(3)")
                self.getSectionList()
            }
            else {
                self.objectC.langTextPost(params: ["authToken": (self.appD?.authToken)!, "lang_code": (self.lang)], url: (self.appD?.appBaseUrl)! + "textTranslation") {
                    (succeeded: Bool, msg: String) -> () in
                    
                    
                    // Move to the UI thread
                    DispatchQueue.main.async(execute: { () -> Void in
                        // Show the alert
                        if(!succeeded){
                            print("calll here\(1)")
                            self.getSectionList()
                            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
                            {
                                self.alertUtility.showAlertDefault(vc: self, message: con)
                            }else{
                                
                                self.alertUtility.showAlertDefault(vc: self, message: "No Internet Connection.")
                            }
                            
                        }
                        else
                        {
                            print("calll here\(2)")
                            self.getSectionList()
                            
                            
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
    }
    @objc func checkFcmToken(){
        
        
        
        
        //        if let c = FIRInstanceID.instanceID().token(){
        //
        //            self.token = c
        //
        //            if self.isTokenSend == false{
        //
        //                self.timer?.invalidate()
        //                self.isTokenSend = true
        //                self.registerFcmDevice()
        //
        //            }
        //
        //        }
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
    func getnoofunreadNotification(){
        let deviceID = getUniqueDeviceIdentifierAsString()//UIDevice.current.identifierForVendor?.uuidString
        self.noticount(["authToken": (self.appD?.authToken)!,"device_id": deviceID], url: (self.appD?.appBaseUrl)! + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    
                }
                else
                {
                    
                    
                }
                
            })
        }
        
    }
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as? String)!] as? String ?? ""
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
    func testDownloadSpeed(urlx:String) {
        
        
        // let request = NSURLRequest(URL: url,
        //cachePolicy: .ReloadIgnoringLocalCacheData, timeoutInterval: 10.5)
        self.appD?.startTime = NSDate() as Date? as! NSDate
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
            var speed = length/elapsed
            print("Speed: \(length/elapsed) Mb/sec")
            UserDefaults.standard.set(speed, forKey: "InternetSpeed")
            UserDefaults.standard.set("true", forKey: "internetSpeedCheckStatus")
            UserDefaults.standard.synchronize()
            
            
        }
        
        
        task.resume()
        
    }
    var User_id:String!
    
    //new API implementation by DIpya
    func getSectionList(){
        print("lanncerrerr")
        print(self.appD?.lang as Any)
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            self.User_id = UserDefaults.standard.string(forKey: "id")
        }else{
            self.User_id = ""
        }
        
        self.activityIndicator.stopAnimating()
        
        let signup_step = UserDefaults.standard.string(forKey: "signup_step")
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        
        if ( signup_step == "1" && payment_intigration_phase == "0" ) || ( signup_step == "2" && payment_intigration_phase == "0" ){
            
            
            
            if let con = UserDefaults.standard.string(forKey: "Keylogin"){
                
                if UserDefaults.standard.string(forKey: "isFree") == "1" || targetName == "Netgigs"{
                    self.goToHomePage()
                }
                else
                {
                    self.callForProfileContent()
                }
                
                
                
                
            }
            else{
                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                // start from here now
                
                let mainViewController = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                //mainViewController.mainArray = self.mainArray
                let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                mainViewController.mainPageComing = "fromSplash"
                let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                
                // leftViewController. = nvc
                
                let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                slideMenuController.automaticallyAdjustsScrollViewInsets = true
                self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                self.appD?.window?.rootViewController = slideMenuController
                self.appD?.window?.makeKeyAndVisible()
                
            }
            
            
        }
        else if ( signup_step == "1" && payment_intigration_phase == "1" ) || ( signup_step == "2" && payment_intigration_phase == "1" ){
            
            self.goToHomePage()
            
        }
        else{
            self.goToHomePage()
            
        }
    }
    func goToHomePage(){
        
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        // start from here now
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        //mainViewController.mainArray = self.mainArray
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        nvc.navigationBar.barStyle = .black
        // leftViewController. = nvc
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.appD?.window?.rootViewController = slideMenuController
        self.appD?.window?.makeKeyAndVisible()
    }
    
    // Getting profile details
    func callForProfileContent()
    {
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        let id = defaults.string(forKey: "id")
        
        
        if Reachability.isConnectedToNetwork() == true {
            //            self.view.addSubview(activityIndicator)
            //            self.activityIndicator.startAnimating()
            
            self.objectC.isSubscribed(["authToken":  (self.appD?.authToken)!, "email":registeredemail!, "user_id":id!], url: (self.appD?.appBaseUrl)! +  "getProfileDetails") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert
                    
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    //                    self.activityIndicator.stopAnimating()
                    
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
                        slideMenuController.automaticallyAdjustsScrollViewInsets = true
                        self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                        self.appD?.window?.rootViewController = slideMenuController
                        self.appD?.window?.makeKeyAndVisible()
                        
                        //                        self.activityIndicator.stopAnimating()
                        //
                        //                        //  self.playButton()
                        
                        // JLToast.makeText("User data retrieved successfully", duration: 2.5).show()
                        
                        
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
    //title:String, desc:String,code:Int
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription(){
        
        let parameters: Parameters = ["authToken": (self.appD?.authToken)!,"device_type":"3"]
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
                                
                                if(targetName == "Sapphire") {
                                    
                                    let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                                    
                                    let navBar = UINavigationController(rootViewController: destination)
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
                                    slideMenuController.automaticallyAdjustsScrollViewInsets = true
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
                            slideMenuController.automaticallyAdjustsScrollViewInsets = true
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
                        slideMenuController.automaticallyAdjustsScrollViewInsets = true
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
                    slideMenuController.automaticallyAdjustsScrollViewInsets = true
                    self.appD?.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                    self.appD?.window?.rootViewController = slideMenuController
                    self.appD?.window?.makeKeyAndVisible()
                }
                
            }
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
                //self.view.addSubview(activityIndicator)
                //self.activityIndicator.startAnimating()
            }
            
            self.checkForlogin()
            let op1 = BlockOperation {
                self.callForCountry()
            }
            apiQueue.addOperation(op1)
            
            //            let opX = BlockOperation {
            //                self.checkForlogin()
            //            }
            let op6 = BlockOperation {
                self.getnoofunreadNotification()
            }
            
            self.apiQueue.addOperation(op6)
            
            self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
            
        }
        else {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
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
        
        //        if let refreshedToken = FIRInstanceID.instanceID().token() {
        //            print("InstanceID token: \(refreshedToken)")
        //            self.token = String(refreshedToken)
        //        }
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        request.setValue(self.appD?.authToken, forHTTPHeaderField: "authToken")
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.setValue("2", forHTTPHeaderField: "device_type")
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
    
}
extension AdminnSignupViewController: NoInternetConnectionViewDelegate{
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
