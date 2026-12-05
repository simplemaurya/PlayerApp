//
//  ContentCategoryVIewController.swift
//  MUVI-iOS
//
//  Created by Santanu on 11/10/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit
//import NVActivityIndicatorView

class ContentCategoryVIewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var okayButton: UIButton!
    @IBOutlet weak var clearButton: UIButton!
    
    var button2: UIBarButtonItem!
    var activityIndicator:NVActivityIndicatorView!
    var categoryLists: [CategoryListModel] = [CategoryListModel]()
    
    var showGenreOrderInHederArray:[String]!
    var appD:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var selectgen: String = ""
    var selectOrder: String = ""
    var objectC = Controller()
    var selectedSortedArray:[String] = [String]()
    var selectedCategoryArray:[String] = [String]()
    var selectedCategoryName:[String] = [String]()
    var alertUtility = AlertUtility()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let con = UserDefaults.standard.string(forKey: "select_category")
        {
            self.title = con
        }else
        {
            self.title = "Select category(s)"
        }
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        self.view.addSubview(activityIndicator)
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(self.dissmiss(_:)))
        button2.accessibilityIdentifier = "back"
        navigationItem.setLeftBarButton(button2, animated: false)
        
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        self.clearButton.addTarget(self, action: #selector(self.clearButtonFunc), for: .touchUpInside)
        self.okayButton.addTarget(self, action: #selector(self.okayButtonFunc), for: .touchUpInside)
        
        self.clearButton.backgroundColor = UIColor.buttonColor()
        self.okayButton.backgroundColor = UIColor.buttonColor()
        
        self.clearButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.okayButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        
        //defaults.setValue(myBoard["btn_reset"] as? String, forKeyPath: "btn_reset")
        if let con = UserDefaults.standard.string(forKey: "btn_reset")
        {
            self.clearButton.setTitle(con.uppercased(), for: .normal)
        }else
        {
            self.clearButton.setTitle("RESET", for: .normal)
        }
        
        if let con = UserDefaults.standard.string(forKey: "btn_apply")
        {
            self.okayButton.setTitle(con.uppercased(), for: .normal)
        }else
        {
            self.okayButton.setTitle("APPLY", for: .normal)
        }
        
        self.tableView.register(UINib(nibName:"FilterSortbyTableViewCell",bundle:nil), forCellReuseIdentifier: "FilterSortbyTableViewCell")
        
        self.tableView.register(UINib(nibName:"ButtonTableViewCell",bundle:nil), forCellReuseIdentifier: "ButtonTableViewCell")
        
        //uibarbuttonItem
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(FilterbyandSortbyViewController.dismissView))
        bakButton.accessibilityIdentifier = "back"
        
        self.navigationItem.leftBarButtonItems = [bakButton]
        
        self.navigationController?.navigationBar.tintColor = UIColor.white
        
        
       
       
            self.view.backgroundColor = UIColor.appbackgroundColor()
      
        
        let defaults = UserDefaults.standard
        self.selectedCategoryArray = defaults.stringArray(forKey: "SavedCategoryArray") ?? [String]()
        self.selectedCategoryName = defaults.stringArray(forKey: "SavedCategoryName") ?? [String]()
        
        //SavedCategoryName
        
        //  self.getCategoryList()
        
        self.navigationItem.accessibilityLabel = "page_title"
        self.okayButton.accessibilityIdentifier = "apply"
        self.clearButton.accessibilityIdentifier = "reset"
        
    }
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        
        
        
            self.view.backgroundColor = UIColor.appbackgroundColor()
      
        let nav = self.navigationController?.navigationBar
        nav?.tintColor = UIColor.navBarItemColorChange()
        nav?.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.navBarItemColorChange()]
    }
    
    
    
    
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            
            self.dismiss(animated: false, completion: nil)
            
        })
        
    }
    
    
    @objc func dismissView()
    {
        self.dismiss(animated: false, completion: nil)
        
    }
    
    func getCategoryList()
    {
        if Reachability.isConnectedToNetwork() == true{
            self.categoryLists.removeAll()
            self.activityIndicator.startAnimating()
            
            self.objectC.getCategoryListWebService(params: ["authToken":self.appD.authToken,"lang_code": (self.appD.lang)], url: self.appD.appBaseUrl + "getCategoryList")
            {
                (Success:Bool, msg: String, data: [CategoryListModel]) -> () in
                DispatchQueue.main.async {
                    
                    self.activityIndicator.stopAnimating()
                    
                    if (!Success)
                    {
                        
                    }
                    else
                    {
                        self.categoryLists.append(contentsOf: data)
                        self.tableView.reloadData()
                    }
                }
            }
        }else
        {
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alertUtility.showAlertDefault(vc: self, message: con)
                
            }else{
                
                alertUtility.showAlertDefault(vc: self, message: "No internet connection.Please try again.")
            }
        }
    }
    
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        
        return self.categoryLists.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        if indexPath.section == 0{
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "FilterSortbyTableViewCell", for: indexPath) as! FilterSortbyTableViewCell
            
            cell.label.text = self.categoryLists[indexPath.row].categoryName
            //            cell.label.font = UIFont.defaultFont(15)
            cell.label.textColor = UIColor.textColor()
            
            cell.accessibilityIdentifier = "category" + String(indexPath.row + 1)
            
            
//            if self.categoryLists[indexPath.row].isSelected
//            {
//                cell.button.setFATitleColor(color: UIColor.buttonColor())
//                cell.button.setFAIcon(icon: .FACheckCircle, iconSize: 23, forState: .normal)
//            }
//            else
//            {
//                cell.button.setFATitleColor(color: UIColor.roundCircleColor())
//                cell.button.setFAIcon(icon: .FACircleO, iconSize: 23, forState: .normal)
//            }
            
            
            if self.selectedCategoryArray.contains(self.categoryLists[indexPath.row].categoryId)
             {
             cell.button.setFATitleColor(color: UIColor.buttonColor())
             cell.button.setFAIcon(icon: .FACheckSquare, iconSize: 23, forState: .normal)
             
             }
             else{
             
             cell.button.setFATitleColor(color: UIColor.roundCircleColor())
             cell.button.setFAIcon(icon: .FASquareO, iconSize: 23, forState: .normal)
             
             }
            
            return cell
        }
        return UITableViewCell()
    }
    
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
//        self.categoryLists[indexPath.row].isSelected = !self.categoryLists[indexPath.row].isSelected
//
//        self.selectedCategoryArray.removeAll()
//        for index in 0..<self.categoryLists.count
//        {
//            if self.categoryLists[index].isSelected
//            {
//                self.selectedCategoryArray.append(self.categoryLists[indexPath.row].permalink)
//            }
//        }
       
        if self.selectedCategoryArray.contains(self.categoryLists[indexPath.row].categoryId)
        {
            self.selectedCategoryArray.remove(at: self.selectedCategoryArray.firstIndex(of: self.categoryLists[indexPath.row].categoryId)!)
            self.selectedCategoryName.remove(at: self.selectedCategoryName.firstIndex(of: self.categoryLists[indexPath.row].categoryName)!)
            
        }else
        {
            self.selectedCategoryArray.append(self.categoryLists[indexPath.row].categoryId)
            self.selectedCategoryName.append(self.categoryLists[indexPath.row].categoryName)
        }
        
        print(self.selectedCategoryArray)
        self.tableView.reloadData()
        
    }
    
    
    
   
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        
        return 35
        
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 10
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int){
        
        let header = view as! UITableViewHeaderFooterView
        header.backgroundView?.backgroundColor = UIColor.clear
        
        //        header.textLabel?.textColor = UIColor.textColor()
        //        header.textLabel?.font = UIFont.boldSystemFont(ofSize: 20)
        //        header.textLabel?.text = header.textLabel?.text?.capitalized ?? ""
    }
    
    ///@author : Santanu
    /// clearButtonFunc : Reset button function for categories
    ///
    /// - Parameter :
    @objc func clearButtonFunc()
    {
        self.selectedCategoryArray.removeAll()
        self.selectedCategoryName.removeAll()
        for index in 0..<self.categoryLists.count
        {
            self.categoryLists[index].isSelected = false
        }
        let defaults = UserDefaults.standard
        defaults.set(self.selectedCategoryArray, forKey: "SavedCategoryArray")
        defaults.set(self.selectedCategoryName, forKey: "SavedCategoryName")
        let myDict = [ "category": self.selectedCategoryArray, "categoryName": self.selectedCategoryName]
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "categoryValue"), object: myDict)
        self.tableView.reloadData()
        
    }
    
    ///@author : Santanu
    /// okayButtonFunc : Apply button function for categories
    ///
    /// - Parameter :
    @objc func okayButtonFunc()
    {
        if self.selectedCategoryArray.count > 0 {
            DispatchQueue.main.async {
                
                let myDict = [ "category": self.selectedCategoryArray, "categoryName": self.selectedCategoryName]
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "categoryValue"), object: myDict)
                
                print("Array List:-\(myDict)")
                let defaults = UserDefaults.standard
                defaults.set(self.selectedCategoryArray, forKey: "SavedCategoryArray")
                defaults.set(self.selectedCategoryName, forKey: "SavedCategoryName")
                
                self.dismiss(animated: false, completion: nil)
            }
        }
        else{
            self.view.makeToast(message: "Select atleast one category.",
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
        
        
    }
    
}
