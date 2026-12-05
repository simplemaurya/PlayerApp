//
//  MenuViewController.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 04/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
//import KFSwiftImageLoader
//import ASToast
//import NVActivityIndicatorView

protocol MyProtocol {
    func setResultOfBusinessLogic(valueSent: String, secondValue:String)
}

class MenuViewControllers: UIViewController, UITableViewDataSource, UITableViewDelegate, UIGestureRecognizerDelegate{
    let defaultsLang = UserDefaults.standard
    
    let notif = Notification.Name.init(rawValue: "abc")
    var delegate:MyProtocol?
    @IBOutlet weak var tableView: UITableView!
    var tapBGGesture: UITapGestureRecognizer!
    @IBOutlet weak var myView: UIView!
    
   // var sortArray = ["Last Update","Release Date","Alphabetic A-Z","Alphabetic Z-A"]
    var sortArray:[String] = [String]()
    
    var sendSortArray = ["lastupload","releasedate","sortasc","sortdesc"]
    
    var showGenreOrderInHederArray:[String]!
    var selectedStortedArray = ["lastupload"]
    let sectionHeaderTitleArray = ["Filter By","Sort By",]
    
    @IBOutlet weak var tableViewHeightAuto: NSLayoutConstraint!
    
    var genreFilterArray:[GenreFilterModel] = [GenreFilterModel]()
    
    var menuIconArray:[String] = [String]()
    var selectedGenreArray:[String] = [String]()
    
    var apiCon:String!
    var activityIndicator:NVActivityIndicatorView!
    
    var objectC = Controller()
    
    var appDelegate:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var selectgen: String = ""
    var selectOrder: String = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            
            self.tableViewHeightAuto.constant = 820
        }
        else{
            self.tableViewHeightAuto.constant = self.view.frame.size.height - 60
        }
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        self.sortArray = [self.defaultsLang.string(forKey: "sort_last_uploaded")!, self.defaultsLang.string(forKey: "sort_release_date")!, self.defaultsLang.string(forKey: "sort_alpha_a_z")!, self.defaultsLang.string(forKey: "sort_alpha_z_a")!]
        
        self.tableView.register(UINib(nibName: "MenuCell", bundle: nil), forCellReuseIdentifier: "MenuCell")
        
        self.tableView.register(UINib(nibName: "FilterBy", bundle: nil), forCellReuseIdentifier: "FilterBy")
        
        self.tableView.register(UINib(nibName: "MenuCellName", bundle: nil), forCellReuseIdentifier: "MenuCellName")
        
        
        self.tableView.estimatedRowHeight = 150
        self.tableView.rowHeight = UITableView.automaticDimension
        
        tapBGGesture = UITapGestureRecognizer(target: self, action: #selector(MenuViewControllers.settingsBGTapped))
        tapBGGesture.delegate = self
        tapBGGesture.numberOfTapsRequired = 1
        tapBGGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapBGGesture)
        
        if let con = UserDefaults.standard.string(forKey: "Keylogin")
        {
            
                self.GenreList()
            
        }
        else
        {
            if self.apiCon == "second"
            {
                self.GenreList()
            }
            else
            {
                self.tableView.isHidden = false
                self.menuIconArray += ["Login"]
                self.tableViewHeightAuto.constant = 30
            }
        }
        
        
    }
    
    
    func GenreList()
    {
        activityIndicator.startAnimating()
        self.objectC.getGenreList(["authToken": self.appDelegate.authToken], url: self.appDelegate.appBaseUrl + "getGenreList"){ (_ succeeded: Bool, _ msg: String, _ data:[String]) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                self.activityIndicator.stopAnimating()
                
                print("okay here")
                
                if(!succeeded)
                {
                    print("error error")
                    //                    self.view.makeToast(message: "Error in data Fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }
                else
                {
                    
                    self.menuIconArray = data
                    
                    /* print("now now")
                     
                     print("here here")
                     var billBeforeTax = 30 // Interpreted as an Integer
                     var taxPercentage = self.menuIconArray.count
                     // Interpreted as a Double
                     var tax = CGFloat(billBeforeTax * taxPercentage)
                     
                     self.tableViewHeightAuto.constant = tax + 190.0*/
                    
                    //self.tableViewHeightAuto.constant = (self.menuIconArray.count) * (45)
                    
                    self.tableView.isHidden = false
                    self.tableView.reloadData()
                    
                    print(self.menuIconArray)
                }
                
            })
        }
    }
    
    @objc func settingsBGTapped()  {
        
        print("Called gesture")
        if self.selectedGenreArray.count > 0{
            if self.selectedGenreArray.count > 1{
                self.selectgen = selectedGenreArray.joined(separator: ",")
            }
            else
            {
                
                self.selectgen = selectedGenreArray[0]
            }
        }
        //print(selectedGenreArray)
        self.selectOrder = selectedStortedArray.joined(separator: ",")
        print("selectedgenre:\(self.selectgen)")
        print("selectOrder:\(self.selectOrder)")
        
        //let stringRepresentation = array.joinWithSeparator("-") // "1-2-3"
        
        
        delegate?.setResultOfBusinessLogic(valueSent: self.selectgen, secondValue: self.selectOrder)
        
        self.dismiss(animated: false, completion: nil)
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if(touch.view!.isDescendant(of: self.tableView))
        {
            return false
        }
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if section == 0{
            return self.menuIconArray.count
        }
        else
        {
            return self.sortArray.count
        }
        
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if indexPath.section == 0{
            
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "FilterBy", for: indexPath) as! FilterBy
            
            cell.selectionStyle = UITableViewCell.SelectionStyle.none
            
            cell.filterName.text = self.menuIconArray[indexPath.row]
            cell.filterName.font = UIFont.filterlblNormal()//UIFont(name: "RobotoCondensed", size: 15)
            //cell.filterName.textColor = UIColor.init(hex: "669900", alpha: 1.0)
            
            
            if self.selectedGenreArray.contains(self.menuIconArray[indexPath.row]){
                // cell.checkButton.image = UIImage(named: "circle-fill.png")
                
                
                //checked button from fontawesome by dipya
                
                //cell.checkButton.setImage(UIImage(named:"checked"), for: .normal)
                cell.checkButton.setFATitleColor(color: UIColor.buttonColor())
                cell.checkButton.setFAIcon(icon: .FACheckCircle, iconSize: 55, forState: .normal)
                //checked  checkbox.png
            }
                //unchecked.png
            else{
                
                //unchecked button from fontawesome by dipya
                
                //cell.checkButton.setImage(UIImage(named:"unchecked"), for: .normal)
//                cell.checkButton.setFATitleColor(color: UIColor.buttonColor())
                cell.checkButton.setFAIcon(icon: .FACircle, iconSize: 55, forState: .normal)
            }
            return cell
            
        }
            
        else
        {
            //sendSortArray
            let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath) as! MenuCell
            cell.selectionStyle = UITableViewCell.SelectionStyle.none

            if self.selectedStortedArray.contains(self.sendSortArray[indexPath.row]){
                
                //circle-fill button from fontawesome by dipya
                
//                cell.menuIcon.setFAIcon(icon: .FADotCircleO, iconSize: 55, forState: .normal)
                cell.menuIcon.image = UIImage(named: "circle-fill.png")
            }
            else{
                
                //circle-outline button from fontawesome by dipya
                
//                cell.menuIcon.setFAIcon(icon: .FACircle, iconSize: 55, forState: .normal)
                cell.menuIcon.image = UIImage(named: "circle-outline.png")
            }
            
            
            cell.menuLable.text = self.sortArray[indexPath.row]
            cell.menuLable.font = UIFont.filterlblNormal()

            return cell
            
        }
    }
    
    var genreFilterAppend:[String] = [String]()
    var isGenreName:Bool = false
    var isChecked:Bool = false
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if indexPath.section == 1{
            
            
            self.selectedStortedArray.remove(at: 0)
            self.selectedStortedArray.append(self.sendSortArray[indexPath.row])
            
            
        }
        else
        {
            if self.selectedGenreArray.contains(self.menuIconArray[indexPath.row]){
                self.selectedGenreArray.remove(at: self.selectedGenreArray.firstIndex(of: self.menuIconArray[indexPath.row])!)
                
            }
            else{
                print("ertyuiotyuio")
                print(self.menuIconArray[indexPath.row])
                self.selectedGenreArray.append(self.menuIconArray[indexPath.row])
                print(selectedGenreArray.count)
            }
        }
        self.tableView.reloadData()
    }
    
    var isheight:Bool! = false
    override func viewWillAppear(_ animated: Bool) {
        print("comongngg")
        
        self.tableView.reloadData()
        
    }
    
    
    func logout()
    {
        let actionSheetController: UIAlertController = UIAlertController(title: "Alert", message: "Do you want to logout!", preferredStyle: .alert)
        
        //Create and add the Cancel action
        let cancelAction: UIAlertAction = UIAlertAction(title: "Cancel", style: .cancel) { action -> Void in
            //Do some stuff
        }
        actionSheetController.addAction(cancelAction)
        //Create and an option action
        let nextAction: UIAlertAction = UIAlertAction(title: "Logout", style: .default) { action -> Void in
            UserDefaults.standard.removeObject(forKey: "Keylogin")
            UserDefaults.standard.removeObject(forKey: "id")
            UserDefaults.standard.removeObject(forKey: "registeredemail")
            UserDefaults.standard.removeObject(forKey: "subscribed")
            UserDefaults.standard.removeObject(forKey: "loginDate")
            
            UserDefaults.standard.synchronize()
            NSLog("Removed Key")
            self.isheight = true
            
            self.menuIconArray.removeLast()
            
        }
        
        actionSheetController.addAction(nextAction)
        //Add a text field
        
        let viewCon:UIViewController = self.presentingViewController!
        
        self.dismiss(animated: false, completion: {
            
            viewCon.present(actionSheetController, animated: false, completion: nil)
            self.isheight = false
        })
        
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        
        return self.showGenreOrderInHederArray[section] as String
       
    }
    
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int){
        // view.tintColor = UIColor(hex: "#662D91", alpha: 1.0)
        let header = view as! UITableViewHeaderFooterView
        // header.textLabel?.textColor = UIColor(red: 184/255, green: 28/255, blue: 53/255, alpha: 1.0)
        header.textLabel?.textColor = UIColor.buttonColor()//init(hex: "BC181E", alpha: 1.0)
        //header.textLabel?.font = UIFont(name: "OpenSans", size: 18)!
    }
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0{
            return UITableView.automaticDimension//30
        }
        else{
            return 30
        }
    }
    
}
