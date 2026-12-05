//
//  SignUpViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 10/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
import FBSDKLoginKit
import FBSDKCoreKit
import Firebase
//import FirebaseInstanceID
import FirebaseMessaging
import Alamofire
import Muvi6APISDK

class SignUpViewController: UIViewController,UITextFieldDelegate
{
    @IBOutlet weak var buttonHeights: NSLayoutConstraint!
    @IBOutlet weak var buttonClose: UIButton!
    @IBOutlet weak var orView: UIStackView!
    @IBOutlet weak var orRightView: UIView!
    @IBOutlet weak var orLeftView: UIView!
    @IBOutlet weak var labelOr: UILabel!
    
    @IBOutlet weak var guestLoginButton: UIButton!
    var delegateLogin:AfterLoginProtocol?
    
    //passing value
    var reviewComing:String = ""
    var destination = ""
    var alertUtility = AlertUtility()
   
    
    var deviceMsg: String = ""
    var getEmail: String = ""
    var getPwd: String = ""
    var getName: String = ""
    var getCountry: String = ""
    var getLang: String = ""
    
    var objectC = Controller()
    
    var token: String!
    
    @IBOutlet weak var googlePlus: UIButton!
    @IBOutlet var confirmPass: UITextField!
    @IBOutlet weak var save: UIButton!
    @IBOutlet weak var passText: UITextField!
    @IBOutlet weak var emailText: UITextField!
    @IBOutlet weak var nameText: UITextField!
    @IBOutlet weak var profileImage: UIImageView!
    //
    @IBOutlet weak var already: CustomLabel!
    @IBOutlet weak var lang: UITextField!
    @IBOutlet weak var contry: UITextField!
    //    @IBOutlet weak var contry: IQDropDownTextField!
    //    @IBOutlet weak var lang: IQDropDownTextField!
    var picker:DownPicker!
    @IBOutlet weak var signuwhfb: UIButton!
    var activityIndicator :NVActivityIndicatorView!
    //    @IBOutlet weak var loginFromRegisterConstraint: NSLayoutConstraint!
    //    @IBOutlet weak var loginFromFBConstraint: NSLayoutConstraint!
    //    @IBOutlet weak var loginFromGoogleConstraint: NSLayoutConstraint!
    //    @IBOutlet weak var googleplusheightconstraint: NSLayoutConstraint!
    //    @IBOutlet weak var facebookheightconstrint: NSLayoutConstraint!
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
    let loginManager = LoginManager()
    var fb_userid:String!
    var fb_Name:String!
    var fb_email:String!
    
    var rating:String!
    var review:String!
    var showrating:Int!
    
    var button1: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // timer
    var timer:Timer?
    var isTokenSend:Bool = false
     var window: UIWindow!
    // token
    var controler = Muvi6ApiController()
    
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
        self.signuwhfb.isHidden = true
        self.googlePlus.isHidden = true
        self.navigationController?.isNavigationBarHidden = true
        
        //drop down for country and language
        
        self.picker = DownPicker(textField: self.contry, withData: self.country)
        
        self.contry.rightViewMode = .always
        let rightImageView = UIImageView(image: UIImage(named: "droparrow"))
        
        self.contry.rightView = rightImageView
        // Set rightview mode
        self.picker.addTarget(self, action: #selector(SignUpViewController.dp_Selected(_:)), for: .valueChanged)
        self.picker1 = DownPicker(textField: self.lang, withData: langu)
        
        self.lang.rightViewMode = .always
        let rightImageView1 = UIImageView(image: UIImage(named: "droparrow"))
        
        self.lang.rightView = rightImageView1
        
        self.picker1.addTarget(self, action: #selector(SignUpViewController.dp1_Selected(_:)), for: .valueChanged)
        
        //drop down for country and language
        
        
        
        //self.guestLoginButton.isHidden = true
        self.navigationController?.navigationBar.isTranslucent = false
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        //btn_register
        if let s = UserDefaults.standard.string(forKey: "btn_register"){
            self.title = s
        }else{
            self.title = "Register"
        }
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(dissmiss(_:)))
        
        //added by dipya for tags
        buttonClose.accessibilityIdentifier = "dismiss"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        self.nameText.delegate = self
        self.emailText.delegate = self
        self.passText.delegate = self
        self.confirmPass.delegate = self
        
        self.nameText.font = UIFont.normalText()
        self.emailText.font = UIFont.normalText()
        self.passText.font = UIFont.normalText()
        self.confirmPass.font = UIFont.normalText()
        self.already.font = UIFont.lblNormal()
        
        
        //added by dipya for tags
        self.nameText.accessibilityIdentifier = "name"
        
        //added by dipya for tags
        self.emailText.accessibilityIdentifier = "email"
        
        //added by dipya for tags
        self.passText.accessibilityIdentifier = "pwd"
        
        //added by dipya for tags
        self.confirmPass.accessibilityIdentifier = "confirm_pass"
        
        //added by dipya for tags
        self.lang.accessibilityIdentifier = "lang"
        
        //added by dipya for tags
        self.contry.accessibilityIdentifier = "country"
        
        
        self.save.titleLabel?.font = UIFont.btnSignIn()//UIFont.btnTitleLabel()
        self.log.titleLabel?.font = UIFont.btnTitleLabel()
        
        
        //added by dipya for tags
        self.save.accessibilityIdentifier = "register"
        
        //added by dipya for tags
        self.log.accessibilityIdentifier = "login"
        
        nameText.tintColor = .textColor()
        emailText.tintColor = .textColor()
        passText.tintColor = .textColor()
        confirmPass.tintColor = .textColor()
        contry.tintColor = .textColor()
        
        let border = CALayer()
        let border1 = CALayer()
        let border2 = CALayer()
        let border3 = CALayer()
        let border4 = CALayer()
        let border5 = CALayer()
        
        let width = CGFloat(1.0)
        
        border.borderColor = UIColor.hintcolor().cgColor
        border1.borderColor = UIColor.hintcolor().cgColor
        border2.borderColor = UIColor.hintcolor().cgColor
        border3.borderColor = UIColor.hintcolor().cgColor
        border4.borderColor = UIColor.hintcolor().cgColor
        border5.borderColor = UIColor.hintcolor().cgColor
        
        border.frame = CGRect(x: 0, y: nameText.frame.size.height - width, width:  800, height: nameText.frame.size.height)
        
        border1.frame = CGRect(x: 0, y: emailText.frame.size.height - width, width:  800, height: emailText.frame.size.height)
        
        border2.frame = CGRect(x: 0, y: passText.frame.size.height - width, width:  800, height: passText.frame.size.height)
        
        border3.frame = CGRect(x: 0, y: confirmPass.frame.size.height - width, width:  800, height: confirmPass.frame.size.height)
        
        border4.frame = CGRect(x: 0, y: contry.frame.size.height - width, width:  800, height: contry.frame.size.height)
        
        border5.frame = CGRect(x: 0, y: lang.frame.size.height - width, width:  800, height: lang.frame.size.height)
        
        border.borderWidth = width
        border1.borderWidth = width
        border2.borderWidth = width
        border3.borderWidth = width
        border4.borderWidth = width
        border5.borderWidth = width
        
        nameText.layer.addSublayer(border)
        nameText.layer.masksToBounds = true
        
        emailText.layer.addSublayer(border1)
        emailText.layer.masksToBounds = true
        
        passText.layer.addSublayer(border2)
        passText.layer.masksToBounds = true
        
        confirmPass.layer.addSublayer(border3)
        confirmPass.layer.masksToBounds = true
        
        contry.layer.addSublayer(border4)
        contry.layer.masksToBounds = true
        
        lang.layer.addSublayer(border5)
        lang.layer.masksToBounds = true
        
        //self.myScrollView.contentSize =  CGSize(320, 1500);
        
        nameText.attributedPlaceholder = NSAttributedString(string:"Enter your name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        emailText.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        passText.attributedPlaceholder = NSAttributedString(string:"Enter your password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        confirmPass.attributedPlaceholder = NSAttributedString(string:"Confirm password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        lang.attributedPlaceholder = NSAttributedString(string:"Malayalam", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        contry.attributedPlaceholder = NSAttributedString(string:"United states", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        
        //indicator
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.save.layer.cornerRadius = self.appd.radius
//        self.save.layer.borderColor = UIColor.textColor().cgColor
//        self.save.layer.borderWidth = 1.0
        self.save.clipsToBounds = true
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
        
        let defaultsLang = UserDefaults.standard
        
        let loginButton = UserDefaults.standard.string(forKey: "login") ?? "Login"
        let alreadyMemberText = UserDefaults.standard.string(forKey: "already_member") ?? "Already member ?"
        
        self.already.textColor = UIColor.hintcolor()
        
        //MARK: - Code for adding handler to Login Button
        let attributedString = NSMutableAttributedString(string: "\(alreadyMemberText) \(loginButton)", attributes: nil)
        let linkRange = NSMakeRange((alreadyMemberText.count+1), loginButton.count); // for the word "link" in the string above
        
        let linkAttributes: [NSAttributedString.Key : AnyObject] = [
            NSAttributedString.Key.foregroundColor : UIColor.buttonColor(),
            NSAttributedString.Key.font: UIFont.btnTitleLabel()]
        attributedString.setAttributes(linkAttributes, range:linkRange)
        
        self.already.attributedText = attributedString
        
        self.already.onCharacterTapped = { label, characterIndex in
            self.goSignIn(UIButton())
        }
        
        nameText.font = UIFont.btnTitleLabel()
        emailText.font = UIFont.btnTitleLabel()
        passText.font = UIFont.btnTitleLabel()
        confirmPass.font = UIFont.btnTitleLabel()
        
        if self.defaultsLang.string(forKey: "name_hint") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let lg = defaultsLang.string(forKey: "name_hint")!
            print("lg:\(lg)")
            nameText.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            print("email placeholder comming here")
            
        }
        else{
            print("coiming to else part login")
            
            nameText.attributedPlaceholder = NSAttributedString(string:"Enter your name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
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
            
            emailText.attributedPlaceholder = NSAttributedString(string:"Enter your email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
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
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.save.setTitle(defaultsLang.string(forKey:"btn_register")!, for: .normal)
            
        }
        else{
            print("sign_in text comming here else")
            
            self.save.setTitle("Register", for: .normal)
        }
        
        
        
        
        if self.defaultsLang.string(forKey: "confirm_password") != nil {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.confirmPass.attributedPlaceholder = NSAttributedString(string:defaultsLang.string(forKey:"confirm_password")!, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            
        }
        else{
            print("forgot password text comming here else")
            
            self.confirmPass.attributedPlaceholder = NSAttributedString(string:"Confirm password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
            
        }
        self.nameText.text = ""
        self.passText.text = ""
        self.emailText.text = ""
        self.confirmPass.text = ""
        
        self.signuwhfb.setTitle("", for: .normal)
        self.googlePlus.setTitle("", for: .normal)
        //self.googlePlus
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.save.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.save.backgroundColor = UIColor.buttonColor()
        self.log.setTitleColor(UIColor.buttonColor(), for: .normal)
        
        self.nameText.textColor = UIColor.textColor()
        self.emailText.textColor = UIColor.textColor()
        self.passText.textColor = UIColor.textColor()
        self.confirmPass.textColor = UIColor.textColor()
        
        self.signuwhfb.titleLabel?.font = UIFont.btnSignIn()
        self.googlePlus.titleLabel?.font = UIFont.btnSignIn()
        
//        self.guestLoginButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
//        self.guestLoginButton.backgroundColor = UIColor.buttonColor()
//        self.guestLoginButton.titleLabel?.font = UIFont.btnSignIn()
//        self.guestLoginButton.setTitle("Continue as a guest user", for: .normal)
        //add by dipya for target
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        if UserDefaults.standard.string(forKey: "fb_status") == "1"
        {
            self.signuwhfb.isHidden = true
            
        }
        else{
            self.signuwhfb.isHidden = true
        }
        if UserDefaults.standard.string(forKey: "google_status") == "1"
        {
            self.googlePlus.isHidden = true
        }
        else{
            self.googlePlus.isHidden = true
        }
        if UserDefaults.standard.string(forKey: "fb_status") == "0" && UserDefaults.standard.string(forKey: "google_status") == "0"{
            self.orView.isHidden = true
        }
        self.orView.isHidden = true
        self.orLeftView.backgroundColor = UIColor.textColor()
        self.orRightView.backgroundColor = UIColor.textColor()
        
        self.signuwhfb.accessibilityIdentifier = "register_facebook"
        self.googlePlus.accessibilityIdentifier = "register_google"
        self.buttonClose.contentEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        self.buttonClose.tintColor = UIColor.buttonColor().withAlphaComponent(0.60)
        self.buttonClose.addTarget(self, action: #selector(self.dissmiss(_:)), for: .touchUpInside)
        self.labelOr.text = UserDefaults.standard.string(forKey: "or") ?? "Or"
        self.labelOr.backgroundColor = .clear
        self.labelOr.font = UIFont.genereLabel()
        self.labelOr.textColor = .textColor()
        
        self.updateUI()
        
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.signuwhfb.layer.cornerRadius = self.signuwhfb.frame.height / 2
        self.signuwhfb.clipsToBounds = true
        self.signuwhfb.backgroundColor = UIColor.facebookButtonColor()
        self.signuwhfb.setFAText(prefixText: "", icon: FAType.FAFacebook,
                                 postfixText: "", size: 30, forState: .normal)
        self.signuwhfb.setFATitleColor(color: UIColor.white)
        
        self.googlePlus.layer.cornerRadius = self.googlePlus.frame.height / 2
        self.googlePlus.clipsToBounds = true
        self.googlePlus.backgroundColor = UIColor(hex: "#ffffff", alpha: 1.0)
        
        self.googlePlus.setFAText(prefixText: "", icon: FAType.FAGooglePlusOfficial,
                                  postfixText: "", size: 55, forState: .normal)
        self.googlePlus.setFATitleColor(color: UIColor.googleButtonColor())
        
        
    }
    override func viewWillAppear(_ animated: Bool) {
        
        let nav = self.navigationController?.navigationBar
        nav?.tintColor = UIColor.navBarItemColorChange()
        nav?.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.navBarItemColorChange()]
        
        
        //GIDSignIn.sharedInstance().uiDelegate = self
//        GIDSignIn.sharedInstance()?.presentingViewController = self
//        GIDSignIn.sharedInstance().delegate = self
        
        if UserDefaults.standard.string(forKey: "Keylogin") == "YES"
        {
            self.detailsPAge()
        }
        
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        
    }
    
    // MARK:- sign : Google signIn delegate methods
    /// - Parameter _ signIn: GIDSignIn
    /// - Parameter didSignInFor user: GIDGoogleUser
    /// - Parameter  withError error: Error
    /// - Returns: Void
//    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {
//
//        if let error = error {
//            print("\(error.localizedDescription)")
//            // [START_EXCLUDE silent]
//            NotificationCenter.default.post(
//                name: Notification.Name(rawValue: "ToggleAuthUINotification"), object: nil, userInfo: nil)
//            // [END_EXCLUDE]
//        } else {
//            // Perform any operations on signed in user here.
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
//
//
//        }
//    }
    
    
    
    
//    func sign(inWillDispatch signIn: GIDSignIn!, error: Error!) {
//        //        myActivityIndicator.stopAnimating()
//    }
    
    // Present a view that prompts the user to sign in with Google
//    func sign(_ signIn: GIDSignIn!, present viewController: UIViewController!) {
//        self.present(viewController, animated: true, completion: nil)
//    }
    
    // Dismiss the "Sign in with Google" view
//    func sign(_ signIn: GIDSignIn!, dismiss viewController: UIViewController!) {
//        self.dismiss(animated: true, completion: nil)
//    }
    
    /// sign : Google signIn delegate methods
    /// - Parameter _ signIn: GIDSignIn
    /// - Parameter didDisconnectWith user : GIDGoogleUser
    /// - Parameter  withError error: Error
    /// - Returns: Void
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
    
    
    @IBAction func guestUserLoginClicked(_ sender: Any) {
        //GuestUserDetails
        let destination = UIStoryboard(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "GuestUserDetails") as! GuestUserDetails
        destination.modalPresentationStyle = .fullScreen
        self.present(destination, animated: false, completion: nil)
    }
    
    /// getUserData : For Getting User Data
    /// - Parameter withLogInType isfromFb: Bool
    /// - Returns: Void
    func getUserData(withLogInType isfromFb:Bool)
    {
        
        //UIApplication.shared.beginIgnoringInteractionEvents()
        
        var dictParams = Dictionary<String, Any>()
        if isfromFb {
            dictParams = ["fb_userid":self.fb_userid!,"name":self.fb_Name as Any,"email":self.fb_email ?? "", "authToken": self.appd.authToken]
        } else {
            dictParams = ["gplus_userid": self.fb_userid ?? ""  ,"name":self.fb_Name ?? "","email":self.fb_email ?? "", "authToken": self.appd.authToken]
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
                    print("Successfull")
                    self.activityIndicator.stopAnimating()
                    // self.checkDevice()
                    
                    //self.afterLogin()
                    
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
    
    
    
    /// afterLogin : For Getting User Data after Login
    /// - Returns: Void
    func afterLogin(){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        if self.destination  == "FromHomePage"{
                
                self.appd.comingFromChildContent = true
        }else{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        }
      
        
       
        if self.mainPageComing == "mainPage"
        {
            
            
            self.dismiss(animated: false, completion: nil)
            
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
                    
                    
                else if self.mainPageComing == "episodeDetailsSignle"
                {
                    self.appd.loginPlaySingle = true
                    self.dismiss(animated: true, completion: nil)
                    
                }
                else if self.mainPageComing == "no"
                {
                    
                    self.appd.loginPlayDetails = true
                    self.dismiss(animated: true, completion: nil)
                    
                }
                else if self.mainPageComing == "FromRelatedContent"
                {
                    self.appd.loginfromrelatedcontent = true
                    self.dismiss(animated: true, completion: nil)
                    //}
                }
                else if self.mainPageComing == "epsisodeDetailsview"
                {
                    
                    self.appd.epsisloginPlay = true
                    self.dismiss(animated: true, completion: nil)
                    
                }
                else if self.mainPageComing == "Fromsearch"
                {
                    
                    self.appd.loginPlay = true
                    self.dismiss(animated: true, completion: nil)
                    //  }
                }
                else
                {
                    
                    
                    self.appd.loginPlay = true
                    
                    delegateLogin?.setAfterLoginPlay(valueSent: "santanuplayhere")
                    
                    self.dismiss(animated: false, completion: nil)
                    
                    
                }
            }
        }
    }
    
    /// updateUI : UiUpdate function
    /// - Returns: Void
    func updateUI(){
        if self.googlePlus.isHidden == true && self.signuwhfb.isHidden == true {
          
            self.buttonHeights.constant = 45
        }
        else if( self.googlePlus.isHidden == true || self.signuwhfb.isHidden == true){
           
            self.buttonHeights.constant = 98
            
        }
        else{
            self.buttonHeights.constant = 151
        }
       
        
        
    }
    /// dissmiss : dismiss task
    /// - Returns: Void
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            
            if let c = self.objectC.task{
                if self.objectC.task.state == .completed || self.objectC.task.state == .running
                {
                   
                    self.objectC.task.cancel()
                }
            }
            self.dismiss(animated: false, completion: nil)
            
        })
        
    }
    
    /// dissmissKeyboard : dismiss keyboard Function
    /// - Returns: Void
    @objc func dissmissKeyboard()
    {
        self.view.endEditing(true)
    }
    /// backButton : When Back button Pressed
    /// - Returns: Void
    @IBAction func backButton(_ sender: AnyObject)
    {
        
        self.dismiss(animated: true, completion: nil)
        
    }
    
    /// goSignIn : goto SignIn Page function
    /// - Returns: Void
    @IBAction func goSignIn(_ sender: AnyObject) {
        
       self.dismiss(animated: false, completion: nil)
//        if self.mainPageComing ==  "bannerClick" || self.mainPageComing == "mainPage" || self.mainPageComing == "MyFev" || self.mainPageComing == "MyFevSing"  {
//            let destination = UIStoryboard(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
//            destination.mainPageComing = self.mainPageComing == "mainPage" ? "fromRegister" : ""
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            self.present(navigationController, animated: false, completion: nil)
//        }
//
//      else{
//            self.dismiss(animated: true, completion: nil)
//        }
        
        
        
    }
    
    
    
    

    
    
    
    
    /// detailsPAge : Main Function for calling separate pages
    /// - Returns: Void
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
                            
                            
                        }
                        else if self.mainPageComing == "MyFevAudio"
                        {
                            
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueforFavSingleAudio"), object: nil)
                            
                            self.dismiss(animated: false, completion: {
                                
                            })
                            
                            
                        }
                        else if self.mainPageComing == "From_playlist"
                        {
                            
                            //triggering notification
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "valueForPlaylist"), object: nil)
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "addToPlayList"), object: nil)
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
                                
                                destination?.content_types_id = self.content_types_id ?? ""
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
                                navigationController.modalPresentationStyle = .fullScreen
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
    
    
    
    //space restriction in textfield
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        
      
        return true
    }
    //space restriction in textfield
    
    
    
    /// signUP : Function for SighUp Button
    /// - Returns: Void
    @IBAction func signUP(_ sender: AnyObject)
    {
        nameText.resignFirstResponder()
        emailText.resignFirstResponder()
        passText.resignFirstResponder()
        confirmPass.resignFirstResponder()
        
        let characterset =  CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@# $%^&*()_+-=,./<>?;':[]{}|")
        let objcString = nameText.text! as NSString
        
        if nameText.text!.isEmpty {
            
            nameText.shakeView()
            if let c = self.defaultsLang.string(forKey: "name_hint") {
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            else{
                self.view.makeToast(message: "Enter your name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
        
            return
        }
        
        if nameText.text!.isEmpty {
            self.view.makeToast(message: "Enter your name",duration: 5.0,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
            return
        }
        
        if (objcString.rangeOfCharacter(from: characterset.inverted).location == NSNotFound){
            
        }
        
        else{
            
            nameText.shakeView()
            if let c = self.defaultsLang.string(forKey: "name_hint") {
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Enter your name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            
            return
        }
        
        let trimmedEmail = self.emailText.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedEmail.isEmpty{
            self.view.makeToast(message: "Enter your email",duration: 5.0,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
            return
        }
        
        if trimmedEmail.validateEmail() == false{
            emailText.shakeView()

            if let c = self.defaultsLang.string(forKey: "text_email") {
                self.view.makeToast(message: c,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Oops! invalid email",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
                
            }
            
            return
        }

        if passText.text!.isEmpty  {
            passText.shakeView()
            if let lg = self.defaultsLang.string(forKey: "valid_confirm_password") {
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Enter your password",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            return
        }
        
        if passText.text!.length < 8{
            self.view.makeToast(message: "Password length should be minimum 8 characters",duration: 5.0,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
            return
        }
        
        if confirmPass.text!.isEmpty{
            confirmPass.shakeView()

            if let lg = self.defaultsLang.string(forKey: "valid_confirm_password") {
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Please enter confirm password",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            return
        }

        if(passText.text != confirmPass.text)
        {
            passText.shakeView()
            //JLToast.makeText("Password should match.", duration: 1).show()//password_donot_match
            if let lg = self.defaultsLang.string(forKey: "password_donot_match") {
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            else{
                self.view.makeToast(message: "Passwords do not match",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            
            return
        }
        
        else if Reachability.isConnectedToNetwork() == true{
            self.view.addSubview(activityIndicator)
            activityIndicator.startAnimating()
            self.registerUser()
        }
        else{
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection"){
                no_internet_connection = con
            }
            if let con = UserDefaults.standard.string(forKey: "alert"){
                alert = con
            }
            
            var btnok:String = "Ok"
            if let con = UserDefaults.standard.string(forKey:"btn_ok"){
                btnok = con
            }
            
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                UIAlertAction in
                self.dismiss(animated: true, completion: nil)
            }
            
            alertController.addAction(okAction)
            self.present(alertController, animated: true, completion: nil)
            activityIndicator.stopAnimating()
        }
    }
    
    /// registerUser : Function for Registering New User
    /// - Returns: Void
    func registerUser()
    {
        
        
        self.getEmail = self.emailText.text!
        self.getPwd = self.passText.text!
        self.getName = self.nameText.text!
        self.getCountry = self.con_code
        self.getLang = self.langu_code
        if let token = Messaging.messaging().fcmToken {
           self.token = token
        }
        
        self.activityIndicator.startAnimating()
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        //=============
        
      ApiGateway.shared.registerUser(fullName: self.getName, email: self.getEmail, mobile: "", password: self.getPwd, referralCode: "") { (output, error) in
            if let error = error {
                if error.errorDescription == "logout" {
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
                    
                } else if error.errorCode == 422 {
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
                    
                } else if error.errorDescription == "Authentication Failure" {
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
                    
                } else if error.errorCode == 202 {
                    self.showAlertForEmailVerification()
                } else {
                    self.activityIndicator.stopAnimating()
                    self.view?.makeToast(message: error.errorDescription,duration: 5.0,
                                         backgroundColor: nil,
                                         messageColor: UIColor.toast_message_Color())
                }
                
            } else { // API success
                self.activityIndicator.stopAnimating()
                self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
                self.appd.logout_value = false
                self.afterSignup()
            }
        }
        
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
//            self.nameText.text = ""
//            self.passText.text = ""
//            self.emailText.text = ""
//            self.confirmPass.text = ""
            self.dismiss(animated: false, completion: nil)
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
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
    
    
    /// getUniqueDeviceIdentifierAsString : Function for getting DeviceUniqueId (device mngmnt)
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
    
    /// checkDevice : Function for checking Device Details
    /// - Returns: Void
    func checkDevice() {
        //var device_info = UIDevice.current.name
        let systemVersion = UIDevice.current.systemVersion
        let modelName = UIDevice.current.deviceType
        
        let defaults = UserDefaults.standard
        
        
        let useridnew = defaults.string(forKey: "id")
        
        let deviceID = getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        
        let device_info = modelName.displayName + "," + "iOS Version " + systemVersion
        if let token = Messaging.messaging().fcmToken {
            self.token = token
        }
        print("userid:\(useridnew!)")
        print("device_info:\(device_info)")
        print("device:\(deviceID)")
        print("token:\(String(describing: self.token))")
        //======
        let checkDeviceInput = AddDeviceInput.init(token: ":app_token", userUuid: useridnew!, deviceIdentifierNumber: modelName.displayName, fcmToken: self.token, deviceType: "2", deviceInfo: device_info, languageCode: (self.appd.lang), countryCode: "IN", outputString: DataModel.addDevice)
        controler.addDeviceDataTask(checkDeviceInput){ (result ) in
            switch result {
            case .success(let output, let response):
                print("success :: \(output)")
                
                //review page end
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
                    
                    self.deviceMsg = output.message ?? ""
                    
                    defaults.setValue("false", forKey: "FacebookLoginSuccess")
                    defaults.synchronize()
                    UserDefaults.standard.removeObject(forKey: "Keylogin")
                    UserDefaults.standard.removeObject(forKey: "id")
                    UserDefaults.standard.removeObject(forKey: "registeredemail")
                    UserDefaults.standard.removeObject(forKey: "subscribed")
                    UserDefaults.standard.removeObject(forKey: "loginDate")
                    self.logout()
                }
            //postCompleted(true, "Data Received")
            case.failure(let error):
                print("AddDevice error :::: \(error.errorDescription)")
                DispatchQueue.main.async {
                    self.activityIndicator.stopAnimating()
                }
                if error.errorDescription == "notloggedin"{
                    
                    UserDefaults.standard.removeObject(forKey: "Keylogin")
                    UserDefaults.standard.removeObject(forKey: "id")
                    UserDefaults.standard.removeObject(forKey: "registeredemail")
                    UserDefaults.standard.removeObject(forKey: "subscribed")
                    UserDefaults.standard.removeObject(forKey: "loginDate")
                    self.logout()
                }
                // self.getPurchaseDetailsSubscription()
                break
            }
        }
        //========
        ///////////////////////////
        /*
         {
         "code": 200,
         "status": "success",
         "msg": "You have been logged out from all of our devices."
         }
         */
        
        
    }
    
    func afterSignup(){
        let payment_intigration_phase = UserDefaults.standard.string(forKey: "payment_intigration_phase")
        if self.mainPageComing == "fromSplash" || self.mainPageComing == "mainPage"  {
           // if self.appd.fromSettingToRegister == true && payment_intigration_phase == "1"{
            if self.appd.fromSettingToRegister == true{
                self.appd.fromSettingToRegister = false
                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                self.appd.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                self.appd.window?.rootViewController = slideMenuController
                self.appd.window?.makeKeyAndVisible()
                
            }else{
                self.getPurchaseDetailsSubscription()
            }
            
        }
            
        else{
            let notificationName = Notification.Name("startPlaying")
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "addToPlayList"), object: nil)
            self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil)})
            
        }
    }
    
    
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
                    self.appd.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                    // self.activityIndicator.stopAnimating()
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
                                
                                
                                
                                if self.mainPageComing == "fromSplash" || self.mainPageComing == "mainPage" {
                                    if(targetName == "Sapphire" || targetName == "BeisbolPlay" || targetName == "The ON! Channel" || targetName == "Sango TV" || targetName == "Gabe") || targetName == "MOOVIBO" || targetName == "American Legacy Network" || targetName == "Zike Tv" || targetName == "Twisted Mirror TV" || targetName == "Netgigs" || targetName == "Indigenous Cloud"{
                                       

                                        let destination = PaymentViewController(nibName: "PaymentViewController", bundle: nil)
                                        destination.pages = "FromSignUp"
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
                        self.appd.paymentErrorMessage = dictionary["msg"] as? String ?? ""
                        self.goToHomePage()
                        
                    }
                    
                }else{
                   
                   self.goToHomePage()
                    
                   
                }
                
        }
    }
    
    // MARK:- This function is used to present Home Page
    
    func goToHomePage(){
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
        let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
        let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
        let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
        //slideMenuController.automaticallyAdjustsScrollViewInsets = true
        self.appd.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
        self.appd.window?.rootViewController = slideMenuController
        self.appd.window?.makeKeyAndVisible()
    }
    
    
    /// logout : Function for Logout
    /// - Returns: Void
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
    
    
    // MARK: - dp_Selected : Function for Country
    // - Returns: Void
    @objc func dp_Selected(_ dp: Any) {
        
        let myString = self.contry.text
        
        let pos = self.country.firstIndex(of: myString!)! as NSNumber
        
        self.con_code = self.country_code[pos.intValue]
        
        print(self.country_code[pos.intValue])
        
        
        print(pos)
    }
    // dp1_Selected : Function for Language
    // - Returns: Void
    @objc func dp1_Selected(_ dp: Any) {
        let myString = self.lang.text
        
        let pos = self.langu.firstIndex(of: myString!)! as NSNumber
        
        self.langu_code = self.lang_code[pos.intValue]
        
        print(self.lang_code[pos.intValue])
        
        
        
    }
    /// validatePassword : Function for Password Validating
    /// - Returns: Bool
    func validPassword(_ candidate: String) -> Bool {
        let passwordRegex = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[$@$!%*?&#])[A-Za-z\\d$@$!%*?&#]{8,30}"
        return NSPredicate(format: "SELF MATCHES %@", passwordRegex).evaluate(with: candidate)
    }
    /// animateViewMoving : Function for Upper animation
    /// - Parameter _ up: Bool
    /// - Parameter moveValue: CGFloat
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
    
    
    /// btnGoogleSigninClick : Google SignIn Button
    /// - Returns: Void
    
    @IBAction func btnGoogleSignupClick(_ sender: Any) {
        //Code for Google Sign in
        x = 2
        //loginManager.logOut()
//        GIDSignIn.sharedInstance().signOut()
//        GIDSignIn.sharedInstance().signIn()
    }
    
    /// signupfb : Facebook SignIn Button
    /// - Returns: Void
//    @IBAction func signupfb(_ sender: Any) {
//        x = 1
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
//                        //                        self.signuwhfb.isHidden = true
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
    
    
    
    /// getFBUserData : For Getting FB data
    /// - Returns: Void
    func getFBUserData()
    {
        
        ////UIApplication.shared.beginIgnoringInteractionEvents()
        
        
        self.objectC.getSocialRegistered(["fb_userid":self.fb_userid,"name":self.fb_Name,"email":self.fb_email ?? "", "authToken": self.appd.authToken], url: self.appd.appBaseUrl +  "SocialAuth") { (succeeded: Bool, msg: String) -> () in
            
            
            DispatchQueue.main.async(execute: {
                //UIApplication.shared.endIgnoringInteractionEvents()
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    
                    self.activityIndicator.stopAnimating()
                    
                    let defaultsLang = UserDefaults.standard
                    if let c = defaultsLang.string(forKey: "email_password_invalid") {
                        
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
                   
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                     UserDefaults.standard.set(0, forKey: "logOutStatus")
                    self.activityIndicator.stopAnimating()
                  
                     self.timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(self.checkFcmToken), userInfo: nil, repeats: true)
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
      
        self.sendFcmToken(params: ["authToken": (appd.authToken),"device_id": deviceID,"device_type":"2","fcm_token":self.token,"user_id":userId], url: (self.appd.appBaseUrl) + "RegisterMyDevice") { (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                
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
        
//        border.borderColor = UIColor.darkGray.cgColor
        border.borderColor = UIColor.hintcolor().cgColor
        border.frame = CGRect(x: 0, y: nameText.frame.size.height - width, width:  nameText.frame.size.width + 800, height: nameText.frame.size.height)
        border.borderWidth = width
        textField.layer.addSublayer(border)
        textField.layer.masksToBounds = true
        
      
        if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S
        {
            animateViewMoving(false, moveValue: 80)
            
        }
        else{
            animateViewMoving(false, moveValue: 100)
        }
        
    }
    
    
}
