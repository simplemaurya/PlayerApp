//
//  MyPlaylistViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 29/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
import NVActivityIndicatorView
import AudioPlayerManager

class MyPlaylistViewController: UIViewController,ActionBarNavControllerDelegate,UIGestureRecognizerDelegate,UITableViewDelegate,UITableViewDataSource {
    
    @IBOutlet weak var backImage: UIImageView!
    var subView = UIView()
    var activityIndicator:NVActivityIndicatorView!
    var navController:ActionBarNavController!
    //variable use here for displaying details in Audio player
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var allPlayList:[playlistModel] = [playlistModel]()
    var objectC = Controller()
    var leftBarButton: ENMBadgedBarButtonItem?
   // var unreadNotification = UnreadNotifications()

    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var createPlayLisyButton: UIButton!
    
    override func viewWillAppear(_ animated: Bool) {
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        self.navigationController?.navigationBar.tintColor = UIColor.white
        
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        navigationController?.navigationBar.barStyle = .black
        navigationController?.navigationBar.backgroundColor = UIColor.NavBarBackground()
     
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"filterBack"), style: .plain, target: self, action: #selector(self.dismissView))
        
        let logo = UIImage(named: "logo")
        let imageView = UIImageView(image:logo)
        self.navigationItem.titleView = imageView
        
        self.navigationItem.leftBarButtonItems = [bakButton]
        self.createPlayLisyButton.layer.borderWidth = 0.5
        self.createPlayLisyButton.layer.borderColor = UIColor.white.cgColor
        let size = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: NVActivityIndicatorType(rawValue: 3), color: UIColor.toast())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        
        self.view.backgroundColor = UIColor.ContentBackground()
        
        //miniView Creation Here
        let theHeight = self.view.frame.size.height
        if  UIDevice.current.deviceType == .iPhoneX ||
            UIDevice.current.deviceType == .iPhoneXS ||
            UIDevice.current.deviceType == .iPhoneXSMax ||
            UIDevice.current.deviceType == .iPhoneXR {
            self.subView.frame = CGRect(x: 0, y: UIScreen.main.bounds.size.height - 150, width: UIScreen.main.bounds.size.width, height: 60)//70   145
        }
        else{
            self.subView.frame = CGRect(x: 0, y: UIScreen.main.bounds.size.height - 120 , width: UIScreen.main.bounds.size.width, height: 60)//113
        }
        
        self.view.addSubview(self.subView)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        //set Actionbar In navigationbar controller
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        //AudioMiniView here
        
        if AudioPlayerManager.shared.isPlaying() == true{
            
            self.subView.isHidden = false
            
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.genre
            
            var def = UserDefaults.standard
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
            
        }else
        {
            self.subView.isHidden = true
        }
        
        //TapGesture for HideNavigationBar
        var tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.tappedGesture))
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
        
        //playList button UI change here
        self.createPlayLisyButton.backgroundColor = UIColor.btnBackgroundColor()
        self.createPlayLisyButton.tintColor = UIColor.buttonTextColor()
        
        let createPlayList = ("+ " + (UserDefaults.standard.string(forKey: "create_playlist") ?? "Create a new playlist"))
        self.createPlayLisyButton.setTitle(createPlayList, for: .normal)
        self.createPlayLisyButton.layer.cornerRadius = 15.0
        
        //tableViewcell register here
        self.tableView.register(UINib(nibName:"MyListTableViewCell",bundle:nil), forCellReuseIdentifier: "MyListTableViewCell")
        
        self.tableView.backgroundColor = UIColor.clear//ContentBackground()
        
        //allPlayList View controller called now
        self.allPlayListFunc()
        
        //notification for showAllPlayList observe here
        NotificationCenter.default.addObserver(self, selector: "allPlayListFuncPageRelod", name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Woody Shaw - Stream Music" || targetName == "BeatsRX"{
            self.backImage.isHidden = true
            self.view.backgroundColor = UIColor.ContentBackground()
        }

    }
    
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
    }
    
   
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    func allPlayListFuncPageRelod()
    {
        //allPlayList View controller called now
        self.allPlayListFunc()
    }
    
    func allPlayListFunc()
    {
        self.activityIndicator.startAnimating()
        print(UserDefaults.standard.string(forKey: "id")!)
        self.objectC.allPlayList(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appd.appBaseUrl + "AudioAllUserPlayList")
        {
            (success:Bool, msg:String,data:[playlistModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    self.allPlayList = data
                    //                    if data.count > 0{
                    self.tableView.reloadData()
                }
                else
                {
                    self.allPlayList = data
//                    if data.count > 0{
                    self.tableView.reloadData()
                    
                }
            }
        }
    }
    
   
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if (touch.view?.isDescendant(of: self.tableView))!
        {
            return false
        }
        return true
    }
    
    @objc func tappedGesture()
    {
        self.navController.hideDropDownMenu()
    }
    
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        AudioPlayerManager.shared.stop()
    }
    
//    func sideMnuFunc()
//    {
//
//        let newViewController = SideMenuViewController(nibName: "SideMenuViewController", bundle: nil)
//
//        newViewController.posterUrl = self.posterUrl
//        newViewController.name = self.name
//        newViewController.genre = self.genre
//
//        newViewController.modalPresentationStyle = UIModalPresentationStyle.overCurrentContext
//
//        self.present(newViewController, animated: false, completion: nil)
//
//    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    @objc func dismissView(){
        self.dismiss(animated: false, completion: nil)
    }
    
    @IBAction func createPlayListButtonFunc(_ sender: Any)
    {
        
        var destination = CreatePlayListVuewViewController(nibName: "CreatePlayListVuewViewController", bundle: nil)
        
        destination.definesPresentationContext = true
        destination.modalPresentationStyle = .overCurrentContext
        
        self.present(destination, animated: false, completion: nil)
        
    }
    
    
    //tableview delegate and datasource func here
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.allPlayList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "MyListTableViewCell", for: indexPath) as! MyListTableViewCell
        
        if self.allPlayList.count > 0{
            cell.songName.text = self.allPlayList[indexPath.row].list_name
            cell.images.loadImage(url: URL(string: self.allPlayList[indexPath.row].playlist_poster)!)
            
            if self.allPlayList[indexPath.row].total_content == "1" || self.allPlayList[indexPath.row].total_content == "0"
            {
                cell.genre.text = self.allPlayList[indexPath.row].total_content + " " + UserDefaults.standard.string(forKey: "track")!
            }
            else
            {
                cell.genre.text = self.allPlayList[indexPath.row].total_content + " " + UserDefaults.standard.string(forKey: "track")!
            }
            
        }
        cell.songName.textColor = UIColor.whiteTitleColor()
        cell.genre.textColor = UIColor.whiteTitleColor()
        
        cell.deleteButtonFunc.addTarget(self, action: #selector(self.deletButtonFunc(_:)), for: .touchUpInside)
        cell.editButttonFunc.addTarget(self, action: #selector(self.renameButtonFunc(_:)), for: .touchUpInside)
        
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return 55//80
        }
        else{
            return 55//60
        }
    }
    
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if self.allPlayList[indexPath.row].total_content == "0"{
            
            self.view.makeToast(message: UserDefaults.standard.string(forKey: "no_data")!, backgroundColor: nil, messageColor: UIColor.toast())
        }else{
            
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            
            destination.myPlayListvalueChecked = "true"
            destination.list_id = self.allPlayList[indexPath.row].list_id
            
            destination.permalink = ""
            destination.content_types_id = ""
            
            destination.posterurl = self.posterUrl
            
            destination.episodePosterUrl = self.allPlayList[indexPath.row].playlist_poster
            
            destination.name = self.name
            destination.genre = self.genre
            
            
            let navBar = ActionBarNavController(rootViewController: destination)
            
            self.present(navBar, animated: false, completion: nil)
            
        }
    }
    
    func optionButtonClickedFunc(_ sender:UIButton)
    {
        
        let buttonPosition:CGPoint = sender.convert(CGPoint.zero, to:self.tableView)
        let indexPath = self.tableView.indexPathForRow(at: buttonPosition)
        
        let destination = RenameRemoveFeaturesViewController(nibName: "RenameRemoveFeaturesViewController", bundle: nil)
        
        destination.playlist_id = self.allPlayList[(indexPath?.row)!].list_id
        destination.playListImage = self.allPlayList[(indexPath?.row)!].playlist_poster
        destination.showLabelPlayListName = self.allPlayList[(indexPath?.row)!].list_name
        
        destination.definesPresentationContext = true
        destination.modalPresentationStyle = .overCurrentContext
        
        self.present(destination, animated: false, completion: nil)
        
    }
    
    @objc func deletButtonFunc(_ sender:UIButton)
    {
        var msg: String = ""
        if let con = UserDefaults.standard.string(forKey: "are_you_sure_to_delete_playlist")
        {
            msg = con
        }
        else
        {
            msg = "Are you sure to delete the playlist?"
        }
        
        let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert")!, message: msg, preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_cancel")!, style: UIAlertAction.Style.default, handler: nil))
        alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok")!, style: UIAlertAction.Style.default, handler: { (action:UIAlertAction!) in
            let buttonPosition:CGPoint = sender.convert(CGPoint.zero, to:self.tableView)
            let indexPath = self.tableView.indexPathForRow(at: buttonPosition)
            
            self.activityIndicator.startAnimating()
            self.objectC.playListRemove(["authToken":self.appd.authToken,"playlist_id":self.allPlayList[(indexPath?.row)!].list_id,"user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appd.appBaseUrl + "DeletePlaylist")
            {
                (success:Bool, msg:String) -> () in
                
                DispatchQueue.main.async {
                    
                    self.activityIndicator.stopAnimating()
                    
                    if(!success)
                    {
                        //error
                    }else
                    {
                        //                    self.dismiss(animated: false, completion: {
                        
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
                        
                        let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: msg, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                        
                        alert.show()
                        
                    }
                }
            }
            
            
        }))
        
        self.present(alert, animated: true, completion: nil)
        
    }
    
    @objc func renameButtonFunc(_ sender:UIButton)
    {
        let buttonPosition:CGPoint = sender.convert(CGPoint.zero, to:self.tableView)
        let indexPath = self.tableView.indexPathForRow(at: buttonPosition)
        
        //  var viewCon:UIViewController = self.presentingViewController!
        
        //  self.dismiss(animated: false, completion: {
        
        let destination = RenameViewController(nibName: "RenameViewController", bundle: nil)
        destination.playlist_id = self.allPlayList[(indexPath?.row)!].list_id
        destination.list_name = self.allPlayList[indexPath!.row].list_name
        destination.definesPresentationContext = true
        destination.modalPresentationStyle = .overCurrentContext
        
        self.present(destination, animated: false, completion: nil)
        
        //  })
    }
}
