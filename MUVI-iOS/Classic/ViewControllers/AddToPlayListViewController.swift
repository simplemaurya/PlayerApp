//
//  AddToPlayListViewController.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 31/08/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit
//import NVActivityIndicatorView

class AddToPlayListViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate {
    
    @IBOutlet weak var miniView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var playListTitle: UILabel!
    @IBOutlet weak var newPlayListButton: UIButton!
    @IBOutlet weak var addToPlayListLabel: UILabel!
    
    var object = Controller()
    var activityIndicator:NVActivityIndicatorView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var allPlayList:[playlistModel] = [playlistModel]()
    
    var playListSelected:String = ""
    var name:String = ""
    var posterUrl:String = ""
    var genre:String = ""
    
    var playlist_id:String = ""
    var is_episode:String = "0"
    var is_content:String = "1"
    var content_id:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        //tableViewcell register here
//        self.tableView.register(UINib(nibName:"ListingPageTableViewCell",bundle:nil), forCellReuseIdentifier: "ListingPageTableViewCell")
         self.tableView.register(UINib(nibName:"PlayListCells",bundle:nil), forCellReuseIdentifier: "PlayListCells")
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor.indicatorColor())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
        
        //allPlayList View controller called now
        self.allPlayListFunc()
        
        //gets here
        let gest = UITapGestureRecognizer(target: self, action: #selector(self.dismisss))
        gest.delegate = self
        self.view.addGestureRecognizer(gest)
        
        self.addToPlayListLabel.text = " " + UserDefaults.standard.string(forKey: "add_to_playlist")!
        self.playListTitle.text = "    " + UserDefaults.standard.string(forKey: "my_playlist")!
       self.addToPlayListLabel.textColor = UIColor.textColor()
       self.playListTitle.textColor = UIColor.textColor()
        //playlist button name here
        let newplayListTitle = " " + "+ " + UserDefaults.standard.string(forKey: "new_playList")!
        self.newPlayListButton.setTitle(newplayListTitle, for: .normal)
        self.newPlayListButton.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 5.0, right: 0.0)
        self.newPlayListButton.tintColor = UIColor.buttonColor()
        
        //notification for showAllPlayList observe here
        NotificationCenter.default.addObserver(self, selector: #selector(self.allPlayListFuncPageRelod), name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
        
        self.miniView.backgroundColor = UIColor.appbackgroundColor()
        self.miniView.layer.borderColor = UIColor.popupBorderColor().cgColor
        self.miniView.layer.borderWidth = 1
        self.miniView.layer.cornerRadius = 20
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
    }
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
    }
    @objc func allPlayListFuncPageRelod()
    {
        let viewCon:UIViewController = self.presentingViewController!
        
        self.dismiss(animated: false, completion: {
            
            let destination = AddToPlayListViewController(nibName: "AddToPlayListViewController", bundle: nil)
            destination.content_id = self.content_id
            destination.is_episode = self.is_episode
            destination.definesPresentationContext = true
            destination.modalPresentationStyle = .overCurrentContext
            //destination.modalPresentationStyle = .fullScreen
            viewCon.present(destination, animated: false, completion: nil)
            
        })
        
    }
    
   @objc func dismisss()
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if (touch.view?.isDescendant(of: self.miniView))!
        {
            return false
        }
        return true
    }
    
    func allPlayListFunc()
    {
        
        self.activityIndicator.startAnimating()
        
        self.object.allPlayList(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id")!], url: self.appd.appBaseUrl + "AudioAllUserPlayList")
        {
            (success:Bool, msg:String,data:[playlistModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //errror
                }else
                {
                    self.allPlayList = data
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func newPlayListButtonFunc(_ sender: Any) {
        
        var destination = CreatePlayListVuewViewController(nibName: "CreatePlayListVuewViewController", bundle: nil)
        
       self.present(destination, animated: false, completion: nil)
        
    }
    
    //tableView datasource ad delgate here
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.allPlayList.count
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
//        let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell //PlayListCells
        let cell = tableView.dequeueReusableCell(withIdentifier: "PlayListCells", for: indexPath) as! PlayListCells
        
        cell.songName.text = self.allPlayList[indexPath.row].list_name
//        cell.images.loadImage(urlString: self.allPlayList[indexPath.row].playlist_poster)
//        cell.images.image = UIImage(named: "playList")
//        cell.ganre.text = ""
        
        cell.selectionStyle = .none
        cell.contentView.backgroundColor = UIColor.appbackgroundColor()
        
        
        cell.songName.textColor = UIColor.textColor()
        
//        cell.optionButton.isHidden = true
        
//        if indexPath.row != 0
//        {
//            cell.gradientImage.image = nil
//        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        DispatchQueue.main.async {
            
            self.playlist_id = self.allPlayList[indexPath.row].list_id
            print(self.playlist_id)
            
            self.addToPlaylistContentAPI()
            
        }
        
    }
    
    func addToPlaylistContentAPI()
    {
        self.activityIndicator.startAnimating()
        
        self.object.addToPlaylistContent(["authToken":self.appd.authToken,"playlist_id":self.playlist_id,"is_episode":self.is_episode,"user_id":UserDefaults.standard.string(forKey: "id")!,"is_content":self.is_content,"content_id":self.content_id], url: self.appd.appBaseUrl + "addToPlaylist")
        {
            (success:Bool, msg:String) -> () in
            
            self.activityIndicator.stopAnimating()
            
            DispatchQueue.main.async {
                
                if (!success)
                {
                    //errro
                }else
                {
                    self.dismiss(animated: false, completion: {
                        
                        var alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: msg, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok")
                        
                        alert.show()
//                        self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast())
                    })
                }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return 80
        }
        else{
            return 60
        }
    }
    
}
