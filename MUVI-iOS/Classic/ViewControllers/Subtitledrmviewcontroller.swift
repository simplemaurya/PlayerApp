//
//  Subtitledrmviewcontroller.swift
//  MUVI-iOS
//
//  Created by MUVI on 05/12/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class Subtitledrmviewcontroller: UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate {
    // outlet for tableview
    @IBOutlet weak var tabelView: UITableView!
    // outlet for table view height
    @IBOutlet weak var tableViewHeightCons: NSLayoutConstraint!
    // outlet for title
    @IBOutlet weak var tltlbl: UILabel!
    // outlet for apply button
    @IBOutlet weak var apply: UIButton!
   // video resolution
    var videoDetailsResolution:String = ""
    // choosen value storing
    var  ChoosenValue = UserDefaults.standard
    // tap gesture recogniser
    var tapBGGesture: UITapGestureRecognizer!
    // subtitle array
    var SubtitleArray:[Subtitle] = [Subtitle]()
    // app deligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // tag index string
    var tagIndex:String = ""
    // menu icon array
    var menuIconArray:[String] = [String]()
    // selected language array
    var selectedLangArray: [String] = [String]()
    // index value details
    var indexvalue:Int = 1
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        // self.SubtitleArray.append(subtitleOnOff)
     
        self.appD.selectedSubtitleLanguage.removeAll()
        if ChoosenValue.integer(forKey: "indexvalue") != 1 {
            self.appD.selectedSubtitleLanguage.append(self.SubtitleArray[ChoosenValue.integer(forKey: "indexvalue")].language)
            self.indexvalue = ChoosenValue.integer(forKey: "indexvalue")
        }else{
            if self.SubtitleArray.count > 0{
            self.appD.selectedSubtitleLanguage.append(self.SubtitleArray[1].language)
            self.indexvalue = 1
            }
        }
        print("subtitlefffff")
        print(self.SubtitleArray.count)
        self.tabelView.register(UINib(nibName:"MenuCell",bundle:nil), forCellReuseIdentifier: "MenuCell")
        self.tabelView.register(UINib(nibName: "FilterBy", bundle: nil), forCellReuseIdentifier: "FilterBy")
        
        if self.tagIndex == "Subtitles"
        {
            self.tableViewHeightCons.constant = CGFloat(self.SubtitleArray.count * 50) + 50
        }
      
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(Subtitledrmviewcontroller.dismissFunc))
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
        if let d = UserDefaults.standard.string(forKey: "app_select_language"){
            self.tltlbl.text = d
        }else{
            self.tltlbl.text = "Choose Language"
        }
        
        if let h = UserDefaults.standard.string(forKey: "btn_apply"){
            self.apply.setTitle(h, for: .normal)
        }else{
            self.apply.setTitle("Apply", for: .normal)
            
        }
//        if var h = UserDefaults.standard.string(forKey: "btn_cancel"){
//            self.cancel.setTitle(h, for: UIControlState.normal)
//        }else{
//            self.cancel.setTitle("Cancel", for: UIControlState.normal)
//
//        }
        self.apply.backgroundColor = UIColor.buttonColor()
        //self.cancel.backgroundColor = UIColor.buttonColor()
    }
    @objc func dismissFunc()
    {
        self.dismiss(animated: true, completion: nil)
    }
    
    /// applyaction : subtitle apply function
    ///
    /// - Parameter sender: Any
    @IBAction func applyaction(_ sender: Any) {
        
        //  NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleOFF"), object: indexPath.row)
//        if self.indexvalue == ChoosenValue.integer(forKey: "indexvalue"){
//
//        }else{
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleOFF"), object: ChoosenValue.integer(forKey: "indexvalue"))
        
        //}
        self.dismiss(animated: false, completion:nil)
        
    }
//    @IBAction func cancelaction(_ sender: Any) {
//        self.dismissFunc()
//    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if (touch.view?.isDescendant(of: self.tabelView))!
        {
            return false
        }else
        {
            return true
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
        
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if section == 0
        {
            return SubtitleArray.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath) as! MenuCell
        
        //        if self.tagIndex == "Resolutions"
        //        {
        //            if self.selectedResolutionsArray.contains(self.videoDetailsModel[indexPath.row].resolution) || self.videoDetailsModel[indexPath.row].resolution == self.videoDetailsResolution
        //            {
        //                cell.subtitleLabewl.text = self.videoDetailsModel[indexPath.row].resolution
        //                cell.subtitleImage.image = UIImage(named: "tick")
        //            }else
        //            {
        //                cell.subtitleImage.image = UIImage(named: "")
        //                cell.subtitleLabewl.text = self.videoDetailsModel[indexPath.row].resolution
        //            }
        //        }
        //        else
        //        {
        
        if indexPath.section == 0
        {
            //var off = self.SubtitleArray[0].subtltOff
            cell.menuLable.text = self.SubtitleArray[indexPath.row].language
            cell.selectionStyle = .none
            if self.appD.selectedSubtitleLanguage.contains(self.SubtitleArray[indexPath.row].language)
            {
                cell.menuIcon.image = UIImage.fontAwesomeIcon(name: .dotCircleO, textColor: UIColor.buttonColor(), size: CGSize(width: 30, height: 30))
            }
            else{
                
                //circle-outline button from fontawesome
                cell.menuIcon.image = UIImage.fontAwesomeIcon(name: .circleO, textColor: UIColor.black, size: CGSize(width: 30, height: 30))
            }
        }
        
        // }
        
        return cell
    }
    
    //var selectedResolutionsArray:[String] = [String]()
    // var selectedSubtitleLanguage:[String] = [String]()
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
       self.indexvalue = indexPath.row
        ChoosenValue.set(indexPath.row, forKey: "indexvalue")
        
        self.appD.selectedSubtitleLanguage.removeAll()
        //self.subtitleOnOff = ""
        self.appD.selectedSubtitleLanguage.append(self.SubtitleArray[indexPath.row].language)
        
        
        self.tabelView.reloadData()
        
        
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 50
    }
    
}


