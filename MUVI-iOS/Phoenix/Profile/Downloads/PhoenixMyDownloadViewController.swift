//
//  PhoenixMyDownloadViewController.swift
//  Vishwam.tv
//
//  Created by Soubhagya on 09/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import AVFoundation
import MuviPlayer
import QuickLook

class PhoenixMyDownloadViewController: UIViewController {

    //MARK: - IBOutlets and Variables
    @IBOutlet weak var myDownloadCollectionView: UICollectionView!
    
    @IBOutlet weak var noDownloadsLabel: UILabel!

    @IBOutlet weak var deletePopupContainerView: UIView!

    @IBOutlet weak var deletePopupHeightConstraint: NSLayoutConstraint!

    var isEditingContent: Bool = false
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var activityIndicator:NVActivityIndicatorView!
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
    //time log
    var timeLogs:Timer!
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
    var downloadData:[offlineViewModel] = [offlineViewModel]()
    var offlineData = [OfflineDataModel]()
    var alertUtility = AlertUtility()
    var videoDurations = ""
    var poster = ""
    var story = ""
    var totalduration = ""
    var downloadButton = MuviDownloadButton()
    var drmPlayerViewController = PhoenixOfflineExpressPlayViewController.shared
    var nonDrmPlayerViewController = NonDRMOfflineViewController.shared
    
    let deletePopupVC = DeleteDownloadsPopupViewController(nibName: "DeleteDownloadsPopupViewController", bundle: nil)
    var selectedDataForDelete = [OfflineDataModel]()

    var isNoInternet : Bool = false
    var internetRestored: ((Bool) -> ())?
    
    let viewWidthConst: CGFloat = UIScreen.main.bounds.width
    var bulkdownload = BulkDownload()

    var fileURL: URL?
    
    //MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.setUpGesture()
        self.changeStatusBarStyle()
        self.setupDeletePopup()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.fetchUpdatedData), name: NSNotification.Name(rawValue: "fetchUpdatedData"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateDeletePopupFrame), name: NSNotification.Name(rawValue: "updateDeletePopupFrame"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.NotificationTapped), name: NSNotification.Name(rawValue: "notifyinoffline"), object: nil)
    }
    
    func setupDeletePopup() {
        
        self.deletePopupContainerView.isHidden = true

        self.addChild(self.deletePopupVC)
        self.deletePopupVC.view.frame = self.deletePopupContainerView.bounds

        if let deletePopupView = self.deletePopupVC.popupView {
            
            deletePopupView.frame = CGRect(x: deletePopupView.frame.origin.x, y: deletePopupView.frame.origin.y, width: self.view.frame.width, height: deletePopupView.bounds.height)

            let path = UIBezierPath(roundedRect:deletePopupView.bounds,
                                    byRoundingCorners:[.topRight, .topLeft],
                                    cornerRadii: CGSize(width: 12, height:  12))

            let maskLayer = CAShapeLayer()

            maskLayer.path = path.cgPath
            deletePopupView.layer.mask = maskLayer
            
            self.deletePopupHeightConstraint.constant = 0.0
            deletePopupVC.popupViewWidthConstraint.constant = self.view.frame.width

            self.deletePopupContainerView.addSubview(deletePopupView)

            deletePopupVC.deleteButton.addTarget(self, action: #selector(self.deleteSelectedContents(_:)), for: .touchUpInside)
            deletePopupVC.cancelButton.addTarget(self, action: #selector(self.cancelSelectedContents(_:)), for: .touchUpInside)
        }
    }
    
    @objc func updateDeletePopupFrame() {
        
        guard self.isEditingContent else {
            return
        }
        
        self.deletePopupHeightConstraint.constant = self.deletePopupVC.popupView.frame.height

    }
    
    @objc func deleteSelectedContents(_ sender: UIButton) {
        for currentData in self.selectedDataForDelete {
            if currentData.contentlavel == 3 || currentData.contentlavel == 2 {
                var offlineseasondata = [OfflineSeasonData]()
                offlineseasondata = currentData.seasonData ?? []
               
                self.deletePopupVC.deleteContents(downloadedContents: offlineseasondata) {
                    self.cancelSelectedContents(sender)
                    self.fetchOfflineData()
                }
            }
            else {
                self.deletePopupVC.deleteChildContents(currentData) {
                    self.cancelSelectedContents(sender)
                    self.fetchOfflineData()
                }
            }
        }
    }
    
    @objc func cancelSelectedContents(_ sender: UIButton) {
        
        self.isEditingContent = false
        self.selectedDataForDelete.removeAll()
        
        UIView.transition(with: self.view, duration: 0.25, options: [.curveLinear], animations: {
            self.deletePopupHeightConstraint.constant = 0.0
        }) { _ in
            self.deletePopupContainerView.isHidden = true
        }
        
        self.myDownloadCollectionView.reloadData()

    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.deletePopupVC.popupView.frame = CGRect(x: deletePopupVC.popupView.frame.origin.x, y: deletePopupVC.popupView.frame.origin.y, width: self.view.frame.width, height: deletePopupVC.popupView.bounds.height)

        deletePopupVC.deleteButton.superview?.setNeedsLayout()
        deletePopupVC.deleteButton.superview?.layoutIfNeeded()

    }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    return appD.statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appD.themeType {
      case 0: appD.statusBarStyle = .lightContent
      case 1: appD.statusBarStyle = .default
      default: break
    }
    setNeedsStatusBarAppearanceUpdate()
}
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name: Notification.Name(rawValue: "FCM_Content_Info"), object: nil)

        self.applyFlatNavigationBar()   // replaces the old isTranslucent/barTintColor/standardAppearance block

        UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
        UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
        UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")

        MuviDownloadManager.shared.delegate = self
        fetchOfflineData()
        ProgressIndicator.shared.hide()
        self.updateTabbarStickyPlayerView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.applyFlatNavigationBar()
    }
    
    //MARK: - Initial Setup
    private func initialSetup(){
        self.setBackgroundColor()
        self.configureNavbar()
      
        self.targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.myDownloadCollectionView.delegate = self
        self.myDownloadCollectionView.dataSource = self
        self.myDownloadCollectionView.register(UINib(nibName: Storyboard.PHOENIX_MYDOWNLOAD_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_COLLECTIONVIEW_CELL)
        self.myDownloadCollectionView.backgroundColor = UIColor.clear
    }
    
    func setUpGesture(){
        let lpgr = UILongPressGestureRecognizer(target: self, action: #selector(self.handleLongPress))
        lpgr.minimumPressDuration = 0.5
        lpgr.delegate = self
        lpgr.delaysTouchesBegan = true
        self.myDownloadCollectionView?.addGestureRecognizer(lpgr)
    }
    
    //MARK: - Confugure the Navigation Bar
    //MARK: - Configure the Navigation Bar
    func configureNavbar() {
        self.navigationController?.setNavigationBarHidden(false, animated: true)

        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate),
                                         style: .plain, target: self, action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()

        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0, y: 0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.MY_DOWNLOAD), for: .normal)
        vcTitleLabelButton.titleLabel?.font = UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleItem = UIBarButtonItem(customView: vcTitleLabelButton)

        if #available(iOS 26.0, *) {
            backButton.hidesSharedBackground = true
            titleItem.hidesSharedBackground = true
        }

        self.navigationItem.leftBarButtonItems = [backButton, titleItem]
        self.applyFlatNavigationBar()
    }
    
    private func applyFlatNavigationBar() {
        guard let navBar = self.navigationController?.navigationBar else { return }

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.navBarColor()
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: UIColor.navTitleColor()]

        navBar.isTranslucent = false
        navBar.standardAppearance = appearance
        navBar.scrollEdgeAppearance = appearance
        navBar.compactAppearance = appearance
        navBar.compactScrollEdgeAppearance = appearance

        // Per-item appearance wins over the bar's, so set it here too
        self.navigationItem.standardAppearance = appearance
        self.navigationItem.scrollEdgeAppearance = appearance
        self.navigationItem.compactAppearance = appearance
        self.navigationItem.compactScrollEdgeAppearance = appearance

        if #available(iOS 26.0, *) {
            self.navigationItem.leftBarButtonItems?.forEach { $0.hidesSharedBackground = true }
            self.navigationItem.rightBarButtonItems?.forEach { $0.hidesSharedBackground = true }
            self.myDownloadCollectionView.topEdgeEffect.isHidden = true
        }
    }
    
    @objc func fetchUpdatedData() {
       // fetchOfflineData(true)
    }
    
    // MARK:- Fetch the offline data from ContentDetails table
    fileprivate func fetchOfflineData(_ noAlerts: Bool = false){
        self.offlineData.removeAll()
        
        CoreDataHelper.fetchData { coredata in
            self.offlineData = coredata.reversed().map({ (contentDetails) -> OfflineDataModel in
                
                let currentData = MuviPlayerModel()
                
                currentData.parentContentName = contentDetails.parentName
                currentData.maturityRating = Int(contentDetails.maturityRating ?? "0")
                
                if currentData.parentContentName == "" {
                    currentData.parentContentName = contentDetails.childName
                }
                currentData.contentLevel = contentDetails.contentLevel
                currentData.contentParentUuid = contentDetails.contentParentUuid
                
                currentData.childContentName = contentDetails.childName ?? ""
                currentData.contentTypesID = contentDetails.contentTypesId ?? ""
                
                if contentDetails.contentLevel == 3 || contentDetails.contentLevel == 2{
                    currentData.contentStory = contentDetails.childStory ?? ""
                } else {
                    currentData.contentStory = contentDetails.parentStory ?? ""
                }
                currentData.contentUniqID = contentDetails.movieUniqueId ?? ""
                currentData.streamUniqID = contentDetails.movieStreamUniqueId ?? ""
                currentData.seasonID = contentDetails.seasonNumber ?? ""
                currentData.episodeNumber = contentDetails.episodeNumber ?? ""
                currentData.duration = contentDetails.duration
                print("offline Data duration \(currentData.duration ?? "00:00")","\(contentDetails.childName)","\(contentDetails.parentName)")
              
                var parentPoster: String = ""
                
                if let contentParentPoster = contentDetails.parentPoster {
                    parentPoster = contentParentPoster.verifyUrl() ? contentParentPoster : DownloadDirectory.images?.appendingPathComponent(contentParentPoster).path ?? ""
                }
                
                if contentDetails.contentLevel == 2, contentDetails.contentTypesId != "2"{
                    if let contentSeasonPoster = contentDetails.seasonPoster {
                        parentPoster = contentSeasonPoster.verifyUrl() ? contentSeasonPoster : DownloadDirectory.images?.appendingPathComponent(contentSeasonPoster).path ?? ""
                    }
                }
                
                var posterImage = ""
                
                if contentDetails.contentLevel == 3 || contentDetails.contentLevel == 2 {
                    if let contentChildPoster = contentDetails.childPoster {
                        posterImage = contentChildPoster.verifyUrl() ? contentChildPoster : DownloadDirectory.images?.appendingPathComponent(contentChildPoster).path ?? ""
                    }
                } else {
                    if let contentParentPoster = contentDetails.parentPoster {
                        posterImage = contentParentPoster.verifyUrl() ? contentParentPoster : DownloadDirectory.images?.appendingPathComponent(contentParentPoster).path ?? ""
                    }
                }
                
                let videoData = VideoDetailsEntity.fetchData(with: contentDetails.movieStreamUniqueId ?? "", parentUuid: contentDetails.contentParentUuid ?? "")
             //   currentData.duration = videoData?.duration ?? "00:00"
                print("offline Data duration11 \(currentData.duration ?? "00:00")")
              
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
                    //  currentData.videoUrl = videoData?.videoURL ?? ""
                    currentData.videoUrl = DownloadDirectory.videos?.appendingPathComponent(videoData?.videoURL ?? "").path ?? ""
                }
                
                currentData.subtitleData = subtitleData.map({ (subtitle) -> SubtitleInfoModel in
                    
                    let subtitleURL =
                    DownloadDirectory.subtitles?.appendingPathComponent(subtitle.subtitleURL ?? "").path
                    let currentSubtitle = SubtitleInfoModel(languageCode: subtitle.subtitleLangCode ?? "" , subtitleUrl: subtitleURL ?? "", languageType: subtitle.languageType ?? "", subtitleName: subtitle.subtitleName ?? "")
                    return currentSubtitle
                })
                
              let offlineDataModel = OfflineDataModel(playerData: currentData, posterImage: posterImage, parentPoster: parentPoster,fileSize: videoData?.fileSize ?? "0.0 MB", videoDuration: currentData.duration ?? "00:00", seasonName: contentDetails.seasonName ?? "", isParent: contentDetails.isParent ?? "",status: contentDetails.downloadStatus,contentlavel: currentData.contentLevel,castDetails: contentDetails.castDetails,expiryDate: contentDetails.expiryDate)
                return offlineDataModel
                
            })
            
            self.distinct(noAlerts)
        }
    }
    
  func deleteExpiredContent(){
    let distinctOfflineData = offlineData
    for i in 0..<distinctOfflineData.count {
      let currentData = distinctOfflineData[i]
      if let expiryDate = currentData.expiryDate{
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute, .second]
        formatter.unitsStyle = .full
        formatter.zeroFormattingBehavior = .dropAll
        let timeLeft = formatter.string(from: expiryDate.timeIntervalSince(Date()))
        print("Expiry_time: \(currentData.playerData.parentContentName) \(currentData.playerData.childContentName) \(timeLeft)")
        if expiryDate < Date() {
          self.deletePopupVC.deleteChildContents(currentData) {
            let track = self.appD.currentQueue.filter({$0.movieStreamUniqID == currentData.playerData.contentUniqID})
            if track.count > 0 && self.appD.isComingFromOffline{
              self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTENT_EXPIRED_MUSIC_PLAYBACK_STOPPED), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              self.appD.currentQueue.removeAll()
            }            
            self.fetchOfflineData()
          }
        }
      }else{
        print("Expiry_time: \(currentData.playerData.childContentName)")
      }
    }
  }
  
    func distinct(_ noAlerts: Bool = false){
        self.deleteExpiredContent()
        let dummyOfflineData = offlineData
        offlineData.removeAll()
       
        for index in 0..<dummyOfflineData.count{
            var currentData = dummyOfflineData[index]
            print("ContentTypesID: \(currentData.isParent!), Name: \(currentData.seasonName), Level: \(currentData.contentlavel)")
           
            if currentData.contentlavel == 0 && currentData.isParent == "1" {
                continue
            }
            
            if currentData.contentlavel == 3 || currentData.contentlavel == 2{
                let currentEpisodeData = OfflineEpisodeData(playerData: currentData.playerData, posterImage: currentData.posterImage, fileSize: currentData.fileSize, videoDuration: currentData.videoDuration, status: currentData.status ?? DownloadStatus.pending, castDetails: currentData.castDetails ?? "", expiryDate: currentData.expiryDate)
                let currentSeasonData = OfflineSeasonData(seasonNumber: currentData.playerData.seasonID ?? "", seasonName: currentData.seasonName, seasonPoster: currentData.posterImage, episodes: currentEpisodeData, isPlaylist: currentData.isPlaylist ?? false)
                
                if(offlineData.contains(where: {$0.playerData.seasonID == currentData.playerData.seasonID})){
                    if let currentMultipartDataIndex = offlineData.firstIndex(where: {$0.playerData.seasonID == currentData.playerData.seasonID}) {
                        offlineData[currentMultipartDataIndex].seasonData?.append(currentSeasonData)
                        if offlineData[currentMultipartDataIndex].numberOfEpisodes != nil {
                            offlineData[currentMultipartDataIndex].numberOfEpisodes! += 1
                        }
                        if let currentFileSize = Int64(offlineData[currentMultipartDataIndex].fileSize) {
                            let currentFileSize = currentFileSize.advanced(by: Int(currentEpisodeData.fileSize) ?? 0)
                            offlineData[currentMultipartDataIndex].fileSize = "\(currentFileSize)"
                        }
                    }
                }else{
                    currentData.seasonData       = [currentSeasonData]
                    currentData.numberOfEpisodes = 1
                    currentData.posterImage      = currentData.parentPoster
                    offlineData.append(currentData)
                }
            }else{
                offlineData.append(currentData)
            }
        }
      
        if offlineData.count == 0 && !noAlerts {
            noContentAlert(count: 0)
        } else {
            self.noDownloadsLabel.isHidden = true
        }
        self.myDownloadCollectionView.reloadData()
    }
    
    func noContentAlert(count:Int){
        let no_download = LanguageTranslation.shared.getLangString(key: LanguageKey.SORRY_NO_DOWNLOADS_FOUND)
        let download = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD)
        let ok = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
        
        let alertController = UIAlertController(title: download, message: no_download, preferredStyle: .alert)
        let okAction = UIAlertAction(title: ok, style: UIAlertAction.Style.default) {
            UIAlertAction in
        }
        alertController.addAction(okAction)
        // self.present(alertController, animated: true, completion: nil)
        
        self.noDownloadsLabel.text = no_download
       //  self.noDownloadsLabel.font = UIFont.lblNormal().withSize(14.0)
        self.noDownloadsLabel.isHidden = false
        
        self.noDownloadsLabel.textColor = UIColor.textColor()
        self.noDownloadsLabel.backgroundColor = UIColor.clear
        self.noDownloadsLabel.font = UIFont.lblNormal().withSize(17)

    }
    
    func closeApp() {
        
        let alert:String = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
        let sign_out_warning:String = LanguageTranslation.shared.getLangString(key: LanguageKey.ARE_YOU_SURE_YOU_WANT_TO_EXIT_APP)
        let btncancel:String = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL)
        let logout:String = LanguageTranslation.shared.getLangString(key: LanguageKey.EXIT_APP)
        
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
    
    //MARK: - Back Action
    @objc func backAction(){
      if self.isNoInternet == true {
          
          if Reachability.isConnectedToNetwork() == true {
              self.internetRestored?(true)
          } else { closeApp() }
          
      } else {
        self.navigationController?.popViewController(animated: true)
      }
    }
    
    @objc func NotificationTapped(){
        if self.isNoInternet == true {
            if Reachability.isConnectedToNetwork() == true {
                self.internetRestored?(true)
            } 
            else {
                closeApp()
            }
        }
        else {
            self.tabBarController?.selectedIndex = 0
        }
    }
    
    func openOfflineSeasonVC(_ indexPath: IndexPath, isParent: Bool) {
        
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
            let downloadVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DOWNLOADS_CHILD_VIEWCONTROLLER) as! PhoenixDownloadsChildViewController
            downloadVc.modalPresentationStyle = .fullScreen
            downloadVc.seasonData = self.offlineData[indexPath.row].seasonData ?? [OfflineSeasonData]()
            
            if self.offlineData[indexPath.row].contentlavel == 3 {
                downloadVc.seasonName = self.offlineData[indexPath.row].seasonName
            }
            else {
                downloadVc.seasonName = self.offlineData[indexPath.row].playerData.parentContentName ?? ""
            }
            
            downloadVc.navBarTitleName = self.offlineData[indexPath.row].seasonName
            downloadVc.season_Number = self.offlineData[indexPath.row].playerData.seasonID ?? ""
            self.navigationController?.pushViewController(downloadVc, animated: true)
        }
    }
    
    func openDocument(_ indexPath:IndexPath){
        let previewController = QLPreviewController()
        previewController.dataSource = self

        if let url = self.offlineData[indexPath.row].playerData.videoUrl {
           
            self.fileURL = URL(fileURLWithPath: url)
            if let fileUrl = self.fileURL{
                if QLPreviewController.canPreview(fileUrl as QLPreviewItem){
                    previewController.currentPreviewItemIndex = 0
                    DispatchQueue.main.async {
                        self.present(previewController, animated: true,completion: nil)
                    }
                }
            }
        }
    }
    
    func openMiniView(_ indexPath: IndexPath){
        let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
        
        viewcontroller.closeAction = { _ in
            self.updateDeletePopupFrame()
        }
        self.appD.isComingFromOffline = true
        self.appD.isAudioAddonPlaying = false
        self.appD.isAudioChannelPlaying = false
        self.appD.currentQueue.removeAll()
        let currentSong = QueueModel(name: offlineData[indexPath.row].playerData.parentContentName ?? "", permalink: offlineData[indexPath.row].playerData.contentUniqID ?? "", movieStreamID:  offlineData[indexPath.row].playerData.streamUniqID ?? "", movieStreamUniqID:  offlineData[indexPath.row].playerData.streamUniqID ?? "", uniq_id:  offlineData[indexPath.row].playerData.contentUniqID ?? "", posterUrl: offlineData[indexPath.row].posterImage, bannerUrl: offlineData[indexPath.row].posterImage, content_types_id: "2", cast: offlineData[indexPath.row].castDetails ?? "", 1, isLive: 0)
        self.appD.currentQueue.append(currentSong)
        self.appD.content_uniq_id = offlineData[indexPath.row].playerData.contentUniqID ?? ""
        self.appD.stream_uniq_id = offlineData[indexPath.row].playerData.streamUniqID ?? ""
        self.appD.currentAudioPlayingId = offlineData[indexPath.row].playerData.contentUniqID
        self.appD.isAudioPlaying = true
       
        let audioURL = offlineData[indexPath.row].playerData.videoUrl
        let filePath = URL(fileURLWithPath: audioURL ?? "")
        AudioPlayerManager.shared.play(url: filePath)
        
        //MARK: Repeat & shuffle
        Audio.shared.nextShuffleSet.removeAll()
        Audio.shared.shuffleLoop.removeAll()
        
        //MARK: Share
        let offlineContent = self.fetchShareData(offlineData[indexPath.row])
        self.appD.audioContentData.removeAll()
        self.appD.audioContentData.append(offlineContent)
        
        viewcontroller.posterUrl = offlineData[indexPath.row].posterImage
        viewcontroller.name = offlineData[indexPath.row].playerData.parentContentName ?? ""
        viewcontroller.movieUrls = audioURL ?? ""
        viewcontroller.videoDurations = offlineData[indexPath.row].playerData.duration ?? ""
        viewcontroller.movieName = offlineData[indexPath.row].playerData.parentContentName ?? ""
        viewcontroller.story = offlineData[indexPath.row].playerData.contentStory ?? ""
        viewcontroller.genre = ""
        
        viewcontroller.stream_uniq_id = offlineData[indexPath.row].playerData.streamUniqID ?? ""
        viewcontroller.muvi_uniq_id = offlineData[indexPath.row].playerData.contentUniqID ?? ""
        
        let def = UserDefaults.standard
        def.setValue("Yes", forKey: "showMini")
        def.synchronize()
        
        //MARK: Audio ad should not play in download feature
        AudioAd.shared.preRoll = nil
        AudioAd.shared.midRoll = nil
        AudioAd.shared.postRoll = nil
        AudioAd.shared.currentTrackInfo = nil
        AudioAd.shared.isSliderSeeking = false
        AudioAd.shared.isAudioAdPlaying = false
        
      if MuviTemplate.shared.activeTemplate == .Phoenix {
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        viewcontroller.tabBarControllerRef = tabBarController
        viewcontroller.phoenixAudioPlayerDelegate = self
          if tabBarController.audioStickyPlayer.isHidden == false {
              if !tabBarController.audioStickyPlayer.subviews.contains(viewcontroller.view) {
                  tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                  viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                  NSLayoutConstraint.activate([
                      viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                      viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                      viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                      viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                  ])
                  viewcontroller.didMove(toParent: self)
              }
          } else {
              tabBarController.audioStickyPlayer.isHidden = false
              tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
              viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
              NSLayoutConstraint.activate([
                  viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                  viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                  viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                  viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
              ])
              viewcontroller.didMove(toParent: self)
          }
      } else if MuviTemplate.shared.activeTemplate == .Raiden {
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        viewcontroller.tabBarControllerRef = tabBarController
        viewcontroller.phoenixAudioPlayerDelegate = self
          if tabBarController.audioStickyPlayer.isHidden == false {
              if !tabBarController.audioStickyPlayer.subviews.contains(viewcontroller.view) {
                  tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
                  viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
                  NSLayoutConstraint.activate([
                      viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                      viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                      viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                      viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
                  ])
                  viewcontroller.didMove(toParent: self)
              }
          } else {
              tabBarController.audioStickyPlayer.isHidden = false
              tabBarController.audioStickyPlayer.addSubview(viewcontroller.view)
              viewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
              NSLayoutConstraint.activate([
                  viewcontroller.view.leadingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.leadingAnchor),
                  viewcontroller.view.trailingAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.trailingAnchor),
                  viewcontroller.view.topAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.topAnchor),
                  viewcontroller.view.bottomAnchor.constraint(equalTo: tabBarController.audioStickyPlayer.bottomAnchor)
              ])
              viewcontroller.didMove(toParent: self)
          }
      }
    }
    
    func openDRMPlayer(muviPlayerData: MuviPlayerModel){
        let destination = PhoenixOfflineExpressPlayViewController.shared
        destination.muviPlayerData = muviPlayerData
//              destination.maximizePlayer = true
        destination.modalPresentationStyle = .fullScreen
        
        destination.playerDelegate = self
        self.appD.restrictRotation = .landscape
        UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        DispatchQueue.main.async {
            if self.appD.topViewController() != destination{
                self.present(destination, animated: true) {
                    destination.initializePlayer()
                }
            }
        }
        
   }
    
    func openNonDRMPlayer(muviPlayerData: MuviPlayerModel){
        self.appD.comingFromDownloads = true
        nonDrmPlayerViewController.playerDelagte = self
        nonDrmPlayerViewController.isFullScreen = true
        nonDrmPlayerViewController.muviPlayerData = muviPlayerData
        nonDrmPlayerViewController.isComingFromOffline = true
        nonDrmPlayerViewController.modalPresentationStyle = .fullScreen
        self.appD.restrictRotation = .landscape
        UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
        UIViewController.attemptRotationToDeviceOrientation()
        DispatchQueue.main.async {
            if self.appD.topViewController() != self.nonDrmPlayerViewController{
                self.present(self.nonDrmPlayerViewController, animated: true) {
                    self.nonDrmPlayerViewController.initializePlayer()
                }
            }
        }
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        ContentSupport.shared.closeAudioPlayer()
        self.hideAudioStickyPlayer()
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                nonDrmPlayerViewController.maximize_Player = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
}


extension PhoenixMyDownloadViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return offlineData.count
  }
  
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard let downloadCell = myDownloadCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixMyDownloadCollectionViewCell else {
      return UICollectionViewCell()
    }
    
    downloadCell.backgroundColor = UIColor.clear
    downloadCell.downloadButton.isHidden = true
    downloadCell.offlineData = self.offlineData[indexPath.row]
    downloadCell.downloadButton.tag = indexPath.row
      downloadCell.downloadButton.setup(for: self.offlineData[indexPath.row].playerData.streamUniqID, parentUuid: self.offlineData[indexPath.row].playerData.contentParentUuid, delegate: self, isOffline: true)
    downloadCell.downloadButton.delegate = self
    
    if isEditingContent {
      if let _ = self.selectedDataForDelete.firstIndex(where: {$0.playerData.streamUniqID == self.offlineData[indexPath.row].playerData.streamUniqID && $0.playerData.contentParentUuid == self.offlineData[indexPath.row].playerData.contentParentUuid}) {
        downloadCell.selectedCheckBackgroungView.superview?.isHidden = false
      } else {
        downloadCell.selectedCheckBackgroungView.superview?.isHidden = true
      }
    } else {
      downloadCell.selectedCheckBackgroungView.superview?.isHidden = true
    }
    
    downloadCell.downloadButton.isUserInteractionEnabled = isEditingContent ? false : true
    
    if (self.offlineData[indexPath.row].contentlavel == 3 || self.offlineData[indexPath.row].contentlavel == 2){
      downloadCell.downloadButton.isHidden = true
    }else{
      
      if self.offlineData[indexPath.row].status == DownloadStatus.downloading{
        downloadCell.downloadButton.progress = 0.0
        downloadCell.downloadButton.isHidden = false
        downloadCell.downloadButton.status = .downloading
        self.downloadButton = downloadCell.downloadButton
      }else if self.offlineData[indexPath.row].status == DownloadStatus.pending{
        downloadCell.downloadButton.progress = 0.0
        downloadCell.downloadButton.isHidden = false
        downloadCell.downloadButton.status = .intermediate
        self.downloadButton = downloadCell.downloadButton
      }else{
        downloadCell.downloadButton.isHidden = true
        downloadCell.downloadButton.status = .downloaded
        self.downloadButton = downloadCell.downloadButton
      }
    }
    
    return downloadCell
  }
  
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    // Do not play downloaded content when video is casting
    if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
      UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_PLAY_THE_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
      return
    }
    
    if self.appD.airplayConnected == true {
      UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
      return
    }
    
    if indexPath.row < offlineData.count {
      let selectedContent = offlineData[indexPath.row]
      
      guard !isEditingContent else {
        
        let cell = collectionView.cellForItem(at: indexPath) as? RaidenMyDownloadCollectionViewCell
        cell?.isSelectedForDelete = true
        
        guard !isContentDownloading(selectedContent) else {
          self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_DELETE_WHILE_DOWNLOADING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
        }
        
          if let index = self.selectedDataForDelete.firstIndex(where: {$0.playerData.streamUniqID == selectedContent.playerData.streamUniqID && $0.playerData.contentParentUuid == selectedContent.playerData.contentParentUuid}) {
          self.selectedDataForDelete.remove(at: index)
        } else {
          self.selectedDataForDelete.append(selectedContent)
        }
        
        if self.selectedDataForDelete.count == 0 {
          self.cancelSelectedContents(UIButton())
        } else {
          self.myDownloadCollectionView.reloadData()
        }
        return
      }
        
        if selectedContent.contentlavel == 0 && (selectedContent.status == DownloadStatus.downloading || selectedContent.status == DownloadStatus.pending) {
          return
        }
        
        if (offlineData[indexPath.row].contentlavel == 3
            || offlineData[indexPath.row].contentlavel == 2)
            && (offlineData[indexPath.row].seasonData?.count ?? 0) > 0 {
          
          self.openOfflineSeasonVC(indexPath, isParent: true)
          
        } else if offlineData[indexPath.row].playerData.contentTypesID == "2" {
          //TODO: Audio Mini player
          self.stopCurrentPlayer()
           
          AudioAd.shared.preRoll = nil
          AudioAd.shared.midRoll = nil
          AudioAd.shared.postRoll = nil
          AudioAd.shared.isAudioAdPlaying = false
          AudioAd.shared.currentTrackInfo = nil
          AudioAd.shared.isSliderSeeking = false
          ContentSupport.shared.closeAudioPlayer()
          self.openMiniView(indexPath)
          
        }
        else if offlineData[indexPath.row].playerData.contentTypesID == "6"{
          
          self.stopCurrentPlayer()
          self.openDocument(indexPath)
        }
        else {
          //TODO: Ofline Video player
          self.stopCurrentPlayer()
          
          let muviPlayerData = offlineData[indexPath.row].playerData
          muviPlayerData.parentContentName = offlineData[indexPath.row].playerData.parentContentName
          if (offlineData[indexPath.row].playerData.drmTokenForOffline != ""){
            openDRMPlayer(muviPlayerData: muviPlayerData)
          }else{
            //   let playerViewController = NonDRMOfflineViewController.shared
            openNonDRMPlayer(muviPlayerData: muviPlayerData)
          }
          
          
        }
      }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
      let cellWidth : CGFloat = (viewWidthConst - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
      return CGSize(width: cellWidth , height: cellWidth * 1.6 + 35)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      return 12
    }
}


extension PhoenixMyDownloadViewController: MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        DispatchQueue.main.async {
            guard let index = self.offlineData.firstIndex(where: {
                $0.playerData.contentUniqID == content.contentDetails?.movieStreamUniqueId
            }) else {
                return
            }
            
            print("# queue --- current progress: \(progress), \(self.offlineData.count), \(content.contentDetails?.childName ?? "") -- \(index)")
            
            let indexPath = IndexPath(item: index, section: 0)
            
            if let cell = self.myDownloadCollectionView.cellForItem(at: indexPath) as? PhoenixMyDownloadCollectionViewCell {
                // Update progress
                if progress > cell.downloadButton.progress {
                    cell.downloadButton.progress = progress
                }
                
                // Update status
                if progress == 1.0 {
                    cell.downloadButton.status = .downloaded
                    cell.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
                    self.offlineData[index].status = DownloadStatus.downloaded
                    self.fetchOfflineData()
                    self.myDownloadCollectionView.reloadData()
                } else {
                    cell.downloadButton.status = .downloading
                    cell.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
                }
            }
            
//            if self.offlineData.count > 0 {
//                if let index = self.offlineData.firstIndex(where: { $0.playerData.contentUniqID == content.contentDetails?.movieStreamUniqueId }) {
//                    let cell = self.myDownloadCollectionView.cellForItem(at: IndexPath(row: index, section: 0)) as! PhoenixMyDownloadCollectionViewCell
//                    if progress > cell.downloadButton.progress {
//                        cell.downloadButton.progress = Float(progress)
//                    }
//                    if progress == 1.0 {
//                        self.downloadButton.status = .downloaded
//                        self.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADED)
//                        self.fetchOfflineData()
//                    }
//                    else {
//                        self.downloadButton.status = .downloading
//                        self.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
//                    }
//                }
//            }
        }
    }
}

// MARK:- MuviDownloadButton Delegates
extension PhoenixMyDownloadViewController : MuviDownloadButtonDelegate{
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            print(state)
            break
        case .downloading, .intermediate:
            CoreDataHelper.fetchDownloadData { downloaddata in
                if downloaddata.count > 0 {
                    if let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == sender.movieStreamUniqueId}) {
                        let currentDownload = downloaddata[currentDownloadIndex]
                        self.cancelDownloadAction(sender: sender, data: currentDownload)
                    }
                }
                else {
                    self.cancelDownloadAction(sender: sender, data: CurrentDownloadEntityModel(), streamUniqId: sender.movieStreamUniqueId)
                }
            }
            
//            if (CurrentDownloadEntity.fetchData().count > 0){
//                if let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == sender.movieStreamUniqueId}) {
//                    let currentDownload = CurrentDownloadEntity.fetchData()[currentDownloadIndex]
//                    cancelDownloadAction(sender: sender, data: currentDownload)
//                }
//            } else {
//                cancelDownloadAction(sender: sender, data: CurrentDownloadEntityModel(), streamUniqId: sender.movieStreamUniqueId)
//            }
            break
        case .downloaded:
            print(state)
            break
        }
    }
    
    func deleteDownloadingContent(data: CurrentDownloadEntityModel) {
        let currentDownloadStatus = data.downloadStatus ?? DownloadStatus.pending
        if currentDownloadStatus == DownloadStatus.downloading{
            MuviDownloadManager.shared.cancelDownload()
        }
        
        CoreDataHelper.deleteDownloadModel(data) {
            CoreDataHelper.fetchVideoForUniqueId(with: data.contentDetails?.movieStreamUniqueId ?? "", parentUuid: data.contentDetails?.contentParentUuid ?? "") { videodata in
                if let currentVideoEntity = videodata {
                    CoreDataHelper.deleteVideoModel(currentVideoEntity) {
                        
                        if let movieStreamUniqueId = data.contentDetails?.movieStreamUniqueId {
                            CoreDataHelper.deleteModels(movieStreamUniqueId, parentUuid: data.contentDetails?.contentParentUuid ?? "") {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: {
                                    self.fetchOfflineData()
                                })
                            }
                        }
                    }
                }
                else {
                    if let movieStreamUniqueId = data.contentDetails?.movieStreamUniqueId {
                        CoreDataHelper.deleteModels(movieStreamUniqueId, parentUuid: data.contentDetails?.contentParentUuid ?? "") {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: {
                                self.fetchOfflineData()
                            })
                        }
                    }
                }
            }
        }
        
        
//        CurrentDownloadEntity.deleteData(with: data)
//        if let currentVideoEntity = VideoDetailsEntity.fetchData(with: data.contentDetails?.movieStreamUniqueId ?? "") {
//            VideoDetailsEntity.deleteData(with: currentVideoEntity)
//        }
//        if let movieStreamUniqueId = data.contentDetails?.movieStreamUniqueId {
//            ContentDetailsEntity.deleteData(with: movieStreamUniqueId)
//        }
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: {
//            self.fetchOfflineData()
//        })
    }
    
    func deleteFailedDownloadedContent(_ movieStreamUniqId: String? = nil, parentUuid: String) {
        
        guard let movieStreamUniqId = movieStreamUniqId else { return }
        
        ContentDetailsEntity.deleteData(with: movieStreamUniqId, parentUuid: "")
        
        DispatchQueue.main.asyncAfter(deadline: .now(), execute: {
            self.fetchOfflineData()
        })

    }
    
    func cancelDownloadAction(sender downloadButton: MuviDownloadButton, data: CurrentDownloadEntityModel, streamUniqId: String? = nil){
        if downloadButton.status == .downloaded{ return }
        let yes:String = LanguageTranslation.shared.getLangString(key: LanguageKey.YES)
        let no:String = LanguageTranslation.shared.getLangString(key: LanguageKey.NO)
        let msg:String = LanguageTranslation.shared.getLangString(key: LanguageKey.DO_YOU_WANT_TO_CANCEL_THE_DOWNLOAD)
        let alertController = UIAlertController(title: "", message: msg, preferredStyle: .alert)
        let okAction = UIAlertAction(title: yes, style: .destructive) { (alertAction) in
            if data.downloadStatus == "" {
                self.deleteFailedDownloadedContent(streamUniqId, parentUuid: data.contentDetails?.contentParentUuid ?? "")
            } else {
                self.deleteDownloadingContent(data: data)
            }
        }
        let cancelAction = UIAlertAction(title: no, style: .cancel, handler: nil)
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
}

func isContentDownloading(_ selectedContent: OfflineDataModel) -> Bool {
    
    if selectedContent.status == DownloadStatus.downloading {
        return true
    }
    
    return false
}

extension PhoenixMyDownloadViewController: UIGestureRecognizerDelegate{
    @objc func handleLongPress(gestureRecognizer : UILongPressGestureRecognizer){
        
        guard !isEditingContent else { return }
        
        let location = gestureRecognizer.location(in: self.myDownloadCollectionView)

        if let indexPath = (self.myDownloadCollectionView?.indexPathForItem(at: location)){
            
            let selectedContent = offlineData[indexPath.row]
            
            print("selectedContent", indexPath.row)
            
            guard !isContentDownloading(selectedContent) else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_DELETE_WHILE_DOWNLOADING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }

            if let _ = self.selectedDataForDelete.firstIndex(where: {$0.playerData.streamUniqID == selectedContent.playerData.streamUniqID && $0.playerData.contentParentUuid == selectedContent.playerData.contentParentUuid}) { } else {
                self.selectedDataForDelete.append(selectedContent)
            }
            
            print("selectedContent self.selectedDataForDelete", self.selectedDataForDelete.count)

        } else { return }

        isEditingContent = true

        self.deletePopupContainerView.isHidden = false
        let bottomSafeArea = UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0.0

        UIView.transition(with: self.view, duration: 0.25, options: [.curveLinear], animations: {
            self.deletePopupHeightConstraint.constant = self.deletePopupVC.popupView.frame.height + (AudioPlayerManager.shared.isPlaying() ? 65.0 /*bottomSafeArea*/ : 0.0)
        }, completion: nil)

        self.myDownloadCollectionView.reloadData()

    }
    
}

extension PhoenixMyDownloadViewController : PhoenixAudioPlayerDelegate {
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
          self.hideAudioStickyPlayer()
        }
    }
    
    func isAudioPlaying(status: Bool) {
        
    }
    
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        
    }
}


extension PhoenixMyDownloadViewController: NonDRMOfflinePlayerDelegate{
    func backButtonTapped() {
        
    }
    
    func fullscreenButtonTapped(isFullScreen:Bool,isVideoVertical:Bool,item: MuviPlayerItem?) {
       
    }
    
  func playbackDidEnd(player: MuviPlayer.MuviVideoPlayer) {
    self.changeDeviceOrientation()
    nonDrmPlayerViewController.removeEndObserver(player: player)
  }
}

extension PhoenixMyDownloadViewController: PhoenixOfflineExpressPlayerDelegate{
  func playbackDidEnd(player: AVPlayer){
    self.changeDeviceOrientation()
    drmPlayerViewController.removeEndObserver(player: player)
  }
}

extension String {
    
    func verifyUrl () -> Bool {
        if let url = NSURL(string: self) {
            return UIApplication.shared.canOpenURL(url as URL)
        }
        return false
    }
    
}

protocol DeleteDownloadsDelegate {
    
    func cancelDownload(_ content : OfflineDataModel)
    func deleteDownloads(_ contents: [OfflineDataModel])

}

extension PhoenixMyDownloadViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        
        return fileURL! as QLPreviewItem
    }
}
