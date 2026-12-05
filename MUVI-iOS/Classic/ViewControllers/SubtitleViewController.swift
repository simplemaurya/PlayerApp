//
//  SubtitleViewController.swift
//  BMPlayer
//
//  Created by Muvi on 25/07/17.
//  Copyright © 2017 CocoaPods. All rights reserved.
//

import UIKit

class SubtitleViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate {
    // Outlet for tableview
    @IBOutlet weak var tableView: UITableView!
    // contains all name in array
    var nameArray:[String] = []
    //Outlet for table view constraint
    @IBOutlet weak var tableViewBottomConstraint: NSLayoutConstraint!
    
    // contains subtitle model array
    var SubtitleModel:[Subtitle] = [Subtitle]()
    //contains video details arrat
    var videoDetailsModel:[videoDetails] = [videoDetails]()
    
    // video resolution string
    var videoResolution:String = ""
    // clicked subtitle value
    var selectedSubtitleValue:String = ""
    // clicked subtitle index number
    var selectedSubtitleIndex:Int = 0
    // clicked resolution
    var selectedResolutionIndex:Int = 0
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        self.tableView.register(UINib(nibName:"SubtitleTableViewCell",bundle:nil), forCellReuseIdentifier: "SubtitleTableViewCell")
       // self.tableView.backgroundColor = UIColor.red
        
        //TapGesture for HideNavigationBar
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tappedGesture))
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
        
        if self.SubtitleModel.count > 1
        {
            let name:[String] = ["Quality","Subtitles"]
            
            self.nameArray += name
        }else
        {
            self.nameArray.append("Quality")
        }
    }
    
    @objc func tappedGesture()
    {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "subtitleButtonClicked"), object: nil)
        self.dismiss(animated: true, completion: nil)
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if (touch.view?.isDescendant(of: self.tableView))!
        {
            return false
        }else
        {
            return true
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.nameArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SubtitleTableViewCell", for: indexPath) as! SubtitleTableViewCell
        print(nameArray.count)
        if nameArray.count == 1
        {
//            tableView.rowHeight = UITableViewAutomaticDimension
//            tableView.estimatedRowHeight = 30.0
            self.tableViewBottomConstraint.constant = -50
        }
        
        if indexPath.row == 0
        {
            cell.subtitleImage.image = UIImage(named: "Resolution")
            
            if self.videoResolution == "BEST"
            {
                cell.subtitleLabewl.text = self.nameArray[indexPath.row] + ": " + self.videoResolution
            }else{
                cell.subtitleLabewl.text = self.nameArray[indexPath.row] + ": " + self.videoResolution + "P"
            }
        }else
        {
            cell.subtitleLabewl.accessibilityIdentifier = "play_subtitle"
            cell.subtitleImage.image = UIImage(named: "subtitle")
            cell.subtitleLabewl.text = self.nameArray[indexPath.row] + ": " + self.selectedSubtitleValue
        }
        var resolutionArray = [String]()
        for each in self.appd.videoDetailsModel {
            resolutionArray.append(each.resolution)
        }
        if resolutionArray.contains(self.videoResolution) {
            cell.subtitleImage.image = UIImage(named: "circle-fill.png")
        }
        else{
            cell.subtitleImage.image = UIImage(named: "circle-outline.png")
        }
        
        return cell
        
    }
    
    var tableViewDidSelectCalled:Bool!
    
   
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let viewCon:UIViewController = self.presentingViewController!
        
        self.dismiss(animated: true, completion: {
            
            if indexPath.row == 0
            {
                let destination = self.storyboard?.instantiateViewController(withIdentifier: "ResolutionViewController") as! ResolutionViewController
                
                destination.videoDetailsModel = self.videoDetailsModel
                //destination.trailerDetailsModel = self.trailerDetailsModel
                destination.tagIndex = "Resolutions"
                destination.videoDetailsResolution = self.videoResolution
                //destination.modalPresentationStyle = .fullScreen
                viewCon.present(destination, animated: true, completion: nil)
                
            }
            else
            {
                let destination = self.storyboard?.instantiateViewController(withIdentifier: "ResolutionViewController") as! ResolutionViewController
                
                destination.SubtitleArray = self.SubtitleModel
                destination.videoDetailsSubtitle = self.selectedSubtitleValue
                destination.tagIndex = "Subtitles"
                
                viewCon.present(destination, animated: true, completion: nil)
            }
            
        })
        
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 50
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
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
