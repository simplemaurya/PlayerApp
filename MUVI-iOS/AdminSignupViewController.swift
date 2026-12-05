//
//  AdminSignupViewController.swift
//  iOn Sport
//
//  Created by MUVI on 24/03/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit

//import NVActivityIndicatorView
class AdminSignupViewController: UIViewController,UITextFieldDelegate,NVActivityIndicatorViewable
{
    @IBOutlet weak var pass_view: UIView!
    @IBOutlet weak var email_view: UIView!
    @IBOutlet weak var siggggggnup: UIButton!
    @IBOutlet weak var forgotPassword: UIButton!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var password: UITextField!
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
    
    var name:String!
    var genre:String!
    var date:String!
    var story:String!
    var duration:String!
    var fromdel:String!
    
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var mainPageComing:String!
    
    override func canAutoRotate() -> Bool {
        return false
    }
    //Now
    var window: UIWindow!
    
    override func viewWillAppear(_ animated: Bool) {
        
        
        //        startAnimating(CGSize(width: 150, height:50), message: "Here coming aCTIITY", type: .ballClipRotate, color: UIColor.red, padding: 0.0, displayTimeThreshold: 1, minimumDisplayTime: 1)
        
        //        startAnimating(CGSize(width: 150, height:20), message: "Building your app",type: .ballClipRotate, color: UIColor.red)
        
    }
    override func viewDidLoad() {
        
        super.viewDidLoad()
        
        self.window = UIWindow(frame: UIScreen.main.bounds)
        self.window.backgroundColor = UIColor.black
        self.view.backgroundColor = UIColor.black
        self.view.window?.backgroundColor = UIColor.black
        
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.isNavigationBarHidden = true
        //        if self.fromdel == "yes"{
        //            self.navigationController?.isNavigationBarHidden = true
        //        }
        //        else{
        //            self.navigationController?.isNavigationBarHidden = false
        //        }
        
        self.navigationItem.title = "LogIn"
        self.password.delegate = self
        self.email.delegate = self
        
        // self.navigationController!.navigationBar.titleTextAttributes = [NSForegroundColorAttributeName : UIColor.white]
        
        // let border = CALayer()
        //  let border1 = CALayer()
        // let width = CGFloat(2.0)
        
        //        border.borderColor = UIColor.gray.cgColor
        //        border1.borderColor = UIColor.gray.cgColor
        //
        //        border.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  email.frame.size.width + 800, height: email.frame.size.height)
        //
        //        border1.frame = CGRect(x: 0, y: password.frame.size.height - width, width:  password.frame.size.width + 800, height: password.frame.size.height)
        //
        //        border.borderWidth = width
        //        border1.borderWidth = width
        //        email.layer.addSublayer(border)
        //        email.layer.masksToBounds = true
        //        password.layer.addSublayer(border1)
        //        password.layer.masksToBounds = true
        
        email_view.backgroundColor = UIColor.gray
        pass_view.backgroundColor = UIColor.gray
        
        email.attributedPlaceholder = NSAttributedString(string:"Enter Your Email Id", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
        password.attributedPlaceholder = NSAttributedString(string:"Enter Your Password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
        
        
        _ = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .ballClipRotate, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        //activityIndicator.description = ""
        self.view.addSubview(activityIndicator)
        self.view.window?.backgroundColor = UIColor.black
        let gesture = UITapGestureRecognizer(target: self, action: #selector(AdminSignupViewController.dissmissKeyboard))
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
            
            email.attributedPlaceholder = NSAttributedString(string:"Enter your email Id", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
            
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
        
        //        if var c = defaultsLang.string(forKey:"forgot_password") {
        //
        //            print("forgot password text comming here ")
        //
        //            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
        //            self.forgotPassword.setTitle(defaultsLang.string(forKey:"forgot_password")!, for: .normal)
        //
        //        }
        //        else{
        //            print("forgot password text comming here else")
        //
        //            self.forgotPassword.setTitle("Forgot Password?", for: .normal)
        //        }
        
        if defaultsLang.string(forKey:"btn_register") != nil {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.siggggggnup.setTitle(defaultsLang.string(forKey:"btn_register")!, for: .normal)
            
        }
        else{
            print("sign_in text comming here else")
            
            self.siggggggnup.setTitle("Register", for: .normal)
        }
        
        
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
    
    
    @IBAction func signIn(_ sender: UIButton)
    {
        let defaultsLang = UserDefaults.standard
        
        
        let bt : UIButton = (sender as UIButton)
        
//        UIView.animate(withDuration: 0.2 ,
//                       animations: {
//                        bt.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
//                        self.signInButton.backgroundColor = UIColor(red: 98/255, green: 157/255, blue: 224/255, alpha: 1.0)
//        },
//                       completion: { finish in
//                        UIView.animate(withDuration: 0.2, animations: {
//                            bt.transform = CGAffineTransform.identity
//                            self.signInButton.backgroundColor = UIColor.buttonColor()
//                            
//                        })
//        })
        
        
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
                self.view.makeToast(message: "Enter your email Id.",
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
                    self.view.addSubview(activityIndicator)
                    // activityIndicator.startAnimating()
                    // self.activityIndicator.startAnimating()
                    //Building your app
                    // self.activityIndicator.sta
                    startAnimating(CGSize(width: 50, height:50), message: "Building \n your app",type: .ballClipRotate, color: UIColor.buttonColor())
                    
                    self.post(["email":email.text!, "password":password.text!], url: self.appd.appBaseUrl +  "getStudioAuthkey") { (succeeded: Bool, msg: String) -> () in
                        
                        
                        
                        DispatchQueue.main.async(execute: {
                            
                            self.activityIndicator.stopAnimating()
                            
                            if(!succeeded){
                                self.activityIndicator.stopAnimating()
                                
                                self.shakeView(self.email)
                                self.shakeView(self.password)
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
                                print("Successfull")
                                self.activityIndicator.stopAnimating()
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "IntentnetViewControllert") as! IntentnetViewControllert
                                destination.isConnected = true
                                
                                let navigationController = ActionBarNavController(rootViewController: destination)
                                
                                self.present(navigationController, animated: false, completion: nil)
                                
                                
                                /*  if self.mainPageComing == "mainPage"
                                 {
                                 /* let actionSheetController = UIAlertController(title: "Alert", message: "Thanks for Login into Studio.", preferredStyle: .actionSheet)
                                 
                                 let cancelActionButton = UIAlertAction(title: "Cancel", style: .cancel) { action -> Void in
                                 print("Cancel")
                                 }
                                 actionSheetController.addAction(cancelActionButton)
                                 
                                 let saveActionButton = UIAlertAction(title: "Ok", style: .default) { action -> Void in
                                 
                                 var destination = self.storyboard!.instantiateViewController(withIdentifier: "AppStoreCollectionViewLayoutDemoViewController") as? AppStoreCollectionViewLayoutDemoViewController
                                 
                                 var nabvar = ActionBarNavController(rootViewController: destination!)
                                 
                                 self.present(nabvar, animated: false, completion: nil)
                                 
                                 
                                 }*/
                                 //actionSheetController.addAction(saveActionButton)
                                 
                                 var naBar:UIViewController! = self.presentingViewController!
                                 
                                 self.dismiss(animated: false, completion: {
                                 
                                 //                                        var destination = self.storyboard!.instantiateViewController(withIdentifier: "AppStoreCollectionViewLayoutDemoViewController") as? AppStoreCollectionViewLayoutDemoViewController
                                 //
                                 //                                        var nabvar = ActionBarNavController(rootViewController: destination!)
                                 //
                                 //                                        naBar.present(nabvar, animated: false, completion: nil)
                                 
                                 })
                                 
                                 }
                                 else
                                 {
                                 let notificationName = Notification.Name("startPlaying")
                                 NotificationCenter.default.post(name: notificationName, object: nil)
                                 if self.mainPageComing == "viewAll"
                                 {
                                 
                                 //                                        var viewCon:UIViewController = self.presentingViewController!
                                 self.dismiss(animated: false, completion: {
                                 //
                                 //                                            var destination = self.storyboard!.instantiateViewController(withIdentifier: "ViewAllController") as? ViewAllController
                                 //
                                 //                                            var navbar = ActionBarNavController(rootViewController: destination!)
                                 //
                                 //                                            viewCon.present(navbar, animated: false, completion: nil)
                                 
                                 })
                                 
                                 }
                                 else{
                                 
                                 if self.mainPageComing == "episodeList"
                                 {
                                 var viewCon:UIViewController = self.presentingViewController!
                                 self.dismiss(animated: false, completion: {
                                 
                                 //                                                var destination = self.storyboard!.instantiateViewController(withIdentifier: "EpisodeDetailsViewController") as? EpisodeDetailsViewController
                                 //
                                 //                                                var navbar = ActionBarNavController(rootViewController: destination!)
                                 //
                                 //                                                viewCon.present(navbar, animated: false, completion: nil)
                                 
                                 })
                                 }
                                 else
                                 {
                                 var viewCon:UIViewController = self.presentingViewController!
                                 
                                 self.dismiss(animated: true, completion:{
                                 
                                 var destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                                 
                                 destination?.content_types_id = self.content_types_id
                                 destination?.permalink = self.permalink
                                 
                                 destination?.searchComeing = "detailsPagePlay"
                                 destination?.muvi_uniq_id = self.muvi_uniq_id
                                 destination?.movie_stream_uniq_id = self.movie_stream_Id
                                 destination?.isPPV = self.isPPV
                                 destination?.is_adv =  self.isADV
                                 destination?.season_id = "0"
                                 destination?.freeContent = self.freecontent
                                 
                                 if self.content_types_id == "3"
                                 {
                                 destination?.isPPV = self.isPPV
                                 destination?.muvi_uniq_id = self.muvi_uniq_id
                                 destination?.movie_stream_uniq_id = self.movie_stream_Id
                                 destination?.poster = self.poster
                                 destination?.searchComeing = "yes"
                                 destination?.censorRationg = self.censorRationg
                                 destination?.name = self.name
                                 destination?.genre = self.genre
                                 destination?.story = self.story
                                 destination?.videoDurations = self.duration
                                 destination?.releaseDate = self.date
                                 destination?.season_id = self.season_id
                                 }
                                 
                                 let navigationController = ActionBarNavController(rootViewController: destination!)
                                 
                                 viewCon.present(navigationController, animated: false, completion: nil)
                                 
                                 })
                                 }
                                 }
                                 } */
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
                    let okAction = UIAlertAction(title: btnok, style: .default) {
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
            else
            {
                shakeView(email)
                //JLToast.makeText("Email is not valid.", duration: 1).show()
                self.view.makeToast(message:"Invalid Email id.",
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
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
    
    
    
    func post(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        var _: NSError?
        request.setValue(email.text, forHTTPHeaderField: "email")
        request.setValue(password.text, forHTTPHeaderField: "password")
         request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        let jsonParameter: [String: Any] = ["email": email.text,
//                                            "password":password.text,
//
//                                            "country":UserDefaults.standard.string(forKey: "countryRestrictionValue") ?? ""]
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
                        print("Succes: \(success)")
                        // let isEqual = (success == "failure")
                        if success == 200{
                            let defaults = UserDefaults.standard
                            print(parseJSON["authToken"] as! String)
                            self.appd.authToken = parseJSON["authToken"] as! String
                            print("self.appd.authToken:\(self.appd.authToken)")
                            defaults.set("YES", forKey: "getAuthToken_onyx")
                            defaults.set(parseJSON["authToken"] as! String , forKey: "AuthToken_onyx")
                            defaults.synchronize()
                            //AuthToken
                            
                            //                            let defaults = UserDefaults.standard
                            //                            defaults.set("YES", forKey: "Keylogin")
                            //                            defaults.set(parseJSON["id"] as! String, forKey: "id")
                            //                            defaults.set(parseJSON["email"] as! String, forKey: "registeredemail")
                            //                            defaults.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                            //
                            //                            defaults.set("false", forKey: "subscribed")
                            //                            let date = Date()
                            //                            let formatter: DateFormatter = DateFormatter()
                            //                            formatter.dateFormat = "MM-dd-yyyy"
                            //                            defaults.set(formatter.string(from: date), forKey: "loginDate")
                            //                            defaults.synchronize()
                            
                            postCompleted(true, "Logged in.")
                            
                        }
                        else
                        {
                            postCompleted(false, "Authentication Failure")
                            //postCompleted(succeeded: true, msg: "Logged in.")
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
    
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        //        let border = CALayer()
        //        let border1 = CALayer()
        //        let width = CGFloat(2.0)
        
        
        
        
        let defaultsLang = UserDefaults.standard
        
        if textField == email
        {
            //            border.borderColor = UIColor.red.cgColor
            //             border.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  email.frame.size.width + 800, height: email.frame.size.height)
            //             border.borderWidth = width
            //            email.layer.addSublayer(border)
            //            email.layer.masksToBounds = true
            email_view.backgroundColor = UIColor.buttonColor()
            
            if defaultsLang.string(forKey: "text_email") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "text_email")!
                print("lg:\(lg)")
                email.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
                
                print("email placeholder comming here")
                
            }
            else{
                print("coiming to else part login")
                
                email.attributedPlaceholder = NSAttributedString(string:"Enter your email Id", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
                
            }
            
            //  animateViewMoving(true, moveValue: 100)
            return
        }
        
        
        if textField == password {
            //            border1.borderColor = UIColor.red.cgColor
            //            border1.frame = CGRect(x: 0, y: password.frame.size.height - width, width:  password.frame.size.width + 800, height: password.frame.size.height)
            //            border1.borderWidth = width
            //
            //            password.layer.addSublayer(border1)
            //            password.layer.masksToBounds = true
            
            pass_view.backgroundColor = UIColor.buttonColor()
            if defaultsLang.string(forKey: "text_password") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let pw = defaultsLang.string(forKey: "text_password")!
                password.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
                
            }
            else{
                
                password.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
            }
            
            // animateViewMoving(true, moveValue: 100)
            return
        }
        
        
        if (UIDevice.current.userInterfaceIdiom == UIUserInterfaceIdiom.phone)
        {
            if textField == email
            {
                //  animateViewMoving(true, moveValue: 100)
                return
            }
            
            
            if textField == password {
                
                // animateViewMoving(true, moveValue: 100)
                return
            }
            else {
                
            }
            
            
        }
        
        
        
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        // animateViewMoving(false, moveValue: 100)
        
        //        let border = CALayer()
        //        let border1 = CALayer()
        //        let width = CGFloat(2.0)
        
        
        
        
        let defaultsLang = UserDefaults.standard
        
        if textField == email
        {
            email_view.backgroundColor = UIColor.gray
            //            border.borderColor = UIColor.gray.cgColor
            //            border.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  email.frame.size.width + 800, height: email.frame.size.height)
            //            border.borderWidth = width
            //            email.layer.addSublayer(border)
            //            email.layer.masksToBounds = true
            if defaultsLang.string(forKey: "text_email") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "text_email")!
                print("lg:\(lg)")
                email.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
                
                print("email placeholder comming here")
                
            }
            else{
                print("coiming to else part login")
                
                email.attributedPlaceholder = NSAttributedString(string:"Enter your email Id", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
                
            }
            
            //  animateViewMoving(true, moveValue: 100)
            return
        }
        
        
        if textField == password {
            
            pass_view.backgroundColor = UIColor.gray
            //            border1.borderColor = UIColor.gray.cgColor
            //            border1.frame = CGRect(x: 0, y: password.frame.size.height - width, width:  password.frame.size.width + 800, height: password.frame.size.height)
            //            border1.borderWidth = width
            //
            //            password.layer.addSublayer(border1)
            //            password.layer.masksToBounds = true
            if defaultsLang.string(forKey: "text_password") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let pw = defaultsLang.string(forKey: "text_password")!
                password.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
                
            }
            else{
                
                password.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
            }
            
            // animateViewMoving(true, moveValue: 100)
            return
        }
        
        
        
    }
    
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
}
