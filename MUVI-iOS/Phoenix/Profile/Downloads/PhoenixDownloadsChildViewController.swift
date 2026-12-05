//
//  PhoenixDownloadsChildViewController.swift
//  Vishwam.tv
//
//  Created by Dibyajyoti on 23/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import QuickLook
import MuviPlayer


enum ContentType: String {
  case DRM = "drm"
  case NON_DRM = "non_drm"
}

class PhoenixDownloadsChildViewController: UIViewController {

    //MARK: - IBOutlets and Variables
    @IBOutlet weak var myDownloadCollectionView: UICollectionView!
    
    @IBOutlet weak var noDownloadsLabel: UILabel!

    @IBOutlet weak var deletePopupContainerView: UIView!
    
    @IBOutlet weak var deletePopupHeightConstraint: NSLayoutConstraint!

    var isEditingContent: Bool = false
    
    let appD = UIApplication.shared.delegate as! AppDelegate

    let deletePopupVC = DeleteDownloadsPopupViewController(nibName: "DeleteDownloadsPopupViewController", bundle: nil)
    var selectedDataForDelete = [OfflineDataModel]()

    var picker:DownPicker!
//    var seasonlistArray:[String] = [String]()
//    var seasonNameArray:[String] = [String]()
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
    var timer:Timer!
    var season_Number = ""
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
    var active_track_index = "0"
    var content_type = "1"
    var season_picker_selected = false
    var navBarTitleName = ""
    var seasonName = ""
    var seasonData  = [OfflineSeasonData]()
    var offlineData = [OfflineDataModel]()
    var videoDurations = ""
    var poster = ""
    var chromeSeason = ""
    var story = ""
    var stream_unique_id = ""
    var name = ""
    var currentSeasonName = ""
    var downloadButton = MuviDownloadButton()
    let viewWidthConst: CGFloat = UIScreen.main.bounds.width
    var bulkdownload = BulkDownload()
    
    var fileURL: URL?
    
    var selectedContentIndex = -1
  
    var playingContentType:ContentType?
    var drmPlayerViewController = PhoenixOfflineExpressPlayViewController.shared
    var nondrmPlayerViewController = NonDRMOfflineViewController.shared
  
    //MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        setUpInternetStatus()
        setUpOfflineTable()
        setUpGesture()
        
        self.setupDeletePopup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        MuviDownloadManager.shared.delegate = self
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateDeletePopupFrame), name: NSNotification.Name(rawValue: "updateDeletePopupFrame"), object: nil)
      
      NotificationCenter.default.addObserver(self, selector: #selector(self.updateNextTrack), name: NSNotification.Name(rawValue: "updateNextTrack"), object: nil)
    }
        
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "updateDeletePopupFrame"), object: nil)
    }
    
    // MARK:- Fetch the offline data from ContentDetails table
    fileprivate func fetchOfflineData(_ noAlerts: Bool = false, completion: @escaping () -> Void) {
        self.offlineData.removeAll()
        
        CoreDataHelper.fetchData { coredata in
            self.offlineData = coredata.map({ (contentDetails) -> OfflineDataModel in
                
                let currentData = MuviPlayerModel()
                
                currentData.parentContentName = contentDetails.parentName
                currentData.structureuuid = contentDetails.structureUuid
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
                print("offline Data duration \(currentData.duration ?? "00:00")")
              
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
              //  currentData.duration = videoData?.duration ?? "00:00"
                print("offline Data duration11 \(currentData.duration ?? "00:00")")
              
                print("$$$ duration -", currentData.childContentName, currentData.duration, contentDetails.duration)
                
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
                
                let isPlaylist = (contentDetails.isAdminPlaylist == true || contentDetails.isUserPlaylist == true) ? true : false
                
                let offlineDataModel = OfflineDataModel(playerData: currentData, posterImage: posterImage, parentPoster: parentPoster,fileSize: videoData?.fileSize ?? "0.0 MB", videoDuration: currentData.duration ?? "00:00", seasonName: contentDetails.seasonName ?? "", isParent: contentDetails.isParent ?? "",status: contentDetails.downloadStatus,contentlavel: currentData.contentLevel,castDetails: contentDetails.castDetails,expiryDate: contentDetails.expiryDate, isPlaylist: isPlaylist, contentParentUuid: contentDetails.contentParentUuid ?? "")
                return offlineDataModel
                
            })
            
            self.distinct(noAlerts)
            completion()
        }
    }
    
    func distinct(_ noAlerts: Bool = false){
        let dummyOfflineData = offlineData
        offlineData.removeAll()
       
        for index in 0..<dummyOfflineData.count{
            var currentData = dummyOfflineData[index]
          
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
        
        if let myOfflineData = self.offlineData.first(where: { $0.playerData.seasonID == season_Number }),
            let filteredSeasonData = myOfflineData.seasonData {
           
            self.seasonData = filteredSeasonData
        }
        
        if offlineData.count == 0 && !noAlerts {
            noContentAlert(count: 0)
        } else {
            self.noDownloadsLabel.isHidden = true
        }
        self.myDownloadCollectionView.reloadData()
        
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
            
            self.deletePopupContainerView.addSubview(deletePopupView)
            self.deletePopupHeightConstraint.constant = 0.0
            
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
                    self.fetchOfflineData {}
                }
            }
            else {
                self.deletePopupVC.deleteChildContents(currentData) {
                 
                    for selectedContent in self.selectedDataForDelete {
                        self.seasonData.removeAll(where: {$0.episodes?.playerData.streamUniqID ==
                            selectedContent.playerData.streamUniqID})
                    }
                    self.cancelSelectedContents(sender)
                    self.fetchOfflineData(seasonNumber: self.season_Number)
                }
            }
        }
        
        /*
        self.deletePopupVC.deleteContents(downloadedContents: self.selectedDataForDelete) {
            for selectedContent in self.selectedDataForDelete {
                self.seasonData.removeAll(where: {$0.episodes?.playerData.streamUniqID ==
                    selectedContent.playerData.streamUniqID})
            }
            self.cancelSelectedContents(sender)
            self.fetchOfflineData(seasonNumber: self.season_Number)
        }
        */
    }
    
    @objc func cancelSelectedContents(_ sender: UIButton) {
        
        self.isEditingContent = false
        self.selectedDataForDelete.removeAll()
        
        UIView.transition(with: self.view, duration: 0.25, options: [.curveLinear], animations: {
            self.deletePopupHeightConstraint.constant = 0.0
        }) { _ in
            self.deletePopupContainerView.isHidden = true
        }
        
        DispatchQueue.main.async {
            self.myDownloadCollectionView.reloadData()
        }

    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
      self.updateTabbarStickyPlayerView()
    }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    return appd.statusBarStyle
  }

  func changeStatusBarStyle(){
    switch appd.themeType {
      case 0: appd.statusBarStyle = .lightContent
      case 1: appd.statusBarStyle = .default
      default: break
    }
    setNeedsStatusBarAppearanceUpdate()
}

    //MARK: - Initial Setup
    private func initialSetup(){
        self.setBackgroundColor()
        self.configureNavbar()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.myDownloadCollectionView.register(UINib(nibName: Storyboard.PHOENIX_MYDOWNLOAD_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_COLLECTIONVIEW_CELL)
        self.myDownloadCollectionView.backgroundColor = UIColor.clear
    }
    
    //MARK: - Confugure the Navigation Bar
    func configureNavbar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
//        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
//        backButton.tintColor = UIColor.textColor()
//        let vcTitleLabelButton = UIButton(type: .custom)
//        vcTitleLabelButton.contentHorizontalAlignment = .left
//        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
//        vcTitleLabelButton.setTitle(navBarTitleName, for: .normal)
//        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
//        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
//        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        
        let backButton = UIButton(type: .custom)
        backButton.setImage(UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), for: .normal)
        backButton.addTarget(self, action: #selector(self.backAction), for: .touchUpInside)
        backButton.tintColor = UIColor.textColor()
        backButton.frame = CGRect(x: 0.0, y: 0.0, width: 30, height: 24)
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(navBarTitleName, for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.titleLabel?.lineBreakMode = .byTruncatingTail
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        
        let view = UIStackView(frame: CGRect(x: 0, y: 0, width: 300, height: 50))
            view.axis = .horizontal
            view.distribution = .fill
            view.spacing = 10
            view.addArrangedSubview(backButton)
            view.addArrangedSubview(vcTitleLabelButton)
        
        let titleLableButtonItem = UIBarButtonItem(customView: view)
        self.navigationItem.leftBarButtonItems = [titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    func setUpInternetStatus(){
        self.noInternetView = NoInternetConnectionView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        
    }
    
    func setUpOfflineTable(){
        
        self.fetchOfflineData {
            if self.seasonData.count > 0{
                
                if self.seasonData[0].episodes?.playerData.contentTypesID == "2"{
                    self.contentTypesId = "2"
                    self.fetchOfflineDataAudio(seasonName: "")
                }else{
                    self.fetchOfflineData(seasonNumber: self.season_Number)
                    self.contentTypesId = self.seasonData[0].episodes?.playerData.contentTypesID ?? ""
                }
            }else{
                self.noContentAlert(count: 0)
            }
        }
    }
    
    func setUpGesture(){
        let lpgr = UILongPressGestureRecognizer(target: self, action: #selector(self.handleLongPress))
        lpgr.minimumPressDuration = 0.5
        lpgr.delegate = self
        lpgr.delaysTouchesBegan = true
        self.myDownloadCollectionView?.addGestureRecognizer(lpgr)
    }
    
    //MARK: - Back Action
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupDownloadButton(btnDownload:MuviDownloadButton){
        btnDownload.progressColor = UIColor.buttonColor()
        btnDownload.progressTextColor = .black
        btnDownload.outlineWidth = 4.0
        btnDownload.progress = 0.0
        btnDownload.delegate = self
        btnDownload.showProgress = true
        btnDownload.percentageLabel.text = "\(0)%"
        btnDownload.backgroundColor = .white.withAlphaComponent(0.6)
        btnDownload.layer.cornerRadius = (btnDownload.frame.height)/2
        btnDownload.layer.masksToBounds = true

    }
  
  @objc func updateNextTrack(){
    self.offlineData = self.appd.offlineDataAudio
    self.appd.content_uniq_id = offlineData[self.appd.currentIndex].playerData.contentUniqID ?? ""
    self.appd.stream_uniq_id = offlineData[self.appd.currentIndex].playerData.streamUniqID ?? ""
    self.appd.currentAudioPlayingId = offlineData[self.appd.currentIndex].playerData.contentUniqID
    self.appd.isAudioPlaying = true
   
    let audioURL = offlineData[self.appd.currentIndex].playerData.videoUrl
    let filePath = URL(fileURLWithPath: audioURL ?? "")
    AudioPlayerManager.shared.play(url: filePath)
  }
}
extension PhoenixDownloadsChildViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return offlineData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let downloadCell = myDownloadCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_MYDOWNLOAD_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixMyDownloadCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        downloadCell.backgroundColor = UIColor.clear
        downloadCell.downloadButton.isHidden = true
        
        if indexPath.row < self.offlineData.count {
            downloadCell.offlineData = self.offlineData[indexPath.row]
            downloadCell.downloadButton.tag = indexPath.row
            downloadCell.downloadButton.setup(for: self.offlineData[indexPath.row].playerData.streamUniqID, parentUuid: self.offlineData[indexPath.row].playerData.contentParentUuid, delegate: self, isOffline: true)
            downloadCell.downloadButton.delegate = self
            
            if isEditingContent {
                if let _ = self.selectedDataForDelete.firstIndex(where: {$0.playerData.streamUniqID == self.offlineData[indexPath.row].playerData.streamUniqID}) {
                    downloadCell.selectedCheckBackgroungView.superview?.isHidden = false
                } else {
                    downloadCell.selectedCheckBackgroungView.superview?.isHidden = true
                }
            } else {
                downloadCell.selectedCheckBackgroungView.superview?.isHidden = true
            }
            
            downloadCell.downloadButton.isUserInteractionEnabled = isEditingContent ? false : true

            if downloadCell.offlineData.status == DownloadStatus.downloading{
                downloadCell.downloadButton.progress = 0.0
                downloadCell.downloadButton.isHidden = false
                downloadCell.downloadButton.status = .downloading
                self.downloadButton = downloadCell.downloadButton
            }
            else if downloadCell.offlineData.status == DownloadStatus.pending{
                downloadCell.downloadButton.progress = 0.0
                downloadCell.downloadButton.isHidden = false
                downloadCell.downloadButton.status = .intermediate
                self.downloadButton = downloadCell.downloadButton
            }
            else{
                downloadCell.downloadButton.isHidden = true
                downloadCell.downloadButton.status = .downloaded
                self.downloadButton = downloadCell.downloadButton
            }
            
            downloadCell.offlineEpisodeData = downloadCell.offlineData
           
        }
        
        return downloadCell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        //MARK: Audio ad
        AudioAd.shared.preRoll = nil
        AudioAd.shared.midRoll = nil
        AudioAd.shared.postRoll = nil
        AudioAd.shared.isAudioAdPlaying = false
        AudioAd.shared.currentTrackInfo = nil
        AudioAd.shared.isSliderSeeking = false
        ContentSupport.shared.closeAudioPlayer()
        
        guard indexPath.row < offlineData.count else {
            return
        }
        
        let selectedContent = offlineData[indexPath.row]

        guard !isEditingContent else {
            
            let cell = collectionView.cellForItem(at: indexPath) as? PhoenixMyDownloadCollectionViewCell
            cell?.isSelectedForDelete = true
                        
            guard !isContentDownloading(selectedContent) else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_DELETE_WHILE_DOWNLOADING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }

            if let index = self.selectedDataForDelete.firstIndex(where: {$0.playerData.streamUniqID == selectedContent.playerData.streamUniqID}) {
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
        
        if (selectedContent.status == DownloadStatus.downloading || selectedContent.status == DownloadStatus.pending) {
            return
        }
        
//        MuviPIPVideoPlayer.shared.destroy()
//        AudioPlayerManager.shared.stop()
        //Close video player before audio player plays
     
        self.selectedContentIndex = indexPath.row
        self.stopCurrentPlayer()
        if self.appd.isReadyToCast && contentTypesId == "2" {
            self.alertUtility.showAlertDefault(vc: self, message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_CHROMCAST))
            return
        }else if contentTypesId == "2"{
            //TODO: Audio player needs to add
            self.openMiniView(indexPath)
        }else if contentTypesId == "6"{
            self.openDocument(indexPath)
        }
        else{
            self.fetchOfflineData(seasonName: self.seasonName)
            
            if indexPath.row < offlineData.count {
                let muviPlayerData = offlineData[indexPath.row].playerData
                muviPlayerData.parentContentName = offlineData[indexPath.row].playerData.childContentName
                self.changeDeviceOrientationLandscape()
                if (offlineData[indexPath.row].playerData.drmTokenForOffline != ""){
                    openDRMPlayer(muviPlayerData: muviPlayerData)
                }else{
                    openNonDRMPlayer(muviPlayerData: muviPlayerData)
                }
            }
        }

    }
    
    func stopCurrentPlayer(){
      PhoenixPlayerViewController.shared.pausePlayer()
      AudioPlayerManager.shared.pause()
      NonDRMOfflineViewController.shared.pausePlayer()
      PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
      self.hideAudioStickyPlayer()
      if self.appD.pictureInPictureController != nil {
        if self.appD.pictureInPictureController.isPictureInPictureActive {
          self.appD.stopPIP = true
          self.appD.pipFromBackground = false
          self.appD.pictureInPictureController.stopPictureInPicture()
        }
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
        self.appd.currentQueue.removeAll()
        self.appd.audioContentData.removeAll()
      
        self.appd.currentIndex = indexPath.row
        for index in 0..<offlineData.count{
          guard offlineData[index].status == DownloadStatus.downloaded else{
            continue
          }
          var posterImage = offlineData[index].posterImage
          if posterImage.hasSuffix("/"){
            posterImage = ""
          }
            let currentSong = QueueModel(name: offlineData[index].playerData.childContentName ?? "", permalink: offlineData[index].playerData.contentUniqID ?? "", movieStreamID:  offlineData[index].playerData.streamUniqID ?? "", movieStreamUniqID:  offlineData[index].playerData.streamUniqID ?? "", uniq_id:  offlineData[index].playerData.contentUniqID ?? "", posterUrl: posterImage, bannerUrl: posterImage, content_types_id: "2", cast: offlineData[index].castDetails ?? "", 1, isLive: 0)
          self.appd.currentQueue.append(currentSong)
          
          //MARK: Share
          var offlineContent = self.fetchShareData(offlineData[index])
          if offlineContent.contentLevel == 3{
            offlineContent.contentLevel = 2
          }else if offlineContent.contentLevel == 2{
            offlineContent.contentLevel = 1
          }
          
          if offlineContent.contentLevel == 1 || offlineContent.contentLevel == 2{
            offlineContent.rootParentUuid = offlineContent.contentParentUuid
          }
          
          self.appd.audioContentData.append(offlineContent)
        }
      
        self.appd.content_uniq_id = offlineData[indexPath.row].playerData.contentUniqID ?? ""
        self.appd.stream_uniq_id = offlineData[indexPath.row].playerData.streamUniqID ?? ""
        self.appd.currentAudioPlayingId = offlineData[indexPath.row].playerData.contentUniqID
        self.appd.isAudioPlaying = true
        
        //MARK: If the content downloaded from playlist
        if offlineData[indexPath.row].isPlaylist == true {
            self.appd.playingPlaylistId = offlineData[indexPath.row].playerData.contentParentUuid
        }
       
        let audioURL = offlineData[indexPath.row].playerData.videoUrl
        let filePath = URL(fileURLWithPath: audioURL ?? "")
        AudioPlayerManager.shared.play(url: filePath)
        
        //MARK: Repeat & shuffle
        Audio.shared.nextShuffleSet.removeAll()
        Audio.shared.shuffleLoop.removeAll()
        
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
        self.playingContentType = .DRM
        let destination = PhoenixOfflineExpressPlayViewController.shared
        destination.muviPlayerData = muviPlayerData
        destination.modalPresentationStyle = .fullScreen
        
        destination.playerDelegate = self
        if selectedContentIndex == offlineData.count - 1{
          destination.isLastContent = true
        }
        else{
          destination.isLastContent = false
        }
        
        DispatchQueue.main.async {
            self.present(destination, animated: true) {
                destination.initializePlayer()
            }
        }
   }
   
    func openNonDRMPlayer(muviPlayerData: MuviPlayerModel){
        self.playingContentType = .NON_DRM
        let playerViewController = NonDRMOfflineViewController.shared
        self.appD.comingFromDownloads = true
        playerViewController.playerDelagte = self
        
        playerViewController.isFullScreen = true
        playerViewController.muviPlayerData = muviPlayerData
        playerViewController.isComingFromOffline = true
      
        if selectedContentIndex == offlineData.count - 1{
          playerViewController.isLastContent = true
        }
        else{
          playerViewController.isLastContent = false
        }
      
        playerViewController.modalPresentationStyle = .fullScreen
        
        DispatchQueue.main.async {
            self.present(playerViewController, animated: true) {
                playerViewController.initializePlayer()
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

extension PhoenixDownloadsChildViewController: NoInternetConnectionViewDelegate{
    func refreshCurrentViewController(sender: UIButton) {
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
    
    
}

extension PhoenixDownloadsChildViewController{
    
    // MARK:- Fetch the offline data from ContentDetails table
    fileprivate func fetchOfflineData(seasonNumber: String){
        self.offlineData.removeAll()
      
        let _ = seasonData.map({ (season) -> Void in
            if season.seasonNumber == seasonNumber{
              if let expiryDate = season.episodes?.expiryDate{
                if expiryDate > Date(){
                  let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status)
                  offlineData.append(currentOfflineData)
                }else{
                  let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status)
                  self.deletePopupVC.deleteChildContents(currentOfflineData) {}
                }
              }else{
                let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status)
                offlineData.append(currentOfflineData)
              }
            }
        })
        
        DispatchQueue.main.async {
            self.myDownloadCollectionView.reloadData()
            
            if self.offlineData.count == 0{
                self.noContentAlert(count: 0)
            }
        }
    }
    
    // MARK:- Fetch the offline data from ContentDetails table with Season Name
    fileprivate func fetchOfflineData(seasonName: String){
        self.offlineData.removeAll()
        
        let _ = seasonData.map({ (season) -> Void in
            currentSeasonName = seasonName
            if season.seasonName == seasonName{
              if let expiryDate = season.episodes?.expiryDate{
                if expiryDate > Date(){
                  let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status)
                  offlineData.append(currentOfflineData)
                }else{
                  let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status)
                  self.deletePopupVC.deleteChildContents(currentOfflineData) {}
                }
              }else{
                let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status)
                offlineData.append(currentOfflineData)
              }
            }
        })
        
        DispatchQueue.main.async {
            self.myDownloadCollectionView.reloadData()
            if self.offlineData.count == 0{
                self.setUpOfflineTable()
            }
        }
    }
    
    
    
    // MARK:- Fetch the offline data from ContentDetails table for Audio Data
    fileprivate func fetchOfflineDataAudio(seasonName: String){
        self.offlineData.removeAll()
        
        let _ = seasonData.map({ (season) -> Void in
            if let expiryDate = season.episodes?.expiryDate{
              if expiryDate > Date(){
                  let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status, castDetails: season.episodes?.castDetails, isPlaylist: season.isPlaylist)
                offlineData.append(currentOfflineData)
              }else{
                let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status, castDetails: season.episodes?.castDetails, isPlaylist: season.isPlaylist)
                self.deletePopupVC.deleteChildContents(currentOfflineData) {}
              }
            }else{
              let currentOfflineData = OfflineDataModel(playerData: season.episodes!.playerData, posterImage: season.episodes!.posterImage, parentPoster: "", fileSize: season.episodes!.fileSize, videoDuration: season.episodes!.videoDuration, seasonData: nil, seasonName: season.seasonName, numberOfEpisodes: nil, status: season.episodes!.status, castDetails: season.episodes?.castDetails, isPlaylist: season.isPlaylist)
              
              offlineData.append(currentOfflineData)
            }
        })
        self.appd.offlineDataAudio = self.offlineData
//        fetchOfflineData(seasonName: currentSeasonName)
        self.contentTypesId = "2"
//        setUpPickerView()
        if offlineData.count == 0{
            noContentAlert(count: 0)
        } else {
            self.noDownloadsLabel.isHidden = true
            self.myDownloadCollectionView.isHidden = false
        }
        DispatchQueue.main.async {
            self.myDownloadCollectionView.reloadData()
        }

    }
    func noContentAlert(count:Int = 0){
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
        
        self.myDownloadCollectionView.isHidden = true
    }

}
extension PhoenixDownloadsChildViewController: MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        DispatchQueue.main.async {
            if content.contentDetails?.contentParentUuid == self.season_Number {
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
                        cell.offlineData = self.offlineData[index]
                        ///self.myDownloadCollectionView.reloadData()
                        self.setUpOfflineTable()
                    } else {
                        cell.downloadButton.status = .downloading
                        cell.downloadButton.statusLabel?.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOADING)
                    }
                }
            }
        }
    }
}


// MARK:- MuviDownloadButton Delegates
extension PhoenixDownloadsChildViewController : MuviDownloadButtonDelegate{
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
                    else {
                        self.cancelDownloadAction(sender: sender, data: CurrentDownloadEntityModel(), streamUniqId: sender.movieStreamUniqueId)
                    }
                }
                else {
                    self.cancelDownloadAction(sender: sender, data: CurrentDownloadEntityModel(), streamUniqId: sender.movieStreamUniqueId)
                }
            }
            
            break
        case .downloaded:
            print(state)
            break
        }
    }
    
    @available(iOS 13.0.0, *)
    func deleteDownloadingContent(data: CurrentDownloadEntityModel) async {
        let currentDownloadStatus = data.downloadStatus ?? DownloadStatus.pending
       
        if currentDownloadStatus == DownloadStatus.downloading{
            MuviDownloadManager.shared.cancelDownload()
        }
        
        Task {
            let movieStreamId = data.contentDetails?.movieStreamUniqueId ?? ""
            let parentUUID = data.contentDetails?.contentParentUuid ?? ""

            // 1. Delete from CurrentDownloadEntity
            await CoreDataHelper.deleteDownloadModelsAsync(data, isDownloadCompleted: false)
             
            MuviDownloadManager.shared.contentDeleted = true
          
            // 2. Delete from ContentDetailsEntity
            await CoreDataHelper.deleteModelsAsync(movieStreamId, parentUuid: parentUUID)
           
            // 3. Fetch all content to verify count
            let totalContent = await CoreDataHelper.fetchModelsAsync()
          
            // 4. Delete from your custom download manager (if needed)
            self.bulkdownload.deleteBulkDownload(parentuuid: parentUUID, contentuuid: movieStreamId)
          
            // 5. Fetch video entity for unique ID
            if let videoEntity = await CoreDataHelper.fetchVideoUniqueIdAsync(with: movieStreamId, parentUuid: parentUUID) {
                // Call deleteVideoModelAsync if you implement it
                await CoreDataHelper.deleteVideoModelAsync(videoEntity)
                
                DispatchQueue.main.async {
                    self.seasonData.removeAll(where: {$0.episodes?.playerData.streamUniqID == data.contentDetails?.movieStreamUniqueId})
                    self.fetchOfflineData(seasonNumber: self.season_Number)
                }
                
            } else {
                DispatchQueue.main.async {
                    self.seasonData.removeAll(where: {$0.episodes?.playerData.streamUniqID == data.contentDetails?.movieStreamUniqueId})
                    self.fetchOfflineData(seasonNumber: self.season_Number)
                }
            }
        }
    }
    
    func deleteFailedDownloadedContent(_ movieStreamUniqId: String? = nil) {
        guard let movieStreamUniqId = movieStreamUniqId else { return }
        CoreDataHelper.deleteModels(movieStreamUniqId, parentUuid: self.season_Number) {
            self.bulkdownload.deleteBulkDownload(parentuuid: self.season_Number, contentuuid: movieStreamUniqId)
            
            DispatchQueue.main.async {
                self.seasonData.removeAll(where: {$0.episodes?.playerData.streamUniqID == movieStreamUniqId && $0.episodes?.playerData.contentParentUuid == self.season_Number})
                self.fetchOfflineData(seasonNumber: self.season_Number)
            }
        }
    }
    
    func cancelDownloadAction(sender downloadButton: MuviDownloadButton, data: CurrentDownloadEntityModel, streamUniqId: String? = nil) {
        if downloadButton.status == .downloaded{ return }
        let yes:String = LanguageTranslation.shared.getLangString(key: LanguageKey.YES)
        let no:String = LanguageTranslation.shared.getLangString(key: LanguageKey.NO)
        let msg:String = LanguageTranslation.shared.getLangString(key: LanguageKey.DO_YOU_WANT_TO_CANCEL_THE_DOWNLOAD)
        let alertController = UIAlertController(title: "", message: msg, preferredStyle: .alert)
        let okAction = UIAlertAction(title: yes, style: .destructive) { (alertAction) in
            if data.downloadStatus == "" {
                self.deleteFailedDownloadedContent(streamUniqId)
            } else {
                if #available(iOS 13.0, *) {
                    Task {
                        await self.deleteDownloadingContent(data: data)
                    }
                }
            }
        }
        let cancelAction = UIAlertAction(title: no, style: .cancel, handler: nil)
        alertController.addAction(okAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
}

extension PhoenixDownloadsChildViewController: UIGestureRecognizerDelegate{
    @objc func handleLongPress(gestureRecognizer : UILongPressGestureRecognizer){
        
        guard !isEditingContent else { return }
        
        let location = gestureRecognizer.location(in: self.myDownloadCollectionView)

        if let indexPath = (self.myDownloadCollectionView?.indexPathForItem(at: location)){
            
            let selectedContent = offlineData[indexPath.row]
            
            guard !isContentDownloading(selectedContent) else {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_DELETE_WHILE_DOWNLOADING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }

            if let _ = self.selectedDataForDelete.firstIndex(where: {$0.playerData.streamUniqID == selectedContent.playerData.streamUniqID}) { } else {
                self.selectedDataForDelete.append(selectedContent)
            }

        } else { return }
                
        isEditingContent = true

        self.deletePopupContainerView.isHidden = false
        let bottomSafeArea = UIApplication.shared.windows.first?.safeAreaInsets.bottom ?? 0.0

        UIView.transition(with: self.view, duration: 0.25, options: [.curveLinear], animations: {
            self.deletePopupHeightConstraint.constant = self.deletePopupVC.popupView.frame.height + (AudioPlayerManager.shared.isPlaying() ? 65.0 /*bottomSafeArea*/ : 0.0)
        }, completion: nil)

        DispatchQueue.main.async {
            self.myDownloadCollectionView.reloadData()
        }

    }
}

extension PhoenixDownloadsChildViewController : PhoenixAudioPlayerDelegate {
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

extension PhoenixDownloadsChildViewController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        
        return fileURL! as QLPreviewItem
    }
}

//MARK: - Share
extension UIViewController {
    func fetchShareData(_ offlinedata: OfflineDataModel) -> ContentList {
        var offlineContent = ContentList()
        offlineContent.contentUuid = offlinedata.playerData.contentUniqID
        offlineContent.rootParentUuid = offlinedata.playerData.rootParentUuid
        offlineContent.contentParentUuid = offlinedata.playerData.contentParentUuid
        offlineContent.isParent = 0
        offlineContent.contentLevel = offlinedata.playerData.contentLevel
        offlineContent.contentUuid = offlinedata.playerData.contentUniqID
        offlineContent.contentCreatedBy = ""
        offlineContent.maturityRating = offlinedata.playerData.maturityRating
        offlineContent.contentName = ""
        offlineContent.userType = ""
        offlineContent.contentName = offlinedata.playerData.childContentName
      
        return offlineContent
    }
}

extension PhoenixDownloadsChildViewController:PhoenixOfflineExpressPlayerDelegate,NonDRMOfflinePlayerDelegate{
  func fullscreenButtonTapped(isFullScreen: Bool, isVideoVertical: Bool, item: MuviPlayer.MuviPlayerItem?) {
    ///
  }
  
  func backButtonTapped() {
    ///
  }
  
  func playbackDidEnd(player: AVPlayer){
    selectedContentIndex = selectedContentIndex + 1
    if selectedContentIndex < offlineData.count{
      guard offlineData[selectedContentIndex].status == DownloadStatus.downloaded else{
        self.changeDeviceOrientation()
        drmPlayerViewController.removeEndObserver(player: player)
        return
      }
      let muviPlayerData = offlineData[selectedContentIndex].playerData
      muviPlayerData.parentContentName = offlineData[selectedContentIndex].playerData.childContentName
      if (offlineData[selectedContentIndex].playerData.drmTokenForOffline != ""){
        self.playingContentType = .DRM
        let destination = PhoenixOfflineExpressPlayViewController.shared
        destination.muviPlayerData = muviPlayerData
        if selectedContentIndex == offlineData.count - 1{
          destination.isLastContent = true
        }
        else{
          destination.isLastContent = false
        }
        DispatchQueue.main.async {
                destination.initializePlayer()
        }
      }else{
        if self.playingContentType == .DRM{
          drmPlayerViewController.removeEndObserver(player: player)
          self.openNonDRMPlayer(muviPlayerData: muviPlayerData)
          return
        }
      }
    }
  }

  func playbackDidEnd(player: MuviVideoPlayer){
    selectedContentIndex = selectedContentIndex + 1
    if selectedContentIndex < offlineData.count{
      guard offlineData[selectedContentIndex].status == DownloadStatus.downloaded else{
        self.changeDeviceOrientation()
        nondrmPlayerViewController.removeEndObserver(player: player)
        return
      }
      let muviPlayerData = offlineData[selectedContentIndex].playerData
      muviPlayerData.parentContentName = offlineData[selectedContentIndex].playerData.childContentName
      if (offlineData[selectedContentIndex].playerData.drmTokenForOffline != ""){
        if self.playingContentType == .NON_DRM{
          nondrmPlayerViewController.removeEndObserver(player: player)
          self.openDRMPlayer(muviPlayerData: muviPlayerData)
          return
        }
      }else{
        self.playingContentType = .NON_DRM
        let playerViewController = NonDRMOfflineViewController.shared
        self.appD.comingFromDownloads = true
       // playerViewController.playerDelagte = self
        
        playerViewController.isFullScreen = true
        playerViewController.muviPlayerData = muviPlayerData
        playerViewController.isComingFromOffline = true
        
        if selectedContentIndex == offlineData.count - 1{
          playerViewController.isLastContent = true
        }
        else{
          playerViewController.isLastContent = false
        }
        DispatchQueue.main.async {
            playerViewController.initializePlayer()
        }
      }
    }    
  }
  
}

extension UIViewController{
  func changeDeviceOrientationLandscape(){
    let appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    appD.restrictRotation = .landscape
    if #available(iOS 16.0, *) {
      self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .landscapeLeft)
    } else {
      UIDevice.current.setValue(UIDeviceOrientation.landscapeLeft.rawValue, forKey: "orientation")
    }
    UIViewController.attemptRotationToDeviceOrientation()
   }
  
  func changeDeviceOrientation(){
    let appD : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    appD.restrictRotation = .portrait
    if #available(iOS 16.0, *) {
      self.requestGeometryUpdate(for: UIApplication.shared.connectedScenes.first as? UIWindowScene, with: .portrait)
    } else {
      UIDevice.current.setValue(UIDeviceOrientation.portrait.rawValue, forKey: "orientation")
    }
    UIViewController.attemptRotationToDeviceOrientation()
   }
}
