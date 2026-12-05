//
//  SignUpViewControllerLum.swift
//  Vishwam.tv
//
//  Created by Muvi on 01/12/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
import FBSDKLoginKit
import FBSDKCoreKit
//import NVActivityIndicatorView
import Firebase
import FirebaseInstanceID
import FirebaseMessaging
import Alamofire
class SignUpViewControllerLum: UIViewController,UITextFieldDelegate
{
    var deviceMsg: String = ""
    var getEmail: String = ""
    var getPwd: String = ""
    var getName: String = ""
    var getCountry: String = ""
    var getLang: String = ""
    
    var objectC = Controller()
    
    var token: String!
    
    @IBOutlet var confirmPass: UITextField!
    @IBOutlet weak var save: UIButton!
    @IBOutlet weak var passText: UITextField!
    @IBOutlet weak var emailText: UITextField!
    @IBOutlet weak var nameText: UITextField!
    @IBOutlet weak var profileImage: UIImageView!
    //
    @IBOutlet weak var already: UILabel!
    @IBOutlet weak var txtLastName: UITextField!
    //    @IBOutlet weak var lang: UITextField!
    //    @IBOutlet weak var contry: UITextField!
    //    @IBOutlet weak var contry: IQDropDownTextField!
    //    @IBOutlet weak var lang: IQDropDownTextField!
    var picker:DownPicker!
    @IBOutlet weak var signuwhfb: UIButton!
    var activityIndicator :NVActivityIndicatorView!
    
    @IBOutlet weak var logoOther: UIImageView!
    @IBOutlet weak var logoLumiere: UIImageView!
    @IBOutlet weak var deviderView: UIView!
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
    var con_code = "US"
    var langu_code = "ml"
    var name:String!
    var genre:String!
    var date:String!
    var story:String!
    var duration:String!
    var picker1:DownPicker!
    var mainPageComing = ""
    var typePPV:String!
    let loginManager = FBSDKLoginManager()
    var fb_userid:String!
    var fb_Name:String!
    var fb_email:String!
    
    var rating:String!
    var review:String!
    var showrating:Int!
    var alertUtility = AlertUtility()
    
    /////
    
    var langu = ["Malayalam","Tamil","Kannada","Telegu","Gujarathi","Bengali","Punjabi","Oriya"]
    
    let country = ["Afghanistan","Albania","Algeria","American samoa","Andorra","Angola","Anguilla","Antarctica","Antigua and barbuda","Argentina","Armenia","Aruba","Australia","Austria","Azerbaijan","Bahamas","Bahrain","Bangladesh","Barbados","Belarus","Belgium","Belize","Benin","Bermuda","Bhutan","Bolivia","Bosnia and herzegovina","Botswana","Bouvet island","Brazil","British indian ocean territory","Brunei darussalam","Bulgaria","Burkina faso","Burundi","Cambodia","Cameroon","Canada","Cape verde","Cayman islands","Central african republic","Chad","Chile","China","Christmas island","Cocos (keeling) islands","Colombia","Comoros","Congo","Congo, the democratic republic of the","Cook islands","Costa rica","Cote d ivoire","Croatia","Cuba","Cyprus","Czech republic","Denmark","Djibouti","Dominica","Dominican republic","East timor","Ecuador","Egypt","El salvador","Equatorial guinea","Eritrea","Estonia","Ethiopia","Falkland islands (malvinas)","Faroe islands","Fiji","Finland","France","French guiana","French polynesia","French southern territories","Gabon","Gambia","Georgia","Germany","Ghana","Gibraltar","Greece","Greenland","Grenada","Guadeloupe","Guam","Guatemala","Guinea","Guinea-bissau","Guyana","Haiti","Heard island and mcdonald islands","Holy see (vatican city state)","Honduras","Hong kong","Hungary","Iceland","India","Indonesia","Iran, islamic republic of","Iraq","Ireland","Israel","Italy","Jamaica","Japan","Jordan","Kazakstan","Kenya","Kiribati","Korea democratic peoples republic of","Korea republic of","Kuwait","Kyrgyzstan","Lao peoples democratic republic","Latvia","Lebanon","Lesotho","Liberia","Libyan arab jamahiriya","Liechtenstein","Lithuania","Luxembourg","Macau","Macedonia, the former yugoslav republic of","Madagascar","Malawi","Malaysia","Maldives","Mali","Malta","Marshall islands","Martinique","Mauritania","Mauritius","Mayotte","Mexico","Micronesia, federated states of","Moldova, republic of","Monaco","Mongolia","Montserrat","Morocco","Mozambique","Myanmar","Namibia","Nauru","Nepal","Netherlands","Netherlands antilles","New caledonia","New zealand","Nicaragua","Niger","Nigeria","Niue","Norfolk island","Northern mariana islands","Norway","Oman","Pakistan","Palau","Palestinian territory, occupied","Panama","Papua new guinea","Paraguay","Peru","Philippines","Pitcairn","Poland","Portugal","Puerto rico","Qatar","Reunion","Romania","Russian federation","Rwanda","Saint helena","Saint kitts and nevis","Saint lucia","Saint pierre and miquelon","Saint vincent and the grenadines","Samoa","San marino","Sao tome and principe","Senegal","Saudi arabia","Seychelles","Sierra leone","Singapore","Slovakia","Slovenia","Solomon islands","Somalia","South africa","South georgia and the south sandwich islands","Spain","Sri lanka","Sudan","Suriname","Svalbard and jan mayen","Sweden","Swaziland","Switzerland","Syrian arab republic","Taiwan, province of china","Tajikistan","Tanzania, united republic of","Thailand","Togo","Tokelau","Tonga","Trinidad and tobago","Tunisia","Turkey","Turkmenistan","Turks and caicos islands","Tuvalu","Uganda","Ukraine","United arab emirates","United kingdom",
                   "United states","United states minor outlying islands","Uruguay","Uzbekistan","Vanuatu","Venezuela","Viet nam","Virgin islands, british","Virgin islands, u.s.","Wallis and futuna","Western sahara","Yemen","Yugoslavia","Zambia","Zimbabwe"]
    
    var lang_code = ["ml","ta","kn","te","gu","bn","ma","or"]
    
    var country_code = ["AF",
                        "AL",
                        "DZ",
                        "AS",
                        "AD",
                        "AO",
                        "AI",
                        "AQ",
                        "AG",
                        "AR",
                        "AM",
                        "AW",
                        "AU",
                        "AT",
                        "AZ",
                        "BS",
                        "BH",
                        "BD",
                        "BB",
                        "BY",
                        "BE",
                        "BZ",
                        "BJ",
                        "BM",
                        "BT",
                        "BO",
                        "BA",
                        "BW",
                        "BV",
                        "BR",
                        "IO",
                        "BN",
                        "BG",
                        "BF",
                        "BI",
                        "KH",
                        "CM",
                        "CA",
                        "CV",
                        "KY",
                        "CF",
                        "TD",
                        "CL",
                        "CN",
                        "CX",
                        "CC",
                        "CO",
                        "KM",
                        "CG",
                        "CD",
                        "CK",
                        "CR",
                        "CI",
                        "HR",
                        "CU",
                        "CY",
                        "CZ",
                        "DK",
                        "DJ",
                        "DM",
                        "DO",
                        "TL",
                        "EC",
                        "EG",
                        "SV",
                        "GQ",
                        "ER",
                        "EE",
                        "ET",
                        "FK",
                        "FO",
                        "FJ",
                        "FI",
                        "FR",
                        "GF",
                        "PF",
                        "TF",
                        "GA",
                        "GM",
                        "GE",
                        "DE",
                        "GH",
                        "GI",
                        "GR",
                        "GL",
                        "GD",
                        "GP",
                        "GU",
                        "GT",
                        "GN",
                        "GW",
                        "GY",
                        "HT",
                        "HM",
                        "VA",
                        "HN",
                        "HK",
                        "HU",
                        "IS",
                        "IN",
                        "ID",
                        "IR",
                        "IQ",
                        "IE",
                        "IL",
                        "IT",
                        "JM",
                        "JP",
                        "JO",
                        "KZ",
                        "KE",
                        "KI",
                        "KP",
                        "KR",
                        "KW",
                        "KG",
                        "LA",
                        "LV",
                        "LB",
                        "LS",
                        "LR",
                        "LY",
                        "LI",
                        "LT",
                        "LU",
                        "MO",
                        "MK",
                        "MG",
                        "MW",
                        "MY",
                        "MV",
                        "ML",
                        "MT",
                        "MH",
                        "MQ",
                        "MR",
                        "MU",
                        "YT",
                        "MX",
                        "FM",
                        "MD",
                        "MC",
                        "MN",
                        "MS",
                        "MA",
                        "MZ",
                        "MM",
                        "NA",
                        "NR",
                        "NP",
                        "AN",
                        "AN",
                        "NC",
                        "NZ",
                        "NI",
                        "NE",
                        "NG",
                        "NU",
                        "NF",
                        "MP",
                        "NO",
                        "OM",
                        "PK",
                        "PW",
                        "PS",
                        "PA",
                        "PG",
                        "PY",
                        "PE",
                        "PH",
                        "PN",
                        "PL",
                        "PT",
                        "PR",
                        "QA",
                        "RE",
                        "RO",
                        "RU",
                        "RW",
                        "SH",
                        "KN",
                        "LC",
                        "PM",
                        "VC",
                        "WS",
                        "SM",
                        "ST",
                        "SN",
                        "SA",
                        "SC",
                        "SL",
                        "SG",
                        "SK",
                        "SI",
                        "SB",
                        "SO",
                        "ZA",
                        "GS",
                        "ES",
                        "LK",
                        "SD",
                        "SR",
                        "SJ",
                        "SE",
                        "SZ",
                        "CH",
                        "SY",
                        "TW",
                        "TJ",
                        "TZ",
                        "TH",
                        "TG",
                        "TK",
                        "TO",
                        "TT",
                        "TN",
                        "TR",
                        "TM",
                        "TC",
                        "TV",
                        "UG",
                        "UA",
                        "AE",
                        "UK",
                        "US",
                        "UM",
                        "UY",
                        "UZ",
                        "VU",
                        "VE",
                        "VN",
                        "VG",
                        "VI",
                        "WF",
                        "EH",
                        "YE",
                        "YU",
                        "ZM",
                        "ZW"]
    
    /////
    //    var authToken:String = "bdc16cd1e24873d217e50af3ee230238"
    //    var appBaseUrl = "http://www.studio.muvi.com/rest/"
    
    var button2: UIBarButtonItem!

    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    let defaultsLang = UserDefaults.standard
    override func canAutoRotate() -> Bool {
        return false
    }
    //fb register start
    
    
    //fb end
    func doneClicked()
    {
        self.view.endEditing(true)
    }
    
    @IBOutlet weak var log: UIButton!
    override func viewDidLoad() {
        
        super.viewDidLoad()
        self.logoLumiere.isHidden = true
        self.logoOther.isHidden = true
        self.deviderView.backgroundColor = UIColor.buttonColor()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        token = FIRInstanceID.instanceID().token()
        print("token:\(String(describing: token))")
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        self.navigationController?.navigationBar.isTranslucent = false
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        if let s = UserDefaults.standard.string(forKey: "btn_register"){
            self.navigationItem.title = s
        }else{
            self.navigationItem.title = "Register"
        }
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(SignUpViewControllerLum.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        
        self.nameText.delegate = self
        self.emailText.delegate = self
        self.passText.delegate = self
        self.confirmPass.delegate = self
        self.txtLastName.delegate = self
        
        self.nameText.font = UIFont.normalText()
        self.emailText.font = UIFont.normalText()
        self.passText.font = UIFont.normalText()
        self.confirmPass.font = UIFont.normalText()
        self.already.font = UIFont.lblNormal()
        self.txtLastName.font = UIFont.normalText()
        
        //added by dipya for tags
        self.nameText.accessibilityIdentifier = "name"
        
        //added by dipya for tags
        self.emailText.accessibilityIdentifier = "email"
        
        //added by dipya for tags
        self.passText.accessibilityIdentifier = "pwd"
        
        //added by dipya for tags
        self.confirmPass.accessibilityIdentifier = "confirm_pass"
        
//        //added by dipya for tags
//        self.lang.accessibilityLabel = "lang_tag"
//        
//        //added by dipya for tags
//        self.contry.accessibilityLabel = "country_tag"
        
        self.save.titleLabel?.font = UIFont.btnSignIn()//UIFont.btnTitleLabel()
        self.log.titleLabel?.font = UIFont.btnTitleLabel()
        
        //added by dipya for tags
        self.save.accessibilityIdentifier = "register"
        
        //added by dipya for tags
        self.log.accessibilityIdentifier = "login"
        
        let border = CALayer()
        let border1 = CALayer()
        let border2 = CALayer()
        let border3 = CALayer()
        let border4 = CALayer()
        
        
        let width = CGFloat(1.0)
        if targetName == "Lumiere" {
            border.borderColor = UIColor.indicatorColor().cgColor
            border1.borderColor = UIColor.indicatorColor().cgColor
            border2.borderColor = UIColor.indicatorColor().cgColor
            border3.borderColor = UIColor.indicatorColor().cgColor
            border4.borderColor = UIColor.indicatorColor().cgColor
        }
        else{
            
            border.borderColor = UIColor.darkGray.cgColor
            border1.borderColor = UIColor.darkGray.cgColor
            border2.borderColor = UIColor.darkGray.cgColor
            border3.borderColor = UIColor.darkGray.cgColor
            border4.borderColor = UIColor.darkGray.cgColor
            
        }

        
        
        border.frame = CGRect(x: 0, y: nameText.frame.size.height - width, width:  800, height: nameText.frame.size.height)
        
        border1.frame = CGRect(x: 0, y: emailText.frame.size.height - width, width:  800, height: emailText.frame.size.height)
        
        border2.frame = CGRect(x: 0, y: passText.frame.size.height - width, width:  800, height: passText.frame.size.height)
        
        border3.frame = CGRect(x: 0, y: confirmPass.frame.size.height - width, width:  800, height: confirmPass.frame.size.height)
        
        border4.frame = CGRect(x: 0, y: txtLastName.frame.size.height - width, width:  800, height: nameText.frame.size.height)
        
        //   border5.frame = CGRect(x: 0, y: lang.frame.size.height - width, width:  800, height: lang.frame.size.height)
        
        border.borderWidth = width
        border1.borderWidth = width
        border2.borderWidth = width
        border3.borderWidth = width
        border4.borderWidth = width
        //  border5.borderWidth = width
        
        nameText.layer.addSublayer(border)
        nameText.layer.masksToBounds = true
        
        emailText.layer.addSublayer(border1)
        emailText.layer.masksToBounds = true
        
        passText.layer.addSublayer(border2)
        passText.layer.masksToBounds = true
        
        confirmPass.layer.addSublayer(border3)
        confirmPass.layer.masksToBounds = true
        
        self.txtLastName.layer.addSublayer(border4)
        self.txtLastName.layer.masksToBounds = true
        
        //        contry.layer.addSublayer(border4)
        //        contry.layer.masksToBounds = true
        //
        //        lang.layer.addSublayer(border5)
        //        lang.layer.masksToBounds = true
        
        //self.myScrollView.contentSize =  CGSize(320, 1500);
        
        nameText.attributedPlaceholder = NSAttributedString(string:"Enter your name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        emailText.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        passText.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        confirmPass.attributedPlaceholder = NSAttributedString(string:"Confirm Password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        
        
        //indicator
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.save.layer.cornerRadius = 2.0
        self.save.clipsToBounds = true
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .ballClipRotate, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        let defaultsLang = UserDefaults.standard
        
        
        if let co = self.defaultsLang.string(forKey: "login"){
            self.log.setTitle(co, for: .normal)
        }else{
            self.log.setTitle("Login", for: .normal)
        }
        if let con = self.defaultsLang.string(forKey: "already_member"){
            self.already.text = con // " " + "?"
        }else{
            self.already.text = "ALREADY A MEMBER" //+  " " + "?"
        }
        
        self.already.textColor = UIColor.hintcolor()
        
        nameText.font = UIFont.btnTitleLabel()
        emailText.font = UIFont.btnTitleLabel()
        passText.font = UIFont.btnTitleLabel()
        confirmPass.font = UIFont.btnTitleLabel()
        self.txtLastName.font = UIFont.btnTitleLabel()
        
        if self.defaultsLang.string(forKey: "name_hint") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let lg = defaultsLang.string(forKey: "first_name")!
            print("lg:\(lg)")
            nameText.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            print("email placeholder comming here")
            
        }
        else{
            print("coiming to else part login")
            
            nameText.attributedPlaceholder = NSAttributedString(string:"First Name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        //For Last name
        if let con = UserDefaults.standard.string(forKey: "last_name")
        {
            txtLastName.attributedPlaceholder = NSAttributedString(string:con, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }else{
            txtLastName.attributedPlaceholder = NSAttributedString(string:"Last Name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        
        if self.defaultsLang.string(forKey: "text_email") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let lg = defaultsLang.string(forKey: "text_email")!
            print("lg:\(lg)")
            emailText.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            print("email placeholder comming here")
            
        }
        else{
            print("coiming to else part login")
            
            emailText.attributedPlaceholder = NSAttributedString(string:"Enter your emailId", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        
        if self.defaultsLang.string(forKey: "text_password") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let pw = defaultsLang.string(forKey: "text_password")!
            passText.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        else{
            
            passText.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        
        
        if self.defaultsLang.string(forKey: "btn_register") != nil {
    
            self.save.setTitle(defaultsLang.string(forKey:"btn_register")!, for: .normal)
            self.save.setTitleColor(UIColor.buttonTextColor(), for: .normal)
            
        }
        else{
            
            print("sign_in text comming here else")
            
            self.save.setTitle("Register", for: .normal)
            self.save.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        }
        
        
        
        
        if self.defaultsLang.string(forKey: "confirm_password") != nil {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.confirmPass.attributedPlaceholder = NSAttributedString(string:defaultsLang.string(forKey:"confirm_password")!, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            
        }
        else{
            print("forgot password text comming here else")
            
            self.confirmPass.attributedPlaceholder = NSAttributedString(string:"Confirm Password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            
        }
        
       
       // self.save.setTitleColor(UIColor.white, for: .normal)
        self.save.backgroundColor = UIColor.buttonColor()
        self.save.titleLabel?.font = UIFont.btnTitleLabel()
        self.log.setTitleColor(UIColor.linkcolor(), for: .normal)
        self.log.titleLabel?.font = UIFont.btnTitleLabel()
        self.nameText.textColor = UIColor.textColor()
        self.emailText.textColor = UIColor.textColor()
        self.passText.textColor = UIColor.textColor()
        self.confirmPass.textColor = UIColor.textColor()
        self.txtLastName.textColor = UIColor.textColor()
        
        
        //add by dipya for target
        
        
        if(targetName == "Lumiere") {
            
         self.logoLumiere.isHidden = false
         self.logoOther.isHidden = true
            
        }
        else
        {
            self.logoLumiere.isHidden = true
            self.logoOther.isHidden = false
            self.deviderView.isHidden = true
        }
        
        
    }
    
    
    
    

 
    //space restriction in textfield
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        //        let string = oldPassword.text
        //        let stringConfText = newPassword.text
        
        if (textField == passText || textField == confirmPass || textField == emailText) {
            
            if (string == " ") {
                return false
            }
            //        if (stringConfText == " ") {
            //            return false
            //        }
            
        }
        
        return true
    }
    //space restriction in textfield
    
    
    
    
    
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
            self.dismiss(animated: false, completion: nil)
            
        })
        
    }
    
    @objc func dissmissKeyboard()
    {
        self.view.endEditing(true)
    }
    
    @IBAction func backButton(_ sender: AnyObject)
    {
        
        self.dismiss(animated: true, completion: nil)
        
    }
    
    
    /// goSignIn
    ///
    /// - Parameter sender: AnyObject
    @IBAction func goSignIn(_ sender: AnyObject) {
        
        print("here its is:- \(mainPageComing)")
        if self.mainPageComing == "mainPage"{
            
            //self.dismiss(animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            
            
            let navigationController = UINavigationController(rootViewController: destination)
            present(navigationController, animated: true, completion: nil)
            
        }
            
        else if self.mainPageComing == "detailspage"{
            
            
            //self.dismiss(animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            
            
            //  navigationController?.pushViewController(destination, animated: true)
            let navigationController = UINavigationController(rootViewController: destination)
            present(navigationController, animated: true, completion: nil)
            // self.dismiss(animated: true, completion: nil)
            
            
            // self.dismiss(animated: true, completion: nil)
        }
        else if self.mainPageComing == "MyFev"{
            
            
            //self.dismiss(animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            //  navigationController?.pushViewController(destination, animated: true)
            let navigationController = UINavigationController(rootViewController: destination)
            present(navigationController, animated: true, completion: nil)
            // self.dismiss(animated: true, completion: nil)
            
            
            // self.dismiss(animated: true, completion: nil)
        }
        else if self.mainPageComing == "MyFevSing"{
            
            
            //self.dismiss(animated: true, completion: nil)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            //  navigationController?.pushViewController(destination, animated: true)
            let navigationController = UINavigationController(rootViewController: destination)
            present(navigationController, animated: true, completion: nil)
            // self.dismiss(animated: true, completion: nil)
            
            
            // self.dismiss(animated: true, completion: nil)
        }
            
        else{
            self.dismiss(animated: true, completion: nil)
        }
        
        
        
    }
    
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        
        let nav = self.navigationController?.navigationBar
        nav?.tintColor = UIColor.navBarItemColorChange()
        nav?.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.navBarItemColorChange()]
        
        if UserDefaults.standard.string(forKey: "Keylogin") == "YES"
        {
            self.detailsPAge()
        }
        
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
    }
    
    
    
    
    
    /// detailsPAge : going to details page
    func detailsPAge()
    {
        if self.mainPageComing == "mainPage"
        {
            
            
            
            self.dismiss(animated: false, completion: nil)
            
        }
            
        else
        {
            
            if self.mainPageComing == "viewAll"
            {
                
                var _:UIViewController = self.presentingViewController!
                self.dismiss(animated: false, completion:nil)
                
            }
            else{
                
                if self.mainPageComing == "episodeList"
                {
                    var _:UIViewController = self.presentingViewController!
                    self.dismiss(animated: false, completion: nil)
                }
                else
                {
                    if self.mainPageComing == "episodeDetailsSignle"
                    {
                        var _:UIViewController = self.presentingViewController!
                        self.dismiss(animated: false, completion: nil)
                    }
                    else
                    {
                        if self.mainPageComing == "MyFev"
                        {
                            
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingle"), object: nil)
                            
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                            
                            
                            //                            var viewCon:UIViewController = self.presentingViewController!
                            //
                            //                            self.dismiss(animated: true, completion:{
                            //
                            //                                var destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                            //
                            //                                destination?.content_types_id = self.content_types_id
                            //                                destination?.permalink = self.permalink
                            //
                            //                                destination?.isPPV = self.isPPV
                            //                                destination?.muvi_uniq_id = self.muvi_uniq_id
                            //                                destination?.movie_stream_uniq_id = self.movie_stream_Id
                            //                                destination?.poster = self.poster
                            //                                destination?.searchComeing = "MyFev"
                            //                                destination?.censorRationg = self.censorRationg
                            //                                destination?.name = self.name
                            //                                destination?.genre = self.genre
                            //                                destination?.story = self.story
                            //                                destination?.videoDurations = self.duration
                            //                                destination?.releaseDate = self.date
                            //                                destination?.season_id = ""
                            //
                            //                                destination?.rating = self.rating
                            //                                destination?.reviews = self.review
                            //                                destination?.showrating = self.showrating
                            //
                            //                                let navigationController = ActionBarNavController(rootViewController: destination!)
                            //
                            //                                viewCon.present(navigationController, animated: false, completion: nil)
                            
                            //                            })
                        }
                        else if self.mainPageComing == "MyFevAudio"
                        {
                            
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingleAudio"), object: nil)
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                            
                            
                        }
                        else if self.mainPageComing == "MyFevSing"
                        {
                            
                            
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavMultiPart"), object: nil)
                            
                           
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                        }
                            
                        else{
                            
                            
                            let viewCon:UIViewController = self.presentingViewController!
                            
                            self.dismiss(animated: true, completion:{
                                
                                let destination = self.storyboard!.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                                
                                destination?.content_types_id = self.content_types_id
                                destination?.permalink = self.permalink
                                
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
                                    
                                    destination?.rating = self.rating
                                    destination?.reviews = self.review
                                    destination?.showrating = self.showrating
                                    
                                }
                                else
                                {
                                    destination?.isPPV = self.isPPV
                                    destination?.muvi_uniq_id = self.muvi_uniq_id
                                    destination?.movie_stream_uniq_id = self.movie_stream_Id
                                    destination?.poster = self.poster
                                    destination?.searchComeing = "detailsPagePlay"
                                    destination?.censorRationg = self.censorRationg
                                    destination?.name = self.name
                                    destination?.genre = self.genre
                                    destination?.story = self.story
                                    destination?.videoDurations = self.duration
                                    destination?.releaseDate = self.date
                                    destination?.season_id = ""
                                    
                                    destination?.rating = self.rating
                                    destination?.reviews = self.review
                                    destination?.showrating = self.showrating
                                }
                                let navigationController = ActionBarNavController(rootViewController: destination!)
                                
                                viewCon.present(navigationController, animated: false, completion: nil)
                                
                            })
                        }
                    }
                }
            }
        }
    }
    
    
    
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool // called when 'return' key pressed. return NO to ignore.
    {
        textField.resignFirstResponder()
        return true;
    }
    
    /// signUP : SignUp Function
    ///
    /// - Parameter sender: AnyObject
    @IBAction func signUP(_ sender: AnyObject)
    {
       
        
//        UIView.animate(withDuration: 0.2 ,
//                       animations: {
//                        bt.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
//                        self.save.backgroundColor = UIColor.buttonSelectColor()
//        },
//                       completion: { finish in
//                        UIView.animate(withDuration: 0.2, animations: {
//                            bt.transform = CGAffineTransform.identity
//                            self.save.backgroundColor = UIColor.buttonColor()
//                            
//                        })
//        })
//        
        nameText.resignFirstResponder()
        emailText.resignFirstResponder()
        passText.resignFirstResponder()
        confirmPass.resignFirstResponder()
        
        
        
        
        //enter your name validation
        if (self.nameText.text?.trimmingCharacters(in: .whitespaces).isEmpty)!{
            
            shakeView(nameText)
            if self.defaultsLang.string(forKey: "first_name") != nil {
                
                
                let lg = defaultsLang.string(forKey: "first_name")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "First Name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            return
        }
        //enter your name validation
        
        //enter your name validation
        if (self.txtLastName.text?.hasPrefix(" "))! || (self.txtLastName.text?.hasSuffix(" "))! || self.txtLastName.text!.isEmpty{
            
            shakeView(nameText)
            if self.defaultsLang.string(forKey: "first_name") != nil {
                
                
                let lg = defaultsLang.string(forKey: "last_name")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Last Name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            return
        }
        
        
        
        if self.validateEmail(emailText.text!) == false
        {
            shakeView(emailText)
            //JLToast.makeText("Please fill up a valid email address.", duration: 1).show()
            if self.defaultsLang.string(forKey: "text_email") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "text_email")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your emailId.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            
            return
        }
        if passText.text!.isEmpty  {
            shakeView(passText)
            //JLToast.makeText("Password is required.", duration: 1).show()
            if self.defaultsLang.string(forKey: "text_password") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "text_password")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Password is required.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            return
        }
        if confirmPass.text!.isEmpty  {
            shakeView(confirmPass)
            //JLToast.makeText("Reset Password is required.", duration: 1).show()//valid_confirm_password
            if self.defaultsLang.string(forKey: "valid_confirm_password") != nil {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "valid_confirm_password")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Please enter confirm password.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            return
        }
        if(passText.text != confirmPass.text)
        {
            shakeView(passText)
            //JLToast.makeText("Password should match.", duration: 1).show()//password_donot_match
            if self.defaultsLang.string(forKey: "password_donot_match") != nil  {
                
                //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                
                let lg = defaultsLang.string(forKey: "password_donot_match")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Passwords do not match.",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            
            return
        }
        if Reachability.isConnectedToNetwork() == true {
            self.view.addSubview(activityIndicator)
            activityIndicator.startAnimating()
            self.registerUser()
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
    
    
    
    
    /// registerUser : for Registration
    func registerUser()
    {
        
        
        self.getEmail = self.emailText.text!
        self.getPwd = self.passText.text!
        self.getName = self.nameText.text!
        print(self.getName)
        print(self.txtLastName.text!)
        self.activityIndicator.startAnimating()
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        self.objectC.getRegistered(["authToken": self.appd.authToken,"email":self.getEmail,"password":self.getPwd,"name":self.getName,"custom_last_name":self.txtLastName.text!,"custom_country":self.getCountry,"custom_languages":self.getLang, "device_id":deviceID,"google_id":self.token,"device_type":"2"], url:self.appd.appBaseUrl +  "registerUser") { (succeeded: Bool, msg: String) -> () in
            
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                //    self.activityIndicator.stopAnimation()
                
                if(!succeeded){
                    self.activityIndicator.stopAnimating()
                    
                    if msg == "logout"{
                        
                        
                        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                        let destination = storyboard.instantiateViewController(withIdentifier: "LogoutPopup") as! LogoutPopup
                        
                        destination.registeredemail = self.getEmail
                        destination.getEmail = self.getEmail
                        destination.getPwd = self.getPwd
                        destination.getName = self.getName
                        destination.getCountry = self.getCountry
                        destination.getLang = self.getLang
                        destination.fromPage = "signup"
                        
                        self.present(destination, animated: false, completion: {
                            self.activityIndicator.stopAnimating()
                        })
                        
                    }
                    else if msg == "422"{
                        //email_exists
                        if let con = UserDefaults.standard.string(forKey: "email_exists")
                        {
                            self.view.makeToast(message: con,duration: 5.0,
                                                backgroundColor: nil,
                                                messageColor: UIColor.toast_message_Color())
                        }else
                        {
                            self.view.makeToast(message: "Email already exists",duration: 5.0,
                                                backgroundColor: nil,
                                                messageColor: UIColor.toast_message_Color())
                        }
                    }
                    else if msg == "Authentication Failure"{
                        //error_in_registration
                        if self.defaultsLang.string(forKey: "error_in_registration") != nil {
                            
                            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
                            
                            let lg = self.defaultsLang.string(forKey: "error_in_registration")!
                            print("lg:\(lg)")
                            
                            self.view.makeToast(message: lg,duration: 5.0,
                                                backgroundColor: nil,
                                                messageColor: UIColor.toast_message_Color())
                        }
                        else{
                            self.view.makeToast(message: "Error in registration.",duration: 5.0,
                                                backgroundColor: nil,
                                                messageColor: UIColor.toast_message_Color())
                        }
                    }
                    else{
                        self.view.makeToast(message: msg,duration: 5.0,
                                            backgroundColor: nil,
                                            messageColor: UIColor.toast_message_Color())
                    }
                    
                    
                    
                }
                else
                {
                    
                    self.activityIndicator.stopAnimating()
                    if let deviceRestrict = UserDefaults.standard.string(forKey: "deviceRestrict"){
                        
                        if deviceRestrict == "1" {
                            self.checkDevice()
                        }
                        else{
                            let notificationName = Notification.Name("startPlaying")
                            
                            self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
                        }
                        
                    }
                    
                }
            })
        }
    }
    
    
    /*----------------------------
     Santanu create this code for device management on may 12,2017
     ------------------------------*/
    
    ///device mngmnt
    
    /*
     
     if dictionary["code"] as? Int == 200
     {
     //is_login
     
     let notificationName = Notification.Name("startPlaying")
     
     self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
     }
     else if dictionary["code"] as? Int == 450 {
     
     self.deviceMsg = (dictionary["msg"] as? String)!
     
     UserDefaults.standard.removeObject(forKey: "Keylogin")
     UserDefaults.standard.removeObject(forKey: "id")
     UserDefaults.standard.removeObject(forKey: "registeredemail")
     UserDefaults.standard.removeObject(forKey: "subscribed")
     UserDefaults.standard.removeObject(forKey: "loginDate")
     print("Logout called device management")
     
     self.logout()
     
     }
     
     */
    
    ///device mngmnt
    
    /// getUniqueDeviceIdentifierAsString : Getting Unique device Identification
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
    
    
    /// checkDevice : Checking Devide info
    func checkDevice(){
        //var device_info = UIDevice.current.name
        let systemVersion = UIDevice.current.systemVersion
        let modelName = UIDevice.current.deviceType
        let defaults = UserDefaults.standard
        let useridnew = defaults.string(forKey: "id")
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        let device_info = modelName.displayName + "," + "iOS Version " + systemVersion
        
        print(device_info)
        self.token = FIRInstanceID.instanceID().token()
        print("userid:\(useridnew!)")
        print("device_info:\(device_info)")
        print("device:\(deviceID)")
        print("token:\(String(describing: self.token))")
        
        //////////////////////////
        self.objectC.checkDevice(params: ["authToken":self.appd.authToken,"user_id":useridnew!, "device_info":device_info ,"google_id": self.token,"device_type": "2", "lang_code":"en","device":deviceID], url: self.appd.appBaseUrl + "CheckDevice") {
            (succeeded: Bool, msg: String) -> () in
            
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    //    alert.show()
                    self.activityIndicator.stopAnimating()
                    if msg == "notloggedin"{
                        
                        UserDefaults.standard.removeObject(forKey: "Keylogin")
                        UserDefaults.standard.removeObject(forKey: "id")
                        UserDefaults.standard.removeObject(forKey: "registeredemail")
                        UserDefaults.standard.removeObject(forKey: "subscribed")
                        UserDefaults.standard.removeObject(forKey: "loginDate")
                        self.logout()
                    }
                    else{
                        if let c = UserDefaults.standard.string(forKey: "no_internet_connection"){
                           
                            self.alertUtility.showAlertDefault(vc: self, message: c)
                        }
                        else{

                            self.alertUtility.showAlertDefault(vc: self, message: "No Internet connection")
                        }
                        
                    }
                    
                }
                else
                {
                    self.activityIndicator.stopAnimating()
                    
                    if msg == "success"{
                        
                        let notificationName = Notification.Name("startPlaying")
                        
                        self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
                        
                    }
                    else{
                        
                        self.deviceMsg = msg
                        UserDefaults.standard.removeObject(forKey: "Keylogin")
                        UserDefaults.standard.removeObject(forKey: "id")
                        UserDefaults.standard.removeObject(forKey: "registeredemail")
                        UserDefaults.standard.removeObject(forKey: "subscribed")
                        UserDefaults.standard.removeObject(forKey: "loginDate")
                        self.logout()
                    }
                    
                    
                }
                
            })
        }
        
        
    }
    
   
    /// logout : Logout Function
    func logout()
    {
        
        let defaults = UserDefaults.standard
        
        let login_history_id = defaults.string(forKey: "login_history_id")
        
        print("login_history:\(String(describing: login_history_id))")
        
        self.objectC.callLogOut(["authToken": self.appd.authToken,"login_history_id":login_history_id!], url: self.appd.appBaseUrl + "logout") {
            
            (succeeded: Bool, msg: String) -> () in
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded){
                    
                }
                else
                {
                    
                    self.alertUtility.showAlertDefault(vc: self, message: self.deviceMsg)

                    
                }
                
            })
        }
        
    }
    
    
    
    
    /////////////////////
    
    
    
    
    /// shakeView : textfield shake animation
    ///
    /// - Parameter sender: UITextField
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
    
    func validateEmail(_ candidate: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,6}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: candidate)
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
    
    /// signupfb : facebook signup Button
    ///
    /// - Parameter sender: Any
    @IBAction func signupfb(_ sender: Any) {
        
        
        loginManager.logIn(withReadPermissions: ["public_profile", "email", "user_friends"], from: self) { (result, error) in
            
            if error != nil
            {
                print("error occured with login \(String(describing: error?.localizedDescription))")
            }
                
            else if (result?.isCancelled)!
            {
                print("login canceled")
            }
                
            else
            {
                let graphRequest : FBSDKGraphRequest = FBSDKGraphRequest(graphPath: "me", parameters: ["fields": "name,email,id"])
                graphRequest.start(completionHandler: { (connection, result, error) -> Void in
                    if ((error) != nil)
                    {
                        // Process error
                        print("Error: \(String(describing: error))")
                    }
                    else
                    {
                        
                        print(result as Any)
                        self.activityIndicator.startAnimating()
                        let defaults = UserDefaults.standard
                        defaults.setValue("true", forKey: "FacebookLoginSuccess")
                        defaults.synchronize()
                        let userName = result as? NSDictionary
                        if let con = userName?["name"] as? String
                        {
                            self.fb_Name = con
                        }
                        if let con = userName?["id"] as? String
                        {
                            self.fb_userid = con
                        }
                        if let con = userName?["email"] as? String
                        {
                            self.fb_email = con
                        }
                        
                        self.getFBUserData()
                    }
                })
            }
        }
        
    }
    
    
    
    
    /// getFBUserData : getting Facebook Data
    func getFBUserData()
    {
        
        UIApplication.shared.beginIgnoringInteractionEvents()
        print(self.fb_userid)
        print(self.fb_Name)
        print(self.fb_email)
        
        self.objectC.getSocialRegistered(["fb_userid":self.fb_userid,"name":self.fb_Name,"email":self.fb_email, "authToken": self.appd.authToken], url: self.appd.appBaseUrl +  "SocialAuth") { (succeeded: Bool, msg: String) -> () in
            
            
            DispatchQueue.main.async(execute: {
                UIApplication.shared.endIgnoringInteractionEvents()
                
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
                    
                    self.activityIndicator.stopAnimating()
                    if let deviceRestrict = UserDefaults.standard.string(forKey: "deviceRestrict"){
                        
                        if deviceRestrict == "1" {
                            self.checkDevice()
                        }
                        else{
                            let notificationName = Notification.Name("startPlaying")
                            
                            self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
                        }
                        
                    }
                }
            })
        }
    }
    
    
    //scrollling
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let border = CALayer()
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.indicatorColor().cgColor
        border.frame = CGRect(x: 0, y: nameText.frame.size.height - width, width:  nameText.frame.size.width + 800, height: nameText.frame.size.height)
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
        
        border.borderColor = UIColor.darkGray.cgColor
        border.frame = CGRect(x: 0, y: nameText.frame.size.height - width, width:  nameText.frame.size.width + 800, height: nameText.frame.size.height)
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
    
}
