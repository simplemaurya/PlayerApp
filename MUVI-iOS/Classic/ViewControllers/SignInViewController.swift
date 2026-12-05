//
//  SignInViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 09/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
//import ASToast
//import NVActivityIndicatorView
import FBSDKLoginKit
import FBSDKCoreKit
import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import Alamofire
import Muvi6APISDK
var x: Int?

protocol AfterLoginProtocol {
    func setAfterLoginPlay(valueSent: String)
}


class SignInViewController: UIViewController,UITextFieldDelegate
{
    
    //Constraints
    //    @IBOutlet weak var distancefromGoogleToAlready: NSLayoutConstraint!
    //    @IBOutlet weak var distanceFromFBToAlready: NSLayoutConstraint!
    //    @IBOutlet weak var distanceFromForgotPasswordToAlready: NSLayoutConstraint!
    
    
    var delegateLogin:AfterLoginProtocol?
    @IBOutlet weak var viewLum: UIView!
    @IBOutlet weak var lumiereLogo: UIImageView!
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    @IBOutlet weak var googlePlus: UIButton!
    @IBOutlet weak var appLogo: UIImageView!
    @IBOutlet weak var newuser: UILabel!
    @IBOutlet weak var forgotPassword: UIButton!
    @IBOutlet weak var sign_Up: UIButton!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var password: UITextField!
    @IBOutlet weak var guestLoginButton: UIButton!
    
    var activityIndicator :NVActivityIndicatorView!
    let loginManager = LoginManager()
    var video_URL:String!
    var nameWithTitle:String!
    var isPPV:Bool!
    var libComming:String! = "NO"
    var token: String = ""
    var content_types_id:String!
    var permalink:String!
    var muvi_uniq_id:String!
    var movie_stream_Id:String!
    var poster:String!
    var censorRationg:String!
    var season_id:String!
    var isADV:Bool!
    var freecontent:Int!
    
    var name:String!
    var genre:String!
    var date:String!
    var story:String!
    var duration:String!
    var isFree = "0"
    //passing value
    var reviewComing:String = ""
    
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var mainPageComing = ""
    
    var controller = Muvi6ApiController()
    var objectC = Controller()
    // timer
    var timer:Timer?
    var isTokenSend:Bool = false
    var destination = ""
    
    
    //Now
    
    var window: UIWindow!
    
    var fb_userid:String!
    var fb_Name:String!
    var fb_email:String!
    
    var getEmail: String = ""
    var getPwd: String = ""
    
    var deviceMsg: String = ""
    
    var rating:String!
    var review:String!
    var showrating:Int!
    
    
    @IBOutlet weak var buttonClose: UIButton!
    @IBOutlet weak var orView: UIStackView!
    
    @IBOutlet weak var orRightView: UIView!
    @IBOutlet weak var orLeftView: UIView!
    @IBOutlet weak var labelOr: UILabel!
    @IBOutlet weak var orViewAndSocialButtonView: UIStackView!
    
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    var alertUtility = AlertUtility()
    /// getFBUserData : function for getting FB data
    /// - Returns: Void
    func getFBUserData()
    {
        if self.fb_email == nil{
            self.fb_email = ""
        }
        ////UIApplication.shared.beginIgnoringInteractionEvents()
        self.objectC.getSocialRegistered(["fb_userid":self.fb_userid,"name":self.fb_Name,"email":self.fb_email ?? "", "authToken": self.appd.authToken], url: self.appd.appBaseUrl +  "SocialAuth") { (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: {
                //UIApplication.shared.endIgnoringInteractionEvents()
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                    
                    let defaultsLang = UserDefaults.standard
                    if defaultsLang.string(forKey: "email_password_invalid") != nil {
                        
                        let lg = defaultsLang.string(forKey: "email_password_invalid")!
                        print("lg:\(lg)")
                        
                        self.view.makeToast(message: lg,
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                    }
                    else{
                        self.view.makeToast(message: "Email or Password is invalid!",
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                    }
                    
                }
                else
                {
                    print("Successfull")
                    self.activityIndicator.stopAnimating()
                    // self.checkDevice()
                    
                    let defaults = UserDefaults.standard
                    defaults.setValue("true", forKey: "FacebookLoginSuccess")
                    defaults.synchronize()
                    if let deviceRestrict = UserDefaults.standard.string(forKey: "deviceRestrict"){
                        
                        if deviceRestrict == "1" {
                            self.checkDevice()
                        }
                        else{
                            self.afterLogin()
                        }
                        
                    }
                        
                        
                        
                        //review page
                    else if self.reviewComing == "true" {
                        
                        // var naBar:UIViewController! = self.presentingViewController!
                        
                        print("review page coming")
                        
                        self.dismiss(animated: false, completion: nil)
                    }
                    //review page end
                    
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
    
    
    // Facebook Button Outlet
    @IBOutlet weak var faceBook: UIButton!
    
    /// faceBookLogin : Facebook Login Btn
//    @IBAction func faceBookLogin(_ sender: Any)
//    {
//        x = 1
//        loginManager.logOut()
//
//        loginManager.logIn(permissions: ["public_profile", "email"], from: self) { (result, error) in
//
//            if error != nil
//            {
//                print("error occured with login \(String(describing: error?.localizedDescription))")
//            }
//
//            else if (result?.isCancelled)!
//            {
//                print("login canceled")
//            }
//
//            else
//            {
//                let graphRequest : GraphRequest = GraphRequest(graphPath: "me", parameters: ["fields": "name,email,id"])
//                graphRequest.start(completionHandler: { (connection, result, error) -> Void in
//                    if ((error) != nil)
//                    {
//                        // Process error
//                        print("Error: \(String(describing: error))")
//                    }
//                    else
//                    {
//
//                        print(result as Any)
//                        self.activityIndicator.startAnimating()
//                        //self.faceBook.isHidden = true
////                        let defaults = UserDefaults.standard
////                        defaults.setValue("true", forKey: "FacebookLoginSuccess")
////                        defaults.synchronize()
//
//                        let userName = result as? NSDictionary
//                        if let con = userName?["name"] as? String
//                        {
//                            self.fb_Name = con
//                        }
//                        if let con = userName?["id"] as? String
//                        {
//                            self.fb_userid = con
//                        }
//                        if let con = userName?["email"] as? String
//                        {
//                            self.fb_email = con
//                        }
//
//                        self.getFBUserData()
//                    }
//                })
//            }
//        }
//
//    }
    
    
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        self.faceBook.isHidden = true
        self.googlePlus.isHidden = true
        self.googlePlus.accessibilityIdentifier = "register_google"
        
        self.navigationController?.isNavigationBarHidden = true
        
        self.window = UIWindow(frame: UIScreen.main.bounds)
        self.window.backgroundColor = UIColor.appbackgroundColor()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.view.window?.backgroundColor = UIColor.appbackgroundColor()
        
        self.signInButton.backgroundColor = UIColor.buttonColor()
        self.signInButton.layer.cornerRadius = self.appd.radius
//        self.signInButton.layer.borderColor = UIColor.textColor().cgColor
//        self.signInButton.layer.borderWidth = 1.0
        self.signInButton.clipsToBounds = true
        
        self.navigationController?.navigationBar.isTranslucent = false
        
        if let con = UserDefaults.standard.string(forKey: "login")
        {
            self.title = con
        }else
        {
            self.title = "Login"
        }
        //8, 59, 109 - 43
        if UserDefaults.standard.string(forKey: "fb_status") == "1"
        {
            self.faceBook.isHidden = true
        }
        else{
            self.faceBook.isHidden = true
        }
        if UserDefaults.standard.string(forKey: "google_status") == "1"
        {
            self.googlePlus.isHidden = true
        }
        else{
            self.googlePlus.isHidden = true
            
        }
        
        if UserDefaults.standard.string(forKey: "fb_status") == "0" && UserDefaults.standard.string(forKey: "google_status") == "0"{
            self.orViewAndSocialButtonView.isHidden = true
        }
        self.orViewAndSocialButtonView.isHidden = true
        self.orLeftView.backgroundColor = UIColor.textColor()
        self.orRightView.backgroundColor = UIColor.textColor()
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(SignInViewController.dissmiss(_:)))
        
        //added by dipya for tags
        buttonClose.accessibilityIdentifier = "dismiss"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        self.email.text = ""
        self.password.text = ""
        
        self.sign_Up.isHidden = false
        self.newuser.isHidden = false
        
        self.forgotPassword.setTitleColor(UIColor.buttonColor(), for: .normal)
        self.sign_Up.setTitleColor(UIColor.buttonColor(), for: .normal)
//        self.forgotPassword.setTitleColor(UIColor.textColor(), for: .normal)
//        self.sign_Up.setTitleColor(UIColor.textColor(), for: .normal)
        
        if let token = Messaging.messaging().fcmToken {
            self.token = token
        }
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.password.delegate = self
        self.email.delegate = self
        self.email.font = UIFont.normalText()
        self.password.font = UIFont.normalText()
        
        if UserDefaults.standard.integer(forKey: "is_a_guestuser") == 1 && UserDefaults.standard.string(forKey: "payment_intigration_phase") == "1" && (self.mainPageComing == "detailsPagePlay"  || self.mainPageComing == "episodeDetailsSignle" || self.destination == "FromHomePage"){
             //self.guestLoginButton.isHidden = false
        }
        else{
             //self.guestLoginButton.isHidden = true
        }
        //self.guestLoginButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        //self.guestLoginButton.backgroundColor = UIColor.guestButtonColor()
        //self.guestLoginButton.titleLabel?.font = UIFont.btnSignIn()
        let guestButtonTitle = UserDefaults.standard.string(forKey: "continue_as_a_guestuser") ?? "Continue as a guest user"
        //self.guestLoginButton.setTitle(guestButtonTitle, for: .normal)
        
        //added by dipya for tags
        self.email.accessibilityIdentifier = "email"
        
        //added by dipya for tags
        self.password.accessibilityIdentifier = "pwd"
        
        self.forgotPassword.titleLabel?.font = UIFont.btnTitleLabel()
        self.sign_Up.titleLabel?.font = UIFont.btnTitleLabel()
        self.signInButton.titleLabel?.font = UIFont.btnTitleLabel()
        
        //added by dipya for tags
        self.forgotPassword.accessibilityIdentifier = "forgot"
        
        //added by dipya for tags
        self.sign_Up.accessibilityIdentifier = "register"
        
        //added by dipya for tags
        self.signInButton.accessibilityIdentifier = "login"
        
        
        // self.navigationController!.navigationBar.titleTextAttributes = [NSForegroundColorAttributeName : UIColor.white]
        
        
        let border = CALayer()
        let border1 = CALayer()
        let width = CGFloat(1.0)
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        border.borderColor = UIColor.hintcolor().cgColor
        border1.borderColor = UIColor.hintcolor().cgColor
        
        border.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  email.frame.size.width + 800, height: email.frame.size.height)
        
        border1.frame = CGRect(x: 0, y: password.frame.size.height - width, width:  password.frame.size.width + 800, height: password.frame.size.height)
        
        border.borderWidth = width
        border1.borderWidth = width
        email.layer.addSublayer(border)
        email.layer.masksToBounds = true
        password.layer.addSublayer(border1)
        password.layer.masksToBounds = true
        
        email.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        password.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        
        self.email.textColor = UIColor.textColor()
        self.password.textColor = UIColor.textColor()
        self.email.tintColor = UIColor.textColor()
        self.password.tintColor = UIColor.textColor()
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        self.view.window?.backgroundColor = UIColor.appbackgroundColor()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        
        let defaultsLang = UserDefaults.standard
        if let d = defaultsLang.string(forKey: "new_here_title"){
            self.newuser.text = d
        }else{
            self.newuser.text = "New here ?"
        }
        
        self.newuser.textColor = UIColor.hintcolor()//UIColor.hintcolor()
        self.newuser.font = UIFont.lblNormal()
        
        if var c = defaultsLang.string(forKey: "text_email") {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let lg = defaultsLang.string(forKey: "text_email")!
            print("lg:\(lg)")
            email.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            email.font = UIFont.btnTitleLabel()
            print("email placeholder comming here")
            
            
            
        }
        else{
            print("coiming to else part login")
            
            email.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            email.font = UIFont.btnTitleLabel()
        }
        
        password.font = UIFont.btnTitleLabel()
        
        if var c = defaultsLang.string(forKey: "text_password") {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let pw = defaultsLang.string(forKey: "text_password")!
            password.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        else{
            
            password.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        if UserDefaults.standard.string(forKey: "is_registration_enabled") == "0"{
            self.sign_Up.isHidden = true
            self.newuser.isHidden = true
        }else{
        
        if var d=defaultsLang.string(forKey:"btn_register"){
            self.sign_Up.setTitle(defaultsLang.string(forKey: "btn_register")!, for: .normal)
        }else{
            self.sign_Up.setTitle("Register", for: .normal)
        }
        }
        
        
        if var c = defaultsLang.string(forKey:"login") {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            print("loginbutton comming here ")
            print(c)
            self.signInButton.setTitle(defaultsLang.string(forKey: "login")!, for: .normal)
            self.signInButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
            
        }
        else{
            print("loginbutton comming here else")
            self.signInButton.setTitle("Login", for: .normal)
            self.signInButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        }
        
        
        
        if var c = defaultsLang.string(forKey:"forgot_password") {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.forgotPassword.setTitle(defaultsLang.string(forKey:"forgot_password")!, for: .normal)
            
        }
        else{
            print("forgot password text comming here else")
            
            self.forgotPassword.setTitle("Forgot Password?", for: .normal)
        }
        
        if var c = defaultsLang.string(forKey:"btn_register") {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            //  self.siggggggnup.setTitle(defaultsLang.string(forKey:"btn_register")!, for: .normal)
            
        }
        else{
            print("sign_in text comming here else")
            
            //  self.siggggggnup.setTitle("Register", for: .normal)
        }
        
        //self.faceBook.setTitle(defaultsLang.string(forKey:"login_facebook") ?? "Login With Facebook", for: .normal)
        self.faceBook.setTitle("", for: .normal)
        self.faceBook.accessibilityIdentifier = "login_facebook"
        self.googlePlus.setTitle("", for: .normal)
        self.googlePlus.accessibilityIdentifier = "login_google"
        //self.googlePlus.setTitle(defaultsLang.string(forKey:"google_signin") ?? "Login with Google", for: .normal)
        
//        if UserDefaults.standard.string(forKey: "FacebookLoginSuccess") == "true"
//        {
//            self.faceBook.isHidden = true
//        }
//        else
//        {
            // let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            //Hide register section for plusnet
           
            print(targetName)//Coolshop
            
       // }
        
        self.forgotPassword.titleLabel?.font = UIFont.btnTitleLabel()
        self.sign_Up.titleLabel?.font = UIFont.btnTitleLabel()
        self.googlePlus.titleLabel?.font = UIFont.btnTitleLabel()
        self.faceBook.titleLabel?.font = UIFont.btnTitleLabel()
        
        if UserDefaults.standard.string(forKey: "is_registration_enabled") == "1"{
            
            self.sign_Up.isHidden = false
            self.newuser.isHidden = false
        }
        else{
            self.sign_Up.isHidden = true
            self.newuser.isHidden = true
        }
        if (targetName == "ONYX") {
            self.sign_Up.isHidden = true
            self.newuser.isHidden = true
        }
        else
        {
            self.sign_Up.isHidden = false
            self.newuser.isHidden = false
        }
        self.buttonClose.contentEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        self.buttonClose.tintColor = UIColor.buttonColor().withAlphaComponent(0.60)
        self.buttonClose.addTarget(self, action: #selector(self.dissmiss(_:)), for: .touchUpInside)
        self.labelOr.text = UserDefaults.standard.string(forKey: "or") ?? "Or"
        self.labelOr.backgroundColor = .clear
        self.labelOr.font = UIFont.genereLabel()
        self.labelOr.textColor = .textColor()
        var prefersStatusBarHidden: Bool {
            return true
        }
        
    }
   
    @IBAction func guestUserLoginClicked(_ sender: Any) {
        //GuestUserDetails
        let destination = UIStoryboard(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "GuestUserDetails") as! GuestUserDetails
        destination.modalPresentationStyle = .fullScreen
        self.present(destination, animated: false, completion: nil)
    }
    override func viewDidAppear(_ animated: Bool) {
        self.faceBook.layer.cornerRadius = self.faceBook.frame.height / 2
        self.faceBook.clipsToBounds = true
        self.faceBook.backgroundColor = UIColor.facebookButtonColor()
        self.faceBook.setFAText(prefixText: "", icon: FAType.FAFacebook,
                                postfixText: "", size: 30, forState: .normal)
        self.faceBook.setFATitleColor(color: UIColor.white)
        //FAFacebook
        self.googlePlus.layer.cornerRadius = self.googlePlus.frame.height / 2
        self.googlePlus.clipsToBounds = true
        self.googlePlus.backgroundColor = UIColor(hex: "#ffffff", alpha: 1.0)
        //FAGooglePlusOfficial
        self.googlePlus.setFAText(prefixText: "", icon: FAType.FAGooglePlusOfficial,
                                  postfixText: "", size: 55, forState: .normal)
        self.googlePlus.setFATitleColor(color: UIColor.googleButtonColor())
        
    }
    
    /// dissmiss : function for dismiss
    /// - Returns: Void
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            
            if self.objectC.task != nil{
                if self.objectC.task.state == .completed || self.objectC.task.state == .running
                {
                    print("Satys its running")
                    self.objectC.task.cancel()
                }
            }
            if self.mainPageComing == "fromSplash"{
                var alert:String = ""
                var sign_out_warning:String = ""
                
                sign_out_warning = "Are you sure you want to Exit App ?"
                
                alert = "Alert"
                var btncancel:String = ""
                
                btncancel = "Cancel"
                var logout:String = ""
                
                logout = "Exit App"
                let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
                
                //Create and add the Cancel action
                let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
                }
                actionSheetController.addAction(cancelAction)
                //Create and an option action
                let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
                    
                    exit(0)
                    
                }
                
                actionSheetController.addAction(nextAction)
                self.present(actionSheetController, animated: true, completion: nil)
            }
            else{
                self.dismiss(animated: false, completion: nil)
            }
            
            
        })
        
    }
    /// dissmissKeyboard :Keyboard Dismissal
    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }
    
    
    /// sign_up : SignUp Button Function
    /// - Returns: Void
    @IBAction func sign_up(_ sender: Any) {
        print("Clicked the button")
        print("here its is:-\(self.mainPageComing)")
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
       
        if self.mainPageComing ==  "bannerClick" || self.mainPageComing == "mainPage" || self.mainPageComing == "detailsPagePlay" || self.mainPageComing == "epsisodeDetailsview" || self.mainPageComing == "epsisodeDetailsview_Audio" || self.mainPageComing == "MyFev" || self.mainPageComing == "MyFevAudio" || self.mainPageComing == "FromMultipart" || self.mainPageComing == "FromMultipartAudio" || self.mainPageComing == "From_playlist" || self.mainPageComing == "FromViewAll" || self.mainPageComing == "FromCastandCrew" || self.mainPageComing == "MyFevSing" || self.mainPageComing == "reviewpage" || self.mainPageComing == "episodeDetailsSignle" || self.destination == "FromHomePage" || self.mainPageComing == "episodeList" || self.mainPageComing == "yes" || self.mainPageComing == "no" || self.mainPageComing == "fromSplash" || self.mainPageComing == "FromPlayList" || self.mainPageComing == "adminvideoplaylist" || self.mainPageComing == "Fromsearch" || self.mainPageComing == "FromRelatedContent"{
            
            
            let destination = storyboard.instantiateViewController(withIdentifier: "SignUpViewController") as! SignUpViewController
            if self.mainPageComing == "fromSplash"{
                destination.mainPageComing = "fromSplash"
            }
            else if self.mainPageComing == "mainPage"{
                destination.mainPageComing = "mainPage"
            }
            let navigationController = ActionBarNavController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false, completion: nil)
        }
      else
        {
       
            self.dismiss(animated: true, completion: nil)
            //
            
        }
    }
    
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)

        let nav = self.navigationController?.navigationBar
        nav?.tintColor = UIColor.navBarItemColorChange()
        nav?.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.navBarItemColorChange()]
        
//        GIDSignIn.sharedInstance()?.presentingViewController = self
//        GIDSignIn.sharedInstance().delegate = self
        print("--------->>> self.mainPageComing", self.mainPageComing)
        appd.currentVC = self.mainPageComing
        if self.mainPageComing == "mainPage" || self.mainPageComing == "fromRegister"  ||  self.mainPageComing ==  "bannerClick" {
            
        }
        else if self.mainPageComing == "" {
            
        }
        else {
            if ( UserDefaults.standard.string(forKey: "Keylogin") != nil ) || (UserDefaults.standard.string(forKey: "UserIdForGuest") != nil)  {
                
                
                self.detailsPAge()
            }
        
        }

        
    }
  
    /// detailsPAge : Used for getting all the details
    /// - Returns: Void
    func detailsPAge()
    {
        print("Datas here:- \(mainPageComing)")
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        if self.destination  == "FromHomePage"{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "HomePageDataRefresh"), object: nil)
        }else
        {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        }
       
        
        
        if self.mainPageComing == "mainPage" || self.mainPageComing == "episodeDetailsSignleNonLogin"
        {
            
            
            self.dismiss(animated: false, completion: nil)
            
        }
        
        else
        {
            
            if self.mainPageComing == "viewAll"
            {
                
                
                self.dismiss(animated: false, completion:nil)
                
            }
            else{
                
                if self.mainPageComing == "episodeList"
                {
                    
                    self.dismiss(animated: false, completion: nil)
                }
                else
                {
                    if self.mainPageComing == "episodeDetailsSignle"
                    {
                        self.appd.loginPlaySingle = true
                        self.dismiss(animated: true, completion: nil)
                        
                    }
                        
                    else
                    {
                        if self.mainPageComing == "MyFev" //MyFev
                        {
                            let notificationName = Notification.Name("startPlaying")
                            NotificationCenter.default.post(name: notificationName, object: nil)
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingle"), object: self.muvi_uniq_id)
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                            
                            
                        }
                        else if self.mainPageComing == "MyFevAudio" //MyFev
                        {
                            let notificationName = Notification.Name("startPlayingAudio")
                            NotificationCenter.default.post(name: notificationName, object: nil)
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingleAudio"), object: self.muvi_uniq_id)
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                            
                            
                        }
                            //FromPlayList
                        
                        else if self.mainPageComing == "MyFevSing"
                        {
                            
                            let notificationName = Notification.Name("startPlaying")
                            NotificationCenter.default.post(name: notificationName, object: nil)
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavMultiPart"), object: self.muvi_uniq_id)
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                            
                            
                            
                        }
                        else{
                            
                            //review page
                            if self.reviewComing == "true" {
                                
                                //triggering notification
                                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueForReview"), object: nil)
                                
                                
                                self.dismiss(animated: false, completion: nil)
                            }
                                //review page end
                                
                            else if self.mainPageComing == "episodeDetailsSignle"
                            {
                                self.appd.loginPlaySingle = true
                                self.dismiss(animated: true, completion: nil)
                                
                                return
                            }
                           
                            else if self.mainPageComing == "no"
                            {
                                self.appd.loginPlayDetails = true
                                self.dismiss(animated: true, completion: nil)
                                return
                            }
                             //epsisloginPlay
                            else if self.mainPageComing == "epsisodeDetailsview"
                            {
                                //self.appd.epsisloginPlay = true
                                self.dismiss(animated: true, completion: nil)
                                return
                            }
                            else if self.mainPageComing == "epsisodeDetailsview_Audio"
                            {
                                self.appd.epsisloginPlay = true
                                self.dismiss(animated: true, completion: nil)
                                return
                            }
                           
                            else
                            {
                                self.appd.loginPlay = true
                                self.dismiss(animated: true, completion: nil)
                                return
                                
                                
                            }
                            
                        }
                    }
                }
            }
        }
    }
    
    
    /// forgotPasswordFunc : ForgetPassword Button Clicked
    /// - Returns: Void
    @IBAction func forgotPasswordFunc(_ sender: Any) {
        
        let destination = self.storyboard?.instantiateViewController(withIdentifier: "ForgotPasswordViewController") as? ForgotPasswordViewController
        
        let nabBar = UINavigationController(rootViewController: destination!)
        nabBar.modalPresentationStyle = .fullScreen
        self.present(nabBar, animated: false, completion: nil)
        
    }
    /// backButton : BackButton  Clicked
    /// - Returns: Void
    @IBAction func backButton(_ sender: AnyObject)
    {
        
        self.navigationController!.dismiss(animated: true, completion: nil)
        
    }
    
    @IBAction func signinAct(_ sender: UIButton) {
        
        
        
    }
    @IBAction func goSignUp(_ sender: Any) {
        
        
        
        
        
    }
    
    //MARK: UITextField Delegate
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
      
        return true
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool // called when 'return' key pressed. return NO to ignore.
    {
        textField.resignFirstResponder()
        return true;
    }
    
    /// loginAction====================================================
    static var  time_consumed = 0
    /// signIn : SignIn Button Function
    /// - Returns: Void
    @IBAction func signIn(_ sender: UIButton)
    {
        
        self.email.resignFirstResponder()
        self.password.resignFirstResponder()
        
        let timer = ParkBenchTimer()
        
        var start = clock()
        var end = clock()
        
        start = clock();
        
        
        //main body of the function taking up time
        end = clock();
        
        let defaultsLang = UserDefaults.standard
        
            if email.text!.isEmpty  {
                email.shakeView()
            if let c = defaultsLang.string(forKey: "text_email") {
                
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor:UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your email",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            
            return
        }
        let trimmedEmail = self.email.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        if !self.validateEmail(trimmedEmail) {
            email.shakeView()
            if let c = defaultsLang.string(forKey: "oops_invalid_email") {
                print("c",c)
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Oops! invalid email.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            return
        }
        if password.text!.isEmpty  {
            password.shakeView()
            if let c = defaultsLang.string(forKey: "text_password") {
                
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Enter your password.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            
            return
        }
        else
        {
            
            if Reachability.isConnectedToNetwork() == true {
                
                self.getEmail = self.email.text!
                self.getPwd = self.password.text!
                self.getPwd = self.getPwd.replacingOccurrences(of: " ", with: "%20")
                self.view.addSubview(activityIndicator)
                
                self.activityIndicator.startAnimating()
                
                let deviceID = getUniqueDeviceIdentifierAsString()
                print("Uniqu Device Id:- \(deviceID)")
                //======

                ApiGateway.shared.loginUser(email: self.getEmail, password: self.getPwd, mobileNo: "", deviceId: deviceID, fcmToken: self.token) { (output, error) in
                    if output != nil {
                        /*
                        UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                        UserDefaults.standard.set("YES", forKey: "Keylogin")
                        UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                        UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                        //UserDefaults.standard.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                        UserDefaults.standard.set(output.data?.name, forKey: "display_name")
                        UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                        UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                        UserDefaults.standard.set(0, forKey: "logOutStatus")
                        */
                        self.activityIndicator.stopAnimating()
                        self.afterLogin()
                        
                        //review page
                        if self.reviewComing == "true" {
                            // var naBar:UIViewController! = self.presentingViewController!
                            print("review page coming")
                            
                            self.dismiss(animated: false, completion: nil)
                        }
                        
                    } else {
                        self.activityIndicator.stopAnimating()
                        self.view.makeToast(message: error?.errorDescription ?? "", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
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
        print("The task took \(timer.stop()) seconds.")
    }
    
    @objc func showAlertForEmailVerification(){
        var ok = "OK"
        var verify = "Verify"
        var verify_from_email = "Thank You! An email has been sent to your email address with an activation link. Please activate your account in order to continue."
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        if let con = UserDefaults.standard.string(forKey:"verify")
        {
            verify = con
        }
        //verify_from_email
        if let con = UserDefaults.standard.string(forKey:"verify_from_email")
        {
            verify_from_email = con
        }
        let alertController = UIAlertController(title: verify, message: verify_from_email, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            NSLog("OK Pressed")
            self.email.text = ""
            self.password.text = ""
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    /*----------------------------
     Santanu create this code for device management on may 12,2017
     ------------------------------*/
    /// checkDevice : device mngmnt
    /// - Returns: Void
    func checkDevice(){
        //var device_info = UIDevice.current.name
        let systemVersion = UIDevice.current.systemVersion
        let modelName = UIDevice.current.name
        
        let defaults = UserDefaults.standard
        let useridnew = defaults.string(forKey: "id")
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        //"device_type":"2",
        let device_info = modelName + "," + "iOS Version " + systemVersion
        
        print(device_info)
       if let token = Messaging.messaging().fcmToken {
          self.token = token
       }
        print("userid:\(useridnew!)")
        print("device_info:\(device_info)")
        print("device:\(deviceID)")
        print("token:\(self.token)")
        
        //========
        let checkDeviceInput = AddDeviceInput.init(token: ":app_token", userUuid: useridnew!, deviceIdentifierNumber: modelName, fcmToken: self.token, deviceType: "2", deviceInfo: device_info, languageCode: (self.appd.lang), countryCode: "IN", outputString: DataModel.addDevice)
        ApiGateway.shared.addDevice(input: checkDeviceInput) { output, error in
            if let output = output {
                
                //review page end
                
                self.deviceMsg = output.message ?? ""
                
                defaults.setValue("false", forKey: "FacebookLoginSuccess")
                defaults.synchronize()
                UserDefaults.standard.removeObject(forKey: "Keylogin")
                UserDefaults.standard.removeObject(forKey: "id")
                UserDefaults.standard.removeObject(forKey: "registeredemail")
                UserDefaults.standard.removeObject(forKey: "subscribed")
                UserDefaults.standard.removeObject(forKey: "loginDate")
                self.logout()
                
            } else if let error = error {
                self.activityIndicator.stopAnimating()
                if error.errorDescription == "notloggedin"{
                    
                    UserDefaults.standard.removeObject(forKey: "Keylogin")
                    UserDefaults.standard.removeObject(forKey: "id")
                    UserDefaults.standard.removeObject(forKey: "registeredemail")
                    UserDefaults.standard.removeObject(forKey: "subscribed")
                    UserDefaults.standard.removeObject(forKey: "loginDate")
                    self.logout()
                }
            }
        }
        //=========
        
        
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
    /// logout : Logout Function
    /// - Returns: Void
    func logout()
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        print("login_history:\(String(describing: login_history_id))")
        
        self.objectC.callLogOut(["authToken": self.appd.authToken,"login_history_id":login_history_id!], url: self.appd.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            self.activityIndicator.stopAnimating()
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else
                {
                    self.activityIndicator.stopAnimating()
                    self.alertUtility.showAlertDefault(vc: self, message: self.deviceMsg)
                    
                }
                
            })
        }
        
    }
    
    /*
     after login controller moves which pagers done here
     
     created by santanu........
     */
    
    /// afterLogin : After Login Function
    /// - Returns: Void
    func afterLogin(){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        let signup_step = UserDefaults.standard.string(forKey: "signup_step")
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        
        if self.destination  == "FromHomePage" {
            
            self.appd.comingFromChildContent = true
            
        }else{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        }
        
        print(self.mainPageComing)
        
        if self.mainPageComing == "mainPage"
        {
            
            if self.appd.pageComingFromSetting == true && payment_intigration_phase == "1"{
                self.appd.pageComingFromSetting = false
                self.goToHomePage()
                
            }
            else{
                 self.goToHomePage()
                //self.callForProfileContent()
            }
           
        }
            
            
            //for review rating
        else if self.reviewComing == "true"
        {
            
            //triggering notification
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueForReview"), object: nil)
            
            self.dismiss(animated: false, completion: {
                
            })
            
        }
            
            
        else
        {
            
            if self.mainPageComing == "viewAll"
            {
                
                //var viewCon:UIViewController = self.presentingViewController!
                self.dismiss(animated: false, completion:nil)
                
            }
            else{
                
                if self.mainPageComing == "episodeList"
                {
                    self.dismiss(animated: false, completion: nil)
                }
                    
                else if self.mainPageComing == "MyFev"
                {
                    let notificationName = Notification.Name("startPlaying")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    //triggering notification
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingle"), object: self.muvi_uniq_id)
                    self.dismiss(animated: false, completion: {

                    })
                    
                    
                }
                else if self.mainPageComing == "MyFevAudio"
                {
                    let notificationName = Notification.Name("startPlayingAudio")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    //triggering notification
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingleAudio"), object: self.muvi_uniq_id)
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                    
                }
                    
                else if self.mainPageComing == "MyFevSing"
                {
                    
                    let notificationName = Notification.Name("startPlaying")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    //triggering notification
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavMultiPart"), object: self.muvi_uniq_id)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                    
                    
                }
                    
                else if self.mainPageComing == "FromMultipart"
                {
                    
                    let notificationName = Notification.Name("startPlaying")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                }
                //FromRelatedContent
                
                else if self.mainPageComing == "FromPlayList"
                    {
                        
                        let notificationName = Notification.Name("fromAdminaudioPlaylist")
                        NotificationCenter.default.post(name: notificationName, object: nil)
                        
                        self.dismiss(animated: false, completion: {
                            
                        })
                        
                    }
                else if self.mainPageComing == "adminvideoplaylist"
                {
                    
                    let notificationName = Notification.Name("startPlaying")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                }
                else if self.mainPageComing == "From_playlist"
                {
                    
                    let notificationName = Notification.Name("startPlaying")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "addToPlayList"), object: nil)
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                }
                else if self.mainPageComing == "FromMultipartAudio"
                {
                    
                    let notificationName = Notification.Name("startPlaying")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                }
                else if self.mainPageComing == "FromPlayList"
                {
                    let notificationName = Notification.Name("fromAdminaudioPlaylist")
                    NotificationCenter.default.post(name: notificationName, object: nil)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                }
                else if self.mainPageComing == "FromCastandCrew"
                {
                    
                    //                    let notificationName = Notification.Name("startPlaying")
                    //                    NotificationCenter.default.post(name: notificationName, object: nil)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                }
                else if self.mainPageComing == "FromViewAll"
                {
                    
                    //                    let notificationName = Notification.Name("startPlaying")
                    //                    NotificationCenter.default.post(name: notificationName, object: nil)
                    
                    self.dismiss(animated: false, completion: {
                        
                    })
                    
                }
                
                else if self.mainPageComing == "FromRelatedContent"
                {
                    self.appd.loginfromrelatedcontent = true
                    
                    self.dismiss(animated: true, completion: nil)
                    //}
                }
                else if self.mainPageComing == "episodeDetailsSignle"
                {
                    self.appd.loginPlaySingle = true
                    self.dismiss(animated: true, completion: nil)
                    //}
                }
                else if self.mainPageComing == "no"
                {
                    
                    self.appd.loginPlayDetails = true
                    self.dismiss(animated: true, completion: nil)
                    //  }
                }
                else if self.mainPageComing == "Fromsearch"
                {
                    
                    self.appd.loginPlay = true
                    self.dismiss(animated: true, completion: nil)
                    //  }
                }
                else if self.mainPageComing == "epsisodeDetailsview"
                {
                    
                   // self.appd.epsisloginPlay = true
                    self.dismiss(animated: true, completion: nil)
                    //  }
                }
                else if self.mainPageComing == "epsisodeDetailsview_Audio"
                {
                    
                    self.appd.epsisloginPlay = true
                    self.dismiss(animated: true, completion: nil)
                    //  }
                }
                else if self.mainPageComing == "detailsPagePlay"
                {
                    
                    self.appd.loginPlay = true
                    self.dismiss(animated: true, completion: nil)
                    //  }
                }
                else if self.mainPageComing == "fromSplash" || self.mainPageComing == "fromPreSign"{
                    
                    if self.isFree == "1" || targetName == "Netgigs"{
                        self.goToHomePage()
                    }
                    else{
                     self.callForProfileContent()
                    }
                    
                }
                else{
                   
                    let notificationName = Notification.Name("startPlaying")
                    
                    self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
//                    self.appd.loginPlay = true
//
//                    delegateLogin?.setAfterLoginPlay(valueSent: "santanuplayhere")
//
//                    self.dismiss(animated: false, completion: nil)
                    ////santanu comment these for problem
                    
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
           
            self.objectC.isSubscribed(["authToken":  (self.appd.authToken), "email":registeredemail!, "user_id":id!], url: (self.appd.appBaseUrl) +  "getProfileDetails") { (succeeded: Bool, msg: String) -> () in
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                   
                    
                    if(!succeeded){
                      
                        self.getPurchaseDetailsSubscription()
                    }
                    else
                    {
                        if self.mainPageComing == "mainPage"{
                            self.dismiss(animated: false, completion: nil)
                             //self.goToHomePage()
                        }
                        else{
                           self.goToHomePage()
                        
                       
                        }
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
            
            activityIndicator.stopAnimating()
            
        }
    }
    
    /////////////////
    
    //title:String, desc:String,code:Int
    // Getting Purchase details for subscription
    func getPurchaseDetailsSubscription(){
        //self.activityIndicator.startAnimating()
        
        let parameters: Parameters = ["authToken": (self.appd.authToken),"device_type":"3"]
         let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        Alamofire.request((self.appd.appBaseUrl) + "getStudioPlanLists", method: .get, parameters: parameters)
            
            .responseJSON { response in
                //debugPrint(response)
                //self.writeBBTokenFile()
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as! NSDictionary
                    print("BBMarlin\(dictionary)")
                    // self.activityIndicator.stopAnimating()
                    self.appd.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                    if dictionary["code"] as? Int == 200{
                        self.activityIndicator.stopAnimating()
                        print("Status code:200")
                        if let c = dictionary["plans"] as? NSArray{
                            
                            self.appd.price_array = [String]()
                            self.appd.name_array = [String]()
                            self.appd.description_array = [String]()
                            self.appd.planId_array = [String]()
                            self.appd.currency_array = [String]()
                            self.appd.trial_array = [String]()
                            self.appd.subscriptionPlans.removeAll()
                            let myBoard: NSArray = c
                            if myBoard.count > 0{
                                for i in 0..<myBoard.count {
                                    let myResolutions = myBoard.object(at: i) as! NSDictionary
                                    if (myResolutions["price"] as? String) != nil{
                                        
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
                                        self.appd.price_array.append((myResolutions["price"] as? String)!)
                                        self.appd.name_array.append((myResolutions["name"] as? String)!)
                                        self.appd.description_array.append((myResolutions["short_desc"]
                                            as? String)!)
                                        self.appd.planId_array.append((myResolutions["unique_id"] as? String)!)
                                        self.appd.duration_array.append((myResolutions["frequency"] as? String)! + " " + (myResolutions["recurrence"] as? String)!)
                                        let currentPlan = PlanListModel(id: myResolutions["id"] as? String ?? "",price: myResolutions["price"] as? String ?? "", name: myResolutions["name"] as? String ?? "", short_desc: myResolutions["short_desc"] as? String ?? "", unique_id: myResolutions["unique_id"] as? String ?? "", frequency: (myResolutions["frequency"] as? String ?? ""), recurrence: (myResolutions["recurrence"] as? String ?? ""), symbol: (currency["symbol"] as? String ?? ""), trial_recurrence: (myResolutions["trial_recurrence"] as? String ?? ""), trial_period: (myResolutions["trial_period"] as? String ?? ""), isSelected: (myResolutions["id"] as? String ?? "" == myResolutions["default_plan"] as? String ?? ""),externalProductId:myResolutions["external_product_id"] as? String ?? "",currency_id:(currency["id"] as? String ?? ""))
                                        self.appd.subscriptionPlans.append(currentPlan)
                                    }
                                    else{
                                        
                                        
                                    }
                                    
                                }
                                
                               
                                
                                if self.mainPageComing == "fromSplash" || self.mainPageComing == "mainPage" || self.mainPageComing == "fromPreSign" {
                                    if(targetName == "Sapphire" || targetName == "BeisbolPlay" || targetName == "The ON! Channel" || targetName == "Sango TV" || targetName == "Gabe" || targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud") {
                                        let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                                       
                                        destination.pages = "fromSignin"
                                        destination.page = self.mainPageComing
                                        let navBar = UINavigationController(rootViewController: destination)
                                        navBar.modalPresentationStyle = .fullScreen
                                        self.present(navBar, animated: false)
                               
                               }
                                    else{

                                        self.goToHomePage()

                                   }
                            }
                            }
                            
                        }
                        else{
                             self.goToHomePage()
                        }
                        
                    }
                    else{
                         self.goToHomePage()
                    }
                    
                }else{
                    self.goToHomePage()
                }
                
        }
    }
    
    func goToHomePage(){
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
      
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        //mainViewController.mainArray = self.mainArray
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        
        
        
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.appd.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.appd.window?.rootViewController = slideMenuController
        self.appd.window?.makeKeyAndVisible()
        
    }
    
    
    /// validateEmail : For Validating Email
    /// - Parameter _ enteredEmail: Allows String
    /// - Returns: Bool
    func validateEmail(_ enteredEmail:String) -> Bool
    {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        return emailPredicate.evaluate(with: enteredEmail)
    }
    
    
    
    //scrollling
    func textFieldDidBeginEditing(_ textField: UITextField) {
        
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  email.frame.size.width + 800, height: email.frame.size.height)
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
        
        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
        {
            animateViewMoving(true, moveValue: 80)
            
        }
        else{
            animateViewMoving(true, moveValue: 100)
        }
        
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        
        let border = CALayer()
        let width = CGFloat(1.0)
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Lumiere" {
            border.borderColor = UIColor.indicatorColor().cgColor
        }
        else{
            
//            border.borderColor = UIColor.darkGray.cgColor
            border.borderColor = UIColor.hintcolor().cgColor
            
        }
        
        border.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  email.frame.size.width + 800, height: email.frame.size.height)
        
        
        
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
        // animateViewMoving(false, moveValue: 100)
        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
        {
            animateViewMoving(false, moveValue: 80)
            
        }
        else{
            animateViewMoving(false, moveValue: 100)
        }
        
    }
    /// animateViewMoving : Animating of Uiview
    /// - Parameter _ up: Allows Bool
    /// - Parameter moveValue: Allows CGFloat
    /// - Returns: Void
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
    /// btnGoogleSigninClick : GoogleSignIn Btn Function
    @IBAction func btnGoogleSigninClick(_ sender: Any) {
        x = 2
        //loginManager.logOut()
//        GIDSignIn.sharedInstance().signOut()
//        GIDSignIn.sharedInstance().signIn()
        
    }
    
    
    
    /// sign : Google signIn delegate methods -
    /// - Parameter _ signIn: GIDSignIn
    /// - Parameter didSignInFor user: GIDGoogleUser
    /// - Parameter withError error : Error
    /// - Returns: Void
//    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!,
//              withError error: Error!) {
//
//        if let error = error {
//            print("\(error.localizedDescription)")
//            NotificationCenter.default.post(
//                name: Notification.Name(rawValue: "ToggleAuthUINotification"), object: nil, userInfo: nil)
//        } else {
//
//            let userId = user.userID                  // For client-side use only!
//            let fullName = user.profile.name
//            let email = user.profile.email
//            if let con = fullName
//            {
//                self.fb_Name = con
//            }
//            if let con = userId
//            {
//                self.fb_userid = con
//            }
//            if let con = email
//            {
//                self.fb_email = con
//            }
//
//            self.getUserData(withLogInType: false)
//
//            NotificationCenter.default.post(
//                name: Notification.Name(rawValue: "ToggleAuthUINotification"),
//                object: nil,
//                userInfo: ["statusText": "Signed in user:\n\(String(describing: fullName))"])
//            // [END_EXCLUDE]
//
//        }
//    }
    
    /// checkFcmToken : for token
    @objc func checkFcmToken(){
        
       if let token = Messaging.messaging().fcmToken {
          self.token = token
       }
            
            if self.isTokenSend == false{
                
                self.timer?.invalidate()
                self.isTokenSend = true
                self.registerFcmDevice()
                
            }
            
            
        
    }
    
    
    
    
    
    
    
    
//    func sign(inWillDispatch signIn: GIDSignIn!, error: Error!) {
//        //        myActivityIndicator.stopAnimating()
//    }
//
//    // Present a view that prompts the user to sign in with Google
//    func sign(_ signIn: GIDSignIn!, present viewController: UIViewController!) {
//        self.present(viewController, animated: true, completion: nil)
//    }
//
//    // Dismiss the "Sign in with Google" view
//    func sign(_ signIn: GIDSignIn!, dismiss viewController: UIViewController!) {
//        self.dismiss(animated: true, completion: nil)
//    }
//
//
//    func sign(_ signIn: GIDSignIn!, didDisconnectWith user: GIDGoogleUser!,
//              withError error: Error!) {
//
//        // Perform any operations when the user disconnects from app here.
//        // [START_EXCLUDE]
//        NotificationCenter.default.post(
//            name: Notification.Name(rawValue: "ToggleAuthUINotification"),
//            object: nil,
//            userInfo: ["statusText": "User has disconnected."])
//        // [END_EXCLUDE]
//    }
//
    
    /// getUserData : For Getting User Data
    /// - Parameter withLogInType isfromFb: Allows Bool
    /// - Returns: Void
    func getUserData(withLogInType isfromFb:Bool)
    {
        
        //UIApplication.shared.beginIgnoringInteractionEvents()
        print(self.fb_userid ?? "")
        print("Facebook Name:-\(String(describing: self.fb_Name))")
        print(self.fb_email ?? "")
        var dictParams = Dictionary<String, Any>()
        if isfromFb {
            dictParams = ["fb_userid":self.fb_userid ?? "","name":self.fb_Name ?? "","email":self.fb_email ?? "", "authToken": self.appd.authToken]
        } else {
            dictParams = ["gplus_userid":self.fb_userid ?? "","name":self.fb_Name ?? "","email":self.fb_email ?? "", "authToken": self.appd.authToken]
        }
        
        self.objectC.getSocialRegistered(dictParams as! Dictionary<String, String>, url: self.appd.appBaseUrl +  "SocialAuth") { (succeeded: Bool, msg: String) -> () in
           
            
            DispatchQueue.main.async(execute: {
                //UIApplication.shared.endIgnoringInteractionEvents()
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                    
                    let defaultsLang = UserDefaults.standard
                    if defaultsLang.string(forKey: "email_password_invalid") != nil {
                        
                        let lg = defaultsLang.string(forKey: "email_password_invalid")!
                        print("lg:\(lg)")
                        
                        self.view.makeToast(message: lg,
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                    }
                    else{
                        self.view.makeToast(message: "Email or Password is invalid!",
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                    }
                    
                }
                else
                {
                    //self.appd.logOutStatus = 0
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                     UserDefaults.standard.set(0, forKey: "logOutStatus")
                    print("Successfull")
                    self.activityIndicator.stopAnimating()
                    // self.checkDevice()
                    
                    //self.afterLogin()
                    // self.registerFcmDevice()
                    self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
                    if let deviceRestrict = UserDefaults.standard.string(forKey: "deviceRestrict"){
                        
                        if deviceRestrict == "1" {
                            self.checkDevice()
                        }
                        else{
                            self.afterLogin()
                        }
                        
                    }
                    
                }
            })
        }
    }
    
    
    
}
