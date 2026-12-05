//
//  PlaylistController.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/06/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
class PlaylistController : UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate {
    
    @IBOutlet weak var noofTracks: UILabel!
    @IBOutlet weak var playListName: UILabel!
    @IBOutlet weak var tableView: UITableView!
     @IBOutlet weak var playAllButton: UIButton!
    var object = Controller()
    var activityIndicator:NVActivityIndicatorView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var currentConnectivityType : ConnectivityType?
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    //var subView = UIView()
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    var listsModelArray:[PlaylistControlViewModel] = [PlaylistControlViewModel]()
    var list_id:String = ""
    var allPlayList:[playlistModel] = [playlistModel]()
    var navController:ActionBarNavController!
    var listUrl:[String] = [String]()
    var myPlayListvalueChecked:String = ""
    var posterurl : String = ""
    var episodePosterUrl = ""
    var movieUrls = ""
    var isIndexCalled:Bool = false
    var isPlayAll: Bool = false
    var audioUrls: [String] = [String]()
    var castName:[String] = [String]()
    var movie_stream_id = ""
    var list_name = ""
    var is_play_list = ""
    var alertUtility = AlertUtility()
    @IBAction func playButtonClicked(_ sender: Any) {
        if UserDefaults.standard.string(forKey: "is_login_required_for_freecontent") == "1" && UserDefaults.standard.string(forKey: "Keylogin") == nil{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            self.appd.playAll = true
            destination.mainPageComing = "FromPlayList"
            let navigationController = ActionBarNavController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: false)
        }else{
        
        
        self.subView.isHidden = false
      
            if is_play_list == "1"{
                self.appd.adminPlaylistPlayall = true
        }
        self.appd.isRestarted = AudioPlayerManager.shared.isPlaying()
        //self.playAllButton.isSelected = true
        self.appd.currentList.removeAll()
        self.appd.currentListTitles.removeAll()
        self.appd.videoUrl.removeAll()
        self.isPlayAll = true
        self.appd.currentIndex = 0
        UserDefaults.standard.set("false", forKey: "comingNow")
        UserDefaults.standard.synchronize()
        self.appd.currentQueue.removeAll()
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        if self.listsModelArray.count > 0
        {
           
                self.appd.stream_uniq_id = self.listsModelArray[0].movie_stream_id
                self.appd.content_uniq_id = self.listsModelArray[0].movie_stream_id
                
                self.appd.content_uniq_id = self.listsModelArray[0].movie_uniq_id
                self.appd.stream_uniq_id = self.listsModelArray[0].movie_stream_id
                
            self.appd.playAllPlayList = true
            for index: Int in 0 ..< self.listsModelArray.count
            {
                let currentSong = QueueModel(name: self.listsModelArray[index].title, permalink: self.listsModelArray[index].permalink, movieStreamID: self.listsModelArray[index].movie_stream_id, movieStreamUniqID: self.listsModelArray[index].stream_uniq_id, uniq_id: self.listsModelArray[index].movie_uniq_id, posterUrl: self.listsModelArray[index].poster, bannerUrl: "", content_types_id: self.listsModelArray[index].is_episode,cast: self.listsModelArray[index].cast, 0, isLive: 0)
                self.appd.currentQueue.append(currentSong)
                
            }
            if self.appd.currentQueue.count > 0{
                self.appd.content_uniq_id = self.appd.currentQueue[0].uniq_id
                self.appd.stream_uniq_id = self.appd.currentQueue[0].movieStreamUniqID
                self.getVideoDetails(0, 0)
            }
            
        }
        
    }
    }
    func getVideoDetails(_ IndexPath: Int, _ index: Int)
        
        
    {
        //        self.appD.videoUrl.removeAll()
        print(self.appd.content_uniq_id)
        print(self.appd.stream_uniq_id)
        print(self.appd.authToken)
        /*
         self.objectC.getVideoDetailsApi(["authToken": appd.authToken,"content_uniq_id": muvi_uniq_id, "stream_uniq_id": movie_stream_uniq_id,"internet_speed":UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1","lang_code": (self.appD.lang)!], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String,_ data:VideoDetailsModel) -> () in
         
         */ self.object.getVideoDetailsApi(["authToken":self.appd.authToken,"content_uniq_id": self.appd.content_uniq_id,"stream_uniq_id": self.appd.stream_uniq_id], url: self.appd.appBaseUrl + "getVideoDetails")
         {
            (success:Bool, msg:String, _ data:VideoDetailsModel, _ resolutionData: [videoDetails]) ->() in
            
            DispatchQueue.main.async {
                
                if (!success)
                {
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.red)
                    
                }else
                {
                    print("self.appD.videoUrl")
                    print(self.appd.videoUrl.count)
                    print(self.appd.videoUrl)
                    self.movieUrls = data.videoUrl ?? ""
                    MuviPIPVideoPlayer.shared.destroy()
                    AudioPlayerManager.shared.pause()
                    //Close video player before audio player plays
                    if self.appd.pictureInPictureController != nil {
                        if self.appd.pictureInPictureController.isPictureInPictureActive {
                            self.appd.stopPIP = true
                            self.appd.pictureInPictureController.stopPictureInPicture()
                        }
                    }
                    if self.isPlayAll{
                        self.audioUrls.append(data.videoUrl ?? "")
                        self.appd.playAll = true
                        print("videoUrl: \(data.videoUrl ?? "")")
                        print("Array: \(self.audioUrls)")
                        print("ArrayCount: \(self.audioUrls.count)")
                        self.appd.currentIndex = 0
                        AudioPlayerManager.shared.play(urlString: data.videoUrl ?? "")
                        
                    }
                    else
                    {
                       self.appd.playAll = true
                        self.audioUrls.append(data.videoUrl ?? "")
                        self.appd.playAll = true
                        print("videoUrl: \(data.videoUrl ?? "")")
                        print("Array: \(self.audioUrls)")
                        print("ArrayCount: \(self.audioUrls.count)")
                        self.appd.currentIndex = IndexPath
                        AudioPlayerManager.shared.play(urlString: data.videoUrl ?? "")
                        
                    }
                    
                   
                    let miniViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
                    miniViewcontroller.appd.myPlayListvalueChecked = "false"
                    
                        miniViewcontroller.name = self.listsModelArray[IndexPath].title
                        miniViewcontroller.posterUrl = self.listsModelArray[IndexPath].poster
                        miniViewcontroller.genre = self.listsModelArray[IndexPath].cast
                        
                        self.posterurl = self.listsModelArray[IndexPath].poster
                        self.name = self.listsModelArray[IndexPath].title
                        self.genre = self.listsModelArray[IndexPath].cast
                        
                        self.appd.nameAudioPlaerPage = self.listsModelArray[IndexPath].title
                        self.appd.posterUrl = self.listsModelArray[IndexPath].poster
                        self.appd.genre = self.listsModelArray[IndexPath].cast
                    
                    
                    //self. page value assign hiere
                    
                    
                   
                    miniViewcontroller.selectedIndexPath = 0
                    miniViewcontroller.isPlay = true
                    self.appd.isPlaying = true
                    self.addChild(miniViewcontroller)
                    
                    miniViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                    
                    self.subView.addSubview(miniViewcontroller.view)
                    
                    NSLayoutConstraint.activate([
                        miniViewcontroller.view.leadingAnchor.constraint(equalTo: self.subView.leadingAnchor),
                        miniViewcontroller.view.trailingAnchor.constraint(equalTo: self.subView.trailingAnchor),
                        miniViewcontroller.view.topAnchor.constraint(equalTo: self.subView.topAnchor),
                        miniViewcontroller.view.bottomAnchor.constraint(equalTo: self.subView.bottomAnchor)
                        ])
                    
                    miniViewcontroller.didMove(toParent: self)
                   
                   
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
                    
                    //                    }
                }
            }
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        
        if AudioPlayerManager.shared.isPlaying() {
            
            self.subView.isHidden = false
            self.audioMiniheit.constant = 60
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appd.genre 
            
            let def = UserDefaults.standard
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
            self.audioMiniheit.constant = 0
        }
        
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        
        _ = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        self.playAllButton.isHidden = true
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.tableView.backgroundColor = UIColor.appbackgroundColor()
        self.navigationController?.navigationBar.tintColor = UIColor.white
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .circleStrokeSpin, color: UIColor.indicatorColor())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        //self.title = UserDefaults.standard.string(forKey: "my_playlist") ?? "My Playlist"
        self.playAllButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.playAllButton.setTitle(UserDefaults.standard.string(forKey: "play_all")?.uppercased(), for: .normal)//"Play All".uppercased()
        self.playAllButton.titleEdgeInsets = UIEdgeInsets(top: 2.0, left: 5.0, bottom: 2.0, right: 5.0)
        self.playAllButton.backgroundColor = UIColor.buttonColor()
        self.playAllButton.layer.cornerRadius = self.appd.cornerRadius
        self.playAllButton.clipsToBounds = true
        
        navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        
         self.tableView.register(UINib(nibName:"MyPlaylistCell",bundle:nil), forCellReuseIdentifier: "MyPlaylistCell")
        
         let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(self.dismissView))
        self.navigationItem.leftBarButtonItems = [bakButton]
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        //fromAdminaudioPlaylist
         NotificationCenter.default.addObserver(self, selector: #selector(self.fromAdminaudioPlaylist), name: NSNotification.Name(rawValue: "fromAdminaudioPlaylist"), object: nil)
        //allPlayList View controller called now
        if self.myPlayListvalueChecked == "true"{
        self.AudioUserPlayListDetailFunc()
        }
        
        //notification for showAllPlayList observe here
      //  NotificationCenter.default.addObserver(self, selector: #selector(PlaylistController.allPlayListFuncPageRelod), name: NSNotification.Name(rawValue: "showAllPlayList"), object: nil)
        
        
    }
    @objc func fromAdminaudioPlaylist(){
        if self.appd.playAll{
            self.appd.content_uniq_id = self.listsModelArray[0].movie_uniq_id
            self.appd.stream_uniq_id = self.listsModelArray[0].stream_uniq_id
            self.movie_stream_id = self.listsModelArray[0].movie_stream_id
            self.appd.adminPlaylistPlayall = true
            self.getVideoDetails(0, 0)
        }else{
            self.getVideoDetails(self.appd.currentIndex, 0)
        }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.listsModelArray.count
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if is_play_list == "1"{
            if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
                self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
                self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
                self.movie_stream_id = self.listsModelArray[indexPath.row].movie_stream_id
                self.getVideoDetails(indexPath.row, 0)
            }
            else if UserDefaults.standard.string(forKey: "Keylogin") != nil {
                //self.isContentAuthorized()
                self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
                self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
                self.movie_stream_id = self.listsModelArray[indexPath.row].movie_stream_id
               // self.getVideoDetails(indexPath.row, 0)
               // self.appd.isRestarted = AudioPlayerManager.shared.isPlaying()
                      //self.playAllButton.isSelected = true
                      self.appd.currentList.removeAll()
                      self.appd.currentListTitles.removeAll()
                      self.appd.videoUrl.removeAll()
                      //self.isPlayAll = true
                      self.appd.currentIndex = indexPath.row
                      UserDefaults.standard.set("false", forKey: "comingNow")
                      UserDefaults.standard.synchronize()
                      self.appd.currentQueue.removeAll()
                      
                     // NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
                      
                      
                      if self.listsModelArray.count > 0
                      {
                         
                              self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].movie_stream_id
                              self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_stream_id
                              
                              self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
                              self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].movie_stream_id
                         
                          self.appd.playAllPlayList = true
                         self.appd.adminPlaylistPlayall = true
                          for index: Int in 0 ..< self.listsModelArray.count
                          {
                              let currentSong = QueueModel(name: self.listsModelArray[index].title, permalink: self.listsModelArray[index].permalink, movieStreamID: self.listsModelArray[index].movie_stream_id, movieStreamUniqID: self.listsModelArray[index].stream_uniq_id, uniq_id: self.listsModelArray[index].movie_uniq_id, posterUrl: self.listsModelArray[index].poster, bannerUrl: "", content_types_id: self.listsModelArray[index].is_episode,cast: self.listsModelArray[index].cast, 0, isLive: 0)
                              self.appd.currentQueue.append(currentSong)
                              
                          }
                          if self.appd.currentQueue.count > 0{
                              self.appd.content_uniq_id = self.appd.currentQueue[indexPath.row].uniq_id
                              self.appd.stream_uniq_id = self.appd.currentQueue[indexPath.row].movieStreamUniqID
                              self.getVideoDetails(indexPath.row, 0)
                          }
                          
                      }
                      
                  
            }else{
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
                self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
                self.appd.currentIndex = indexPath.row
                destination.mainPageComing = "FromPlayList"
                let navigationController = ActionBarNavController(rootViewController: destination)
                navigationController.modalPresentationStyle = .fullScreen
                self.present(navigationController, animated: false)
            }
            
            
        }else{
        self.appd.currentQueue.removeAll()
            let currentSong = QueueModel(name: self.listsModelArray[indexPath.row].title, permalink: self.listsModelArray[indexPath.row].permalink, movieStreamID: self.listsModelArray[indexPath.row].movie_stream_id, movieStreamUniqID: self.listsModelArray[indexPath.row].stream_uniq_id, uniq_id: self.listsModelArray[indexPath.row].movie_uniq_id, posterUrl: self.listsModelArray[indexPath.row].poster, bannerUrl: "", content_types_id: self.listsModelArray[indexPath.row].is_episode,cast: self.listsModelArray[indexPath.row].cast, 0, isLive: 0)
            self.appd.currentQueue.append(currentSong)
            
            self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
            self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
            self.movie_stream_id = self.listsModelArray[indexPath.row].movie_stream_id
            self.getVideoDetails(indexPath.row, 0)
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
            let cell = tableView.dequeueReusableCell(withIdentifier: "MyPlaylistCell", for: indexPath) as! MyPlaylistCell
        
        cell.playlistControlviewModel = listsModelArray[indexPath.row]
        if self.listsModelArray.count > 0{
            self.movieUrls = self.listsModelArray[indexPath.row].url
        }
        if is_play_list == "1"{
            cell.optionButton.isHidden = true
        }else{
        cell.optionButton.isHidden = false
        
        cell.optionButton.tag = indexPath.row
        cell.optionButton.addTarget(self, action: #selector(PlaylistController.deleteContent(_:)), for: .touchUpInside)
        }
            return cell
        }
    
    @objc func deleteContent(_ sender: UIButton){
        
       
        self.activityIndicator.startAnimating()
         self.movie_stream_id = self.listsModelArray[sender.tag].movie_stream_id
        print(self.movie_stream_id)
        print(UserDefaults.standard.string(forKey: "id")!)
        
        self.object.DeleteContent(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id") ?? "","playlist_id": self.list_id,"content_id": self.movie_stream_id], url: self.appd.appBaseUrl + "DeleteContent")
        {
            (success:Bool, msg:String) -> () in
        
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //errror
                   self.view.makeToast(message: (UserDefaults.standard.string(forKey: "no_data") ?? "No Data"), backgroundColor: nil, messageColor: UIColor.toast())
                    
                }else
                {
                    self.listsModelArray.remove(at: sender.tag)
                    if self.listsModelArray.count > 1{
                        self.playAllButton.isHidden = false
                        self.noofTracks.text = String(self.listsModelArray.count)
                        self.noofTracks.textColor = UIColor.gray
                    }else{
                        self.playAllButton.isHidden = true
                    }
                    
                    if self.listsModelArray.count == 0{
                       
                        var no_content = "No Content to display."
                        var alert = "Alert"
                        
                        if let con = UserDefaults.standard.string(forKey: "no_content")
                        {
                            no_content = con
                        }
                        
                        if let con = UserDefaults.standard.string(forKey: "alert")
                        {
                            alert = con
                        }
                        
                        if let con = UserDefaults.standard.string(forKey: "alert")
                        {
                            alert = con
                        }
                        
                        var btnok:String = "Ok"
                        
                        if let con = UserDefaults.standard.string(forKey:"btn_ok")
                        {
                            btnok = con
                        }
                        
                        let alertController = UIAlertController(title: alert, message: no_content, preferredStyle: .alert)
                        
                        // Create the actions
                        let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                            UIAlertAction in
                            NSLog("OK Pressed")
                            self.dismiss(animated: true, completion: nil)
                        }
                        
                        
                        // Add the actions
                        alertController.addAction(okAction)
                        
                        
                        // Present the controller
                        self.present(alertController, animated: true, completion: nil)
                    }
                    
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    func AudioUserPlayListDetailFunc()
    {
        self.activityIndicator.startAnimating()
       // print(UserDefaults.standard.string(forKey: "id")!)
        self.object.AudioUserPlayListDetail(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id") ?? "","list_id": self.list_id], url: self.appd.appBaseUrl + "AudioUserPlayListDetail")
        {
            (success:Bool, msg:String,data:[listsModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //errror
                    self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: "No content to show")
                    self.playAllButton.isHidden = true
                    
                }else
                {
                    //self.listsModelArray = data
                    self.listsModelArray = data.map({return PlaylistControlViewModel(listModel: $0)})
                    if self.listsModelArray.count == 1{
                        self.noofTracks.text = String(self.listsModelArray.count) + " " + UserDefaults.standard.string(forKey: "track")!
                    }else{
                        self.noofTracks.text = String(self.listsModelArray.count) + " " + UserDefaults.standard.string(forKey: "tracks")! 
                    }
                    self.noofTracks.textColor = UIColor.gray
                    self.playListName.text = self.list_name
                    self.playListName.textColor = UIColor.gray
                    if self.listsModelArray.count > 1{
                        self.playAllButton.isHidden = false
                    }else{
                        self.playAllButton.isHidden = true
                    }
                    
                    for index:Int in 0 ..< self.listsModelArray.count
                    {
                        self.listUrl.append(self.listsModelArray[index].url)
                    }
                    
                    if data.count == 0
                    {
                        self.view.makeToast(message: (UserDefaults.standard.string(forKey: "no_data") ?? "No Data"), backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    
                    self.tableView.reloadData()
                }
            }
        }
    }
    @objc func allPlayListFuncPageRelod()
    {
        //allPlayList View controller called now
        self.AudioUserPlayListDetailFunc()
    }
    @objc func dismissView(){
        self.dismiss(animated: false, completion: nil)
    }
    
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheit.constant = 60
        
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        AudioPlayerManager.shared.stop()
    }

    
    
}
