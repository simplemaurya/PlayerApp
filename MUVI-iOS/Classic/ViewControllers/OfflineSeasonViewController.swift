//
//  OfflineSeasonViewController.swift
//  MUVI-iOS
//
//  Created by Monali's Mac on 09/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit

class OfflineSeasonViewController: UIViewController {
    
   // @IBOutlet weak var heightconsraint: NSLayoutConstraint!
    @IBOutlet weak var miniView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var seasonNameList: UITextField!
    @IBOutlet weak var seasonDropdownHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var imageDropDown: UIImageView!
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    @IBOutlet weak var Castview: ChromeCastView!
    var myTextInstance:UITextField!
   
    
    @IBOutlet weak var constraintsFromTableViewToSeasonList: NSLayoutConstraint!
    var picker:DownPicker!
    var seasonlistArray:[String] = [String]()
    var seasonNameArray:[String] = [String]()
    var unique_id = ""
    var downloadData = [DownloadDataModel]()
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var activityIndicator : NVActivityIndicatorView!
    var searchButton: UIBarButtonItem!
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    var leftBarButton: ENMBadgedBarButtonItem?
    var count = 0
    //variables for chromecast
    var timer:Timer!
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    var mediaData:String!
//    var btnGoogleCast:GCKUICastButton!
    //private var deviceScanner: GCKDeviceScanner
    var mediaInformation: GCKMediaInformation?
    var castToSwitchButton:UIButton!
    var season_Number = "0"
    // movie name string
    var movieName : String!
    // image url
    var imageUrl : NSURL!
    // movie uniq id string
    // movie stream unique id array
    var movie_stream_uniq_id:[String] = []
    // movie server current time array
    var server_current_time:[String] = []
    // updated server time array
    var updated_server_current_time:[String] = []
    // access period time array
    var access_period:[String] = []
    // watch period array
    var watch_period:[String] = []
    // current device time array
    var current_device_time:[String] = []
    // played length array
    var played_leangth:[String] = []
    // file name array
    var filename:[String] = []
    // title data array
    var titles:[DataCellData] = [DataCellData]()
    var totalduration = ""
    var movie_name = ""
    // movie uniq id string
    var muvi_unique_id = ""
    // streaming id
    var streamId = ""
    // for checking time interval
    var time_to_from_play:TimeInterval = 0.0
    // to find the clicked index data
    var click_index = 0
    // target name string
    var targetName:String = ""
    // current id string
    var current_id:String = ""
    // language code array
    var lang_code_arry:[String] = []
    // language name array
    var lang_name_arry:[String] = []
    // language stream id array
    var lang_stream_id_arry:[String] = []
    // subtitle array
    var subtitles:[OfflineSubtitle] = [OfflineSubtitle]()
    // var Controller = Controller()
    //check wheather played or not variable
    var checkPlayed = 0
    // checking resume play
    var isResume = false
    // var SubtitleArray:[SubtitleModel] = [SubtitleModel]()
    var SubtitleArray:[Subtitle] = [Subtitle]()
    // checking wheather offline avaliable
    var is_offline:Int!
    // download status check
    var download_status:Int!
    //license url var
    var licenceUrl:String!
    // Studio approved url
    var videoUrll: String!
    // studio approved url
    var videoUrl:String!
    // played length
    var played_length:String = "0.0"
    // subtitle url string
    var subTitleUrrl:String = ""
    // subtitle language string
    var subTitlelanguage:String = ""
    // code string
    var code:String = ""
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var alertUtility = AlertUtility()
    var childPosterUrl = ""
    var contentTypesId = ""
    var isParent = ""
    //variable for castdata model
    var castData: ChromcastOutputModel?
    //chromecast
    // for session manager
    var sessionManager: GCKSessionManager?
    // for cast
    var castSession: GCKCastSession?
    // for cast play controller
    var castMediaController: GCKUIMediaController?
    var remoteClient:GCKRemoteMediaClient!
    var chromecastTimer:Timer!
    var active_track_index = "0"
    var content_type = "1"
    var season_picker_selected = false
    var navBarTitleName = ""
    
    var seasonData  = [OfflineSeasonData]()
    var offlineData = [OfflineDataModel]()
    
    var videoDurations = ""
    var poster = ""
    var chromeSeason = ""
    var story = ""
    var stream_unique_id = ""
    var name = ""
    var currentSeasonName = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.register(UINib(nibName: "OfflineCell", bundle: nil), forCellReuseIdentifier: "OfflineCell")
        setUpInternetStatus()
        setUpView()
        setUpOfflineTable()
//        fetchSeasonNumber()
        //getSeasonListingData()
        
        seasonNameList.font = UIFont.lblHeader()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        self.activityIndicator.stopAnimating()
        self.tableView.isUserInteractionEnabled = true
        if AudioPlayerManager.shared.isPlaying() {
            
            self.subView.isHidden = false
            
            self.audioMiniheit.constant = 60
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
//            initialViewcontroller.posterUrl = self.posterUrl
//            initialViewcontroller.name = self.name
           initialViewcontroller.genre = self.appd.genre
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 60))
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
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        }

        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        UIApplication.shared.statusBarOrientation = .portrait
        UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        
        sessionManager?.add(self)
        
        castMediaController = GCKUIMediaController()
        //changed by sujit
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.updates), userInfo: nil, repeats: true);
        if self.appd.isReadyToCast == true  &&  self.appd.playedInChromecast
        {
            if AudioPlayerManager.shared.isPlaying() {
                hideMiniView()
            }
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            if  self.appd.activeCasting == true{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                
                //                self.appD.activeCasting = false
            }else{
                self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
                //                self.appD.activeCasting = true
            }
            
            
             tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            
            self.Castview.isHidden = false
            
            if self.chromecastTimer != nil{
                self.chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.updates), userInfo: nil, repeats: true);
            
        }
            
        else {
            
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
            self.Castview.isHidden = true
            
        }
    }
    /// MARK:- Setup navigation bar,activityindicator
    func setUpView() {
       let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
     
       
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        
        sessionManager?.add(self)
        
        castMediaController = GCKUIMediaController()
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        
        self.title = self.navBarTitleName
      
        //add search button
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(self.searchOption(_:)))
        searchButton.accessibilityIdentifier = "search"
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(self.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
//        btnGoogleCast = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        btnGoogleCast.tintColor = UIColor.navBarItemColorChange()
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: btnGoogleCast)
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: btnGoogleCast)
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        if(self.isInternetAvailable) {
            if self.contentTypesId == "2"{
                navigationItem.setRightBarButtonItems([searchButton], animated: false)
//                btnGoogleCast.isHidden = true
            }else{
                navigationItem.setRightBarButtonItems([searchButton], animated: false)
//                           btnGoogleCast.isHidden = false
            }
           
        }else {
            //self.navigationItem.rightBarButtonItem = nil
            self.searchButton.isHidden = true
//            self.btnGoogleCast.isHidden = true
         }
        
       
        
        // GCKCastContext.sharedInstance().sessionManager.add(self)
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        
        sessionManager?.add(self)
        
        castMediaController = GCKUIMediaController()
             
        UIApplication.shared.isIdleTimerDisabled = true
        
               
    }
    func setUpOfflineTable(){
        
        if seasonData.count > 0{
            
            if seasonData[0].episodes?.playerData.contentTypesID == "6"{
                self.contentTypesId = "2"
                fetchOfflineDataAudio(seasonName: "")
            }else{
                self.seasonlistArray.removeAll()
                self.seasonNameArray.removeAll()
                seasonlistArray = seasonData.map({ (season) -> String in
                    return season.seasonNumber
                })
                seasonNameArray = seasonData.map({ (season) -> String in
                    return season.seasonName
                })
                seasonlistArray = seasonlistArray.removeDuplicates()
                seasonNameArray = seasonNameArray.removeDuplicates()
                seasonNameArray.removeAll(where: {$0 == ""})
                
                
                if seasonNameArray.count > 0{
                    fetchOfflineData(seasonName: seasonNameArray[0])
                    self.season_Number = seasonNameArray[0]
                }else if seasonlistArray.count > 0{
                    fetchOfflineData(seasonNumber: seasonlistArray[0])
                    self.season_Number = seasonlistArray[0]
                }
                self.contentTypesId = seasonData[0].episodes?.playerData.contentTypesID ?? ""
                if seasonData[0].episodes?.playerData.contentLevel == 1
                    || (seasonData[0].episodes?.playerData.contentLevel == 0
                        && seasonData[0].seasonName == seasonData[0].episodes?.playerData.parentContentName) {
                    seasonDropdownHeightConstraint.constant = 0.0
                } else {
                    seasonDropdownHeightConstraint.constant = 53.0
                    setUpPickerView()
                }
                
            }
        }else{
            noContentAlert()
        }

    }
    @objc func searchOption(_ sender:AnyObject)
    {
        if self.isInternetAvailable {
            
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            
            let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
            
            self.navigationController?.pushViewController(destination!, animated: true)
        }
        else{
            var alert = ""
            
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                alert = con
            }
            var btnok:String = "Ok"
            
            if let con = UserDefaults.standard.string(forKey:"btn_ok")
            {
                btnok = con
            }
            let alertController = UIAlertController(title: alert, message: UserDefaults.standard.string(forKey: "no_internet_connection") ?? "No Internet Connection", preferredStyle: .alert)
            
            
            let okAction = UIAlertAction(title: btnok, style: .default) {
                UIAlertAction in
                NSLog("OK Pressed")
                self.navigationController?.popViewController(animated: true)
            }
            
            alertController.addAction(okAction)
            
            self.present(alertController, animated: true, completion: nil)
            
        }
    }
    @objc func chromeCastPlaybtnClicked(){
        self.appd.activeCasting = !self.appd.activeCasting
        if self.remoteClient != nil && self.appd.activeCasting{
            self.remoteClient.play()
            
            self.Castview.castPlaybtn.setImage(UIImage(named: "castpausebtn"), for: .normal)
            
            //            self.appD.activeCasting = false
        }else{
            if self.remoteClient != nil {
                
                self.remoteClient.pause()
                self.Castview.castPlaybtn.setImage(UIImage(named: "castplaybtn"), for: .normal)
                
                //                self.appD.activeCasting = true
            }
            
        }
    }
    /// subTitlebtnClicked : Action for subTitlebtnClicked
    ///
    /// - Returns: void
    @objc func subTitlebtnClicked(){
        if self.appd.isReadyToCast == true{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
            
            destination.SubtitleArray = Controller.SubtitleModel
            self.present(destination, animated: true, completion: nil)
        }else{
            print("Not connected")
        }
    }
    //chromeCastarrowbtnbtnClicked : Action for chromeCastarrowbtnbtnClicked
    ///created by sujit
    ///Return : void
    @objc func expandedBtnClicked(){
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "ChromeCastFullView") as! ChromeCastFullView
        let navbar = UINavigationController(rootViewController: destination)
         navbar.modalPresentationStyle = .fullScreen
        self.present(navbar, animated: true, completion: nil)
    }
    

    @objc func dissmiss(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: true)
    }
    func setUpInternetStatus(){
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
    }
    
    func setUpPickerView(){
        if seasonNameArray.count > 0{
            self.picker = DownPicker(textField: self.seasonNameList, withData: self.seasonNameArray)
        }else{
            self.picker = DownPicker(textField: self.seasonNameList, withData: self.seasonlistArray)
        }
        
        self.picker.setToolbarDoneButtonText(UserDefaults.standard.string(forKey:"btn_ok") ?? "Ok")
        self.picker.setToolbarCancelButtonText(UserDefaults.standard.string(forKey:"btn_cancel") ?? "Cancel")
        
        if self.contentTypesId == "6" {
            self.picker.isHidden = true
            self.seasonNameList.text = UserDefaults.standard.string(forKey: "tracks") ?? "Tracks"
            self.seasonNameList.textAlignment = .left
            self.seasonNameList.textColor = .textColor()
            imageDropDown.isHidden = true
            //            constraintsFromTableViewToSeasonList.constant = 35
//        }else if self.isParent == "2" {
//            self.picker.isHidden = true
//            self.seasonNameList.text = ""//UserDefaults.standard.string(forKey: "tracks") ?? "Tracks"
//            self.seasonNameList.textAlignment = .left
//            self.seasonNameList.textColor = .textColor()
//            imageDropDown.isHidden = true
            //            constraintsFromTableViewToSeasonList.constant = 35
        }else{
            
            let imageName = UIImage.fontAwesomeIcon(name: .angleDown, textColor: UIColor.buttonColor(), size: CGSize(width: 20, height: 20))
            self.seasonNameList.rightViewMode = UITextField.ViewMode.always
            let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
            imageView.image = imageName
            self.seasonNameList.rightView = imageView
            
            self.picker.addTarget(self, action: #selector(self.seasonPickerSelected(_:)), for: .valueChanged)
            let singleTap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.seasonPickerSelected(_:)))
            singleTap.numberOfTapsRequired = 1;
            
            //self.imageDropDown.addGestureRecognizer(singleTap)
            if self.seasonNameArray.count > 0{
                self.seasonNameList.text = self.seasonNameArray[0]
            }else{
                if let g = UserDefaults.standard.string(forKey: "season"){
                    self.seasonNameList.text = " " + g + " " + self.seasonlistArray[0]
                }else{
                    if let con = self.myTextInstance
                    {
                        self.seasonNameList.text = con.text
                    }
                }
            }
            
            self.seasonNameList.layer.borderColor = UIColor.buttonColor().cgColor
            self.seasonNameList.layer.borderWidth = 1.25
            self.seasonNameList.layer.cornerRadius = 5.0
            self.seasonNameList.clipsToBounds = true
            self.seasonNameList.textColor = .buttonColor()
            //self.imageDropDown.image = UIImage.fontAwesomeIcon(name: .angleDown, textColor: UIColor.buttonColor(), size: CGSize(width: 40, height: 40))
        }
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
    //
    @objc func seasonPickerSelected(_ dp: Any) {
        
        self.season_Number = self.seasonNameList.text ?? "0"
        self.season_picker_selected = true
         
        if seasonNameArray.count > 0{
            self.seasonNameList.text = self.season_Number
            self.fetchOfflineData(seasonName: self.season_Number )
        }else{
            if let g = UserDefaults.standard.string(forKey: "season"){
                
                
                self.seasonNameList.text =  g  + " " + self.season_Number
            }else{
                
                self.seasonNameList.text = " Season" + " " + self.season_Number
            }
            self.fetchOfflineData(seasonNumber: self.season_Number)
        }
        
         self.seasonNameList.font = UIFont.textSeason()//UIFont(name:"RobotoCondensed-Bold", size: 16)
         
       
    }
    
    /// TableView Delegate and Datasource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return offlineData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "OfflineCell", for: indexPath) as! OfflineCell
        cell.accessibilityIdentifier = "downloadedcontentname" + String(indexPath.row + 1)
        cell.offlineEpisodeData = self.offlineData[indexPath.row]
        cell.cross.tag = indexPath.row
        cell.cross.addTarget(self, action: #selector(self.deleteAction(sender:)), for: .touchUpInside)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
//        if isContentExpired(muviStreamUniqID: offlineData[indexPath.row].playerData.streamUniqID ?? ""){
//
//            let accessExpiredMessage = UserDefaults.standard.string(forKey:"downloaded_access_expired") ?? "You don't have access to play this video."
//
//            let alertController = UIAlertController(title: UserDefaults.standard.string(forKey:"alert") ?? "Alert!", message: accessExpiredMessage, preferredStyle: .alert)
//            let okButtonAction = UIAlertAction(title: UserDefaults.standard.string(forKey:"btn_ok") ?? "Ok", style: .default, handler: nil)
//            alertController.addAction(okButtonAction)
//            self.present(alertController, animated: true, completion: nil)
//            return
//        }
        
        if (self.appd.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appd.stopPIP = true
            self.appd.pictureInPictureController?.stopPictureInPicture()
        }
        MuviPIPVideoPlayer.shared.destroy()
        AudioPlayerManager.shared.stop()
        //Close video player before audio player plays
        if self.appd.pictureInPictureController != nil {
            if self.appd.pictureInPictureController.isPictureInPictureActive {
                self.appd.stopPIP = true
                self.appd.pictureInPictureController.stopPictureInPicture()
            }
        }
        if self.appd.isReadyToCast && contentTypesId == "2" {
            self.tableView.isUserInteractionEnabled = true
            self.alertUtility.showAlertDefault(vc: self, message: "Please disconnect chromeCast")
            return
        }else if contentTypesId == "2"{
            self.subView.isHidden = false
            
            self.audioMiniheit.constant = 60
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            self.appd.currentQueue.removeAll()
            self.appd.currentIndex = 0
            let currentTrack = QueueModel(name: offlineData[indexPath.row].playerData.childContentName ?? "", permalink: "", movieStreamID: offlineData[indexPath.row].playerData.contentUniqID ?? "", movieStreamUniqID: offlineData[indexPath.row].playerData.streamUniqID ?? "", uniq_id: offlineData[indexPath.row].playerData.contentUniqID ?? "", posterUrl: offlineData[indexPath.row].posterImage, bannerUrl: "", content_types_id: offlineData[indexPath.row].playerData.contentTypesID ?? "",cast: "",0, isLive: 0)
            // self.appD.currentQueue.append(currentTrack)
            self.appd.nameAudioPlaerPage = offlineData[indexPath.row].playerData.parentContentName ?? ""
            self.appd.genre = ""
            self.appd.posterUrl = offlineData[indexPath.row].posterImage
            if !self.appd.currentQueue.contains{ $0 == currentTrack } {
                self.appd.currentQueue.append(currentTrack)
            }
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 60))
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
            
            let audioURL = offlineData[indexPath.row].playerData.videoUrl
            let filePath = URL(fileURLWithPath: audioURL ?? "")
            AudioPlayerManager.shared.play(url: filePath)
            
            initialViewcontroller.movieUrls = audioURL ?? ""
            initialViewcontroller.videoDurations = offlineData[indexPath.row].playerData.duration ?? ""
            initialViewcontroller.movieName = offlineData[indexPath.row].playerData.parentContentName ?? ""
            initialViewcontroller.story = offlineData[indexPath.row].playerData.contentStory ?? ""
            initialViewcontroller.genre = ""
            initialViewcontroller.appd.isComingFromOffline = true
            initialViewcontroller.stream_uniq_id = offlineData[indexPath.row].playerData.streamUniqID ?? ""
            initialViewcontroller.muvi_uniq_id = offlineData[indexPath.row].playerData.contentUniqID ?? ""
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        }
        
        else{
            
            if self.appd.isReadyToCast{
                self.videoDurations = offlineData[indexPath.row].playerData.duration ?? ""
                if offlineData[indexPath.row].playerData.contentUniqID == "3"{
                    self.name = offlineData[indexPath.row].playerData.childContentName ?? ""
                    self.chromeSeason = "S" + (offlineData[indexPath.row].playerData.seasonID ?? "") + "E" + (offlineData[indexPath.row].playerData.episodeNumber ?? "")
                }else{
                    self.name = offlineData[indexPath.row].playerData.childContentName ?? ""
                    self.chromeSeason = "S" + (offlineData[indexPath.row].playerData.seasonID ?? "") + "E" + (offlineData[indexPath.row].playerData.episodeNumber ?? "")
                    
                }
                CoreDataHelper.fetchModelsForUniqueId(with: offlineData[indexPath.row].playerData.streamUniqID ?? "", parentUuid: "") { coredata in
                    self.poster = coredata?.chromeCastPoster ?? ""
                }
                ///self.poster = CoreDataHelper.fetchModelsForUniqueId(with: offlineData[indexPath.row].playerData.streamUniqID ?? "")?.chromeCastPoster ?? ""
                self.story = offlineData[indexPath.row].playerData.contentStory ?? ""
                stream_unique_id = offlineData[indexPath.row].playerData.streamUniqID ?? ""
                muvi_unique_id = offlineData[indexPath.row].playerData.contentUniqID ?? ""
                
                
                self.serviceCallGetVideoDetail(withMuviUniqueId: offlineData[indexPath.row].playerData.contentUniqID ?? "", withStreamUniqueId: offlineData[indexPath.row].playerData.streamUniqID ?? "", index: indexPath.row)
            }else{
                self.fetchOfflineData(seasonName: self.seasonNameList.text  ?? "")
                let muviPlayerData = offlineData[indexPath.row].playerData
                muviPlayerData.parentContentName = offlineData[indexPath.row].playerData.childContentName
                if (offlineData[indexPath.row].playerData.drmTokenForOffline != ""){
                    let destination = OfflineExpressPlayViewController.shared //(nibName: "OfflineExpressPlayViewController", bundle: nil)
                    destination.muviPlayerData = muviPlayerData
                    destination.modalPresentationStyle = .fullScreen
                    DispatchQueue.main.async {
                        self.present(destination, animated: true) {
                            destination.initializePlayer()
                        }
                    }

                }else{
                    let playerViewController = MuviPlayerViewController.shared
                    playerViewController.muviPlayerData = muviPlayerData
                    playerViewController.isComingFromOffline = true
                    playerViewController.modalPresentationStyle = .fullScreen
                    
                    DispatchQueue.main.async {
                        self.present(playerViewController, animated: true) {
                            playerViewController.initializePlayer()
                        }
                    }
                }
            }
            
            
            
        }
        //        PIPVideoPlayer.shared.currentURL = nil
        
        
        
        
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        return 180
    }

   

    //MARK: - Service call method -
    func serviceCallGetVideoDetail(withMuviUniqueId muviUniqueId : String, withStreamUniqueId streamUniqueId : String,index:Int) -> Void {
        
        //self.activityIndicator.startAnimating()
        self.activityIndicator.stopAnimating()
        let id = UserDefaults.standard.string(forKey: "id")!
        // let internet = UserDefaults.standard.string(forKey: "InternetSpeed")!
        self.postForVideoUrl(["authToken": appd.authToken,"muvi_uniq_id": muviUniqueId, "movie_stream_uniq_id": streamUniqueId,"internet_speed":"1.5", "user_id":id], url: appd.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
                // self.activityIndicator.stopAnimating()
                
                if(!succeeded){
//                    self.offlineWork(index: index);
                    if let con = UserDefaults.standard.string(forKey: "alert")
                    {
                        
                    }
                    else
                    {
                        
                        self.alertUtility.showAlertDefault(vc: self, message: "Error in data fetching.Please try again.")
                    }
                    
                }
                else {
//                    self.offlineWork(index: index);
                    
                    self.played_length = VideoDetailsEntity.fetchData(with: streamUniqueId, parentUuid: "")?.playedLength ?? "0"
                    self.streamToDevice(self.videoUrl, isTrailer: false)
                    
                }
                
            })
        }
    }
    
    
    /// streamToDevice : This functionis used to cast the Video on ChromeCast.
    ///
    /// - Parameters:
    ///   - urlss: It represents the Video Url or Trailer Url
    ///   - isTrailer: It represents the type of the Url whether is is a Video Url or Trailer Url.
    func streamToDevice(_ urlss:String, isTrailer:Bool) {
        print("Urls:- \(urlss)")
        print(isTrailer)
        
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.updates), userInfo: nil, repeats: true);
        
        var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
        
        
        //if self.content_types_id == "3"{
        
        // if self.remoteClient == nil{
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let metadata = GCKMediaMetadata()
    
        metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
        metadata.addImage(GCKImage(url: NSURL(string:self.poster)! as URL, width: 280, height: 160))
        metadata.setString(self.story ,forKey:kGCKMetadataKeySubtitle)
        self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ?? "",castDuration : self.videoDurations ?? "")
        //        self.castData = ChromcastOutputModel(castTitle: self.name ?? "", castSeason: self.chromeSeason, castPoster: self.poster ?? "",castDuration : self.videoDurations ?? "")
        ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        
        
        if self.appd.currentSubtitleModel.count > 0{
            for i in 1..<self.appd.currentSubtitleModel.count{
                
                let captionsTrack = GCKMediaTrack(identifier: i - 1,
                                                  contentIdentifier: self.appd.currentSubtitleModel[i].subtitleUrl,
                                                  
                                                  contentType: "text/vtt",
                                                  type: GCKMediaTrackType.text,
                                                  textSubtype: GCKMediaTextTrackSubtype.subtitles,
                                                  name: self.appd.currentSubtitleModel[i].subtitleName,
                                                  languageCode: self.appd.currentSubtitleModel[i].languageCode,
                                                  customData: nil)
                
              //  tracks.append(contentsOf: [captionsTrack])
            }
        }
        if urlss.hasPrefix(".m3u8"){
            print("sujit")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.live,
                contentType: "application/vnd.apple.mpegurl",
                metadata: metadata,
                streamDuration: TimeInterval(FP_INFINITE),
                mediaTracks: nil,
                textTrackStyle: nil,
                customData: nil
            )
        }
        else if urlss.contains(".mpd"){
            print("sujit cast")
            print(self.appd.streaming_restriction)
            
            let jsonObject:NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.name, forKey: "description")
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appd.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "movie_id")
            
            jsonObject.setValue(self.movie_stream_uniq_id, forKey: "episode_id")
            print("Final Played_length\(self.played_length)")
            jsonObject.setValue("0", forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue(self.appd.streaming_restriction, forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue("0", forKey: "start_time")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("0", forKey: "log_unique_id")
            jsonObject.setValue("0", forKey: "location")
            jsonObject.setValue("mped_dash", forKey: "video_type")
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue(appd.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            //changed by Dipya in video url
            print("sujit cast")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.buffered,
                contentType: "application/dash+xml",
                metadata: metadata,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
            
        else{
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.appd.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            /*  if self.searchComeing == "yes"
             {
             jsonObject.setValue(self.name, forKey: "description")
             }
             else if self.searchComeing == "episodeDetailsSingleTrailer" {
             jsonObject.setValue(self.name, forKey: "description")
             }
             else if self.searchComeing == "no" {
             jsonObject.setValue(self.name, forKey: "description")
             }
             else if self.searchComeing == "lib" {
             jsonObject.setValue(self.name, forKey: "description")
             }
             else{*/
            jsonObject.setValue(self.name, forKey: "description")
            //}
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(self.movie_stream_uniq_id, forKey: "episode_id")
            jsonObject.setValue(self.played_length, forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue("0", forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "start_time")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            //jsonObject.setValue("first_time", forKey: "seek_status")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("", forKey: "log_unique_id")
            jsonObject.setValue("location", forKey: "location")
            jsonObject.setValue("", forKey: "video_type")
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(self.appd.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            self.mediaInformation = GCKMediaInformation(
                contentID:
                urlss,
                streamType: GCKMediaStreamType.buffered,
                contentType: "video/mp4",
                metadata: metadata,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
        
        
        //code for resume casting
        
        // self.remoteClient.loadMedia(mediaInformation!, autoplay: true)  //code reverted nothing for resume casting
        
        print("Played length is \(self.played_length)")
        if self.played_length != "0.0" {
            let cc:Int32  = 600;
            let cmt:CMTime = CMTime(seconds: Double(self.played_length)!, preferredTimescale: cc)
            
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: CMTimeGetSeconds(cmt))
            self.appd.playedInChromecast = true
            self.appd.activeCasting = true
        }
        else{
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true)
            self.appd.playedInChromecast = true
            self.appd.activeCasting = true
        }
       
        print("enter into remote part")
        
        //}
        
        print("doen not enter into remote part")
        
    }
    
    /// postForVideoUrl : for post data on video url
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted:  getting response in _succeeded and _msg
    func postForVideoUrl(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        
        request.setValue(params["muvi_uniq_id"], forHTTPHeaderField: "content_uniq_id")
        request.setValue(params["movie_stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue(params["internet_speed"], forHTTPHeaderField: "internet_speed")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.setValue(UserDefaults.standard.string(forKey: "id")!, forHTTPHeaderField: "user_id")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            // println("Response: \(response)")
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    NSLog("1")
                    
                    if let success = parseJSON["code"] as? Int {
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "No Video Url")
                            
                            
                        }
                        else
                        {
                            if let videoUrll = parseJSON["studio_approved_url"] as? String
                            {
                                self.videoUrll = videoUrll
                                //self.licenceUrl =
                            }else{
                                self.videoUrll = ""
                            }
                            
                            if let videoUrl = parseJSON["videoUrl"] as? String
                            {
                                self.videoUrl = videoUrl
                            }
                            else
                            {
                                self.videoUrl = ""
                            }
                            
                            if self.videoUrl != ""
                            {
                                self.licenceUrl = parseJSON["licenseUrl"] as? String
                            }
                            
                            if let con = parseJSON["is_offline"] as? Int
                            {
                                self.is_offline = con
                            }
                            else
                            {
                                self.is_offline = 0
                            }
                            
                            if let con = parseJSON["played_length"] as? String
                            {
                                if con == ""{
                                    self.played_length = "0"
                                }else {
                                    self.played_length = con
                                }
                            }
                            else
                            {
                                self.played_length = "0"
                            }
                            
                            if let con = parseJSON["download_status"] as? Int
                            {
                                self.download_status = con
                            }
                            else
                            {
                                self.download_status = 0
                            }
                            let jsons:NSArray = parseJSON["subTitle"] as! NSArray
                            Controller.SubtitleModel.removeAll()
                            let obj = Subtitle(url: "nil", code: "", language: "OFF")
                            Controller.SubtitleModel.append(obj)
                            if jsons.count > 0{
                                for i in 0..<jsons.count
                                {
                                    let parsesssJSON:NSDictionary = jsons[i] as! NSDictionary
                                    
                                    //var subJson:Dictionary = jsons.object(at: i) as! Dictionary
                                    if let url = parsesssJSON["url"] as? String
                                    {
                                        self.subTitleUrrl = url
                                    }
                                    else
                                    {
                                        self.subTitleUrrl = ""
                                    }
                                    if let code = parsesssJSON["code"] as? String
                                    {
                                        self.code = code
                                    }
                                    else
                                    {
                                        self.code = ""
                                    }
                                    if let language = parsesssJSON["language"] as? String
                                    {
                                        self.subTitlelanguage = language
                                    }
                                    else
                                    {
                                        self.subTitlelanguage = ""
                                    }
                                    let obj = Subtitle(url: self.subTitleUrrl,code: self.code, language: self.subTitlelanguage)
                                    Controller.SubtitleModel.append(obj)
                                }
                                
                                
                            }
                            
                            postCompleted(true, "Data Recieved")
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        
        task.resume()
    }
    
    
    ///MARK:- Delete download file
    /// deleteTheFile : for deleting button function
    ///
    /// - Parameter sender: UIButton
    @objc func deleteTheFile(_ sender:UIButton)  {
    }
    
    func noContentAlert(count:Int = 0){
        var no_download = "No downloaded video(s)/audio(s) available."
        var download = "Download"
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"no_downloaded_videos_available")
        {
            no_download = con
        }
        if let con = UserDefaults.standard.string(forKey:"download")
        {
            download = con
        }
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: download, message: no_download, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            self.navigationController?.popViewController(animated: true)
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }

    ///:MARK:- Functionality of Chromecast
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
       
        
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonObject)
            if let json = String(data: jsonData, encoding: .utf8) {
                channel.sendTextMessage(json, error: nil)
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        
        //channel.sendTextMessage(<#T##message: String##String#>, error: <#T##AutoreleasingUnsafeMutablePointer<GCKError?>?#>)
        
    }
    //MARK: - Cast and play function -
    func buildMediaInformation() -> GCKMediaInformation {
        self.activityIndicator.stopAnimating()
        var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
        
        let metaData = GCKMediaMetadata(metadataType: GCKMediaMetadataType(rawValue: 1)!)
        metaData.setString(self.movieName! , forKey: kGCKMetadataKeyTitle)
        ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.movieName
        metaData.addImage(GCKImage(url: self.imageUrl! as URL, width: 280, height: 160))
        ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.imageUrl.absoluteString ?? ""
        self.castData = ChromcastOutputModel(castTitle: self.movieName ?? "", castSeason: "", castPoster: self.imageUrl.absoluteString ?? "",castDuration : totalduration)
        ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        
        if Controller.SubtitleModel.count > 0{
            for i in 1..<Controller.SubtitleModel.count{
                
                let captionsTrack = GCKMediaTrack(identifier: i - 1,
                                                  contentIdentifier: Controller.SubtitleModel[i].url,
                                                  
                                                  contentType: "text/vtt",
                                                  type: GCKMediaTrackType.text,
                                                  textSubtype: GCKMediaTextTrackSubtype.subtitles,
                                                  name: Controller.SubtitleModel[i].language,
                                                  languageCode: Controller.SubtitleModel[i].code,
                                                  customData: nil)
                
               // tracks.append(contentsOf: [captionsTrack])
            }
        }
        
        
        if self.videoUrl.hasPrefix(".m3u8"){
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appd.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(streamId, forKey: "episode_id")
            jsonObject.setValue(self.played_length, forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "isStream"), forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue("0", forKey: "start_time")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("0", forKey: "log_unique_id")
            jsonObject.setValue("0", forKey: "location")
            jsonObject.setValue("mped_dash", forKey: "video_type")
            jsonObject.setValue("1", forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appd.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("", forKey: "seek_status")
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            
            
            self.mediaInformation = GCKMediaInformation(
                contentID: self.videoUrl,
                streamType: GCKMediaStreamType.live,
                contentType: "application/vnd.apple.mpegurl",
                metadata: metaData,
                streamDuration: TimeInterval(FP_INFINITE),
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
        else if self.videoUrl.contains(".mpd"){
            
            // if isTrailer == false{
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appd.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            print("sanjukta")
            print(self.muvi_unique_id)
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(streamId, forKey: "episode_id")
            jsonObject.setValue(self.played_length, forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "isStream"), forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue("0", forKey: "start_time")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("0", forKey: "log_unique_id")
            jsonObject.setValue("0", forKey: "location")
            jsonObject.setValue("mped_dash", forKey: "video_type")
            jsonObject.setValue("1", forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appd.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            
            
            
            print("sujit cast")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                self.videoUrl,
                streamType: GCKMediaStreamType.buffered,
                contentType: "application/dash+xml",
                metadata: metaData,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
            
        }
        else if self.videoUrl.contains("https://wv"){
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appd.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(streamId, forKey: "episode_id")
            jsonObject.setValue(self.played_length, forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "isStream"), forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue("0", forKey: "start_time")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("0", forKey: "log_unique_id")
            jsonObject.setValue("0", forKey: "location")
            jsonObject.setValue("mped_dash", forKey: "video_type")
            jsonObject.setValue("1", forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appd.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            jsonObject.setValue("", forKey: "seek_status")
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            
            
            
            print("sujit cast")
            self.mediaInformation = GCKMediaInformation(
                contentID:
                self.videoUrl,
                streamType: GCKMediaStreamType.buffered,
                contentType: "application/dash+xml",
                metadata: metaData,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
            )
        }
            // }
            // }
        else{
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            
            jsonObject.setValue(self.appd.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(self.movieName, forKey: "description")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue("0", forKey: "episode_id")
            jsonObject.setValue("0", forKey: "played_length")
            jsonObject.setValue("start", forKey: "watch_status")
            jsonObject.setValue("3", forKey: "device_type")
            jsonObject.setValue("0", forKey: "log_id")
            jsonObject.setValue("0", forKey: "log_temp_id")
            jsonObject.setValue("0", forKey: "restrict_stream_id")
            jsonObject.setValue("0", forKey: "is_streaming_restriction")
            jsonObject.setValue("0", forKey: "bandwidth_log_id")
            jsonObject.setValue("BEST", forKey: "resolution")
            jsonObject.setValue(self.played_length, forKey: "resume_time")
            jsonObject.setValue("0", forKey: "start_time")
            if self.played_length != "0"{
                jsonObject.setValue("first_time", forKey: "seek_status")
            }else{
                jsonObject.setValue("", forKey: "seek_status")
            }
            //jsonObject.setValue("first_time", forKey: "seek_status")
            jsonObject.setValue("0", forKey: "end_time")
            jsonObject.setValue("", forKey: "log_unique_id")
            jsonObject.setValue("location", forKey: "location")
            jsonObject.setValue("", forKey: "video_type")
            print("trailer contenttype:- \(self.content_type)")
            
            jsonObject.setValue(self.content_type, forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appd.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            
            self.mediaInformation = GCKMediaInformation(
                contentID:
                videoUrl,
                streamType: GCKMediaStreamType.buffered,
                contentType: "video/mp4",
                metadata: metaData,
                streamDuration: 0,
                mediaTracks: tracks,
                textTrackStyle: nil,
                customData: jsonObject
                
                
            )
        }
        
        let context : GCKCastContext = GCKCastContext.sharedInstance()
        
        //        miniMediaViewController = context.createMiniMediaControlsViewController()
        //        self.addChild(miniMediaViewController)
        
        
        self.Castview.isHidden = false
        self.Castview.castTitle.text = self.movieName
        self.Castview.castSeason.text = ""
        
        self.Castview?.castPoster.kf.setImage(with: URL(string: self.imageUrl.absoluteString ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
            self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.Castview.castPoster.contentMode = .scaleToFill
        }
        
        self.Castview.castPoster.layer.cornerRadius = 5
        self.Castview.castPoster.clipsToBounds = true
        self.appd.activeCasting = true
        self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
        
        
         tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
        
        if Controller.SubtitleModel.count > 1{
            self.Castview.castSubTitlebtn.isHidden = false
            
        }else{
            self.Castview.castSubTitlebtn.isHidden = true
        }
        
        let expand = context.defaultExpandedMediaControlsViewController
        
        expand.editButtonItem.title = "Done"
        expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
        expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
        expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
        
        
        
        return mediaInformation!
    }
    
    /// playSelectedItemRemotely : for cast play
    func playSelectedItemRemotely() {
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        
        sessionManager?.add(self)
        
        castMediaController = GCKUIMediaController()
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.updates), userInfo: nil, repeats: true);
        let castSession = GCKCastContext.sharedInstance().sessionManager.currentCastSession
        if (castSession != nil) {
            
            print("Played length is \(String(describing: self.played_length))")
            if self.isResume {
                let cc:Int32  = 600;
                let cmt:CMTime = CMTime(seconds: Double(self.played_length)!, preferredTimescale: cc)
                //self.remoteClient.loadMedia(mediaInformation!, autoplay: true)
                castSession?.remoteMediaClient?.loadMedia(self.buildMediaInformation(), autoplay: true,playPosition: CMTimeGetSeconds(cmt))
                
            }
            else{
                castSession?.remoteMediaClient?.loadMedia(self.buildMediaInformation(), autoplay: true)
            }
            
        }
        else {
            print("no castSession!")
        }
    }
    func stringFromTime(interval: TimeInterval) -> String {
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    @objc func updates()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                let data = ChromeCastUtility.shared.getValue()
                self.Castview.isHidden = false
                self.Castview.castTitle.text = data.castTitle
                self.Castview.castSeason.text = data.castSeason
                
                var posterURL = URL(string: data.castPoster)
                if !data.castPoster.starts(with: "http"){
                    posterURL = URL(fileURLWithPath: data.castPoster)
                }
                self.Castview?.castPoster.kf.setImage(with: posterURL, placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.Castview.castPoster.contentMode = .scaleToFill
                }
                
                if Controller.SubtitleModel.count > 1 {
                    
                    self.Castview.castSubTitlebtn.isHidden = false
                    self.Castview.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.Castview.castSubTitlebtn.isHidden = true
                }
                let videoDuration = Double((data.castDuration.toSeconds()))
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                
                
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                print("StatusMedia:- Playing")
                self.appd.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
                self.appd.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                
                
                self.miniMediaViewController = nil
                self.Castview.isHidden = true
                UserDefaults.standard.set(1,forKey: "indexvalue")
                
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                self.appd.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                print("StatusMedia:- unknwon")
                
                
                self.Castview.isHidden = true
                
                self.appd.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
            }
            else{
                // self.appD.playedInChromecast = false
                print("StatusMedia:- paused")
            }
            print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
        }
        
    }
    //MARK: - Service call method -
    func serviceCallGetVideoDetailCast(withMuviUniqueId muviUniqueId : String, withStreamUniqueId streamUniqueId : String,index:Int) -> Void {
        
        
        self.tableView.isUserInteractionEnabled = true
        //self.activityIndicator.startAnimating()
        
        let id = UserDefaults.standard.string(forKey: "id")!
        // let internet = UserDefaults.standard.string(forKey: "InternetSpeed")!
        self.postForVideoUrl(["authToken": appd.authToken,"muvi_uniq_id": muviUniqueId, "movie_stream_uniq_id": streamUniqueId,"internet_speed":"1.5", "user_id":id], url: appd.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
                // self.activityIndicator.stopAnimating()
                
                if(!succeeded){
//                    self.offlineWork(index: index);
                        
                        self.alertUtility.showAlertDefault(vc: self, message: "Error in data fetching.Please try again.")
                        
                    
                }
                else {
                    
                    
                    self.playSelectedItemRemotely()
                    
                    
                }
                
            })
        }
    }
    var subtitleIndex:Int = 1
    
    @objc func subtitleoffFun(_ noti:NSNotification) {
        if  self.remoteClient == nil{
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        }
        // if self.chromeDidstart == true{
        let index:Int = noti.object as! Int
        print("erwhjk:- \(index)")
        self.subtitleIndex = index
        if index == 0 {
            
            self.remoteClient.setActiveTrackIDs([])
            
        }else{
            
            let indexx:Int = index - 1
            let innn = NSNumber(value: indexx)
            print("bibhu")
            print(innn)
            if Controller.SubtitleModel.count > 0{
                self.remoteClient.setActiveTrackIDs([innn])
                
                self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
            }
        }
    }
    
    //MARK: - Delegates and datasource of the GCKSessionManager
    //    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKSession) {
    //        playSelectedItemRemotely()
    //    }
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        self.activityIndicator.stopAnimating()
        
        print("Session starts")
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        self.castSession = GCKCastContext.sharedInstance().sessionManager.currentCastSession
        GCKCastContext.sharedInstance().sessionManager.add(self)
        self.appd.isReadyToCast = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.updates), userInfo: nil, repeats: true);
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        session.add(chk)
        chk.delegate = self
        self.appd.isReadyToCast = true
        
        
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didResumeSession session: GCKSession) {
        
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        let castSession = GCKCastContext.sharedInstance().sessionManager.currentCastSession
       // castSession?.endAndStopCasting(true)
        
        self.miniMediaViewController = nil
        
        
        self.Castview.isHidden = true
        
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        
        UserDefaults.standard.set(1,forKey: "indexvalue")
        
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        self.appd.isReadyToCast = false
    }
    
    func sessionManager(_ sessionManager: GCKSessionManager, didFailToStart session: GCKSession, withError error: Error) {
        //Utils.showOverAnyVC("Ошибка подключения", message: "Попробуйте еще раз!")
    }
    
    func isCastEnabled() -> Bool {
        switch GCKCastContext.sharedInstance().castState {
        case GCKCastState.connected:
            print("cast connected")
            return true
        case GCKCastState.connecting:
            print("cast connecting")
            return true
        case GCKCastState.notConnected:
            print("cast notConnected")
            return false
        case GCKCastState.noDevicesAvailable:
            print("cast noDevicesAvailable")
            return false
        @unknown default:
            return false
        }
    }

    fileprivate func isContentExpired(muviStreamUniqID: String) -> Bool{
        guard var currentData = AccessPeriodEntity.fetchData(with: muviStreamUniqID) else{
            print("Access Period Data not found")
            return false
            // when AcessPeriod comes please change to true by Sujit
            
           // return true
        }
        
        let currentTimeStamp = MuviDownloadUtility.getSystemTimeStamp(timeStamp: Date().timeIntervalSince1970)
        if currentData.accessExpiryTime == -1{
            return false
        }
        
        if (currentData.createdDate <= currentTimeStamp) && (currentTimeStamp <= currentData.accessExpiryTime){
            
            currentData.createdDate = currentTimeStamp
            AccessPeriodEntity.updateData(with: currentData)
            return false
        }
        return true
    }

}

extension OfflineSeasonViewController: UITableViewDataSource, UITableViewDelegate {
    
}

extension OfflineSeasonViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
//        self.offset = 1
//        self.mainContentEpisode.removeAll()
//        self.newWatchHistoryListing()
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}

extension OfflineSeasonViewController: UIGestureRecognizerDelegate,
                                       GCKSessionManagerListener,
                                       GCKGenericChannelDelegate {
    
}

extension OfflineSeasonViewController{
    @objc func deleteAction(sender: UIButton){
        
       
        let alert = UIAlertController(title: UserDefaults.standard.string(forKey:"alert") ?? "Alert!", message: UserDefaults.standard.string(forKey:"confirm_delete_message") ?? "Want to delete?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey:"btn_cancel") ?? "Cancel", style: .default, handler: { _ in
            //Cancel Action
        }))
        alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey:"delete_btn") ?? "Delete",
                                      style: .destructive,
                                      handler: {(_: UIAlertAction!) in
                                     
                                        self.deleteContent(data: self.offlineData[sender.tag])
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    fileprivate func deleteContent(data: OfflineDataModel){
        CoreDataHelper.fetchModelsForUniqueId(with: data.playerData.streamUniqID ?? "", parentUuid: "") { coredata in
            if coredata != nil {
                if data.playerData.contentTypesID == "2"{
                   
                    let dbAudioURL = VideoDetailsEntity.fetchData(with: data.playerData.streamUniqID ?? "", parentUuid: "")?.videoURL
                    let currentAudioURL = ((AudioPlayerManager.shared.currentTrack?.avPlayerItem()?.asset as? AVURLAsset)?.url)
                    if (currentAudioURL?.lastPathComponent == dbAudioURL) && !(currentAudioURL?.absoluteString.starts(with: "http") ?? false){
                        
                        let alertController = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: "Audio is playing. Please end audio to delete.", preferredStyle: .alert)
                        
                        
                        let okAction = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default) {
                            UIAlertAction in
                           
                        }
                        
                        alertController.addAction(okAction)
                        
                        self.present(alertController, animated: true, completion: nil)
                        return
                    }
                    
                } else if data.playerData.contentTypesID == "1",
                          self.appd.pictureInPictureController != nil,
                          self.appd.pictureInPictureController.isPictureInPictureActive {
                    
                    let streamUniqID = data.playerData.streamUniqID!
                    let currentVideoURL = (self.appd.pictureInPictureController.playerLayer.player?.currentItem?.asset as? AVURLAsset)?.url
                    
                    if (currentVideoURL?.absoluteString.contains(streamUniqID)) != nil && (currentVideoURL?.absoluteString.contains(streamUniqID)) == true {

                        let alertController = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: "Video is playing. Please end video to delete.", preferredStyle: .alert)
                        
                        let okAction = UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok") ?? "Ok", style: .default) {
                            UIAlertAction in
                            
                        }
                        
                        alertController.addAction(okAction)
                        
                        self.present(alertController, animated: true, completion: nil)
                        return
                        
                    }
                    
                }

                ContentDetailsEntity.deleteData(with: data.playerData.streamUniqID ?? "", parentUuid: "")
                self.seasonData.removeAll(where: {$0.episodes?.playerData.streamUniqID == data.playerData.streamUniqID})

                self.setUpOfflineTable()
        //        if self.contentTypesId == "2"{
        //            fetchOfflineDataAudio()
        //        }else{
        //            if seasonNameArray.count > 0{
        //                fetchOfflineData(seasonName: self.season_Number)
        //            }else{
        //                fetchOfflineData(seasonNumber: self.season_Number)
        //            }
        //        }
                
            }
        }
    }
    
    // MARK:- Fetch the offline data from ContentDetails table
    fileprivate func fetchOfflineData(seasonNumber: String){
        self.offlineData.removeAll()
        
        let _ = seasonData.map({ (season) -> Void in
            if season.seasonNumber == seasonNumber{
                let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil)
                offlineData.append(currentOfflineData)
            }
        })
        tableView.reloadData()
        if offlineData.count == 0{
            self.seasonlistArray.removeAll(where: {$0 == seasonNumber})
            setUpOfflineTable()
        }
    }
    
    // MARK:- Fetch the offline data from ContentDetails table with Season Name
    fileprivate func fetchOfflineData(seasonName: String){
        self.offlineData.removeAll()
        
        let _ = seasonData.map({ (season) -> Void in
            currentSeasonName = seasonName
            if season.seasonName == seasonName{
                let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil)
                offlineData.append(currentOfflineData)
            }
        })
        tableView.reloadData()
        if offlineData.count == 0{
            self.seasonNameArray.removeAll(where: {$0 == seasonName})
            setUpOfflineTable()
        }
    }
    
    
    
    // MARK:- Fetch the offline data from ContentDetails table for Audio Data
    fileprivate func fetchOfflineDataAudio(seasonName: String){
        self.offlineData.removeAll()
        
        let _ = seasonData.map({ (season) -> Void in
            let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil)
            
            offlineData.append(currentOfflineData)
            
        })
       
        fetchOfflineData(seasonName: currentSeasonName)
        tableView.reloadData()
        self.contentTypesId = "2"
        setUpPickerView()
        if offlineData.count == 0{
            noContentAlert()
        }
        
    }
}

extension UIAlertController {
    
    override open var view: UIView! {
        didSet {
            self.view.tintColor = .appbackgroundColor()
        }
    }
    
}
