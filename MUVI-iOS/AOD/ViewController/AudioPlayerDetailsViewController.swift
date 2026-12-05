//
//  AudioDetailsViewController.swift
//  AudioMagicPlayer
//
//  Created by Muvi on 11/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit
import AudioPlayerManager
import MediaPlayer
import KFSwiftImageLoader
import NVActivityIndicatorView
import Alamofire
import MZDownloadManager


//===============AOD  Downloads===============

extension AudioPlayerDetailsViewController: MZDownloadManagerDelegate{
    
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
        print("Details Page Progress: \(downloadModel.progress)")
        
        //add by durga
        
        self.downloadModel = downloadModel
        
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
                    // self.dismiss(animated: true, completion: nil)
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
            let rs1 = try database?.executeQuery(query, values: ["Running","nill"])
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
        
        if downStatus == "Running"{
            if index == "nill" {
                if muvistreamID == self.contentListArray[0].movie_stream_uniq_id {
                    self.refreshCellForIndex(progress: downloadModel.progress,index: 2,status: downStatus)
                    //   self.downloadButton.setProgress(downloadModel.progress, animated: true)
                }
                else{
                    self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
                }
                //                self.refreshCellForIndex(progress: downloadModel.progress, index: Int(index) ?? 0,status: downStatus)
            }
        }
    }
    
    func downloadRequestDidPaused(_ downloadModel: MZDownloadModel, index: Int) {
        print("downloadRequestDidUpdateProgress")
    }
    
    func downloadRequestDidResumed(_ downloadModel: MZDownloadModel, index: Int) {
        print("downloadRequestDidUpdateProgress")
    }
    
    func downloadRequestCanceled(_ downloadModel: MZDownloadModel, index: Int) {
        self.startedDownloading = false
        print("downloadRequestDidUpdateProgress")
    }
    
    /// downloadRequestFinished : Status after download and request check
    ///
    /// - Parameters:
    ///   - downloadModel: MZDownloadModel
    ///   - index: Int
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
        self.downloadButton.isHidden = true
        
        
        //////////////////////////////////
        
        
        
        
        print("FileName-New:\(downloadModel.fileName)")
        //  self.callBufferLogs(mid: file, sid: file1, bandwidth: bandwidth, log_id: log_id,filename:downloadModel.fileName)//comment by durga but future
        
        
        
        //        if self.actualUrl.lastPathComponent != nil
        //        {
        //
        //           defaults.removeObject(forKey: self.actualUrl.lastPathComponent)
        //        }
        //defaults.removeObject(forKey: self.actualUrl.lastPathComponent)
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
        //        if let c = defaults.value(forKey: self.actualUrl.lastPathComponent)
        //        {
        //
        //            self.generateNotification(self.actualUrl.lastPathComponent)
        //        }
        
        
        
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
            
            
            
            try database?.executeUpdate("CREATE TABLE IF NOT EXISTS ShowDetails(filename text, permalink text, movieid integer NOT NULL PRIMARY KEY AUTOINCREMENT UNIQUE, moviedetails text,genre text, lastwatchtime text, showtime text, movieurl text, trailerurl text, censorrating text, cast text, tokenfile_path text,unique_id text,muvi_uniq_id text,user_id text,type text,studio_type text)", values: nil)
            try database?.executeUpdate("insert into ShowDetails (filename, permalink, moviedetails, genre, lastwatchtime, showtime, movieurl, trailerurl, censorrating, cast, tokenfile_path,unique_id,muvi_uniq_id,user_id,type,studio_type text) values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", values: [fullNameArr[0], self.muviUrl, self.story, self.genre, self.name, self.videoDurations, self.movieUrls, self.poster,"", "", filePathss,self.movie_stream_uniq_id,self.muvi_uniq_id,self.user_id,self.video_type,"AOD"])
            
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
    // MARK: - Data base check operations
    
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
        
        self.checkPauseStatusInDB()
        
    }
    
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
                self.movie_stream_uniq_id = (rs?.string(forColumn: "movieStreamUniqID"))!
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
        self.deleteFinishedDownloadFromDB()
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
    
    
    
    func downloadRequestDidFailedWithError(_ error: NSError, downloadModel: MZDownloadModel, index: Int) {
        self.safelyDismissAlertController()
        
        debugPrint("Error while downloading file: \(downloadModel.fileName)  Error: \(error)")
    }
    
    //Oppotunity to handle destination does not exists error
    //This delegate will be called on the session queue so handle it appropriately
    func downloadRequestDestinationDoestNotExists(_ downloadModel: MZDownloadModel, index: Int, location: URL) {
        /* let myDownloadPath = MZUtility.baseFilePath + "/Default folder"
         if !FileManager.default.fileExists(atPath: myDownloadPath) {
         try! FileManager.default.createDirectory(atPath: myDownloadPath, withIntermediateDirectories: true, attributes: nil)
         }
         let fileName = MZUtility.getUniqueFileNameWithPath((myDownloadPath as NSString).appendingPathComponent(downloadModel.fileName as String) as NSString)
         let path =  myDownloadPath + "/" + (fileName as String)
         try! FileManager.default.moveItem(at: location, to: URL(fileURLWithPath: path))
         debugPrint("Default folder path: \(myDownloadPath)")*/
    }
}

/////
//=======
class AudioPlayerDetailsViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate,ActionBarNavControllerDelegate {
    
    @IBOutlet weak var backImage: UIImageView!
    @IBOutlet weak var audioImage: UIImageView!
    
    //@IBOutlet weak var miniviewConstraintstobottom: NSLayoutConstraint!
    var mainPage:String = ""
    var contentListArray:[FeaturedContent] = [FeaturedContent]()
    var APICalledModelObject = Controller()
    var content_uniq_id:String = ""
    var stream_uniq_id:String = ""
    var Episodepermalink:String = ""
    var songName:String = ""
    var imges:String = ""
    var episodeDetailsArray:[EpisodeDetailsModel] = [EpisodeDetailsModel]()
    var UrlArray:String = ""
    var activityIndicator:NVActivityIndicatorView!
    var navController:ActionBarNavController!
    //add by durga
    // download Button
    var downloadButton:ACPDownloadView!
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
    // alert view controller
    let alertControllerViewTag: Int = 500
    // title array
    var titles:[DataCellData] = [DataCellData]()
    // current progress
    var downloadProgress:Float!
    // response checker
    let requestIdentifier = "Download Response"
    // movie name
    var movieName = ""
    // play trailer string
    var playTraier:String!
    // is playing from download file check
    var isPlayingFromDownloadedFiles = false
    // check for offline
    var isComingFromOffline = false
    // Variable used for getting count value
    var count = 0
    // Variable used for getting serial number value
    var series_number:String! = "1"
    var user_id:String = ""
    var ac = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    // login id check
    var isLogID: Bool = false
    var downloadModel : MZDownloadModel?
    var currentConnectivityType : ConnectivityType?
    
    @IBOutlet weak var progressView: UICircularSlider!
    
    @IBOutlet weak var headerMiniImage: UIImageView!
    @IBOutlet weak var headerbackgroundImage: UIImageView!
    @IBOutlet weak var gifImage: UIImageView!
    @IBOutlet weak var miniViewTouchableView: UIView!
    @IBOutlet weak var controlView: UIView!
    @IBOutlet weak var nextFunc: UIButton!
    @IBOutlet weak var playPauseButton: UIButton!
    @IBOutlet weak var previousButton: UIButton!
    @IBOutlet weak var slider: UISlider!
    @IBOutlet weak var sliderEndTime: UILabel!
    @IBOutlet weak var sliderStartTime: UILabel!
    @IBOutlet weak var detailsPageUrl: UILabel!
    @IBOutlet weak var detailsPageTitlw: UILabel!
    
    @IBOutlet weak var Audiogenre: UILabel!
    @IBOutlet weak var tableView: UITableView!
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var permalink:String = ""
    
    var sessionId:String = ""
    var name:String = ""
    var posterUrl:String = ""
    var story:String = ""
    var genre:String = ""
    var muviUrl:String = ""
    var menuShow = false
    var poster:String = ""
    var videoDurations:String = ""
    var movieUrls:String = ""
    var movie_stream_uniq_id:String = ""
    var muvi_uniq_id:String = ""
    var video_type:String = ""
    
    var listsModelArray:[listsModel] = [listsModel]()
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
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
        print("Update progress")
        if isDownloading == 0
        {
            let defaults = UserDefaults.standard
            if let c = defaults.value(forKey: self.actualUrl.lastPathComponent)
            {
                print("Inside progress")
                defaults.set(downloadProgress, forKey: self.actualUrl.lastPathComponent)
            }
        }
        else{
            
        }
        
    }
    
    //////
    
    ////////
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: NVActivityIndicatorType(rawValue: 3), color: UIColor.toast())
        
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.size.width/2, y: UIScreen.main.bounds.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
//        if UIDevice.current.userInterfaceIdiom == .pad {
//             self.miniviewConstraintstobottom.constant = 8
//        }
//        else if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 || UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus || UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S {
//
//             self.miniviewConstraintstobottom.constant = 5
//        }
//        else{
//             self.miniviewConstraintstobottom.constant = 50
//        }
        //navigationController?.navigationBar.barStyle = UIColor.navBarColor()
        navigationController?.navigationBar.backgroundColor = UIColor.navBarColor()
        if let con = UserDefaults.standard.string(forKey: "posterUrl")
        {
            self.headerbackgroundImage.loadImage(urlString: con)
            self.headerMiniImage.loadImage(urlString: con)
        }
        else
        {
            self.headerbackgroundImage.loadImage(urlString: self.posterUrl)
            self.headerMiniImage.loadImage(urlString: self.posterUrl)
        }
        self.headerbackgroundImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
        self.headerbackgroundImage.contentMode = UIView.ContentMode.scaleToFill//scaleAspectFit
        
        do {
            try
                 AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
            
        }
        catch {
            // report for an error
        }
        self.headerMiniImage.layer.cornerRadius = self.headerMiniImage.frame.height / 2
        self.headerMiniImage.clipsToBounds = true
        
        // Do any additional setup after loading the view.
        self.view.backgroundColor = UIColor.headerColor()//ContentBackground()
        
        //player setun here
        self.initPlaybackTimeViews()
        self.updateButtonStates()
        
        // Listen to the player state updates. This state is updated if the play, pause or queue state changed.
        AudioPlayerManager.shared.addPlayStateChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
            self?.updateButtonStates()
            self?.updateSongInformation(with: track)
        })
        // Listen to the playback time changed. Thirs event occurs every `AudioPlayerManager.PlayingTimeRefreshRate` seconds.
        AudioPlayerManager.shared.addPlaybackTimeChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
            self?.updatePlaybackTime(track)
        })
        
        //enable playPause button here
        self.playPauseButton.isEnabled = true
      
        
        //uibarbuttonItem
        let bakButton:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"back_icon"), style: .plain, target: self, action: #selector(self.dismissView))
        
        // self.getContentList()
        var search:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"searchnew"), style: .plain, target: self, action: #selector(self.searchFunc))
        
       // var optionMenu:UIBarButtonItem = UIBarButtonItem(image: UIImage(named:"option"), style: .plain, target: self, action: #selector(self.optionMenuFunc))
        
     //   self.navigationItem.rightBarButtonItem = optionMenu
        
        //Touchable MiniView
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.miniViewTouchableView.addGestureRecognizer(tap)
        
        let tappMainAudioPage:UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissprogressView))
        tappMainAudioPage.delegate = self
        self.view.addGestureRecognizer(tappMainAudioPage)
        
        
        let logo = UIImage(named: "logo")
        let imageViews = UIImageView(image:logo)
        
        //hide logo from audio page and set selected MP3 name
//        self.navigationItem.title = self.appd.nameAudioPlaerPage
        
        
        self.navigationItem.leftBarButtonItems = [bakButton]
        
//        if UserDefaults.standard.string(forKey: "comingNow") == "true"
//        {
        
            //tableViewcell register here
        if let tblView = self.tableView
        {
            self.tableView.register(UINib(nibName:"AudioTableViewCell",bundle:nil), forCellReuseIdentifier: "AudioTableViewCell")
            self.tableView.register(UINib(nibName:"ListingPageTableViewCell",bundle:nil), forCellReuseIdentifier: "ListingPageTableViewCell")
            
            self.tableView.delegate = self
            self.tableView.dataSource = self
            
            self.tableView.reloadData()
            //episode multipart API called here
            if UserDefaults.standard.string(forKey: "Episodepermalink") != ""
            {
                self.selectedIndexPath = Int(UserDefaults.standard.string(forKey: "indexValue")!)!
                //                self.episodeDetails()
            }
            else if self.appd.myPlayListvalueChecked == "true" || self.appd.myPlayListvalueChecked == "show"
            {
                //                self.AudioUserPlayListDetailFunc()
            }
        }
        
//        }
//        if self.appd.playAll == true
//        {
//            self.episodeDetails()
//        }
       
     
        self.progressView.isContinuous = true
        self.progressView.minimumTrackTintColor = UIColor.buttonColor()
        self.progressView.maximumTrackTintColor = UIColor.gray
        self.progressView.thumbTintColor = UIColor.white
        
        self.progressView.addTarget(self, action: #selector(self.progressViewTouchFunc), for: .touchUpInside)
        
       
        
        //activity hide and show 
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        
        //slidet time font color here
        self.sliderStartTime.textColor = UIColor.whiteTitleColor()
        self.sliderEndTime.textColor = UIColor.whiteTitleColor()
        
        //set Actionbar In navigationbar controller
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        //TapGesture for HideNavigationBar
        var tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.tappedGesture))
        tapGesture.delegate = self
        tapGesture.numberOfTapsRequired = 1
        tapGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapGesture)
        self.isPlay = self.appd.isPlaying
        
        self.slider.addTarget(self, action: #selector(onSliderValChanged(slider:event:)), for: .valueChanged)
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Woody Shaw - Stream Music" || targetName == "BeatsRX"{
            if let c = self.backImage{
            self.backImage.isHidden = true
            self.view.backgroundColor = UIColor.ContentBackground()
            self.playPauseButton.backgroundColor = UIColor.clear
                
            }
            else{
                  self.playPauseButton.backgroundColor = UIColor.buttonColor()
            }
        }
        //check durga
    }
    override func viewDidAppear(_ animated: Bool) {
        navigationController?.navigationBar.isTranslucent = false
       // navigationController?.navigationBar.barStyle = .black
    }
    //==========AoD=======
    
    func refreshCellForIndex(progress: Float, index: Int, status: String) {
        let indexPath = IndexPath.init(row: index, section: 4)
        let cell = self.tableView.cellForRow(at: indexPath)
        if let cell = cell {
            let downloadCell = cell as! PravachanDetailsCell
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
    
    //======
    @objc func onSliderValChanged(slider: UISlider, event: UIEvent) {
        if let touchEvent = event.allTouches?.first {
            switch touchEvent.phase {
            case .began:
                break;
            case .moved:
                break;
            case .stationary:
                break;
            case .ended:
                guard let _newProgress = self.progressView?.value else {
                    return
                }
                AudioPlayerManager.shared.seek(toProgress: _newProgress)
            default:
                break
            }
        }
    }
    @objc func dismissprogressView()
    {
        self.navController.hideDropDownMenu()
    }
    
    @objc func optionMenuFunc()
    {

        if self.menuShow == false
        {
            UserDefaults.standard.set("yes", forKey: "player")
            UserDefaults.standard.synchronize()
            
            /*if UserDefaults.standard.string(forKey: "myFav") == "1"
            {
                if UserDefaults.standard.string(forKey: "isPlayList") == "1"
                {
                    self.navController.setMenuList(["My Playlist","My favorite","Clear Queue"])
                }
                else
                {
                    self.navController.setMenuList(["My favorite","Clear Queue"])
                }
                
            }
            else
            {
                if UserDefaults.standard.string(forKey: "isPlayList") == "1"
                {
                    self.navController.setMenuList(["My Playlist","Clear Queue"])
                }
                else
                {
                    self.navController.setMenuList(["Clear Queue"])
                }
            }*/
            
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
            optionMenus.append(UserDefaults.standard.string(forKey: "clear_queue")!)
            self.navController.setMenuList(optionMenus)
            self.navController.showDropDownMenu()
            self.menuShow = true
        }
        else
        {
            self.navController.hideDropDownMenu()
            self.menuShow = false
        }

    }
    
    
//    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
//        return true
//    }
    func gestureRecognizer(gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWithGestureRecognizer otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if self.menuShow == true{
            return true
        }
        return false
    }
    
    @objc func tappedGesture()
    {
        self.navController.hideDropDownMenu()
        self.menuShow = false
    }
    
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
    }
    
    @objc func hideMiniView()
    {
        AudioPlayerManager.shared.stop()
    }
    
    @objc func dismissKeyboard()
    {
        var def = UserDefaults.standard
        
        def.setValue(self.appd.posterUrl, forKey: "posterUrl")
        def.setValue(self.appd.nameAudioPlaerPage, forKey: "name")
        if self.genre == "null"
        {
            def.setValue("", forKey: "genre")
        }else{
            def.setValue(self.genre, forKey: "genre")
        }
        def.setValue("true", forKey: "comingNow")
        def.set(self.Episodepermalink, forKey: "Episodepermalink")
        def.set(self.selectedIndexPath, forKey: "indexValue")
        
        def.synchronize()
        
        let initialViewCotroller = AudioPlayerDetailsViewController(nibName: "AudioDetailsWithTableView", bundle: nil)
        
        initialViewCotroller.miniViewComeing = "no"
        
        
        let transition = CATransition()
        transition.duration = 0.3
        transition.type = CATransitionType.push
        //kCATransitionFromRight
        transition.subtype = CATransitionSubtype.fromTop
        view.window!.layer.add(transition, forKey: kCATransition)
        
        var navBAr = ActionBarNavController(rootViewController: initialViewCotroller)
        
        self.present(navBAr, animated: false, completion: nil)
        
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        
        if(touch.view!.isDescendant(of: self.playPauseButton))
        {
            return false
        }
        if self.miniViewComeing == "no"{
             if (touch.view!.isDescendant(of: self.tableView))
            {
                return false
            }
        }
        else{
            return true
        }
        return true
    }
    
    @objc func searchFunc()
    {
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        var destination = SearchViewController(nibName: "SearchViewController", bundle: nil)
        
        if let con = UserDefaults.standard.string(forKey: "posterUrl")
        {
            destination.posterUrl = con
        }
        
        if let con = UserDefaults.standard.string(forKey: "name")
        {
            destination.name = con
        }
        
        if let con = UserDefaults.standard.string(forKey: "genre")
        {
            destination.genre = con
        }
        
        var navBAr = ActionBarNavController(rootViewController: destination)
        
        self.present(navBAr, animated: false, completion: nil)
        
    }
    
    var miniViewComeing:String = ""
    
    @objc func dismissView()
    {
        UserDefaults.standard.set("no", forKey: "player")
        UserDefaults.standard.synchronize()
        self.dismiss(animated: false, completion: nil)
        
    }
    deinit {
        // Stop listening to the callbacks
        AudioPlayerManager.shared.removePlayStateChangeCallback(self)
        AudioPlayerManager.shared.removePlaybackTimeChangeCallback(self)
    }
    
    func initPlaybackTimeViews() {
        self.slider.value = 0.0
        self.slider.maximumValue = 1.0
        self.sliderStartTime.text = "0:00"
        self.sliderEndTime.text = "0:00"
        self.slider.setThumbImage(UIImage(named:"slider"), for: .normal)
        self.slider.maximumTrackTintColor = UIColor.gray
        self.slider.minimumTrackTintColor = UIColor.buttonColor()
       
    }
    
    func updateButtonStates() {
        
        self.previousButton.isEnabled = AudioPlayerManager.shared.canRewind()
        
        if self.miniViewComeing == "no"
        {
            let imageName = (AudioPlayerManager.shared.isPlaying() == true ? "pause" : "play1")
            self.playPauseButton.setImage(UIImage(named: imageName), for: UIControl.State())
        }else{
            let imageName = (AudioPlayerManager.shared.isPlaying() == true ? "miniPause" : "miniPlay")
            self.playPauseButton.setImage(UIImage(named: imageName), for: UIControl.State())
        }
        
        if self.appd.currentQueue.count > 1
        {
            if self.appd.currentIndex == self.appd.currentQueue.count - 1
            {
                self.nextFunc.isEnabled = false
            }
            else
            {
                self.nextFunc.isEnabled = true
            }
            if self.appd.currentIndex == 0
            {
                self.previousButton.isEnabled = false
            }
            else
            {
                self.previousButton.isEnabled = true
            }
            
        }
        
        else{
            self.nextFunc.isEnabled = false
            self.previousButton.isEnabled = false
        }
        
    }
    

    var notPlaying: Bool = false
    func updateSongInformation(with track: AudioTrack?) {
        
      //  self.detailsPageUrl?.text = "\((track?.nowPlayingInfo?[MPMediaItemPropertyTitle] as? String) ?? "-")"
      
        //self.appd.nameAudioPlaerPage//"\((track?.nowPlayingInfo?[MPMediaItemPropertyAlbumTitle] as? String) ?? "-")"
        
        if self.appd.currentIndex >= self.appd.currentQueue.count
        {
            return
        }
        
        self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
        self.detailsPageTitlw?.text = self.appd.currentQueue[self.appd.currentIndex].name
        self.appd.posterUrl = self.appd.currentQueue[self.appd.currentIndex].posterUrl
        self.headerbackgroundImage.kf.setImage(with: URL(string: self.appd.currentQueue[self.appd.currentIndex].posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
            self.headerbackgroundImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.headerbackgroundImage.contentMode = UIView.ContentMode.scaleToFill
        }
        self.headerMiniImage.kf.setImage(with: URL(string: self.appd.currentQueue[self.appd.currentIndex].posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
            
        }
        print("CQ Count: \(self.appd.currentQueue.count), Current Index: \(self.appd.currentIndex), Current Text: \(self.appd.currentQueue[self.appd.currentIndex].name)")
        
        // self.artistLabel?.text = "\((track?.nowPlayingInfo?[MPMediaItemPropertyArtist] as? String) ?? "-")"
        
        print("infofofo:- \(track?.nowPlayingInfo?[MPMediaItemPropertyTitle])")
        print("Url: \(track?.playerItem)")
        self.updatePlaybackTime(track)
        
        self.nextFunc.isEnabled = ((self.appd.currentIndex == self.appd.currentQueue.count - 1) ? false: true)
       
        self.previousButton.isEnabled = ((self.appd.currentIndex == 0) ? false: true)
        
        if AudioPlayerManager.shared.isPlaying()
        {
            self.appd.isPlaying =  true
            if self.appd.isRestarted{
                self.appd.isRestarted = false
            }
            if self.appd.playRestartedAfterClearQueue{
                self.appd.playRestartedAfterClearQueue = false
            }
            
            if self.appd.isSelectFromQueue || self.appd.playAllPlayList{
                
                if track != nil
                {
//                    if currentTrack.currentProgress() > 0.01
//                    {
//                        self.appd.isSelectFromQueue = false
//                    }
                    self.appd.isSelectFromQueue = false
                    self.appd.playAllPlayList = false
                    
                }
            }
            
           
        }
        if AudioPlayerManager.shared.isPlaying() == false{
            
            if self.nextFunc.isSelected || self.previousButton.isSelected
            {
                self.nextFunc.isSelected = false
                self.previousButton.isSelected = false
            }
            else
            {
                
                if self.appd.currentIndex < self.appd.currentQueue.count - 1
                {
                    self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
                    
                    if self.appd.isSelectFromQueue || self.appd.playAllPlayList{
                        
                        return
                    }
                    
                    if !self.appd.isPlaying
                    {
                        return
                    }
                    if !self.isPlay
                    {
                        return
                    }
                    if track != nil
                    {
                        if self.appd.isRestarted{
                            AudioPlayerManager.shared.play()
                            return
                        }
                        if self.appd.playRestartedAfterClearQueue{
                            AudioPlayerManager.shared.play()
                            return
                        }
                        self.appd.currentIndex += 1
                        print("index: \(self.appd.currentIndex)")
                        let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
                        self.appd.content_uniq_id = currentTrack.uniq_id
                        self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
                        
                        self.appd.isPlaying = false
                        AudioPlayerManager.shared.stop()
                        self.isContentAuthorized()
                    }
                    
                    //                    }
                    
                }
                
                
            }
            
        }
        
    }

    func updateTracks()
    {
        if self.appd.currentIndex <= self.appd.currentQueue.count - 1
        {
            self.appd.nameAudioPlaerPage = self.appd.currentQueue[self.appd.currentIndex].name
            
            if self.appd.isSelectFromQueue || self.appd.playAllPlayList{
                
                return
            }
            
            if !self.appd.isPlaying
            {
                return
            }
            if !self.isPlay
            {
                return
            }
            
           
            print("index: \(self.appd.currentIndex)")
            let currentTrack = self.appd.currentQueue[self.appd.currentIndex]
            self.appd.content_uniq_id = currentTrack.uniq_id
            self.appd.stream_uniq_id = currentTrack.movieStreamUniqID
            
            self.appd.isPlaying = false
            AudioPlayerManager.shared.stop()
            self.isContentAuthorized()
   
        }
    }
    
    func updatePlaybackTime(_ track: AudioTrack?) {
        
        self.sliderStartTime.text = track?.displayablePlaybackTimeString() ?? "0:00"
        self.sliderEndTime.text = track?.displayableDurationString() ?? "0:00"
        self.slider.value = track?.currentProgress() ?? 0
        self.progressView.value = track?.currentProgress() ?? 0
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    //func here
    var isPlay:Bool = false
    @IBAction func playPauseFunc(_ sender: Any) {
        
        if AudioPlayerManager.shared.isPlaying()
        {
            self.appd.isPlaying = false
            self.isPlay = false
            self.playPauseButton.setImage(UIImage(named:"play"), for: .normal)
        }
        else
        {
            self.appd.isPlaying = true
            self.isPlay = true
            self.playPauseButton.setImage(UIImage(named:"pause"), for: .normal)
        }
       
        
        AudioPlayerManager.shared.togglePlayPause()
    }
    
    @IBAction func nextFunc(_ sender: Any) {
        

            if self.appd.currentIndex < self.appd.currentQueue.count - 1
            {
                self.appd.currentIndex += 1
                self.nextFunc.isSelected = true
                self.updateTracks()
            }
        
        
    }
    
    @IBAction func preFunc(_ sender: Any) {
        
//
        if (self.appd.currentIndex >= 1)
        {
            self.appd.currentIndex -= 1
            self.nextFunc.isSelected = true
            self.updateTracks()
        }
      
    
        
        
        
        
    }
    
    @objc func progressViewTouchFunc()
    {
//        guard let _newProgress = self.progressView?.value else {
//            return
//        }
//        AudioPlayerManager.shared.seek(toProgress: _newProgress)
    }
    
    @IBAction func sliderFunc(_ sender: Any) {
        
        guard let _newProgress = self.slider?.value else {
            return
        }
        
        AudioPlayerManager.shared.seek(toProgress: _newProgress)
    }
    
    @IBAction func hideDetailsPageFunc(_ sender: Any) {
        
        self.dismiss(animated: false, completion: nil)
        
    }
    override func viewWillAppear(_ animated: Bool) {
        
        self.navigationController?.navigationBar.tintColor = UIColor.white
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        self.detailsPageTitlw.text = self.appd.nameAudioPlaerPage//self.name
        self.Audiogenre.text = self.genre
        
        self.miniViewTouchableView.backgroundColor = UIColor.appbackgroundColor()
        
        print("gggg:- \(self.genre)")
        
    }
    
    //tableView outler and func sritten here
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        
        return self.appd.currentQueue.count
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        //let cell = tableView.dequeueReusableCell(withIdentifier: "AudioTableViewCell", for: indexPath) as! AudioTableViewCell
//        if indexPath.section == 0
//        {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ListingPageTableViewCell", for: indexPath) as! ListingPageTableViewCell
            cell.selectionStyle = .none
        
        
        
        cell.songName.font = UIFont.lblNormal().withSize(15)
        cell.images.loadImage(urlString: self.appd.currentQueue[indexPath.row].posterUrl)
        cell.images.contentMode = UIView.ContentMode.scaleAspectFill
        cell.songName.text = self.appd.currentQueue[indexPath.row].name
        cell.ganre.text = self.appd.castName.joined(separator: ",")
//        cell.singerName.text = self.appd.castName.joined(separator: ",")
        cell.optionButton.isHidden = true
        cell.bottomView.isHidden = false
        cell.images.clipsToBounds = true
        if UserDefaults.standard.string(forKey: "isLoginAvail") == "0"{
            
            cell.downloadButton.isHidden = true
        }
        else{
            
            if UserDefaults.standard.string(forKey: "isOfflineEnable") == "1" && UserDefaults.standard.string(forKey: "isLoginAvail") == "1" {
                 cell.downloadButton.isHidden = true
//                if self.mainContentEpisode[indexPath.row].download_status == 1
//                {
//                    if self.checkIfFileExistInOffline(index: indexPath.row)
//                    {
//                        cell.downloadButton.isHidden = true
//                    }
                }
        }
        
        return cell
//        }
//        return UITableViewCell()
    }
    
    var selectedIndexPath:Int = 0
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        self.selectedIndexPath = indexPath.row
        
        self.appd.currentIndex = indexPath.row
        self.appd.isSelectFromQueue = true
        self.appd.playAll = false
      
       self.appd.selectedIndex = indexPath.row
        self.appd.content_uniq_id =  self.appd.currentQueue[indexPath.row].uniq_id
        self.appd.stream_uniq_id =  self.appd.currentQueue[indexPath.row].movieStreamUniqID
        self.appd.nameAudioPlaerPage = self.appd.currentQueue[indexPath.row].name
        
        
//        self.headerbackgroundImage.loadImage(urlString: self.appd.currentQueue[indexPath.row].posterUrl)
//        self.headerMiniImage.loadImage(urlString: self.appd.currentQueue[indexPath.row].posterUrl)
        
        print("Content uniq id, Stream_uniq_id: \(self.appd.content_uniq_id, self.appd.stream_uniq_id)")
        
        self.tableView.reloadData()
        
        AudioPlayerManager.shared.stop(clearQueue: true)
        if self.isInternetAvailable{
        self.isContentAuthorized()
        }else{
            self.activityIndicator.stopAnimating()
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func isContentAuthorized()
    {
        
        
        self.activityIndicator.startAnimating()
            self.APICalledModelObject.checkPPVSubscription(["authToken": self.appd.authToken, "user_id": UserDefaults.standard.object(forKey: "id") as? String ?? "", "movie_id":self.appd.content_uniq_id, "season_id":"1", "episode_id":self.appd.stream_uniq_id,"purchase_type":"show","country":UserDefaults.standard.object(forKey: "countryRestrictionValue") as? String ?? ""], url: appd.appBaseUrl + "isContentAuthorized") { (success: Bool, msg: String,_ data:PPVCheckModel) -> () in
            self.activityIndicator.stopAnimating()
            DispatchQueue.main.async {
                
                
                if (!success)
                {
                    if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                    {
                        self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast())
                        
                    }else{
                        self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast())
                        
                    }
                    
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
                    
                }else
                    
                {
                    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
                    print(targetName)
                    if data.code == 429{
                        self.getVideoDetails()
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
                    else if(data.code ?? 0 == 427){
                        
                        
                        var msg = UserDefaults.standard.string(forKey: "content_not_available_in_your_country") ?? "This video is not allowed to play in your country."
                        if targetName == "Aeon Audio" || targetName == "Health Journeys" {
                            
                            self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
                        }
                        else{
                            self.showPurchaseAlert(code: data.code ?? 0)
                        }
                        
                        
                    }
                    else if(data.code ?? 0 == 428){
                        
                        var msg = UserDefaults.standard.string(forKey: "crossed_max_limit_of_watching") ?? "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content."
                        if targetName == "Aeon Audio" || targetName == "Health Journeys" {
                            
                            self.getMonetizationDetails(desc:msg,code:data.code ?? 0)
                        }
                        else{
                            self.showPurchaseAlert(code: data.code ?? 0)
                        }
                        
                    }
                    else if (data.code ?? 0 == 431){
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
    
    //////////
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
    
    ////////////
    
    func getVideoDetails()
    {
        
        //        self.appD.videoUrl.removeAll()
        
       self.activityIndicator.startAnimating()

        self.APICalledModelObject.getVideoDetailsApi(["authToken":self.appd.authToken,"content_uniq_id":self.appd.content_uniq_id,"stream_uniq_id":self.appd.stream_uniq_id], url: self.appd.appBaseUrl + "getVideoDetails")
        {
            (success:Bool, msg:String, _ data:VideoDetailsModel ) ->() in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                if (!success)
                {
                    
                    //                var alert = UIAlertView(title: "Alert!", message: msg, delegate: self, cancelButtonTitle: "Ok")
                    //                alert.show()
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.red)
                    
                }else
                {
                    print("self.appD.videoUrl")
                    print(self.appd.videoUrl.count)
                    print(self.appd.videoUrl)
                    
                    
                    AudioPlayerManager.shared.addPlaybackTimeChangeCallback(self, callback: { [weak self] (track: AudioTrack?) in
                        self?.updatePlaybackTime(track)
                    })
                    
                    AudioPlayerManager.shared.play(urlString: data.videoUrl ?? "")
                    //AudioPlayerManager.shared.play(url: URL(string: videoUrl))
  
                    
                }
            }
        }
    }
    
    var currentUrlString = ""
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if UIDevice.current.userInterfaceIdiom == .pad
        {
            return 80
        }
        return 60
    }
    /// checkForDownload : function for Checking Download
    /// - Returns: Void
    func checkForDownload()
    {
        var muvistreamID = ""
        var currentStatus = ""
        var v_url = ""
        var file_name = ""
        print("Count of Download:- \(self.downloadManager.downloadingArray.count)")
        
        var arry = self.downloadManager.downloadingArray
        
        
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        
        let database = FMDatabase(path: documents.path)
        
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            
            let query = "SELECT * FROM CurrentDownloadDetails WHERE currentStatus = ?"
            //for running download, update progress
            let rs1 = try database?.executeQuery(query, values: ["Running"])
            while (rs1?.next())! {
                
                currentStatus = (rs1?.string(forColumn: "currentStatus"))!
                v_url = (rs1?.string(forColumn: "movieurl"))!
                file_name = (rs1?.string(forColumn: "fileName"))!
                //fileName
                
                
            }
            
            
            database?.commit()
            print("Running at \(muvistreamID)")
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
        
        for index:Int in 0  ..< arry.count {
            let model = arry[index]
            print("Here\(model.fileName)")
            if v_url != nil {
                let url = URL(string: v_url)
                if model.fileName! == file_name{
                    
                    self.download_index = index
                    
                }
                else{
                    self.isDownloading = 0
                }
            }
        }
        
        if currentStatus == "Running"{
            checkTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.checkupdateProgress), userInfo: "", repeats: true);
            //             self.refreshCellForIndex(progress: Float(currentDownloadProgress) ?? 0.0, index: Int(index) ?? 0,status: "FINISH")
        }
        
        
    }
    
    // Checking progress of download
    @objc func checkupdateProgress(_ timer:Timer)
    {
        var currentDownloadProgress = ""
        var muvistreamID = ""
        var season = ""
        var index = ""
        var downStatus = ""
        var arry = self.downloadManager.downloadingArray
        let defauls = UserDefaults.standard
        /////////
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
                currentDownloadProgress = rs1?.string(forColumn: "downloadProgress") ?? ""
            }
            
            database?.commit()
            print("Running at \(muvistreamID)")
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        //  NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        
        database?.close()
        //  self.downloadButton.setProgress( Float(currentDownloadProgress) ?? 0.0, animated: true)
        self.refreshCellForIndex(progress: Float(currentDownloadProgress) ?? 0.0, index: Int(index) ?? 0,status: "Running")
        if Float(currentDownloadProgress) ?? 0.0  > Float(0.95){
            timer.invalidate()
            self.refreshCellForIndex(progress: Float(currentDownloadProgress) ?? 0.0, index: Int(index) ?? 0,status: "FINISH")
            //                let defaults = UserDefaults.standard
            //                defaults.removeObject(forKey: self.actualUrl.lastPathComponent)
            //                defaults.synchronize()
            return
        }
        
        
    }
    
    func episodeDetails()
    {
        if Reachability.isConnectedToNetwork() == true{
            
            self.episodeDetailsAPI(["authToken":self.appd.authToken,"permalink":UserDefaults.standard.string(forKey: "Episodepermalink")!], url: self.appd.appBaseUrl + "episodeDetails")
            {
                (success:Bool, msg:String) ->() in
                
                DispatchQueue.main.async {
                    
                    
                    if (!success)
                    {
                        if let con = UserDefaults.standard.string(forKey: "required_data_not_found")
                        {
                            var alert = UIAlertView(title: UserDefaults.standard.string(forKey: "alert"), message: con, delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                            alert.show()
                            
                        }else{
                            var alert = UIAlertView(title: "Alert!", message: msg, delegate: self, cancelButtonTitle: "Ok")
                            alert.show()
                        }
                        
                    }else
                    {
                        self.checkForDownload()
                        self.tableView.reloadData()
                    }
                }
            }
        }
        else
        {
            if let con = UserDefaults.standard.string(forKey: "alert")
            {
                var alert = UIAlertView(title: con, message: UserDefaults.standard.string(forKey: "no_internet_connection"), delegate: self, cancelButtonTitle: UserDefaults.standard.string(forKey: "btn_ok"))
                alert.show()
                
            }else{
                var alert = UIAlertView(title: "Alert!", message: "No internet connection.Please try again.", delegate: self, cancelButtonTitle: "Ok")
                alert.show()
            }
        }
    }
    
    func episodeDetailsAPI(_ pa:Dictionary<String,String>,url:String, postCompleted:@escaping (_ success:Bool, _ msg:String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        var session = URLSession.shared
        var error:NSError!
        
        request.setValue(pa["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(pa["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(self.appd.country, forHTTPHeaderField: "country")
        var task = session.dataTask(with: request, completionHandler: {data, responds, error -> Void in
            
            // var strData = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
            // print("episodeDetailsAPI: \(strData)")

            var json:NSDictionary!
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as! NSDictionary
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
                
              //  self.episodeName = json["name"] as! String
              //  self.item_count = json["item_count"] as! String
                self.content_uniq_id = json["muvi_uniq_id"] as! String
                
                var episode:NSArray = json["episode"] as! NSArray
                
                for index:Int in 0 ..< episode.count
                {
                    var dict:NSDictionary = episode[index] as! NSDictionary
                    
                    var movie_stream_uniq_id:String = ""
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
                    
                    var episodeDetailsArray:EpisodeDetailsModel = EpisodeDetailsModel(movie_stream_uniq_id: movie_stream_uniq_id, episode_title: episode_title, series_number: series_number, episode_date: episode_date, episode_story: episode_story, poster_url: poster_url,video_duration:video_duration, movie_stream_id: movie_stream_id)
                    
                    self.episodeDetailsArray.append(episodeDetailsArray)
                    
                }
                
                postCompleted(true, json["msg"] as! String)
            }
            else
            {
                postCompleted(false, json["status"] as! String)
            }
            
        })
        task.resume()
    }

    
    func getContentList()
    {
        
        
        print("called getConetntList")
        
        self.calledGetContentLIst(["authToken":self.appd.authToken,"permalink":self.Episodepermalink], url: self.appd.appBaseUrl + "getContentList")
        {
            (Success:Bool, msg:String) -> () in
            
            
            
            if (!Success)
            {
                var alert = UIAlertView(title: "Alert!", message: msg, delegate: self, cancelButtonTitle: "Ok")
                alert.show()
                
            }
            else
            {
                DispatchQueue.main.async {
                    
                    self.tableView.reloadData()
                }
            }
        }
    }
    func calledGetContentLIst(_ params:Dictionary<String, String>, url:String, postCompleted:@escaping (_ Success:Bool, _ msg:String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        var session = URLSession.shared
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(self.appd.country, forHTTPHeaderField: "country")
        var task = session.dataTask(with: request, completionHandler:{ Data, respond, errno -> Void in
            
            var json:NSDictionary!
            
            do {
                
                json = try JSONSerialization.jsonObject(with: Data!, options: .mutableLeaves) as! NSDictionary
                
            }catch
            {
                //nserror
            }
            var code = json["status"] as! Int
            if code != 200
            {
                postCompleted(false, json["msg"] as! String)
            }
            else{
                
                var movieList:NSArray = json["movieList"] as! NSArray
                
                for index:Int in 0 ..< movieList.count
                {
                    var dict:NSDictionary = movieList[index] as! NSDictionary
                    
                    var movie_stream_uniq_id:String = ""
                    var muvi_uniq_id:String = ""
                    var permalink:String = ""
                    var name:String = ""
                    var poster_url:String = ""
                    var genre:String = ""
                    
                    if let con = dict["movie_stream_uniq_id"] as? String
                    {
                        movie_stream_uniq_id = con
                    }
                    else
                    {
                        movie_stream_uniq_id = ""
                    }
                    
                    if let con = dict["muvi_uniq_id"] as? String
                    {
                        muvi_uniq_id = con
                    }else
                    {
                        muvi_uniq_id = ""
                    }
                    
                    if let con = dict["permalink"] as? String
                    {
                        permalink = con
                    }else
                    {
                        permalink = ""
                    }

                    if let con = dict["name"] as? String
                    {
                        name = con
                    }else
                    {
                        name = ""
                    }
                    
                    if let con = dict["poster_url"] as? String
                    {
                        poster_url = con
                    }else
                    {
                        poster_url = ""
                    }

                    if let directo = dict["genre"] as? String
                    {
                        genre = directo
                        var genSt = genre.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
                        genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
                        genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
                        genre = genSt
                        
                    }
                    else
                    {
                        genre = ""
                    }
                    
                    var contentList:FeaturedContent = FeaturedContent(movie_stream_uniq_id: movie_stream_uniq_id, muvi_uniq_id: muvi_uniq_id, permalink: permalink, name: name, poster_url: poster_url, url: "", genre: genre, content_types_id: "",banner:"", movie_stream_id: "", is_episode: "",is_favorite:0)
                    
                    self.contentListArray.append(contentList)
                    
                }
                postCompleted(true, json["msg"] as! String)
            }
        })
        task.resume()
    }
    
    func AudioUserPlayListDetailFunc()
    {
        self.activityIndicator.startAnimating()
        
        self.APICalledModelObject.AudioUserPlayListDetail(["authToken":self.appd.authToken,"user_id":UserDefaults.standard.string(forKey: "id")!,"list_id":self.appd.list_id], url: self.appd.appBaseUrl + "AudioUserPlayListDetail")
        {
            (success:Bool, msg:String,data:[listsModel]) -> () in
            
            DispatchQueue.main.async {
                
                self.activityIndicator.stopAnimating()
                
                if (!success)
                {
                    //errror
                }else
                {
                    self.listsModelArray = data
                    self.tableView.reloadData()
                }
            }
        }
    }
}

extension AudioPlayerDetailsViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.menuShow = false
            self.activityIndicator.startAnimating()
        }
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        self.currentConnectivityType = status
    }
    
    
}
