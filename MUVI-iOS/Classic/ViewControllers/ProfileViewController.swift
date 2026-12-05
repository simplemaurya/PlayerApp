//
//  ProfileViewController.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 03/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
//import NVActivityIndicatorView
//import ASToast
import Alamofire
import Muvi6APISDK
class ProfileViewController: UIViewController,UINavigationControllerDelegate, UIImagePickerControllerDelegate, UITextFieldDelegate,ActionBarNavControllerDelegate, UIGestureRecognizerDelegate
    
{
    // Variable used for accessing Controller()
    var objectC = Controller()
    
    // Variable used for accessing profilemodel
    var profileData: ProfileModel?
    // Outlet of layout
    @IBOutlet weak var manged: NSLayoutConstraint!
    //assign true if change button is clicked
    var statusOfChangePassword:Bool = false
    // outlet button for Managed Device
    @IBOutlet weak var manageDevice: UIButton!
    // Variable used for NavigationController
    var navController:ActionBarNavController!
    // Variable used for Tapgesture
    var tapBGGesture: UITapGestureRecognizer!
    // Variable used for Menu Showing
    var menuShow: Bool = false
    //variable storing languagge data
    var langus = ["Malayalam","Tamil","Kannada","Telegu","Gujarathi","Bengali","Punjabi","Oriya"]
    //variable storing country data
    
    var alertUtility = AlertUtility()
    
    let countryy = ["Afghanistan","Albania","Algeria","American samoa","Andorra","Angola","Anguilla","Antarctica","Antigua and barbuda","Argentina","Armenia","Aruba","Australia","Austria","Azerbaijan","Bahamas","Bahrain","Bangladesh","Barbados","Belarus","Belgium","Belize","Benin","Bermuda","Bhutan","Bolivia","Bosnia and herzegovina","Botswana","Bouvet island","Brazil","British indian ocean territory","Brunei darussalam","Bulgaria","Burkina faso","Burundi","Cambodia","Cameroon","Canada","Cape verde","Cayman islands","Central african republic","Chad","Chile","China","Christmas island","Cocos (keeling) islands","Colombia","Comoros","Congo","Congo, the democratic republic of the","Cook islands","Costa rica","Cote d ivoire","Croatia","Cuba","Cyprus","Czech republic","Denmark","Djibouti","Dominica","Dominican republic","East timor","Ecuador","Egypt","El salvador","Equatorial guinea","Eritrea","Estonia","Ethiopia","Falkland islands (malvinas)","Faroe islands","Fiji","Finland","France","French guiana","French polynesia","French southern territories","Gabon","Gambia","Georgia","Germany","Ghana","Gibraltar","Greece","Greenland","Grenada","Guadeloupe","Guam","Guatemala","Guinea","Guinea-bissau","Guyana","Haiti","Heard island and mcdonald islands","Holy see (vatican city state)","Honduras","Hong kong","Hungary","Iceland","India","Indonesia","Iran, islamic republic of","Iraq","Ireland","Israel","Italy","Jamaica","Japan","Jordan","Kazakstan","Kenya","Kiribati","Korea democratic peoples republic of","Korea republic of","Kuwait","Kyrgyzstan","Lao peoples democratic republic","Latvia","Lebanon","Lesotho","Liberia","Libyan arab jamahiriya","Liechtenstein","Lithuania","Luxembourg","Macau","Macedonia, the former yugoslav republic of","Madagascar","Malawi","Malaysia","Maldives","Mali","Malta","Marshall islands","Martinique","Mauritania","Mauritius","Mayotte","Mexico","Micronesia, federated states of","Moldova, republic of","Monaco","Mongolia","Montserrat","Morocco","Mozambique","Myanmar","Namibia","Nauru","Nepal","Netherlands","Netherlands antilles","New caledonia","New zealand","Nicaragua","Niger","Nigeria","Niue","Norfolk island","Northern mariana islands","Norway","Oman","Pakistan","Palau","Palestinian territory, occupied","Panama","Papua new guinea","Paraguay","Peru","Philippines","Pitcairn","Poland","Portugal","Puerto rico","Qatar","Reunion","Romania","Russian federation","Rwanda","Saint helena","Saint kitts and nevis","Saint lucia","Saint pierre and miquelon","Saint vincent and the grenadines","Samoa","San marino","Sao tome and principe","Senegal","Saudi arabia","Seychelles","Sierra leone","Singapore","Slovakia","Slovenia","Solomon islands","Somalia","South africa","South georgia and the south sandwich islands","Spain","Sri lanka","Sudan","Suriname","Svalbard and jan mayen","Sweden","Swaziland","Switzerland","Syrian arab republic","Taiwan, province of china","Tajikistan","Tanzania, united republic of","Thailand","Togo","Tokelau","Tonga","Trinidad and tobago","Tunisia","Turkey","Turkmenistan","Turks and caicos islands","Tuvalu","Uganda","Ukraine","United arab emirates","United kingdom","United states","United states minor outlying islands","Uruguay","Uzbekistan","Vanuatu","Venezuela","Viet nam","Virgin islands, british","Virgin islands, u.s.","Wallis and futuna","Western sahara","Yemen","Yugoslavia","Zambia","Zimbabwe"]
    // variable for storing language code
    var lang_code = ["ml","ta","kn","te","gu","bn","ma","or"]
    // variable for storing country code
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
    
    
    // Outlet of Content view
    @IBOutlet var contentView: UIView!
    // Outlet of Layout constraints
    @IBOutlet weak var autoConstantUseHere: NSLayoutConstraint!
    // Outlet of mainnameShow
    @IBOutlet weak var mainnameShow: UILabel!
    // Outlet of Email field
    @IBOutlet weak var email: UITextField!
    // Outlet of name field
    @IBOutlet weak var name: UITextField!
    //outlet for old password
    
    @IBOutlet weak var currentPassword: UITextField!
    // Outlet of new password field
    @IBOutlet weak var newPassword: UITextField!
    // Outlet of confirmPassword field
    @IBOutlet weak var confirmPassword: UITextField!
    // Outlet of changePassword button
    @IBOutlet weak var changePassword: UIButton!
    // Outlet of myScrollView
    @IBOutlet weak var myScrollView: UIScrollView!
    // Outlet of editProfileButton button
    @IBOutlet weak var editProfileButton: UIButton!
    // Outlet of image view
    @IBOutlet var image: UIImageView!
    // Outlet of profileImage
    @IBOutlet var profileImage: UIImageView!
    // Outlet of imagePicker
    var imagePicker: UIImagePickerController!
    // Outlet of language field
    @IBOutlet weak var language: UITextField!
    // Outlet of country field
    @IBOutlet weak var country: UITextField!
    // variable for setEdit
    var setEdit:Bool = false
    // variable for isImageSet
    var isImageSet = false
    // variable for isUp
    var isUp:Bool = false
    // variable for activityIndicator
    var activityIndicator:NVActivityIndicatorView!
    // variable for AppDelegate
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    //    var authToken:String = "bdc16cd1e24873d217e50af3ee230238"
    //    var appBaseUrl = "http://www.studio.muvi.com/rest/"
     // variable for navigationbar button
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // variable for leftbar button
    var leftBarButton: ENMBadgedBarButtonItem?
    // variable for notification
    var notify:String!
    var controler = Muvi6ApiController()
    // variable for userdefault
    let defaultsLang = UserDefaults.standard
    // variable for layout
    @IBOutlet weak var mng: NSLayoutConstraint!
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    @IBOutlet weak var subView: UIView!
    
    var posterUrl:String = ""
    var genre:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        self.autoConstantUseHere.constant = 16
        manageDevice.layer.cornerRadius = self.appd.radius
        manageDevice.clipsToBounds = true
        if let con = UserDefaults.standard.string(forKey: "manage_device"){
            self.manageDevice.setTitle(con, for: .normal)
        }else{
            self.manageDevice.setTitle("Manage Devices", for: .normal)
        }
        if self.defaultsLang.string(forKey: "btn_update_profile") != nil {
            
            print("forgot password text comming here ")
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            self.editProfileButton.setTitle(defaultsLang.string(forKey:"btn_update_profile")!, for: .normal)
            
        }
        else{
            print("sign_in text comming here else")
            
            self.editProfileButton.setTitle("Update Profile", for: .normal)
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(self.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        
        ///code by santanu may 23, 2017
        let deviceRestrict = UserDefaults.standard.string(forKey: "deviceRestrict")
        if deviceRestrict == "1" {
            self.manageDevice.isHidden = true
        }
        else{
            self.manageDevice.isHidden = true
            
        }
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
       
        setUpUI()
        setUpNavigationItems()
        self.callForProfileContent()
        
        if AudioPlayerManager.shared.isPlaying(){
            self.subView.isHidden = false
            setupAudioMiniView()
        }
        else{
            self.subView.isHidden = true
        }
    }
    
    func setUpUI(){
        editProfileButton.layer.cornerRadius = self.appd.radius
        editProfileButton.clipsToBounds = true
        
        editProfileButton.isEnabled = false
        self.editProfileButton.backgroundColor = .gray
        changePassword.layer.cornerRadius = self.appd.radius
        changePassword.clipsToBounds = true
        
        email.delegate = self
        email.accessibilityIdentifier = "email"
        name.delegate = self
        name.accessibilityIdentifier = "name"
        country.delegate = self
        country.accessibilityIdentifier = "country"
        language.delegate = self
        language.accessibilityIdentifier = "language"
        newPassword.delegate = self
        newPassword.accessibilityIdentifier = "pwd"
        confirmPassword.delegate = self
        confirmPassword.accessibilityIdentifier = "confirm_pass"
        editProfileButton.accessibilityIdentifier = "update_profile"
        changePassword.accessibilityIdentifier = "change_password"
        manageDevice.accessibilityIdentifier = "manage_devices"
        currentPassword.delegate = self
        currentPassword.accessibilityIdentifier = "current_pwd"
        
        newPassword.isHidden = true
        confirmPassword.isHidden = true
        currentPassword.isHidden = true
        
        name.tintColor = .textColor()
        email.tintColor = .textColor()
        currentPassword.tintColor = .textColor()
        newPassword.tintColor = .textColor()
        
        let border = CALayer()
        let border1 = CALayer()
        let border2 = CALayer()
        let border3 = CALayer()
        let border4 = CALayer()
        let border5 = CALayer()
        let border6 = CALayer()
        
        let width = CGFloat(1.0)
        border.borderColor = UIColor.gray.cgColor
        border1.borderColor = UIColor.gray.cgColor
        border2.borderColor = UIColor.gray.cgColor
        border3.borderColor = UIColor.gray.cgColor
        border4.borderColor = UIColor.gray.cgColor
        border5.borderColor = UIColor.gray.cgColor
        border6.borderColor = UIColor.gray.cgColor
        
        border.frame = CGRect(x: 0, y: name.frame.size.height - width, width:  800, height: name.frame.size.height)
        
        border1.frame = CGRect(x: 0, y: email.frame.size.height - width, width:  800, height: email.frame.size.height)
        
        border4.frame = CGRect(x: 0, y: country.frame.size.height - width, width:  800, height: country.frame.size.height)
        
        border5.frame = CGRect(x: 0, y: language.frame.size.height - width, width:  800, height: language.frame.size.height)
        
        border2.frame = CGRect(x: 0, y: newPassword.frame.size.height - width, width:  800, height: newPassword.frame.size.height)
        
        border3.frame = CGRect(x: 0, y: confirmPassword.frame.size.height - width, width:  800, height: confirmPassword.frame.size.height)
        border6.frame = CGRect(x: 0, y: confirmPassword.frame.size.height - width, width:  800, height: confirmPassword.frame.size.height)
        border.borderWidth = width
        border1.borderWidth = width
        border2.borderWidth = width
        border3.borderWidth = width
        border4.borderWidth = width
        border5.borderWidth = width
        border6.borderWidth = width
        
        name.layer.addSublayer(border)
        name.layer.masksToBounds = true
        
        email.layer.addSublayer(border1)
        email.layer.masksToBounds = true
        
        currentPassword.layer.addSublayer(border6)
        currentPassword.layer.masksToBounds = true
        
        newPassword.layer.addSublayer(border2)
        newPassword.layer.masksToBounds = true
        
        confirmPassword.layer.addSublayer(border3)
        confirmPassword.layer.masksToBounds = true
        //self.myScrollView.contentSize =  CGSize(320, 1500);
        
        name.attributedPlaceholder = NSAttributedString(string:"Name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        email.attributedPlaceholder = NSAttributedString(string:"Email", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        
        currentPassword.attributedPlaceholder = NSAttributedString(string:"Current Password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        self.imagePicker =  UIImagePickerController()
        self.imagePicker.delegate = self
        
        let defaultsLang = UserDefaults.standard
        
        if self.defaultsLang.string(forKey: "name_hint") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let lg = defaultsLang.string(forKey: "name_hint")!
            print("lg:\(lg)")
            name.attributedPlaceholder = NSAttributedString(string:lg, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            name.font = UIFont.btnTitleLabel()
            print("email placeholder comming here")
            
        }
        else{
            print("coiming to else part login")
            
            name.attributedPlaceholder = NSAttributedString(string:"Enter your name", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            name.font = UIFont.btnTitleLabel()
            
        }
        
        if self.defaultsLang.string(forKey: "text_email") != nil {
            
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
        
        newPassword.font = UIFont.btnTitleLabel()
        if self.defaultsLang.string(forKey: "new_password") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let pw = defaultsLang.string(forKey: "new_password")!
            newPassword.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        else{
            
            newPassword.attributedPlaceholder = NSAttributedString(string:"New password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        confirmPassword.font = UIFont.btnTitleLabel()
        if self.defaultsLang.string(forKey: "confirm_password") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let pw = defaultsLang.string(forKey: "confirm_password")!
            confirmPassword.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        else{
            
            confirmPassword.attributedPlaceholder = NSAttributedString(string:"Confirm password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        if self.defaultsLang.string(forKey: "current_password") != nil {
            
            //cell.watchTrailerButton.titleLabel = defaultsLang.stringForKey("cast")!
            
            let pw = defaultsLang.string(forKey: "current_password")!
            currentPassword.attributedPlaceholder = NSAttributedString(string:pw, attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
            
        }
        else{
            
            currentPassword.attributedPlaceholder = NSAttributedString(string:"Current password", attributes: [NSAttributedString.Key.foregroundColor: UIColor.hintcolor()])
        }
        
        let backButton = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(dissmiss))
        backButton.accessibilityIdentifier = "back"
        
        self.navigationItem.setLeftBarButtonItems([backButton], animated: true)
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        self.email.font = UIFont.normalText()
        self.name.font = UIFont.normalText()
        self.confirmPassword.font = UIFont.normalText()
        self.currentPassword.font = UIFont.normalText()
        self.newPassword.font = UIFont.normalText()
        self.mainnameShow.font = UIFont.normalText()
        self.changePassword.titleLabel?.font = UIFont.btnTitleLabel()
        self.editProfileButton.titleLabel?.font = UIFont.btnTitleLabel()
        self.manageDevice.titleLabel?.font = UIFont.btnTitleLabel()
        //Code for UIColor Change
        self.view.backgroundColor = UIColor.appbackgroundColor()
        //self.editProfileButton.backgroundColor = UIColor.buttonColor()
        self.manageDevice.backgroundColor = UIColor.buttonColor()
        self.changePassword.backgroundColor = UIColor.buttonColor()
        
        //dipya
        self.editProfileButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.manageDevice.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.changePassword.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        
        self.mainnameShow.textColor = UIColor.textColor()
        self.email.textColor = UIColor.textColor()
        self.name.textColor = UIColor.textColor()
        self.newPassword.textColor = UIColor.textColor()
        self.confirmPassword.textColor = UIColor.textColor()
        self.currentPassword.textColor = UIColor.textColor()
        if let con = UserDefaults.standard.string(forKey: "change_password"){
            changePassword.setTitle(con, for: .normal)
        }else{
            changePassword.setTitle("Change Password", for: .normal)
        }
    }
    
    func setupAudioMiniView(){
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        initialViewcontroller.posterUrl = self.posterUrl
        let def = UserDefaults.standard
        def.setValue("no", forKey: "comingNow")
        def.synchronize()
        addChild(initialViewcontroller)
        initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        self.subView.addSubview(initialViewcontroller.view)
        NSLayoutConstraint.activate([
            initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
            initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
            initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
            initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
        ])
        
        initialViewcontroller.didMove(toParent: self)
    }
    
    func setUpNavigationItems(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
  //      self.navController = (self.navigationController as? ActionBarNavController)
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
   //     self.navController.actionBarDelegate = self
        if UserDefaults.standard.string(forKey: "Keylogin") != nil
        {
            
            if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                if UserDefaults.standard.string(forKey: "profile") != nil{
                    
                 //   self.navController.setMenuList([UserDefaults.standard.string(forKey: "logout") ?? "Logout"])
                    
                }
            }
            else{
                if UserDefaults.standard.string(forKey: "profile") != nil{
                    
                //    self.navController.setMenuList([UserDefaults.standard.string(forKey: "language_popup_language") ?? "Language", UserDefaults.standard.string(forKey: "logout") ?? "Logout"])
                    
                }
                
            }
            
        }
        else{
            if UserDefaults.standard.string(forKey: "login") != nil{
                if UserDefaults.standard.string(forKey: "lang_count") == "1"{
                    
              //      self.navController.setMenuList([UserDefaults.standard.string(forKey: "login") ?? "Login"])
                }
                else{
               //     self.navController.setMenuList([UserDefaults.standard.string(forKey: "login") ?? "Login",UserDefaults.standard.string(forKey: "language_popup_language") ?? "Language"])
                }
                
                
                
            }
        }
        
        if let con = UserDefaults.standard.string(forKey: "profile"){
            self.navigationItem.title = con
        }
        else
        {
            self.navigationItem.title = "Profile"
        }
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
    }
    override func canAutoRotate() -> Bool {
        return false
    }
    
    /// showAllDevice : showall device button function
    ///
    /// - Parameter sender: Any
    @IBAction func showAllDevice(_ sender: Any) {
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        
        let destination = storyboard.instantiateViewController(withIdentifier: "DeviceManagementTableViewController") as! DeviceManagementTableViewController
        
        let navigationController = ActionBarNavController(rootViewController: destination)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: false, completion: nil)
        
        
    }
    /// reloadnotificationcount : for reloading notification count
    func reloadnotificationcount()  {
        
        let deviceID = UIDevice.current.identifierForVendor!.uuidString
        self.noticount(["authToken": (self.appd.authToken),"device_id": deviceID,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: (self.appd.appBaseUrl) + "GetNoOfUnreadNotification") {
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
                     self.leftBarButton?.badgeValue = "\(con)"
                    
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
                    
                    
                }
                
            })
        }
        
    }
    
   
    /// noticount : GetNoOfUnreadNotification
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: return post value in _ succeeded and _ msg
    func noticount(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        let deviceID = UIDevice.current.identifierForVendor!.uuidString//getUniqueDeviceIdentifierAsString()
        print("Uniqu Device Id:- \(deviceID)")
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
         request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(deviceID, forHTTPHeaderField: "device_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        let jsonParameter: [String: Any] = ["authToken": self.appd.authToken,
//                                            "device_id":deviceID,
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
                return postCompleted(false, "Error")
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["status"] as? String {
                        if success == "Success"{
                            let defaults = UserDefaults.standard
                            //self.count = parseJSON["count"] as? Int
                            defaults.set(parseJSON["count"] as! Int, forKey: "countt")
                            
                        }else{
                            postCompleted(false, "Data Received")
                        }
                        
                        postCompleted(true, "Data Received")
                        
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

    
    
    //code by debashish
    override func viewWillAppear(_ animated: Bool) {
        UIApplication.shared.keyWindow?.backgroundColor = UIColor.appbackgroundColor()
        

    }
    
    
    /// settingsBGTapped : when setting button tapped
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
    //    self.navController.hideDropDownMenu()
        self.appd.menuShow = false
        
        
    }
    func gestureRecognizer(_ gestureRecbactioognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.appd.menuShow == true{
            return true
        }
        return false
    }
    
  
    
    var displayImage:String!
    var displayemail:String!
    var displayname:String!
    var con_name:String!
    var lang_name:String!
    var con_code:String!
    var lan_code:String!
    
    /// callForProfileContent : called for fetching profile content
    func callForProfileContent()
    {
        let defaults = UserDefaults.standard
        
        let registeredemail = defaults.string(forKey: "registeredemail")
        
        let id = defaults.string(forKey: "id")
        
        if self.isInternetAvailable {
            activityIndicator.startAnimating()
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            //======
            
            ApiGateway.shared.getUserDetails { (output, error) in
                if let output = output {
                    self.activityIndicator.stopAnimating()
                    print("success :: \(output.data?.getUserDetails)")
                    let myBoard = output.data?.getUserDetails as! [UserDetails]
                    
                    let defaults = UserDefaults.standard
                    defaults.set(myBoard[0].email , forKey: "registeredemail")
                    
                    self.email.text = myBoard[0].email
                    
                    self.name.text = myBoard[0].name
                    
                    self.mainnameShow.text = myBoard[0].name
                    
                    if(myBoard[0].profileImageUrl?.hasSuffix("logo.png"))!
                    {
                        //   self.profileImage.kf.setImage(with: URL(string: myBoard[0].profileImageUrl!), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
                    } else {
                        let placeholder = UIImage(named: "logo")!
                        //   self.profileImage.kf.setImage(with: URL(string: myBoard[0].profileImageUrl!), placeholder: placeholder, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
                    }
                } else {
                    self.activityIndicator.stopAnimating()
                    self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: error?.errorDescription ?? "")
                }
            }
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        textField.resignFirstResponder()
        return true
        
    }
    
    override func viewDidLayoutSubviews()
    {
        let scrollViewBounds = myScrollView.bounds
        
        var scrollViewInsets = UIEdgeInsets.zero
        scrollViewInsets.top = scrollViewBounds.size.height/6;
        scrollViewInsets.top -= contentView.bounds.size.height/6;
        scrollViewInsets.bottom = scrollViewBounds.size.height/2.0
        scrollViewInsets.bottom -= contentView.bounds.size.height/2.0;
        scrollViewInsets.bottom += 1
        myScrollView.contentInset = scrollViewInsets
        
    }
    @objc func dissmiss()
    {
        self.navigationController?.popViewController(animated: true)
//        self.dismiss(animated: true, completion: nil)
    }
    
    /// passwordChangeFunc : uses for password change
    ///
    /// - Parameter sender: Any
    @IBAction func passwordChangeFunc(_ sender: Any) {
        
        self.confirmPassword.isHidden = false
        self.newPassword.isHidden = false
        self.currentPassword.isHidden = false
        self.email.isEnabled = false
        self.name.isEnabled = true
        self.autoConstantUseHere.constant = 185
        self.manged.constant = 8
        
        
        self.changePassword.isHidden = true
        self.statusOfChangePassword = true
        
        self.name.resignFirstResponder()
        self.email.resignFirstResponder()
        self.newPassword.resignFirstResponder()
        self.confirmPassword.resignFirstResponder()
        self.currentPassword.resignFirstResponder()
        
    }
    
    /// correctlyOrientedImage : for image orientation
    ///
    /// - Parameter image: UIImage
    /// - Returns: UIImage
    func correctlyOrientedImage(_ image: UIImage) -> UIImage {
        if image.imageOrientation == UIImage.Orientation.right {
            return image
        }
        
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        image.draw(in: CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height))
        let normalizedImage:UIImage = UIGraphicsGetImageFromCurrentImageContext()!;
        UIGraphicsEndImageContext();
        
        return normalizedImage;
    }
    
    
    
    
//space restriction in textfield
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        editProfileButton.isEnabled = true
        UIView.transition(with: editProfileButton, duration: 0.3, options: .curveEaseInOut, animations: {
            self.editProfileButton.backgroundColor = UIColor.buttonColor()
        })
//        let string = newPassword.text
//        let stringConfText = confirmPassword.text
        
//        if (textField == newPassword || textField == confirmPassword) {
//
//          if (string == " ") {
//            return false
//          }
////        if (stringConfText == " ") {
////            return false
////        }
//            if (textField == newPassword || textField == confirmPassword) {
//                let updatedString = (textField.text as NSString?)?.replacingCharacters(in: range, with: string)
//                textField.text = updatedString
//
//                return false
//            }else {
//                return true
//            }
//
//        }
        
        return true
    }
//space restriction in textfield
    
    
    
    
    
    /// updateProfileApiCalled : update profie api
    func updateProfileApiCalled()
    {
        
        self.activityIndicator.startAnimating()
        
        let defaults = UserDefaults.standard
        
        let userid = defaults.string(forKey: "id")
        
        let characterset =  CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@# $%^&*()_+-=,./<>?;':[]{}|")
        let objcString = name.text! as NSString
        
        if (objcString.rangeOfCharacter(from: characterset.inverted).location == NSNotFound){
            
        }
        else{
            
            name.shakeView()
            if self.defaultsLang.string(forKey: "name_hint") != nil {
                
                
                let lg = defaultsLang.string(forKey: "name_hint")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            else{
                self.view.makeToast(message: "Enter your name",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            self.activityIndicator.stopAnimating()
            return
        }
        
        
        
        //for password space not allowing
        let charactersetPassword = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@#$%^&*()_+-=,./<>?;':[]{}|")
        let objcStringnewPassword = newPassword.text! as NSString
        let objcStringconfirmPassword = confirmPassword.text! as NSString
        _ = currentPassword.text! as NSString
        
        if (objcStringnewPassword.rangeOfCharacter(from: charactersetPassword.inverted).location == NSNotFound){
            
        }
        else {
            
            newPassword.shakeView()
            if self.defaultsLang.string(forKey: "join_password_placeholder") != nil {
                
                
                let lg = defaultsLang.string(forKey: "join_password_placeholder")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            else{
                self.view.makeToast(message: "Enter your Password",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            return
        }
        
        
        ///////////////////////////////////////////////////
        
        if (objcStringconfirmPassword.rangeOfCharacter(from: charactersetPassword.inverted).location == NSNotFound){
            
        }
        else{
            
            confirmPassword.shakeView()
            if self.defaultsLang.string(forKey: "valid_confirm_password") != nil {
                
                
                let lg = defaultsLang.string(forKey: "valid_confirm_password")!
                print("lg:\(lg)")
                
                self.view.makeToast(message: lg,duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            else{
                self.view.makeToast(message: "Please enter confirm password",duration: 5.0,
                                    backgroundColor: nil,
                                    messageColor: UIColor.red)
                
            }
            return
        }
        
        //=====
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            activityIndicator.startAnimating()
            //=========
            
            ApiGateway.shared.updateUserProfile(userName: self.name.text!, address: "", mobileNo: "") { (output, error) in
                self.activityIndicator.stopAnimating()
                if output != nil {
                    UserDefaults.standard.set(self.name.text, forKey: "display_name")
                    UserDefaults.standard.synchronize()
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideActivity"), object: nil)
                    var profile_updated:String = ""
                    if let con = UserDefaults.standard.string(forKey: "profile_updated")
                    {
                        profile_updated = con
                    }else
                    {
                        profile_updated = "Profile updated successfully."
                    }
                    self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: profile_updated)
                } else {
                    
                    if error?.errorDescription == "Error" || error?.errorDescription == "Authentication Failure" {
                        
                        if let con = UserDefaults.standard.string(forKey: "update_profile_alert")
                        {
                            self.alertUtility.showAlertDefault(vc: self, message: con)
                        }else {
                            self.alertUtility.showAlertDefault(vc: self, message: "We could not be able to update your profile. Please try again.")
                        }
                    } else {
                        self.alertUtility.showAlertDefault(vc: self, message: error?.errorDescription ?? "")
                    }
                }
            }
            
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    func changePasswordAPi(){
        
        ApiGateway.shared.changePasswordWith(currentPassword: self.currentPassword.text!, newPassword: newPassword.text!, confirmPassword: self.confirmPassword.text!) { (output, error) in
            if let output = output {
                self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: output.message ?? "")
            } else {
                self.activityIndicator.stopAnimating()
                self.alertUtility.showAlertDefault(vc: self, message: error?.errorDescription ?? "")
            }
        }
        
    }
    
    /// profileImageFunc : profile image function
    ///
    /// - Parameter sender: Any
    @IBAction func profileImageFunc(_ sender: Any) {
        let alert:UIAlertController=UIAlertController(title: "Choose Image", message: nil, preferredStyle: UIAlertController.Style.actionSheet)
        let cameraAction = UIAlertAction(title: "Camera", style: UIAlertAction.Style.default)
        {
            UIAlertAction in
            self.openCamera()
        }
        let gallaryAction = UIAlertAction(title: "Gallary", style: UIAlertAction.Style.default)
        {
            UIAlertAction in
            self.openGallary()
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.cancel)
        {
            UIAlertAction in
        }
        
        // Add the actions
        imagePicker.delegate = self
        alert.addAction(cameraAction)
        alert.addAction(gallaryAction)
        alert.addAction(cancelAction)
        if(  UIDevice.current.userInterfaceIdiom == .pad){
            if let presenter = alert.popoverPresentationController {
                
                presenter.sourceView = sender as? UIView
                presenter.sourceRect = (sender as AnyObject).bounds
            }
        }
        self.present(alert, animated: true, completion: nil)
    }
    
    /// profileUpdate : Profile Update function
    ///
    /// - Parameter sender: Any
    @IBAction func profileUpdate(_ sender: Any) {
        self.name.resignFirstResponder()
        self.email.resignFirstResponder()
        self.newPassword.resignFirstResponder()
        self.confirmPassword.resignFirstResponder()
        self.currentPassword.resignFirstResponder()
        
        //name validation
        if  self.name.text!.isEmpty{
            
            name.shakeView()
            if self.defaultsLang.string(forKey: "name_hint") != nil {
                let lg = defaultsLang.string(forKey: "name_hint")!
                self.view.makeToast(message: lg,duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
            }
            else{
                self.view.makeToast(message: "Enter your name",duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
            }
            return
        }
        
        //current password validation
        if  self.currentPassword.text!.isEmpty && self.statusOfChangePassword == true{
            
            currentPassword.shakeView()
            if self.defaultsLang.string(forKey: "valid_current_password") != nil {
                let lg = defaultsLang.string(forKey: "valid_current_password")!
                self.view.makeToast(message: lg,duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
            } else {
                self.view.makeToast(message: "Enter current password",duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
            }
            return
        }
        
        //password validation
        if ((self.newPassword.text?.isEmpty)! && self.statusOfChangePassword == true){
            self.newPassword.shakeView()
            
            self.view.makeToast(message: UserDefaults.standard.string(forKey: "text_password") ?? "Enter Valid Password", backgroundColor: nil,messageColor:UIColor.toast_message_Color())
        }
        
        else if self.statusOfChangePassword == true && newPassword.text!.length < 8 {
            newPassword.shakeView()
            self.view.makeToast(message: "Password length should be minimum 8 characters",duration: 5.0,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
            return
        }
        
        //confirm password validation
        else if self.confirmPassword.text!.isEmpty && self.statusOfChangePassword == true{
            self.confirmPassword.shakeView()
            if let con = UserDefaults.standard.string(forKey: "valid_confirm_password"){
                self.view.makeToast(message: con, backgroundColor: nil,messageColor:UIColor.red)
            }else{
                self.view.makeToast(message: "Please enter confirm password", backgroundColor: nil,messageColor:UIColor.red)
            }
            
            return
        }
        
        else if self.confirmPassword.text != self.newPassword.text{
            self.confirmPassword.shakeView()
            if let con = UserDefaults.standard.string(forKey: "valid_confirm_password"){
                self.view.makeToast(message: con, backgroundColor: nil,messageColor:UIColor.red)
            }else{
                self.view.makeToast(message: "Passwords do not match", backgroundColor: nil,messageColor:UIColor.red)
            }
            
            return
        }
        
        else{
            if ((self.confirmPassword.text) == (self.newPassword.text!)) && (self.statusOfChangePassword == true){
                self.changePasswordAPi()
            }
            
            else if (self.confirmPassword.text) == (self.newPassword.text!){
                self.updateProfileApiCalled()
            }
        }
    }
    
    
    /// openCamera : Camera open function
    func openCamera()
    {
        if(UIImagePickerController .isSourceTypeAvailable(UIImagePickerController.SourceType.camera)){
            imagePicker.allowsEditing = false
            //  self.setEdit = false
            imagePicker.sourceType = UIImagePickerController.SourceType.camera
            print("Image Picked")
            self .present(imagePicker, animated: true, completion: nil)
        }else{
           
            let ok =  UserDefaults.standard.string(forKey:"btn_ok") ?? "OK"
            let alertController = UIAlertController(title: "Warning", message: "You don't have camera", preferredStyle: .alert)
            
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
    
    /// openGallary : Gallery open Func
    func openGallary(){
        imagePicker.sourceType = UIImagePickerController.SourceType.photoLibrary
        imagePicker.allowsEditing = true
        self.setEdit = true
        self.present(imagePicker, animated: true, completion: nil)
    }
    
    /// imagePickerController : used for picking image and editing
    ///
    /// - Parameters:
    ///   - picker: UIImagePickerController
    ///   - info: [UIImagePickerController.InfoKey : Any]
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        isImageSet = true
        if (self.setEdit ==  true){
            if let pickedImage = info[UIImagePickerController.InfoKey.editedImage] as? UIImage {
                profileImage.contentMode = .scaleAspectFill
                //                image.contentMode = .scaleAspectFill
                //                image.clipsToBounds = true
                profileImage.clipsToBounds = true
                profileImage.image = pickedImage
                //image.image = pickedImage
                
                //self.image.image = self.setProfileImage(pickedImage, onImageView: image)
            }
        }
        else
        {
            if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
                
                //  image.contentMode = .ScaleAspectFit
                // image.image = pickedImage
                profileImage.image = pickedImage
            }
        }
        //let imageData:NSData = NSData.dataWithData(UIImageJPEGRepresentation(imageView.image!, 1.0)!)
        //let imageData = UIImagePNGRepresentation(imageView.image!)
        //self.set = true
        dismiss(animated: true, completion: nil)
    }

    /// setProfileImage : for setting profile image
    ///
    /// - Parameters:
    ///   - imageToResize: UIImage
    ///   - onImageView: UIImage
    /// - Returns: UIImage
    func setProfileImage(_ imageToResize: UIImage, onImageView: UIImageView) -> UIImage
    {
        let width = imageToResize.size.width
        let height = imageToResize.size.height
        
        var scaleFactor: CGFloat
        
        if(width > height)
        {
            scaleFactor = onImageView.frame.size.height / height;
        }
        else
        {
            scaleFactor = onImageView.frame.size.width / width;
        }
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: width * scaleFactor, height: height * scaleFactor), false, 0.0)
        imageToResize.draw(in: CGRect(x: 0, y: 0, width: width * scaleFactor, height: height * scaleFactor))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resizedImage!;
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
        
        border.borderColor = UIColor.darkGray.cgColor
        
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
    /// animateViewMoving : for animation of uiview
    ///
    /// - Parameters:
    ///   - up: Bool
    ///   - moveValue: CGFloat
    func animateViewMoving (_ up:Bool, moveValue :CGFloat){
        let movementDuration:TimeInterval = 0.3
        let movement:CGFloat = ( up ? -moveValue : moveValue)
        UIView.beginAnimations( "animateView", context: nil)
        UIView.setAnimationBeginsFromCurrentState(true)
        UIView.setAnimationDuration(movementDuration )
        self.view.frame = self.view.frame.offsetBy(dx: 0,  dy: movement)
        UIView.commitAnimations()
    }
    
    @objc func dissmissKeyboard()
    {
        view.endEditing(true)
    }
    
}

extension ProfileViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.callForProfileContent()
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}

/*
 self.name.resignFirstResponder()
 self.email.resignFirstResponder()
 self.newPassword.resignFirstResponder()
 self.confirmPassword.resignFirstResponder()
 self.currentPassword.resignFirstResponder()
 
 //name validation
 if  self.name.text!.isEmpty{
     shakeView(name)
     if self.defaultsLang.string(forKey: "name_hint") != nil {
         let lg = defaultsLang.string(forKey: "name_hint")!
         self.view.makeToast(message: lg,duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
     }
     else{
         self.view.makeToast(message: "Enter your Name",duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
     }
     return
 }
 
 //current password validation
 if  self.currentPassword.text!.isEmpty && self.statusOfChangePassword == true{
     shakeView(currentPassword)
     if self.defaultsLang.string(forKey: "valid_current_password") != nil {
         let lg = defaultsLang.string(forKey: "valid_current_password")!
         self.view.makeToast(message: lg,duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
     } else {
         self.view.makeToast(message: "Enter your current password.",duration: 5.0, backgroundColor: nil, messageColor: UIColor.red)
     }
     return
 }
 
 //new password validation
 else if self.newPassword.text!.isEmpty && self.statusOfChangePassword == true{
     self.shakeView(self.newPassword)
     self.view.makeToast(message: UserDefaults.standard.string(forKey: "text_password") ?? "Enter new password", backgroundColor: nil,messageColor:UIColor.toast_message_Color())
 }

 //confirm password validation
 else if self.confirmPassword.text!.isEmpty && self.statusOfChangePassword == true{
     self.shakeView(self.confirmPassword)
     if let con = UserDefaults.standard.string(forKey: "valid_confirm_password"){
         self.view.makeToast(message: con, backgroundColor: nil,messageColor:UIColor.red)
     }else{
         self.view.makeToast(message: "Enter confirm password", backgroundColor: nil,messageColor:UIColor.red)
     }
 }

 else{
     if self.currentPassword.text == self.newPassword.text {
         self.view.makeToast(message: "your new password cannot be same as current password",duration: 5.0,
                             backgroundColor: nil,
                             messageColor: UIColor.toast_message_Color())
     }

     if self.newPassword.text != self.confirmPassword.text {
         self.view.makeToast(message: "New password should match with the confirm password.",duration: 5.0,
                             backgroundColor: nil,
                             messageColor: UIColor.toast_message_Color())
     }

     
     else if self.statusOfChangePassword == true && newPassword.text!.length < 8  || newPassword.text!.length > 30 {
         shakeView(newPassword)
         //JLToast.makeText("Password is required.", duration: 1).show()
         if let lg = self.defaultsLang.string(forKey: "password_atleast_6_char") {
             self.view.makeToast(message: lg,duration: 5.0,
                                 backgroundColor: nil,
                                 messageColor: UIColor.toast_message_Color())
         }
         else{
             self.view.makeToast(message: "Password must be of at least 8 characters.",duration: 5.0,
                                 backgroundColor: nil,
                                 messageColor: UIColor.toast_message_Color())
         }
         return
     }

     if ((self.confirmPassword.text) == (self.newPassword.text!)) && (self.statusOfChangePassword == true){
         self.changePasswordAPi()
     }

     else{
         shakeView(self.confirmPassword)
         shakeView(self.newPassword)
         if let con = UserDefaults.standard.string(forKey: "password_donot_match"){
             self.view.makeToast(message: con, backgroundColor: nil,messageColor:UIColor.red)
         }else{
             self.view.makeToast(message: "New password does not match with the Confirm Password.", backgroundColor: nil,messageColor:UIColor.red)
         }
     }

     return
 }
 
 */
