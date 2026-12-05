//
//  LibraryViewController.swift
//  iOn Sport
//
//  Created by MUVI on 17/03/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
//import NVActivityIndicatorView
// FIXME: comparison operators with optionals were removed from the Swift Standard Libary.
// Consider refactoring the code to use the non-optional operators.
fileprivate func < <T : Comparable>(lhs: T?, rhs: T?) -> Bool {
    switch (lhs, rhs) {
    case let (l?, r?):
        return l < r
    case (nil, _?):
        return true
    default:
        return false
    }
}
class LibraryViewController: UIViewController,  UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,ActionBarNavControllerDelegate,customLayoutDelegate,GCKSessionManagerListener,GCKGenericChannelDelegate
    
{
    func cast(_ channel: GCKGenericChannel, didReceiveTextMessage message: String, withNamespace protocolNamespace: String)
    {
        print("Called up\(message)")
        
        
        
        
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
    // outlet for CollectionView
    @IBOutlet weak var collectionView: UICollectionView!
    // variable for appdeligate
    @IBOutlet weak var heightconst: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    // variable for BarbuttonItem
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    // variable for re-use identifier
    var reuseIdentifier = "Cell"
    // variable for offsetnumber
    var offsetNumber = 1;
    // variable for limit
    var limitNo = 10
    // variable for main array
    var mainArray = [NSArray]()
    // variable for getting Controller()
    var objectC = Controller()
    var video_type:String = ""
    // variable for dismiss mini view
    var miniview_dismiss = false
    // variable for getting searchbar
    var searchBar:UISearchBar = UISearchBar()
    // variable for checking search status
    var isSearchOn = false;
    // variable for title array
    var titles:[WatchHistoryViewModel] = [WatchHistoryViewModel]()
    // variable for content list array
    var contentListArray: [Content] = [Content]()
    // variable for getting activity indicator
    var activityIndicator :NVActivityIndicatorView!
    // variable for content type id
    var content_types_id:String!
    // variable for permalink
    var permalink: String!
    // variable for getting count value
    var count:Int = 1
    // variable for title name
    var titleName:String!
    // variable for genere
    var geneList: String = ""
    // variable for order list
    var orderlist: String = "lastupload"
    // variable for getting navigation controller
    var navController:ActionBarNavController!
    // variable for getting tapgesture recogniser
    var tapBGGesture: UITapGestureRecognizer!
    // variable for getting menu click or not
    var menuShow: Bool = false
    // variable for getting language choose value
    var langChoose:String!
    // variable for sorting check
    var sortedBy:Int = 0
    // variable for movie id
    var movieID: String!
    // variable for movie name
    var movieName: String!
    // variable for poster image
    var posterImage:String!
    // variable for movie genere details
    var movieGenre:String!
    // variable for permalink
    var permaLink:String!
    // variable for description
    var desc:String!
    // variable for display name
    var displayName:String!
    // variable for ]video url storing
    var videoURL:String!
    // variable for checking episode details
    var is_Episode:Bool!
    // variable for checking sorting type
    var isSorting:Bool = false
    // variable for fetching country
    var country:String!
    // variable for task
    var taskID:Int!
    // variable for getting connection
    var connection:NSURLConnection!
    // length variable
    var length:Int!
    // variable for getting date
    var startTime:Date!
    // variable for getting internet speed
    var internetSpeed:Double!
    // variable for getting Ip
    var ip:String!
    // variable for getting which tab is selected
    var selectedTabIndex = 0;
    // variable for getting index number
    var index:Int = 0
    // variable for getting embeded url
    var embedUrl:String!
    // variable for getting limit
    var limit:String! = "10"
    // variable for story
    var story:String!
    // variable for episode
    var is_episode:String!
    // variable for movie unique id
    var muvi_uniq_id:String!
    // variable for movie stream unique id
    var movie_stream_uniq_id:String!
    // variable for advance check
    var is_advance:Int!
    // variable for PPv check
    var is_ppv:Int!
    // variable for checking third party url
    var thirdparty_url:String!
    // variable for no of items
    var itemCount:Int!
    // variable for video duration
    var video_duration:String!
    // variable for release date
    var release_date:String!
    //google cast
    // outlet for miniview
    @IBOutlet weak var miniView: UIView!
    // variable for timer
    var timer:Timer!
    //outlet for height layout
    @IBOutlet weak var heightconstraint: NSLayoutConstraint!
    // variable for mini media viewcontroller
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    // variable for remote clien checking
    var remoteClient:GCKRemoteMediaClient!
    // variable for media data
    var mediaData:String!
    // variable for google cast button
//    var googleCastButto:GCKUICastButton!
    // variable for getting device scanner
    // private var deviceScanner: GCKDeviceScanner
    // variable for getting media info
    var mediaInformation: GCKMediaInformation?
    // variable for cast button
    var castToSwitchButton:UIButton!
    var name = ""
    // Variable used for storing dataArray
    var dataAarray: [ContentDetails] = [ContentDetails]()
    // Variable used for getting poster details
    var poster = ""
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
    
    var ac = ""
    // download index
    var download_index:Int = 0
    // is offline check
    var is_offline:Int!
    // download status check
    var download_status:Int!
    // login id check
    var isLogID: Bool = false
    var castData: ChromcastOutputModel?
    var isTrail = false
    var isDownloadClicked = false
    // @IBOutlet weak var miniView: UIView!
    //added by sujit for chromecast
    // variable for chromecast timer
    var chromecastTimer : Timer!
    // variable for active track details
    var active_track_index:String = "0"
    var posterUrl:String = ""
    // var name:String = ""
    var genre:String = ""
    
    var activeCasting = false
    var chromeSeason = ""
    var episodeNumber = ""
    var searchComeing = ""
    var videourl_for_chromecast = ""
    var chromecast_licenseUrl = ""
    var video_card_enabled = 0
    @IBOutlet weak var subView: UIView!
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    //outlet for subtitle view
    @IBOutlet weak var Castview: ChromeCastView!
    // Subtitle button click function
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    var alertUtility = AlertUtility()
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
    
    required init(coder aDecoder: NSCoder) {
        //        let filterCriteria = GCKFilterCriteria(forAvailableApplicationWithID:
        //            kGCKMediaDefaultReceiverApplicationID)
        //        deviceScanner = GCKDeviceScanner(filterCriteria:filterCriteria)
        super.init(coder: aDecoder)!
    }
    //end
    override func viewWillDisappear(_ animated: Bool) {
        GCKCastContext.sharedInstance().sessionManager.remove(self)
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
    }
    override var prefersStatusBarHidden : Bool {
        return false
    }
    
    var columncount: Int = 0
    var miniInteriorSpacing: Int = 0
    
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
    //chromecast playbtnclicked
    
    @objc func chromeCastPlaybtnClicked(){
        self.appD.activeCasting = !self.appD.activeCasting
        if self.remoteClient != nil && self.appD.activeCasting{
            self.remoteClient.play()
            
            self.Castview.castPlaybtn.setImage(UIImage(named: "castpausebtn"), for: .normal)
            
        }else{
            if self.remoteClient != nil {
                
                self.remoteClient.pause()
                self.Castview.castPlaybtn.setImage(UIImage(named: "castplaybtn"), for: .normal)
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.navigationItem.accessibilityLabel = "page_title_my_library"
        
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        print("ViewAllController")
        GCKCastContext.sharedInstance().sessionManager.add(self)
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        
        
        if let con = UserDefaults.standard.string(forKey: "my_library")
        {
            self.title = con
        }else{
            self.title = "My Library"
        }
        
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        
        self.view.addSubview(activityIndicator)
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        
        
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(LibraryViewController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        
        button3 = UIBarButtonItem(image: UIImage(named: "funnel"), style: .plain, target: self, action: #selector(ViewAllController.filterOption(_:)))
        
        //added by dipya for tags
        button3.accessibilityIdentifier = "filter"
        
        
        button4 = UIBarButtonItem(image: UIImage(named: "option"), style: .plain, target: self, action: #selector(ViewAllController.gotoNotification(_:)))
        
        //added by dipya for tags
        button4.accessibilityIdentifier = "notify_bell"
        
        navigationItem.setLeftBarButton(button2, animated: false)
        
        navigationItem.setLeftBarButton(button2, animated: false)
//        googleCastButto = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButto.tintColor = UIColor.navBarItemColorChange()
//        let barBu:UIBarButtonItem = UIBarButtonItem(customView: googleCastButto)
        let button5 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(LibraryViewController.searchOption(_:)))
        
        //added by dipya for tags
        button5.accessibilityIdentifier = "search"
        
        
        navigationItem.leftItemsSupplementBackButton = true
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        
        
        //CMS enabled by Dipya
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isChromecastEnable") == "0"{
            
            navigationItem.setRightBarButtonItems([button5], animated: false)
        }
        else
        {
            navigationItem.setRightBarButtonItems([button5,spaceButton], animated: false)
        }
        
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.collectionView.backgroundColor = UIColor.appbackgroundColor()
        self.activityIndicator.startAnimating()
        
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }
        if self.isInternetAvailable {
            
            self.activityIndicator.startAnimating()
            self.callForSearchContent(_offset: String(self.offsetNumber), _limit: self.limit)
        }
        else
        {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
        
    }
    
    //called when no AudioUrl found for content
    @objc func showMiniView()
    {
        print("called noti")
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheit.constant = 60
        self.heightconst.constant = 62
    }
    
    @objc func hideMiniView()
    {
        self.subView.isHidden = true
        self.audioMiniheit.constant = 0
        self.heightconst.constant = 0
        AudioPlayerManager.shared.stop()
    }
    @objc func searchOption(_ sender:AnyObject)
    {
        
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let destination = storyBoard.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
        
        self.navigationController?.pushViewController(destination!, animated: true)
//        let navBar = UINavigationController(rootViewController: destination!)
//        navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
    }
    
    
    /// sessionManager : for session management
    ///
    /// - Parameters:
    ///   - sessionManager: GCKSessionManager
    ///   - session: GCKSession
    ///   - error: Error
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end in library")
        guard error == nil else { return }
        
        //  if self.dataAarray[0].isADV == false{
        // self.castToSwitchButton.setTitle("Watch Now", forState: UIControlState.normal)
        
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        
        self.remoteClient = nil
        
        self.Castview.isHidden = true
        self.heightconst.constant = 0
        self.miniMediaViewController = nil
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        UserDefaults.standard.set(1,forKey: "indexvalue")
        sessionManager.remove(self)
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
    }
    
    //MARK: - GCKGenericChannel Delegates
    func castChannelDidConnect(_ channel: GCKGenericChannel) {
        
        print("Connected Channel")
        GCKCastContext.sharedInstance().sessionManager.add(self)
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        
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
        
    }
    
    /// sessionManager : session start data
    ///
    /// - Parameters:
    ///   - sessionManager: GCKSessionManager
    ///   - session: GCKCastSession
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session starts in library")
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        chk.delegate = self
        session.add(chk)
        
        
        self.appD.isReadyToCast = true
        //        if Controller.SubtitleModel.count > 1{
        //            self.subtlt.isHidden = false
        //self.subtlt.backgroundColor = UIColor.buttonColor()
        NotificationCenter.default.addObserver(self, selector: #selector(LibraryViewController.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(LibraryViewController.update), userInfo: nil, repeats: true);
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
    }
    var subtitleIndex:Int = 1
    
    /// subtitleoffFun : when subtitle off clicked
    ///
    /// - Parameter noti: NSNotification
    @objc func subtitleoffFun(_ noti:NSNotification) {
        if self.remoteClient == nil{
            self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        }else{
            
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
                self.active_track_index = Controller.SubtitleModel[subtitleIndex].language
                print("papu")
                print(self.active_track_index)
            }
        }
    }
    //Function for converting Timeinterval to String
    //Created by Sujit
    // Returns time
    func stringFromTime(interval: TimeInterval) -> String {
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    /// update : for updating while playing
    @objc func update()   {
        if self.remoteClient != nil{
            //self.activityIndicator.stopAnimating()
            if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.playing{
                let context : GCKCastContext = GCKCastContext.sharedInstance()
                let data = ChromeCastUtility.shared.getValue()
                self.Castview.isHidden = false
                self.Castview.castTitle.text = data.castTitle
                self.Castview.castSeason.text = data.castSeason
                
                
                self.Castview.castPoster.kf.setImage(with: URL(string: data.castPoster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.Castview.castPoster.contentMode = .scaleToFill
                }
                
                let content_duration = self.remoteClient.mediaStatus?.mediaInformation
                let videoDuration = Double(content_duration?.streamDuration ?? 0.0)
                let playedLength = Double(stringFromTime(interval: self.remoteClient.approximateStreamPosition())) ?? 0.0
                print("total duration :- \( videoDuration)")
                print("played duration :-\( playedLength)")
                self.Castview.castProgressbar.progress = (Float(playedLength / videoDuration))
                
                self.Castview.castProgressbar.setProgress(self.Castview.castProgressbar.progress, animated: true)
                
                if Controller.SubtitleModel.count > 1 {
                    self.Castview.castSubTitlebtn.isHidden = false
                    self.Castview.castSubTitlebtn.backgroundColor = .clear
                    
                }else{
                    self.Castview.castSubTitlebtn.isHidden = true
                }
                
                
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
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle")
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                
                
                self.Castview.isHidden = true
                
                self.miniMediaViewController = nil
                self.view.setNeedsLayout()
                
                self.appD.playedInChromecast = false
                if self.chromecastTimer != nil{
                    self.chromecastTimer.invalidate()
                }
                UserDefaults.standard.set(1,forKey: "indexvalue")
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
                self.appD.playedInChromecast = false
                print("StatusMedia:- paused")
            }
            print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
        }
        
    }
    override func canAutoRotate() -> Bool {
        return false
        
    }
    
    @objc func dissmiss(_ sender:AnyObject)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            self.dismiss(animated: false, completion: nil)
        })
        
    }
    
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    
    
    /// callForSearchContent : called for searching a content
    ///
    /// - Parameters:
    ///   - _offset: String
    ///   - _limit: String
    func callForSearchContent(_offset:String, _limit:String)
    {
        
        
        let defaults = UserDefaults.standard
        
        
        let id = defaults.string(forKey: "id")
        
        
        self.searchPost(["authToken": self.appD.authToken, "user_id": id!], url: self.appD.appBaseUrl + "MyLibrary") { (succeeded: Bool, msg: String) -> () in
            
            
            
            // Move to the UI thread
            DispatchQueue.main.async(execute: { () -> Void in
                // Show the alert
                
                //   MBProgressHUD.hideAllHUDs(for: self.view, animated: true)
                self.activityIndicator.stopAnimating()
                //UIApplication.shared.endIgnoringInteractionEvents()
                
                
                if(!succeeded){
                    
                    self.collectionView.isHidden = true
                    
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
                    
                    
                    let okAction = UIAlertAction(title: btnok, style: UIAlertAction.Style.default) {
                        UIAlertAction in
                        NSLog("OK Pressed")
                        self.dismiss(animated: true, completion: nil)
                    }
                    
                    
                    
                    alertController.addAction(okAction)
                    
                    self.present(alertController, animated: true, completion: nil)
                    
                    
                }
                else
                {
                    
                    self.activityIndicator.stopAnimating()
                    
                    // JLToast.makeText("Thank you for signing in to Studio. Enjoy watching your favourtite shows and movies", duration: 2.5).show()
                    if(self.titles.count > 0 ){
                        let cellSize = self.getCollectionViewCellSize(imageUrl: self.titles[0].poster_url!)
                        self.imageSizeWidth = cellSize.width
                        self.imageSizeHeight = cellSize.height
                        self.collectionView.isHidden = false
                    }
                    else
                    {
                        
                        self.collectionView.isHidden = true
                        
                    }
                    
                    self.collectionView.reloadData()
                    
                    
                }
                
            })
        }
    }
    /// searchPost : for posting search data
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: getting post data in _succeeded and _msg
    func searchPost(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose")!, forHTTPHeaderField: "lang_code")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJSON = json {
                    //NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        print("Succes: \(success)")
                        
                        if success == 200{
                            
                            let myBoard: NSArray = parseJSON["mylibrary"] as? NSArray ?? NSArray()
                            
                            for index:Int in 0  ..< myBoard.count {
                                
                                let json = myBoard[index] as! NSDictionary
                                
                                var name: String
                                var id:String!
                                var poster:String
                                var perm:String
                                var is_pp:Bool = false
                                var is_ad:Bool = false
                                var censor_rating: String
                                let is_media_published = json["is_media_published"] as? Int ?? 1
                                
                                if let namecheck = json["name"] as? String
                                {
                                    name = namecheck
                                }
                                else
                                {
                                    name = ""
                                }
                                print(name)
                                var muvi_uniq_id:String!
                                
                                if let muvi_uniq_i = json["muvi_uniq_id"] as? String
                                {
                                    print("abcdlucky:\(muvi_uniq_i)")
                                    muvi_uniq_id = muvi_uniq_i
                                }
                                else
                                {
                                    muvi_uniq_id = ""
                                }
                                
                                var movie_stream_uniq_id:String
                                
                                if let movie_stream_uniq_i = json["movie_stream_uniq_id"] as? String
                                {
                                    movie_stream_uniq_id = movie_stream_uniq_i
                                }
                                else
                                {
                                    movie_stream_uniq_id = ""
                                }
                                
                                if let idCheck = json["movie_id"] as? String
                                {
                                    id = idCheck
                                }
                                else
                                {
                                    id = ""
                                }
                                if let censor = json["censor_rating"] as? String
                                {
                                    censor_rating = censor
                                }
                                else
                                {
                                    censor_rating = ""
                                }
                                if let posterCheck = json["poster_url"] as? String
                                {
                                    poster = posterCheck
                                }
                                else
                                {
                                    poster = ""
                                }
                                var story:String
                                if let stor = json["story"] as? String
                                {
                                    story = stor
                                }
                                else
                                {
                                    story = ""
                                }
                                
                                if let permCheck = json["permalink"] as? String
                                {
                                    perm = permCheck
                                }
                                else
                                {
                                    perm = ""
                                }
                                
                                var embeddedUrl:String
                                if let embeddedUr = json["embeddedUrl"] as? String
                                {
                                    embeddedUrl = embeddedUr
                                }
                                else
                                {
                                    embeddedUrl = ""
                                }
                                var movie_id:String!
                                if let movie_i = json["movie_id"] as? String
                                {
                                    movie_id = movie_i
                                }
                                var movie_stream_id:String!
                                if let movie_stream_i = json["movie_stream_id"] as? String
                                {
                                    movie_stream_id = movie_stream_i
                                }
                                var ppv_plan_id:String!
                                if let ppv_plan_i = json["ppv_plan_id"] as? String
                                {
                                    ppv_plan_id = ppv_plan_i
                                }
                                var full_movie:String
                                if let full_movi = json["full_movie"] as? String
                                {
                                    full_movie = full_movi
                                }
                                else
                                {
                                    full_movie = ""
                                }
                                var genre:String
                                
                                if let directo = json["genre"] as? String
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
                                var release_date:String
                                if let release_dat = json["release_date"] as? String
                                {
                                    release_date = release_dat
                                }
                                else
                                    
                                {
                                    release_date = ""
                                }
                                var content_types_id:String!
                                if let content_types_i = json["content_types_id"] as? String
                                {
                                    content_types_id = content_types_i
                                }
                                var is_converted:String
                                if let is_converte = json["is_converted"] as? String
                                {
                                    is_converted = is_converte
                                }
                                else{
                                    is_converted = ""
                                }
                                
                                if let is_ppv = json["is_ppv"] as? Int
                                {
                                    if is_ppv == 1
                                    {
                                        is_pp = true
                                    }
                                    else
                                    {
                                        is_pp = false
                                    }
                                }
                                if let is_adv = json["is_advance"] as? Int
                                {
                                    if is_adv == 1
                                    {
                                        is_ad = true
                                    }
                                    else
                                    {
                                        is_ad = false
                                    }
                                }
                                
                                
                                var video_duration:String
                                if let video_duratio = json["video_duration"] as? String
                                {
                                    video_duration = video_duratio
                                }
                                else{
                                    video_duration = ""
                                }
                                var is_episode:String
                                if let is_episod = json["is_episode"] as? String
                                {
                                    is_episode = is_episod
                                }
                                else
                                {
                                    is_episode = "0"
                                }
                                var season:String
                                if let seas = json["season_id"] as? String
                                {
                                    season = seas
                                }
                                else
                                {
                                    season = ""
                                }
                                let seasonlistArray = json["seasonlist"] as? [String] ?? []
                                
                                
                                let movie:LibModel = LibModel(movie_stream_uniq_id: movie_stream_uniq_id, movie_id: movie_id ?? "", movie_stream_id: movie_stream_id ?? "", muvi_uniq_id: muvi_uniq_id, permalink: perm, ppv_plan_id: ppv_plan_id ?? "", name: name, full_movie: full_movie, story: story, genre: genre, release_date: release_date, content_types_id: content_types_id, is_converted: is_converted, poster_url: poster, is_ppv: is_pp,is_adv: is_ad, video_duration: video_duration, is_episode: is_episode, embeddedUrl: embeddedUrl,season : season, censor_rating: censor_rating,seasonlistArray: seasonlistArray,is_media_published: is_media_published)
                                
                              //  let libraryData = WatchHistoryViewModel(watchHistoryModel: movie)
                              //  self.titles.append(libraryData)
                                
                            }
                            postCompleted(true, "Data Received")
                            
                        }
                        else{
                            
                            postCompleted(false, "Authentication Failure")
                            
                        }
                        
                        
                        postCompleted(true, "Data Received")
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
    
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int
    {
        return self.titles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell
    {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ViewAllControllerCell", for: indexPath) as! ViewAllControllerCell
        
        cell.watchHistoryModel = self.titles[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        self.activityIndicator.stopAnimating()
        
    }
    
    //////
    
    //for potrait view
    override func viewWillAppear(_ animated: Bool) {
        self.appD.allowRotate = false
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        GCKCastContext.sharedInstance().sessionManager.add(self)
        
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(LibraryViewController.update), userInfo: nil, repeats: true);
        
        
        if self.appD.isReadyToCast == true && self.appD.playedInChromecast {
            self.subView.isHidden = true
            self.audioMiniheit.constant = 0
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            
            miniMediaViewController = context.createMiniMediaControlsViewController()
            self.addChild(miniMediaViewController)
            self.appD.activeCasting ? self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal) : self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
            self.heightconst.constant = 140
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(LibraryViewController.update), userInfo: nil, repeats: true);
            
        }
            
        else {
            
            self.Castview.isHidden = true
            if AudioPlayerManager.shared.isPlaying() {
                
                self.subView.isHidden = false
                self.audioMiniheit.constant = 60
                self.heightconst.constant = 62
                let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
                
                initialViewcontroller.posterUrl = self.posterUrl
                initialViewcontroller.name = self.name
                initialViewcontroller.genre = self.appD.genre
                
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
                self.heightconst.constant = 0
            }
        }
        
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation") // editated by suraj
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
    }
    
    
    
    
    /// refreshView : after refresh
    func refreshView()
    {
        
        if Reachability.isConnectedToNetwork() == true {
            
            if(self.titles.count < itemCount)
            {
                if(self.titles.count == 0)
                {
                    offsetNumber = 1
                }
                else
                {
                    self.offsetNumber = self.offsetNumber + 1
                    
                }
                
                //UIApplication.shared.beginIgnoringInteractionEvents()
                print("offsetnumber")
                print(self.titles.count)
                print(self.offsetNumber)
                self.callForSearchContent(_offset: String(self.offsetNumber), _limit: self.limit)
                
            }
            else{
                
            }
        }
        else{
            var no_internet_connection = "No Internet Connection."
            var alert = "Alert"
            
            if let con = UserDefaults.standard.string(forKey: "no_internet_connection")
            {
                no_internet_connection = con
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
            let alertController = UIAlertController(title: alert, message: no_internet_connection, preferredStyle: .alert)
            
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
    }
    /// castChannelDidDisconnect : while disconnecting from cast
    ///
    /// - Parameter channel: GCKGenericChannel
    func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
        print("Disconnected Channel")
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        self.remoteClient = nil
        
        self.heightconst.constant = 0
        self.Castview.isHidden = true
        
        self.miniMediaViewController = nil
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath)
    {
        if self.titles.count <= 0 {
            return
        }
        self.selectedTabIndex = indexPath.item
        if self.titles[indexPath.row].content_types_id == "3"
        {
            if (self.titles[indexPath.row].is_episode) == "0"
            {
                if (self.titles[indexPath.row].season) != "0"{
                    
                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                    
                    let destination = storyBoard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
                    
                    
                    destination?.permalink = self.titles[indexPath.row].permalink
                    destination?.permalinkForFollow = self.titles[indexPath.row].permalink ?? ""
                    destination?.name = self.titles[indexPath.row].name ?? ""
                    destination?.genre = self.titles[indexPath.row].genre
                    destination?.story = self.titles[indexPath.row].story
                    destination?.videoDurations = self.titles[indexPath.row].video_duration
                    destination?.libComming = "yes"
                    
                    
                    let navigationController = ActionBarNavController(rootViewController: destination!)
                    navigationController.modalPresentationStyle = .fullScreen
                    present(navigationController, animated: false, completion: nil)
                    
                }
                else{
                    
                    print("episodes child part without season")
                    print("going to episode details page")
                    print("(self.titles[indexPath.row].is_episode) == 0")
                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                    
                    let destination = storyBoard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as? EpisodeDetailsSingle
                    
                    
                    destination?.permalink = self.titles[indexPath.row].permalink
                    destination?.permalinkForFollow = self.titles[indexPath.row].permalink ?? ""
                    destination?.name = self.titles[indexPath.row].name ?? ""
                    destination?.genre = self.titles[indexPath.row].genre
                    destination?.story = self.titles[indexPath.row].story
                    destination?.videoDurations = self.titles[indexPath.row].video_duration
                    destination?.libComming = "yes"
                    
                    
                    let navigationController = ActionBarNavController(rootViewController: destination!)
                    navigationController.modalPresentationStyle = .fullScreen
                    present(navigationController, animated: false, completion: nil)
                }
                
            }
            else
            {
                
                print("coming to direct player")
                // play here
                let defaults = UserDefaults.standard
                if defaults.string(forKey: "Keylogin") != nil
                {
                    
                    
                    if self.appD.isReadyToCast == true{
                        self.poster = self.titles[indexPath.row].poster_url ?? ""
                        self.video_duration = self.titles[indexPath.row].video_duration
                        self.name = self.titles[indexPath.row].name!
                        self.story = self.titles[indexPath.row].story
                        self.chromeSeason = "S" + self.titles[indexPath.row].season!
                        self.getVideoDetails(self.titles[indexPath.row].muvi_uniq_id ?? "", self.titles[indexPath.row].movie_stream_uniq_id ?? "")
                    }
                    else if self.titles[indexPath.row].is_media_published == 0{
                        self.showAlertForLaterPublish()
                    }
                        
                    else{
                        
                        self.name = self.titles[indexPath.row].name ?? ""
                        self.getVideoDetails(self.titles[indexPath.row].muvi_uniq_id ?? "", self.titles[indexPath.row].movie_stream_uniq_id ?? "")
                        
                    }
                    
                }
                else
                {
                    print("enter ino login part")
                    
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "SignInViewController") as! SignInViewController
                    
                    vc.movie_stream_Id = self.titles[indexPath.row].movie_stream_uniq_id
                    vc.muvi_uniq_id = self.titles[indexPath.row].muvi_uniq_id
                    vc.poster = self.titles[indexPath.row].poster_url
                    
                    vc.duration = self.titles[indexPath.row].video_duration
                    vc.name = self.titles[indexPath.row].name
                    vc.genre = self.titles[indexPath.row].genre
                    vc.date = self.titles[indexPath.row].release_date
                    vc.story = self.titles[indexPath.row].story
                    vc.content_types_id = "3"
                    vc.censorRationg = ""
                    vc.mainPageComing = "no"
                    vc.libComming = "yes"
                    vc.season_id = self.titles[indexPath.row].season
                    // vc.isPPV = self.titles[indexPath.row].isPPV
                    vc.isPPV = false
                    
                    let navbar = UINavigationController(rootViewController: vc)
                    navbar.modalPresentationStyle = .fullScreen
                    self.present(navbar, animated: false, completion: nil)
                }
            }
        }else if self.titles[indexPath.row].content_types_id == "5" || self.titles[indexPath.row].content_types_id == "6"{
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            
            destination.permalink = self.titles[indexPath.row].permalink ?? ""
            destination.content_types_id = self.titles[indexPath.row].content_types_id ?? ""
            
            destination.posterurl = self.titles[indexPath.row].poster_url ?? ""
            
            destination.episodePosterUrl = ""//arr[indexPath.row].poster_url
            
            destination.name = self.titles[indexPath.row].name ?? ""
            // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
            
            let navBar = ActionBarNavController(rootViewController: destination)
            navBar.modalPresentationStyle = .fullScreen
            self.present(navBar, animated: false, completion: nil)
        }
        else
        {
            print("details page coming signle part")
            
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            
            let permalink = self.titles[indexPath.row].permalink
            
            let story = self.titles[indexPath.row].story!
            
            print(self.titles[indexPath.row].name as Any)
            
            destination.name = self.titles[indexPath.row].name!
            destination.story = story
            destination.permalink = permalink ?? ""
            destination.searchComeing = "lib"
            
            destination.content_types_id = self.titles[indexPath.row].content_types_id!
            
            
            
            let navigationController = ActionBarNavController(rootViewController: destination)
            navigationController.modalPresentationStyle = .fullScreen
            present(navigationController, animated: false, completion: nil)
            
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 3, left: 0, bottom: 3, right: 0)
    }
    
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 3
    }
    
    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        
        return 5
    }
    @objc func showAlertForLaterPublish(){
        
        
        var video_not_published = "Video Not published yet!"
        
        var ok = "OK"
        if let con = UserDefaults.standard.string(forKey:"video_not_published")
        {
            video_not_published = con
        }
        
        if let con = UserDefaults.standard.string(forKey:"btn_ok")
        {
            ok = con
        }
        
        let alertController = UIAlertController(title: "Alert", message: video_not_published, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: ok, style:.cancel) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            
        }
        
        
        // Add the actions
        alertController.addAction(okAction)
        
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    
    var videoData: MuviPlayerModel?
    var licenseUrl:String = ""
    var played_length:String = ""
    var playTraier:String = ""
    var movieUrls:String!
    var movieUrl = ""
    var isResume:Bool = false
    var content_type:String = ""
    var isLiveStreamContent:Bool = false
    
    /// This function is used to get the details of a Particular Video Content.
    ///
    /// - Parameters:
    ///   - muvi_uniq_id: It identifies the uniq id for the video.
    ///   - movie_stream_uniq_id: It identifies the stream uniq id for the video.
    
    func getVideoDetails(_ muvi_uniq_id:String, _ movie_stream_uniq_id: String)
    {
        if self.isInternetAvailable{
            
            self.activityIndicator.startAnimating()
            
            let inputParameters = ["authToken": self.appD.authToken,
                                   "content_uniq_id": muvi_uniq_id,
                                   "stream_uniq_id": movie_stream_uniq_id,
                                   "internet_speed": UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0",
                                   "lang_code": (self.appD.lang) ?? "en"]
            
            self.objectC.getVideoDetailsWebService(inputParameters, url: appD.appBaseUrl + "getVideoDetails") { (succeeded, message, data) in
                DispatchQueue.main.async(execute: { () -> Void in
                    // Show the alert\
                    self.activityIndicator.stopAnimating()
                    if(!succeeded){
                        
                        if let con = UserDefaults.standard.string(forKey: "error_data_fetching")
                        {
                            self.view.makeToast(message: con, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            
                        }else{
                            self.view.makeToast(message: "Error in data fetching. Please try again.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
                    } else {
                        MuviPIPVideoPlayer.shared.destroy()
                        AudioPlayerManager.shared.pause()
                        //Close video player before audio player plays
                        if self.appD.pictureInPictureController != nil {
                            if self.appD.pictureInPictureController.isPictureInPictureActive {
                                self.appD.stopPIP = true
                                self.appD.pictureInPictureController.stopPictureInPicture()
                            }
                        }
                        self.videoData = data
                        self.appD.currentSubtitleModel = data.subtitleData!
                        self.videourl_for_chromecast = data.videoUrl ?? ""
                        self.chromecast_licenseUrl = data.chromecastLicenseUrl ?? ""
                        self.appD.chromeCast_title = self.name
                        self.licenseUrl = data.licenseUrl!
                        if UserDefaults.standard.string(forKey: "resume_watch_status") == "1"{
                            
                            self.played_length = (self.videoData?.played_length)!
                            self.isResume = true
                        }else{
                            self.played_length = "0"
                            self.isResume = false
                        }
                        
                        self.movieUrls = (self.videoData?.videoUrl)!
                        
                        self.played_length = (self.videoData?.played_length)!
                        
                        if self.videoData?.thirdparty_url != "" {
                            
                            if (self.videoData?.thirdparty_url!.hasPrefix("https://www.youtube.com"))!{
                                
                                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                                let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
                                let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                                destination.thirdparty_url = self.videoData?.thirdparty_url
                                navCon.modalPresentationStyle = .fullScreen
                                self.present(navCon, animated: true, completion: nil)
                                
                            }
                            else if (self.videoData?.thirdparty_url?.hasPrefix("http://player"))!{
                                
                                let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                                let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer
                                
                                vc.titleNav = "HTML Player"
                                vc.movieUrl = self.videoData?.thirdparty_url
                                
                                let navigationController = UINavigationController(rootViewController: vc)
                                navigationController.modalPresentationStyle = .fullScreen
                                self.present(navigationController, animated: true, completion: nil)
                                
                            }else{
                                if let con = UserDefaults.standard.string(forKey:"play_all_thirdparty_video_msg")
                                {
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: con)
                                    
                                }else{
                                    
                                    self.alertUtility.showAlertDefault(vc: self, message: "This video can't be played")
                                }
                            }
                        }
                        else {
                            let playerData = data
                            playerData.parentContentName = self.name
                            playerData.childContentName = self.name
                            playerData.duration = self.video_duration
                            playerData.contentStory = self.story ?? ""
                            self.playVideo(with: data)
                        }
                        
                    }
                    
                })
                
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
    }
    
    func playVideo(with data: MuviPlayerModel, isTrailer: Bool = false) {
        
        if self.appD.isReadyToCast == false || GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.disconnected {
            let playerViewController = MuviPlayerViewController.shared
            playerViewController.muviPlayerData = data
            playerViewController.isComingFromOffline = false
            playerViewController.modalPresentationStyle = .fullScreen
            
            DispatchQueue.main.async {
                self.present(playerViewController, animated: true) {
                    playerViewController.initializePlayer()
                }
            }
            
        }
        else{
            self.appD.chromeCast_title = self.dataAarray[0].name ?? ""
            self.streamToDevice(data.videoUrl!, isTrailer: isTrailer)
        }
        
    }
    
    
    /// streamToDevice : This functionis used to cast the Video on ChromeCast.
    ///
    /// - Parameters:
    ///   - urlss: It represents the Video Url or Trailer Url
    ///   - isTrailer: It represents the type of the Url whether is is a Video Url or Trailer Url.
    func streamToDevice(_ urlss:String, isTrailer:Bool) {
        UserDefaults.standard.set(1,forKey: "indexvalue")
        print("Urls:- \(urlss)")
        print(isTrailer)
        
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(EpisodeDetailsSingle.update), userInfo: nil, repeats: true);
        
        
        
        
        var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
        
        
        
        //if self.content_types_id == "3"{
        
        // if self.remoteClient == nil{
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        let metadata = GCKMediaMetadata()
        if isTrailer == true{
            print("isTrailer true")
            self.content_type = "2"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle = self.name + " - Trailer"
                //chromeCastUtility?.castTitle = self.name ?? "" + " - Trailer"
                metadata.setString(self.name + " - Trailer", forKey: kGCKMetadataKeyTitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.titles[0].name ?? "" + " - Trailer"
                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
            }
        }
        else{
            print("isTrailer false")
            self.content_type = "1"
            if self.content_types_id == "3"
            {
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
                metadata.setString(self.name, forKey: kGCKMetadataKeyTitle)
            }
            else{
                ChromeCastUtility.shared.chromeCastUtilityData?.castTitle  = self.name
                metadata.setString(self.name , forKey: kGCKMetadataKeyTitle)
            }
            
        }
        print("metadata above part")
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = self.chromeSeason
            metadata.setString(self.story ?? "",
                               forKey:kGCKMetadataKeySubtitle)
        }
        else{
            ChromeCastUtility.shared.chromeCastUtilityData?.castSeason  = self.chromeSeason
            metadata.setString(self.story ?? "",
                               forKey:kGCKMetadataKeySubtitle)
        }
        var url:NSURL!
        if self.content_types_id == "3"
        {
            ChromeCastUtility.shared.chromeCastUtilityData?.castPoster = self.poster 
            if self.poster != ""{
                print("Print banner Image:- \(self.poster)")
                url = NSURL(string:self.poster)
            }
            
        }else{
            if self.titles[0].poster_url != ""{
                print("Print banner Image:- \(String(describing: self.poster))")
                url = NSURL(string:self.poster)
            }
        }
        metadata.addImage(GCKImage(url: url! as URL, width: 280, height: 160))
        if isTrailer == true{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.video_duration ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }else{
            self.castData = ChromcastOutputModel(castTitle: self.name , castSeason: self.chromeSeason, castPoster: self.poster ,castDuration : self.video_duration ?? "")
            ChromeCastUtility.shared.setValue(chromeCastUtilityData: self.castData!)
        }
        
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
                
            //    tracks.append(contentsOf: [captionsTrack])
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
            jsonObject.setValue(self.videoData?.chromecastLicenseUrl, forKey: "licenseUrl")
            jsonObject.setValue(self.appD.authToken, forKey: "authToken")
            jsonObject.setValue(UserDefaults.standard.string(forKey:  "id"), forKey: "user_id")
            jsonObject.setValue(UserDefaults.standard.string(forKey: "ip"), forKey: "ip_address")
            jsonObject.setValue(self.muvi_uniq_id.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "movie_id")
            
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
            if self.searchComeing == "yes"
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
            else{
                jsonObject.setValue(self.titles[0].name, forKey: "description")
            }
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
            jsonObject.setValue(appD.appDomainName, forKey: "domain_name")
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
        if self.isResume {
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
        //code for resume casting
        
        
        let context : GCKCastContext = GCKCastContext.sharedInstance()
        
        if self.searchComeing == "lib"
        {
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            self.Castview.isHidden = false
            
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text =  self.chromeSeason
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
        }
        else if self.searchComeing == "no"
        {
            //code for expand the mini view [ChromeCast]
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            self.Castview.isHidden = false
            // tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text = self.chromeSeason
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            //self.view.addSubview(self.miniMediaViewController.view)
        }
        else{
            
            // tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 150))
            self.Castview.isHidden = false
            self.Castview.castTitle.text = self.name
            self.Castview.castSeason.text = self.chromeSeason
            
            self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal)
            if Controller.SubtitleModel.count > 1 {
                
                self.Castview.castSubTitlebtn.isHidden = false
                self.Castview.castSubTitlebtn.backgroundColor = .clear
                
            }else{
                self.Castview.castSubTitlebtn.isHidden = true
            }
            
            self.Castview.castPoster.kf.setImage(with: URL(string: self.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                self.Castview.castPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                self.Castview.castPoster.contentMode = .scaleToFill
            }
            
            let expand = context.defaultExpandedMediaControlsViewController
            expand.editButtonItem.title = "Done"
            
            expand.setButtonType(GCKUIMediaButtonType.none, at: 0)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 1)
            expand.setButtonType(GCKUIMediaButtonType.none, at: 2)
            
        }
        print("enter into remote part")
        
        //}
        
        print("doen not enter into remote part")
        
    }

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        
        var width:CGFloat! //var width = CGFloat(200.0)
        var height:CGFloat! //var height = CGFloat(200.0)
        
        if (self.titles[0].poster_url!.contains("/no-image."))  {
            let cellSize = self.getCollectionViewCellSize(imageUrl: "https://api.muvi.com/themes/mobplay/images/No-Image-Vertical.png")
            width = cellSize.width
            height = cellSize.height
            
        }
        else{
            width = self.imageSizeWidth
            height = self.imageSizeHeight
        }
        return CGSize(width: width, height: height);
        
        
    }
    
    
}

extension LibraryViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.activityIndicator.startAnimating()
            self.callForSearchContent(_offset: String(self.offsetNumber), _limit: self.limit)
        }
        else
        {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
