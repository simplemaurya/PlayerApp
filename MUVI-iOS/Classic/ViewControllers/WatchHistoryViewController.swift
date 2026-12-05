//
//  WatchHistoryViewController.swift
//  MUVI-iOS
//
//  Created by Nikhil air on 3/6/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK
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

class WatchHistoryViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,ActionBarNavControllerDelegate,customLayoutDelegate,GCKSessionManagerListener,GCKGenericChannelDelegate{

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
        
        
    }
    
    
    @IBOutlet weak var labelWatchHistory: UILabel!
    @IBOutlet weak var buttonClearWatchHistory: UIButton!
    
    @IBOutlet weak var labelNoContent: UILabel!
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var heightconst: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var button2: UIBarButtonItem!
    var button3: UIBarButtonItem!
    var button4: UIBarButtonItem!
    var reuseIdentifier = "Cell"
    var offsetNumber = 1;
    var limitNo = 10
    var mainArray = [NSArray]()
    var objectC = Controller()
    var miniview_dismiss = false
    var searchBar:UISearchBar = UISearchBar()
    var isSearchOn = false;
    var titles = [WatchHistoryViewModel]()
    var contentListArray: [Content] = [Content]()
    var activityIndicator :NVActivityIndicatorView!
    var content_types_id:String!
    var permalink: String! 
    var count:Int = 1
    var call:String!
    var titleName:String!
    var willStopLoading: Bool = false
    var geneList: String = ""
    var orderlist: String = "lastupload"
    
    var navController:ActionBarNavController!
    var tapBGGesture: UITapGestureRecognizer!
    var menuShow: Bool = false
    var langChoose:String!
    //var titles:[SearchModel] = [SearchModel]()
    
    var sortedBy:Int = 0
    var movieID: String!
    var movieName: String!
    var posterImage:String!
    var movieGenre:String!
    var permaLink:String!
    var desc:String!
    var displayName:String!
    var videoURL:String!
    var is_Episode:Bool!
    var isSorting:Bool = false
    var country:String!
    var taskID:Int!
    var connection:NSURLConnection!
    var length:Int!
    var startTime:Date!
    var internetSpeed:Double!
    var ip:String!
    var selectedTabIndex = 0;
    var index:Int = 0
    var embedUrl:String!
    var limit:String! = "10"
    var story:String!
    var is_episode:String!
    var muvi_uniq_id:String!
    var movie_stream_uniq_id:String!
    var is_advance:Int!
    var is_ppv:Int!
    var thirdparty_url:String!
    var itemCount:Int!
    var video_duration:String!
    var release_date:String!
    //AOD miniview
   // var subView = UIView()
    
    //google cast
    @IBOutlet weak var subView: UIView!
    
    @IBOutlet weak var audioMiniheit: NSLayoutConstraint!
    @IBOutlet weak var miniView: UIView!
    var timer:Timer!
    @IBOutlet weak var heightconstraint: NSLayoutConstraint!
    var miniMediaViewController:GCKUIMiniMediaControlsViewController!
    var remoteClient:GCKRemoteMediaClient!
    var mediaData:String!
//    var googleCastButto:GCKUICastButton!
    //private var deviceScanner: GCKDeviceScanner
    var mediaInformation: GCKMediaInformation?
    var castToSwitchButton:UIButton!
    //added by sujit for chromecast
    var chromecastTimer : Timer!
    var active_track_index:String = "0"
    var tracks:[GCKMediaTrack] = [GCKMediaTrack]()
    //variable for flagvalue of chromecast playpause button
    var activeCasting = false
    //outlet for subtitle view
    var controler = Muvi6ApiController()
    
    @IBOutlet weak var Castview: ChromeCastView!
    
    /// It is used for no internet connection
    var noInternetView : NoInternetConnectionView!
    
    /// It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    /// sutltbutnclick: function for number of Notification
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
    @IBOutlet weak var heightconsubtlt: NSLayoutConstraint!
    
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
    
    
    
    
    
    
    override var prefersStatusBarHidden : Bool {
        return false
    }
    
    var columncount: Int = 0
    var miniInteriorSpacing: Int = 0
    
    /// sessionManager: func for ending the Session
    /// - Parameter _sessionManager: GCKSessionManager
    /// - Parameter didEnd session: GCKSession
     /// - Parameter withError error: Error
    /// - Returns: Void
    func sessionManager(_ sessionManager: GCKSessionManager, didEnd session: GCKSession, withError error: Error?) {
        
        print("session end here")
        guard error == nil else { return }
        if self.miniMediaViewController != nil{
            self.miniMediaViewController.view.removeFromSuperview()
        }
        self.heightconst.constant = 0
        self.remoteClient = nil
        self.Castview.isHidden = true
        
        self.miniMediaViewController = nil
        self.view.setNeedsLayout()
        self.appD.isReadyToCast = false
        self.appD.playedInChromecast = false
        UserDefaults.standard.set(1,forKey: "indexvalue")
        sessionManager.remove(self)
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
    }
    //MARK: - GCKGenericChannel Delegates
    func castChannelDidConnect(_ channel: GCKGenericChannel) {
        
        print("Connected Channel")
         GCKCastContext.sharedInstance().sessionManager.add(self)
        let jsonObject: NSMutableDictionary = NSMutableDictionary()
        // jsonObject.setValue("https://d2gx0xinochgze.cloudfront.net/405/public/splashimage/bibhu_exact_size_1535435194.jpeg", forKey: "splash_image")
        jsonObject.setValue(UserDefaults.standard.string(forKey: "chromecast_splash_image_url"), forKey: "splash_image")
        //jsonObject.setValue("", forKey: "splash_image")
        //jsonObject.setValue("https://video.edocent.com/cast/assets/bibhu.jpg", forKey: "splash_image")
        
        
        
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
    /// sessionManager: func for Starting the Session
    /// - Parameter _sessionManager: GCKSessionManager
    /// - Parameter didStart session: GCKSession
    /// - Returns: Void
    func sessionManager(_ sessionManager: GCKSessionManager, didStart session: GCKCastSession) {
        
        print("Session bgjhfghfhg")
        
        self.appD.isReadyToCast = true
      
        NotificationCenter.default.addObserver(self, selector: #selector(WatchHistoryViewController.subtitleoffFun(_:)), name: NSNotification.Name(rawValue: "subtitleOFF"), object: nil)
          chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(WatchHistoryViewController.update), userInfo: nil, repeats: true);
        let chk:GCKGenericChannel = GCKGenericChannel(namespace: "urn:x-cast:muvi.mcrt.final")
        chk.delegate = self
        session.add(chk)
       
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
        
    }
    var subtitleIndex:Int = 1
    
    /// subtitleoffFun: func for Subtitle Off
    /// - Parameter _ noti: NSNotification
    /// - Returns: Void
    @objc func subtitleoffFun(_ noti:NSNotification) {
        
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
    //Function for converting Timeinterval to String
    //Created by Sujit
    // Returns time
    func stringFromTime(interval: TimeInterval) -> String {
        let ms = Int(interval.truncatingRemainder(dividingBy: 1) * 1000)
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second]
        return formatter.string(from: interval)! + ".\(ms)"
    }
    /// update: func for Updation
    /// - Returns: Void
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
                print("StatusMedia:- Playing-Watch")
                self.appD.playedInChromecast = true
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.buffering{
                print("StatusMedia:- Buffering-Watch")
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.idle{
                print("StatusMedia:- Idle-Watch")
                if self.miniMediaViewController != nil{
                    self.miniMediaViewController.view.removeFromSuperview()
                }
                self.remoteClient = nil
                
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
                print("StatusMedia:- unknwon-Watch")
                self.Castview.isHidden = true
                
                self.appD.playedInChromecast = false
            }
            else if self.remoteClient.mediaStatus?.playerState == GCKMediaPlayerState.loading{
                print("StatusMedia:- laoding-Watch")
            }
            else{
                self.appD.playedInChromecast = false
                print("StatusMedia:- paused-Watch")
            }
          //  print("StatusMedia:-\(String(describing: self.remoteClient.mediaStatus))")
            
            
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
        super.viewDidLoad()
        
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        self.navigationItem.accessibilityLabel = "page_title_watch_history"

        self.buttonClearWatchHistory.isHidden = true
        
        self.Castview.isHidden = true
        self.Castview.castPlaybtn.addTarget(self, action: #selector(chromeCastPlaybtnClicked),for: UIControl.Event.touchUpInside)
        self.Castview.castSubTitlebtn.addTarget(self, action: #selector(subTitlebtnClicked), for: UIControl.Event.touchUpInside)
        self.Castview.castExpandedbtn.addTarget(self, action: #selector(expandedBtnClicked), for: UIControl.Event.touchUpInside)
        
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        print("ViewAllController")
        
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        
        if let con = UserDefaults.standard.string(forKey: "watch_history")
        {
            self.title = con
        }else{
            self.title = "Watch History"
        }
        self.navigationItem.title = self.title
        
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        
        self.view.addSubview(activityIndicator)
        //AOD Code
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
        
        
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
         GCKCastContext.sharedInstance().sessionManager.add(self)
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(WatchHistoryViewController.dissmiss(_:)))
        
        //added by dipya for tags
        button2.accessibilityIdentifier = "back_icon"
        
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
        
//        navigationItem.leftItemsSupplementBackButton = true
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace
            , target: nil, action: nil)
        let button5 = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(WatchHistoryViewController.searchOption(_:)))
        
        //added by dipya for tags
        button5.accessibilityIdentifier = "search"
        //CMS enabled by Dipya
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "isChromecastEnable") == "0"{
            
            navigationItem.setRightBarButtonItems([button5], animated: false)
        }
        else
        {
            navigationItem.setRightBarButtonItems([button5,spaceButton], animated: false)
        }
        
        
        
        
        NotificationCenter.default.addObserver(self, selector: Selector(("refreshList")), name: NSNotification.Name(rawValue: "indexPathRecieved"), object: nil)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.collectionView.backgroundColor = UIColor.clear

       
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            
            self.showWatchHistory(_offset: String(self.offsetNumber), _limit: self.limit)
        }
        else
        {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        
        
        

        self.labelNoContent.isHidden = false
        
        self.labelNoContent.text = UserDefaults.standard.string(forKey: "no_content") ?? "No Content to display."
        self.labelNoContent.textColor = UIColor.textColor()
        self.labelNoContent.font = UIFont.genereLabel()
        self.labelNoContent.backgroundColor = UIColor.clear
        self.labelNoContent.isHidden = true
        
        self.buttonClearWatchHistory.setTitle(UserDefaults.standard.string(forKey: "clear_history") ?? "Clear Watch_history", for: .normal)
        self.buttonClearWatchHistory.backgroundColor = UIColor.buttonColor()
        self.buttonClearWatchHistory.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        self.buttonClearWatchHistory.titleLabel?.font = UIFont.btnViewAll()
        self.buttonClearWatchHistory.layer.borderWidth = 2.0
        self.buttonClearWatchHistory.layer.cornerRadius = self.appD.cornerRadius
        self.buttonClearWatchHistory.clipsToBounds = true
        self.buttonClearWatchHistory.layer.borderColor = UIColor.clearHistoryBorder().cgColor
        self.buttonClearWatchHistory.addTarget(self, action: #selector(self.clearWatchHistory), for: .touchUpInside)
        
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
//         navBar.modalPresentationStyle = .fullScreen
//        self.present(navBar, animated: false, completion: nil)
        
    }
    
    
    /// clearWatchHistory: func for Clearing watchHistory
    /// - Returns: Void
    @objc func clearWatchHistory()
    {
        let user_id = UserDefaults.standard.string(forKey: "id") ?? ""
        self.activityIndicator.startAnimating()
        self.objectC.clearWatchHistoryWebService(params: ["authToken": (self.appD.authToken), "user_id": user_id], url: (self.appD.appBaseUrl + "clearWatchHistory")) {
            (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                
                self.activityIndicator.stopAnimating()
                if(!succeeded)
                {
                    self.collectionView.reloadData()
                }
                else
                {
                    self.buttonClearWatchHistory.isHidden = true
                    self.collectionView.reloadData()
                    self.collectionView.isHidden = true
                    self.labelNoContent.isHidden = false
                    
                    let alert = UIAlertController(title: UserDefaults.standard.string(forKey: "alert") ?? "Alert!", message: msg, preferredStyle: .alert)
                    
                    alert.addAction(UIAlertAction(title: UserDefaults.standard.string(forKey: "btn_ok"), style: .default, handler: nil))
                    
                    self.present(alert, animated: true)
                    
                }
                
            })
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
    
    
    /// showWatchHistory: func for SearchContent Search
    /// - Parameter _offset: String
    /// - Parameter  _limit: Error
    /// - Returns: Void
    func showWatchHistory(_offset:String, _limit:String) {
                
        if self.isInternetAvailable{
            
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            self.activityIndicator.startAnimating()
            //=========
            ApiGateway.shared.getMediaPlayedHistory() { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        self.activityIndicator.stopAnimating()
                        if (output.mediaPlayedHistory?.pageInfo?.totalCount) ?? 0 > 0{
                            let watchHistoryData = output.mediaPlayedHistory?.contentList?.map({ return
                                WatchHistoryViewModel(watchHistoryModel: $0)
                            })
                            self.titles = watchHistoryData ?? [WatchHistoryViewModel]()
                            if(self.titles.count > 0 ){
                                self.buttonClearWatchHistory.isHidden = true
                                let cellSize = self.getCollectionViewCellSize(imageUrl: self.titles[0].poster_url!)
                                self.imageSizeWidth = cellSize.width
                                self.imageSizeHeight = cellSize.height
                                if(self.imageSizeWidth < self.imageSizeHeight){
                                    
                                    self.isPotrait = true
                                }
                                else{
                                    self.isPotrait = false
                                }
                            }
                        }
                        else{
                            self.buttonClearWatchHistory.isHidden = true
                            self.collectionView.isHidden = true
                            self.willStopLoading = true
                        }
                        self.collectionView.reloadData()
                    } else if let error = error {
                        self.collectionView.isHidden = true
                        self.willStopLoading = true
                        var no_content = "No Content to display."
                        var alert = "Alert"
                        if let con = UserDefaults.standard.string(forKey: "no_content"){
                            no_content = con
                        }
                        if let con = UserDefaults.standard.string(forKey: "alert"){
                            alert = con
                        }
                        if let con = UserDefaults.standard.string(forKey: "alert"){
                            alert = con
                        }
                        var btnok:String = "Ok"
                        if let con = UserDefaults.standard.string(forKey:"btn_ok"){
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
                }
            }
            
            //======
           /* self.watchHistory(["authToken": self.appD.authToken, "user_id": id!, "offset": _offset, "limit": _limit], url: self.appD.appBaseUrl + "watchHistory") { (succeeded: Bool, msg: String, _ data :[LibModel]) -> () in
                
                DispatchQueue.main.async(execute: { () -> Void in
                    self.activityIndicator.stopAnimating()
                    //UIApplication.shared.endIgnoringInteractionEvents()
                    
                    
                    if(!succeeded){
                        
                        
                        self.collectionView.isHidden = true
                        self.willStopLoading = true
                        var no_content = "No Content to display."
                        var alert = "Alert"
                        // var error_data_fetching = "Error in data fetching. Please try again."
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
                    else
                    {
                        
                        self.activityIndicator.stopAnimating()
                        if data.count > 0 {
                            let watchHistoryData =  data.map({return WatchHistoryViewModel(watchHistoryModel: $0)})
                           // self.titles.append(contentsOf: watchHistoryData)
                            self.titles = watchHistoryData
                            
                            if(self.titles.count > 0 ){
                                self.buttonClearWatchHistory.isHidden = true
                                let cellSize = self.getCollectionViewCellSize(imageUrl: self.titles[0].poster_url!)
                                self.imageSizeWidth = cellSize.width
                                self.imageSizeHeight = cellSize.height
                                if(self.imageSizeWidth < self.imageSizeHeight){
                                    
                                    self.isPotrait = true
                                }
                                else{
                                    self.isPotrait = false
                                }
                            }
                        }

                        else
                        {
                            self.buttonClearWatchHistory.isHidden = true
                            self.collectionView.isHidden = true
                            self.willStopLoading = true
                        }
                        
                        self.collectionView.reloadData()
                        
                        
                    }
                    
                })
            }*/
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
            self.activityIndicator.stopAnimating()
        }
        
    }
    
    /// watchHistory: func for WatchHistory
    /// - Parameter _ params : Dictionary<String, String>
    /// - Parameter  url: String
    /// - Parameter  postCompleted: Returns Success & Msg
    /// - Returns: Void
    func watchHistory(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data :[LibModel]) -> ()) {
        
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        var _: NSError?
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")

        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")

        request.setValue(UserDefaults.standard.string(forKey: "LangChoose")!, forHTTPHeaderField: "lang_code")
//        request.setValue(params["offset"], forHTTPHeaderField: "offset")
//        request.setValue(params["limit"], forHTTPHeaderField: "limit")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        
//        let jsonParameter: [String: Any] = ["authToken": self.appD.authToken,
//                                           "user_id":params["user_id"] ?? "",
//                                           "lang_code":UserDefaults.standard.string(forKey: "LangChoose") ?? "",
//                                           "country":UserDefaults.standard.string(forKey: "countryRestrictionValue") ?? ""]
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
//        } catch let error {
//
//            print(error.localizedDescription)
//
//        }

        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("Responselibraray: \(String(describing: response))")
            
            guard let data = data else {
                postCompleted(false, "Error", [LibModel]())
                return
            }
            var _: NSError?
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
                if let parseJSON = json {
                   
                    if let success = parseJSON["code"] as? Int {
                        print("Succes: \(success)")
                       // let isEqual = (success == 200)
                        var watchHistoryModel = [LibModel]()
                        if success == 200{
                            
                            let myBoard: NSArray = parseJSON["list"] as! NSArray
                            
                            
                            if myBoard.count > 0{
                                // self.titles.removeAll(keepCapacity: false)
                                for index:Int in 0  ..< myBoard.count {
                                    
                                    let json = myBoard[index] as! NSDictionary
                                    
                                    var name: String
                                    var id:String!
                                    var poster:String
                                    var perm:String
                                    var is_pp:Bool = false
                                    var is_ad:Bool = false
                                    var censor_rating: String
                                    
                                    // NSLog("\(index)")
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
                                    
                                    if let muvi_uniq_i = json["movie_uniq_id"] as? String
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
                                    
                                    if let posterCheck = json["poster"] as? String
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
                                    let seasonlistArray = json["seasonlist"] as? [String] ?? [].sorted(by: <)
                                   
                                    var embeddedUrl:String
                                    if let embeddedUr = json["embeddedUrl"] as? String
                                    {
                                        embeddedUrl = embeddedUr
                                    }
                                    else
                                    {
                                        embeddedUrl = ""
                                    }
                                    
                                    var movie_id:String = ""
                                    if let movie_i = json["movie_id"] as? String
                                    {
                                        movie_id = movie_i
                                    }
                                    
                                    var movie_stream_id:String = ""
                                    if let movie_stream_i = json["movie_stream_id"] as? String
                                    {
                                        movie_stream_id = movie_stream_i
                                    }
                                    
                                    var ppv_plan_id:String = ""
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
                                  
                                    if let directo = json["genres"] as? String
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
                                        if json["is_ppv"] as? Int == 1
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
                                        if json["is_advance"] as? Int == 1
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
                                    
                                    
                                    let movie:LibModel = LibModel(movie_stream_uniq_id: movie_stream_uniq_id, movie_id: movie_id, movie_stream_id: movie_stream_id, muvi_uniq_id: muvi_uniq_id, permalink: perm, ppv_plan_id: ppv_plan_id, name: name, full_movie: full_movie, story: story, genre: genre, release_date: release_date, content_types_id: content_types_id, is_converted: is_converted, poster_url: poster, is_ppv: is_pp,is_adv: is_ad, video_duration: video_duration, is_episode: is_episode, embeddedUrl: embeddedUrl,season : season, censor_rating: censor_rating,seasonlistArray: seasonlistArray,is_media_published: 1)
                                    if seasonlistArray.count == 0 && content_types_id == "3"
                                    {
                                        
                                    }
                                    else{
                                        //self.titles.append(movie)
                                        //let watchHistoryData = WatchHistoryViewModel(watchHistoryModel: movie)
                                       watchHistoryModel.append(movie)
                                    }
                                   
                                }

                                postCompleted(true, "Data Received", watchHistoryModel)
                             
                            }
                            else{
                                NSLog("3")
                                postCompleted(false, "Authentication Failure", [LibModel]())
                              
                            }
                            
                            
                            
                        }
                        else{
                            NSLog("3")
                            postCompleted(false, "Authentication Failure", [LibModel]())
                          
                        }
                        
                        
                        postCompleted(true, "Data Received", watchHistoryModel)
                    }
                    
                    
                    return
                }
                else {
                    // Woa, okay the json object was nil, something went worng. Maybe the server isn't running?
                    postCompleted(false, "Error", [LibModel]())
                }
            }
            catch {
              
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
    
//    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
//        self.activityIndicator.stopAnimating()
//        if(indexPath.row == self.titles.count - 1)
//        {
//            if !willStopLoading//(self.viewAllModels.count < Int(self.itemCount))
//            {
//
//                self.offsetNumber += 1
//                self.activityIndicator.startAnimating()
//                self.showWatchHistory(_offset: String(self.offsetNumber), _limit: self.limit)
//            }
//        }
//
//    }
  
    override func viewWillDisappear(_ animated: Bool) {
        GCKCastContext.sharedInstance().sessionManager.remove(self)
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
    }
    
    /// castChannelDidDisconnect: func for CastDisconnect
    /// - Parameter _ channel : GCKGenericChannel
    /// - Returns: Void
    func castChannelDidDisconnect(_ channel: GCKGenericChannel) {
        print("Disconnected Channel")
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
        if self.chromecastTimer != nil{
            self.chromecastTimer.invalidate()
        }
        UserDefaults.standard.set(1,forKey: "indexvalue")
        
    }
    //for potrait view
    override func viewWillAppear(_ animated: Bool) {
        self.appD.allowRotate = false
        
        self.remoteClient = GCKCastContext.sharedInstance().sessionManager.currentCastSession?.remoteMediaClient
       GCKCastContext.sharedInstance().sessionManager.add(self)
       
        
        
        if chromecastTimer != nil{
            chromecastTimer.invalidate()
        }
        chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(WatchHistoryViewController.update), userInfo: nil, repeats: true);
        //changed by sujit
        
        if self.appD.isReadyToCast == true  &&  self.appD.playedInChromecast
        {
            self.subView.isHidden = true
            self.audioMiniheit.constant = 0
            let context : GCKCastContext = GCKCastContext.sharedInstance()
            miniMediaViewController = context.createMiniMediaControlsViewController()
            
            self.Castview.isHidden = false
            self.heightconst.constant = 140
            self.appD.activeCasting ? self.Castview.castPlaybtn.setImage(UIImage(named:"castpausebtn"), for: .normal) : self.Castview.castPlaybtn.setImage(UIImage(named:"castplaybtn"), for: .normal)
           
            if chromecastTimer != nil{
                chromecastTimer.invalidate()
            }
            chromecastTimer = Timer.scheduledTimer(timeInterval: 0.3, target: self, selector: #selector(WatchHistoryViewController.update), userInfo: nil, repeats: true);
            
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
    
    
    
    /// refreshView: func for Refreshing
    /// - Returns: Void
    func refreshView()
    {
        let id = UserDefaults.standard.string(forKey: "id") ?? ""
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            if(self.titles.count < itemCount)
            {
                if(self.titles.count == 0)
                {
                    offsetNumber = 1
                }
                else
                {
                    self.offsetNumber = self.offsetNumber + 1
                    //  self.showWatchHistory(_offset: String(self.offsetNumber), _limit: self.limit)
                }
                
                //UIApplication.shared.beginIgnoringInteractionEvents()
                print("offsetnumber")
                print(self.titles.count)
                print(self.offsetNumber)
                self.showWatchHistory(_offset: String(self.offsetNumber), _limit: self.limit)
                
                
            }
            else{
                
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath)
    {
        if self.titles.count <= 0 {
            return
        }
        if self.titles[indexPath.row].contentAssetType == 1
        {
            
            print("details page coming signle part")
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            
            let permalink = self.titles[indexPath.row].permalink
                        
            print(self.titles[indexPath.row].name as Any)
            
            destination.name = self.titles[indexPath.row].name!
            destination.story = story
            destination.permalink = permalink ?? ""
            destination.searchComeing = "lib"
            
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            present(navigationController, animated: false, completion: nil)
            self.navigationController?.pushViewController(destination, animated: true)
        }
        
        else if self.titles[indexPath.row].contentAssetType == 2 {
            
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            
            destination.permalink = self.titles[indexPath.row].permalink ?? ""
            
            destination.name = self.titles[indexPath.row].name ?? ""
            // destination.genre = sectionData.contentData?[indexPath.item].ge ?? ""
            self.navigationController?.pushViewController(destination, animated: false)
            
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
            destination.permalink = permalink
                ?? ""
            destination.searchComeing = "lib"
            
            destination.content_types_id = self.titles[indexPath.row].content_types_id!
            
//            let navigationController = ActionBarNavController(rootViewController: destination)
//            navigationController.modalPresentationStyle = .fullScreen
//            present(navigationController, animated: false, completion: nil)
            self.navigationController?.pushViewController(destination, animated: true)
        }
    }
   
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
    }
   
    //**** list item resizing without space ****
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout
        collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if UIDevice.current.userInterfaceIdiom == .phone{
            
            return 3.0
        }
        else
        {
            return 5.0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        var width:CGFloat! //var width = CGFloat(200.0)
        var height:CGFloat! //var height = CGFloat(200.0)
        
        if  self.titles[0].poster_url!.contains("/no-image."){
            let cellSize = self.getCollectionViewCellSize(imageUrl: "https://api.muvi.com/themes/mobplay/images/No-Image-Vertical.png")
            let width = cellSize.width
            let height = cellSize.height
            return CGSize(width: width, height: height);
        }
        else{
          
       
            width = self.imageSizeWidth
            height = self.imageSizeHeight
            return CGSize(width: width, height: height);
        }
        
        
    }
}

extension WatchHistoryViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
        self.offsetNumber = 1
        
        if self.isInternetAvailable {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = true
            }
            
            self.showWatchHistory(_offset: String(self.offsetNumber), _limit: self.limit)
        }
        else
        {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}
