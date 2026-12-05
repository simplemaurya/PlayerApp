//
//  ResolutionViewController.swift
//  iOn Sport
//
//  Created by Muvi on 28/07/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class ResolutionViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate {
    // Outlet for tableview
    @IBOutlet weak var tabelView: UITableView!
    // tableview height constraints
    @IBOutlet weak var tableViewHeightCons: NSLayoutConstraint!
    // forgetting appdeligate
    let appd = UIApplication.shared.delegate as! AppDelegate
    // video details model array
    var videoDetailsModel:[videoDetails] = [videoDetails]()
    // subtitle array
    var SubtitleArray:[Subtitle] = [Subtitle]()
    // video details subtitle array
    var videoDetailsSubtitle:String = ""
    // video details resolution array
    var videoDetailsResolution:String = ""
    //on offstatus
    var subtitleOnOff:String = ""
    // tag index no
    var tagIndex:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        
        self.tabelView.register(UINib(nibName:"SubtitleTableViewCell",bundle:nil), forCellReuseIdentifier: "SubtitleTableViewCell")
        
        if self.tagIndex == "Resolutions"{
            self.tableViewHeightCons.constant = CGFloat(self.videoDetailsModel.count * 50)
        }
        else if self.tagIndex == "Subtitles"
        {
            
            self.tableViewHeightCons.constant = CGFloat(self.SubtitleArray.count * 50)
            
        }
        
        //gesture add here
        //TapGesture for HideNavigationBar
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tappedGesture))
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
        
    }
    
    @objc func tappedGesture()
    {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleButtonClicked"), object: nil)
        self.dismiss(animated: true, completion: nil)
    }
    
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
        
        if self.tagIndex == "Resolutions"{
            
            return videoDetailsModel.count
            
        }else{
            return SubtitleArray.count
        }
       
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SubtitleTableViewCell", for: indexPath) as! SubtitleTableViewCell
        
        
        if self.tagIndex == "Resolutions"
        {
            
            if self.videoDetailsModel[indexPath.row].resolution == "BEST"
            {
                cell.subtitleLabewl.text = self.videoDetailsModel[indexPath.row].resolution
            }else{
                cell.subtitleLabewl.text = self.videoDetailsModel[indexPath.row].resolution + "P"
            }
            if self.videoDetailsResolution.contains(self.appd.videoDetailsModel[indexPath.row].resolution){
            //if UserDefaults.standard.string(forKey:"always_play_best") == "true"{
                cell.subtitleImage.image = UIImage(named: "circle-fill.png")
            }
            else{
                cell.subtitleImage.image = UIImage(named: "circle-outline.png")
            }
            
        }
        else
        {
            cell.subtitleLabewl.text = self.SubtitleArray[indexPath.row].language
            if self.videoDetailsSubtitle.contains(self.SubtitleArray[indexPath.row].language) {
                cell.subtitleImage.image = UIImage(named: "circle-fill.png")
            }
            else{
                cell.subtitleImage.image = UIImage(named: "circle-outline.png")
            }
            cell.subtitleLabewl.accessibilityIdentifier = "subtitle\(indexPath.row + 1)"
        }
       
        return cell
    }
    
    var selectedResolutionsArray:[String] = [String]()
    var selectedSubtitleLanguage:[String] = [String]()
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        DispatchQueue.main.async {
            
            
            if self.tagIndex == "Resolutions"{
                
                self.selectedResolutionsArray.removeAll()
                self.videoDetailsResolution = ""
                self.selectedResolutionsArray.append(self.videoDetailsModel[indexPath.row].resolution)
                self.appd.isResolutionClicked = true
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "resolutionFuncIndexValueChanged"), object: indexPath.row)
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleButtonClicked"), object: nil)
                self.dismiss(animated: true, completion: nil)
                
            }else
            {
                if self.SubtitleArray[indexPath.row].language != "OFF"{
                    
                    self.selectedSubtitleLanguage.removeAll()
                    self.subtitleOnOff = ""
                    self.selectedSubtitleLanguage.append(self.SubtitleArray[indexPath.row].language)
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleFuncIndexValueChanged"), object: indexPath.row)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleButtonClicked"), object: nil)
                    self.dismiss(animated: true, completion: nil)
                }
                else
                {
                    self.selectedSubtitleLanguage.removeAll()
                    self.subtitleOnOff = "OFF"
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleOFFN"), object: indexPath.row)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleButtonClicked"), object: nil)
                    self.dismiss(animated: true, completion: nil)
                }
                
            }
            self.tabelView.reloadData()
            
        }
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 50
    }
    
    //hide status bar from vertical side
    override public var prefersStatusBarHidden: Bool
    {
        return true
    }
    override func canAutoRotate() -> Bool {
        
        return  true
    }
    
}
