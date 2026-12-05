//
//  LanguageViewController.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 20/02/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit

class LanguageViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIGestureRecognizerDelegate{
    
    var genreFilterArray:[GenreFilterModel] = [GenreFilterModel]()
    var window: UIWindow? = nil
    var menuIconArray:[String] = [String]()
    var selectedLangArray: [String] = [String]()
    
    @IBOutlet weak var tableView: UITableView!
    var tapBGGesture: UITapGestureRecognizer!
    @IBOutlet weak var myView: UIView!
    @IBOutlet weak var tableViewHeightAuto: NSLayoutConstraint!
    
    @IBOutlet weak var langtitle: UILabel!
    @IBOutlet weak var cancelButton: UIButton!
    //["Profile","Purchase history"]
    @IBOutlet weak var applyButton: UIButton!
    
    var apiCon:String!
    var activityIndicator:NVActivityIndicatorView!
    
    var objectC = Controller()
    
    var appDelegate:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var langCodeList :[String] = []
    var langNameList :[String] = []
    var selectOrder: String = ""
    var previousSelectedLanguage: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.accessibilityLabel = "page_title_language"
        self.navigationItem.removeBarButtonGlass()
        view.backgroundColor = UIColor(white: 0.0, alpha: 0.5)
        let value = UIInterfaceOrientation.portrait.rawValue
        UIDevice.current.setValue(value, forKey: "orientation")
        
        self.tableView.isHidden = false
        
        self.tableView.estimatedRowHeight = 40
        self.tableView.separatorColor = UIColor.clear
        self.tableView.tableFooterView = UIView()
        self.setNavigationBarMenu(viewController: .defaultVewController, titleText: UserDefaults.standard.string(forKey: "language_popup_language") ?? "Language")
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.selectedLangArray.append(UserDefaults.standard.string(forKey: "LangChoose")!)
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        self.previousSelectedLanguage = (UserDefaults.standard.string(forKey: "LangChoose") ?? "en")
        self.tableView.register(UINib(nibName: "MenuCell", bundle: nil), forCellReuseIdentifier: "MenuCell")
        self.tableView.register(UINib(nibName:"FilterSortbyTableViewCell",bundle:nil), forCellReuseIdentifier: "FilterSortbyTableViewCell")
        self.tableView.register(UINib(nibName: "FilterBy", bundle: nil), forCellReuseIdentifier: "FilterBy")
        
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(LanguageViewController.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        
        if let d = UserDefaults.standard.string(forKey: "app_select_language"){
            self.langtitle.text = d
        }else{
            self.langtitle.text = "Choose Language"
        }
        self.langtitle.isHidden = true
        if let h = UserDefaults.standard.string(forKey: "btn_apply"){
            self.applyButton.setTitle(h, for: UIControl.State.normal)
        }else{
            self.applyButton.setTitle("Apply", for: UIControl.State.normal)
            
        }
        self.applyButton.accessibilityIdentifier = "apply"
        self.applyButton.backgroundColor = UIColor.buttonColor()//hintcolor()
        self.applyButton.titleLabel?.font = UIFont.btnSignIn()
        self.applyButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.myView.backgroundColor = UIColor.appbackgroundColor()
        self.langtitle.textColor = UIColor.textColor()
        self.applyButton.backgroundColor = .gray
        self.applyButton.isEnabled = false
        self.window = UIWindow(frame: UIScreen.main.bounds)
    }
    
    /// cancelFunction : Cancel Button Function
    ///
    /// - Parameter sender:Any
    @IBAction func cancelFunction(_ sender: Any) {

        
        self.dismiss(animated: false, completion: nil)
        
    }
    
    
    /// applyFunction : Select Button After Language Choose
    ///
    /// - Parameter sender: Any
    @IBAction func applyFunction(_ sender: Any) {
        
        self.activityIndicator.startAnimating()
        self.selectOrder = self.selectedLangArray.joined(separator: ",")
        print("selectOrder:\(self.selectOrder)")
        let defaults = UserDefaults.standard
        defaults.setValue("yes", forKey: "setDefault")
        defaults.setValue(self.selectOrder, forKey: "LangChoose")
        defaults.synchronize()
        self.getLanguageTranslate()
        
    }
    /// getLanguageTranslate : For Getting the Language Choose Option
    /// - Retuns: Void
    /// getLanguageTranslate : Function for Language Translate
    /// - Returns: Void
    func getLanguageTranslate(){
        
        _ = UserDefaults.standard
        var languageCode = "en"
        if let c = UserDefaults.standard.string(forKey: "LangChoose")
        {
            languageCode = c
        }
        self.objectC.langTextPost(params: ["authToken": self.appDelegate.authToken, "lang_code": languageCode], url: self.appDelegate.appBaseUrl + "textTranslation") {
            (succeeded: Bool, msg: String) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                self.activityIndicator.startAnimating()
                if(!succeeded){
                
                }
                else
                {
                    if Storage.fileExists("textTranslation\(languageCode)App.json", in: .caches) {
                        Storage.remove("textTranslation\(languageCode)App.json", from: .caches)
                    }
                    if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                        Storage.addObject(Data(), to: .caches, as: "textTranslation\(languageCode)App.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                    }
                    
                    UserDefaults.standard.removeObject(forKey: "HomePageSecOffset")
                    UserDefaults.standard.removeObject(forKey: "sectionId")
                    UserDefaults.standard.removeObject(forKey: "sectionList")
                    UserDefaults.standard.removeObject(forKey: "totalContent")
                    Storage.clear(.caches)
                    
                    let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    let mainViewController = storyboard.instantiateViewController(withIdentifier: "HomePageTableViewController") as! HomePageTableViewController
                    let leftViewController = storyboard.instantiateViewController(withIdentifier: "LeftViewController") as! LeftViewController
                    let nvc: ActionBarNavController = ActionBarNavController(rootViewController: mainViewController)
                    let slideMenuController = ExSlideMenuController(mainViewController:nvc, leftMenuViewController: leftViewController)
                    //slideMenuController.automaticallyAdjustsScrollViewInsets = true
                    self.window?.backgroundColor = UIColor(red: 236.0, green: 238.0, blue: 241.0, alpha: 1.0)
                    self.window?.rootViewController = slideMenuController
                    self.window?.makeKeyAndVisible()
                }
                
            })
        }
        
    }
    

    
    /// Uses for Setting Button tapped
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        self.dismiss(animated: false, completion: nil)
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if(touch.view!.isDescendant(of: self.myView))
        {
            return false
        }
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.appDelegate.langNameList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterSortbyTableViewCell", for: indexPath) as! FilterSortbyTableViewCell
        cell.label.text = self.appDelegate.langNameList[indexPath.row]
        cell.selectionStyle = UITableViewCell.SelectionStyle.none
        cell.label.textColor = UIColor.textColor()
        
        
        
        if self.selectedLangArray.contains(self.appDelegate.langCodeList[indexPath.row]){
            cell.button.setFATitleColor(color: UIColor.buttonColor())
            cell.button.setFAIcon(icon: .FADotCircleO, iconSize: 23, forState: .normal)
        }
        else{
            cell.button.setFATitleColor(color: UIColor.hintcolor())
                cell.button.setFAIcon(icon: .FACircleO, iconSize: 23, forState: .normal)
              
        }
        self.tableView.layoutIfNeeded()
        return cell
    }
    
    var genreFilterAppend:[String] = [String]()
    var isGenreName:Bool = false
    var isChecked:Bool = false
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.selectedLangArray.remove(at: 0)
        self.selectedLangArray.append(self.appDelegate.langCodeList[indexPath.row])
        self.tableView.reloadData()
        self.applyButton.backgroundColor = UIColor.buttonColor()
        self.applyButton.isEnabled = true
        if previousSelectedLanguage == self.appDelegate.langCodeList[indexPath.row]{
            self.applyButton.isEnabled = false
            self.applyButton.backgroundColor = .gray
        }
        
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 50//UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        let header = view as! UITableViewHeaderFooterView
        if let d = UserDefaults.standard.string(forKey: "app_select_language"){
            header.textLabel?.font = UIFont(name: d, size: 15)
            header.textLabel?.textColor = UIColor.lightGray
            
        }else{
            header.textLabel?.font = UIFont(name: "Choose Language", size: 15)
            header.textLabel?.textColor = UIColor.lightGray
        }
        
    }
}
