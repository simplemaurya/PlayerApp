//
//  FilterbyandSortbyViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 16/06/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class FilterbyandSortbyViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
    // for default language
    let defaultsLang = UserDefaults.standard
    // table view outlet
    @IBOutlet weak var tableView: UITableView!
    // activity indicator
    var activityIndicator:NVActivityIndicatorView!
    // filter array
    var filterByArray:[String] = [String]()
  
    var sortBy_Model:[SortByModel] = [SortByModel]()
    // sorting array
    var sortArray:[String] = [String]()
    // fixed sorted array
    var sendSortArray:[String] = [String]()
    // genere show in header array
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    var showGenreOrderInHederArray:[String]!
    // select string
    var selectgen: String = ""
    // order select
    var selectOrder: String = ""
    // Okay Button outlet
    @IBOutlet weak var okayButton: UIButton!
    // clear button outlet
    @IBOutlet weak var clearButton: UIButton!
    // bar button item
     var button2: UIBarButtonItem!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
       if let con = UserDefaults.standard.string(forKey: "filter_by")
        {
            self.title = con
        }else
        {
            self.title = "Filter By"
        }
 
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(FilterbyandSortbyViewController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        //for progress dialog indicator
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
        
        self.view.addSubview(activityIndicator)
        
       // self.sortArray = [self.defaultsLang.string(forKey: "sort_last_uploaded")!, self.defaultsLang.string(forKey: "sort_release_date")!, self.defaultsLang.string(forKey: "sort_alpha_a_z")!, self.defaultsLang.string(forKey: "sort_alpha_z_a")!]
        
        //filter button function
        self.clearButton.addTarget(self, action: #selector(FilterbyandSortbyViewController.clearButtonFunc), for: .touchUpInside)
        self.okayButton.addTarget(self, action: #selector(FilterbyandSortbyViewController.okayButtonFunc), for: .touchUpInside)
                
        self.clearButton.backgroundColor = UIColor.buttonColor()
        self.okayButton.backgroundColor = UIColor.buttonColor()
        
        self.clearButton.accessibilityIdentifier = "reset"
        self.okayButton.accessibilityIdentifier = "apply"
        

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
        
           
        //self.tableView.backgroundColor = UIColor.appbackgroundColor()
        
        // Do any additional setup after loading the view.
        self.tableView.register(UINib(nibName:"FilterSortbyTableViewCell",bundle:nil), forCellReuseIdentifier: "FilterSortbyTableViewCell")
        
        self.tableView.register(UINib(nibName:"ButtonTableViewCell",bundle:nil), forCellReuseIdentifier: "ButtonTableViewCell")
        
        //uibarbuttonItem
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(FilterbyandSortbyViewController.dismissView))

        
        //        let logo = UIImage(named: "logo")
        //        let imageView = UIImageView(image:logo)
        //        self.navigationItem.titleView = imageView
        
        self.navigationItem.leftBarButtonItems = [bakButton]
        
        
        //callgetGenre FilterDtails Api here
       // self.getFilterDetails()
        
        self.navigationController?.navigationBar.tintColor = UIColor.white
        
        //self.tableView.backgroundColor = UIColor.clear
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
       
          self.view.backgroundColor = UIColor.appbackgroundColor()
      
        
        //self.selectedFilterArray.removeAll()
        if !Device.IS_IPHONE_X{
            self.bottomConstraint.constant = 0
        }
        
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
    
   
  override var prefersHomeIndicatorAutoHidden: Bool {
      return true
  }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        
        if filterByArray.count == 0{
             return 2
        }
        else{
             return 2
        }
       
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if section == 0{
            return filterByArray.count
        }
        if section == 1
        {
            return sortBy_Model.count
        }
       
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        if indexPath.section == 0{
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "FilterSortbyTableViewCell", for: indexPath) as! FilterSortbyTableViewCell
            
            cell.label.text = filterByArray[indexPath.row]
           
            cell.label.textColor = UIColor.textColor()
            
            if self.selectedFilterArray.contains(filterByArray[indexPath.row])
            {
               
                cell.button.setFATitleColor(color: UIColor.buttonColor())
                cell.button.setFAIcon(icon: .FACheckCircle, iconSize: 23, forState: .normal)
                
            }
            else{
                
                cell.button.setFATitleColor(color: UIColor.textColor())
                cell.button.setFAIcon(icon: .FACircleO, iconSize: 23, forState: .normal)
                
            }
            
            return cell
        }
        if indexPath.section == 1
        {
            let cell = tableView.dequeueReusableCell(withIdentifier: "FilterSortbyTableViewCell", for: indexPath) as! FilterSortbyTableViewCell
            
            cell.label.text = sortBy_Model[indexPath.row].name
            cell.label.textColor = UIColor.textColor()

            
            if sortBy_Model.count > 0{

                if self.selectedSortedArray.contains(self.sortBy_Model[indexPath.row].permalink)
                {
                
                cell.button.setFATitleColor(color: UIColor.buttonColor())
                cell.button.setFAIcon(icon: .FADotCircleO, iconSize: 23, forState: .normal)

            }
            else
            {
                //circle-outline button from fontawesome by dipya

                cell.button.setFATitleColor(color: UIColor.textColor())
                cell.button.setFAIcon(icon: .FACircleO, iconSize: 23, forState: .normal)

            }
            }
            return cell
        }
      
        
        return UITableViewCell()
    }
    
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if indexPath.section == 0
        {
            
            if self.selectedFilterArray.contains(self.filterByArray[indexPath.row])
            {
                self.selectedFilterArray.remove(at: self.selectedFilterArray.firstIndex(of: self.filterByArray[indexPath.row])!)
                
            }else
            {
                self.selectedFilterArray.append(self.filterByArray[indexPath.row])
            }
            
            print(self.selectedFilterArray)
        }
        if indexPath.section == 1
        {
            let defaults = UserDefaults.standard
      
            if self.selectedSortedArray.contains(self.sortBy_Model[indexPath.row].permalink)
            {
             
            }else{
                
                self.selectedSortedArray.removeAll()
                
              self.selectedSortedArray.append(self.sortBy_Model[indexPath.row].permalink)
              defaults.set(self.sortBy_Model[indexPath.row].permalink, forKey: "datapermalink")
              
            }

           
          //
            
            print(self.selectedSortedArray)
        }
        
        
        
        self.tableView.reloadData()
        
    }
    
    
    
    var selectedSortedArray:[String] = [String]()
    var selectedFilterArray:[String] = [String]()
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if indexPath.section == 2
        {
            return 60
        }else{
            return 45
        }
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        
      
        
        if section == 0
        {
            if self.filterByArray.count > 0{
            if let con = UserDefaults.standard.string(forKey: "filter_by")
            {
                return con
            }else
            {
                return "Filter By"
            }
            
            }else{
                return ""
            }
        }
        if section == 1
        {
            if self.sortBy_Model.count > 0{
            if let con = UserDefaults.standard.string(forKey: "sort_by")
            {
                return con
            }else
            {
                return "Sort By"
            }
            
            }else{
               return ""
            }
            
        }
        return ""
    }
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int){
        
        let header = view as! UITableViewHeaderFooterView
        header.backgroundView?.backgroundColor = UIColor.clear
        
        header.textLabel?.textColor = UIColor.buttonColor()
        header.textLabel?.font = UIFont.boldSystemFont(ofSize: 20)
        header.textLabel?.text = header.textLabel?.text?.capitalized ?? ""
    }
    
    /// clearButtonFunc : clear button function
    @objc func clearButtonFunc()
    {
        print("clear button clicked")
        self.selectedFilterArray.removeAll()
        self.selectedSortedArray.removeAll()
        
        if let deafultSort = UserDefaults.standard.string(forKey: "defaultSortByOption") {
             self.selectedSortedArray.append(deafultSort)
        }
       
  
        self.tableView.reloadData()
        
    }
    
    
    /// okayButtonFunc : okay button function
    @objc func okayButtonFunc()
    {
        print(selectedFilterArray)
        UserDefaults.standard.set(true, forKey: "FilterCaching")
        let defaults = UserDefaults.standard
       defaults.setValue("false", forKeyPath: "sortedValue")
        DispatchQueue.main.async {
            
            if self.selectedFilterArray.count > 0
            {
                if self.selectedFilterArray[0] == ""
                {
                    self.selectedFilterArray.remove(at: 0)
                }
            }
            //passing multiple array in Notification
            let myDict = [ "genre": self.selectedFilterArray, "orderBy": self.selectedSortedArray]
            
            // Below notification use for genreand Filter by Array
            //use this
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "filterValue"), object: myDict)
            
            print("Array List:-\(myDict)")
            
           
            
            self.dismiss(animated: false, completion: nil)
        }
        
    }
    
}
