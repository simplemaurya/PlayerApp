//
//  EpsisodeDetailsViewController.swift
//  Projection
//
//  Created by MUVI on 07/06/17.
//  Copyright © 2017 MUVI. All rights reserved.
//

import UIKit
import KFSwiftImageLoader
import AudioPlayerManager
import NVActivityIndicatorView
import MediaPlayer
import Alamofire
import MZDownloadManager
import UserNotifications

class EpsisodeDetailsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource,ActionBarNavControllerDelegate,UIGestureRecognizerDelegate,NSURLConnectionDataDelegate,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      
        let cell: FourthCell = collectionView.dequeueReusableCell(withReuseIdentifier: "FourthCell", for: indexPath) as! FourthCell
        cell.label.isHidden = true
        if collectionView.tag == 100{
            
            cell.image?.loadImage(urlString: relatedcontent_array_Vod[indexPath.item].poster!, placeholderImage: UIImage(named: "noimage")) {
                success, error in
                
            }
        }else{
            cell.image?.loadImage(urlString: relatedcontent_array_Aod[indexPath.item].poster ?? "", placeholderImage: UIImage()) {
                success, error in
                
            }
        }
        return cell
        
    }
    
    
    @IBOutlet weak var tableViewButtomConstraint: NSLayoutConstraint!
    @IBOutlet weak var gradientHeightContraint: NSLayoutConstraint!
    @IBOutlet weak var gradientImage: UIImageView!
    @IBOutlet weak var backImage: UIImageView!
    @IBOutlet weak var favButton: UIButton!
    @IBOutlet weak var playAllButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var myImageView: UIImageView!
    @IBOutlet weak var myTableView: UITableView!
    @IBOutlet weak var myheaderView: UIView!
    var content_types_id:String = ""
    var episodeDetailsArray:[EpisodeDetails] = [EpisodeDetails]()
    var dataAarray: [ContentDetails] = [ContentDetails]()
    var castName:[String] = [String]()
    var notify:String!
   
    @IBOutlet weak var titles: UILabel!
    var navController:ActionBarNavController!
    var subView = UIView()
    var posterurl:String = ""
    var name:String = ""
    var genre:String = ""
    var episodePosterUrl:String = ""
    var activityIndicator:NVActivityIndicatorView!
    var objectAPI = Controller()
    var episodeName:String = ""
    var item_count:String = ""
    var muvi_uniq_id:String = ""
    var isPotrait = true
    var myPlayListvalueChecked:String = ""
    var allPlayList:[playlistModel] = [playlistModel]()
    var listsModelArray:[listsModel] = [listsModel]()
    var list_id:String = ""
    var listsModelArrayData:Bool = false
    //Fav Login Check
    var isFavCheckLogin = ""
    // favourite status check
    var favourite_status:Int = 0
    
    var audioUrls: [String] = [String]()//This variable is used for storing the audio urls while choosing play all function
    var firstLoad: Bool = true
    /// This variable is used to start a queue operation
    let apiQueue = OperationQueue()
    
    var willStop: Bool = false
    var currentIndex: Int = 0
    var menuShow: Bool = false
    var leftBarButton: ENMBadgedBarButtonItem?
    var numberOfSongs = ""
    var titleText = ""
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    var currentConnectivityType : ConnectivityType?
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    // response checker
    let requestIdentifier = "Download Response"
    // current progress
    var downloadProgress:Float!
    // download Button
    var downloadButton: ACPDownloadView!
    // Constraint for cast
    var castConstant:NSLayoutConstraint!
    // checking downloading status
    var isDownloading = 0
    // wheather download started or not
    var startedDownloading = false
    // Actual url
    var actualUrl:URL!
    // Update time
    var updateTimer:Timer!
    // Timer check
    var checkTimer:Timer!
    // name of the file
    var fileName:String!
    // my data
    var myData:NSMutableData = NSMutableData()
    //follow status
    var isFollowStatus:Int?
    var ac = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    var selectedIndex = 0
    var isDownloadClicked = false
    var series_number:String = ""
    var episode_date:String = ""
    var episode_story:String = ""
    var poster_url:String = ""
    var poster:String = ""
    var story:String = ""
    var video_duration:String = ""
    var movie_stream_id: String = ""
    // alert view controller
    let alertControllerViewTag: Int = 500
    // movie name
    var movieName = ""
    var sessionId:String = ""
    var videoDurations:String = ""
    // Variable used for getting count value
    var count = 0
    var movieUrls:String = ""
    var video_type:String = "mp3"
    var user_id:String = ""
    // use for download url
    var mlvTokenUrl:String = ""
    /// This variable is used to store the related contents for a particular content.
    var relatedcontent_array_Vod =  [RelatedContentBO]()
    var relatedcontent_array_Aod =  [RelatedContentBO]()
    
    @IBOutlet weak var headerHeight: NSLayoutConstraint!
    /// downloadManager : download manager
    lazy var downloadManager: MZDownloadManager = {
        [unowned self] in
        
        let rno = self.randomString(length: 4)
        self.appd.currentDownloadContent = self.movieName
        var sessionIdentifer: String = ""
        //        if let c = UserDefaults.standard.string(forKey: "selfmovieName"){
        //            sessionIdentifer = c
        //            self.sessionId = c
        //        }
        //        else{
        sessionIdentifer = "com.muvi.DownloadManager" + "selfmovieName" + rno
        self.sessionId = "com.muvi.DownloadManager" + "selfmovieName"  + rno
        // }
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        var completion = appDelegate.backgroundSessionCompletionHandler
        
        let downloadmanager = MZDownloadManager(session: sessionIdentifer, delegate: self, completion: completion)
        return downloadmanager
        }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let size = CGSize(width: 50, height:50)
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        self.appd.aodEpisodeDetails = true
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: NVActivityIndicatorType(rawValue: 3), color: UIColor.buttonColor())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.tableViewButtomConstraint.constant = 0
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        //navigationController?.navigationBar.barStyle = UIColor.navBarColor()
        navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        //tableViewcell register here
        self.tableView.register(UINib(nibName:"ListingPageTableViewCell",bundle:nil), forCellReuseIdentifier: "ListingPageTableViewCell")
        self.tableView.register(UINib(nibName:"HeaderAudioCell",bundle:nil), forCellReuseIdentifier: "HeaderAudioCell")
        self.tableView.register(UINib(nibName: "FooterCell", bundle: nil), forCellReuseIdentifier: "FooterCell")
        self.tableView.register(UINib(nibName: "TableViewCellDetails", bundle: nil), forCellReuseIdentifier: "TableViewCellDetails")
         self.tableView.register(UINib(nibName: "TableViewCellDetailsAudio", bundle: nil), forCellReuseIdentifier: "TableViewCellDetailsAudio")
       
        //        let sideMenuButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"menu"), style: .plain, target: self, action: "sideMnuFunc")
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(self.dismissVC))
        
        let search:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"searchnew"), style: .plain, target: self, action: #selector(self.searchFunc))
        
        let button4 = UIButton(type: .custom)
        button4.setFATitleColor(color: UIColor.navBarItemColorChange())
        button4.setFAIcon(icon: .FABellO, iconSize: 24, forState: .normal)
        button4.frame = CGRect(x: 0.0, y: 0.0, width: 24, height: 24)
        button4.addTarget(self,
                          action: #selector(EpisodeDetailsSingle.gotoNotification),
                          for: UIControl.Event.touchUpInside)
        
        //added by dipya for tags
        button4.accessibilityIdentifier = "notify_bell"
        var count = UserDefaults.standard.integer(forKey: "countt")
        let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(count)")
        newBarButton.badgeBackgroundColor = .red
        newBarButton.badgeTextColor = .white
        leftBarButton = newBarButton
        if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
            count = 0
        }
        leftBarButton?.badgeValue = "\(count)"
        self.navigationItem.setRightBarButtonItems([leftBarButton!,search], animated: false)
        
        //set Actionbar In navigationbar controller
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
//        let logo = UIImage(named: "logo")
//        let imageView = UIImageView(image:logo)
//        self.navigationItem.titleView = imageView
        
        //assign button to navigationbar
        
        self.navigationItem.leftBarButtonItem = bakButton
        
        self.navigationController?.navigationBar.tintColor = UIColor.white        
        
        self.tableView.backgroundColor = UIColor.clear//ContentBackground()
        
        //self.titles.font = UIFont.defaultFont(15)
        
        
        self.playAllButton.setTitleColor(UIColor.whiteTitleColor(), for: .normal)
        self.playAllButton.setTitle(UserDefaults.standard.string(forKey: "play_all")?.uppercased(), for: .normal)//"Play All".uppercased()
        self.playAllButton.backgroundColor = UIColor.buttonColor()
        self.playAllButton.layer.cornerRadius = self.appd.cornerRadius
        self.playAllButton.clipsToBounds = true
        self.favButton.tintColor = UIColor.buttonTextColor()
        
        
        self.favButton.setTitleColor(UIColor.buttonColor(), for: .normal)
        
//        self.headerHeight.constant = (UIScreen.main.bounds.height) * 0.7
//        self.gradientHeightContraint.constant =
        
        
        if self.myPlayListvalueChecked == "true"
        {
            self.appd.videoUrl.removeAll()
            self.favButton.isHidden = true
            self.AudioUserPlayListDetailFunc()
        }else
        {
            self.getContentDetails()
        }
        
        
        self.myImageView.loadImage(urlString: self.episodePosterUrl)
        
        self.myImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
        self.myImageView.contentMode = UIView.ContentMode.scaleAspectFill//scaleAspectFit
        self.myImageView.clipsToBounds = true
        
        
        //miniView Creation Here
        let theHeight = view.frame.size.height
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
        
        
        
        if AudioPlayerManager.shared.isPlaying() == true{
            
            self.subView.isHidden = false
            self.tableViewButtomConstraint.constant = 50
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterurl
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
            
        }else{
            self.subView.isHidden = true
        }
        NotificationCenter.default.addObserver(self, selector: #selector(self.startDownload(_:)), name: NSNotification.Name(rawValue: "Resolution"), object: nil)
       // NotificationCenter.default.addObserver(self, selector: #selector(videoResolutionVCDismissFunc), name: NSNotification.Name(rawValue: "videoResolutionVCDismiss"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
      
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateFavoriteStatus(_:)), name: NSNotification.Name(rawValue: "favListUpdate"), object: nil)
        
        //        NotificationCenter.default.addObserver(self, selector: "callAddToQueueEpisodeDetailsSingleVCFunc:", name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: nil)
        
        
        
        //        if self.firstLoad
        //        {
        //            self.firstLoad = false
        //            NotificationCenter.default.addObserver(self, selector: #selector(self.callAddToQueueEpisodeDetailsSingleVCFunc(_:)), name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: nil)
        //        }
        
        //set Actionbar In navigationbar controller
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        
        //TapGesture for HideNavigationBar
        var tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.tappedGesture))
        tapGesture.delegate = self
        self.tableView.addGestureRecognizer(tapGesture)
        
        //notificationcelnter register here for addToqueue now
        
        
        
        self.numberOfSongs = ""
        
//        if UIDevice.current.userInterfaceIdiom == .pad
//        {
//            self.headerHeight.constant = 300
//        }
//        else
//        {
//            self.headerHeight.constant = 300
//        }
        self.view.backgroundColor = UIColor.appbackgroundColor()//headerColor()
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.remoteRefresh(_:)), name: NSNotification.Name(rawValue: "remoteRefreshID"), object: nil)
        self.favButton.isHidden = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.reloadnotificationcount), name: NSNotification.Name(rawValue: "reloadnotificationcount"), object: nil)
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Woody Shaw - Stream Music" || targetName == "BeatsRX"{
            self.backImage.isHidden = true
            self.view.backgroundColor = UIColor.ContentBackground()
        }
         self.createOfflineTable()
    }
    
    func createOfflineTable(){
       
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        // let fullNameArr = self.fileName.characters.split{$0 == "."}.map(String.init)
        let documentsss = NSSearchPathForDirectoriesInDomains(FileManager.SearchPathDirectory.documentDirectory, FileManager.SearchPathDomainMask.userDomainMask, true).first
        
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            /* try database?.executeUpdate("CREATE TABLE IF NOT EXISTS ShowDetails(filename text, permalink text, movieid integer NOT NULL PRIMARY KEY AUTOINCREMENT UNIQUE, moviedetails text,genre text, lastwatchtime text, showtime text, movieurl text, trailerurl text, censorrating text, cast text, tokenfile_path text,unique_id text,muvi_uniq_id text,user_id text,type text)", values: nil)
             try database?.executeUpdate("insert into ShowDetails (filename, permalink, moviedetails, genre, lastwatchtime, showtime, movieurl, trailerurl, censorrating, cast, tokenfile_path,unique_id,muvi_uniq_id,user_id,type) values (?,?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?)", values: [fullNameArr[0], self.movieUrl, self.story!, self.genre!, self.name, self.videoDurations!, self.movieUrls, self.poster!,"", "", filePathss,self.movie_stream_uniq_id,self.muvi_uniq_id,user_id,self.video_type]) */
            
            try database?.executeUpdate("CREATE TABLE IF NOT EXISTS CurrentDownloadDetails(ID integer NOT NULL PRIMARY KEY AUTOINCREMENT UNIQUE,permalink text, movieStreamUniqID text,movieID text,sesaon text,rowIndex text,user_id text,downloadProgress text,currentStatus text,fileName text,fileURL text,moviedetails text,genre text, duration text, movieName text,movieurl text, posterUrl text,type text)", values: nil)
            
            database?.commit()
            
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        database?.close()
    }
    //download multiple resolution url notification here
    /// startDownload : function for Downloading Multiple url notification
    /// - Parameter _notification: Allows NSNotification
    /// - Returns: Void
    
    @objc func startDownload(_ notification: NSNotification){
        
       
    }
    
    // Downloading content while just download began and processed
    func connection(_ connection: NSURLConnection, didReceive response: URLResponse)
    {
        
        var msg  = "Want to download"
        var size_txt  = "File Size"
        if let con = UserDefaults.standard.string(forKey:"want_to_download")
        {
            msg = con
        }
        var yes:String = "Save"
        var no:String = "Cancel"
        
        if let con = UserDefaults.standard.string(forKey:"btn_save")
        {
            yes = con
        }
        if let con = UserDefaults.standard.string(forKey:"btn_cancel")
        {
            no = con
        }
        if let siz = UserDefaults.standard.string(forKey:"file_size")
        {
            size_txt = siz
        }
        let size = response.expectedContentLength
        print(size)
        print("size : \(CGFloat(size/1024)/1024)")
        
        // Create the alert controller
        let alertController = UIAlertController(title: size_txt + ":\(String(format: "%.1f",CGFloat(size/1024)/1024))" + "MB", message: msg, preferredStyle: .alert)
        
        
        // Create the actions
        let okAction = UIAlertAction(title: yes, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            self.checkDownloadFromDB()
            
        }
        let cancelAction = UIAlertAction(title: no, style: UIAlertAction.Style.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            // self.isDownloading = 0
            self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
        }
        
        // Add the actions
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
        
    }
    func checkDownloadFromDB(){
        self.user_id  = UserDefaults.standard.string(forKey: "id")!
        var count = 0
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        let database = FMDatabase(path: documents.path)
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE currentStatus = ?"
            
            
            let rs = try database?.executeQuery(query, values: ["Running"])
            
            print(rs?.columnCount())
            while (rs?.next())! {
                
                //                self.movie_stream_uniq_id = (rs?.string(forColumn: "movieStreamUniqID"))!//
                count = count + 1
            }
            print("Running : \(count)")
        }
        catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
        
        
        // else{
        if self.video_type == "mlv"{
           // self.writeBBTokenFile(tokenString: self.mlvToken, filename: self.mlvTokenUrl)
        }
        else{
            let c = URL(string: self.movieUrls)
            let clastPath = c?.lastPathComponent
            self.fileName = clastPath
            
            
            
        }
        if (self.movieUrls) != nil{
            let fileURL  : NSString = self.movieUrls as NSString
            print("Url:- \(fileURL)")
            var fileName : NSString = fileURL.lastPathComponent as NSString
            print("fileName:- \(fileURL)")
            
            
            self.ac = fileName as String
            if(self.ac.contains("?")){
                self.ac = self.ac.strstr(needle: "?", beforeNeedle: true)!
                fileName = self.ac as NSString
            }
            
            //add by durga
            let defaults = UserDefaults.standard
            
            defaults.setValue(self.muvi_uniq_id, forKey: (fileName as String) + "MID")
            defaults.setValue(self.movie_stream_id, forKey: (fileName as String) + "SID")
            defaults.setValue("", forKey: (fileName as String) + "LID")
            defaults.setValue(self.sessionId, forKey: "selfmovieName")
            defaults.synchronize()
            /////
            var mstreamid = ""
             if self.dataAarray [0].content_types_id == "6"{
             mstreamid = self.episodeDetailsArray[self.selectedIndex ?? 0].movie_stream_uniq_id
             }else{
              mstreamid = self.dataAarray[0].movie_stream_uniq_id
            }
            if count > 0{
                if !(database?.open())! {
                    print("Unable to open database")
                    
                }
                do {
                    
                    try database?.executeUpdate("insert into CurrentDownloadDetails (permalink, movieStreamUniqID,movieID,sesaon,rowIndex,user_id,downloadProgress,currentStatus,fileName,fileURL,moviedetails,genre,duration,movieName,movieurl,posterUrl,type) values (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", values: [self.permalink ?? "",mstreamid, self.muvi_uniq_id,self.series_number,self.selectedIndex,self.user_id,"0.0","Pause",fileName,fileURL,self.story,"",self.videoDurations,self.name,self.movieUrls,self.poster,self.video_type])
                    
                    database?.commit()
                    
                    
                } catch let error as NSError {
                    print("failed: \(error.localizedDescription)")
                }
                //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
                database?.close()
                
                print("SK-pause to download")
                print(mstreamid)
                print("File Name :- \(fileName as String)")
                print("File URL :- \(fileURL.addingPercentEscapes(using: String.Encoding.utf8.rawValue)!)")
                //                    self.downloadButton.setIndicatorStatus(ACPDownloadStatus.indeterminate)
                self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                self.downloadButton.setProgress(0.0, animated: true)
                
            }
            else{
                self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                //self.isDownloading = 1
                print("download Array count :\(self.downloadManager.downloadingArray.count)")
                
                if !(database?.open())! {
                    print("Unable to open database")
                    
                }
                do {
                    
                    try database?.executeUpdate("insert into CurrentDownloadDetails (permalink, movieStreamUniqID,movieID,sesaon,rowIndex,user_id,downloadProgress,currentStatus,fileName,fileURL,moviedetails,genre,duration,movieName,movieurl,posterUrl,type) values (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)", values: [self.permalink ?? "",self.movie_stream_id, self.muvi_uniq_id, self.series_number, self.selectedIndex, self.user_id, "0.0","Running",fileName,fileURL,self.story,"",self.videoDurations,self.name,self.movieUrls,self.poster,self.video_type])
                    
                    database?.commit()
                    
                    
                } catch let error as NSError {
                    print("failed: \(error.localizedDescription)")
                }
                //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
                database?.close()
                
                self.downloadManager.addDownloadTask(fileName as String, fileURL: fileURL.addingPercentEscapes(using: String.Encoding.utf8.rawValue)!, destinationPath: MZUtility.baseFilePath)
                
                print("SK-add to download")
                print(self.movie_stream_id)
                print("File Name :- \(fileName as String)")
                print("File URL :- \(fileURL.addingPercentEscapes(using: String.Encoding.utf8.rawValue)!)")
            }
            
        }
        //  }
        
    }
    @objc func updateFavoriteStatus(_ notification: NSNotification){
        if let favStatus = notification.userInfo?["favStatus"] as? Bool {
            self.isFavBool = favStatus
        }

    }
   
    func gestureRecognizer(gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWithGestureRecognizer otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.menuShow == true{
            return true
        }
        return false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
        //navigationController?.navigationBar.barStyle = .black
        let indexPath = IndexPath(row: 0, section: 0)
        if let index = tableView.indexPathsForVisibleRows?.index(of: indexPath as IndexPath){
            self.tableView.reloadRows(at: [indexPath], with: .none)
        }
        
        
    }
    @objc func reloadnotificationcount()
    {
        let deviceID = self.objectAPI.getUniqueDeviceIdentifierAsString()
        self.objectAPI.noticount(params: ["authToken": (self.appd.authToken),"device_id": deviceID,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: (self.appd.appBaseUrl) + "GetNoOfUnreadNotification") {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                if(!succeeded)
                {
                    
                }
                else
                {
                    var con = 0
                    
                    con = UserDefaults.standard.integer(forKey: "countt")
                    if UserDefaults.standard.string(forKey: "is_notification_enabled") == "0"{
                        con = 0
                    }
                    //count = count + con
                    self.leftBarButton?.badgeValue = "\(con)"
                    
                    print("Notifications: \(con)")
                    if con == 0{
                        self.notify = "Notification"
                        let defaults = UserDefaults.standard
                        defaults.setValue(self.notify, forKey: "notify")
                        defaults.synchronize()
                    }else{
                        self.notify = "Notification (\(con))"
                        let defaults = UserDefaults.standard
                        defaults.setValue(self.notify, forKey: "notify")
                        defaults.synchronize()
                        
                        
                    }
                    
                }
                
            })
        }
        
    }
    
    
    @objc func remoteRefresh(_ notification: NSNotification){
        
        if self.myPlayListvalueChecked == "true"
        {
            self.appd.videoUrl.removeAll()
            self.favButton.isHidden = true
            self.AudioUserPlayListDetailFunc()
        }else
        {
            
            if UserDefaults.standard.string(forKey: "myFav") == "1"
            {
                self.favButton.isHidden = false
            }
            else
            {
                self.favButton.isHidden = true
            }
            let contentDetailsOperation = BlockOperation{
                self.getContentDetails()
            }
            apiQueue.addOperation(contentDetailsOperation)
            if(self.isFavCheckLogin == "true"){
                self.isFavCheckLogin = "false"
                let favOperation = BlockOperation {
                    if self.isFavBool == false
                    {
                        self.isFavAPIName = "AddtoFavlist"
                        self.isFavAddedFunc()
                    }else
                    {
                        self.isFavAPIName = "DeleteFavList"
                        self.isFavAddedFunc()
                    }
                    
                }
                apiQueue.addOperation(favOperation)
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        self.reloadnotificationcount()
        NotificationCenter.default.addObserver(self, selector: #selector(self.callAddToQueueEpisodeDetailsSingleVCFunc(_:)), name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: nil)
        if self.appd.epsisloginPlay {
            self.appd.epsisloginPlay = false
            self.isContentAuthorized()
            
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        //Debashish
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "callAddToQueueEpisodeDetailsSingleVC"), object: nil)
    }
   
    
    @objc func optionMenuFunc()
    {
        if self.menuShow == false
        {
            let valueOfPurchaseHistory = UserDefaults.standard.string(forKey: "purchase_history_status")
            let valueOfMyPlans = UserDefaults.standard.string(forKey: "my_plan_status")
            var optionMenus: [String] = [String]()
            if UserDefaults.standard.integer(forKey: "LangCount") > 1
            {
                optionMenus.append(UserDefaults.standard.string(forKey: "language_popup_language") ?? "Language")
            }
            if valueOfPurchaseHistory == "1"{
                let playListMenu = UserDefaults.standard.string(forKey: "purchase_history") ?? "Purchase History"
                optionMenus.append(playListMenu)
            }
            if valueOfMyPlans == "1"{
                let playListMenu = UserDefaults.standard.string(forKey: "my_plan") ?? "My Plans"
                optionMenus.append(playListMenu)
            }
            if UserDefaults.standard.string(forKey: "isPlayList") == "1"
            {
                let playListMenu = UserDefaults.standard.string(forKey: "my_playlist") ?? "My Playlist"
                optionMenus.append(playListMenu)
            }
            if UserDefaults.standard.string(forKey: "myFav") == "1"
            {
                let favMenu = UserDefaults.standard.string(forKey: "my_favourite") ?? "My Favorites"
                optionMenus.append(favMenu)
            }
            if UserDefaults.standard.integer(forKey: "is_notification_enabled") == 1
            {
                let con = UserDefaults.standard.integer(forKey: "countt")
                let notifications = con > 0 ? ("(\(con))") : ""
                let notificationMenu = (UserDefaults.standard.string(forKey: "notification_title") ?? "Notification") + " \(notifications)"
                optionMenus.append(notificationMenu)
            }
            
            self.navController.setMenuList(optionMenus)
            
            self.menuShow = true
            self.navController.showDropDownMenu()
        }
        else
        {
            self.menuShow = false
            self.navController.hideDropDownMenu()
        }
    }

    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if (touch.view?.isDescendant(of: self.tableView))!
        {
            if self.menuShow == true{
                return true
            }
            return false
            
        }else{
            return false
        }
    }
    
    @objc func tappedGesture()
    {
        self.navController.hideDropDownMenu()
        self.menuShow = false
    }
    
    @objc func showMiniView()
    {
        self.tableViewButtomConstraint.constant = 50
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        
    }
    
    @objc func searchFunc()
    {
        self.navController.hideDropDownMenu()
        self.menuShow = false
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as! SearchViewController
        if self.content_types_id == "5"{
            destination.posterUrl = self.dataAarray[0].poster ?? ""
            destination.name = self.dataAarray[0].name ?? ""
            destination.genre = self.castName.joined(separator: ",")
        }
        else{
            destination.posterUrl = self.posterurl
            destination.name = self.name
            destination.genre = self.castName.joined(separator: ",")
        }
        let navBar = UINavigationController(rootViewController: destination)
        self.present(navBar, animated: false, completion: nil)
    }
    //called when no AudioUrl found for content
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.activityIndicator.stopAnimating()
        AudioPlayerManager.shared.stop()
    }
    @objc func dismissVC()
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var permalink:String = ""
    
    // for getting the content details
    @objc func getContentDetails()
    {
        self.activityIndicator.startAnimating()
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        if self.isInternetAvailable || Storage.fileExists("getContentDetails\(permalink ?? "")\(self.appd.lang ?? "")\(userId).json", in: .caches){
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
        
            
            self.activityIndicator.startAnimating()
            self.objectAPI.contentDetailsFunction(["permalink": permalink, "authToken": self.appd.authToken, "user_id":userId,"lang_code": (self.appd.lang)!], url: self.appd.appBaseUrl + "getContentDetails") { (succeeded: Bool, msg: String,_ data:[ContentDetails],_ rating:String,_ review:String) -> () in
                
                
                // Move to the UI thread
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    self.activityIndicator.stopAnimating()
                    if(!succeeded){
                        
                        
                        if msg == "Invalid Content"{
                            
                            self.tableView?.isHidden = true
                            
                            if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                                
                                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message: con, preferredStyle: .alert)
                                
                                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                                    self.self.dismiss(animated: false, completion:nil)
                                }))
                                self.present(alert, animated: true, completion: nil)
                            }
                            else
                            {
                                
                                
                                
                                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message:  "This content is not available to stream in your country", preferredStyle: .alert)
                                
                                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                                    self.self.dismiss(animated: false, completion:nil)
                                }))
                                self.present(alert, animated: true, completion: nil)
                            }
                            
                            
                        }
                        else{
                            
                            self.tableView?.isHidden = true
                            
                            if let con = UserDefaults.standard.string(forKey: "no_data"){
                                
                                
                                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message: con, preferredStyle: .alert)
                                
                                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                                    self.self.dismiss(animated: false, completion:nil)
                                }))
                                self.present(alert, animated: true, completion: nil)
                            }
                            else
                            {
                                
                                
                                
                                let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert"), message:  "No Data", preferredStyle: .alert)
                                
                                alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler:{ (action: UIAlertAction!) in
                                    self.self.dismiss(animated: false, completion:nil)
                                }))
                                self.present(alert, animated: true, completion: nil)
                            }
                            
                            
                        }
                    }
                    else
                    {
                        
                        self.dataAarray = data
                        self.movieName = self.dataAarray[0].name ?? ""
                        self.favourite_status = self.dataAarray[0].favourite_status
                        self.headerHeight.constant = self.myImageView.frame.height
                        
                        if self.dataAarray[0].banner != ""
                        {
                            
                            self.myImageView.kf.setImage(with: URL(string: self.dataAarray[0].banner ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { (Image, error, cache, url) in
                                self.myImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                self.myImageView.contentMode = UIView.ContentMode.scaleAspectFill
                                self.myImageView.clipsToBounds = true
                                self.myImageView.layer.masksToBounds = true
                            })
                            
                        }else{
                            self.myImageView.kf.setImage(with: URL(string: self.dataAarray[0].poster ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { (Image, error, cache, url) in
                                self.myImageView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                self.myImageView.contentMode = UIView.ContentMode.scaleAspectFill
                                self.myImageView.clipsToBounds = true
                                self.myImageView.layer.masksToBounds = true
                                
                            })
                        }
                        self.myheaderView.clipsToBounds = true
                        self.myImageView.clipsToBounds = true
                        
                        
                        self.view.layoutIfNeeded()
                        
                        self.castName = self.dataAarray[0].cast_detail
                        
                        self.titles.text = self.dataAarray[0].name
                        self.titleText = self.dataAarray[0].name ?? ""
                        self.numberOfSongs = ""//"1" + " Track"
                        let relatedContentOperation = BlockOperation{
                            self.getRelatedContent()
                        }
                        self.apiQueue.addOperation(relatedContentOperation)
                    
                        if self.dataAarray[0].content_types_id == "6"//self.content_types_id == "6"
                        {
                            let episodeDetailsOperation = BlockOperation{
                            self.episodeDetails()
                            }
                            self.apiQueue.addOperation(episodeDetailsOperation)
                            self.tableView.isHidden = true
                            
                        }
                        else
                        {
                            self.numberOfSongs = "1" + " " + UserDefaults.standard.string(forKey: "track")! 
                            self.tableView.reloadData()
                        }
                        if self.dataAarray[0].favourite_status == 1
                        {
                            self.isFavBool = true
                            self.favButton.setImage(UIImage(named:"favAdded"), for: .normal)
                        }else
                        {
                            self.isFavBool = false
                            self.favButton.setImage(UIImage(named:"favRemoved"), for: .normal)
                        }
                        if self.dataAarray[0].favourite_status == 0{
                            self.isFavBool = false
                        }
                        else{
                            self.isFavBool = true
                        }
                    }
                    
                    
                })
            }
        }

    }
    //related content fuction
    func getRelatedContent()
    {
        self.activityIndicator.startAnimating()
        
        self.objectAPI.getRelatedContent(["authToken": self.appd.authToken,"content_id": self.dataAarray[0].id, "content_stream_id" : self.dataAarray[0].movie_stream_id ,"language_code" : self.appd.lang], url: self.appd.appBaseUrl + "RelatedContent") { (succeeded: Bool, msg: String,_ data:NSMutableArray,_ data1:NSMutableArray) -> () in
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                
                // MBProgressHUD.hideAllHUDsForView(self.view, animated: true)
                self.activityIndicator.stopAnimating()
                if(!succeeded){
                    //  MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                    
                    if msg == "Invalid Content"{
                        
                        
                        let alert = UIAlertController(title: "Alert", message:  "This content is not available to stream in your country", preferredStyle: UIAlertController.Style.alert)
                        
                        alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler:{ (action: UIAlertAction!) in
                            self.self.dismiss(animated: false, completion:nil)
                        }))
                        self.present(alert, animated: true, completion: nil)
                        
                    }
                    else{
                        // self.view.makeToast(message: "There is no dietPlan", backgroundColor: UIColor.buttonColor(), messageColor: UIColor.white)
                        
                        
                        
                    }
                }
                else
                {
                    print("data = \(data)")
                    
                    
                    self.relatedcontent_array_Vod = data as! [RelatedContentBO]
                    self.relatedcontent_array_Aod = data1 as! [RelatedContentBO]
                    
                    self.tableView.reloadData()
                }
                
            })
        }
        
    }
    
    var listUrl:[String] = [String]()
    
    func AudioUserPlayListDetailFunc()
    {
        
        self.activityIndicator.startAnimating()
        self.objectAPI.AudioUserPlayListDetail(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id") ?? "","list_id":self.list_id], url: self.appd.appBaseUrl + "AudioUserPlayListDetail")
        {
            (success:Bool, msg:String,data:[listsModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //errror
                    self.playAllButton.isHidden = true
                    
                }else
                {
                    self.listsModelArray = data
                    
                    
                    for index:Int in 0 ..< self.listsModelArray.count
                    {
                        self.listUrl.append(self.listsModelArray[index].url)
                    }
                    
                    self.listsModelArrayData = true
                    if data.count == 0
                    {
                        self.view.makeToast(message: (UserDefaults.standard.string(forKey: "no_data") ?? "No Data"), backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    
    func episodeDetails()
    {
        if Reachability.isConnectedToNetwork() == true{
            
            self.activityIndicator.startAnimating()
            self.objectAPI.getListEpisode(["series_number":self.series_number,"permalink": self.dataAarray[0].permalink ?? "", "authToken": self.appd.authToken,"offset": "", "limit": "","lang_code": "en"], url: self.appd.appBaseUrl + "episodeDetails") { (succeeded: Bool, msg: String,_ data:[EpisodeDetails],itemC:Int) ->() in
//            self.episodeDetailsAPI(["authToken":self.appd.authToken,"permalink":self.dataAarray[0].permalink ?? ""], url: self.appd.appBaseUrl + "episodeDetails") //self.permalink
            
                //(success:Bool, msg:String) ->() in
                
                 DispatchQueue.main.async(execute: { () -> Void in
                    
                    self.activityIndicator.stopAnimating()
                    
                    if (!succeeded)
                    {
                        /*if let con = UserDefaults.standard.string(forKey: "required_data_not_found")
                         {
                         var alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: con, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                         alert.show()
                         
                         }else{
                         var alert = UIAlertView(title: "Alert!", message: msg, delegate: self, cancelButtonTitle: "Ok")
                         alert.show()
                         }*/
                        
                    }else
                    {
                        self.episodeDetailsArray = data
                        self.titleText = self.episodeName
                        if self.item_count == "0"
                        {
                            self.numberOfSongs = self.item_count + " " +  UserDefaults.standard.string(forKey: "track")!
                        }else{
                            self.numberOfSongs = self.item_count + " " + UserDefaults.standard.string(forKey: "track")!
                        }
                        self.tableView.reloadData()
                        self.tableView.isHidden = false
                    }
                })
            }
        }
        else
        {
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                let alert = UIAlertView(title: con, message: UserDefaults.standard.string(forKey: "no_internet_connection"), delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                alert.show()
                
            }else{
                let alert = UIAlertView(title: "Alert!", message: "No internet connection.Please try again.", delegate: self, cancelButtonTitle: "Ok")
                alert.show()
            }
        }
    }
    var cast:[String] = [String]()
    
 /*   func episodeDetailsAPI(_ pa:Dictionary<String,String>,url:String, postCompleted:@escaping (_ success:Bool, _ msg:String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        var session = URLSession.shared
        var error:NSError!
        
        request.setValue(pa["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(pa["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose") ?? "en", forHTTPHeaderField: "lang_code")
        request.setValue(self.appd.country, forHTTPHeaderField: "country")
        
        var task = session.dataTask(with: request, completionHandler: {data, responds, error -> Void in
            
            var json:NSDictionary!
            guard let data = data else {
                
                postCompleted(false, "Error")
                return
            }
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            }catch
            {
                //error
            }
            
            var code = json["code"] as! Int
            
            if code == 200
            {
                var name:String = ""
                var permalink:String = ""
                var item_count:String = ""
                
                self.episodeName = json["name"] as? String ?? ""
                self.item_count = json["item_count"] as? String ?? ""
                self.muvi_uniq_id = json["muvi_uniq_id"] as? String ?? ""
                
                var episode:NSArray = json["episode"] as? NSArray ?? NSArray()
                
                //                var cast:NSArray = json["cast"] as! NSArray
                //
                //                for index:Int in 0 ..< cast.count
                //                {
                //                    var castIndex:String = cast[index] as! String
                //
                //                    self.cast.append(castIndex)
                //                }
                self.episodeDetailsArray.removeAll()
                for index:Int in 0 ..< episode.count
                {
                    var dict:NSDictionary = episode[index] as! NSDictionary
                    
                    var movie_stream_uniq_id:String = ""
                    var movie_id: String = ""
                    var episode_title:String = ""
                    var series_number:String = ""
                    var episode_date:String = ""
                    var episode_story:String = ""
                    var poster_url:String = ""
                    var video_duration:String = ""
                    var movie_stream_id: String = ""
                    
                    
                    if let con = dict["movie_stream_uniq_id"] as? String
                    {
                        movie_stream_uniq_id = con
                    }else
                    {
                        movie_stream_uniq_id = ""
                    }
                    
                    if let con = dict["id"] as? String
                    {
                        movie_stream_id = con
                    }
                    else
                    {
                        movie_stream_id = ""
                    }
                    
                    if let con = dict["episode_title"] as? String
                    {
                        episode_title = con
                    }else
                    {
                        episode_title = ""
                    }
                    if let con = dict["series_number"] as? String
                    {
                        series_number = con
                    }else
                    {
                        series_number = ""
                    }
                    if let con = dict["episode_date"] as? String
                    {
                        episode_date = con
                    }else
                    {
                        episode_date = ""
                    }
                    if let con = dict["episode_story"] as? String
                    {
                        episode_story = con
                    }else
                    {
                        episode_story = ""
                    }
                    if let con = dict["poster_url"] as? String
                    {
                        poster_url = con
                    }else
                    {
                        poster_url = ""
                    }
                    if let con = dict["video_duration"] as? String
                    {
                        video_duration = con
                    }else
                    {
                        video_duration = ""
                    }
                    
                    let episodeDetailsArray:EpisodeDetailsModel = EpisodeDetailsModel(movie_stream_uniq_id: movie_stream_uniq_id, episode_title: episode_title, series_number: series_number, episode_date: episode_date, episode_story: episode_story, poster_url: poster_url,video_duration:video_duration, movie_stream_id: movie_stream_id)
                    
                    self.episodeDetailsArray.append(episodeDetailsArray)
                    
                }
                
                postCompleted(true, json["msg"] as! String)
            }
            else
            {
                postCompleted(false, json["msg"] as! String)
            }
            
        })
        task.resume()
    }*/
    
    
    // MARK: - Table view data source
    
    func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 5
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        if section == 0{
            return self.dataAarray.count > 0 ? 1 : (self.listsModelArray.count > 0 ? 1 : 0)
        }else if section == 1{
            return 1
        }
        else if section == 3{
            return 1
        }else if section == 4{
            return 1
        }
        else{
            if self.dataAarray.count > 0
            {
                if self.dataAarray[0].content_types_id == "6"
                {
                    return self.episodeDetailsArray.count
                }
                else if self.dataAarray[0].content_types_id == "5"
                {
                    return self.dataAarray.count
                }
            }
            else
            {
                return self.listsModelArray.count
            }
            return 0
        }
        
        
    }
    func randomString(length: Int) -> String {
        
        let letters : NSString = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let len = UInt32(letters.length)
        
        var randomString = ""
        
        for _ in 0 ..< length {
            let rand = arc4random_uniform(len)
            var nextChar = letters.character(at: Int(rand))
            randomString += NSString(characters: &nextChar, length: 1) as String
        }
        
        return randomString
    }
    //when clicked on download b utton thewn below func called
    /// handleTap : function when clicked on download button
    /// - Parameter _sender: Allows UITapGestureRecognizer
    /// - Returns: Void
    
    
    @objc func downloadContentVideo(_ sender: UITapGestureRecognizer)  {
        print(sender.view?.tag)
        let defaults = UserDefaults.standard
        
        let index = sender.view?.tag
        
        self.selectedIndex = sender.view?.tag ?? 0
        if self.dataAarray.count > 0{
        if self.dataAarray[0].content_types_id == "5"{
        self.movie_stream_id = self.dataAarray[0].movie_stream_uniq_id
        }else{
           self.movie_stream_id = self.episodeDetailsArray[index ?? 0].movie_stream_uniq_id
        }
        }else{
             self.movie_stream_id = self.episodeDetailsArray[index ?? 0].movie_stream_uniq_id
        }
        self.downloadButton = sender.view as! ACPDownloadView
        self.downloadButton.tag = sender.view?.tag ?? 0
        self.isDownloadClicked = true
        if self.isInternetAvailable{
            
            
            if let name = defaults.string(forKey: "Keylogin"){
                
                if UserDefaults.standard.bool(forKey: "download_only_wifi") {
                    if self.currentConnectivityType == ConnectivityType.wifi {
                        self.afterCheckWifiDownload(index: index ?? 0)
                    }
                    else{
                        let alertController = UIAlertController(title: "Alert", message: "Wifi not available", preferredStyle: .alert)
                        
                        // Create the actions
                        let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                            UIAlertAction in
                            NSLog("OK Pressed")
                            // self.dismiss(animated: true, completion: nil)
                        }
                        
                        
                        // Add the actions
                        alertController.addAction(okAction)
                        
                        
                        // Present the controller
                        self.present(alertController, animated: true, completion: nil)
                    }
                }
                else{
                    
                    self.afterCheckWifiDownload(index: index ?? 0)
                }
                
                
            }
            else{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                destination.content_types_id = self.dataAarray[0].content_types_id
                destination.permalink = self.dataAarray[0].permalink
                destination.mainPageComing = "no"
                destination.mainPageComing = "epsisodeDetailsview"
                destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
                destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
                destination.isPPV = self.dataAarray[0].isPPV
                destination.isADV = self.dataAarray[0].isADV
                destination.freecontent = self.dataAarray[0].freecontent
                destination.name = self.dataAarray[0].name
                destination.genre = self.dataAarray[0].genre
                destination.duration = self.dataAarray[0].video_duration
                destination.story = self.dataAarray[0].story
                destination.date = self.dataAarray[0].release_date
//                destination.rating = self.rating
//                destination.review = self.reviews
//                print("Sujit:-\(self.showrating)")
//                destination.showrating = self.showrating
                
                destination.season_id = "0"
                
                let navigationController = UINavigationController(rootViewController: destination)
                present(navigationController, animated: false, completion: nil)
                
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            //self.activityIndicator.stopAnimating()
        }
        
    }
    
    func afterCheckWifiDownload(index: Int){
        
        
        self.downloadButton.tag = index ?? 0
        
        self.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
        self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id ?? ""
       // self.streamUnique = self.episodeDetailsArray[0].muvi_uniq_id
        
       
        if self.dataAarray [0].content_types_id == "6"{
       // self.permalink = self.episodeDetailsArray[index ?? 0].permalink!
        self.permalink = ""
         self.movie_stream_id = self.episodeDetailsArray[index ?? 0].movie_stream_uniq_id
        self.poster = self.episodeDetailsArray[index ?? 0].poster_url ?? ""
        self.story = self.episodeDetailsArray[index ?? 0].episode_story ?? ""
        self.videoDurations = self.episodeDetailsArray[index ?? 0].video_duration ?? ""
        self.name = self.episodeDetailsArray[index ?? 0].episode_title ?? ""
        self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id ?? ""
        self.appd.stream_uniq_id = self.episodeDetailsArray[index ?? 0].movie_stream_uniq_id
//       // self.movieUrls = self.episodeDetailsArray[index ?? 0].video_url ?? ""
//        let request:NSMutableURLRequest = NSMutableURLRequest(url: NSURL(string: self.movieUrls)! as URL)
//            request.httpMethod = "HEAD"
//
//            var connection : NSURLConnection = NSURLConnection(request: request as URLRequest, delegate: self)!
        }else{
            self.permalink = ""
            self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
            self.movie_stream_id = self.dataAarray[0].movie_stream_uniq_id
            self.poster = self.dataAarray[index ?? 0].poster ?? ""
            self.story = self.dataAarray[index ?? 0].story!
            self.videoDurations = self.dataAarray[index ?? 0].video_duration!
            self.name = self.dataAarray[index ?? 0].name ?? ""
            let request:NSMutableURLRequest = NSMutableURLRequest(url: NSURL(string:  self.dataAarray[index ?? 0].movieUrl ?? "")! as URL)
            request.httpMethod = "HEAD"
            
            var connection : NSURLConnection = NSURLConnection(request: request as URLRequest, delegate: self)!
        }
        
       
        
        print("Muvi_stream_unique_ID\(self.movie_stream_id)")
        
        
        var status = ""
        print("sanatnu coonection state")
        print(self.currentConnectivityType)
        var con = 0
        var pv = false
        var av = false
        if self.episodeDetailsArray.count > 0{
         con = self.episodeDetailsArray[index ?? 0].is_free ?? 0 //self.dataAarray[0].freecontent
         pv = self.episodeDetailsArray[index ?? 0].is_ppv
         av = self.episodeDetailsArray[index ?? 0].is_adv
        }
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE movieStreamUniqID = ?"
            
            if self.dataAarray[0].content_types_id == "5"{
            
            let rs = try database?.executeQuery(query, values: [self.dataAarray[index ?? 0].movie_stream_uniq_id])
                while (rs?.next())! {
                    print("Current Status: \(rs?.string(forColumn: "currentStatus"))")
                    status = rs?.string(forColumn: "currentStatus") ?? ""
                }
            }else{
                let rs = try database?.executeQuery(query, values: [self.episodeDetailsArray[index ?? 0].movie_stream_uniq_id])
                while (rs?.next())! {
                    print("Current Status: \(rs?.string(forColumn: "currentStatus"))")
                    status = rs?.string(forColumn: "currentStatus") ?? ""
                }
            }
          
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        database?.close()
        
        if status == "Running" || status == "Pause" {
            
            self.requestForCancelDownload(index: index ?? 0,status: status)
            
        }
        
        else{

            if con == 1
            {
               self.getVideoDetails(0, index)
                return
            }
            if (con == 0 && pv == false && av == false){

                self.isContentAuthorized()

                self.activityIndicator.startAnimating()
                return

            }
            if(pv == true || av == true){

               self.isContentAuthorized()
                return
            }
        }
        
    }
    func requestForCancelDownload(index: Int, status: String){
        // Create the alert controller
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        var yes:String = "Yes"
        var no:String = "No"
        var cancel:String = "Cancel Download"
        var msg:String = "Do you want to cancel the download?"
        if let con = UserDefaults.standard.string(forKey:"yes")
        {
            yes = con
        }
        if let con = UserDefaults.standard.string(forKey:"no")
        {
            no = con
        }
        if let con = UserDefaults.standard.string(forKey:"download_cancelled")
        {
            cancel = con
        }
        if let con = UserDefaults.standard.string(forKey:"want_download_cancel")
        {
            msg = con
        }
        let alertController = UIAlertController(title: cancel, message: msg, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: yes, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            //cancel the video
            
            //            self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
            
            if status == "Running"{
                self.downloadManager.cancelTaskAtIndex(self.download_index)
                
                UserDefaults.standard.removeObject(forKey: "selfmovieName")
            }
            
            self.refreshCellForIndex(progress: 0.0, index: index, status: "cancel")
            self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
            if (self.updateTimer) != nil{
                self.updateTimer.invalidate()
            }
            
            if !(database?.open())! {
                print("Unable to open database")
                
            }
            do {
                //movieStreamUniqID = ?
                var querydelet = "delete from CurrentDownloadDetails where movieStreamUniqID = ?"
                if self.dataAarray[0].content_types_id == "6"{
               
                
                try database?.executeUpdate(querydelet, values: [self.episodeDetailsArray[index ?? 0].movie_stream_uniq_id])
                }else{
                     try database?.executeUpdate(querydelet, values: [self.dataAarray[index ?? 0].movie_stream_uniq_id])
                }
                
            }
            catch let error as NSError {
                print("failed: \(error.localizedDescription)")
            }
            //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
            
            database?.close()
            
            self.checkPauseStatusInDB()
            
            
        }
        let cancelAction = UIAlertAction(title: no, style: UIAlertAction.Style.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
        }
        
        // Add the actions
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell? = nil
        if indexPath.section == 0{
            let cell = tableView.dequeueReusableCell(withIdentifier: "HeaderAudioCell", for: indexPath) as! HeaderAudioCell
            var bannerImageUrl = ""
            if self.listsModelArray.count > 0{
                bannerImageUrl = self.listsModelArray[0].poster
            }
            else if self.dataAarray.count > 0{
                bannerImageUrl = (self.dataAarray[0].banner != "") ? (self.dataAarray[0].banner ?? "") : (self.dataAarray[0].poster ?? "")
            }
            cell.headerImage.kf.setImage(with: URL(string: bannerImageUrl), placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, cache, url) in
                cell.headerImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                cell.headerImage.contentMode = UIView.ContentMode.scaleAspectFill
                cell.headerImage.clipsToBounds = true
                let gradientLayer = CAGradientLayer()
                gradientLayer.frame = cell.bounds
                gradientLayer.colors = [UIColor.clear.cgColor, UIColor.appbackgroundColor().cgColor]
               cell.layer.addSublayer(gradientLayer)
                let bottomViewFrame = CGRect(x: 0, y: cell.contentView.frame.height - 75, width: cell.contentView.frame.width, height: 75)
                cell.bottomView.frame = bottomViewFrame
                cell.layer.addSublayer(cell.bottomView.layer)
                cell.layoutIfNeeded()
            }
            cell.titleText.text = self.titleText
            cell.favoriteButton.tintColor = UIColor.buttonColor()
             cell.favoriteButton.setFATitleColor(color: UIColor.buttonColor())
           // cell.favoriteButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            cell.favoriteButton.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
            if self.myPlayListvalueChecked == "true"
            {
                cell.favoriteButton.isHidden = true
            }else
            {
                
                if UserDefaults.standard.string(forKey: "isFavEnable") == "1"
                {
                    cell.favoriteButton.isHidden = false
                }
                else
                {
                    cell.favoriteButton.isHidden = true
                }
            }
            if self.isFavBool == false{
                cell.favoriteButton.setFAIcon(icon: .FAHeartO, iconSize: 30, forState: .normal)
               // setImage(UIImage(named:"favRemoved"), for: .normal)
            }
            else{
                cell.favoriteButton.setFAIcon(icon: .FAHeart, iconSize: 30, forState: .normal)
                //setImage(UIImage(named:"favAdded"), for: .normal)
            }
            cell.numberOfSongs.text = self.numberOfSongs
            
            cell.favoriteButton.addTarget(self, action: #selector(self.addToFavButtonFunc(_:)), for: .touchUpInside)
            if self.episodeDetailsArray.count > 1{
              cell.playAllButton.isHidden = false
            }else{
              cell.playAllButton.isHidden = true
            }
            cell.playAllButton.setTitleColor(UIColor.whiteTitleColor(), for: .normal)
            cell.playAllButton.setTitle(UserDefaults.standard.string(forKey: "play_all")?.uppercased(), for: .normal)//"Play All".uppercased()
            cell.playAllButton.backgroundColor = UIColor.buttonColor()
            cell.playAllButton.layer.cornerRadius = self.appd.cornerRadius
            cell.playAllButton.clipsToBounds = true
            cell.playAllButton.addTarget(self, action: #selector(self.playAllFunc(_:)), for: .touchUpInside)
            return cell
        }else if indexPath.section == 1{
           
            
                let cell = tableView.dequeueReusableCell(withIdentifier: "TableViewCellDetailsAudio", for: indexPath) as! TableViewCellDetailsAudio

                let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                print(targetName)

                cell.castandcrew.accessibilityIdentifier = "cast_crew"
                //cell.reviewBtn.accessibilityIdentifier = "review"
                cell.cosmosViewPart.accessibilityIdentifier = "rating"

                if(targetName == "Yodha"){
                    // Set image for the filled star
                    cell.cosmosViewPart.settings.filledImage = UIImage(named: "heartfilled")

                    // Set image for the empty star
                    cell.cosmosViewPart.settings.emptyImage = UIImage(named: "heartempty")
                }

                //cell.marginConstraint.constant = 0
                self.castConstant = cell.marginConstraint

                if self.dataAarray.count > 0
                {
                    var gen:String = self.dataAarray[0].genre!

                    if gen == "null"
                    {
                        gen = ""
                    }



                    cell.label.font = UIFont.lblNormal()
                    print("cast Detail\(dataAarray[0].story, cell.label.text)")

                    var view_less = "View less"
                    if let con = UserDefaults.standard.string(forKey: "view_less") {
                        view_less = con
                    }



                    if dataAarray[0].cast_detail.count > 0{
                        cell.castandcrew.isHidden = false
                        if let con = UserDefaults.standard.string(forKey: "cast_crew_button_title"){
                            cell.castandcrew.setTitle(con, for: .normal)
                            cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                            cell.castandcrew.titleLabel?.font = UIFont.genereLabel()

                        }else{
                            cell.castandcrew.setTitle("Cast and Crew", for: .normal)
                            cell.castandcrew.setTitleColor(UIColor.linkcolor(), for: .normal)
                            cell.castandcrew.titleLabel?.font = UIFont.genereLabel()

                        }
                        cell.castandcrew.removeTarget(nil, action: nil, for: .allEvents)
                        cell.castandcrew.addTarget(self, action: #selector(DetailsPage.buttonClicked), for: .touchUpInside)

                    }
                    else{
                        cell.castandcrew.isHidden = true
                        //cell.marginConstraint.constant = 0
                        cell.marginConstraint.constant = 5
                        //
                        //  cell.addReviewMarginConstraint.constant = 5
                    }



                //added by dipya for target
                // let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                print(targetName)

                if(targetName == "plusNet") || (targetName == "Monetiser") || (targetName == "Lumiere") || (targetName == "Matas") || (targetName == "Yesflix") || (targetName == "Coolshop")
                {

                    cell.cosmosViewPart.isHidden = true
                    // cell.reviewBtn.isHidden = true
                    cell.ratingInvisibleConstraint.constant = 10

                    //cell.marginConstraint.constant = 30
                }

                else{

                    let tap = UITapGestureRecognizer(target: self, action: #selector(self.buttonForReview))
                    tap.numberOfTapsRequired = 1
                    cell.cosmosViewPart.isUserInteractionEnabled = true
                    cell.cosmosViewPart.addGestureRecognizer(tap)

                    let defaults = UserDefaults.standard
                    if defaults.string(forKey: "isRatingEnable") == "0"{

                        cell.cosmosViewPart.isHidden = true
                        // cell.reviewBtn.isHidden = true
                        cell.ratingInvisibleConstraint.constant = 33
                    }
                    else if self.content_types_id == "3"{

                        cell.cosmosViewPart.isHidden = true
                        //  cell.reviewBtn.isHidden = true
                        // cell.ratingInvisibleConstraint.constant = 10
                    }

                    else
                    {
                        cell.cosmosViewPart.isHidden = false
//                        if self.isPlayHeight == false{
//                            cell.cosmosViewPart.isHidden = false
//                        }
//                        print("Rating Show in Else:-\(self.showrating)")
//                        print("Rating value in Else:-\(self.rating)")
//
//
//                        //for average rating
//
//                        if let c = self.rating{
//                            if self.rating != "" {
//                                let rating: Double = Double(self.rating!)!
//                                cell.cosmosViewPart.rating = rating
//                            }
//                            else {
//                                let rating: Double = Double(0.0)
//                                cell.cosmosViewPart.rating = rating
//                            }
//                        }
//
//                        //review button
//                        var review:String = ""
//
//                        if (self.showrating) != nil{
//                            if self.showrating == 0 {
//                                if let con = UserDefaults.standard.string(forKey: "reviews")
//                                {
//                                    review = String(con + "(" + self.reviews + ")")
//                                }else{
//                                    review = String("Reviews" + "(" + self.reviews + ")")
//                                }
//                            }
//                            else
//                            {
//                                if let con = UserDefaults.standard.string(forKey: "add_a_review")
//                                {
//                                    review = con
//                                }else{
//                                    review = String("Add a Review")
//                                }
//                            }
//                        }
//                        else
//                        {
//                            if let con = UserDefaults.standard.string(forKey: "add_a_review")
//                            {
//                                review = con
//                            }else{
//                                review = String("Add a Review")
//                            }
//                        }
//                        // cell.reviewBtn.isHidden = true
//                        //  cell.reviewBtn.setTitle(review, for: .normal)
//                        //  cell.reviewBtn.removeTarget(nil, action: nil, for: .allEvents)
//                        // cell.reviewBtn.addTarget(self, action: #selector(buttonForReview), for: .touchUpInside)
//                    }

                }

//               self.downloadButton = cell.downloadButton
//                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.downloadContentVideo(_:)))
//                cell.downloadButton.addGestureRecognizer(tapGesture)
//                cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
//                cell.downloadButton.isHidden = true
//                // self.movie_stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
//
//                if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
//
//                    cell.downloadButton.isHidden = true
//                }
//               else{
//
//                    }
               
                return cell
                }

        }
            return cell
        }
        else if indexPath.section == 2{
            let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell
            self.movieUrls = self.dataAarray[0].movieUrl ?? ""
            
            cell.downloadButton.tag = indexPath.row
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.downloadContentVideo(_:)))
            cell.downloadButton.addGestureRecognizer(tapGesture)
            cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
            cell.downloadButton.isHidden = false
           
            cell.selectionStyle = .none
            if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
                
                cell.downloadButton.isHidden = true
            }

            if self.dataAarray.count > 0
            {
                if UserDefaults.standard.string(forKey: "isPlayList") == "0" && UserDefaults.standard.integer(forKey: "isQueue") == 0
                {
                    cell.optionButton.isHidden = true
                }
                if self.dataAarray[0].content_types_id == "5"
                {
                if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1" && UserDefaults.standard.string(forKey: "isLoginAvail") == "1" {
//                    if self.dataAarray[0].download_status == 1
//                    {
                      self.movie_stream_id = self.dataAarray[0].movie_stream_uniq_id
                       cell.downloadButton.isHidden = false
                    
                        if self.checkIfFileExistInOffline()
                        {
                            cell.downloadButton.isHidden = true
                        }
                        else{
                            cell.downloadButton.isHidden = false
                            var downStatus = self.checkDownloadStatusFromDB(streamID: self.movie_stream_id ?? "").runningStatus
                            
                            if downStatus == "Running"{
                                
                                var progress = self.checkDownloadStatusFromDB(streamID: self.movie_stream_id).currentProgress
                                
                                cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                                cell.downloadButton.setProgress(progress, animated: true)
                            }
                                
                            else if downStatus == "FINISH"{
                                cell.downloadButton.isHidden = true
                            }
                                
                            else if downStatus == "Pause"{
                                var progress = self.checkDownloadStatusFromDB(streamID: self.movie_stream_id).currentProgress
                                
                                cell.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                                cell.downloadButton.setProgress(0.0, animated: true)
                            }
                            
                            
                        }
                    //}
                    cell.songName.text = self.dataAarray[0].name
                    cell.ganre.text = self.castName.joined(separator: ",")
                    cell.optionButton.addTarget(self, action: #selector(EpsisodeDetailsViewController.optionFunc(_:)), for: .touchUpInside)
                    
                    if self.dataAarray[0].banner != ""
                    {
                        cell.images.loadImage(urlString: self.dataAarray[0].banner ?? "", placeholderImage: UIImage()) {
                            success, error in
                            
                            cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                            cell.images.clipsToBounds = true
                        }
                        
                    }
                    else
                    {
                        cell.images.loadImage(urlString: self.dataAarray[0].poster ?? "", placeholderImage: UIImage()) {
                            success, error in
                            
                            cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                            cell.images.clipsToBounds = true
                        }
                        
                    }
                }else{
                        cell.downloadButton.isHidden = true
                    }
                }
                else if self.dataAarray[0].content_types_id == "6"
                {
                    if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1" && UserDefaults.standard.string(forKey: "isLoginAvail") == "1" {
//                        if self.episodeDetailsArray[indexPath.row].download_status == 1
//                        {
                            if self.checkIfFileExistInOffline_Multipart(index: indexPath.row)
                            {
                                cell.downloadButton.isHidden = true
                            }
                            else{
                                cell.downloadButton.isHidden = false
                                var downStatus = ""
                                if self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus == "Running"{
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus)
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).currentProgress)
                                    var progress = self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).currentProgress
                                    downStatus = self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus
                                    // self.refreshCellForIndex(progress: progress, index: indexPath.row)
                                    cell.updateCellForRowAtIndexPath(indexPath, progress: progress,status: downStatus)
                                }
                                else if self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus == "FINISH"{
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus)
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).currentProgress)
                                    var progress = self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).currentProgress
                                    downStatus = self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus
                                    //self.refreshCellForIndex(progress: progress, index: indexPath.row)
                                    cell.updateCellForRowAtIndexPath(indexPath, progress: progress,status: downStatus)
                                }
                                else if self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus == "Pause"{
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus)
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).currentProgress)
                                    var progress = self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).currentProgress
                                    //self.refreshCellForIndex(progress: progress, index: indexPath.row)
                                    downStatus = self.checkDownloadStatusFromDB_Multipart(index: indexPath.row).runningStatus
                                    cell.updateCellForRowAtIndexPath(indexPath, progress: progress,status: downStatus)
                                }
                                else{
                                    print(self.checkDownloadStatusFromDB_Multipart(index: indexPath.row))
                                }
                                
                                // self.checkForDownload()
                            }
                       // }
                        
                    }
                    cell.songName.text = self.episodeDetailsArray[indexPath.row].episode_title
                    cell.ganre.text = self.castName.joined(separator: ",")
                    
                    cell.optionButton.addTarget(self, action: "optionFunc:", for: .touchUpInside)
                    
                    cell.images.loadImage(urlString: self.episodeDetailsArray[indexPath.row].poster_url ?? "", placeholderImage: UIImage()) {
                        success, error in
                        
                        cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleAspectFit
                        cell.images.clipsToBounds = true
                    }
                    
                    
                    /*cell.images.loadImage(urlString: self.episodeDetailsArray[indexPath.row].poster_url, placeholderImage: UIImage()) {
                     success, error in
                     
                     cell.images.autoresizingMask = [UIViewAutoresizing.flexibleBottomMargin, UIViewAutoresizing.flexibleHeight, UIViewAutoresizing.flexibleRightMargin, UIViewAutoresizing.flexibleLeftMargin, UIViewAutoresizing.flexibleTopMargin, UIViewAutoresizing.flexibleWidth]
                     cell.images.contentMode = UIViewContentMode.scaleToFill//scaleAspectFit
                     cell.images.clipsToBounds = true
                     }*/
                    
                    
                }
                
                //            if self.isFavBool == true
                //            {
                //                self.favButton.setImage(UIImage(named:"favAdded"), for: .normal)
                //            }
                //            else
                //            {
                //                self.favButton.setImage(UIImage(named:"favRemoved"), for: .normal)
                //            }
            }
            else
            {
                cell.optionButton.isHidden = true
                cell.songName.text = self.listsModelArray[indexPath.row].title
                cell.ganre.text = self.listsModelArray[indexPath.row].cast
                
                cell.images.loadImage(urlString: self.listsModelArray[indexPath.row].poster, placeholderImage: UIImage()) {
                    success, error in
                    
                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                    cell.images.clipsToBounds = true
                }
                
                self.myImageView.loadImage(urlString: self.listsModelArray[0].poster, placeholderImage: UIImage()) {
                    success, error in
                    
                    cell.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    cell.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleToFill//scaleAspectFit
                    cell.images.clipsToBounds = true
                }
                
            }
            
            return cell
        }
        else if indexPath.section == 3{
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell", for: indexPath) as! FooterCell
            var nibName = UINib(nibName: "FourthCell", bundle:nil)
            
            cell.myCollectionView.register(nibName, forCellWithReuseIdentifier: "FourthCell")
            cell.myCollectionView.tag = 100
            
            cell.myCollectionView.dataSource = self
            cell.myCollectionView.delegate = self
            cell.myCollectionView.reloadData()
            return cell
        }
        else if indexPath.section == 4{
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell", for: indexPath) as! FooterCell
            var nibName = UINib(nibName: "FourthCell", bundle:nil)
            
            cell.myCollectionView.register(nibName, forCellWithReuseIdentifier: "FourthCell")
            cell.myCollectionView.tag = 101
            
            cell.myCollectionView.dataSource = self
            cell.myCollectionView.delegate = self
            cell.myCollectionView.reloadData()
            return cell
        }
        return cell!
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 50))
        headerView.addSubview(headerLabel)
        headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  nil, topConstant: 0, leftConstant: 4, bottomConstant: 5, rightConstant: 0, widthConstant: 0, heightConstant: 0)
        headerLabel.textColor = UIColor.textColor()
        headerLabel.font = UIFont.lblHeader().withSize(17)
        if section == 3 && relatedcontent_array_Vod.count > 0
        {
            headerLabel.text = "RELATED MOVIES"
        }
        else if section == 4 && relatedcontent_array_Aod.count > 0
        {
            headerLabel.text = "RELATED AUDIOS"
        }
        return headerView
    }
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        var width:CGFloat!
        var height:CGFloat!
        if self.isPotrait{
            width = 120
            height = 164
        }
        else{
            width = 164
            height = 100.5
        }
     
        return CGSize(width: width, height: height);
        
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView.tag == 100{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            if relatedcontent_array_Vod[indexPath.item].content_types_id != "3"{
                var destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as? DetailsPage
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].c_permalink
                var navbar = ActionBarNavController(rootViewController: destination!)
                
                self.present(navbar, animated: false, completion: nil)
            }else if relatedcontent_array_Vod[indexPath.item].content_types_id == "3"{
                var destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
                destination?.permalink = self.relatedcontent_array_Vod[indexPath.item].c_permalink
                var navbar = ActionBarNavController(rootViewController: destination!)
                
                self.present(navbar, animated: false, completion: nil)
            }
        }else if collectionView.tag == 101{
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            
            // destination.myPlayListvalueChecked = "true"
            destination.list_id = ""//self.allPlayList[indexPath.row].list_id
            
            destination.permalink = self.relatedcontent_array_Aod[indexPath.item].c_permalink ?? ""
            destination.content_types_id = ""
            
            destination.posterurl = ""//self.posterUrl
            
            destination.episodePosterUrl = ""//self.allPlayList[indexPath.row].playlist_poster
            
            destination.name = self.name
            destination.genre = ""//self.genre
            
            
            let navBar = ActionBarNavController(rootViewController: destination)
            
            self.present(navBar, animated: false, completion: nil)
        }
    }
    
    //review button
    @objc func buttonForReview()
    {
//        let defa = UserDefaults.standard
//        defa.setValue("true", forKey: "casrTrue")
//        defa.synchronize()
//
//        //review button
//        //        let defaults = UserDefaults.standard
//        //        if let name = defaults.string(forKey: "Keylogin"){
//
//        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
//
//        let destination = storyBoard.instantiateViewController(withIdentifier: "ReviewsViewController") as? ReviewsViewController
//
//        destination?.id = self.id
//        print("Dipya's:-\(self.id)")
//
//        print("Dipya Showing Rating:-\(self.showrating)")
//        destination?.showrating = self.showrating
//
//        let navigationController = UINavigationController(rootViewController: destination!)
//        present(navigationController, animated: false, completion: nil)
        
    }
    func checkDownloadStatusFromDB_Multipart(index: Int) ->(runningStatus: String, currentProgress: Float){
        var status = ""
        var currentDownloadProgress = ""
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE movieStreamUniqID = ?"
            
            
            let rs = try database?.executeQuery(query, values: [self.episodeDetailsArray[index].movie_stream_uniq_id])
            
            while (rs?.next())! {
                print("Current Status: \(rs?.string(forColumn: "currentStatus"))")
                status = rs?.string(forColumn: "currentStatus") ?? ""
                currentDownloadProgress = rs?.string(forColumn: "downloadProgress") ?? ""
                // self.movie_stream_uniq_id = (rs?.string(forColumn: "movieStreamUniqID"))!//
            }
            
            
            
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        database?.close()
        print("cell download Status:\(status)")
        //return status
        return ( status, Float(currentDownloadProgress) ?? 0.0)
        
    }
    ///

    // Checking wheather file exsist in offline
    func checkIfFileExistInOffline_Multipart(index: Int) -> Bool
    {
        self.movie_stream_id = self.episodeDetailsArray[index].movie_stream_uniq_id
        if let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path {
            print(documentsPath)
        }
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
        }
        
        do {
            
            
            let query = "SELECT * FROM ShowDetails WHERE user_id = ?"
            
            var id:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                id = con
            }
            
            let rs = try database?.executeQuery(query, values: [id])
            
            // let rs = try database?.executeQuery("select * from ShowDetails WHERE user_id = ?", values: nil)
            
            while (rs?.next())! {
                let movieurls = rs?.string(forColumn: "unique_id")
                if (movieurls == self.movie_stream_id)
                {
                    return true
                }
                
            }
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        database?.close()
        return false
        
        
        
    }
    
    // Checking wheather file exsist in offline
    func checkIfFileExistInOffline() -> Bool
    {
                if let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path {
            print(documentsPath)
        }
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
        }
        
        do {
            
            
            let query = "SELECT * FROM ShowDetails WHERE user_id = ?"
            
            var id:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                id = con
            }
            
            let rs = try database?.executeQuery(query, values: [id])
            
            // let rs = try database?.executeQuery("select * from ShowDetails WHERE user_id = ?", values: nil)
            
            while (rs?.next())! {
                let movieurls = rs?.string(forColumn: "unique_id")
                print("sujit url:-\(movieurls)")
                if (movieurls == self.movie_stream_id)
                {
                    return true
                }
                
            }
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        database?.close()
        return false
        
        
       
    }
    
    func checkDownloadStatusFromDB(streamID: String) ->(runningStatus: String, currentProgress: Float){
        var status = ""
        var currentDownloadProgress = ""
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE movieStreamUniqID = ?"
            
            
            let rs = try database?.executeQuery(query, values: [streamID])
            
            while (rs?.next())! {
                print("Current Status: \(rs?.string(forColumn: "currentStatus"))")
                status = rs?.string(forColumn: "currentStatus") ?? ""
                currentDownloadProgress = rs?.string(forColumn: "downloadProgress") ?? ""
                // self.movie_stream_uniq_id = (rs?.string(forColumn: "movieStreamUniqID"))!//
            }
            
            
            
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        database?.close()
        print("cell download Status:\(status)")
        //return status
        return ( status, Float(currentDownloadProgress) ?? 0.0)
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath.section{
        case 0:
            
            return self.tableView.frame.height * 0.7
        case 1:
            return 0
        case 2:
            return (UIDevice.current.userInterfaceIdiom == .pad) ? 80 : 60
        case 3:
            return 150
        case 4:
           return 150
        default:
            return 0
            
        }
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 3 || section == 4{
            return 50.0
        }
        return 0.0
        
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 100{
            return relatedcontent_array_Vod.count
            
        }else if collectionView.tag == 101{
            return relatedcontent_array_Aod.count
        }
        return 0
        
    }
    var selectedIndexPath:Int! = 0
    var addIndex:Int = 0
    @objc func callAddToQueueEpisodeDetailsSingleVCFunc(_ notification:NSNotification)
    {
        let indexPath:Int = notification.object as? Int ?? 0
        let def = UserDefaults.standard
        def.setValue("false", forKey: "comingNow")
        def.synchronize()
        if self.dataAarray.count > 0
        {
            print("Content Types id: \(self.dataAarray[0].content_types_id)")
            
            if self.dataAarray[0].content_types_id == "5"
            {
                if self.appd.currentQueue.count > 0
                {
                    let currentSong = QueueModel(name: self.dataAarray[0].name ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.dataAarray[0].movie_stream_id, movieStreamUniqID: self.dataAarray[0].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id,posterUrl: self.dataAarray[0].poster ?? "")
                    if !self.appd.currentQueue.contains{ $0 == currentSong } {
                        self.appd.currentQueue.append(currentSong)
                        
                        if let con = UserDefaults.standard.string(forKey: "added_to_queue")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        else
                        {
                            self.view.makeToast(message: "Added To queue successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                    }
                    else{
                        
                        if let con = UserDefaults.standard.string(forKey: "already_added_to_queue")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        else
                        {
                            self.view.makeToast(message: "Already Added To queue", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        
                    }
                    
                }
                else
                {
                    self.appd.currentIndex = 0
                    let currentSong = QueueModel(name: self.dataAarray[0].name ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.dataAarray[0].muvi_uniq_id, movieStreamUniqID: self.dataAarray[0].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id, posterUrl: self.dataAarray[0].poster ?? "")
                    self.appd.currentQueue.append(currentSong)
                    
                    
                    
                    
                    self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
                    self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id
                    
                    self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id
                    self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
                    
                    
                    
                    self.isContentAuthorized()
                    
                    if let con = UserDefaults.standard.string(forKey: "added_to_queue")
                    {
                        self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    else
                    {
                        self.view.makeToast(message: "Added To queue successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    
                    
                }
                
            }
            else if self.dataAarray[0].content_types_id == "6"
            {
                if self.appd.currentQueue.count > 0
                {
                    let currentSong = QueueModel(name: self.episodeDetailsArray[indexPath].episode_title ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.episodeDetailsArray[indexPath].movie_stream_uniq_id, movieStreamUniqID: self.episodeDetailsArray[indexPath].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id,posterUrl: self.episodeDetailsArray[indexPath].poster_url ?? "")
                    if !self.appd.currentQueue.contains{ $0 == currentSong } {
                        self.appd.currentQueue.append(currentSong)
                        
                        if let con = UserDefaults.standard.string(forKey: "added_to_queue")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        else
                        {
                            self.view.makeToast(message: "Added To queue successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                    }
                    else{
                        
                        if let con = UserDefaults.standard.string(forKey: "already_added_to_queue")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        else
                        {
                            self.view.makeToast(message: "Already Added To queue", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        
                    }
                    
                }
                else
                {
                    self.appd.currentIndex = 0
                    let currentSong = QueueModel(name: self.episodeDetailsArray[indexPath].episode_title ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.episodeDetailsArray[indexPath].movie_stream_uniq_id, movieStreamUniqID: self.episodeDetailsArray[indexPath].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id,posterUrl: self.episodeDetailsArray[indexPath].poster_url ?? "")
                    
                    self.appd.currentQueue.append(currentSong)
                    
                    
                    
                    
                    self.appd.stream_uniq_id = self.episodeDetailsArray[indexPath].movie_stream_uniq_id
                    self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id
                    
                    self.isContentAuthorized(indexPath)
                    
                    if let con = UserDefaults.standard.string(forKey: "added_to_queue")
                    {
                        self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    else
                    {
                        self.view.makeToast(message: "Added To queue successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                    }
                    
                    
                }
            }
        }
        
    }
    
    var selectedIndexValue:Int = 0
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0{
            return
        }
        self.isPlayAll = false
        //audioMiniView here
        print("did select called")
        
        self.selectedIndexPath = indexPath.row
        UserDefaults.standard.set(String(indexPath.row), forKey: "indexValue")
        self.appd.playAll = false
        self.appd.currentIndex = 0
        self.appd.currentList.removeAll()
        self.appd.currentListTitles.removeAll()
        self.appd.videoUrl.removeAll()
        
        self.navController.hideDropDownMenu()
        self.menuShow = false
        
        UserDefaults.standard.set("false", forKey: "comingNow")
        UserDefaults.standard.synchronize()
        
        if self.dataAarray.count > 0
        {
            self.appd.currentQueue.removeAll()
           
            if self.dataAarray[0].content_types_id == "5"
            {
                let currentSong = QueueModel(name: self.dataAarray[0].name ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.dataAarray[0].movie_stream_id, movieStreamUniqID: self.dataAarray[0].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id, posterUrl: self.dataAarray[0].poster ?? "")
                self.appd.currentQueue.append(currentSong)
                
                self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
                self.appd.content_uniq_id = self.dataAarray[0].movie_stream_id
                self.movie_stream_id = self.dataAarray[0].movie_stream_id
                self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id
                self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
                if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                    
                    self.isContentAuthorized()
                    
                }else{
                    
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                    
                    destination.content_types_id = self.dataAarray[0].content_types_id
                    destination.permalink = self.dataAarray[0].permalink
                    destination.mainPageComing = "no"
                    destination.mainPageComing = "epsisodeDetailsview"
                    destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
                    destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
                    destination.isPPV = self.dataAarray[0].isPPV
                    destination.isADV = self.dataAarray[0].isADV
                    destination.freecontent = self.dataAarray[0].freecontent
                    destination.name = self.dataAarray[0].name
                    destination.genre = self.dataAarray[0].genre
                    destination.duration = self.dataAarray[0].video_duration
                    destination.story = self.dataAarray[0].story
                    destination.date = self.dataAarray[0].release_date
                    //                    destination.rating = self.rating
                    //                    destination.review = self.reviews
                    //                    print("Sujit:-\(self.showrating)")
                    //                    destination.showrating = self.showrating
                    //
                    //                    destination.season_id = "0"
                    //
                    let navigationController = UINavigationController(rootViewController: destination)
                    present(navigationController, animated: false, completion: nil)
                    
                }
               // self.isContentAuthorized()
                
            }
            else if self.dataAarray[0].content_types_id == "6"
            {
                self.appd.currentQueue.removeAll()
                let currentSong = QueueModel(name: self.episodeDetailsArray[indexPath.row].episode_title ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.episodeDetailsArray[indexPath.row].movie_stream_uniq_id, movieStreamUniqID: self.episodeDetailsArray[indexPath.row].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id,posterUrl: self.episodeDetailsArray[indexPath.row].poster_url ?? "")
                
                self.appd.currentQueue.append(currentSong)
                self.movie_stream_id = self.episodeDetailsArray[indexPath.row].movie_stream_uniq_id
                self.appd.stream_uniq_id = self.episodeDetailsArray[indexPath.row].movie_stream_uniq_id
                self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id
                if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                    
                    self.isContentAuthorized(indexPath.row)
                    
                }else{
                    
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                    
                    destination.content_types_id = self.dataAarray[indexPath.row].content_types_id
                    destination.permalink = self.dataAarray[indexPath.row].permalink
                    destination.mainPageComing = "no"
                    destination.mainPageComing = "epsisodeDetailsview"
                    destination.muvi_uniq_id = self.dataAarray[indexPath.row].muvi_uniq_id
                    destination.movie_stream_Id = self.dataAarray[indexPath.row].movie_stream_uniq_id
                    destination.isPPV = self.dataAarray[indexPath.row].isPPV
                    destination.isADV = self.dataAarray[indexPath.row].isADV
                    destination.freecontent = self.dataAarray[indexPath.row].freecontent
                    destination.name = self.dataAarray[indexPath.row].name
                    destination.genre = self.dataAarray[indexPath.row].genre
                    destination.duration = self.dataAarray[indexPath.row].video_duration
                    destination.story = self.dataAarray[indexPath.row].story
                    destination.date = self.dataAarray[indexPath.row].release_date
                    //                    destination.rating = self.rating
                    //                    destination.review = self.reviews
                    //                    print("Sujit:-\(self.showrating)")
                    //                    destination.showrating = self.showrating
                    //
                    //                    destination.season_id = "0"
                    //
                    let navigationController = UINavigationController(rootViewController: destination)
                    present(navigationController, animated: false, completion: nil)
                    
                }
               
                
            }
            
        }
        else
        {

            self.appd.currentQueue.removeAll()
            let currentSong = QueueModel(name: self.listsModelArray[indexPath.row].title, permalink: self.listsModelArray[indexPath.row].permalink, movieStreamID: self.listsModelArray[indexPath.row].movie_stream_id, movieStreamUniqID: self.listsModelArray[indexPath.row].stream_uniq_id, uniq_id: self.listsModelArray[indexPath.row].movie_uniq_id, posterUrl: self.listsModelArray[indexPath.row].poster)
            self.appd.currentQueue.append(currentSong)
            
            self.appd.content_uniq_id = self.listsModelArray[indexPath.row].movie_uniq_id
            self.appd.stream_uniq_id = self.listsModelArray[indexPath.row].stream_uniq_id
            
            self.isContentAuthorized(indexPath.row)
            
        }
        
        
        
        
    }
    
    func isContentAuthorized(_ indexPath: Int = 0, _ index: Int = 0)
    {
        self.activityIndicator.startAnimating()
       
        self.objectAPI.checkPPVSubscription(["authToken": self.appd.authToken, "user_id": UserDefaults.standard.object(forKey: "id") as? String ?? "", "movie_id":self.appd.content_uniq_id, "season_id":"1", "episode_id":self.appd.stream_uniq_id,"purchase_type":"show","country":UserDefaults.standard.object(forKey: "countryRestrictionValue") as? String ?? ""], url: appd.appBaseUrl + "isContentAuthorized") { (success: Bool, msg: String,_ data:PPVCheckModel) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                if (!success)
                {
                    self.willStop = true
                    if let con = UserDefaults.standard.string(forKey:"error_data_fetching")
                    {
                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.white)
                        
                    }else{
                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.white)
                        
                    }
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
                    if self.appd.currentQueue.count > 0
                    {
                        self.appd.currentQueue.removeLast()
                    }
                }else
                {
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    print(targetName)
                    if data.code == 429{
                        self.getVideoDetails(indexPath, index)
                    }
                    else if data.code == 425 || data.code == 426 || data.code == 430
                    {
                        var msg = UserDefaults.standard.string(forKey: "activate_subscription_watch_video") ?? "You are not authorized to play this content."
                        if targetName == "Aeon Audio" || targetName == "Health Journeys" {
                            
                             self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
                        }
                        else{
                           self.showPurchaseAlert(code: data.code ?? 0)
                        }
                       

                    }
                    else if(data.code == 427){
                        
                        
                         var msg = UserDefaults.standard.string(forKey: "content_not_available_in_your_country") ?? "This video is not allowed to play in your country."
                        if targetName == "Aeon Audio" || targetName == "Health Journeys" {
                            
                            self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
                        }
                        else{
                            self.showPurchaseAlert(code: data.code ?? 0)
                        }

                        
                    }
                    else if(data.code == 428){
                         
                         var msg = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching") ?? "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content."
                        if targetName == "Aeon Audio" || targetName == "Health Journeys" {
                            
                            self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
                        }
                        else{
                            self.showPurchaseAlert(code: data.code ?? 0)
                        }

                    }
                    else if (data.code == 431){
                         var msg = UserDefaults.standard.string(forKey: "already_purchase_this_content") ?? "Sorry, you have already purchased this content earlier."
                        if targetName == "Aeon Audio" || targetName == "Health Journeys" {
                            
                            self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
                        }
                        else{
                            self.showPurchaseAlert(code: data.code ?? 0)
                        }

 
                    }
 
                    else{
                      //  self.activityIndicator.stopAnimating()
                        //self.getMonetizationDetails(desc,code:code)
                    }
                    
                }
            }
        }
    }
    
    func getMonetizationDetails(desc: String, code:Int){
        self.activityIndicator.startAnimating()
        
        let id = UserDefaults.standard.string(forKey: "id")!
        
        let parameters: Parameters = ["authToken": self.appd.authToken, "movie_id":self.appd.content_uniq_id, "stream_id":self.appd.stream_uniq_id, "user_id":id, "purchase_type":"show"]
        
        
        Alamofire.request(self.appd.appBaseUrl + "GetMonetizationDetails", method: .get, parameters: parameters)
            
            .responseJSON { response in
                debugPrint(response)
                print(response.result.value as Any)
                
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    print("BBMarlin\(dictionary)")
                    if dictionary["code"] as? Int == 200{
                        self.activityIndicator.stopAnimating()
                        print("Status code:200")
                        
                        let myResolutions = dictionary["monetization_plans"] as! NSDictionary
                        var ppvValue = myResolutions["ppv"] as? Int ?? 0
                        var subscription = myResolutions["subscription_bundles"] as? Int ?? 0
                        
                        
                        if ppvValue == 1{
                            
                            if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
                            {
                                
                                let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: con, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                                alert.show()
                                
                            }
                            else
                            {
                                
                                let alert = UIAlertView(title: "Alert", message: "You are not authorized to view this content.Please activate your subscription to watch video.", delegate: self, cancelButtonTitle: "OK")
                                alert.show()
                            }
                            
                            //  self.sendTopaymentPage(title: title, desc: desc)
                            
                        }
                            
                            
                        else  if subscription == 1{
                            
                            self.getPurchaseDetailsSubscription(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert" , desc: desc, code: code)
                        }
                            
                        else{
                            
                            self.showPurchaseAlert(code: code)
                            
                        }
                    }
                    else{
                         self.showPurchaseAlert(code: code)
                        
                    }
                    
                    
                }
                
        }
        
    }
    
    /// This function is used to get the Plan List for a particular studio.
    ///
    /// - Parameters:
    ///   - title: It is used to set the Title for Alert.
    ///   - desc: It is used to set the description for Alert.
    ///   - code: It is used to set the code.
    func getPurchaseDetailsSubscription(title: String,desc: String,code:Int){
        self.activityIndicator.startAnimating()
        
        let parameters: Parameters = ["authToken": self.appd.authToken]
        
        
        Alamofire.request(self.appd.appBaseUrl + "getStudioPlanLists", method: .get, parameters: parameters)
            
            .responseJSON { response in
                //debugPrint(response)
                
                if let JSON = response.result.value {
                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    print("BBMarlin\(dictionary)")
                    self.activityIndicator.stopAnimating()
                    if dictionary["code"] as? Int == 200{
                        self.activityIndicator.stopAnimating()
                        print("Status code:200")
                        
                        if let c = dictionary["plans"] as? NSArray{
                            
                            self.appd.price_array = [String]()
                            self.appd.name_array = [String]()
                            self.appd.description_array = [String]()
                            self.appd.planId_array = [String]()
                            self.appd.trial_array = [String]()
                            let myBoard: NSArray = c
                            if myBoard.count > 0{
                                for i in 0..<myBoard.count {
                                    let myResolutions = myBoard.object(at: i) as? NSDictionary ?? NSDictionary()
                                    if let c = myResolutions["price"] as? String{
                                        
                                        self.appd.price_array.append(c)
                                        self.appd.name_array.append((myResolutions["name"] as? String) ?? "")
                                        self.appd.description_array.append((myResolutions["short_desc"]
                                            as? String)!)
                                        let plan1 = (myResolutions["trial_period"] as? String) ?? ""
                                        let plan2 = (myResolutions["trial_recurrence"] as? String) ?? ""
                                        self.appd.trial_array.append(plan1 + " " + plan2)
                                        self.appd.planId_array.append((myResolutions["unique_id"] as? String) ?? "")
                                        self.appd.duration_array.append((myResolutions["frequency"] as? String ?? "") + " " + (myResolutions["recurrence"] as? String ?? ""))
                                        
                                        let currency = myResolutions.object(forKey: "currency") as? NSDictionary ?? NSDictionary()
                                        
                                        self.appd.currency_array.append((currency["symbol"] as? String) ?? "")
                                        
                                    }
                                    else{
                                        
                                        
                                    }
                                    
                                }
                                
                                //add
                                self.sendTopaymentPage(title: title, desc: desc)
                                
                            }
                            else{
                                self.showPurchaseAlert(code: code)
                            }
                            
                        }
                        
                        
                        
                        /**/
                        
                    }
                    else{
                        self.showPurchaseAlert(code: code)
                    }
                    
                }
                
        }
        
    }
    
    // For sending to payment page
    /// This function is used to redirecting to In-App Purchase
    ///
    /// - Parameters:
    ///   - code: code which is comming from the "isContentAuthorisation API" , used for showing the alert accordingly.
    func sendTopaymentPage(title:String, desc:String){
        
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        
        
        var purchaseButtonTitle = "Purchase"
        if let con =  UserDefaults.standard.string(forKey: "purchase"){
            purchaseButtonTitle = con
        }
        var btnok:String = "Ok"
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            btnok = con
        }
        // Create the alert controller
        let alertController = UIAlertController(title: title,
                                                message: desc,
                                                preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: purchaseButtonTitle ,
                                                style: .default,
                                                handler: {(alert: UIAlertAction!) in
                                                    NSLog("OK Pressed")
                                                    
                                                    let viewCon:UIViewController = self.presentingViewController!
                                                    
                                                    
                                                    let destination = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "PurchaseViewController") as? PurchaseViewController
                                                    
                                                    
                                                    let navigationController = ActionBarNavController(rootViewController: destination!)
                                                    
                                                    self.present(navigationController, animated: false, completion: nil)
                                                    
                                                    
                                                    
                                                    
                                                    
                                                    
                                                    
                                                    
        }))
        let cancelAction = UIAlertAction(title: btnok, style:.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            
        }
        
        // Add the actions
        // alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    /// This function is used to show the Alert
    ///
    /// - Parameters:
    ///   - code: code which is comming from the "isContentAuthorisation API" , used for showing the alert accordingly.
    func showPurchaseAlert(code: Int){
        
        
        if(code == 425 || code == 426 || code == 430){
            
            if let con = UserDefaults.standard.string(forKey:"activate_subscription_watch_video")
            {
                
                let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: con, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                alert.show()
            }
            else
            {
                
                let alert = UIAlertView(title: "Alert", message: "You are not authorized to view this content.Please activate your subscription to watch video.", delegate: self, cancelButtonTitle: "OK")
                alert.show()
            }
        }
        
        
        if(code == 427){
            
            if let con = UserDefaults.standard.string(forKey: "content_not_available_in_your_country"){
                let alert = UIAlertView(title: "Alert", message: con, delegate: self, cancelButtonTitle: "OK")
                alert.show()
            }
            else
            {
                let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert")!, message: "This video is not allowed to play in your country.", delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok")!)
                alert.show()
            }
            
            
        }
        
        if(code == 428){
            
            if let con = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching"){
                let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert")!, message: con, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok")!)
                alert.show()
            }
            else
            {
                let alert = UIAlertView(title: "Alert", message: "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content.", delegate: self, cancelButtonTitle: "OK")
                alert.show()
            }
            
        }
        if(code == 431){
            
            if let con = UserDefaults.standard.string(forKey: "already_purchase_this_content"){
                
                
                let alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert")!, message: con, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok")!)
                alert.show()
            }
            else
            {
                let alert = UIAlertView(title: "Alert", message: "Sorry, you have already purchased this content earlier.", delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok")!)
                alert.show()
                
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
         
         */ self.objectAPI.getVideoDetailsApi(["authToken":self.appd.authToken,"content_uniq_id": self.appd.content_uniq_id,"stream_uniq_id": self.appd.stream_uniq_id], url: self.appd.appBaseUrl + "getVideoDetails")
        {
            (success:Bool, msg:String, _ data:VideoDetailsModel) ->() in
            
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
                    if self.isDownloadClicked {
                        self.isDownloadClicked = false
                        if self.movieUrls != ""
                        {
                             self.testDownloadSpeed()
                        }
                        return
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
                        self.appd.playAll = false
                        AudioPlayerManager.shared.play(urlString: data.videoUrl ?? "")
                        
                    }
                    
                    print("self.selectedIndexValue:- \(self.selectedIndexValue)")
                    
                    
                    let miniViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
                    miniViewcontroller.appd.myPlayListvalueChecked = "false"
                    
                    if self.self.dataAarray.count > 0
                    {
                        if self.dataAarray[0].content_types_id == "5"
                        {
                            miniViewcontroller.name = self.dataAarray[0].name ?? ""
                            miniViewcontroller.posterUrl = self.dataAarray[0].poster ?? ""
                            miniViewcontroller.genre = self.castName.joined(separator: ",")
                            
                            self.posterurl = self.dataAarray[0].poster ?? ""
                            self.name = self.dataAarray[0].name ?? ""
                            self.genre = self.castName.joined(separator: ",")
                            
                            self.appd.nameAudioPlaerPage = self.dataAarray[0].name ?? ""
                            self.appd.posterUrl = self.dataAarray[0].poster ?? ""
                            self.appd.genre = self.castName.joined(separator: ",")
                        }
                        else if self.dataAarray[0].content_types_id == "6"
                        {
                            miniViewcontroller.name = self.episodeDetailsArray[IndexPath].episode_title ?? ""
                            miniViewcontroller.posterUrl = self.episodeDetailsArray[IndexPath].poster_url ?? ""
                            miniViewcontroller.genre = self.castName.joined(separator: ",")
                            
                            self.posterurl = self.episodeDetailsArray[IndexPath].poster_url ?? ""
                            self.name = self.episodeDetailsArray[IndexPath].episode_title ?? ""
                            self.genre = self.castName.joined(separator: ",")
                            
                            self.appd.nameAudioPlaerPage = self.episodeDetailsArray[IndexPath].episode_title ?? ""
                            self.appd.posterUrl = self.episodeDetailsArray[IndexPath].poster_url ?? ""
                            self.appd.genre = self.castName.joined(separator: ",")
                        }
                    }
                    else
                    {
                        miniViewcontroller.name = self.listsModelArray[IndexPath].title
                        miniViewcontroller.posterUrl = self.listsModelArray[IndexPath].poster
                        miniViewcontroller.genre = self.castName.joined(separator: ",")
                        
                        self.posterurl = self.listsModelArray[IndexPath].poster
                        self.name = self.listsModelArray[IndexPath].title
                        self.genre = self.castName.joined(separator: ",")
                        
                        self.appd.nameAudioPlaerPage = self.listsModelArray[IndexPath].title
                        self.appd.posterUrl = self.listsModelArray[IndexPath].poster
                        self.appd.genre = self.castName.joined(separator: ",")
                    }
                    
                    //self. page value assign hiere
                    
                    
                    miniViewcontroller.Episodepermalink = self.permalink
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
                    self.tableViewButtomConstraint.constant = 50
                    self.tableView.layoutIfNeeded()
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
                    
                    //                    }
                }
            }
        }
    }
    
    func testDownloadSpeed(){
        var request_new:NSMutableURLRequest = NSMutableURLRequest(url: NSURL(string: self.movieUrls)! as URL)
        request_new.httpMethod = "HEAD"
        
        var connection:NSURLConnection = NSURLConnection(request: request_new as URLRequest, delegate: self)!
    }
    
    @objc func optionFunc(_ sender:UIButton)
    {
        let buttonPosition:CGPoint = sender.convert(CGPoint.zero, to:self.tableView)
        let indexPath = self.tableView.indexPathForRow(at: buttonPosition)
        
        var destination = AddToQueuePlayListViewController(nibName: "AddToQueuePlayListViewController", bundle: nil)
        
        if self.content_types_id == "6"
        {
            /*
             destination.content_id = self.dataAarray[0].movie_stream_id
             destination.content_types_id = "6"
             destination.episodeDetailsArray = self.episodeDetailsArray
             destination.muvi_uniq_id = self.muvi_uniq_id
             destination.permalink = self.permalink*/
            destination.is_episode = "1"//self.dataAarray[0].is_episode//"1"
            
            destination.content_id = self.episodeDetailsArray[(indexPath?.row)!].movie_stream_uniq_id//self.dataAarray[0].muvi_uniq_id
            destination.playListSelectedName = self.episodeDetailsArray[(indexPath?.row)!].episode_title ?? ""
            destination.playListSelectedImage = self.dataAarray[0].poster ?? ""
            destination.myPlayListvalueChecked = ""
            destination.selectedIndexPath = (indexPath?.row)!
            destination.genre = self.castName.joined(separator: ",")
        }
        else
        {
            if self.myPlayListvalueChecked == "true"
            {
                
                destination.content_id = self.listsModelArray[(indexPath?.row)!].movie_stream_id
                
                destination.playListSelectedName = self.listsModelArray[(indexPath?.row)!].title
                destination.playListSelectedImage = self.listsModelArray[(indexPath?.row)!].poster
                destination.myPlayListvalueChecked = "true"
                destination.selectedIndexPath = (indexPath?.row)!
                
            }else{
                /*
                 destination.content_id = self.dataAarray[0].movie_stream_id
                 destination.playListGenre = self.dataAarray[0].genre
                 destination.playListMuvi_Uniq_id = self.dataAarray[0].muvi_uniq_id
                 destination.playListStream_niq_Id = self.dataAarray[0].movie_stream_uniq_id
                 destination.myPlayListvalueChecked = ""
                 self.appd.singlePartArray += self.dataAarray
                 destination.posterurl = self.posterurl
                 destination.name = self.name
                 destination.genre = self.castName.joined(separator: ",")
                 destination.selectedIndexPath = 0
                 destination.content_types_id = "5"
                 destination.dataAarray = self.dataAarray*/
                destination.is_episode = self.dataAarray[0].is_episode
                destination.content_id = self.dataAarray[0].movie_stream_id//self.dataAarray[0].muvi_uniq_id
                destination.playListSelectedName = self.dataAarray[0].name ?? ""
                destination.playListSelectedImage = self.dataAarray[0].poster ?? ""
                destination.myPlayListvalueChecked = ""
                destination.selectedIndexPath = 0
                destination.genre = self.castName.joined(separator: ",")
                
            }
        }
        
        destination.definesPresentationContext = true
        destination.modalPresentationStyle = .overCurrentContext
        
        self.present(destination, animated: false, completion: nil)
        
        
        
    }
    /// deleteFinishedDownloadFromDB : delete finished download data from database. Use this after saving the downloaded data into class files.
    func deleteFinishedDownloadFromDB(){
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            var querydelet = "delete from CurrentDownloadDetails where currentStatus=?"
            try database?.executeUpdate(querydelet, values: ["FINISH"])
        }
        catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
    }
    
    func refreshCellForIndex(progress: Float, index: Int, status: String) {
        let indexPath = IndexPath.init(row: index, section: 2)
        let cell = self.tableView.cellForRow(at: indexPath)
        if let cell = cell {
            let downloadCell = cell as! ListingPageTableViewCell
            if status == "cancel"{
                downloadCell.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
            }
            else{
                if progress < 1.0{
                    downloadCell.downloadButton.setProgress(progress, animated: true)
                }
                else{
                    downloadCell.downloadButton.isHidden = true
                }
            }
            // downloadCell.updateCellForRowAtIndexPath(indexPath, progress: progress, status: status)
            //
            //                    UIView.performWithoutAnimation {
            //                        let loc = tableView.contentOffset
            //                        self.tableView.reloadRows(at: [indexPath], with: .none)
            //                        self.tableView.contentOffset = loc
            //                    }
            //   tableView.reloadRows(at: [indexPath], with: .top)
        }
    }
    // Get notified after download completes or separate completes
    func generateNotification(_ filename:String) {
        
        let content = UNMutableNotificationContent()
        content.title = "Download Completes"
        content.subtitle = "One download complets"
        content.body = filename + " download complets."
        content.sound = UNNotificationSound.default
        let trigger = UNTimeIntervalNotificationTrigger.init(timeInterval: 2.0, repeats: false)
        let request = UNNotificationRequest(identifier:requestIdentifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().delegate = self as! UNUserNotificationCenterDelegate
        UNUserNotificationCenter.current().add(request){(error) in
            
            if (error != nil){
                
                print(error?.localizedDescription as Any)
            }
        }
    }
    // MARK: - Data base check operations
    /// checkPauseStatusInDB : Check download status(for Pause only) in Database
    func checkPauseStatusInDB(){
        var muvistreamID = ""
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE currentStatus = ?"
            
            
            let rs = try database?.executeQuery(query, values: ["Pause"])
            
            print(rs?.columnCount())
            while (rs?.next())! {
                
                
                count = count + 1
                print("Running : \(count)")
                
                var fileName = (rs?.string(forColumn: "fileName"))!
                let fileURL  : NSString = (rs?.string(forColumn: "fileURL"))! as NSString
                muvistreamID = (rs?.string(forColumn: "movieStreamUniqID"))!
                
                let updateQuery2 = "UPDATE CurrentDownloadDetails SET currentStatus = ?  WHERE movieStreamUniqID = ?"
                try database?.executeUpdate(updateQuery2, values: ["Running",muvistreamID])
                
                self.downloadManager.addDownloadTask(fileName as String, fileURL: fileURL.addingPercentEscapes(using: String.Encoding.utf8.rawValue)!, destinationPath: MZUtility.baseFilePath)
                print("SK-Download start after one finish: \(fileName) \(muvistreamID)")
                
                break
            }
            
            
            
            print("Running : \(count)")
        }
        catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
    }
    /// saveFinishedDownloadDataFromDB : save downloaded data from database into class varriable.
    func saveFinishedDownloadDataFromDB(){
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE currentStatus = ?"
            
            
            let rs = try database?.executeQuery(query, values: ["FINISH"])
            
            print(rs?.columnCount())
            while (rs?.next())! {
                
                self.fileName = (rs?.string(forColumn: "fileName"))!
                self.poster = (rs?.string(forColumn: "posterUrl"))!
                self.story = (rs?.string(forColumn: "moviedetails"))!
                self.videoDurations = (rs?.string(forColumn: "duration"))!
                self.name = (rs?.string(forColumn: "movieName"))!
                self.movieUrls = (rs?.string(forColumn: "movieurl"))!
                self.movie_stream_id = (rs?.string(forColumn: "movieStreamUniqID"))!
                self.muvi_uniq_id = (rs?.string(forColumn: "movieID"))!
                self.video_type = (rs?.string(forColumn: "type"))!
                
            }
            print("Running : \(count)")
        }
        catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
        
    }
    
    /// changeStatusFromRunningToFinishDownloadInDB : Change download status "Running" to "FINISH"
    func changeStatusFromRunningToFinishDownloadInDB(_ downloadModel: MZDownloadModel){
        let defaults = UserDefaults.standard
        var muvistreamID = ""
        let file = defaults.object(forKey: downloadModel.fileName + "MID") as! String
        let file1 = defaults.object(forKey: downloadModel.fileName + "SID") as! String
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            try database?.executeUpdate("CREATE TABLE IF NOT EXISTS Access_Watch_Table(filename text,movie_stream_uniq_id text, movieid integer NOT NULL PRIMARY KEY AUTOINCREMENT UNIQUE, server_current_time text,updated_server_current_time text, access_period text, watch_period text, current_device_time text, played_length text)", values: nil)
            
            
            let query = "SELECT * FROM Access_Watch_Table where movie_stream_uniq_id=?"
            
            //  try database?.executeUpdate(query, values: [(file1)])
            
            let rs = try database?.executeQuery(query, values: [(file1)])
            
            if (rs?.next())! {
                
                
                self.GetOfflineViewRemainingTime(file: file,sid: file1,remaing:"1")
                
                
            }
            else{
                
                self.GetOfflineViewRemainingTime(file: file,sid: file1,remaing:"0")
                
            }
            
            let queryUpdate = "SELECT * FROM CurrentDownloadDetails WHERE currentStatus = ?"
            
            
            let rs1 = try database?.executeQuery(queryUpdate, values: ["Running"])
            
            while (rs1?.next())! {
                
                muvistreamID = (rs1?.string(forColumn: "movieStreamUniqID"))!//
            }
            
            let updateQuery = "UPDATE CurrentDownloadDetails SET downloadProgress = ? WHERE movieStreamUniqID = ?"
            
            try database?.executeUpdate(updateQuery, values: [downloadModel.progress,muvistreamID])
            
            let updateQuery1 = "UPDATE CurrentDownloadDetails SET currentStatus = ? WHERE movieStreamUniqID = ?"
            
            try database?.executeUpdate(updateQuery1, values: ["FINISH",muvistreamID])
            
            database?.commit()
            
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        database?.close()
        
    }
    // For getting remaning time in offline
    func GetOfflineViewRemainingTime(file:String,sid:String,remaing:String){
        
        
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        
        
        
        let parameters: Parameters = ["authToken": self.appd.authToken, "user_id": userId, "stream_uniq_id":sid,"device_type":3,"device_id":"","request_data":sid,"lang_code":"en"]
        
        print("Parameter :\(parameters)")
        
        Alamofire.request(self.appd.appBaseUrl + "GetOfflineViewRemainingTime", method: .get, parameters: parameters)
            
            
            .responseJSON { response in
                debugPrint(response)
                
                
                
                if let JSON = response.result.value {
                    print("JSONOk: \(JSON)")
                    
                    let dictionary:NSDictionary = JSON as? NSDictionary ?? NSDictionary()
                    if dictionary["code"] as? Int == 200{
                        
                        
                        /*{
                         "code": 200,
                         "status": "OK",
                         "stream_uniq_id": "d65631146921df3bf8e43030e574af33",
                         "request_data": "DurgaiOS",
                         "user_id": "7166",
                         "device_id": "hfhurtb7568ndefq",
                         "access_expiry_time": "1505568177000",
                         "created_date": 1504704177000,
                         "download_complete_msg": "Your download has been completed successfully and access period of this content is 16-09-2017 13:22:57"
                         }*/
                        
                        
                        
                        let access_expiry_time = dictionary["access_expiry_time"] as? Any
                        let created_date = dictionary["created_date"] as? Int
                        let stream_uniq_id = dictionary["stream_uniq_id"] as? String
                        let download_complete_msg = dictionary["download_complete_msg"] as? String
                        
                        self.showMessage(msg: download_complete_msg!)
                        
                        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
                        
                        
                        let database = FMDatabase(path: documents.path)
                        
                        
                        if !(database?.open())! {
                            print("Unable to open database")
                            
                        }
                        do {
                            // let total = self.getCurrentMillis() + 300000
                            
                            if(remaing == "0"){
                                
                                try database?.executeUpdate("insert into Access_Watch_Table (filename,movie_stream_uniq_id, server_current_time, updated_server_current_time, access_period, watch_period, current_device_time, played_length) values (?,?, ?, ?, ?, ?, ?,?)", values: [file,stream_uniq_id!, created_date!, created_date!, access_expiry_time!, "", "0","0.0"])
                            }
                            else{
                                
                                let query = "delete from Access_Watch_Table where movie_stream_uniq_id=?"
                                
                                try database?.executeUpdate(query, values: [sid])
                                
                                try database?.executeUpdate("insert into Access_Watch_Table (filename,movie_stream_uniq_id, server_current_time, updated_server_current_time, access_period, watch_period, current_device_time, played_length) values (?,?, ?, ?, ?, ?, ?,?)", values: [file,stream_uniq_id!, created_date!, created_date!, access_expiry_time!, "", "0","0.0"])
                                
                                
                            }
                            database?.commit()
                            // self.isDownloading = 0
                            
                            
                        } catch let error as NSError {
                            print("failed: \(error.localizedDescription)")
                        }
                        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
                        database?.close()
                        /////////////////
                        
                        
                        
                    }
                }
        }
        
    }
    /// safelyDismissAlertController : alertview dismissal
    func safelyDismissAlertController() {
        /***** Dismiss alert controller if and only if it exists and it belongs to MZDownloadManager *****/
        /***** E.g App will eventually crash if download is completed and user tap remove *****/
        /***** As it was already removed from the array *****/
        if let controller = self.presentedViewController {
            guard controller is UIAlertController && controller.view.tag == alertControllerViewTag else {
                return
            }
            controller.dismiss(animated: true, completion: nil)
        }
    }
    /// updateProgress : update check
    @objc func updateProgress()
    {
        let defaults = UserDefaults.standard
        if let c = defaults.value(forKey: self.actualUrl.lastPathComponent)
        {
            print("Inside progress")
            defaults.set(downloadProgress, forKey: self.actualUrl.lastPathComponent)
        }
        
    }
    // Alert Show After download
    func showMessage(msg:String){
        
        if msg == ""{
            let alert = UIAlertView(title: "Alert", message: "Your video has been downloaded successfully.", delegate: self, cancelButtonTitle: "Ok")
            alert.show()
            
        }
        else{
            let alert = UIAlertView(title: "Alert", message: msg, delegate: self, cancelButtonTitle: "Ok")
            alert.show()
            
        }
    }
    
    
    var isIndexCalled:Bool = false
    var isPlayAll: Bool = false
    
    @IBAction func playAllFunc(_ sender: Any)
    {
        
        self.subView.isHidden = false
        print(self.content_types_id)
        self.tableViewButtomConstraint.constant = 50
        self.appd.isRestarted = AudioPlayerManager.shared.isPlaying()
        self.playAllButton.isSelected = true
        self.appd.currentList.removeAll()
        self.appd.currentListTitles.removeAll()
        self.appd.videoUrl.removeAll()
        
        self.isPlayAll = true
        self.appd.currentIndex = 0
        UserDefaults.standard.set("false", forKey: "comingNow")
        UserDefaults.standard.synchronize()
        self.appd.currentQueue.removeAll()
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        if self.dataAarray.count > 0
        {
            if self.dataAarray[0].content_types_id == "5"{
                
                let currentSong = QueueModel(name: self.dataAarray[0].name ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.dataAarray[0].movie_stream_id, movieStreamUniqID: self.dataAarray[0].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id, posterUrl: self.dataAarray[0].poster ?? "")
                self.appd.currentQueue.append(currentSong)
                
                self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
                self.appd.content_uniq_id = self.dataAarray[0].movie_stream_id
                
                self.appd.content_uniq_id = self.dataAarray[0].muvi_uniq_id
                self.appd.stream_uniq_id = self.dataAarray[0].movie_stream_uniq_id
               // if UserDefaults.standard.string(forKey: "id")
                if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                   
                self.isContentAuthorized()
                   
                }else{
                    
                    let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                    
                    destination.content_types_id = self.dataAarray[0].content_types_id
                    destination.permalink = self.dataAarray[0].permalink
                    destination.mainPageComing = "no"
                    destination.mainPageComing = "epsisodeDetailsview"
                    destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
                    destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
                    destination.isPPV = self.dataAarray[0].isPPV
                    destination.isADV = self.dataAarray[0].isADV
                    destination.freecontent = self.dataAarray[0].freecontent
                    destination.name = self.dataAarray[0].name
                    destination.genre = self.dataAarray[0].genre
                    destination.duration = self.dataAarray[0].video_duration
                    destination.story = self.dataAarray[0].story
                    destination.date = self.dataAarray[0].release_date
//                    destination.rating = self.rating
//                    destination.review = self.reviews
//                    print("Sujit:-\(self.showrating)")
//                    destination.showrating = self.showrating
//
//                    destination.season_id = "0"
//
                    let navigationController = UINavigationController(rootViewController: destination)
                    present(navigationController, animated: false, completion: nil)
                    
                }
            }
                
            else if self.dataAarray[0].content_types_id == "6"
            {
                
                
                
                for index: Int in 0 ..< self.episodeDetailsArray.count
                {
                    let currentSong = QueueModel(name: self.episodeDetailsArray[index].episode_title ?? "", permalink: self.dataAarray[0].permalink ?? "", movieStreamID: self.episodeDetailsArray[index].movie_stream_uniq_id, movieStreamUniqID: self.episodeDetailsArray[index].movie_stream_uniq_id, uniq_id: self.dataAarray[0].muvi_uniq_id,posterUrl: self.episodeDetailsArray[index].poster_url ?? "")
                    self.appd.currentQueue.append(currentSong)
                    
                }
                
                if self.appd.currentQueue.count > 0{
                    self.appd.content_uniq_id = self.appd.currentQueue[0].uniq_id
                    
                    self.appd.stream_uniq_id = self.appd.currentQueue[0].movieStreamUniqID
                    if UserDefaults.standard.string(forKey: "Keylogin") != nil{
                       
                    self.isContentAuthorized()
                        
                    }else{
                        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                        let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                        
                        destination.content_types_id = self.dataAarray[0].content_types_id
                        destination.permalink = self.dataAarray[0].permalink
                        destination.mainPageComing = "no"
                        destination.mainPageComing = "epsisodeDetailsview"
                        destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
                        destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
                        destination.isPPV = self.dataAarray[0].isPPV
                        destination.isADV = self.dataAarray[0].isADV
                        destination.freecontent = self.dataAarray[0].freecontent
                        destination.name = self.dataAarray[0].name
                        destination.genre = self.dataAarray[0].genre
                        destination.duration = self.dataAarray[0].video_duration
                        destination.story = self.dataAarray[0].story
                        destination.date = self.dataAarray[0].release_date
                        //                    destination.rating = self.rating
                        //                    destination.review = self.reviews
                        //                    print("Sujit:-\(self.showrating)")
                        //                    destination.showrating = self.showrating
                        //
                        //                    destination.season_id = "0"
                        //
                        let navigationController = UINavigationController(rootViewController: destination)
                        present(navigationController, animated: false, completion: nil)
                    }
                }
                
            }
        }
        else
        {
            self.appd.playAllPlayList = true
            for index: Int in 0 ..< self.listsModelArray.count
            {
                let currentSong = QueueModel(name: self.listsModelArray[index].title, permalink: self.listsModelArray[index].permalink, movieStreamID: self.listsModelArray[index].movie_stream_id, movieStreamUniqID: self.listsModelArray[index].stream_uniq_id, uniq_id: self.listsModelArray[index].movie_uniq_id, posterUrl: self.listsModelArray[index].poster)
                self.appd.currentQueue.append(currentSong)
                
            }
            if self.appd.currentQueue.count > 0{
                self.appd.content_uniq_id = self.appd.currentQueue[0].uniq_id
                self.appd.stream_uniq_id = self.appd.currentQueue[0].movieStreamUniqID
                self.isContentAuthorized()
            }
            
            
        }
        
    }
    // function for after downloading a content
    func csvFileFunc(index: Int)
    {
        
        print("File has been saved to disk ...")
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        let fullNameArr = self.fileName.characters.split{$0 == "."}.map(String.init)
        let documentsss = NSSearchPathForDirectoriesInDomains(FileManager.SearchPathDirectory.documentDirectory, FileManager.SearchPathDomainMask.userDomainMask, true).first
        
        // let clastPath = c?.lastPathComponent
        
        let filePath="\(documentsPath!)/\(fullNameArr[0])"
        let filePathss = filePath + ".xml"
        print("Saved File XML:- \(filePath)")
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            
            
            try database?.executeUpdate("CREATE TABLE IF NOT EXISTS ShowDetails(filename text, permalink text, movieid integer NOT NULL PRIMARY KEY AUTOINCREMENT UNIQUE, moviedetails text,genre text, lastwatchtime text, showtime text, movieurl text, trailerurl text, censorrating text, cast text, tokenfile_path text,unique_id text,muvi_uniq_id text,user_id text,type text)", values: nil)
            try database?.executeUpdate("insert into ShowDetails (filename, permalink, moviedetails, genre, lastwatchtime, showtime, movieurl, trailerurl, censorrating, cast, tokenfile_path,unique_id,muvi_uniq_id,user_id,type) values (?,?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?)", values: [fullNameArr[0], self.movieUrls, self.story, self.genre, self.name, self.videoDurations, self.movieUrls, self.poster,"", "", filePathss,self.movie_stream_id,self.muvi_uniq_id,self.user_id,self.video_type])
            
            database?.commit()
            // self.isDownloading = 0
            //try database.executeUpdate("insert into test (x, y, z) values (?, ?, ?)", values: ["e", "f", "g"])
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        
        
        
        
        NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        database?.close()
        //File has been saved to disk ...
        
        //}
        //}
        
        //OperationQueue().addOperation(operation)
    }
    func startPlayingAudio(_ sender:Notification)  {
        self.getVideoDetails(0,0)
    }
    var isFavAPIName:String = ""
    var isFavBool:Bool = false
    
    
    @IBAction func addToFavButtonFunc(_ sender: Any)
    {
        let userId = UserDefaults.standard.string(forKey: "id") ?? ""
        let jsonFileName = "getContentDetails\(permalink ?? "")\(self.appd.lang ?? "")\(userId).json"
        if Storage.fileExists(jsonFileName, in: .caches) {
            Storage.remove(jsonFileName, from: .caches)
        }
        if UserDefaults.standard.string(forKey: "Keylogin") != nil{
             self.activityIndicator.startAnimating()
            if self.isFavBool == false
            {
                self.isFavAPIName = "AddtoFavlist"
                self.isFavAddedFunc()
            }else
            {
                self.isFavAPIName = "DeleteFavList"
                self.isFavAddedFunc()
            }
            }else{
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
            
            destination.content_types_id = self.dataAarray[0].content_types_id
            destination.permalink = self.dataAarray[0].permalink
            destination.mainPageComing = "MyFevAudio"
            destination.muvi_uniq_id = self.dataAarray[0].muvi_uniq_id
            destination.movie_stream_Id = self.dataAarray[0].movie_stream_uniq_id
            destination.isPPV = self.dataAarray[0].isPPV
            destination.isADV = self.dataAarray[0].isADV
            destination.freecontent = self.dataAarray[0].freecontent
            destination.name = self.dataAarray[0].name
            destination.story = self.dataAarray[0].story
            destination.genre = self.dataAarray[0].genre
            destination.duration = self.dataAarray[0].video_duration
            destination.date = self.dataAarray[0].release_date
//            destination.rating = self.rating
//            destination.review = self.reviews
//            destination.showrating = self.showrating
            self.isFavCheckLogin = "true"
            self.favourite_status = 0
            destination.season_id = "0"
            
            let navigationController = ActionBarNavController(rootViewController: destination)
            
            self.present(navigationController, animated: false, completion: nil)
            
        }
       
        
        
       
    }
    
    //"AddtoFavlist"
    func isFavAddedFunc()
    {
        if self.dataAarray.count <= 0{
            return
        }
        self.objectAPI.getFav(["authToken":self.appd.authToken,"movie_uniq_id":self.dataAarray[0].muvi_uniq_id,"content_type":self.dataAarray[0].is_episode,"user_id":UserDefaults.standard.string(forKey: "id") ?? ""], url: self.appd.appBaseUrl + self.isFavAPIName)
        {
            (_ success:Bool, _ msg:String) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    self.isFavBool = false
                    self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
//                    self.favButton.setImage(UIImage(named:"favRemoved"), for: .normal)
                }else
                {
                    if self.isFavBool == false
                    {
                        self.isFavBool = true
                        self.favButton.setImage(UIImage(named:"favAdded"), for: .normal)
                        if let con = UserDefaults.standard.string(forKey: "added_to_fav")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                            
                        }else
                        {
                            self.view.makeToast(message: "Added to Favorites", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                        
                    }
                    else
                    {
                        self.isFavBool = false
                        self.favButton.setImage(UIImage(named:"favRemoved"), for: .normal)
                        if let con = UserDefaults.standard.string(forKey: "content_remove_favourite")
                        {
                            self.view.makeToast(message: con, duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                            
                        }else
                        {
                            self.view.makeToast(message: "Content Removed from favourite list successfully", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast())
                        }
                    }
                    self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
                    let favDataDict:[String: Bool] = ["favStatus":  self.isFavBool]

                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "favListUpdate"), object: nil, userInfo: favDataDict)
                }
            }
        }
    }
    
    
}


extension UIImageView{
    func createGradientLayer(firstColor: UIColor, secondColor: UIColor) {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = self.bounds
        gradientLayer.colors = [firstColor.cgColor, secondColor.cgColor]
//        self.layer.insertSublayer(gradientLayer, at: 0)
        self.layer.addSublayer(gradientLayer)
    }
}
extension EpsisodeDetailsViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
    
    
}

extension EpsisodeDetailsViewController:UNUserNotificationCenterDelegate{
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        
        print("Tapped in notification")
    }
    
    //This is key callback to present notification while the app is in foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        print("Notification being triggered")
        //You can either present alert ,sound or increase badge while the app is in foreground too with ios 10
        //to distinguish between notifications
        if notification.request.identifier == requestIdentifier{
            
            completionHandler( [.alert,.sound,.badge])
            
        }
    }
    
}

extension EpsisodeDetailsViewController: MZDownloadManagerDelegate {
    
    func downloadRequestStarted(_ downloadModel: MZDownloadModel, index: Int) {
        print("Download started")
        
    }
    
    func downloadRequestDidPopulatedInterruptedTasks(_ downloadModels: [MZDownloadModel]) {
        print("downloadRequestDidPopulatedInterruptedTasks")
        self.startedDownloading = false
    }
    
    
    
    /// downloadRequestDidUpdateProgress : checking download update process
    ///
    /// - Parameters:
    ///   - downloadModel: MZDownloadModel
    ///   - index: Int
    func downloadRequestDidUpdateProgress(_ downloadModel: MZDownloadModel, index: Int) {
        
        
        
        if UserDefaults.standard.bool(forKey: "download_only_wifi") {
            if self.currentConnectivityType == ConnectivityType.wifi {
                self.afterCheckwifiProgress(downloadModel, index: index)
            }
            else{
                //
                self.downloadManager.cancelTaskAtIndex(self.download_index)
                
                
                
                let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
                
                let database = FMDatabase(path: documents.path)
                
                
                if !(database?.open())! {
                    print("Unable to open database")
                    
                }
                do {
                    
                    // database.drop(table: CurrentDownloadDetails, ifExists: true)
                    
                    
                    try database?.executeUpdate("DROP TABLE CurrentDownloadDetails", values: nil)
                    database?.commit()
                    
                    
                } catch let error as NSError {
                    print("failed: \(error.localizedDescription)")
                }
                //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
                
                database?.close()
                
                let alertController = UIAlertController(title: "Alert", message: "Wifi not available.", preferredStyle: .alert)
                
                // Create the actions
                let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                    UIAlertAction in
                    NSLog("OK Pressed")
                    self.dismiss(animated: true, completion: nil)
                }
                
                
                // Add the actions
                alertController.addAction(okAction)
                
                
                // Present the controller
                self.present(alertController, animated: true, completion: nil)
                
                
            }
        }
        else{
            self.afterCheckwifiProgress(downloadModel, index: index)
        }
        
    }
    
    func afterCheckwifiProgress(_ downloadModel: MZDownloadModel, index: Int){
        print("Progress: \(downloadModel.progress)")
        //add by durga
        var muvistreamID = ""
        var season = ""
        var index = ""
        var downStatus = ""
        let defaults = UserDefaults.standard
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE currentStatus = ? AND sesaon = ? "
            //for running download, update progress
            let rs1 = try database?.executeQuery(query, values: ["Running",self.series_number])
            while (rs1?.next())! {
                
                muvistreamID = (rs1?.string(forColumn: "movieStreamUniqID"))!//
                index = (rs1?.string(forColumn: "rowIndex"))!
                downStatus = (rs1?.string(forColumn: "currentStatus"))!
                
            }
            
            let updateQuery = "UPDATE CurrentDownloadDetails SET downloadProgress = ? WHERE movieStreamUniqID = ?"
            
            try database?.executeUpdate(updateQuery, values: [downloadModel.progress,muvistreamID])
            // self.refreshCellForIndex(progress: downloadModel.progress, index: Int(index) ?? 0)
            
            database?.commit()
            print("Running at \(muvistreamID)")
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
        print("DownloadStatusFromDB:-\(index)\(muvistreamID)\(downStatus)")
        
        self.downloadButton.tag = Int(index) ?? 0
        //self.downloadButton.setProgress(downloadModel.progress, animated: true)
        if downStatus == "Running"{
            if index != "nill" {
                self.refreshCellForIndex(progress: downloadModel.progress, index: Int(index) ?? 0,status: "Running")
            }
        }
        
    }
    
    func downloadRequestDidPaused(_ downloadModel: MZDownloadModel, index: Int) {
        print("downloadRequestDidPaused")
    }
    
    func downloadRequestDidResumed(_ downloadModel: MZDownloadModel, index: Int) {
        print("downloadRequestDidUpdateProgress")
    }
    
    func downloadRequestCanceled(_ downloadModel: MZDownloadModel, index: Int) {
        self.startedDownloading = false
        print("downloadRequestDidUpdateProgress")
    }
    
    func downloadRequestFinished(_ downloadModel: MZDownloadModel, index: Int) {
        
        print("Finish FIle :-\(downloadModel.fileName)")
        //add by durga  for access period
        let defaults = UserDefaults.standard
        var muvistreamID = ""
        let file = defaults.object(forKey: downloadModel.fileName + "MID") as! String
        let file1 = defaults.object(forKey: downloadModel.fileName + "SID") as! String
        
        //Add by durga to retrive all save file vale-31-05-2017
        
        
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        
        let database = FMDatabase(path: documents.path)
        
        
        /////////////
        self.changeStatusFromRunningToFinishDownloadInDB(downloadModel)
        self.checkPauseStatusInDB()
        
        //////////////////////////////////
        
        
        
        
        print("FileName-New:\(downloadModel.fileName)")
        //  self.callBufferLogs(mid: file, sid: file1, bandwidth: bandwidth, log_id: log_id,filename:downloadModel.fileName)//comment by durga but future
        
        
        
        
        defaults.removeObject(forKey: self.movieUrls.lastPathComponent ?? "")
       // defaults.removeObject(forKey: "sujit")
        defaults.synchronize()
        
        self.safelyDismissAlertController()
        self.startedDownloading = false
        if (updateTimer) != nil{
            updateTimer.invalidate()
        }
        if (checkTimer) != nil{
            checkTimer.invalidate()
        }
        downloadManager.presentNotificationForDownload("Ok", notifBody: "Download did completed")
        
        ////////////////////////
        
        self.saveFinishedDownloadDataFromDB()
        self.deleteFinishedDownloadFromDB()
        
        let docDirectoryPath : NSString = (MZUtility.baseFilePath as NSString).appendingPathComponent(file) as NSString
        let ac = URL(fileURLWithPath: docDirectoryPath as String)
        do{
            
            if let c = self.fileName
            {
                if self.fileName != nil && self.fileName == ""
                {
                    self.fileName = file
                }
            }
            self.csvFileFunc(index: index)
        }
        catch{}
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: MZUtility.DownloadCompletedNotif as String), object: docDirectoryPath)
       // self.generateNotification(self.actualUrl.lastPathComponent)
       // sujit
        self.generateNotification(self.movieUrls.lastPathComponent ?? "")
        
        
        
    }
    
    func downloadRequestDidFailedWithError(_ error: NSError, downloadModel: MZDownloadModel, index: Int) {
        self.safelyDismissAlertController()
        
        debugPrint("Error while downloading file: \(downloadModel.fileName)  Error: \(error)")
    }
    
    //Oppotunity to handle destination does not exists error
    //This delegate will be called on the session queue so handle it appropriately
    func downloadRequestDestinationDoestNotExists(_ downloadModel: MZDownloadModel, index: Int, location: URL) {
        
    }
}
