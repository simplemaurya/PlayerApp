//
//  LeftViewController.swift
//  SlideMenuControllerSwift
//
//  Created by Yuji Hato on 12/3/14.
//

import UIKit
import MediaPlayer

enum LeftMenu: Int {
    case home = 0
    // case profile
    // case favorites
    //  case feedback
    //  case settings
    
}
protocol LeftMenuProtocol : class {
    func changeViewController()
}
class LeftViewController: UIViewController , UITableViewDelegate, UITableViewDataSource
{
    
    @IBOutlet weak var tableView: UITableView!
    var arrSelectedSectionIndex = [String]()
    var isMultipleExpansionAllowed: Bool!
    
    let count = 20
    
    
    let menus = ["Contact Us"]
    var homeViewController: UIViewController!
    var profileViewController:UIViewController!
    
    var settingsViewController: UIViewController!
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var permalink: String?
    var tap_menu:Bool = false
    var isInternetAvailable: Bool = false
    var alertUtility = AlertUtility()
    @IBOutlet weak var tableViewVerSpace: NSLayoutConstraint!
    
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var exitButton: UIButton!
    
    func backButtonPressed(_ sender:AnyObject)
    {
        if self.appDelegate.lang == "ar" {
            self.closeRight()
        } else {
            self.closeLeft()
        }
        
    }
    
    
    var imageHeaderView: ImageHeaderView!
    var imgHeader: ImageHeader!
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    
        if (Device.IS_IPHONE_X){
            self.imageHeaderView.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: 220)
            self.tableViewVerSpace.constant = 220
        }
        else{
            self.imageHeaderView.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: 200)
            self.tableViewVerSpace.constant = 200
        }
        
        
        
        self.view.layoutIfNeeded()
        
        
        
    }
    
    
    
    
    override func viewWillLayoutSubviews() {
        
        self.tableView.separatorStyle = .none
        self.tableView.separatorColor = UIColor.black
        
    }
    
    
    
    var staticArrayKey:[String] = [String]()
    var staticArray:[String] = [String]()
    
    
    
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        isMultipleExpansionAllowed = true
        arrSelectedSectionIndex = [String]()
        
        if !isMultipleExpansionAllowed {
            arrSelectedSectionIndex.append(String(count + 2))
        }
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        self.imageHeaderView = ImageHeaderView.loadNib()
        self.view.addSubview(self.imageHeaderView)
        
        //table view register
        self.tableView.register(UINib(nibName: "MenusTableViewCell", bundle: nil), forCellReuseIdentifier: "MenusTableViewCell")
        
        self.tableView.register(UINib(nibName: "MenusTableViewCellHeader", bundle: nil), forCellReuseIdentifier: "MenusTableViewCellHeader")
        
        self.tableView.register(UINib(nibName: "MenuShowingBelow", bundle: nil), forCellReuseIdentifier: "MenuShowingBelow")
        
        if targetName == "Muvi Onyx"{
            self.bottomConstraint.constant = 49
            self.exitButton.setTitle(UserDefaults.standard.string(forKey: "exit_app") ?? "Exit App", for: .normal)
             self.exitButton.backgroundColor = UIColor.buttonColor()
             self.exitButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
            
             self.exitButton.addTarget(self, action: #selector(exitButtonClicked),for: UIControl.Event.touchUpInside)
        }
        else {
            self.bottomConstraint.constant = 0
        }
        
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        let mainViewController = storyboard.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
        
        mainViewController.call = "2"
        
        self.homeViewController = UINavigationController(rootViewController: mainViewController)
        
        NotificationCenter.default.addObserver(self, selector: #selector(LeftViewController.remoteRefresh(_:)), name: NSNotification.Name(rawValue: "remoteRefreshLeft"), object: nil)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
    }
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.barStyle = .black
    }
    
    
    var objectC = Controller()
    
    
    
    //    func remoteRefresh(_ notification: NSNotification)
    //    {
    //        print("Reloading the view")
    //        self.objectC.getmenulist(["authToken": (self.appDelegate.authToken),"lang_code": UserDefaults.standard.string(forKey: "LangChoose")!], url: (self.appDelegate.appBaseUrl) + "getMenuList") {
    //            (succeeded: Bool, msg: String) -> () in
    //            //  var alert = UIAlertView(title: "Success!", message: msg, delegate: nil, cancelButtonTitle: "Okay.")
    //
    //            if(succeeded) {
    //                // alert.title = "Success!"
    //                //alert.message = msg
    //
    //            }
    //            else {
    //                //  alert.title = "Invalid Credentials : ("
    //                // alert.message = msg
    //            }
    //
    //            // Move to the UI thread
    //            DispatchQueue.main.async(execute: { () -> Void in
    //                // Show the alert
    //                if(!succeeded){
    //                    //    alert.show()
    //
    //
    //
    //                }
    //                else
    //                {
    //                    self.tableView.reloadData()
    //
    //                }
    //
    //            })
    //        }
    //
    //    }
    
    /// This function will reload the Menu in corresponding language after language is changed.
    ///
    /// - Parameter notification: It is used for information broadcast through a notification center to all registered observers.
    @objc func remoteRefresh(_ notification: NSNotification)
    {
        print("Reloading the view for permalink:-\(String(describing: permalink))")
        self.objectC.getmenulist(["authToken": (self.appDelegate.authToken)], url: (self.appDelegate.appBaseUrl) + "getAppMenu") {
            (succeeded: Bool, msg: String) -> () in
            //  var alert = UIAlertView(title: "Success!", message: msg, delegate: nil, cancelButtonTitle: "Okay.")
            
            if(succeeded) {
                // alert.title = "Success!"
                //alert.message = msg
                
            }
            else {
                //  alert.title = "Invalid Credentials : ("
                // alert.message = msg
            }
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                if(!succeeded){
                    //    alert.show()
                    
                    
                    
                }
                else
                {
                    self.tableView.reloadData()
                    
                }
                
            })
        }
        
    }
    
    /// This function is used to navigate to the ViewController as per the menu choosen by user.
    func changeViewController() {
        
        self.slideMenuController()?.changeMainViewController(self.homeViewController, close: true)
        
    }
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1 //VDHomePageData.shared.menuModelArray.count
    }
    
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        return VDHomePageData.shared.menuModelArray.count
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tableView.reloadData()
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 52 // 30
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0.0
    }
    
    func getContentCell(for section: Int) -> MenusTableViewCellHeader? {
        
        let headerView: MenusTableViewCellHeader? = tableView.dequeueReusableCell(withIdentifier: "MenusTableViewCellHeader") as? MenusTableViewCellHeader
        headerView?.ppvCategoryView.isHidden = true
        
        headerView?.label1.setTitle(VDHomePageData.shared.menuModelArray[section].menuTitle, for: .normal)
        headerView?.label1.setTitle(VDHomePageData.shared.menuModelArray[section].menuTitle, for: .selected)
        
        //added by dipya for tags
        //        headerView?.accessibilityLabel = String(section)
        headerView?.images1.backgroundColor = UIColor.buttonColor()
        headerView?.btnforView.backgroundColor = UIColor.clear
        headerView?.backgroundColor = UIColor.appbackgroundColor()
        headerView?.label1.isAccessibilityElement = true;
        headerView?.accessibilityIdentifier = "menu" + String(section + 1)
        headerView?.label1.accessibilityIdentifier = "menu" + String(section + 1)
        headerView?.myView1.backgroundColor = UIColor.descriptionTextColor()
        // headerView?.label1.setTitleColor(UIColor.textColor(),for: .normal)
        headerView?.label1.setTitleColor(UIColor.textColor(),for: .normal)
        headerView?.label1.setTitleColor(UIColor.textColor(),for: .selected)
        headerView?.label1.titleLabel?.font = UIFont.lblNormal().withSize(16)
       
        headerView?.label1.contentHorizontalAlignment = .left
    
        headerView?.label1.addTarget(self, action: #selector(self.btnTapShowHideSection), for: .touchUpInside)
        headerView?.btnExpandable.isHidden = true
        headerView?.myView1.isHidden = true
//        if VDHomePageData.shared.menuModelArray[section].menuTitle == "Settings" {
//            headerView?.myView1.isHidden = false
//        }
        headerView?.btnExpandable?.tag = section
        headerView?.label1?.tag = section
        headerView?.selectionStyle = .none
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
        // return self.getContentCell(for: section)
    }
    
    
    /// This function is used to show or hide the submenus under a particular menu section.
    @objc func btnTapShowHideSection(_ sender: UIButton) {
        
        print("btnTapShowHideSection @@@@@ \(VDHomePageData.shared.menuModelArray[sender.tag].menuType)")
        
        switch VDHomePageData.shared.menuModelArray[sender.tag].menuType {
        case "main":
            print("main")
            let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
            mainViewController.call = "2"
            
//            mainViewController.contentType = VDHomePageData.shared.menuModelArray[sender.tag].
            mainViewController.titleName = VDHomePageData.shared.menuModelArray[sender.tag].menuTitle ?? ""
            mainViewController.permalink = VDHomePageData.shared.menuModelArray[sender.tag].categoryUuid
            mainViewController.contentCategoryUuid = VDHomePageData.shared.menuModelArray[sender.tag].categoryUuid ?? ""
            let navBar = ActionBarNavController(rootViewController: mainViewController)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
//            self.navigationController?.pushViewController(mainViewController, animated: true)
        case "settings":
            print("settings")
            let destination = SettingsViewController(nibName: "SettingsViewController", bundle: nil)
//            let navigationBar = ActionBarNavController(rootViewController: destination)
            let navigationBar = UINavigationController(rootViewController: destination)
            navigationBar.modalPresentationStyle = .fullScreen
            self.present(navigationBar, animated: false, completion: nil)
//            self.navigationController?.pushViewController(destination, animated: true)
        case "contactus":
            print("contactus")
            let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "ContactUsViewController") as! ContactUsViewController
            
            let navBar = UINavigationController(rootViewController: mainViewController)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
//        case "downloads":
//            print("downloads")
//            let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
//            mainViewController.isInternetAvailable = self.isInternetAvailable
//            let navBar = ActionBarNavController(rootViewController: mainViewController)
//            navBar.modalPresentationStyle = .fullScreen
//            self.present(navBar, animated: false, completion: nil)

        case "static":
            print("static")
            let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
            mainViewController.permalink = VDHomePageData.shared.menuModelArray[sender.tag].url ?? ""
            mainViewController.tileName = VDHomePageData.shared.menuModelArray[sender.tag].menuTitle ?? ""
            let navBar = UINavigationController(rootViewController: mainViewController)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
        default:
            print("default")
        }
        
        self.closeLeft()
    }
    
//    @objc func btnTapShowHideSection(_ sender: UIButton) {
//
//
//        if self.appDelegate.subMenuTitleMain[sender.tag].count > 0{
//
//
//
//            if !sender.isSelected {
//                if !isMultipleExpansionAllowed {
//
//                    //if you have indexPath
//                    self.arrSelectedSectionIndex.remove(at: 0)
//                    self.arrSelectedSectionIndex.insert(String(sender.tag), at: (0))
//
//                }
//                else {
//                    self.arrSelectedSectionIndex.append(String(sender.tag))
//                }
//
//                sender.isSelected = true
//            }
//
//            else {
//                sender.isSelected = false
//
//                if arrSelectedSectionIndex.contains(String(sender.tag)) {
//                    arrSelectedSectionIndex.remove(at: arrSelectedSectionIndex.firstIndex(of: String(sender.tag))!)
//                }
//            }
//            if !isMultipleExpansionAllowed {
//                tableView.reloadData()
//            }
//            else {
//                tableView.reloadData()
//
//            }
//
//        }
//        else{
//
//
//            if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "my_library")
//            {
//                sender.accessibilityIdentifier = "my_library"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "LibraryViewController") as! LibraryViewController
//
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//
//                //                if self.appDelegate.lang == "ar" {
//                //                    self.closeRight()
//                //                } else {
//                //                    self.closeLeft()
//                //                }
//            }
//
//            else if self.appDelegate.myList[sender.tag] == "Watch History"//UserDefaults.standard.string(forKey: "watch_history")
//            {
//                sender.accessibilityIdentifier =  "watch_history"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "WatchHistoryViewController") as! WatchHistoryViewController
//
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//                //                if self.appDelegate.lang == "ar" {
//                //                    self.closeRight()
//                //                } else {
//                //                    self.closeLeft()
//                //                }
//            }
//
//            else if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "my_download") ?? "My Download"
//            {
//                sender.accessibilityIdentifier = "my_download"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "OfflineViewController") as! OfflineViewController
//                mainViewController.isInternetAvailable = self.isInternetAvailable
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//                //                self.closeLeft()
//            }
//
//            else if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "my_uploads")
//            {
//                sender.accessibilityIdentifier = "my_uploads"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "UploadsViewController") as! UploadsViewController
//                mainViewController.contentType = "movie"
//                let defaults = UserDefaults.standard
//                defaults.set("movie", forKey: "localPermalink")
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//                //                self.closeLeft()
//
//            }
//            else if self.appDelegate.myList[sender.tag] == "Purchase History"//UserDefaults.standard.string(forKey: "purchase_history")
//            {
//                sender.accessibilityIdentifier = "purchase"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "PurchaseHistoryViewController") as! PurchaseHistoryViewController
//
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//                //                self.closeLeft()
//            }
//            else if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "my_favourite")
//            {
//                sender.accessibilityIdentifier = "my_favourite"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "FavouriteViewController") as! FavouriteViewController
//
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//                //                self.closeLeft()
//            }
//            else if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "followings") ?? "Followings"
//            {
//                //sender.accessibilityIdentifier = "my_favourite"
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "FollowListingViewController") as! FollowListingViewController
//
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//                //                self.closeLeft()
//            }
//
//            else if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "my_playlist") ?? "My Playlist"
//            {
//                let destination = MyPlaylistViewController(nibName: "MyPlaylistViewController", bundle: nil)
//
//                destination.posterUrl = ""
//                destination.name = ""
//                destination.genre = ""
//
//                let navBar = ActionBarNavController(rootViewController: destination)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//                //                //sender.accessibilityIdentifier = "my_favourite"
//                //                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "MyPlaylistViewController") as! MyPlaylistViewController
//                //
//                //                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                //
//                //                self.present(navBar, animated: false, completion: nil)
//
//                //                self.closeLeft()
//            }
//            else if self.appDelegate.myList[sender.tag] == "My Plans"//UserDefaults.standard.string(forKey: "my_plan")
//            {
//                sender.accessibilityIdentifier =  ""
//                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
//                let destination = storyboard.instantiateViewController(withIdentifier: "MyPlanViewController") as! MyPlanViewController
//
//                let navigationController = ActionBarNavController(rootViewController: destination)
//                 navigationController.modalPresentationStyle = .fullScreen
//                self.present(navigationController, animated: false, completion: nil)
//
//                //                self.closeLeft()
//            }
//                //for onyx exit app feature - by dipya
//            else if self.appDelegate.myList[sender.tag] == "Show My DeviceId"{
//                let alert = UIAlertController(title: "My DeviceId", message: UserDefaults.standard.string(forKey: "UDIDKEY"), preferredStyle: .alert)
//                alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { action in
//                    switch action.style{
//                    case .default:
//                        self.closeLeft()
//                        print("default")
//
//                    case .cancel:
//                        print("cancel")
//
//                    case .destructive:
//                        print("destructive")
//
//
//                    }}))
//                self.present(alert, animated: true, completion: nil)
//
//            }
//            else if self.appDelegate.myList[sender.tag] == "Settings" { //UserDefaults.standard.string(forKey: "settings"){
//                let destination = SettingsViewController(nibName: "SettingsViewController", bundle: nil)
//                let navigationBar = ActionBarNavController(rootViewController: destination)
//                  navigationBar.modalPresentationStyle = .fullScreen
//                self.present(navigationBar, animated: false, completion: nil)
//                //                closeLeft()
//            }
//
//            else if self.appDelegate.myList[sender.tag] == UserDefaults.standard.string(forKey: "contact_us")
//            {
//
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "ContactUsViewController") as! ContactUsViewController
//
//                let navBar = UINavigationController(rootViewController: mainViewController)
//                  navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//
//
//                //                self.closeLeft()
//
//            }
//            else if self.appDelegate.myList[sender.tag] == "Plusnights Privacy Policy"
//            {
//
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
//                mainViewController.permalink = "privacy-policy"
//                mainViewController.tileName = "Plusnights Privacy Policy"
//                let navBar = UINavigationController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//                //                self.closeLeft()
//
//            }
//            else if self.appDelegate.myList[sender.tag] == "Plusnights Terms of Use"
//            {
//
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
//                mainViewController.permalink = "terms-of-use"
//                mainViewController.tileName = "Plusnights Terms of Use"
//                let navBar = UINavigationController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//                //                self.closeLeft()
//            }
//            else if self.appDelegate.staticPage.count > 0 && (self.appDelegate.footer_menuDis[sender.tag] == "1" || self.appDelegate.footer_menuDis[sender.tag] == "2")
//            {
//
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
//                print("tag: \(sender.tag)")
//                if UserDefaults.standard.string(forKey: "Keylogin") != nil{
//                    mainViewController.permalink = self.appDelegate.myPermalinkList[sender.tag]
//                    mainViewController.tileName = self.appDelegate.myList[sender.tag]
//                }else{
//                    mainViewController.permalink = self.appDelegate.myPermalinkList[sender.tag]
//                    mainViewController.tileName = self.appDelegate.myList[sender.tag]
//                }
//                mainViewController.linkType = self.appDelegate.footer_menuDis[sender.tag]
//                let navBar = UINavigationController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//                self.present(navBar, animated: false, completion: nil)
//                //                self.closeLeft()
//            }
////            else if self.appDelegate.staticPage.count > 0 && (self.appDelegate.footer_menuDis[sender.tag] == "3")
////            {
////                if self.appDelegate.myPermalinkList[sender.tag] == "faqs" || self.appDelegate.myPermalinkList[sender.tag] == "blog"  {
////                    let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
////                    print("tag: \(sender.tag)")
////                    if UserDefaults.standard.string(forKey: "Keylogin") != nil{
////                        mainViewController.permalink = self.appDelegate.appDomainName + self.appDelegate.lang + "/" + self.appDelegate.myPermalinkList[sender.tag]
////                        mainViewController.tileName = self.appDelegate.myList[sender.tag]
////                    }else{
////                        mainViewController.permalink = self.appDelegate.appDomainName +  self.appDelegate.lang + "/" + self.appDelegate.myPermalinkList[sender.tag]
////                        mainViewController.tileName = self.appDelegate.myList[sender.tag]
////                    }
////                    mainViewController.linkType = "2"
////                    let navBar = UINavigationController(rootViewController: mainViewController)
////                    navBar.modalPresentationStyle = .fullScreen
////                    self.present(navBar, animated: false, completion: nil)
////                }
////                else if self.appDelegate.myPermalinkList[sender.tag] == "muvikart" || self.appDelegate.myPermalinkList[sender.tag] == "playout"{
////                     self.alertUtility.showAlertDefault(vc: self, message: "This feature is not supported in the current application. Please contact admin or support for further assistance")
////                }
////
////                //                self.closeLeft()
////            }
//            else
//            {
//                if self.appDelegate.myPermalinkList[sender.tag] == "faqs" || self.appDelegate.myPermalinkList[sender.tag] == "blog"  {
//                    let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "AboutUsViewController") as! AboutUsViewController
//                    print("tag: \(sender.tag)")
//                    if UserDefaults.standard.string(forKey: "Keylogin") != nil{
//                        mainViewController.permalink = self.appDelegate.appDomainName + self.appDelegate.lang + "/" + self.appDelegate.myPermalinkList[sender.tag]
//                        mainViewController.tileName = self.appDelegate.myList[sender.tag]
//                    }else{
//                        mainViewController.permalink = self.appDelegate.appDomainName +  self.appDelegate.lang + "/" + self.appDelegate.myPermalinkList[sender.tag]
//                        mainViewController.tileName = self.appDelegate.myList[sender.tag]
//                    }
//                    mainViewController.linkType = "2"
//                    let navBar = UINavigationController(rootViewController: mainViewController)
//                    navBar.modalPresentationStyle = .fullScreen
//                    self.present(navBar, animated: false, completion: nil)
//                }
//                else if self.appDelegate.myPermalinkList[sender.tag] == "muvikart" || self.appDelegate.myPermalinkList[sender.tag] == "playout"{
//                    self.alertUtility.showAlertDefault(vc: self, message: "This feature is not supported in the current application. Please contact admin or support for further assistance")
//                }
//                else
//                {
//                let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
//
//                mainViewController.call = "2"
//
//                mainViewController.contentType = self.appDelegate.myPermalinkList[sender.tag]
//                mainViewController.titleName = self.appDelegate.myList[sender.tag]
//                mainViewController.permalink = self.appDelegate.myPermalinkList[sender.tag]
//                print("Provided permalink:-\(self.appDelegate.myPermalinkList[sender.tag])")
//
//                let navBar = ActionBarNavController(rootViewController: mainViewController)
//                 navBar.modalPresentationStyle = .fullScreen
//            self.present(navBar, animated: false, completion: nil)
//             }
//
//            }
//
//
//                self.closeLeft()
//
//        }
//    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        return self.getContentCell(for: indexPath.row) ?? UITableViewCell()
        
//        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuShowingBelow", for: indexPath) as! MenuShowingBelow
//
//        let arrayName = self.appDelegate.subMenuTitleMain[indexPath.section]
//        print("Array Name :- \(arrayName)")
//        print("Name :- \(arrayName[indexPath.row])")
//        cell.backgroundColor = UIColor.appbackgroundColor()
//
//        cell.labelSPec.text = arrayName[indexPath.row]
//        cell.labelSPec.isAccessibilityElement = true;
//        cell.accessibilityIdentifier = "submenu" + String(indexPath.row + 1)
//        cell.labelSPec.accessibilityIdentifier = "submenu" + String(indexPath.row + 1)
//
//        cell.labelSPec.textColor = UIColor.textColor()
//        cell.labelSPec.font = UIFont.lblNormal().withSize(16)
//        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath, animated: true)
        
        let mainViewController = self.storyboard!.instantiateViewController(withIdentifier: "ViewAllController") as! ViewAllController
        mainViewController.call = "2"
        
        guard self.appDelegate.myPermalinkList.count != 0 else {
            // self.closeLeft()
            return
        }
        
        if self.appDelegate.subMenuTitleMain.count > indexPath.section,
            self.appDelegate.subMenuTitleMain[indexPath.section].count > 0 {
            
            let arrayPermalink = self.appDelegate.subMenuPermalinkMain[indexPath.section]
            let arrayTitle = self.appDelegate.subMenuTitleMain[indexPath.section]
            mainViewController.permalink = arrayPermalink[indexPath.row]
            mainViewController.contentType = arrayPermalink[indexPath.row]
            mainViewController.titleName = arrayTitle[indexPath.row]
            
        }
        else
        {
            mainViewController.permalink = self.appDelegate.myPermalinkList[indexPath.row]
            mainViewController.contentType = self.appDelegate.myPermalinkList[indexPath.row]
            mainViewController.titleName = self.appDelegate.myList[indexPath.row]
        }
        
        let navBar = ActionBarNavController(rootViewController: mainViewController)
         navBar.modalPresentationStyle = .fullScreen
        self.present(navBar, animated: false, completion: nil)
      
        self.closeLeft()
      
    }
    
    
    /// Exit App Button action for Onyx Target
    @objc func exitButtonClicked(){
        
        
        print("logout success")
        var alert:String = ""
        var sign_out_warning:String = ""
        
        sign_out_warning = UserDefaults.standard.string(forKey: "app_exit_message") ?? "Are you sure you want to Exit App ?"
        
        alert = "Alert"
        var btncancel:String = ""
        
        btncancel = "Cancel"
        var logout:String = ""
        
        logout = UserDefaults.standard.string(forKey: "exit_app") ?? "Exit App"
        let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
        
        //Create and add the Cancel action
        let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
        }
        actionSheetController.addAction(cancelAction)
        //Create and an option action
        let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
            
            AudioPlayerManager.shared.stop(clearQueue: true)
            self.appDelegate.currentQueue.removeAll()
            AudioPlayerManager.shared.stop()
            AudioPlayerManager.shared.pause()
            CurrentDownloadEntity.deleteAll()
            ContentDetailsEntity.deleteAll()
            CacheData.deleteAll()
            AudioPlayerManager.shared.stop(clearQueue: true)
            
            UserDefaults.standard.removeObject(forKey: "refreshToken")
            UserDefaults.standard.removeObject(forKey: "jwtToken")
            UserDefaults.standard.removeObject(forKey: "Keylogin")
            UserDefaults.standard.removeObject(forKey: "id")
            UserDefaults.standard.removeObject(forKey: "registeredemail")
            UserDefaults.standard.removeObject(forKey: "subscribed")
            UserDefaults.standard.removeObject(forKey: "loginDate")
            UserDefaults.standard.removeObject(forKey: "FacebookLoginSuccess")
            UserDefaults.standard.removeObject(forKey: "AuthToken_onyx")
            UserDefaults.standard.removeObject(forKey: "getAuthToken_onyx")
            UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
            MuviPIPVideoPlayer.shared.destroy()
            //Close video player before audio player plays
            if self.appDelegate.pictureInPictureController != nil {
                if self.appDelegate.pictureInPictureController.isPictureInPictureActive {
                    self.appDelegate.stopPIP = true
                    self.appDelegate.pictureInPictureController.stopPictureInPicture()
                }
            }
            UIApplication.shared.endReceivingRemoteControlEvents()
            MPNowPlayingInfoCenter.default().nowPlayingInfo = [:]
            self.appDelegate.subscriptionPlans.removeAll()
            self.appDelegate.subscribedPPVPlans.removeAll()
            self.appDelegate.unsubscribedPPVPlans.removeAll()
            UserDefaults.standard.synchronize()
            NSLog("Removed Key")
            
            
            let viewCon:UIViewController = self
            self.appDelegate.isStartAnimating = true
            //                    self.navController.hideDropDownMenu()
//            let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
//            let destination : AdminnSignupViewController = storyboard.instantiateViewController(withIdentifier: "AdminnSignupViewController") as! AdminnSignupViewController
//
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            viewCon.present(navigationController, animated: false, completion: nil)
            exit(0)
        }
        
        actionSheetController.addAction(nextAction)
        self.present(actionSheetController, animated: true, completion: nil)
        
        //Add a text field
       
        self.closeLeft()
    }
}


