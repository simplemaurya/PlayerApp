//
//  OfflineViewController.swift
//  Gianttest
//
//  Created by Muvi on 26/12/16.
//  Copyright © 2016 Arun. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK
//import NVActivityIndicatorView
class OfflineViewController:UIViewController, GCKSessionManagerListener,GCKGenericChannelDelegate
{
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
        print("Called up\(message)")
        
        //        if let cons = message as? NSDictionary
        //        {
        //            var con = cons["video_log_id"] as! String
        //            self.log_id = con
        //            self.log_band_id = cons["bandwidth_log_id"] as! String
        //        }
        //
        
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
    /// Player variable use to play video
    // var player : BMPlayer!
    // bar button
    var button2: UIBarButtonItem!
    // for app deligate
    let appD = UIApplication.shared.delegate as! AppDelegate
    // outlet for height constraints
    @IBOutlet weak var heightconsraint: NSLayoutConstraint!
    // table view outlet
    @IBOutlet weak var tableView: UITableView!
    // activity indicator
    var activityIndicator:NVActivityIndicatorView!
    // outlet for mini view
    @IBOutlet weak var miniView: UIView!
    // title data array
    var titles:[DataCellData] = [DataCellData]()
    // duration array
    var duration_arry:[String] = []
    // poster array
    var poster_arry:[String] = []
    // movie name array
    var movie_arry:[String] = []
    // file array
    var file_arry:[String] = []
    // movie stream id array
    var muvi_stream_id:[String] = []
    // movie unique id
    var muvi_uniq_id:[String] = []
    // story array
    var story_arry:[String] = []
    // movie genere array
    var gener_arry:[String] = []
    // movie type array
    var type_arry:[String] = []
    // movie stream unique id
    var stream_unique_id = ""
    // movie name var
    var movie_name = ""
    // mocie content type
    var content_type = "1"
    var active_track_index = "0"
    // file name array
    var filename:[String] = []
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
    // google cast button
//    var btnGoogleCast:GCKUICastButton!
    //time log
    var timeLogs:Timer!
    var chromecastTimer:Timer!
    
    var toPass: String!
    // for session manager
    var sessionManager: GCKSessionManager?
    // for cast
    var castSession: GCKCastSession?
    // for cast play controller
    var castMediaController: GCKUIMediaController?
    var remoteClient:GCKRemoteMediaClient!
    // check wheather played or not variable
    var checkPlayed = 0
    // checking resume play
    var isResume = false
    // var SubtitleArray:[SubtitleModel] = [SubtitleModel]()
    var SubtitleArray:[SubtitleDetails] = [SubtitleDetails]()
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
    // for media information
    var mediaInformation: GCKMediaInformation?
    // device scanner
    //private var deviceScanner: GCKDeviceScanner
    // mini media controller
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // movie name string
    var movieName : String!
    // image url
    var imageUrl : NSURL!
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
    //Add search button
    var searchButton: UIBarButtonItem!
    var isInternetAvailable: Bool = false
    //AOD Miniview
    //var subView = UIView()
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    //variable for castdata model
    var castData: ChromcastOutputModel?
    //var for Cromecast playpause
    var activeCasting = false
    var downloadData:[offlineViewModel] = [offlineViewModel]()
    var offlineData = [OfflineDataModel]()
    var alertUtility = AlertUtility()
    
    var videoDurations = ""
    var poster = ""
    var chromeSeason = ""
    var story = ""

    var isComingFromInternetPage = false

    
    // Outlet for cast view
    @IBOutlet weak var Castview: ChromeCastView!
    var totalduration = ""
    @IBAction func subtltclicked(_ sender: Any) {
        
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
        
        destination.SubtitleArray = Controller.SubtitleModel
        present(destination, animated: true, completion: nil)
        
        
    }
    // app id receiver
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appD.kGCKMediaDefaultReceiverApplicationID
    }()
    
    required init(coder aDecoder: NSCoder) {
//        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
//            kGCKMediaDefaultReceiverApplicationID)
//        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
        super.init(coder: aDecoder)!
    }
    /// chromeCastPlaybtnClicked : Action for ChromecastPlaybtnClick
    ///
    /// - Returns: void
    
    @objc func chromeCastPlaybtnClicked(){
        self.appD.activeCasting = !self.appD.activeCasting
        if self.remoteClient != nil && self.appD.activeCasting{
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
        if self.appD.isReadyToCast == true{
            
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
    
    
    override func viewDidLoad() {
        self.navigationItem.accessibilityLabel = "page_title_my_download"
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        //AOD Code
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
        
        if let c = UserDefaults.standard.string(forKey: "my_download"){
            self.title = c
        }
        else{
            self.title = "My Downloads"
        }
        //add search button
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(self.searchOption(_:)))
        searchButton.accessibilityIdentifier = "search"
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(OfflineViewController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        //add search button
        searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(self.searchOption(_:)))
        searchButton.accessibilityIdentifier = "search"
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
//        btnGoogleCast = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        btnGoogleCast.tintColor = UIColor.navBarItemColorChange()
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: btnGoogleCast)
//        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: btnGoogleCast)
        
        // GCKCastContext.sharedInstance().sessionManager.add(self)
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        
        sessionManager?.add(self)
        
        castMediaController = GCKUIMediaController()
        
        
        if(self.isInternetAvailable){

            navigationItem.setRightBarButtonItems([searchButton], animated: false)
//            btnGoogleCast.isHidden = false
        }else {
            //self.navigationItem.rightBarButtonItem = nil
            self.searchButton.isHidden = true
//            self.btnGoogleCast.isHidden = true
         }
        
        
        
        self.tableView.register(UINib(nibName: "OfflineCell", bundle: nil), forCellReuseIdentifier: "OfflineCell")
        
        
        //Added the observer for notify when internet available
        NotificationCenter.default.addObserver(self, selector: #selector(OfflineViewController.internetAvailable(notification:)), name: NSNotification.Name(rawValue: "internetAvailable"), object: nil)
        
        UIApplication.shared.isIdleTimerDisabled = true
        
        
        
        self.targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(self.targetName)
        
        
    }
    
    // MARK:- Fetch the offline data from ContentDetails table
    fileprivate func fetchOfflineData(){
        self.offlineData.removeAll()
        
        ///self.offlineData = CoreDataHelper.fetchData().reversed().map({ (contentDetails) -> OfflineDataModel in
        CoreDataHelper.fetchData { coredata in
            self.offlineData = coredata.reversed().map({ (contentDetails) -> OfflineDataModel in
                let currentData = MuviPlayerModel()
                
                currentData.parentContentName = contentDetails.parentName
                
                if currentData.parentContentName == "" {
                    currentData.parentContentName = contentDetails.childName
                }
                currentData.contentLevel = contentDetails.contentLevel
                currentData.contentParentUuid = contentDetails.contentParentUuid
                
                currentData.childContentName = contentDetails.childName ?? ""
                currentData.contentTypesID = contentDetails.contentTypesId ?? ""
                
                if contentDetails.isParent == "1" {
                    currentData.contentStory = contentDetails.childStory ?? ""
                } else {
                    currentData.contentStory = contentDetails.parentStory ?? ""
                }
                currentData.contentUniqID = contentDetails.movieUniqueId ?? ""
                currentData.streamUniqID = contentDetails.movieStreamUniqueId ?? ""
                currentData.seasonID = contentDetails.seasonNumber ?? ""
                currentData.episodeNumber = contentDetails.episodeNumber ?? ""
                var parentPoster = DownloadDirectory.images?.appendingPathComponent(contentDetails.parentPoster ?? "").path ?? ""
                if contentDetails.isParent == "2", contentDetails.contentTypesId != "2"{
                    parentPoster = DownloadDirectory.images?.appendingPathComponent(contentDetails.seasonPoster ?? "").path ?? ""
                }
                var posterImage = ""
                if contentDetails.isParent == "1" || contentDetails.isParent == "2" {
                    posterImage = DownloadDirectory.images?.appendingPathComponent(contentDetails.childPoster ?? "").path ?? ""
                } else {
                    posterImage = (DownloadDirectory.images?.appendingPathComponent(contentDetails.parentPoster ?? "").path) ?? ""
                }
                
                let videoData = VideoDetailsEntity.fetchData(with: contentDetails.movieStreamUniqueId ?? "", parentUuid: contentDetails.contentParentUuid ?? "")
                currentData.duration = videoData?.duration ?? "00:00"
                
                if videoData?.licenseToken != ""{
                    currentData.drmTokenForOffline = DownloadDirectory.tokens?.appendingPathComponent(videoData?.licenseToken ?? "").path ?? ""
                }
                
                currentData.played_length = videoData?.playedLength ?? "0.0"
                if currentData.played_length == "nan"{
                    currentData.played_length = "0.0"
                }
                let subtitleData = SubtitleDetailsEntity.fetchData().filter({$0.movieStreamUniqueId == currentData.streamUniqID})
                
                if videoData?.videoType == VideoType.drm || videoData?.videoType == VideoType.nonDRM{
                    currentData.videoUrl = videoData?.videoURL ?? ""
                }else{
                    currentData.videoUrl = DownloadDirectory.videos?.appendingPathComponent(videoData?.videoURL ?? "").path ?? ""
                }
                
                currentData.subtitleData = subtitleData.map({ (subtitle) -> SubtitleInfoModel in
                    
                    let subtitleURL =
                    DownloadDirectory.subtitles?.appendingPathComponent(subtitle.subtitleURL ?? "").path
                    let currentSubtitle = SubtitleInfoModel(languageCode: subtitle.subtitleLangCode ?? "" , subtitleUrl: subtitleURL ?? "", languageType: subtitle.languageType ?? "", subtitleName: subtitle.subtitleName ?? "")
                    // (url: subtitleURL ?? "", code: subtitle.subtitleLangCode ?? "", language_subtitle_id: "", language: subtitle.subtitleName ?? "")
                    return currentSubtitle
                })
                
                //            currentData.subtitleData = subtitleData.ma
                
                // let offSubtitle = SubtitleInfoModel(languageCode:  "off", subtitleUrl: "", languageType: "", subtitleName: "OFF")//Subtitle(url: "", code: "off", language_subtitle_id: "", language: "OFF")
                // currentData.subtitleData?.insert(offSubtitle, at: 0)
                
                let offlineDataModel = OfflineDataModel(playerData: currentData, posterImage: posterImage, parentPoster: parentPoster,fileSize: videoData?.fileSize ?? "0.0 MB", videoDuration: videoData?.duration ?? "00:00", seasonName: contentDetails.seasonName ?? "", isParent: contentDetails.isParent ?? "")
                return offlineDataModel
                
            })
            
            self.offlineData.removeAll(where: {($0.playerData.videoUrl?.starts(with: "https://") ?? false)})
            
            self.offlineData.removeAll { ((CurrentDownloadEntity.fetchData(with: $0.playerData.streamUniqID ?? "", parentUuid: "") != nil))}
            
            
            
            self.distinct()
        }
        
    }
    
    
    @objc func deleteAction(sender: UIButton){
        
        if self.offlineData[sender.tag].playerData.contentTypesID == "3"{
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "OfflineSeasonViewController") as! OfflineSeasonViewController
            destination.seasonData = offlineData[sender.tag].seasonData ?? [OfflineSeasonData]()
            destination.navBarTitleName = offlineData[sender.tag].playerData.parentContentName ?? ""
            self.navigationController?.pushViewController(destination, animated: true)
        }else{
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
       
        
    }
    
    fileprivate func deleteContent(data: OfflineDataModel){
        
        CoreDataHelper.fetchModelsForUniqueId(with: data.playerData.streamUniqID ?? "", parentUuid: data.playerData.contentParentUuid ?? "") { coredata in
            if coredata != nil {
                if data.playerData.contentTypesID == "5" || data.playerData.contentTypesID == "2" {
                   
                    let dbAudioURL = VideoDetailsEntity.fetchData(with: data.playerData.streamUniqID!, parentUuid: data.playerData.contentParentUuid ?? "")?.videoURL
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
                          self.appD.pictureInPictureController != nil,
                          self.appD.pictureInPictureController.isPictureInPictureActive {
                    
                    let streamUniqID = data.playerData.streamUniqID!
                    let currentVideoURL = (self.appD.pictureInPictureController.playerLayer.player?.currentItem?.asset as? AVURLAsset)?.url
                    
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
                
                ContentDetailsEntity.deleteData(with: data.playerData.streamUniqID!, parentUuid: "")
                self.fetchOfflineData()
            }
        }

    }
    
    

    
    func getFileSizeOfMultipartContent(){
        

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
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 65))
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        AudioPlayerManager.shared.stop()
    }
    
    @objc func dissmiss(_ sender: Any)
        {
      
            if Reachability.isConnectedToNetwork() == true{
                 DispatchQueue.main.async(execute: { () -> Void in
                    self.dismiss(animated: false, completion: nil)
                  })
            }
                
            else{
                var alert:String = ""
                var sign_out_warning:String = ""
                
                sign_out_warning = "Are you sure you want to Exit App ?"
                
                alert = "Alert"
                var btncancel:String = ""
                
                btncancel = "Cancel"
                var logout:String = ""
                
                logout = "Exit App"
                let actionSheetController: UIAlertController = UIAlertController(title: alert, message: sign_out_warning, preferredStyle: .alert)
                
                //Create and add the Cancel action
                let cancelAction: UIAlertAction = UIAlertAction(title: btncancel, style: .cancel) { action -> Void in
                }
                actionSheetController.addAction(cancelAction)
                //Create and an option action
                let nextAction: UIAlertAction = UIAlertAction(title: logout, style: .default) { action -> Void in
                    
                    exit(0)
                    
                }
                
                actionSheetController.addAction(nextAction)
                self.present(actionSheetController, animated: true, completion: nil)
            }
           
        
        
    }
    
    func backButtonPressed(_ sender:Any) {
        
        self.dismiss(animated: true, completion: nil)
        
        
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.tableView.isUserInteractionEnabled = true
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        print(targetName)
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        UIApplication.shared.statusBarOrientation = .portrait
        UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        //        self.miniView.isHidden = true
        //        self.subtlt.isHidden = true
        //        self.subtltView.isHidden = true
         self.activityIndicator.stopAnimating()
        if AudioPlayerManager.shared.isPlaying() {
            
            self.subView.isHidden = false
            
            self.audioMiniheit.constant = 60
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appD.genre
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
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        sessionManager = GCKCastContext.sharedInstance().sessionManager
        
        sessionManager?.add(self)
        
        castMediaController = GCKUIMediaController()
        //changed by sujit
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(OfflineViewController.updates), userInfo: nil, repeats: true);
        if self.appD.isReadyToCast == true  &&  self.appD.playedInChromecast
        {
            
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            if  self.appD.activeCasting == true{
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
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(OfflineViewController.updates), userInfo: nil, repeats: true);
            
        }
            
        else {
            
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
            self.Castview.isHidden = true
            
        }
//        fetchDataFromAccessTable()
//        fetchDataFromOfflineTable()
        fetchOfflineData()
        
    }
    /// sessionManager : end session
    ///
    /// - Parameters:
    ///   - sessionManager:GCKSessionManager
    ///   - session: GCKSession
    func sessionManager(_ sessionManager: GCKSessionManager, willEnd session: GCKSession) {
        print("willEnd")
        
        
        self.time_to_from_play = (self.castSession?.remoteMediaClient?.approximateStreamPosition()) ?? 0.0
        print("willend Timer:- \(self.time_to_from_play)")
        
        
        
        self.played_length = String(describing:self.time_to_from_play)
        self.played_leangth.insert(self.played_length, at: self.click_index)
        
      
       
        ////////////////////
        
        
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
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                
                
                self.miniMediaViewController = nil
                self.Castview.isHidden = true
                UserDefaults.standard.set(1,forKey: "indexvalue")
                
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                print("StatusMedia:- unknwon")
                
                
                self.Castview.isHidden = true
                
                self.appD.playedInChromecast = false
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
    
    
    func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    func castSeekUpdateTime(currentTime: Double, totalDuration: Double) -> (String,String){
        
        let (h,m,s) = secondsToHoursMinutesSeconds(seconds: Int(currentTime))
        
        // var x =
        let (hours,mins,secs) = secondsToHoursMinutesSeconds(seconds: Int(totalDuration))
        
        
        return (String(format:"%02i:%02i:%02i", h, m, s), String(format:"%02i:%02i:%02i", hours, mins, secs))
    }
    


    func noContentAlert(count:Int){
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
            if self.isComingFromInternetPage{
                self.isComingFromInternetPage = false
            }
            // self.dismiss(animated: true, completion: nil)
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
    }
    
    
    
    /// dataBaseWork : for database
    func dataBaseWork(){
        
        
        
    }
    
    func getCurrentMillis()->Int64 {
        return Int64(Date().timeIntervalSince1970 * 1000)
    }
   
    //Added the cast button if internet is available
    @objc func internetAvailable(notification: Notification){
        //Take Action on Notification
        
//        btnGoogleCast.isHidden = false
        searchButton.isHidden = false
    }
    
    
    //MARK: - Cast and play function -
    func buildMediaInformation() -> GCKMediaInformation {
        if AudioPlayerManager.shared.isPlaying() {
            hideMiniView()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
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
                
              //  tracks.append(contentsOf: [captionsTrack])
            }
        }
        
        
        if self.videoUrl.hasPrefix(".m3u8"){
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(self.stream_unique_id, forKey: "episode_id")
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
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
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
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            print("sanjukta")
            print(self.muvi_unique_id)
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(self.stream_unique_id, forKey: "episode_id")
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
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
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
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_unique_id, forKey: "movie_id")
            jsonObject.setValue(self.stream_unique_id, forKey: "episode_id")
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
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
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
            
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(self.movieName, forKey: "description")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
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
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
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
        self.appD.activeCasting = true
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
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(OfflineViewController.updates), userInfo: nil, repeats: true);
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
        self.appD.isReadyToCast = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(OfflineViewController.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(OfflineViewController.updates), userInfo: nil, repeats: true);
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        session.add(chk)
        chk.delegate = self
        self.appD.isReadyToCast = true
        
        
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
        self.appD.isReadyToCast = false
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
    
    
    //MARK: - Service call method -
    func serviceCallGetVideoDetail(withMuviUniqueId muviUniqueId : String, withStreamUniqueId streamUniqueId : String,index:Int) -> Void {
        
        //self.activityIndicator.startAnimating()
        
        let id = UserDefaults.standard.string(forKey: "id")!
        // let internet = UserDefaults.standard.string(forKey: "InternetSpeed")!
        self.postForVideoUrl(["authToken": appD.authToken,"muvi_uniq_id": muviUniqueId, "movie_stream_uniq_id": streamUniqueId,"internet_speed":"1.5", "user_id":id], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
              self.activityIndicator.stopAnimating()
                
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
        
        //        if isTrailer == true{
        //            print("isTrailer true")
        //            self.content_type = "2"
        //            if self.content_types_id == "3"
        //            {
        //                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.name ?? "" + " - Trailer"
        //                //chromeCastUtility?.castTitle = self.name ?? "" + " - Trailer"
        //                metadata.setString(self.name ?? "" + " - Trailer", forKey: kGCKMetadataKeyTitle)
        //            }
        //            else{
        //                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.dataAarray[0].name ?? "" + " - Trailer"
        //                metadata.setString(self.dataAarray[0].name ?? "" + " - Trailer", forKey: kGCKMetadataKeyTitle)
        //            }
        //        }
        //        else{
        //            print("isTrailer false")
        //            self.content_type = "1"
        //            if self.content_types_id == "3"
        //            {
        //                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
        //                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
        //            }
        //            else{
        //                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.dataAarray[0].name ?? ""
        //                metadata.setString(self.dataAarray[0].name ?? "" , forKey: kGCKMetadataKeyTitle)
        //            }
        //
        //        }
        //        print("metadata above part")
        //        if self.content_types_id == "3"
        //        {
        //            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.series_number + " E " + self.episodeNumber
        //            metadata.setString(self.story ?? "",
        //                               forKey:kGCKMetadataKeySubtitle)
        //        }
        //        else{
        //            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = "S " + self.series_number + " E " + self.episodeNumber
        //            metadata.setString(self.dataAarray[0].story ?? "",
        //                               forKey:kGCKMetadataKeySubtitle)
        //        }
        //        var url:NSURL!
        //        if self.content_types_id == "3"
        //        {
        //            ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.poster
        //            if self.poster != ""{
        //                print("Print banner Image:- \(self.poster)")
        //                url = NSURL(string:self.poster)
        //            }
        //
        //        }else{
        //            if self.dataAarray[0].poster != ""{
        //                print("Print banner Image:- \(String(describing: self.dataAarray[0].poster))")
        //                url = NSURL(string:self.dataAarray[0].poster!)
        //            }
        //        }
        metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
        metadata.addImage(GCKImage(url: NSURL(string:self.poster)! as URL, width: 280, height: 160))
        metadata.setString(self.story ,forKey:kGCKMetadataKeySubtitle)
        self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ?? "",castDuration : self.videoDurations ?? "")
        //        self.castData = ChromcastOutputModel(castTitle: self.name ?? "", castSeason: self.chromeSeason, castPoster: self.poster ?? "",castDuration : self.videoDurations ?? "")
        ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        
        
        if self.appD.currentSubtitleModel.count > 0{
            for i in 1..<self.appD.currentSubtitleModel.count{
                
                let captionsTrack = GCKMediaTrack(identifier: i - 1,
                                                  contentIdentifier: self.appD.currentSubtitleModel[i].subtitleUrl,
                                                  
                                                  contentType: "text/vtt",
                                                  type: GCKMediaTrackType.text,
                                                  textSubtype: GCKMediaTextTrackSubtype.subtitles,
                                                  name: self.appD.currentSubtitleModel[i].subtitleName,
                                                  languageCode: self.appD.currentSubtitleModel[i].languageCode,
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
            print(self.appD.streaming_restriction)
            
            let jsonObject:NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.name, forKey: "description")
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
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
            jsonObject.setValue(self.appD.streaming_restriction, forKey: "is_streaming_restriction")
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
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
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
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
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
            jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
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
            jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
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
            self.appD.playedInChromecast = true
            self.appD.activeCasting = true
        }
        else{
            self.remoteClient.loadMedia(mediaInformation!, autoplay: true)
            self.appD.playedInChromecast = true
            self.appD.activeCasting = true
        }
       
        print("enter into remote part")
        
        //}
        
        print("doen not enter into remote part")
        
    }

    
    //MARK: - Service call method -
    func serviceCallGetVideoDetailCast(withMuviUniqueId muviUniqueId : String, withStreamUniqueId streamUniqueId : String,index:Int) -> Void {
        
        
        self.tableView.isUserInteractionEnabled = true
        //self.activityIndicator.startAnimating()
        
        let id = UserDefaults.standard.string(forKey: "id")!
        // let internet = UserDefaults.standard.string(forKey: "InternetSpeed")!
        self.postForVideoUrl(["authToken": appD.authToken,"muvi_uniq_id": muviUniqueId, "movie_stream_uniq_id": streamUniqueId,"internet_speed":"1.5", "user_id":id], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String) -> () in
            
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
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        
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
    @objc func searchOption(_ sender:AnyObject)
    {
        if self.isInternetAvailable {
            var isSearchOn:Bool = false
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            
            let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
            self.navigationController?.pushViewController(destination!, animated: true)
//            let navBar = UINavigationController(rootViewController: destination!)
//            navBar.modalPresentationStyle = .fullScreen
//            self.present(navBar, animated: false, completion: nil)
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
                self.dismiss(animated: true, completion: nil)
            }
            
            alertController.addAction(okAction)
            
            self.present(alertController, animated: true, completion: nil)
            
        }
    }
    override func canAutoRotate() -> Bool {
        
        
        return false
        
    }
    
    
    fileprivate func isContentExpired(muviStreamUniqID: String) -> Bool{
        guard var currentData = AccessPeriodEntity.fetchData(with: muviStreamUniqID) else{
            print("Access Period Data not found")
            return true
        }
        
        guard let currentTimeStamp = Calendar.current.date(byAdding: .second, value: TimeZone.current.secondsFromGMT(), to: Date())?.timeIntervalSince1970 else{
            print("Access Period Data not found")
            return true
        }
        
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
extension Collection where Indices.Iterator.Element == Index {
    subscript (exist index: Index) -> Iterator.Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
extension UIBarButtonItem {
    var isHidden: Bool {
        get {
            return !isEnabled && tintColor == .clear
        }
        set {
            tintColor = newValue ? .clear : nil
            isEnabled = !newValue
        }
    }
}


extension OfflineViewController: UITableViewDataSource, UITableViewDelegate{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return offlineData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "OfflineCell", for: indexPath) as! OfflineCell
        cell.accessibilityIdentifier = "downloadedcontentname" + String(indexPath.row + 1)
        cell.offlineData = self.offlineData[indexPath.row]
        cell.cross.tag = indexPath.row
        if self.offlineData[indexPath.row].numberOfEpisodes ?? 0 > 0{
            cell.cross.removeTarget(self, action: #selector(self.deleteAction(sender:)), for: .touchUpInside)
            cell.cross.isEnabled = false
        }else{
            cell.cross.addTarget(self, action: #selector(self.deleteAction(sender:)), for: .touchUpInside)
            cell.cross.isEnabled = true
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 180
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if (offlineData[indexPath.row].isParent == "1"
            || offlineData[indexPath.row].isParent == "2")
            && (offlineData[indexPath.row].seasonData?.count ?? 0) > 0 {
            
            self.openOfflineSeasonVC(indexPath, isParent: true)
            
        } else if offlineData[indexPath.row].playerData.contentTypesID == "6"{
            self.openOfflineSeasonVC(indexPath, isParent: false)
            
        } else if offlineData[indexPath.row].playerData.contentTypesID == "2" {
            self.openAudioMiniView(indexPath)
            
        } else {
            self.openVideoOfflinePlayer(indexPath)
        }
        
    }
    
    func openOfflineSeasonVC(_ indexPath: IndexPath, isParent: Bool) {
        
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "OfflineSeasonViewController") as! OfflineSeasonViewController
        if isParent { destination.isParent = offlineData[indexPath.row].isParent ?? "" }
        destination.seasonData = offlineData[indexPath.row].seasonData ?? [OfflineSeasonData]()
        destination.navBarTitleName = offlineData[indexPath.row].playerData.parentContentName ?? ""
        self.navigationController?.pushViewController(destination, animated: true)
    }
    
    func openAudioMiniView(_ indexPath: IndexPath) {
        
        AudioPlayerManager.shared.stop()
        MuviPIPVideoPlayer.shared.destroy()
        
        if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
            self.appD.stopPIP = true
            self.appD.pictureInPictureController?.stopPictureInPicture()
        }
        self.subView.isHidden = false
        
        self.audioMiniheit.constant = 60
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        
        self.appD.currentQueue.removeAll()
        self.appD.currentIndex = 0
        let currentTrack = QueueModel(name: offlineData[indexPath.row].playerData.parentContentName ?? "",
                                      permalink: "",
                                      movieStreamID: offlineData[indexPath.row].playerData.contentUniqID ?? "",
                                      movieStreamUniqID: offlineData[indexPath.row].playerData.streamUniqID ?? "",
                                      uniq_id: offlineData[indexPath.row].playerData.contentUniqID ?? "",
                                      posterUrl: offlineData[indexPath.row].posterImage,
                                      bannerUrl: "",
                                      content_types_id: offlineData[indexPath.row].playerData.contentTypesID ?? "",
                                      cast: "", 0, isLive: 0)
        
        // self.appD.currentQueue.append(currentTrack)
        self.appD.nameAudioPlaerPage = offlineData[indexPath.row].playerData.parentContentName ?? ""
        self.appD.genre = ""
        self.appD.posterUrl = offlineData[indexPath.row].posterImage
        
        if !self.appD.currentQueue.contains{ $0 == currentTrack } {
            self.appD.currentQueue.append(currentTrack)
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
        
        //Close video player before audio player plays
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        AudioPlayerManager.shared.play(url: filePath)
        
        initialViewcontroller.movieUrls = audioURL ?? ""
        initialViewcontroller.videoDurations = offlineData[indexPath.row].playerData.duration ?? ""
        initialViewcontroller.movieName = offlineData[indexPath.row].playerData.parentContentName ?? ""
        initialViewcontroller.story = offlineData[indexPath.row].playerData.contentStory ?? ""
        initialViewcontroller.genre = ""
        initialViewcontroller.appd.isComingFromOffline = true
        initialViewcontroller.stream_uniq_id = stream_unique_id
        initialViewcontroller.muvi_uniq_id = muvi_unique_id
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
    }
    
    func openVideoOfflinePlayer(_ indexPath: IndexPath) {
        MuviPIPVideoPlayer.shared.destroy()
        MuviPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        OfflineExpressPlayViewController.shared.avPlayer?.pause()
        
        //Close video player before audio player plays
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                //self.appD.stopPIP = true
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
        if self.appD.isReadyToCast {
            
            self.videoDurations = offlineData[indexPath.row].playerData.duration ?? ""
            
            if offlineData[indexPath.row].playerData.contentUniqID == "3" {
                self.name = offlineData[indexPath.row].playerData.childContentName ?? ""
                self.chromeSeason = (offlineData[indexPath.row].playerData.seasonID ?? "") + ":" + (offlineData[indexPath.row].playerData.episodeNumber ?? "")
                
            } else {
                self.name = offlineData[indexPath.row].playerData.parentContentName ?? ""
                self.chromeSeason = ""
            }
            CoreDataHelper.fetchModelsForUniqueId(with: offlineData[indexPath.row].playerData.streamUniqID ?? "", parentUuid: "") { coredata in
                self.poster = coredata?.chromeCastPoster ?? ""
            }
            ///self.poster = CoreDataHelper.fetchModelsForUniqueId(with: offlineData[indexPath.row].playerData.streamUniqID ?? "")?.chromeCastPoster ?? ""
            self.story = offlineData[indexPath.row].playerData.contentStory ?? ""
            self.stream_unique_id = offlineData[indexPath.row].playerData.streamUniqID ?? ""
            self.muvi_unique_id = offlineData[indexPath.row].playerData.contentUniqID ?? ""
            
            self.serviceCallGetVideoDetail(withMuviUniqueId: self.muvi_unique_id,
                                           withStreamUniqueId: self.stream_unique_id,
                                           index: indexPath.row)
            
        } else {
            if self.appD.pictureInPictureController != nil{
                self.appD.pictureInPictureController.delegate = nil
            }
            
            if offlineData[indexPath.row].playerData.drmTokenForOffline != "" {
                self.openExpressPlayerForDrm(indexPath.row)
                
            } else {
                self.openMuviDefaultPlayer(indexPath.row)
            }
            
        }
    }
    
    func openExpressPlayerForDrm(_ index: Int) {
        
        let destination = OfflineExpressPlayViewController.shared //(nibName: "OfflineExpressPlayViewController", bundle: nil)
        destination.muviPlayerData = offlineData[index].playerData
        destination.modalPresentationStyle = .fullScreen
        DispatchQueue.main.async {
            self.present(destination, animated: true) {
                destination.initializePlayer()
            }
        }
        
    }
    
    func openMuviDefaultPlayer(_ index: Int) {
        
        let playerViewController = MuviPlayerViewController.shared
        playerViewController.muviPlayerData = offlineData[index].playerData
        playerViewController.isComingFromOffline = true
        playerViewController.modalPresentationStyle = .fullScreen
        
        DispatchQueue.main.async {
            self.present(playerViewController, animated: true) {
                playerViewController.initializePlayer()
            }
        }
    }
    
}


extension OfflineViewController{
    
    func distinct(){
        let dummyOfflineData = offlineData
        offlineData.removeAll()
       
        for index in 0..<dummyOfflineData.count{
            var currentData = dummyOfflineData[index]
            print("ContentTypesID: \(currentData.isParent!), Name: \(currentData.seasonName)")
            
            //0: - Single Child, 1: Parent -> SubParent -> Child, 2: SubParent -> Child
            if (currentData.isParent) == "0" {
                offlineData.append(currentData)
            }else{
                let currentEpisodeData = OfflineEpisodeData(playerData: currentData.playerData, posterImage: currentData.posterImage, fileSize: currentData.fileSize, videoDuration: currentData.videoDuration, status: currentData.status ?? DownloadStatus.pending, castDetails: "")
                let currentSeasonData = OfflineSeasonData(seasonNumber: currentData.playerData.seasonID ?? "", seasonName: currentData.seasonName, seasonPoster: currentData.posterImage, episodes: currentEpisodeData, isPlaylist: currentData.isPlaylist ?? false)
                
                if(offlineData.contains(where: {$0.playerData.contentUniqID == currentData.playerData.contentUniqID})){
                    let currentMultipartDataIndex = offlineData.firstIndex(where: {$0.playerData.contentUniqID == currentData.playerData.contentUniqID})
                    offlineData[currentMultipartDataIndex!].seasonData?.append(currentSeasonData)
                    offlineData[currentMultipartDataIndex!].numberOfEpisodes! += 1
                    
                    if let currentFileSize = Int64(offlineData[currentMultipartDataIndex!].fileSize) {
                        let currentFileSize = currentFileSize.advanced(by: Int(currentEpisodeData.fileSize)!)
                        offlineData[currentMultipartDataIndex!].fileSize = "\(currentFileSize)"
                    }
                    
                }else{
                    if currentData.isParent == "1"{
                        currentData.seasonData       = [currentSeasonData]
                        currentData.numberOfEpisodes = 1
                        currentData.posterImage      = currentData.parentPoster
                        offlineData.append(currentData)
                    }else{
                        currentData.seasonData       = [currentSeasonData]
                        currentData.numberOfEpisodes = 1
                        currentData.posterImage      = currentData.parentPoster
                        offlineData.append(currentData)
                    }
                    
                }
            }
        }
        if offlineData.count == 0{
            noContentAlert(count: 0)
        }
        tableView.reloadData()
    }
}
