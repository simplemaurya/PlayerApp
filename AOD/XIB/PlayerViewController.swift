//
//  PlayerViewController.swift
//  PlayerSDKFramework
//
//  Created by Muvi on 03/08/17.
//  Copyright © 2017 Suraj-ios. All rights reserved.
//

import Foundation
import UIKit
import AVFoundation
import MediaPlayer
import UserNotifications
import MZDownloadManager
import Alamofire
public class PlayerViewController:UIViewController,NSURLConnectionDataDelegate,UIGestureRecognizerDelegate,GCKSessionManagerListener, GCKDeviceScannerListener,GCKDeviceManagerDelegate, GCKMediaControlChannelDelegate,GCKGenericChannelDelegate
{
    var log_band_id:String = "0"
    public func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
        print("Called up\(message)")
        
        if let cons = message as? NSDictionary
        {
            let con = cons["video_log_id"] as! String
            self.log_id = con
            self.log_band_id = cons["bandwidth_log_id"] as! String
        }
        
        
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
    var play_all_button_clicked:Bool!
    let apiQueue = OperationQueue()
    var autoPlayView: AutoPlayView!
    var autoPlayCanceled = false
    
    var prevMedia = [MediaQueueModel]()
    var nextMedia = [MediaQueueModel]()
    //Outlet used for display Release Date
    @IBOutlet weak var releaseDateLabel: UILabel!
    //Outlet used for display CensorRating
    @IBOutlet weak var censoredRating: UILabel!
    @IBOutlet weak var playerViewCons: NSLayoutConstraint!
    /// Outlet use for display content name
    @IBOutlet weak var nameLabel: UILabel!
    
    /// Outlet use for date or duration of the content
    @IBOutlet weak var dateDurationLabel: UILabel!
    
    /// Outlet use for Story decription of the content
    @IBOutlet weak var storyView: UITextView!
    
    /// Outlet use for display genere of the content
    @IBOutlet weak var genreLabel: UILabel!
    
    ///Outlet use for download content button
    @IBOutlet weak var downloadButton: ACPDownloadView!
    
    var airPlayWidth: CGFloat = 0.0
    var airPlayHeight: CGFloat = 0.0
    var videoDurations = ""
    var releaseDate = ""
    //Outlet used for display Chromecast
    @IBOutlet weak var miniView: UIView!
    
    @IBOutlet weak var heightcontantofminiview: NSLayoutConstraint!
    
    /// Url use for play the Vidoe for offline
    var movieUrls:String = ""
    
    /// Check Video coming from offline or not
    var isComingFromOffline:Bool = false
    
    /// Player variable use to play video
    var player : BMPlayer!
    
    /// Timer use for display watermark for every interval of 5sec.
    var timeLogs:Timer!
    var checkTimer:Timer!
    /// Check for different watermark display in player view
    var w_mark = "1"
    
    /// use for download content video for offline
    var actualVideoUrl:URL!
    
    /// Start download video or not
    var startedDownloading = false
    
    /// Use for set file name in Download content
    var ac = ""
    
    /// Cjeck status of the download content
    var isDownloading = 0
    
    /// Use for check current selected subtitle value
    var subtitleSelectedValue:String = "OFF"
    
    /// Use for download content current progress
    var updateTimer:Timer!
    
    /// Use for player current time
    var currentPlayerTime:Double = 0
    
    /// Player played length
    var played_length:String = "0"
    
    /// Cjeckl for ppv content or not
    var isPPV:Bool = false
    
    /// Download content index
    var download_index:Int = 0
    
    /// Downloaded content name
    var fileName:String!
    
    /// Check for downloaded content update progress
    var downloadProgress:Float!
    
    /// Downloaded id
    let requestIdentifier = "Download Response"
    
    /// Alert tag use for display success of downloaded content
    let alertControllerViewTag: Int = 500
    
    /// Appdelegate object creation here
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    /// Array use for Player input Model
    open var PlayerVCInputDataArray:[PlayerVCInputData] = [PlayerVCInputData]()
    
    open var playLengthCan = ""
    
    /// Use for display offline content name
    var movieName:String = ""
    
    /// Use for display offline content duration
    var durations:String = ""
    
    /// Use for display offline content story
    var storys:String = ""
    
    /// Use for display offline content genre
    var genres:String = ""
    
    // use for download url
    var mlvTokenUrl:String = ""
    
    var steamUniqId:String = ""
    
    var sessionId = ""
    
    var isLogID: Bool = false
    
    var videoDetailsDataAarray: VideoDetailsModel?
    
    var sendDownloadLog_one: Bool = true
    var sendDownloadLog_two: Bool = true
    var sendDownloadLog_three: Bool = true
    var sendDownloadLog_four: Bool = true
    var sendDownloadLog_five: Bool = true
    //code comment by sujit for google cast varriable
    var restrict_stream_id: String = "0"
    var is_active_stream_closed: Int = 0
    var isClickDismis:Bool = false
    var is_streaming_restriction : Int = 0
    var casting_end = false
    var log_id:String = "0"
    var streamRestrict:String!
    var content_type = "1"
    var content_types_id:String = ""
    var licenceUrl: String = ""
    var searchComeing:String = ""
    var log_temp_id:String = ""
    var playerstatusTimer:Timer!
    var barBu:UIBarButtonItem!
    var muvi_uniq_id:String!
    var isGetVideoDetail : Bool!
    
    
    
    var is_offline:Int!
    var download_status:Int!
    
    var videoUrll: String!
    var videoUrl:String!
    
    var subTitleUrrl:String = ""
    var subTitlelanguage:String = ""
    var code:String = ""
    var timer:Timer!
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    var remoteClient:GCKRemoteMediaClient!
    var mediaData:String!
    var googleCastButto:GCKUICastButton!
    private var deviceScanner: GCKDeviceScanner
    var mediaInformation: GCKMediaInformation?
    var castToSwitchButton:UIButton!
    var chromecastTimer: Timer!
    var SubtitleArray:[Subtitle] = [Subtitle]()
    var leftBarButton: ENMBadgedBarButtonItem?
    var count = 0
    var objectC = Controller()
    var notify:String!
    var banner = ""
    var imageUrl : NSURL!
    var log_unique_id:String = "0"
    var approximateTime:TimeInterval = 0.0
    var activityIndicator: NVActivityIndicatorView!
    var time_to_from_play:TimeInterval = 0.0
    //added by sujit for chromecast
    var active_track_index:String = "0"
    var played_from_player_page = false
    var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
    //Outlet used for displaying Subtitle
    
    //Subtitle Button
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var season_id = ""
    var movie_stream_unique_id = ""
    //variable for flag value chromecast playpause
    var activeCasting = false
    @IBOutlet weak var Castview: ChromeCastView!
    //Model for Chromecast data
    var castData: ChromcastOutputModel?
    
    var previousOrientation = "left"
    var alertUtility = AlertUtility()
    /// sutltbutnclick : SubmitButton Press Event
    /// - Returns: Void
    @IBAction func sutltbutnclick(_ sender: Any) {
        DispatchQueue.main.async(execute: { () -> Void in
            if self.appD.isReadyToCast == true{
                
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "Subtitledrmviewcontroller") as! Subtitledrmviewcontroller
                
                destination.SubtitleArray = Controller.SubtitleModel
                
                self.present(destination, animated: true, completion: nil)
                
            }
            else{
                print("Not connected")
            }
        })
    }
    
    
    
    private lazy var kReceiverAppID:String = {
        // You can add your own app id here that you get by registering with the
        // Google Cast SDK Developer Console https://cast.google.com/publish
        return self.appD.kGCKMediaDefaultReceiverApplicationID
    }()
    
    required public init(coder aDecoder: NSCoder) {
        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
            kGCKMediaDefaultReceiverApplicationID)
        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
        super.init(coder: aDecoder)!
    }
    
    /// rotate func automatically
    /// - Returns: return true
    override func canAutoRotate() -> Bool {
        
        return true
        
    }
    
    var airplayButton: UIBarButtonItem!
    
    /// Download manager delegate func
    lazy var downloadManager: MZDownloadManager = {
        [unowned self] in
        let rno = self.randomString(length: 4)
        self.appD.currentDownloadContent = self.PlayerVCInputDataArray[0].contentName
        var sessionIdentifer: String = ""
        if let c = UserDefaults.standard.string(forKey: self.PlayerVCInputDataArray[0].contentName){
            sessionIdentifer = c
            self.sessionId = c
        }
        else{
            sessionIdentifer = "com.muvi.DownloadManager" + self.PlayerVCInputDataArray[0].contentName + rno
            self.sessionId = "com.muvi.DownloadManager" + self.PlayerVCInputDataArray[0].contentName + rno
        }
        
        
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        var completion = appDelegate.backgroundSessionCompletionHandler
        
        self.appD.downloadSessionArray.append(sessionIdentifer)
        
        let downloadmanager = MZDownloadManager(session: sessionIdentifer, delegate: self, completion: completion)
        return downloadmanager
        }()
    /// safelyDismissAlertController : function for dismissAlertViewController
    /// - Returns: Void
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
    
    /// updateProgress : function for Showing download %
    /// - Returns: Void
    @objc func updateProgress()
    {
        
        if self.isDownloading == 0
        {
            let defaults = UserDefaults.standard
            if let c = defaults.value(forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state")
            {
                defaults.set(downloadProgress, forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state")
            }
        }
        else{
            
            print(self.isDownloading)
        }
        
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        UIApplication.shared.setStatusBarHidden(false, with: .fade)
        UIApplication.shared.statusBarOrientation = .portrait
        //GCKCastContext.sharedInstance().sessionManager.remove(self)
        if self.appD.isReadyToCast == false{
            GCKCastContext.sharedInstance().sessionManager.remove(self)
        }
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        let defauls = UserDefaults.standard
        if airplayChanged() {
            appD.airplayConnected = true
            defauls.set(true, forKey: "isAirplayConnected")
        }
        else {
            appD.airplayConnected = false
            defauls.set(false, forKey: "isAirplayConnected")
        }
        
    }
    public override func viewWillAppear(_ animated: Bool) {
        
        UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
        UIApplication.shared.setStatusBarHidden(false, with: .fade)
        UIApplication.shared.statusBarOrientation = .landscapeRight
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
        GCKCastContext.sharedInstance().sessionManager.add(self)
        
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        if self.appD.isReadyToCast == false{
            GCKCastContext.sharedInstance().sessionManager.remove(self)
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        UIApplication.shared.setStatusBarHidden(false, with: .fade)
        UIApplication.shared.statusBarOrientation = .portrait
        self.appD.allowRotate = false
    }
    
    @objc func pausePlayer()
    {
        if let player = self.player
        {
            UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
            UIApplication.shared.setStatusBarHidden(false, with: .fade)
            UIApplication.shared.statusBarOrientation = .landscapeRight
            player.pause()
            
        }
    }
    
    //chromecast playbtnclicked
    
    @objc func chromeCastPlaybtnClicked(){
        if self.remoteClient != nil && self.appD.activeCasting{
            self.remoteClient.pause()
            self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
            //            self.Castview.castPlaybtn.setFATitleColor(color: UIColor.buttonColor())
            //            self.Castview.castPlaybtn.setFAIcon(icon: .FAPlay, iconSize: 30, forState: .normal)
            self.appD.activeCasting = false
        }else{
            if self.remoteClient != nil {
                self.remoteClient.play()
                self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                //                self.Castview.castPlaybtn.setFATitleColor(color: UIColor.buttonColor())
                //                self.Castview.castPlaybtn.setFAIcon(icon: .FAPause, iconSize: 30, forState: .normal)
                self.appD.activeCasting = true
            }
        }
    }
    //chromecast subtitlebtn clicked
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
        self.present(navbar, animated: true, completion: nil)
    }
    
    override public func viewDidLoad() {
        if UserDefaults.standard.string(forKey:"always_play_best") == "1"{
            self.appD.videoResolution = "BEST"
        }
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.autoPlayView = AutoPlayView(frame: CGRect(x: 0, y: 0, width: self.view.frame.height, height: self.view.frame.width))
        self.autoPlayView.isHidden = false
        
        if self.PlayerVCInputDataArray.count > 0 {
            if !UserDefaults.standard.bool(forKey: "is_autoplay_enabled") || self.PlayerVCInputDataArray[0].content_types_id != "3" || self.appD.isComingFromOffline || (self.PlayerVCInputDataArray[0].playTraier != "") || self.isComingFromOffline{
                if self.PlayerVCInputDataArray[0].playTraier == "false" {
                    self.appD.isAutoPlayEnable = true
                }else{
                    self.appD.isAutoPlayEnable = false
                }
            }
        }
        if UserDefaults.standard.bool(forKey: "is_autoplay_enabled") && self.appD.isAutoPlayEnable{
            if self.appD.nextMedia.count > 0{
                self.getMediaQueueNext(stream_uniq_id: self.appD.nextMedia[0].stream_uniq_id)
            }
            if self.appD.prevMedia.count > 0{
                self.getMediaQueuePrev(stream_uniq_id: self.appD.prevMedia[0].stream_uniq_id)
            }
        }
        UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
        UIApplication.shared.setStatusBarHidden(false, with: .fade)
        UIApplication.shared.statusBarOrientation = .landscapeRight
        
        self.appD.window?.backgroundColor = UIColor.appbackgroundColor()
        
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        self.isGetVideoDetail = true
        
        GCKCastContext.sharedInstance().sessionManager.add(self)
        
        NotificationCenter.default.addObserver(self, selector: #selector(playDurationDismiss), name: NSNotification.Name(rawValue: "playDurationEnd"), object: nil)
        let array = ["A", "B"]
        UserDefaults.standard.set(array, forKey: "test")
       
        
        //Subtitle notification observer here noq
        NotificationCenter.default.addObserver(self, selector: #selector(subtitleFuncCalled), name: NSNotification.Name(rawValue: "subtitleFuncCalled"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.pausePlayer), name: NSNotification.Name(rawValue: "pausePlayer"), object: nil)
        
        //Resolution notification observer here noq
        NotificationCenter.default.addObserver(self, selector: #selector(resolutionFuncIndexValueChangedFunc(_:)), name: NSNotification.Name(rawValue: "resolutionFuncIndexValueChanged"), object: nil)
        
        //Subtitle notification observer here
        NotificationCenter.default.addObserver(self, selector: #selector(subtitleFuncIndexValueChanged(_:)), name: NSNotification.Name(rawValue: "subtitleFuncIndexValueChanged"), object: nil)
        
        //Subtitle click on off then below notification obbserver now
        NotificationCenter.default.addObserver(self, selector: #selector(subtitleOFF(_:)), name: NSNotification.Name(rawValue: "subtitleOFFN"), object: nil)
        
        // Register to receive notification in your class
        NotificationCenter.default.addObserver(self, selector: #selector(self.startDownload(_:)), name: NSNotification.Name(rawValue: "Resolution"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(videoResolutionVCDismissFunc), name: NSNotification.Name(rawValue: "videoResolutionVCDismiss"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(airplayChanged), name: AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance())
        
        NotificationCenter.default.addObserver(self, selector: #selector(PlayerViewController.updateValue(_:)), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
        self.downloadButton.accessibilityIdentifier = "download"
        
        ///Code addedd for audio should play while ringer goes silent
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("error is gone");
        }
        
        if self.appD.isComingFromOffline == false
        {
            
            if self.checkIfFileExistInOffline()
            {
                self.downloadButton.isHidden = true
            }
            else
            {
                
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(PlayerViewController.handleTap(_:)))
                self.downloadButton.addGestureRecognizer(tapGesture)
                self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
                
                
                if UserDefaults.standard.string(forKey: "is_offline") == "1"
                {
                    if self.PlayerVCInputDataArray[0].playTraier != ""
                    {
                        self.downloadButton.isHidden = true
                        self.appD.isLiveStreamContent = false
                    }else
                    {
                        
                        if UserDefaults.standard.string(forKey: "download_status") == "1"
                        {
                            if self.PlayerVCInputDataArray[0].videoUrl.contains(".m3u8")
                            {
                                self.played_length = ""
                                self.downloadButton.isHidden = true
                                self.appD.isLiveStreamContent = true
                                
                            }else{
                                self.downloadButton.isHidden = true
                                self.appD.isLiveStreamContent = false
                                
                                self.checkForDownload()
                                
                                
                            }
                        }
                        else
                        {
                            if self.PlayerVCInputDataArray[0].videoUrl.contains(".m3u8")
                            {
                                self.played_length = ""
                                self.downloadButton.isHidden = true
                                self.appD.isLiveStreamContent = true
                                
                            }else{
                                self.downloadButton.isHidden = true
                                self.appD.isLiveStreamContent = false
                                
                            }
                        }
                        
                    }
                }else
                {
                    if self.PlayerVCInputDataArray[0].videoUrl.contains(".m3u8")
                    {
                        self.played_length = "0"
                        self.downloadButton.isHidden = true
                        self.appD.isLiveStreamContent = true
                        
                    }else{
                        self.downloadButton.isHidden = true
                        self.appD.isLiveStreamContent = false
                        
                    }
                }
                
                
            }
        }
        //Back button clicked then below notification call now
        NotificationCenter.default.addObserver(self, selector: #selector(dismissPageFunc), name: NSNotification.Name(rawValue: "dismissPage"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(dismissPageFuncAutoPlay), name: NSNotification.Name(rawValue: "dismissPageAutoPlay"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(playButtonClickedFunc), name: NSNotification.Name(rawValue: "playButtonClicked"), object: nil)
        //added by santanu for player page details color
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.nameLabel.textColor = UIColor.textColor()
        self.storyView.textColor = UIColor.hintcolor()
        self.genreLabel.textColor = UIColor.hintcolor()
        self.censoredRating.textColor = UIColor.hintcolor()
        self.dateDurationLabel.textColor = UIColor.hintcolor()
        self.releaseDateLabel.textColor = UIColor.hintcolor()
        
        self.censoredRating.font = UIFont.ratingFont()
        self.dateDurationLabel.font = UIFont.ratingFont()
        self.nameLabel.font = UIFont.showLabel()//UIColor.textColor()
        self.genreLabel.font = UIFont.genereLabel()
        self.releaseDateLabel.font = UIFont.ratingFont()
        
        //check for offloine or not
        if self.appD.isComingFromOffline == true
        {
            
            self.nameLabel.text = self.movieName
            if self.durations != "null"{
                self.dateDurationLabel.text = self.durations
            }
            if self.storys != "null"{
                self.storyView.text = self.storys.htmlToString
            }
            if self.genres != "null"{
                self.genreLabel.text = self.genres.replacingOccurrences(of: ",", with: ", ")
            }
            //hide download button
            self.downloadButton.isHidden = true
            
        }else{
            
            let cen_rating = self.PlayerVCInputDataArray[0].contentCensorRating
            if cen_rating == "null" {
                self.censoredRating.text = ""
            }
            else {
                self.censoredRating.text = cen_rating
            }
            
            self.nameLabel.text = self.PlayerVCInputDataArray[0].contentName
            
            if self.PlayerVCInputDataArray[0].contentVideoDuration == "null"
            {
                self.dateDurationLabel.text = ""
            }else{
                self.dateDurationLabel.text = self.PlayerVCInputDataArray[0].contentVideoDuration
            }
            if self.PlayerVCInputDataArray[0].contentStory != "null"
            {
                self.storyView.text = self.PlayerVCInputDataArray[0].contentStory.htmlToString
            }
            
            if self.PlayerVCInputDataArray[0].contentGenre != "null"
            {
                
                self.genreLabel.text = self.PlayerVCInputDataArray[0].contentGenre.replacingOccurrences(of: ",", with: ", ")
            }
            if self.PlayerVCInputDataArray[0].releaseYear != ""
            {
                let data = self.PlayerVCInputDataArray[0].releaseYear.components(separatedBy: "-")
                self.releaseDateLabel.text = data[0]
                self.releaseDateLabel.font = UIFont.genereLabel()
                self.releaseDateLabel.isHidden = false
                
            }
            else{
                self.releaseDateLabel.isHidden = true
            }
            
            self.actualVideoUrl = URL(fileURLWithPath: self.PlayerVCInputDataArray[0].videoUrl)
        }
        
        if (self.dateDurationLabel.text != "" && self.censoredRating.text != "") || (self.dateDurationLabel.text != "" && self.releaseDateLabel.text != ""){
            self.dateDurationLabel.text = self.dateDurationLabel.text! + " | "
        }
        
        if self.censoredRating.text != "" && self.releaseDateLabel.text != ""{
            self.censoredRating.text = self.censoredRating.text! + " | "
        }
        
        
        if self.appD.isComingFromOffline == false
        {
            if self.played_length == "0"
                
            {
                self.readyToPlay()
            }
            else{
                self.resumeFunc()
            }
        }
        else
        {
            if self.played_length == ""{
                self.readyToPlay()
            }
            else
            {
                self.resumeWatchFuncOffline()
            }
        }
        
        if UIDevice.current.deviceType == .iPad
        {
            self.playerViewCons.constant = 550
        }
        else if Device.IS_IPHONE_X {
            self.playerViewCons.constant = 350
        }
        else
        {
            self.playerViewCons.constant = 200
        }
        
        if UserDefaults.standard.string(forKey: "isChromecastEnable") == "0"{
            self.player.controlView.googleCastButton.isHidden = true
        }
        else{
            self.player.controlView.googleCastButton.isHidden = true
        }
        
        self.nameLabel.isHidden = true
        self.genreLabel.isHidden = true
        self.dateDurationLabel.isHidden = true
        self.censoredRating.isHidden = true
        self.releaseDateLabel.isHidden = true
        self.storyView.isHidden = true
    }
    
    func getMediaQueue(stream_uniq_id: String){
        
        self.objectC.getmediaqueueWebService(["authToken": self.appD.authToken,"stream_uniq_id": stream_uniq_id, "lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getmediaqueue") { (succeeded: Bool, msg: String, prevMedia: MediaQueueModel, nextMedia: MediaQueueModel)  -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                
                if(!succeeded){
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }else{
                    if prevMedia.content_uniq_id != "" {
                        self.appD.prevMedia.append(prevMedia)
                        BMPlayerControlView.shared.controlViewAnimation(isShow: true)
                        self.isContentAuthorized(muvi_uniq_id: prevMedia.content_uniq_id, muvi_stream_uniq_id: prevMedia.stream_uniq_id, isPrev: true)
                        
                        
                        
                    }
                    if nextMedia.content_uniq_id != "" {
                        self.appD.nextMedia.append(nextMedia)
                        BMPlayerControlView.shared.controlViewAnimation(isShow: true)
                        self.isContentAuthorized(muvi_uniq_id: nextMedia.content_uniq_id, muvi_stream_uniq_id: nextMedia.stream_uniq_id, isPrev: false)
                        
                    }
                }
            })
        }
    }
    
    func getMediaQueueNext(stream_uniq_id: String){
        
        self.objectC.getmediaqueueWebService(["authToken": self.appD.authToken,"stream_uniq_id": stream_uniq_id, "lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getmediaqueue") { (succeeded: Bool, msg: String, prevMedia: MediaQueueModel, nextMedia: MediaQueueModel)  -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                
                if(!succeeded){
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }else{
                    if nextMedia.content_uniq_id != "" {
                        self.appD.nextMedia.append(nextMedia)
                        BMPlayerControlView.shared.controlViewAnimation(isShow: true)
                        self.isContentAuthorized(muvi_uniq_id: nextMedia.content_uniq_id, muvi_stream_uniq_id: nextMedia.stream_uniq_id, isPrev: false)
                        
                    }
                }
            })
        }
    }
    
    func getMediaQueuePrev(stream_uniq_id: String){
        
        self.objectC.getmediaqueueWebService(["authToken": self.appD.authToken,"stream_uniq_id": stream_uniq_id, "lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getmediaqueue") { (succeeded: Bool, msg: String, prevMedia: MediaQueueModel, nextMedia: MediaQueueModel)  -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                
                if(!succeeded){
                    self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                }else{
                    if prevMedia.content_uniq_id != "" {
                        self.appD.prevMedia.append(prevMedia)
                        BMPlayerControlView.shared.controlViewAnimation(isShow: true)
                        self.isContentAuthorized(muvi_uniq_id: prevMedia.content_uniq_id, muvi_stream_uniq_id: prevMedia.stream_uniq_id, isPrev: true)
                    }
                }
            })
        }
        
        
    }
    
    
    func isContentAuthorized(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        
        let purchaseType = (self.content_types_id == "3") ? "episode" : "show"
        
        var user_id = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            user_id = UserDefaults.standard.string(forKey: "UserIdForGuest") ?? ""
        }
        else{
            if let c = UserDefaults.standard.object(forKey: "id"){
                user_id = c as! String
            }
            else{
                return
            }
        }
        self.objectC.checkPPVSubscription(["authToken": self.appD.authToken, "user_id": user_id, "movie_id": muvi_uniq_id, "season_id": self.season_id, "episode_id": muvi_stream_uniq_id,"purchase_type":purchaseType,"country":UserDefaults.standard.object(forKey: "countryRestrictionValue") as! String], url: appD.appBaseUrl + "isContentAuthorized") { (succeeded: Bool, msg: String,_ data:PPVCheckModel) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
                
                if(!succeeded){
                    
                    
                }
                else
                {
                    
                    if data.status! == "OK" && data.code! == 429{
                        if isPrev{
                            if self.appD.prevMedia.count > 0{
                                if let index = self.appD.prevMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                                    self.appD.prevMedia[index].isPurchased = true
                                }
                                
                            }
                        }
                        else{
                            if self.appD.nextMedia.count > 0{
                                if let index = self.appD.nextMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                                    self.appD.nextMedia[index].isPurchased = true
                                }
                                
                            }
                        }
                        self.getVideoDetailsAutoPlay(muvi_uniq_id: muvi_uniq_id, muvi_stream_uniq_id: muvi_stream_uniq_id, isPrev: isPrev)
                    }
                    else{
                        var purchaseMessage = ""
                        switch data.code{
                        case 425, 430:
                            purchaseMessage = UserDefaults.standard.string(forKey:"activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video."
                            break;
                        case 426:
                            purchaseMessage =
                                UserDefaults.standard.string(forKey: "activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video."
                            break;
                        case 427:
                            purchaseMessage = UserDefaults.standard.string(forKey: "content_not_available_in_your_country") ?? "This video is not allowed to play in your country."
                            break;
                        case 428:
                            purchaseMessage = UserDefaults.standard.string(forKey:"crossed_max_limit_of_watching") ?? "You are not authorized to view this content. Sorry, you have crossed the maximum limit of watching this content."
                            break;
                        case 431:
                            purchaseMessage = UserDefaults.standard.string(forKey:"no_content") ?? "No content to display"
                            break;
                        default:
                            purchaseMessage = UserDefaults.standard.string(forKey:"activate_subscription_watch_video") ?? "You are not authorized to view this content.Please activate your subscription to watch video."
                            break;
                        }
                        
                        if isPrev{
                            if self.appD.prevMedia.count > 0{
                                if let index = self.appD.prevMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                                    self.appD.prevMedia[index].purchaseMessage = purchaseMessage
                                    self.appD.prevMedia[index].videoUrl = ""
                                }
                                
                            }
                        }
                        else{
                            if self.appD.nextMedia.count > 0{
                                if let index = self.appD.nextMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                                    self.appD.nextMedia[index].purchaseMessage = purchaseMessage
                                    self.appD.nextMedia[index].videoUrl = ""
                                }
                                
                            }
                        }
                    }
                }
            })
        }
        
    }
    
    func getVideoDetailsAutoPlay(muvi_uniq_id:String, muvi_stream_uniq_id:String, isPrev: Bool){
        
        self.objectC.getVideoDetailsApi(["authToken": appD.authToken,"content_uniq_id": muvi_uniq_id, "stream_uniq_id": muvi_stream_uniq_id,"internet_speed":UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0","lang_code": (self.appD.lang) ?? "en"], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String,_ data:VideoDetailsModel, _ resolutionData: [videoDetails]) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert\
                
                
                
                if(!succeeded){
                    
                }
                    
                else
                    
                {
                    PIPVideoPlayer.shared.hideVideo()
                    print("MYVIDEODATA:-\(data)")
                    var videoUrl = data.videoUrl
                    _ = data.licenceUrl
                    _ =  UserDefaults.standard.string(forKey: "resume_watch_status") == "1" ? (data.playedLength) : "0"
                    _ = data.videoResolution
                    
                    if data.studio_approved_url != ""{
                        videoUrl = data.studio_approved_url
                    }
                    if let indexPrev = self.appD.prevMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                        self.appD.prevMedia[indexPrev].videoUrl = videoUrl ?? ""
                        self.appD.prevMedia[indexPrev].videoResolution = resolutionData
                    }
                    if let indexNext = self.appD.nextMedia.firstIndex(where: {$0.stream_uniq_id == muvi_stream_uniq_id}){
                        self.appD.nextMedia[indexNext].videoUrl = videoUrl ?? ""
                        self.appD.nextMedia[indexNext].videoResolution = resolutionData
                    }
                }
                
            })
        }
        
    }
    override public var prefersHomeIndicatorAutoHidden: Bool {
        return true
    }
    
    ///This Methos is called when Play duartion time is over and show a alert message
    @objc func playDurationDismiss(){
        
        guard let player = self.player else{
            print("no player found")
            return
        }
        if self.player.isPlaying{
            self.player.pause()
        }
        var enable_subs = "You have exceeded the total duration limit for playing the content. Please subscribe to watch more"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"enable_subs")
        {
            enable_subs = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: "Alert", message: enable_subs, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            self.dismiss(animated: true, completion: nil)
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    var imageView = UIImageView(frame:CGRect(x:0, y:0, width:400, height:150));
    //func for airplay by sujit
    /// airplayChanged : function for Airplay
    /// - Returns: Bool
    @objc func airplayChanged() -> Bool {
        
        //        self.imageView.frame = CGRect(x:0, y:45, width:view.frame.width, height:player.frame.height - 45)
        //        self.airPlayWidth = self.imageView.frame.width
        //        self.airPlayHeight = self.imageView.frame.height + 45
        
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        for output in currentRoute.outputs {
            
            
            print("Output Types\(output.portType)")
            if output.portType == AVAudioSession.Port.airPlay {
                print("Airplay Device connected with name: \(output.portName)")
                self.appD.airplayConnected = true
                self.player.controlView.settingButton.isHidden = true
                self.player.controlView.subtitleLabel.isHidden = true
                self.player.controlView.subtitleBackView.isHidden = true
                
                
                //                imageView.image = UIImage(named:"airplay.png")
                //                self.view.addSubview(imageView)
                
                
            }
                
            else{
                //if output.portType == AVAudioSessionPortAirPlay {
                self.appD.airplayConnected = false
                self.player.controlView.settingButton.isHidden = false
                self.player.controlView.subtitleLabel.isHidden = false
                self.imageView.removeFromSuperview()
                
                //}
            }
            
        }
        
        print("Disconnect Airplay")
        
        return self.appD.airplayConnected
    }
    /// checkForDownload : function for Checking Download
    /// - Returns: Void
    func checkForDownload()
    {
        print("Count of Download:- \(self.downloadManager.downloadingArray.count)")
        var arry = self.downloadManager.downloadingArray
        for index:Int in 0  ..< arry.count {
            let model = arry[index]
            print("Here\(String(describing: model.fileName))")
            if self.PlayerVCInputDataArray[0].videoUrl != "" {
                let url = URL(string: self.PlayerVCInputDataArray[0].videoUrl)
                if model.fileName! == url?.lastPathComponent{
                    
                    self.download_index = index
                    if (self.downloadButton) != nil{
                        self.downloadButton.setIndicatorStatus(ACPDownloadStatus.indeterminate)
                        checkTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(self.checkupdateProgress), userInfo: ["model":model], repeats: true);
                        self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                        self.isDownloading = 1
                        //self.downloadButton.setProgress(model.progress, animated: true)
                    }
                }
                else{
                    self.isDownloading = 0
                }
            }
        }
    }
    
    /// checkupdateProgress : function for checking UpdateProgress
    /// - Parameter _timer: Allows Timer
    /// - Returns: Void
    
    @objc func checkupdateProgress(_ timer:Timer)
    {
        
        let defauls = UserDefaults.standard
        if let c = defauls.value(forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state") as? Float
        {
            
            print("check progres-\(c)")
            //self.downloadButton.setProgress(c as! Float, animated: true)
            
            if c  > 0.98{
                timer.invalidate()
                self.downloadButton.isHidden = true
                let defaults = UserDefaults.standard
                defaults.removeObject(forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state")
                defaults.synchronize()
                return
            }
            self.downloadButton.setProgress(c , animated: true)
        }
    }
    
    
    @objc func playButtonClickedFunc()
    {
        if self.player != nil
        {
            self.setupPlayerResource()
            
        }
    }
    /// videoResolutionVCDismissFunc : function for DismissResolutionView
    /// - Returns: Void
    @objc func videoResolutionVCDismissFunc()
    {
        self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
        self.isDownloading = 0
        
        self.startedDownloading = false
    }
    //download multiple resolution url notification here
    /// startDownload : function for Downloading Multiple url notification
    /// - Parameter _notification: Allows NSNotification
    /// - Returns: Void
    
    @objc func startDownload(_ notification: NSNotification){
        
        if let url = notification.userInfo?["URL"] as? String {
            
            let mlvUrl = url
            
            self.mlvTokenUrl = mlvUrl
            
            print("Token url:- \(mlvUrl)")
            
            let request:NSMutableURLRequest = NSMutableURLRequest(url: NSURL(string: mlvUrl)! as URL)
            request.httpMethod = "HEAD"
            
            var _ : NSURLConnection = NSURLConnection(request: request as URLRequest, delegate: self)!
            
        }
    }
    
    
    //check file exits in offline or not
    /// checkIfFileExistInOffline : function for check file exits in offline or not
    /// - Returns: Bool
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
            if self.appD.isComingFromOffline == false{
                if (self.PlayerVCInputDataArray[0].movie_stream_uniq_id) != ""{
                    let fileURL  : NSString = self.PlayerVCInputDataArray[0].movie_stream_uniq_id as NSString
                    print("Url:- \(fileURL)")
                    let fileName : NSString = fileURL.lastPathComponent as NSString
                    
                    self.ac = fileName as String
                    if(self.ac.contains("?")){
                        self.ac = self.ac.strstr(needle: "?", beforeNeedle: true)!
                    }
                    print(self.ac)
                    
                }
            }
            else
            {
                if (steamUniqId) != nil{
                    let fileURL  : NSString = steamUniqId as NSString
                    print("Url:- \(fileURL)")
                    let fileName : NSString = fileURL.lastPathComponent as NSString
                    
                    self.ac = fileName as String
                    if(self.ac.contains("?")){
                        self.ac = self.ac.strstr(needle: "?", beforeNeedle: true)!
                    }
                    print(self.ac)
                }
            }
            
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
                if (movieurls == self.ac)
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
    
    
    @objc func dismissPageFuncAutoPlay(){
        
        
        self.player.offlinePlay = true
        if self.appD.isComingFromOffline == false{
            if let con = self.player
            {
                if let c = self.self.player.avPlayer{
                    self.player.resume_time = String(CMTimeGetSeconds((self.player.avPlayer?.currentTime())!))
                    self.player.endTime = CMTimeGetSeconds((self.player.avPlayer?.currentTime())!)
                }
                
                if let con = self.player.timer
                {
                    self.player.timer.invalidate()
                    self.player.timer = nil
                }
                
                self.player.played_length = String(self.player.currentPosition)
                
                //timer invalid here
                if self.player.timer != nil{
                    self.player.timer.invalidate()
                    self.player.timer = nil
                    if self.player.bufferLogTimer != nil{
                        self.player.bufferLogTimer.invalidate()
                        self.player.bufferLogTimer = nil
                    }
                }
                
                if self.player.controlView.playerLastState == .playedToTheEnd
                {
                    
                    self.player.is_active_stream_closed = 1
                    
                    self.player.callVideoLogs("complete")
                    //self.dismiss
                    
                    
                }else{
                    self.player.is_active_stream_closed = 1
                    self.player.callVideoLogs("halfplay")
                    
                }
                
                //                self.player.bufferLogTimerFunc()
                
            }
        }else
        {
            
            //update CDT = CT
            let CT = Int(getCurrentMillis())
            let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
            
            let database = FMDatabase(path: documents.path)
            
            if !(database?.open())! {
                print("Unable to open database")
                
            }
            else{
                do {
                    var length_value = 0.0
                    
                    if self.player.controlView.playerLastState == .playedToTheEnd{
                        
                        length_value = 0.0
                    }
                    else
                    {
                        length_value = self.player.currentPosition
                    }
                    
                    print(length_value)
                    let query = "UPDATE Access_Watch_Table SET updated_server_current_time = ?, played_length = ? WHERE movie_stream_uniq_id = ?"
                    
                    try database?.executeUpdate(query, values: [CT,length_value,steamUniqId])
                    
                    
                } catch let error as NSError {
                    print("failed: \(error.localizedDescription)")
                }
                database?.commit()
                database?.close()
            }
            if(Reachability.isConnectedToNetwork()){
                
                if let con = self.player
                {
                    if let c = self.self.player.avPlayer{
                        self.player.resume_time = String(CMTimeGetSeconds((self.player.avPlayer?.currentTime())!))
                        self.player.endTime = CMTimeGetSeconds((self.player.avPlayer?.currentTime())!)
                    }
                    
                    if let con = self.player.timer
                    {
                        self.player.timer.invalidate()
                        self.player.timer = nil
                    }
                    
                    self.player.played_length = String(self.player.currentPosition)
                    
                    //timer invalid here
                    if self.player.timer != nil{
                        self.player.timer.invalidate()
                        self.player.timer = nil
                        if self.player.bufferLogTimer != nil{
                            self.player.bufferLogTimer.invalidate()
                            self.player.bufferLogTimer = nil
                        }
                    }
                    
                    if self.player.controlView.playerLastState == .playedToTheEnd
                    {
                        
                        self.player.is_active_stream_closed = 1
                        if self.player.offlinePlay {
                            self.player.offlinePlay = false
                            self.player.callVideoLogs("complete")
                        }
                        
                    }else{
                        self.player.is_active_stream_closed = 1
                        if self.player.offlinePlay {
                            self.player.offlinePlay = false
                            self.player.callVideoLogs("halfplay")
                            
                        }
                        
                    }
                    //                    self.player.bufferLogTimerFunc()
                    
                }
            }
        }
        self.player?.pause()
        self.player.playerLayer?.pause()
        self.player.playerLayer?.prepareToDeinit()
        self.dismiss(animated: true, completion: nil)
        
        /*self.dismiss(animated: true) {
         if !self.appD.isComingFromOffline{
         PIPVideoPlayer.shared.currentURL = nil
         if self.PlayerVCInputDataArray.count > 0{
         self.PlayerVCInputDataArray[0].videoUrl = self.appD.autoPlayNonDRMURL
         }
         PIPVideoPlayer.shared.showVideo(videoData: self.PlayerVCInputDataArray[0], in: UIApplication.shared.windows[UIApplication.shared.windows.count - 1])
         }
         
         }*/
    }
    //dismiss func called when we clicked on the player back button
    /// dismissPageFunc : function for dismiss when clicked the player back button
    /// - Returns: Void
    @objc func dismissPageFunc()
    {
        
        
        self.player.offlinePlay = true
        if self.appD.isComingFromOffline == false{
            if self.player != nil
            {
                if self.self.player.avPlayer != nil{
                    self.player.resume_time = String(CMTimeGetSeconds((self.player.avPlayer?.currentTime())!))
                    self.player.endTime = CMTimeGetSeconds((self.player.avPlayer?.currentTime())!)
                }
                
                if self.player.timer != nil
                {
                    self.player.timer.invalidate()
                    self.player.timer = nil
                }
                
                self.player.played_length = String(self.player.currentPosition)
                
                //timer invalid here
                if self.player.timer != nil{
                    self.player.timer.invalidate()
                    self.player.timer = nil
                    if self.player.bufferLogTimer != nil{
                        self.player.bufferLogTimer.invalidate()
                        self.player.bufferLogTimer = nil
                    }
                }
                
                if self.player.controlView.playerLastState == .playedToTheEnd
                {
                    
                    self.player.is_active_stream_closed = 1
                    
                    self.player.callVideoLogs("complete")
                    //self.dismiss
                    
                    
                }else{
                    self.player.is_active_stream_closed = 1
                    self.player.callVideoLogs("halfplay")
                    
                }
                
                //                self.player.bufferLogTimerFunc()
                
            }
        }else
        {
            
            //update CDT = CT
            let CT = Int(getCurrentMillis())
            let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
            
            let database = FMDatabase(path: documents.path)
            
            if !(database?.open())! {
                print("Unable to open database")
                
            }
            else{
                do {
                    var length_value = 0.0
                    
                    if self.player.controlView.playerLastState == .playedToTheEnd{
                        
                        length_value = 0.0
                    }
                    else
                    {
                        length_value = self.player.currentPosition
                    }
                    
                    print(length_value)
                    let query = "UPDATE Access_Watch_Table SET updated_server_current_time = ?, played_length = ? WHERE movie_stream_uniq_id = ?"
                    
                    try database?.executeUpdate(query, values: [CT,length_value,steamUniqId])
                    
                    
                } catch let error as NSError {
                    print("failed: \(error.localizedDescription)")
                }
                database?.commit()
                database?.close()
            }
            if(Reachability.isConnectedToNetwork()){
                
                if let con = self.player
                {
                    if let c = self.self.player.avPlayer{
                        self.player.resume_time = String(CMTimeGetSeconds((self.player.avPlayer?.currentTime())!))
                        self.player.endTime = CMTimeGetSeconds((self.player.avPlayer?.currentTime())!)
                    }
                    
                    if let con = self.player.timer
                    {
                        self.player.timer.invalidate()
                        self.player.timer = nil
                    }
                    
                    self.player.played_length = String(self.player.currentPosition)
                    
                    //timer invalid here
                    if self.player.timer != nil{
                        self.player.timer.invalidate()
                        self.player.timer = nil
                        if self.player.bufferLogTimer != nil{
                            self.player.bufferLogTimer.invalidate()
                            self.player.bufferLogTimer = nil
                        }
                    }
                    
                    if self.player.controlView.playerLastState == .playedToTheEnd
                    {
                        
                        self.player.is_active_stream_closed = 1
                        if self.player.offlinePlay {
                            self.player.offlinePlay = false
                            self.player.callVideoLogs("complete")
                        }
                        
                    }else{
                        self.player.is_active_stream_closed = 1
                        if self.player.offlinePlay {
                            self.player.offlinePlay = false
                            self.player.callVideoLogs("halfplay")
                            
                        }
                        
                    }
                    //                    self.player.bufferLogTimerFunc()
                    
                }
            }
        }
        
        self.player.playerLayer?.prepareToDeinit()
        
        
        self.dismiss(animated: true) {
            if !self.appD.isComingFromOffline{
                PIPVideoPlayer.shared.currentURL = nil
                if self.PlayerVCInputDataArray.count > 0{
                    self.PlayerVCInputDataArray[0].videoUrl = self.appD.autoPlayNonDRMURL
                }
                PIPVideoPlayer.shared.showVideo(videoData: self.PlayerVCInputDataArray[0], in: UIApplication.shared.windows[UIApplication.shared.windows.count - 1])
            }
            
        }
    }
    /// updateValue : function for updating current time and duration played
    /// - Parameter _notification: Allows NSNotification
    /// - Returns: Void
    @objc func updateValue(_ notification: NSNotification){
        
        if self.appD.isComingFromOffline == true{
            //update CDT = CT
            let CT = Int(getCurrentMillis())
            let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
            
            
            let database = FMDatabase(path: documents.path)
            
            if !(database?.open())! {
                print("Unable to open database")
                
            }
            else{
                do {
                    
                    
                    
                    let length_value = self.player.currentPosition
                    
                    let query = "UPDATE Access_Watch_Table SET updated_server_current_time = ?, played_length = ? WHERE movie_stream_uniq_id = ?"
                    
                    try database?.executeUpdate(query, values: [CT,length_value,steamUniqId])
                    
                } catch let error as NSError {
                    print("failed: \(error.localizedDescription)")
                }
                database?.close()
            }
        }
    }
    
    
    //get current milisec by durga
    /// getCurrentMillis : function for getting current millisec
    /// - Returns: Int64
    func getCurrentMillis()->Int64 {
        return Int64(Date().timeIntervalSince1970 * 1000)
    }
    
    
    
    //when clicked on download b utton thewn below func called
    /// handleTap : function when clicked on download button
    /// - Parameter _sender: Allows UITapGestureRecognizer
    /// - Returns: Void
    @objc func handleTap(_ sender: UITapGestureRecognizer)  {
        
        if self.isDownloading == 0{
            
            let defaults = UserDefaults.standard
            if let c = defaults.bool(forKey: "isSubscribedTrue") as? Bool{
                if c == false{
                    self.downloadButton.setIndicatorStatus(ACPDownloadStatus.indeterminate)
                    self.isDownloading = 2
                    DispatchQueue.main.async(execute: { () -> Void in
                        self.testDownloadSpeed()
                        
                        
                    })
                    
                    
                }
                else{
                    
                }
            }
            else
            {
                
                DispatchQueue.main.async(execute: { () -> Void in
                    self.downloadButton.setIndicatorStatus(ACPDownloadStatus.indeterminate)
                    self.isDownloading = 2
                    self.testDownloadSpeed()
                })
            }
            
        }
        else if isDownloading == 2 {
            
            
        }
            
        else{
            // Create the alert controller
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
                print("Download Index:\(self.download_index)")
                
                print("Count of Download:- \(self.downloadManager.downloadingArray.count)")
                
                self.downloadManager.cancelTaskAtIndex(self.download_index)
                //self.downloadManager.downloadingArray.remove(at: self.download_index)
                
                //  self.appD.downloadSessionArray.remove(at: self.appD.downloadSessionArray.index(of: self.PlayerVCInputDataArray[0].contentName)!)
                self.isDownloading = 0
                self.startedDownloading = false
                self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
                if (self.updateTimer) != nil{
                    self.updateTimer.invalidate()
                }
                
                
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
        
    }
    
    //use below func to display the download content MB/size
    /// connection : function to display the download content MB/size
    /// - Parameter _connection: Allows NSURLConnection
    /// - Parameter didReceive response: Allows URLResponse
    /// - Returns: Void
    public func connection(_ connection: NSURLConnection, didReceive response: URLResponse)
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
        print("Video url size : \(size/1024/1024)MB")
        print("Video url size in KB:\(size/1024)")
        
        let sieInKb = size/1024
        self.appD.urlSize = sieInKb/1024
        
        // Create the alert controller
        let alertController = UIAlertController(title: size_txt + ":\(String(format: "%.1f",CGFloat(size/1024)/1024))" + "MB", message: msg, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: yes, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            let fileURL  : NSString = self.PlayerVCInputDataArray[0].videoUrl as NSString
            print("Url:- \(fileURL)")
            let fileName : NSString = fileURL.lastPathComponent as NSString
            print("fileNamehere:- \(fileName)")
            
            self.ac = fileName as String
            if(self.ac.contains("?")){
                self.ac = self.ac.strstr(needle: "?", beforeNeedle: true)!
            }
            
            
            //add by durga
            let defaults = UserDefaults.standard
            
            defaults.setValue(self.PlayerVCInputDataArray[0].muvi_uniq_id, forKey: (self.ac as String) + "MID")
            defaults.setValue(self.PlayerVCInputDataArray[0].movie_stream_uniq_id, forKey: (self.ac as String) + "SID")
            defaults.setValue("", forKey: (self.ac as String) + "LID")
            defaults.setValue(self.sessionId, forKey: self.PlayerVCInputDataArray[0].contentName as String)
            defaults.synchronize()
            /////
            
            
            if (self.PlayerVCInputDataArray[0].videoUrl) != ""{
                let fileURL  : NSString = self.PlayerVCInputDataArray[0].videoUrl as NSString
                print("UrlPlayerVCInputDataArray:- \(fileURL)")
                let fileName : NSString = fileURL.lastPathComponent as NSString
                
                self.ac = fileName as String
                if(self.ac.contains("?")){
                    self.ac = self.ac.strstr(needle: "?", beforeNeedle: true)!
                }
                print("fileNamePlayerVCInputDataArray:- \(fileURL)")
                
                
                
                let c = URL(string: self.PlayerVCInputDataArray[0].videoUrl)
                let clastPath = c?.lastPathComponent
                self.fileName = clastPath
                
                
                
                self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                self.isDownloading = 1
                self.downloadManager.addDownloadTask(self.ac, fileURL: fileURL.addingPercentEscapes(using: String.Encoding.utf8.rawValue)!, destinationPath: MZUtility.baseFilePath)}
            
            
        }
        let cancelAction = UIAlertAction(title: no, style: UIAlertAction.Style.cancel) {
            UIAlertAction in
            NSLog("Cancel Pressed")
            self.isDownloading = 0
            self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
        }
        
        // Add the actions
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        //Present the controller
        self.present(alertController, animated: true, completion: nil)
        
        
    }
    
    
    func delay(_ seconds: Double, completion:@escaping ()->()) {
        let popTime = DispatchTime.now() + Double(Int64( Double(NSEC_PER_SEC) * seconds )) / Double(NSEC_PER_SEC)
        
        DispatchQueue.main.asyncAfter(deadline: popTime) {
            completion()
        }
    }
    
    // Use below func when we clicked on the subtitle off button
    /// subtitleOFF : function called when  we clicked on the subtitle off button
    /// - Parameter _not: Allows NSNotification
    /// - Returns: Void
    @objc func subtitleOFF(_ not:NSNotification)
    {
        
        self.subtitleIndexvalue = not.object as! Int
        
        delay(2, completion: {
            if let con = self.player {
                if let resource = self.player.currentResource {
                    
                    resource.subtitle = nil
                    
                    self.subtitleSelectedValue = "OFF"
                    
                    self.player.controlView.subtitleLabel.isHidden = true
                    self.player.controlView.subtitleBackView.isHidden = true
                }
            }
        })
        
    }
    var subtitleIndexvalue:Int = 0
    /// subtitleFuncIndexValueChanged : Use below func for subtitle except subtitle OFF
    /// - Parameter _not: Notification object find from Array of the subtitle
    /// - Returns: Void
    @objc func subtitleFuncIndexValueChanged(_ not:NSNotification)
    {
        self.subtitleIndexvalue = not.object as! Int
        self.subtitleSelectedValue = Controller.SubtitleModel[subtitleIndexvalue].language
        
        
        self.player.controlView.subtitleLabel.isHidden = false
        
        // How to change subtiles
        delay(1, completion: {
            if let resource = self.player.currentResource {
                resource.subtitle = nil
            }
        })
        
        delay(2, completion: {
            if let resource = self.player.currentResource {
                
                resource.subtitle = BMSubtitles(url: URL(string: Controller.SubtitleModel[self.subtitleIndexvalue].url)!)
                
            }
        })
        
    }
    /// resolutionFuncIndexValueChangedFunc : Use below code for resolution func
    /// - Parameter _not: Find notification object from resolution array
    /// - Returns: Void
    @objc func resolutionFuncIndexValueChangedFunc(_ not:NSNotification)
    {
        let resolutionIndexValue:Int = not.object as! Int
        player.pause()
        
        // if resolutionIndexValue != 0{
        self.appD.videoResolution = self.appD.videoDetailsModel[resolutionIndexValue].resolution
        
        
        let str = BMSubtitles(url: URL(string: Controller.SubtitleModel[self.subtitleIndexvalue].url)!)
        
        let url = URL(string: self.appD.currentResolutionModel[resolutionIndexValue].url)
        self.PlayerVCInputDataArray[0].videoUrl = self.appD.videoDetailsModel[resolutionIndexValue].url
        
        let asset = BMPlayerResource(name: "",
                                     definitions: [BMPlayerResourceDefinition(url: url!, definition: "")],
                                     cover: nil,
                                     subtitles: str)
        self.appD.autoPlayNonDRMURL = self.appD.videoDetailsModel[resolutionIndexValue].url
        player.setVideo(resource: asset)
        player.seek(self.currentPlayerTime)
        player.play()
        self.appD.playerStateForPIP = .play
        // player.play()
    }
    /// subtitleFuncCalled : Clicked opn the player gear button then below func are called
    /// - Returns: Void
    @objc func subtitleFuncCalled()
    {
        
        let destination = self.storyboard?.instantiateViewController(withIdentifier: "SubtitleViewController") as! SubtitleViewController
        
        destination.videoResolution = self.appD.videoResolution
        destination.selectedSubtitleValue = self.subtitleSelectedValue
        
        destination.SubtitleModel = Controller.SubtitleModel
        destination.videoDetailsModel = self.appD.videoDetailsModel
        
        self.present(destination, animated: true, completion: nil)
        
    }
    /// prefersStatusBarHidden : hide status bar from vertical side
    /// - Returns: Void
    override public var prefersStatusBarHidden: Bool
    {
        return true
    }
    
    
    /// readyToPlay : Player Delegate func here
    /// - Returns: Void
    func readyToPlay()
    {
        if self.autoPlayCanceled{
            return
        }
        self.videoUrl = self.PlayerVCInputDataArray[0].videoUrl
        self.appD.autoPlayNonDRMURL = self.PlayerVCInputDataArray[0].videoUrl
        preparePlayer()
        setupPlayerManager()
        setupPlayerResource()
        BMPlayerControlView.shared.autoFadeOutControlViewWithAnimation()
        self.appD.isSeekDetailsPageTag = 110
        if self.PlayerVCInputDataArray[0].completd_status == 1 && self.played_from_player_page == false && self.play_all_button_clicked{
            self.videoUrl = self.PlayerVCInputDataArray[0].videoUrl
            let time_from_play = CMTimeGetSeconds((self.player.avPlayer?.currentItem?.asset.duration)!)
            let x = time_from_play - 10.0
            print(x)
            // self.played_length = self.resume_Time_Value(currentTime: x)
            
            self.player.played_length = self.played_length
            
            self.player.seek(Double(x) )
            self.player.play()
            self.appD.playerStateForPIP = .play
        }else{
            self.player.played_length = "0"
            self.player.totalBandwidth = "0"
            self.player.seek(Double("0.0")!)
            
            
        }
        if self.appD.isComingFromOffline == false
        {
            
            if  Controller.SubtitleModel.count > 0 || self.appD.videoDetailsModel.count > 0
            {
                if self.PlayerVCInputDataArray[0].playTraier == "" && self.appD.airplayConnected
                    
                {
                    
                    self.player.controlView.settingButton.isHidden = true
                    self.player.controlView.subtitleLabel.isHidden = true
                    self.player.controlView.subtitleBackView.isHidden = true
                }
                    
                else
                {
                    self.player.controlView.settingButton.isHidden = false
                }
            }
            else
            {
                self.player.controlView.settingButton.isHidden = true
            }
        }else{
            if Reachability.isConnectedToNetwork(){
                self.player.controlView.googleCastButton.isHidden = true
            }
            else{
                self.player.controlView.googleCastButton.isHidden = true
            }
        }
    }
    /// resumeWatchFuncOffline : Offline Resume play Function
    /// - Returns: Void
    func resumeWatchFuncOffline()
    {
        if self.PlayerVCInputDataArray.count > 0 {
            self.videoUrl = self.PlayerVCInputDataArray[0].videoUrl
        }
        preparePlayer()
        setupPlayerManager()
        setupPlayerResource()
        
        if self.appD.isComingFromOffline == false
        {
            if  Controller.SubtitleModel.count > 0 || self.appD.videoDetailsModel.count > 0
            {
                if self.PlayerVCInputDataArray[0].playTraier == "" && self.appD.airplayConnected
                    
                {
                    self.player.controlView.settingButton.isHidden = false
                }else
                {
                    self.player.controlView.settingButton.isHidden = false
                }
            }
            else
            {
                self.player.controlView.settingButton.isHidden = true
            }
        }else{
            if Reachability.isConnectedToNetwork(){
                self.player.controlView.googleCastButton.isHidden = true
            }else{
                self.player.controlView.googleCastButton.isHidden = true
            }
        }
        
        print(self.played_length)
        self.player.played_length = self.played_length
        self.player.endTime = 0.0
        self.player.startTime = 0.0
        self.appD.isSeekDetailsPageTag = 100
        self.appD.played_length = self.played_length
        self.player.totalBandwidth = "0"
        self.player.seek((Double(self.played_length)!))
        self.appD.playerStateForPIP = .play
        
    }
    
    
    /// resumeFunc : When we seek the player current state
    /// - Returns: Void
    func resumeFunc()
    {
        preparePlayer()
        setupPlayerManager()
        setupPlayerResource()
        
        if self.appD.isComingFromOffline == false
        {
            
            if  Controller.SubtitleModel.count > 0 || self.appD.videoDetailsModel.count > 0
            {
                if self.PlayerVCInputDataArray[0].playTraier == "" && self.appD.airplayConnected
                {
                    self.player.controlView.settingButton.isHidden = true
                }
                else
                {
                    self.player.controlView.settingButton.isHidden = false
                }
            }
            else
            {
                self.player.controlView.settingButton.isHidden = true
            }
        }
        
        print(self.PlayerVCInputDataArray[0].played_length)
        self.player.played_length = self.PlayerVCInputDataArray[0].played_length
        self.player.endTime = 0.0
        self.player.startTime = 0.0
        self.appD.isSeekDetailsPageTag = 100
        self.player.played_length = self.PlayerVCInputDataArray[0].played_length
        self.appD.played_length = self.PlayerVCInputDataArray[0].played_length
        self.player.totalBandwidth = "0"
        
        //This condition is checked as played_length is "" sometimes. Making it "0" will lead to proper conversion.
        if self.PlayerVCInputDataArray[0].played_length == ""
        {
            self.PlayerVCInputDataArray[0].played_length = "0"
        }
        self.player.seek((Double(self.PlayerVCInputDataArray[0].played_length)!))
        self.appD.playerStateForPIP = .play
        
    }
    /// preparePlayer : Called below player delegate func
    /// - Returns: Void
    func preparePlayer() {
        
        player = BMPlayer()
        if !player.isDescendant(of: view){
            view.addSubview(player)
        }
        
        
        if self.appD.isComingFromOffline == false{
            if self.PlayerVCInputDataArray[0].playTraier != ""
            {
                
                player.playTraier = "trailer"
                
                player.content_type = "1"
                
                player.ip_address = self.PlayerVCInputDataArray[0].ip_address
                
                player.authToken = self.PlayerVCInputDataArray[0].authToken
                
                player.iscomingOffline = false
                
                player.user_id = self.PlayerVCInputDataArray[0].user_id
                
                
                player.movie_id = self.PlayerVCInputDataArray[0].muvi_uniq_id
                
                player.episode_id = self.PlayerVCInputDataArray[0].movie_stream_uniq_id
                
                if self.PlayerVCInputDataArray[0].content_types_id == "3"
                {
                    player.episode_id = self.PlayerVCInputDataArray[0].movie_stream_uniq_id
                    player.season_id = self.PlayerVCInputDataArray[0].season_id
                    
                }else
                {
                    player.episode_id = self.PlayerVCInputDataArray[0].movie_stream_uniq_id
                    player.season_id = self.PlayerVCInputDataArray[0].season_id
                }
                
            }
            else
            {
                player.playTraier = ""
                
                player.ip_address = self.PlayerVCInputDataArray[0].ip_address
                
                player.content_type = "0"
                
                player.iscomingOffline = false
                
                player.authToken = self.PlayerVCInputDataArray[0].authToken
                
                player.user_id = self.PlayerVCInputDataArray[0].user_id
                
                player.movie_id = self.PlayerVCInputDataArray[0].muvi_uniq_id
                
                player.episode_id = self.PlayerVCInputDataArray[0].movie_stream_uniq_id
                
                if self.PlayerVCInputDataArray[0].content_types_id == "3"
                {
                    player.episode_id = self.PlayerVCInputDataArray[0].movie_stream_uniq_id
                    player.season_id = self.PlayerVCInputDataArray[0].season_id
                    
                }else
                {
                    player.episode_id = self.PlayerVCInputDataArray[0].movie_stream_uniq_id
                    player.season_id = self.PlayerVCInputDataArray[0].season_id
                }
            }
            
        }else
        {
            player.iscomingOffline = true
            
            if player.timer != nil
            {
                player.timer.invalidate()
                player.timer = nil
            }
            
            if player.bufferLogTimer != nil
            {
                player.bufferLogTimer.invalidate()
                player.bufferLogTimer = nil
            }
            
        }
        player.delegate = self
        player.backBlock = { [unowned self] (isFullScreen) in
            if isFullScreen == true {
                return
            }
            let _ = self.navigationController?.popViewController(animated: true)
        }
        player.playStateDidChange = { (isPlaying: Bool) in
        }
        
        //Listen to when the play time changes
        player.playTimeDidChange = { (currentTime: TimeInterval, totalTime: TimeInterval) in
            
        }
        
        if self.appD.isComingFromOffline == false
        {
            if self.PlayerVCInputDataArray[0].isWaterMarkEnable == true{
                self.waterMarkEnable()
            }
        }
        
        
        self.view.layoutIfNeeded()
        
    }
    
    
    /// waterMarkEnable : Use below code to display watermark label on the player view
    /// - Returns: Void
    func waterMarkEnable()
    {
        
        var waterData = ""
        
        if let con = UserDefaults.standard.string(forKey: "waterStatus"){
            
            if con == "1"{
                
                if let email = UserDefaults.standard.string(forKey: "wateremail"){
                    
                    if email == "1"{
                        waterData = waterData + self.PlayerVCInputDataArray[0].email
                    }
                }
                
                if let ipo = UserDefaults.standard.string(forKey: "waterip"){
                    
                    if ipo == "1"{
                        waterData = waterData + "\n" + self.PlayerVCInputDataArray[0].ip_address
                    }
                }
                
                if let date = UserDefaults.standard.string(forKey: "waterdate"){
                    
                    if date == "1"{
                        waterData = waterData + "\n" + self.PlayerVCInputDataArray[0].currentDate
                    }
                }
                
                
            }
        }
        
        player.controlView.watermarkLabel?.backgroundColor = UIColor.clear
        
        if self.PlayerVCInputDataArray[0].email != "" {
            
            
            //do chgange for ip address , email, date
            player.controlView.watermarkLabel?.text = waterData
            
            player.controlView.watermarkLabel1?.numberOfLines = 3
        }else{
            
            //do chgange for , email, date
            player.controlView.watermarkLabel1?.text = waterData
            
            player.controlView.watermarkLabel1?.numberOfLines = 3
            
        }
        
        self.timeLogs = Timer.scheduledTimer(timeInterval: 5.0, target: self, selector: #selector(waterMarkFunc), userInfo: nil, repeats: true)
        
        player.controlView.watermarkLabel?.isHidden = true
        player.controlView.watermarkLabel2?.isHidden = true
        player.controlView.watermarkLabel3?.isHidden = true
        
    }
    /// waterMarkFunc : Use below func called when timer after 5 sec
    /// - Returns: Void
    @objc func waterMarkFunc(){
        
        
        var waterData = ""
        
        if let con = UserDefaults.standard.string(forKey: "waterStatus"){
            
            if con == "1"{
                
                if let email = UserDefaults.standard.string(forKey: "wateremail"){
                    
                    if email == "1"{
                        waterData = waterData + self.PlayerVCInputDataArray[0].email
                    }
                }
                
                if let ipo = UserDefaults.standard.string(forKey: "waterip"){
                    
                    if ipo == "1"{
                        waterData = waterData + "\n" + self.PlayerVCInputDataArray[0].ip_address
                    }
                }
                
                if let date = UserDefaults.standard.string(forKey: "waterdate"){
                    
                    if date == "1"{
                        waterData = waterData + "\n" + self.PlayerVCInputDataArray[0].currentDate
                    }
                }
                
                
            }
        }
        
        if w_mark == "1"{
            self.w_mark = "2"
            
            if self.PlayerVCInputDataArray[0].email != ""{
                
                player.controlView.watermarkLabel?.isHidden = false
                player.controlView.watermarkLabel?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel?.text = waterData
                player.controlView.watermarkLabel?.numberOfLines = 3
                
                
                player.controlView.watermarkLabel1?.isHidden = true
                player.controlView.watermarkLabel2?.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
                
            }else{
                
                player.controlView.watermarkLabel?.isHidden = false
                player.controlView.watermarkLabel?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel?.text = waterData
                
                player.controlView.watermarkLabel?.numberOfLines = 3
                
                player.controlView.watermarkLabel1?.isHidden = true
                player.controlView.watermarkLabel2?.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
            }
        }
        else if w_mark == "2"{
            self.w_mark = "3"
            
            if self.PlayerVCInputDataArray[0].email != ""{
                
                player.controlView.watermarkLabel1?.isHidden = false
                player.controlView.watermarkLabel1?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel1?.text = waterData
                player.controlView.watermarkLabel1?.numberOfLines = 3
                
                player.controlView.watermarkLabel?.isHidden = true
                player.controlView.watermarklabel2.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
                
            }else{
                
                player.controlView.watermarkLabel1?.isHidden = false
                player.controlView.watermarkLabel1?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel1?.text = waterData
                player.controlView.watermarkLabel1?.numberOfLines = 3
                
                player.controlView.watermarkLabel?.isHidden = true
                player.controlView.watermarklabel2.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
                
            }
        }
        else if w_mark == "3"{
            self.w_mark = "4"
            
            if self.PlayerVCInputDataArray[0].email != ""{
                
                player.controlView.watermarkLabel2?.isHidden = false
                player.controlView.watermarkLabel2?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel2?.text = waterData
                player.controlView.watermarkLabel2?.numberOfLines = 3
                
                player.controlView.watermarkLabel1?.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
                player.controlView.watermarkLabel?.isHidden = true
            }else{
                
                player.controlView.watermarkLabel2?.isHidden = false
                player.controlView.watermarkLabel2?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel2?.text = waterData
                
                player.controlView.watermarkLabel2?.numberOfLines = 3
                
                
                player.controlView.watermarkLabel1?.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
                player.controlView.watermarkLabel?.isHidden = true
            }
            
        }
        else if w_mark == "4"{
            self.w_mark = "1"
            
            if self.PlayerVCInputDataArray[0].email != ""{
                
                player.controlView.watermarkLabel3?.isHidden = false
                player.controlView.watermarkLabel3?.backgroundColor = UIColor.clear
                
                
                player.controlView.watermarkLabel3?.isHidden = false
                player.controlView.watermarkLabel3?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel3?.text = waterData
                player.controlView.watermarkLabel3?.numberOfLines = 3
                
                player.controlView.watermarkLabel1?.isHidden = true
                player.controlView.watermarkLabel2?.isHidden = true
                player.controlView.watermarkLabel3?.isHidden = true
                
            }else{
                
                player.controlView.watermarkLabel3?.isHidden = false
                player.controlView.watermarkLabel3?.backgroundColor = UIColor.clear
                //do chgange for ip address , email, date
                player.controlView.watermarkLabel3?.text = waterData
                player.controlView.watermarkLabel3?.numberOfLines = 3
                
                player.controlView.watermarkLabel1?.isHidden = true
                player.controlView.watermarkLabel2?.isHidden = true
                player.controlView.watermarkLabel?.isHidden = true
                
            }
        }
    }
    
    
    /// setupPlayerResource : Called below player delegate func
    /// - Returns: Void
    func setupPlayerResource() {
        
        if self.appD.isComingFromOffline == false{
            
            if self.appD.airplayConnected{
                self.player.controlView.settingButton.isHidden = true
                self.player.controlView.subtitleLabel.isHidden = true
                self.player.controlView.subtitleBackView.isHidden = true
                
                if self.PlayerVCInputDataArray[0].playTraier != ""
                {
                    
                    player.playTraier = "trailer"
                    guard let url =  URL(string: self.PlayerVCInputDataArray[0].videoUrl) else {
                        
                        return
                    }
                    let asset = BMPlayerResource(name: "",
                                                 definitions: [BMPlayerResourceDefinition(url: url, definition: "")],
                                                 cover: nil,
                                                 subtitles: nil)
                    self.appD.autoPlayNonDRMURL = self.PlayerVCInputDataArray[0].videoUrl
                    player.setVideo(resource: asset)
                    
                    let _ = self.airplayChanged()
                }else{
                    if self.appD.videoDetailsModel.count == 0{
                        return
                    }
                    
                    
                    guard let url =  URL(string: self.appD.videoDetailsModel[0].url) else {
                        
                        return
                    }
                    
                    let asset = BMPlayerResource(name: "",
                                                 definitions: [BMPlayerResourceDefinition(url: url, definition: "")],
                                                 cover: nil,
                                                 subtitles: nil)
                    self.appD.autoPlayNonDRMURL = self.appD.videoDetailsModel[0].url
                    player.setVideo(resource: asset)
                    let _ =  self.airplayChanged()
                    
                }
            }
            else {
                self.player.controlView.settingButton.isHidden = false
                self.player.controlView.subtitleLabel.isHidden = false
                self.player.controlView.subtitleBackView.isHidden = false
                if self.PlayerVCInputDataArray.count < 0 {
                    return
                }
                let url =  URL(string: self.PlayerVCInputDataArray[0].videoUrl)!
                
                let asset = BMPlayerResource(name: "",
                                             definitions: [BMPlayerResourceDefinition(url: url, definition: "")],
                                             cover: nil,
                                             subtitles: nil)
                self.appD.autoPlayNonDRMURL = self.PlayerVCInputDataArray[0].videoUrl
                player.setVideo(resource: asset)
                
                
            }
        }
        else{
            self.player.controlView.settingButton.isHidden = true
            
            let url =  URL(fileURLWithPath: self.movieUrls)
            let asset = BMPlayerResource(name: "",
                                         definitions: [BMPlayerResourceDefinition(url: url, definition: "")],
                                         cover: nil,
                                         subtitles: nil)
            self.appD.autoPlayNonDRMURL = self.movieUrls
            player.setVideo(resource: asset)
            
            
        }
        
        player.videoGravity = AVLayerVideoGravity.resize
        
    }
    
    /// setupPlayerManager : Called below player delegate func
    /// - Returns: Void
    func setupPlayerManager() {
        resetPlayerManager()
    }
    
    /// preparePlayerItem : Called below player delegate func
    /// - Returns: BMPlayerResource
    func preparePlayerItem() -> BMPlayerResource {
        
        let res0 = BMPlayerResourceDefinition(url: URL(string:  self.PlayerVCInputDataArray[0].videoUrl)!,
                                              definition: "")
        let res1 = BMPlayerResourceDefinition(url: URL(string:  self.PlayerVCInputDataArray[0].videoUrl)!,
                                              definition: "")
        
        let asset = BMPlayerResource(name: "",
                                     definitions: [res0, res1],
                                     cover: URL(string: "http://img.wdjimg.com/image/video/447f973848167ee5e44b67c8d4df9839_0_0.jpeg"))
        self.appD.autoPlayNonDRMURL = self.PlayerVCInputDataArray[0].videoUrl
        return asset
        
    }
    /// resetPlayerManager : Called below player delegate func
    /// - Returns: BMPlayerResource
    func resetPlayerManager() {
        BMPlayerConf.allowLog = false
        BMPlayerConf.shouldAutoPlay = true
        BMPlayerConf.tintColor = UIColor.white
        BMPlayerConf.topBarShowInCase = .always
        BMPlayerConf.loaderType  = NVActivityIndicatorType.ballRotateChase
    }
    
    //MARK: - Service call method -
    func serviceCallGetVideoDetail(withMuviUniqueId muviUniqueId : String, withStreamUniqueId streamUniqueId : String) -> Void {
        
        //self.activityIndicator.startAnimating()
        
        let id = UserDefaults.standard.string(forKey: "id")!
        // let internet = UserDefaults.standard.string(forKey: "InternetSpeed")!
        self.postForVideoUrl(["authToken": appD.authToken,"muvi_uniq_id": muviUniqueId, "movie_stream_uniq_id": streamUniqueId,"internet_speed":"1.5", "user_id":id], url: appD.appBaseUrl + "getVideoDetails") { (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
              
                if(!succeeded){
                    self.isGetVideoDetail = true
                    if let con = UserDefaults.standard.string(forKey: "alert")
                    {
                        
                    }
                    else
                    {
                        
                        self.alertUtility.showAlertDefault(vc: self, message: "Error in data fetching.Please try again.")
                    }
                    
                }
                else {
                    self.isGetVideoDetail = true
                    self.playSelectedItemRemotely()
                    
                    
                }
                
            })
        }
    }
    func playSelectedItemRemotely() {
        
        let castSession = GCKCastContext.sharedInstance().sessionManager.currentCastSession
        if (castSession != nil) {
            self.player.controlView.timeSlider.isHidden = true
            self.player.controlView.bottomMaskView.isHidden = true
            if let con = self.player
            {
                self.player.avPlayer?.pause()
            }
            NotificationCenter.default.addObserver(self, selector: #selector(PlayerViewController.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
            
            print(CMTimeGetSeconds((self.player.avPlayer?.currentItem?.currentTime())!))
            castSession?.remoteMediaClient?.loadMedia(self.buildMediaInformation(), autoplay: true,playPosition: CMTimeGetSeconds((self.player.avPlayer?.currentItem?.currentTime())!))
            
        }
        else {
            print("no castSession!")
        }
    }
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
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "No Video Url")
                            
                            
                        }
                        else
                        {
                            
                            
                            if let videoUrl = parseJSON["videoUrl"] as? String
                            {
                                self.videoUrl = videoUrl
                            }
                            else
                            {
                                self.videoUrl = ""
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
                                self.played_length = con
                            }
                            else
                            {
                                self.played_length = ""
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
                            if json.count > 0{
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
    
    //MARK: - Cast and play function -
    func buildMediaInformation() -> GCKMediaInformation {
        var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
        let metaData = GCKMediaMetadata(metadataType: GCKMediaMetadataType(rawValue: 1)!)
        metaData.setString(self.movieName , forKey: kGCKMetadataKeyTitle)
        ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.movieName
        metaData.addImage(GCKImage(url:self.imageUrl as URL, width: 280, height: 160))
        ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.self.imageUrl.absoluteString ?? ""
        self.castData = ChromcastOutputModel(castTitle: self.movieName , castSeason: "", castPoster: self.imageUrl.absoluteString ?? "",castDuration : self.durations )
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
                
                tracks.append(contentsOf: [captionsTrack])
            }
        }
        
        if self.videoUrl.hasPrefix(".m3u8"){
            
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
            jsonObject.setValue(self.steamUniqId, forKey: "episode_id")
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
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "log_temp_id")
            print("kuku")
            
            print(String(CMTimeGetSeconds((self.player.avPlayer?.currentItem?.currentTime())!)))
            jsonObject.setValue(String(CMTimeGetSeconds((self.player.avPlayer?.currentItem?.currentTime())!)), forKey: "resume_time")
            jsonObject.setValue("first_time", forKey: "seek_status")
            
            
            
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
        
        else{
            let jsonObject: NSMutableDictionary = NSMutableDictionary()
            jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
            jsonObject.setValue(self.steamUniqId, forKey: "episode_id")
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
            jsonObject.setValue("", forKey: "video_type")
            jsonObject.setValue("1", forKey: "content_type")
            jsonObject.setValue("0", forKey: "totalBandwidth")
            jsonObject.setValue("0", forKey: "is_active_stream_closed")
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
            jsonObject.setValue("1", forKey: "is_log")
            jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
            jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
            jsonObject.setValue("0", forKey: "log_temp_id")
            print("kuku")
            
            print(String(CMTimeGetSeconds((self.player.avPlayer?.currentItem?.currentTime())!)))
            jsonObject.setValue(String(CMTimeGetSeconds((self.player.avPlayer?.currentItem?.currentTime())!)), forKey: "resume_time")
            jsonObject.setValue("first_time", forKey: "seek_status")
            
            
            self.mediaInformation = GCKMediaInformation(
                contentID:
                self.videoUrl,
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
        
        miniMediaViewController = context.createMiniMediaControlsViewController()
        self.addChild(miniMediaViewController)
        
        self.Castview.isHidden = false
        self.Castview.castTitle.text = self.movieName
        self.Castview.castSeason.text = ""
        
        self.Castview?.castPoster.kf.setImage(with: URL(string: self.imageUrl.absoluteString ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
            self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            self.Castview.castPoster.contentMode = .scaleToFill
        }
        
        self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
        
        if Controller.SubtitleModel.count > 1{
            self.Castview.castSubTitlebtn.isHidden = false
            
            self.Castview.castSubTitlebtn.clipsToBounds = true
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
    //code for chromecast=====================
    
    /// sessionManager : for session
    /// - Parameter _sessionManager: GCKSessionManager
    /// - Parameter willEnd session: GCKCastSession
    /// - Returns: Void
    public func sessionManager(_ sessionManager: GCKSessionManager, willEnd session: GCKCastSession) {
        self.time_to_from_play = (session.remoteMediaClient?.approximateStreamPosition()) ?? 0.0
        print("willend Timer:- \(self.time_to_from_play)")
        self.tracks.removeAll()
        print("count:- \(self.tracks.count)")
        
        var _:GCKCastChannel = GCKCastChannel(namespace: "urn:x-cast:muvi.mcrt.final")
    }
    /// sessionManager : for managing Session for chromecast
    /// - Parameter _sessionManager: GCKSessionManager
    /// - Parameter _∂ session: GCKSession
    /// - Parameter withError error session: Error
    /// - Returns: Void
    public func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        //self.chromeDidstart = false
        self.appD.allowRotate = true
        if self.appD.isComingFromOffline == false{
            self.player.controlView.settingButton.isHidden = false
        }else{
            self.player.controlView.settingButton.isHidden = true
        }
        
        print("session end here")
        // self.player.controlView.seekToView.isHidden = false
        self.player.controlView.timeSlider.isHidden = false
        self.player.controlView.bottomMaskView.isHidden = false
        
        self.tracks.removeAll()
        self.Castview.isHidden = true
        
        guard error == nil else { return }
        
        
        print("Par Timer:- \(self.time_to_from_play)")
        
        self.player.avPlayer?.seek(to: CMTimeMake(value: Int64(self.time_to_from_play), timescale: 1))
        self.appD.playerStateForPIP = .play
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        self.remoteClient = nil
        
        
        
        self.miniMediaViewController = nil
        
        self.appD.isReadyToCast = false
        UserDefaults.standard.set(1,forKey: "indexvalue")
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        //sessionManager.remove(self)
        
        
    }
    //MARK: - GCKGenericChannel Delegates
    public func castChannelDidConnect(_ channel: GCKGenericChannel) {
        
        print("Connected Channel")
        GCKCastContext.sharedInstance().sessionManager.add(self)
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        // jsonObject.setValue("https://d2gx0xinochgze.cloudfront.net/405/public/splashimage/bibhu_exact_size_1535435194.jpeg", forKey: "splash_image")
        jsonObject.setValue(UserDefaults.standard.string(forKey: "chromecast_splash_image_url"), forKey: "splash_image")
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonObject)
            if let json = String(data: jsonData, encoding: .utf8) {
                channel.sendTextMessage(json, error: nil)
                print(json)
            }
        } catch {
            print("something went wrong with parsing json")
        }
        // chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(PlayerViewController.updates), userInfo: nil, repeats: true);
        
    }
    var chromeDidstart:Bool = false
    /// sessionManager : for managing Session of chromecast
    /// - Parameter _sessionManager: GCKSessionManager
    /// - Parameter _didStart session session: GCKCastSession
    /// - Returns: Void
    public func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session starts")
        if self.appD.isComingFromOffline == true{
            if self.isGetVideoDetail == true {
                serviceCallGetVideoDetail(withMuviUniqueId: self.muvi_uniq_id, withStreamUniqueId: self.steamUniqId)
            }
        }else{
            print("Session starts in player page")
            
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
            GCKCastContext.sharedInstance().sessionManager.add(self)
            let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
            chk.delegate = self
            session.add(chk)
            
            self.player.controlView.timeSlider.isHidden = true
            self.player.controlView.bottomMaskView.isHidden = true
            self.player.controlView.settingButton.isHidden = true
            self.Castview.isHidden = false
            //  self.player.controlView.addSubview(self.Castview)
            
            self.player.avPlayer?.pause()
            if Controller.SubtitleModel.count > 1{
                self.Castview.castSubTitlebtn.isHidden = false
                
                NotificationCenter.default.addObserver(self, selector: #selector(PlayerViewController.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            if player.playTraier == "trailer"{
                self.streamToDevice(self.PlayerVCInputDataArray[0].videoUrl, isTrailer: true)
            }else{
                self.streamToDevice(self.PlayerVCInputDataArray[0].videoUrl, isTrailer: false)
            }
            self.appD.isReadyToCast = true
        }
    }
    var subtitleIndex:Int = 1
    /// subtitleoffFun : for subtitle off
    /// - Parameter _noti: NSNotification
    /// - Returns: Void
    @objc func subtitleoffFun(_ noti:NSNotification) {
        if self.remoteClient == nil {
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        }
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
            
            self.remoteClient.setActiveTrackIDs([innn])
            if self.isComingFromOffline == true{
                self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
            }else{
                self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
            }
            print("papu")
            print(self.active_track_index)
        }
        
    }
    
    /// streamToDevice : for streaming to device
    /// - Parameter _urlss: String
    /// - Parameter isTrailer: Bool
    /// - Returns: Void
    func streamToDevice(_ urlss:String, isTrailer:Bool) {
        print("Urls:- \(self.PlayerVCInputDataArray[0].videoUrl)")
        print(isTrailer)
        
        if self.PlayerVCInputDataArray[0].content_types_id == "3"{
            print("3333333")
            if self.remoteClient == nil || self.remoteClient != nil{
                self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
                let metadata = GCKMediaMetadata()
                if isTrailer == true{
                    self.content_type = "2"
                    print("isTrailer true")
                    if self.PlayerVCInputDataArray[0].content_types_id == "3"
                    {
                        ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName + " - Trailer"
                        metadata.setString(self.PlayerVCInputDataArray[0].contentName + " - Trailer", forKey: kGCKMetadataKeyTitle)
                    }
                    else{
                        ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName + " - Trailer"
                        metadata.setString(self.PlayerVCInputDataArray[0].contentName + " - Trailer", forKey: kGCKMetadataKeyTitle)
                    }
                }
                else{
                    print("isTrailer false")
                    self.content_type = "1"
                    if self.PlayerVCInputDataArray[0].content_types_id == "3"
                    {
                        ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName
                        metadata.setString(self.PlayerVCInputDataArray[0].contentName , forKey: kGCKMetadataKeyTitle)
                    }
                    else{
                        ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName
                        metadata.setString(self.PlayerVCInputDataArray[0].contentName, forKey: kGCKMetadataKeyTitle)
                    }
                    
                }
                print("metadata above part")
                if self.content_types_id == "3"
                {
                    ChromeCastUtility.shared.chromeCastUtilityData?.castSeason = self.PlayerVCInputDataArray[0].chromeSeason
                    metadata.setString(self.PlayerVCInputDataArray[0].contentStory,
                                       forKey:kGCKMetadataKeySubtitle)
                }
                else{
                    ChromeCastUtility.shared.chromeCastUtilityData?.castSeason = self.PlayerVCInputDataArray[0].chromeSeason
                    metadata.setString(self.PlayerVCInputDataArray[0].contentStory,
                                       forKey:kGCKMetadataKeySubtitle)
                }
                var url:NSURL!
                if self.PlayerVCInputDataArray[0].content_types_id == "3"
                {
                    
                    if self.PlayerVCInputDataArray[0].poster != ""{
                        print("Print banner Image:- \(self.PlayerVCInputDataArray[0].poster)")
                        ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.PlayerVCInputDataArray[0].poster
                        url = NSURL(string:self.PlayerVCInputDataArray[0].poster)
                    }
                    
                }else{
                    if self.PlayerVCInputDataArray[0].poster != ""{
                        print("Print banner Image:- \(self.PlayerVCInputDataArray[0].poster)")
                        ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.PlayerVCInputDataArray[0].poster
                        url = NSURL(string:self.PlayerVCInputDataArray[0].poster)
                    }
                }
                metadata.addImage(GCKImage(url: url! as URL, width: 280, height: 160))
                self.castData = ChromcastOutputModel(castTitle: self.PlayerVCInputDataArray[0].contentName , castSeason: self.PlayerVCInputDataArray[0].chromeSeason, castPoster: self.PlayerVCInputDataArray[0].poster ,castDuration : self.PlayerVCInputDataArray[0].contentVideoDuration )
                ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
                //var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
                // print(self.SubtitleArray.count)
                //                if self.SubtitleArray[0].subTitleUrrl == nil{
                //                   var sutle = self.SubtitleArray[0].subTitleUrrl = ""
                //                }
                // var subtile =
                
                
                
                for i in 1..<Controller.SubtitleModel.count{
                    
                    let captionsTrack = GCKMediaTrack(identifier: i - 1,
                                                      contentIdentifier: Controller.SubtitleModel[i].url,
                                                      contentType: "text/vtt",
                                                      type: GCKMediaTrackType.text,
                                                      textSubtype: GCKMediaTextTrackSubtype.subtitles,
                                                      name: Controller.SubtitleModel[i].language,
                                                      languageCode: Controller.SubtitleModel[i].code,
                                                      customData: nil)
                    tracks.append(contentsOf: [captionsTrack])
                }
                print("count")
                // print(tracks.count)
                
                
                if self.PlayerVCInputDataArray[0].videoUrl.hasPrefix(".m3u8"){
                    let jsonObject: NSMutableDictionary = NSMutableDictionary()
                    jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
                    jsonObject.setValue(self.appD.authToken, forKey: "authToken")
                    jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
                    jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
                    jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
                    jsonObject.setValue(self.PlayerVCInputDataArray[0].movie_stream_uniq_id, forKey: "episode_id")
                    jsonObject.setValue(self.PlayerVCInputDataArray[0].played_length, forKey: "played_length")
                    jsonObject.setValue("start", forKey: "watch_status")
                    jsonObject.setValue("3", forKey: "device_type")
                    jsonObject.setValue("0", forKey: "log_id")
                    jsonObject.setValue("0", forKey: "restrict_stream_id")
                    jsonObject.setValue(self.is_streaming_restriction, forKey: "is_streaming_restriction")
                    jsonObject.setValue(self.log_band_id, forKey: "bandwidth_log_id")
                    jsonObject.setValue("BEST", forKey: "resolution")
                    jsonObject.setValue("0", forKey: "start_time")
                    jsonObject.setValue("0", forKey: "end_time")
                    jsonObject.setValue(self.log_unique_id, forKey: "log_unique_id")
                    jsonObject.setValue("0", forKey: "location")
                    jsonObject.setValue("", forKey: "video_type")
                    jsonObject.setValue(self.content_type, forKey: "content_type")
                    jsonObject.setValue("0", forKey: "totalBandwidth")
                    jsonObject.setValue("0", forKey: "is_active_stream_closed")
                    jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
                    jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
                    //jsonObject.setValue("0",forkey: "drm_bandwidth_by_sender")
                    jsonObject.setValue("1", forKey: "is_log")
                    
                    
                    print("sujit")
                    self.mediaInformation = GCKMediaInformation(
                        contentID:
                        self.PlayerVCInputDataArray[0].videoUrl,
                        streamType: GCKMediaStreamType.live,
                        contentType: "application/vnd.apple.mpegurl",
                        metadata: metadata,
                        streamDuration: TimeInterval(FP_INFINITE),
                        mediaTracks: tracks,
                        textTrackStyle: nil,
                        customData: jsonObject
                    )
                }
                    
                else if self.PlayerVCInputDataArray[0].videoUrl.contains(".mpd"){
                    //var dict = ["licenceUrl":self.licenceUrl]
                    
                    let jsonObject: NSMutableDictionary = NSMutableDictionary()
                    jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
                    jsonObject.setValue(self.appD.authToken, forKey: "authToken")
                    jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
                    jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
                    jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
                    jsonObject.setValue(self.PlayerVCInputDataArray[0].movie_stream_uniq_id, forKey: "episode_id")
                    jsonObject.setValue(self.PlayerVCInputDataArray[0].played_length, forKey: "played_length")
                    jsonObject.setValue("start", forKey: "watch_status")
                    jsonObject.setValue("3", forKey: "device_type")
                    jsonObject.setValue(self.log_id, forKey: "log_id")
                    jsonObject.setValue("0", forKey: "restrict_stream_id")
                    jsonObject.setValue(self.is_streaming_restriction, forKey: "is_streaming_restriction")
                    jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
                    jsonObject.setValue(self.log_band_id, forKey: "bandwidth_log_id")
                    jsonObject.setValue("BEST", forKey: "resolution")
                    jsonObject.setValue("0", forKey: "start_time")
                    jsonObject.setValue("0", forKey: "end_time")
                    jsonObject.setValue(self.log_unique_id, forKey: "log_unique_id")
                    jsonObject.setValue("0", forKey: "location")
                    jsonObject.setValue(self.log_temp_id, forKey: "log_temp_id")
                    
                    if let con = self.player.avPlayer?.currentItem?.currentTime() {
                        jsonObject.setValue(String(CMTimeGetSeconds(con)), forKey: "resume_time")
                    }
                    else {
                        jsonObject.setValue("0.0", forKey: "resume_time")
                    }
                    
                    
                    jsonObject.setValue("first_time", forKey: "seek_status")
                    jsonObject.setValue("mped_dash", forKey: "video_type")
                    jsonObject.setValue(self.content_type, forKey: "content_type")
                    jsonObject.setValue("0", forKey: "totalBandwidth")
                    jsonObject.setValue("0", forKey: "is_active_stream_closed")
                    jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
                    jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
                    jsonObject.setValue("1", forKey: "is_log")
                    
                    
                    print("sujit cast")
                    print(self.PlayerVCInputDataArray[0].videoUrl)
                    print("sujit")
                    print(tracks.count)
                    self.mediaInformation = GCKMediaInformation(
                        contentID:
                        self.PlayerVCInputDataArray[0].videoUrl,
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
                    jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
                    jsonObject.setValue(self.movieName, forKey: "description")
                    jsonObject.setValue("0",forKey:"active_track_index")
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
                    jsonObject.setValue(self.content_type, forKey: "content_type")
                    jsonObject.setValue("0", forKey: "totalBandwidth")
                    jsonObject.setValue("0", forKey: "is_active_stream_closed")
                    jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
                    jsonObject.setValue("1", forKey: "is_log")
                    
                    self.mediaInformation = GCKMediaInformation(
                        contentID:
                        self.PlayerVCInputDataArray[0].videoUrl,
                        streamType: GCKMediaStreamType.buffered,
                        contentType: "video/mp4",
                        metadata: metadata,
                        streamDuration: 0,
                        mediaTracks: tracks,
                        textTrackStyle: nil,
                        customData: jsonObject
                    )
                }
            }
            if let con = self.player.avPlayer?.currentItem?.currentTime() {
                self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: CMTimeGetSeconds(con))
            }
            else {
                self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: 0.0)
            }
            
            self.remoteClient.setActiveTrackIDs([1])
            
            
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            
            
            
            if self.searchComeing == "lib"
            {
                
                self.Castview.isHidden = true
                
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                self.present(expand, animated: true, completion: nil)
                //self.view.addSubview(self.miniMediaViewController.view)
            }
            else if self.searchComeing == "no"{
                
                self.Castview.isHidden = true
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                self.present(expand, animated: true, completion: nil)
            }
            else{
                miniMediaViewController = context.createMiniMediaControlsViewController()
                self.addChild(miniMediaViewController)
                self.Castview.isHidden = false
                self.Castview.castTitle.text = self.PlayerVCInputDataArray[0].contentName
                self.Castview.castSeason.text = self.PlayerVCInputDataArray[0].chromeSeason
                self.Castview.castPoster.kf.setImage(with: URL(string: self.PlayerVCInputDataArray[0].poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.Castview.castPoster.contentMode = .scaleAspectFit
                }
                
                if Controller.SubtitleModel.count > 1{
                    
                    self.Castview.castSubTitlebtn.isHidden = false
                    self.Castview.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.Castview.castSubTitlebtn.isHidden = true
                    
                }
                self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
                let expand = context.defaultExpandedMediaControlsViewController
                expand.editButtonItem.title = "Done"
                
                expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
                expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
                
            }
            
            
            print("enter into remote part")
        }
            
            
        else
        {
            if self.remoteClient == nil{
                self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
            }
            let metadata = GCKMediaMetadata()
            if isTrailer == true{
                print("isTrailer true")
                self.content_type = "2"
                if self.PlayerVCInputDataArray[0].content_types_id == "3"
                {
                    ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName + " - Trailer"
                    metadata.setString(self.PlayerVCInputDataArray[0].contentName + " - Trailer", forKey: kGCKMetadataKeyTitle)
                }
                else{
                    ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName + " - Trailer"
                    metadata.setString(self.PlayerVCInputDataArray[0].contentName + " - Trailer", forKey: kGCKMetadataKeyTitle)
                }
            }
            else{
                print("isTrailer false")
                self.content_type = "1"
                if self.PlayerVCInputDataArray[0].content_types_id == "3"
                {
                    ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName
                    metadata.setString(self.PlayerVCInputDataArray[0].contentName , forKey: kGCKMetadataKeyTitle)
                }
                else{
                    ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].contentName
                    metadata.setString(self.PlayerVCInputDataArray[0].contentName , forKey: kGCKMetadataKeyTitle)
                }
                
            }
            print("metadata above part")
            if self.PlayerVCInputDataArray[0].content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castSeason = self.PlayerVCInputDataArray[0].chromeSeason
                metadata.setString(self.PlayerVCInputDataArray[0].contentStory,
                                   forKey:kGCKMetadataKeySubtitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.PlayerVCInputDataArray[0].chromeSeason
                metadata.setString(self.PlayerVCInputDataArray[0].contentStory,
                                   forKey:kGCKMetadataKeySubtitle)
            }
            var url:NSURL!
            if self.PlayerVCInputDataArray[0].content_types_id == "3"
            {
                if self.PlayerVCInputDataArray[0].poster != ""{
                    print("Print banner Image:- \(self.PlayerVCInputDataArray[0].poster)")
                    ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.PlayerVCInputDataArray[0].poster
                    url = NSURL(string:self.PlayerVCInputDataArray[0].poster)
                }
                
            }else{
                if self.PlayerVCInputDataArray[0].poster != ""{
                    print("Print banner Image:- \(self.PlayerVCInputDataArray[0].poster)")
                    ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.PlayerVCInputDataArray[0].poster
                    url = NSURL(string:self.PlayerVCInputDataArray[0].poster)
                }
            }
            print("Print banner Image:- \(self.PlayerVCInputDataArray[0].poster)")
            if url != nil{
                metadata.addImage(GCKImage(url: url! as URL, width: 280, height: 160))
            }else{
                //metadata.addImage(GCKImage(url: "no_image" as URL, width: 280, height: 160))
                
            }
            self.castData = ChromcastOutputModel(castTitle: self.PlayerVCInputDataArray[0].contentName , castSeason: self.PlayerVCInputDataArray[0].chromeSeason, castPoster: self.PlayerVCInputDataArray[0].poster ,castDuration : self.PlayerVCInputDataArray[0].contentVideoDuration )
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
            
            //                let captionsTrack = GCKMediaTrack(identifier: 0,
            //                                                  contentIdentifier: self.subTitleUrrl,
            //                                                  contentType: "text/vtt",
            //                                                  type: GCKMediaTrackType.text,
            //                                                  textSubtype: GCKMediaTextTrackSubtype.subtitles,
            //                                                  name: self.subTitlelanguage,
            //                                                  languageCode: self.code,
            //                                                  customData: nil)
            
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
                    tracks.append(contentsOf: [captionsTrack])
                }
            }
            print("count")
            print(tracks.count)
            if self.PlayerVCInputDataArray[0].videoUrl.hasPrefix(".m3u8"){
                let jsonObject: NSMutableDictionary = NSMutableDictionary()
                jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
                jsonObject.setValue(self.appD.authToken, forKey: "authToken")
                jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
                jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
                jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
                jsonObject.setValue(self.PlayerVCInputDataArray[0].movie_stream_uniq_id, forKey: "episode_id")
                jsonObject.setValue(self.played_length, forKey: "played_length")
                jsonObject.setValue("start", forKey: "watch_status")
                jsonObject.setValue("3", forKey: "device_type")
                jsonObject.setValue("0", forKey: "log_id")
                jsonObject.setValue("0", forKey: "restrict_stream_id")
                jsonObject.setValue("0", forKey: "is_streaming_restriction")
                jsonObject.setValue("0", forKey: "bandwidth_log_id")
                jsonObject.setValue("BEST", forKey: "resolution")
                jsonObject.setValue("0", forKey: "start_time")
                jsonObject.setValue("0", forKey: "end_time")
                jsonObject.setValue("0", forKey: "log_unique_id")
                jsonObject.setValue("0", forKey: "location")
                jsonObject.setValue("", forKey: "video_type")
                jsonObject.setValue(self.content_type, forKey: "content_type")
                jsonObject.setValue("0", forKey: "totalBandwidth")
                jsonObject.setValue("0", forKey: "is_active_stream_closed")
                jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
                jsonObject.setValue("1", forKey: "is_log")
                
                print("sujit suraj")
                self.mediaInformation = GCKMediaInformation(
                    contentID:
                    self.PlayerVCInputDataArray[0].videoUrl,
                    streamType: GCKMediaStreamType.live,
                    contentType: "application/vnd.apple.mpegurl",
                    metadata: metadata,
                    streamDuration: TimeInterval(FP_INFINITE),
                    mediaTracks: tracks,
                    textTrackStyle: nil,
                    customData: jsonObject
                )
            }
                
            else if self.PlayerVCInputDataArray[0].videoUrl.contains(".mpd"){
                print("sujit kumar")
                self.played_length = self.played_length.replacingOccurrences(of: "-", with: "")
                let jsonObject: NSMutableDictionary = NSMutableDictionary()
                jsonObject.setValue(self.licenceUrl, forKey: "licenseUrl")
                jsonObject.setValue(self.appD.authToken, forKey: "authToken")
                jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
                jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
                jsonObject.setValue(self.muvi_uniq_id, forKey: "movie_id")
                jsonObject.setValue(self.PlayerVCInputDataArray[0].movie_stream_uniq_id, forKey: "episode_id")
                jsonObject.setValue(self.PlayerVCInputDataArray[0].played_length, forKey: "played_length")
                jsonObject.setValue("start", forKey: "watch_status")
                jsonObject.setValue("3", forKey: "device_type")
                jsonObject.setValue(self.log_id, forKey: "log_id")
                jsonObject.setValue("0", forKey: "restrict_stream_id")
                jsonObject.setValue(self.is_streaming_restriction, forKey: "is_streaming_restriction")
                jsonObject.setValue(self.active_track_index,forKey:"active_track_index")
                jsonObject.setValue(self.log_band_id, forKey: "bandwidth_log_id")
                jsonObject.setValue("BEST", forKey: "resolution")
                jsonObject.setValue("0", forKey: "start_time")
                jsonObject.setValue("0", forKey: "end_time")
                jsonObject.setValue(self.log_unique_id, forKey: "log_unique_id")
                jsonObject.setValue("0", forKey: "location")
                jsonObject.setValue(self.log_temp_id, forKey: "log_temp_id")
                
                if let con = self.player.avPlayer?.currentItem?.currentTime() {
                    jsonObject.setValue(String(CMTimeGetSeconds(con)), forKey: "resume_time")
                    
                }
                else {
                    jsonObject.setValue("0.0", forKey: "resume_time")
                }
                
                jsonObject.setValue("first_time", forKey: "seek_status")
                jsonObject.setValue("mped_dash", forKey: "video_type")
                jsonObject.setValue(self.content_type, forKey: "content_type")
                jsonObject.setValue("0", forKey: "totalBandwidth")
                jsonObject.setValue("0", forKey: "is_active_stream_closed")
                jsonObject.setValue("0", forKey: "drm_bandwidth_by_sender")
                jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
                jsonObject.setValue("1", forKey: "is_log")
                
                print("cast url")
                print(self.PlayerVCInputDataArray[0].videoUrl)
                print("sujittt")
                print(tracks.count)
                self.mediaInformation = GCKMediaInformation(
                    
                    contentID:
                    self.PlayerVCInputDataArray[0].videoUrl,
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
                jsonObject.setValue(UserDefaults.standard.string(forKey: "id"), forKey: "user_id")
                jsonObject.setValue(self.movieName, forKey: "description")
                jsonObject.setValue("0",forKey:"active_track_index")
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
                jsonObject.setValue(self.content_type, forKey: "content_type")
                jsonObject.setValue("0", forKey: "totalBandwidth")
                jsonObject.setValue("0", forKey: "is_active_stream_closed")
                jsonObject.setValue(self.appD.appDomainName, forKey: "domain_name")
                jsonObject.setValue("1", forKey: "is_log")
                
                self.mediaInformation = GCKMediaInformation(
                    contentID:
                    self.PlayerVCInputDataArray[0].videoUrl,
                    streamType: GCKMediaStreamType.buffered,
                    contentType: "video/mp4",
                    metadata: metadata,
                    streamDuration: 0,
                    mediaTracks: tracks,
                    textTrackStyle: nil,
                    customData: jsonObject
                )
            }
            if let con = self.player.avPlayer?.currentItem?.currentTime() {
                self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: CMTimeGetSeconds(con))
                self.appD.activeCasting = true
                
            }
            else {
                self.remoteClient.loadMedia(mediaInformation!, autoplay: true,playPosition: 0.0)
                self.appD.activeCasting = true
                
            }
            
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            
            miniMediaViewController = context.createMiniMediaControlsViewController()
            self.addChild(miniMediaViewController)
            self.Castview.isHidden = false
            self.Castview.castTitle.text = self.PlayerVCInputDataArray[0].contentName
            self.Castview.castSeason.text = self.PlayerVCInputDataArray[0].chromeSeason
           
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.PlayerVCInputDataArray[0].poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleAspectFit
            }
            
            if Controller.SubtitleModel.count > 1{
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
                
            }
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            //            self.Castview.castPlaybtn.setFATitleColor(color: UIColor.buttonColor())
            //            self.Castview.castPlaybtn.setFAIcon(icon: .FAPause, iconSize: 30, forState: .normal)
            
            //            self.miniMediaViewController.view.frame = self.miniView.bounds
            //
            //                self.miniView.addSubview(self.miniMediaViewController.view)
            //
            //            self.miniMediaViewController.didMove(toParent: self)
            let expand = context.defaultExpandedMediaControlsViewController
            
            expand.editButtonItem.title = "Done"
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            
        }
        
        print("doen not enter into remote part")
        
    }
    /// remoteControlReceived : for Extrenal function
    /// - Parameter with event: UIEvent
    /// - Returns: Void
    override public func remoteControlReceived(with event: UIEvent?) {
        let rc = event!.subtype
        
        print("received remote control \(rc.rawValue)") // 101 = pause, 100 = play
        switch rc {
        case .remoteControlTogglePlayPause:
            NSLog("TogglePlay Pause")
            
        case .remoteControlPlay:
            NSLog("Play")
        case .remoteControlPause:
            NSLog("Pause")
            
        case .remoteControlNextTrack:
            NSLog("Next")
        default:break
        }
        
    }
    
    
    
    /// sessionManager : for session
    /// - Parameter _sessionManager: GCKSessionManager
    /// - Parameter willEnd session: GCKSession
    /// - Returns: Void
    public func sessionManager(_ sessionManager: GCKSessionManager, willEnd session: GCKSession) {
        print("willEnd")
        self.time_to_from_play = (session.remoteMediaClient?.approximateStreamPosition()) ?? 0.0
        print("willend Timer:- \(self.time_to_from_play)")
        self.tracks.removeAll()
        print("count:- \(self.tracks.count)")
        
    }
    //    public func sessionManager(_ sessionManager: GCKSessionManager, willEnd session: GCKSession) {
    //        print("willEnd")
    //        self.time_to_from_play = (session.remoteMediaClient?.approximateStreamPosition())!
    //        print("willend Timer:- \(self.time_to_from_play)")
    //        self.tracks.removeAll()
    //        print("count:- \(self.tracks.count)")
    //
    //        var _:GCKCastChannel = GCKCastChannel(namespace: "urn:x-cast:muvi.mcrt.final")
    //
    //    }
    //Function for converting Timeinterval to String
    //Created by Sujit
    // Returns time
    func stringFromTime(interval: TimeInterval) -> String {
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    
    
    /// updates : for Updation
    /// - Returns: Void
    @objc func updates()   {
        if self.remoteClient != nil{
            
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                self.Castview.isHidden = false
                self.Castview.castTitle.text = self.PlayerVCInputDataArray[0].contentName
                self.Castview.castSeason.text = self.PlayerVCInputDataArray[0].chromeSeason
                
                self.Castview.castPoster.kf.setImage(with: URL(string: self.PlayerVCInputDataArray[0].poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.Castview.castPoster.contentMode = .scaleToFill
                }
                
                if Controller.SubtitleModel.count > 1{
                    
                    self.Castview.castSubTitlebtn.isHidden = false
                    self.Castview.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.Castview.castSubTitlebtn.isHidden = true
                    
                }
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                let videoDuration = Double(content_duration?.streamDuration ?? 0.0)
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                print("StatusMedia:- Playing")
                self.appD.playedInChromecast = true
                self.appD.isReadyToCast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                self.miniMediaViewController = nil
                
                self.Castview.isHidden = true
                
                UserDefaults.standard.set(1,forKey: "indexvalue")
                
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                
                
                self.appD.playedInChromecast = false
                self.dismissPageFunc()
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.unknown{
                print("StatusMedia:- unknwon")
                self.Castview.isHidden = true
                
                
                
                
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding")
                self.appD.playedInChromecast = true
            }
            else{
                self.appD.playedInChromecast = false
                print("StatusMedia:- paused")
            }
            print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
        }
        
        
        
    }
    /// startCasting : for Casting Button
    /// - Returns: Void
    func startCasting(_ sender: AnyObject)
    {
        print("1")
        if let s = sender as? NSNotification{
            print("2")
            if  let myDict = s.userInfo as? [String:AnyObject]{
                print("3")
                if let url = myDict["url"]{
                    
                    print("Url is \(url)")
                    DispatchQueue.main.async {
                        
                        self.streamToDevice(url as! String, isTrailer: false)
                    }
                }
            }
        }
    }
    
    
    //==============================//======================
    
    /// csvFileFunc : Use to store downloaded content for offline database
    /// - Returns: Void
    func csvFileFunc()
    {
        print("File has been saved to disk ...")
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path
        let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
        let fullNameArr = self.fileName.split{$0 == "."}.map(String.init)
        _ = NSSearchPathForDirectoriesInDomains(FileManager.SearchPathDirectory.documentDirectory, FileManager.SearchPathDomainMask.userDomainMask, true).first
        
        let filePath="\(documentsPath!)/\(fullNameArr[0])"
        print("Saved File XML:- \(filePath)")
        let database = FMDatabase(path: documents.path)
        
        if !(database?.open())! {
            print("Unable to open database")
            
        }
        do {
            try database?.executeUpdate("CREATE TABLE IF NOT EXISTS ShowDetails(filename text,permalink text, movieid integer NOT NULL PRIMARY KEY AUTOINCREMENT UNIQUE, moviedetails text,genre text, lastwatchtime text, showtime text, movieurl text, trailerurl text, censorrating text, cast text,tokenfile_path text, unique_id text,muvi_uniq_id text, user_id text,type text)", values: nil)
            
            try database?.executeUpdate("insert into ShowDetails (filename,permalink, moviedetails, genre, lastwatchtime, showtime, movieurl, trailerurl, censorrating, cast, tokenfile_path, unique_id,muvi_uniq_id, user_id,type) values (?,?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?)", values: [fullNameArr[0],self.ac, self.PlayerVCInputDataArray[0].contentStory, self.PlayerVCInputDataArray[0].contentGenre, self.PlayerVCInputDataArray[0].contentName, self.PlayerVCInputDataArray[0].contentVideoDuration, self.PlayerVCInputDataArray[0].videoUrl, self.PlayerVCInputDataArray[0].poster, "", "","",self.PlayerVCInputDataArray[0].movie_stream_uniq_id,self.PlayerVCInputDataArray[0].muvi_uniq_id, self.PlayerVCInputDataArray[0].user_id,"mp4"])
            
            database?.commit()
            
            self.isDownloading = 0
            //try database.executeUpdate("insert into test (x, y, z) values (?, ?, ?)", values: ["e", "f", "g"])
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        NotificationCenter.default.post(name: Notification.Name(rawValue: "addOfflineFiles"), object: nil)
        database?.close()
        
    }
    
    /// check for string length for download content
    ///
    /// - Parameter length: <#length description#>
    /// - Returns: <#return value description#>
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
    /// GetOfflineViewRemainingTime : Offline viewing Remaning time
    /// - Parameter file: String
    /// - Parameter  sid: String
    /// - Parameter  remaing: String
    /// - Returns: Void
    func GetOfflineViewRemainingTime(file:String,sid:String,remaing:String){
        
        self.GetOfflineViewRemainingTime(["authToken": self.PlayerVCInputDataArray[0].authToken, "user_id": self.PlayerVCInputDataArray[0].user_id, "stream_uniq_id":self.PlayerVCInputDataArray[0].movie_stream_uniq_id,"device_type":"3","device_id":"","request_data":sid,"lang_code":self.appD.lang],self.appD.appBaseUrl + "GetOfflineViewRemainingTime")
        {
            (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async {
                
                
                if (!succeeded)
                {
                    //error
                }else
                {
                    
                    self.showMessage(msg: msg)
                    //true
                }
            }
        }
        
    }
    
    /// GetOfflineViewRemainingTime : Offline viewing Remaning with separate parameter
    /// - Parameter file: String
    /// - Parameter  sid: String
    /// - Parameter  remaing: String
    /// - Returns: Void
    func GetOfflineViewRemainingTime(_ params:Dictionary<String, String>,_ url:String, postcompletd:@escaping (_ success:Bool,_ msg:String) -> ())
        
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        //  var error:NSError!
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue(params["device_type"], forHTTPHeaderField: "device_type")
        request.setValue(params["device_id"], forHTTPHeaderField: "device_id")
        request.setValue(params["request_data"], forHTTPHeaderField: "request_data")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        let remaing:String = ""
        
        let task = session.dataTask(with: request, completionHandler: { data,response, error -> Void in
            
            guard let data = data else {
                return
            }
            var json:NSDictionary!
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if json["code"] as? Int == 200
                {
                    
                    let access_expiry_time = json["access_expiry_time"]
                    let created_date = json["created_date"] as? Int
                    let stream_uniq_id = json["stream_uniq_id"] as? String
                    let download_complete_msg = json["download_complete_msg"] as? String
                    
                    
                    let documents = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("offline.db")
                    
                    
                    let database = FMDatabase(path: documents.path)
                    
                    
                    if !(database?.open())! {
                        print("Unable to open database")
                        
                    }
                    // let total = self.getCurrentMillis() + 300000
                    let file = UserDefaults.standard.object(forKey: self.ac + "MID") as! String
                    // let file1 = UserDefaults.standard.object(forKey: self.ac + "SID") as! String
                    
                    if(remaing == "0"){
                        
                        try database?.executeUpdate("insert into Access_Watch_Table (filename,movie_stream_uniq_id, server_current_time, updated_server_current_time, access_period, watch_period, current_device_time, played_length) values (?,?, ?, ?, ?, ?, ?,?)", values: [file,stream_uniq_id!, created_date!, created_date!, access_expiry_time!, "", "0","0.0"])
                    }
                    else
                    {
                        let file1 = UserDefaults.standard.object(forKey: self.ac + "SID") as! String
                        let query = "delete from Access_Watch_Table where movie_stream_uniq_id=?"
                        
                        try database?.executeUpdate(query, values: [file1])
                        
                        try database?.executeUpdate("insert into Access_Watch_Table (filename,movie_stream_uniq_id, server_current_time, updated_server_current_time, access_period, watch_period, current_device_time, played_length) values (?,?, ?, ?, ?, ?, ?,?)", values: [file,stream_uniq_id!, created_date!, created_date!, access_expiry_time!, "", "0","0.0"])
                        
                    }
                    
                    database?.commit()
                    self.isDownloading = 0
                    
                    database?.close()
                    /////////////////
                    
                    
                    postcompletd(true, download_complete_msg!)
                }
                else
                {
                    
                    postcompletd(false, "")
                }
            }
            catch let error as NSError {
                print("failed: \(error.localizedDescription)")
            }
            
        })
        task.resume()
        
    }
    
    
    
    /// showMessage : for showing alert message
    /// - Parameter msg: String
    /// - Returns: Void
    func showMessage(msg:String){
        
        var msg_lang:String = "Your video has been downloaded successfully."
        
        if let con = UserDefaults.standard.string(forKey:"download_completed")
        {
            msg_lang = con
        }
        
        if msg == ""{
            
            
            
            self.alertUtility.showAlertDefault(vc: self, message: msg_lang)
            
        }
        else{
            
            self.alertUtility.showAlertDefault(vc: self, message: msg)
            
        }
    }
    
    
    
    /// testDownloadSpeed : Show download content downloadable content speed
    /// - Returns: Void
    func testDownloadSpeed() {
        
        // let defaults = UserDefaults.standard
        if startedDownloading == false{
            
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
            
            self.present(destination, animated: false, completion: nil)
            
        }
    }
    /// generateNotification : For showing notification
    /// - Parameter _filename: String
    /// - Returns: Void
    func generateNotification(_ filename:String) {
        
        var msg:String = "Download Completed"
        if let con = UserDefaults.standard.string(forKey:"download_completed")
        {
            msg = con
        }
        
        let content = UNMutableNotificationContent()
        
        
        
        content.title = msg
        content.body = filename + " " + msg
        content.sound = UNNotificationSound.default
        let trigger = UNTimeIntervalNotificationTrigger.init(timeInterval: 2.0, repeats: false)
        let request = UNNotificationRequest(identifier:requestIdentifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().add(request){(error) in
            
            if (error != nil){
                
                print(error?.localizedDescription as Any)
            }
        }
    }
    
    
    
}

//extensn for bmplayer
extension PlayerViewController: BMPlayerDelegate, AutoPlayDelegate {
    // Call back when Device orientation changed
    public func bmPlayer(player: BMPlayer, playerOrientChanged isFullscreen: Bool) {
        player.snp.remakeConstraints { (make) in
            if #available(iOS 11.0, *) {
                make.top.equalTo(view.safeAreaLayoutGuide.snp.topMargin)
            } else {
                make.top.equalTo(view.snp.top)
            }
            make.left.equalTo(view.snp.left)
            make.right.equalTo(view.snp.right)
            make.bottom.equalTo(view.snp.bottom)
            self.imageView.frame = CGRect(x:0, y:45, width:view.frame.height, height:player.frame.width)
            /*} else {
             if UIDevice.current.userInterfaceIdiom == .pad
             {
             make.height.equalTo(view.snp.width).multipliedBy(0.750)
             }
             else if Device.IS_IPHONE_X {
             make.top.equalTo(view.snp.top).offset(20)
             make.height.equalTo(view.snp.width).multipliedBy(0.60)
             }
             else
             {
             make.height.equalTo(view.snp.width).multipliedBy(0.58)
             }
             self.imageView.frame = CGRect(x:0, y:45, width:self.airPlayWidth, height:self.airPlayHeight - 45)
             
             }*/
        }
        
        
    }
    // Call back when playing state changed, use to detect is playing or not
    public func bmPlayer(player: BMPlayer, playerIsPlaying playing: Bool) {
        //    print("| BMPlayerDelegate | playerIsPlaying | playing - \(playing)")
        
        if self.player.controlView.playerLastState == .playedToTheEnd{
            
        }
        if self.PlayerVCInputDataArray.count > 0{
            self.PlayerVCInputDataArray[0].videoUrl = player.movieUrls
        }
        
    }
    
    // Call back when playing state changed, use to detect specefic state like buffering, bufferfinished
    public func bmPlayer(player: BMPlayer, playerStateDidChange state: BMPlayerState) {
        //   print("| BMPlayerDelegate | playerStateDidChange | state - \(state)")
        if self.player.controlView.playerLastState == .playedToTheEnd
        {
            
            
            self.player.is_active_stream_closed = 1
            self.player.callVideoLogs("complete")
            self.played_from_player_page = true
            if self.appD.isAutoPlayEnable{
                if self.appD.nextMedia.count > 0{
                    self.appD.defaultBannerImage = self.appD.nextMedia[0].default_poster
                    self.appD.currentVideoName = (self.appD.nextMedia.count > 0) ? self.appD.nextMedia[0].content_title : ""
                    self.appD.isNextButtonClicked = true
                    let autoPlayViewSize = CGSize(width: (UIApplication.shared.keyWindow?.frame.width)!, height: (UIApplication.shared.keyWindow?.frame.height)!)
                    self.autoPlayView = AutoPlayView(frame: CGRect(origin: CGPoint(x: 0, y: 0), size: autoPlayViewSize))
                    self.autoPlayView.delegate = self
                    self.autoPlayView.startLoadingView()
                    self.player.pause()
                    self.view.addSubview(self.autoPlayView)
                }
                else{
                    self.dismiss(animated: true, completion: nil)
                }
                //AutoPlay API here
                
                //                isPPVSuncsFunc()
            }
            else{
                self.dismiss(animated: true, completion: nil)
            }
        }
        
    }
    func autoPlayAction() {
        if self.autoPlayCanceled{
            return
        }
        if self.appD.nextMedia.count <= 0{
            return
        }
        if !self.appD.nextMedia[0].isPurchased{
            var purchaseMessage = self.appD.nextMedia[0].purchaseMessage
            if purchaseMessage == ""{
                purchaseMessage = UserDefaults.standard.string(forKey: "content_not_purchased") ?? "The content is not purchased."
            }
            let uiAlertController = UIAlertController(
                title: UserDefaults.standard.string(forKey: "alert"),
                message: purchaseMessage,
                preferredStyle:.alert)
            
            
            
            let okAction = UIAlertAction(title:  UserDefaults.standard.string(forKey: "btn_ok"), style:.cancel) {
                UIAlertAction in
                
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "dismissPage"), object: nil)
                
                
                
            }
            
            uiAlertController.addAction(okAction)
            
            self.appD.topViewController()?.present(uiAlertController, animated: false, completion: nil)
            return
        }
        guard URL(string: self.appD.nextMedia[0].videoUrl) != nil else{
            return
        }
        
        let url =  URL(string: self.appD.nextMedia[0].videoUrl)!
        print("Video URL : \(self.appD.nextMedia[0].videoUrl)")
        self.appD.autoPlayNonDRMURL = self.appD.nextMedia[0].videoUrl
        self.appD.currentResolutionModel = self.appD.nextMedia[0].videoResolution
        self.appD.videoResolution = "BEST"
        let asset = BMPlayerResource(name: "",
                                     definitions: [BMPlayerResourceDefinition(url: url, definition: "")],
                                     cover: nil,
                                     subtitles: nil)
        
        self.player.setVideo(resource: asset)
        self.player.played_length = "0"
        self.player.totalBandwidth = "0"
        self.player.seek(Double("0.0")!)
        self.player.play()
        self.appD.playerStateForPIP = .play
        self.player.log_id = "0"
        self.player.log_temp_id = "0"
        self.player.season_id = self.season_id
        self.player.episode_id = self.movie_stream_unique_id
        self.player.callVideoLogs("start")
        if self.appD.nextMedia.count > 0{
            let currentMedia = self.appD.nextMedia[0]
            self.appD.nextMedia.removeAll()
            self.appD.prevMedia.removeAll()
            self.getMediaQueue(stream_uniq_id: currentMedia.stream_uniq_id)
        }
        
    }
    
    // Call back when play time change
    public func bmPlayer(player: BMPlayer, playTimeDidChange currentTime: TimeInterval, totalTime: TimeInterval) {
        //  print("| BMPlayerDelegate | playTimeDidChange | \(currentTime) of \(totalTime)")
        
        self.currentPlayerTime = currentTime
        
    }
    
    // Call back when the video loaded duration changed
    public func bmPlayer(player: BMPlayer, loadedTimeDidChange loadedDuration: TimeInterval, totalDuration: TimeInterval) {
        //  print("| BMPlayerDelegate | loadedTimeDidChange | \(loadedDuration) of \(totalDuration)")
    }
    func cancelAction() {
        //        self.dismissPageFunc()
        self.autoPlayCanceled = true
        self.dismissPageFuncAutoPlay()
    }
    
    func previousAction() {
        //Print Prev Action
    }
    
    func nextAction() {
        //Print Next Action
        autoPlayAction()
    }
}

extension String {
    
    func strstr(needle: String, beforeNeedle: Bool = false) -> String? {
        guard let range = self.range(of: needle) else { return nil }
        
        if beforeNeedle {
            return self.substring(to: range.lowerBound)
        }
        
        return self.substring(from: range.upperBound)
    }
    
}

extension String {
    func stringByAppendingPathComponent(_ path: String) -> String {
        let nsSt = self as NSString
        return nsSt.appendingPathComponent(path)
    }
}
extension DispatchQueue {
    
    static func background(delay: Double = 0.0, background: (()->Void)? = nil, completion: (() -> Void)? = nil) {
        DispatchQueue.global(qos: .background).async {
            background?()
            if let completion = completion {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: {
                    completion()
                })
            }
        }
    }
    
}

extension PlayerViewController:UNUserNotificationCenterDelegate{
    
    
    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        
    }
    
    //This is key callback to present notification while the app is in foreground
    public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        if notification.request.identifier == requestIdentifier{
            
            completionHandler( [.alert,.sound,.badge])
            
        }
    }
}


extension PlayerViewController: MZDownloadManagerDelegate {
    
    
    public func downloadRequestStarted(_ downloadModel: MZDownloadModel, index: Int) {
        print("Download started")
        let defaults = UserDefaults.standard
        defaults.set(0.0, forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state")
        defaults.synchronize()
        updateTimer = Timer.scheduledTimer(timeInterval: 0.8, target: self, selector: #selector(PlayerViewController.updateProgress), userInfo: nil, repeats: true);
        
        self.startedDownloading = true
        
    }
    
    /// checkStart : For checking downloading time
    /// - Parameter _timer: Timer
    /// - Returns: Void
    func checkStart(_ timer:Timer)  {
        let defaults = UserDefaults.standard
        if let c = defaults.value(forKey: self.actualVideoUrl.lastPathComponent){
            
            if defaults.value(forKey: self.actualVideoUrl.lastPathComponent) as! Float != 0.0{
                updateTimer = Timer.scheduledTimer(timeInterval: 0.8, target: self, selector: #selector(PlayerViewController.updateProgress), userInfo: nil, repeats: true);
                self.startedDownloading = true
            }
            else
            {
                let s = timer.userInfo as! Dictionary<String, AnyObject>
                let downloadTask = s["task"] as! URLSessionDownloadTask
                let array = self.downloadManager.downloadingArray
                for i in 0..<array.count{
                    let tasks = array[i] 
                    if tasks.fileName.contains(self.actualVideoUrl.lastPathComponent){
                        self.downloadManager.cancelTaskAtIndex(i)
                        downloadTask.cancel()
                        
                        
                    }
                }
                
            }
        }
    }
    /// downloadRequestDidPopulatedInterruptedTasks : Interrupted Task while Download
    /// - Parameter _downloadModels: MZDownloadModel
    /// - Returns: Void
    public func downloadRequestDidPopulatedInterruptedTasks(_ downloadModels: [MZDownloadModel]) {
        
        self.startedDownloading = false
    }
    /// downloadRequestDidUpdateProgress : Update progress of Download
    /// - Parameter _downloadModel: MZDownloadModel
    /// - Parameter index: Int
    /// - Returns: Void
    public func downloadRequestDidUpdateProgress(_ downloadModel: MZDownloadModel, index: Int) {
        print("Progress: \(downloadModel.progress)")
        
        if downloadModel.progress < 1.0{
            let defaults = UserDefaults.standard
            defaults.set(downloadModel.progress, forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state")
            defaults.synchronize()
            self.downloadButton.setProgress(downloadModel.progress, animated: true)
            return
        }
        self.downloadButton.isHidden = true
    }
    
    public func downloadRequestDidPaused(_ downloadModel: MZDownloadModel, index: Int) {
        
    }
    
    public func downloadRequestDidResumed(_ downloadModel: MZDownloadModel, index: Int) {
        
    }
    /// downloadRequestCanceled : For Cancelling the Download
    /// - Parameter _downloadModel: MZDownloadModel
    /// - Parameter index: Int
    /// - Returns: Void
    public func downloadRequestCanceled(_ downloadModel: MZDownloadModel, index: Int) {
        // defaults.removeObject(forKey: self.PlayerVCInputDataArray[0].contentName)
        //self.startedDownloading = false
        
        self.startedDownloading = false
        UserDefaults.standard.removeObject(forKey: self.PlayerVCInputDataArray[0].contentName)
        UserDefaults.standard.synchronize()
        print("downloadRequestCanceled")
        
    }
    /// downloadRequestFinished : While download request Failled called
    /// - Parameter _downloadModel: MZDownloadModel
    /// - Parameter index: Int
    /// - Returns: Void
    public func downloadRequestFinished(_ downloadModel: MZDownloadModel, index: Int) {
        
        
        //add by durga  for access period
        let defaults = UserDefaults.standard
        
        let file = defaults.object(forKey: self.ac + "MID") as! String
        let file1 = defaults.object(forKey: self.ac + "SID") as! String
        _ = defaults.object(forKey: downloadModel.fileName + "LID") as! String
        
        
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
            database?.commit()
            
            
        } catch let error as NSError {
            print("failed: \(error.localizedDescription)")
        }
        database?.close()
        /////////////
        
        self.appD.currentDownloadContent = ""
        //  self.appD.downloadSessionArray.remove(at: self.appD.downloadSessionArray.index(of: self.PlayerVCInputDataArray[0].contentName)!)
        
        
        
        defaults.removeObject(forKey: self.PlayerVCInputDataArray[0].movie_stream_uniq_id + "state")
        defaults.removeObject(forKey: self.PlayerVCInputDataArray[0].contentName)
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
        
        
        let docDirectoryPath : NSString = (MZUtility.baseFilePath as NSString).appendingPathComponent(file) as NSString
        
        // let ac = URL(fileURLWithPath: docDirectoryPath as String)
        
        self.csvFileFunc()
        var notiDown = ""
        if(self.actualVideoUrl.lastPathComponent.contains("?")){
            notiDown = self.actualVideoUrl.lastPathComponent.strstr(needle: "?", beforeNeedle: true)!
        }
        else{
            notiDown = self.actualVideoUrl.lastPathComponent
        }
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: MZUtility.DownloadCompletedNotif as String), object: docDirectoryPath)
        self.generateNotification(self.PlayerVCInputDataArray[0].contentName)
        
    }
    /// downloadRequestDidFailedWithError : if Download failled with error
    /// - Parameter _error: NSError
    /// - Parameter downloadModel: MZDownloadModel
    /// - Parameter index: Int
    /// - Returns: Void
    public func downloadRequestDidFailedWithError(_ error: NSError, downloadModel: MZDownloadModel, index: Int) {
        self.safelyDismissAlertController()
        
        debugPrint("Error while downloading file: \(String(describing: downloadModel.fileName))  Error: \(error)")
    }
    
    //Oppotunity to handle destination does not exists error
    //This delegate will be called on the session queue so handle it appropriately
    public func downloadRequestDestinationDoestNotExists(_ downloadModel: MZDownloadModel, index: Int, location: URL) {
        
    }
    
}
extension PlayerViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
        if UserDefaults.standard.bool(forKey: "notify_internet_change"){
            switch status{
            case .cellular:
                self.view.makeToast(message: UserDefaults.standard.string(forKey: "connected_mobile_data") ?? "Connected to Mobile Data", duration: 4.0, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                break;
            case .none:
                break;
            default:
                break;
            }
        }
        
    }
    
    
}
