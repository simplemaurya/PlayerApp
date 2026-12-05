//
//  PhoenixAudioViewAllViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 30/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation



protocol PhoenixAudioViewAllDelegate : AnyObject {
    func goToMultipartAudioDetailsPage(indexValue: Int)
}

class PhoenixAudioViewAllViewController: UIViewController {
    
    
    
    //MARK: - IBOutlets and Variables
    var noContentLabel: UILabel!
    
    @IBOutlet weak var audioViewAllTableView: UITableView!
    private var stickyPlayerTableSpacing: StickyAudioPlayerTableSpacing?


    var statusBarStyle: UIStatusBarStyle = .lightContent
    //Variables
    var episodeContentList: ParentContentList!
    // Variable used for storing Child Content List
    var dataAarray: [ContentList] = [ContentList]()
    
    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    //Shimmer view
    var shimmer: ViewallShimmer!

    //Is Coming from Playlist
    var isComingFromPlaylist: Int?
    
    weak var audioViewAllDelegate : PhoenixAudioViewAllDelegate?
    
    
    let pollsViewModel = PollsViewModel.shared
    let multipartViewModel = MultipartViewModel()
    
    var currentAudioPlayingUuid : String?
    var isLoadedFirstTime : Int = 0
    var isAudioPlaying : Bool? {
        didSet {
            if isLoadedFirstTime == 1 {
                self.audioViewAllTableView.reloadData()
            }
        }
    }
    
    var isDownloadClicked = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    var afterloginDownloadButtonClicked = false
    var downloadButton: MuviDownloadButton!
    var isFirst = true
    private var hasRequestedInitialPage = false
    var page = 1
    var perPage = 18
    var contentParentUUID  = ""
    var maturityRating = 0
    var currentPlaylistUuid: String?
    var structureUuid: String?
    var playlistData: [AdminPlayListContentList]?
    var parentName: String?
    
    //MARK: - Life Cycycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.configureNavBar()
        self.callBackForModel()
        changeStatusBarStyle()
    }

  //MARK: - Override the Status Bar
  override var preferredStatusBarStyle: UIStatusBarStyle {
    return statusBarStyle
  }
  func changeStatusBarStyle(){
    switch appD.themeType {
    case 0: statusBarStyle = .lightContent
    case 1: statusBarStyle = .default
    default: break
    }
    setNeedsStatusBarAppearanceUpdate()
  }
  
  override func viewDidAppear(_ animated: Bool) {
      super.viewDidAppear(animated)
      
  }
  
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if stickyPlayerTableSpacing == nil {
            stickyPlayerTableSpacing = StickyAudioPlayerTableSpacing(tableView: audioViewAllTableView, tabBarController: tabBarController)
        }
        stickyPlayerTableSpacing?.updateInsets()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        MuviDownloadManager.shared.delegate = self
        
        //Notification
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        //Audio equalizer
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateEqualizer(notification:)), name:Notification.Name(rawValue: "update_equalizer"), object: nil)
        
        self.appD.allowRotate = false
        
        self.updateAudioMiniViewForProfile()
      
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            if self.multipartViewModel.isDownloadClicked {
                DispatchQueue.main.async {
                    self.appD.loginPlay = false
                    self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id, true, downloadContent: self.multipartViewModel.currentDownloadContent, isPlaylist: true)
                }
            }
            else {
                self.multipartViewModel.actionAfterPayment()
            }
        }
        else if self.isDownloadClicked{
            DispatchQueue.main.async {
                self.appD.loginPlay = false
                self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id, true)
            }
        }
        self.contentParentUUID =  self.dataAarray.first?.contentParentUuid ?? ""
        self.multipartViewModel.isDownloadClicked = (self.multipartViewModel.isDownloadClicked == true) ? self.multipartViewModel.isDownloadClicked : self.isDownloadClicked
        if isComingFromPlaylist == 1 {
          self.multipartViewModel.isPlayList = 1
          self.multipartViewModel.playListArray = self.dataAarray
           // self.multipartViewModel.getLavel1Data(parentUuid: playlistData?[0].contentUuid ?? "",isFromViewAll: true, page: 1,perPage: 18, fromAudioViewAll: true)
            print("Data Array Count :::: \(dataAarray.count)")
        } else {
          self.multipartViewModel.isPlayList = 0
            if !hasRequestedInitialPage {
                hasRequestedInitialPage = true
                page = 1
                self.dataAarray.removeAll()
                self.multipartViewModel.getLavel1Data(parentUuid: contentParentUUID,isFromViewAll: true, page: page,perPage: perPage, fromAudioViewAll: true)
            }
        }
        
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        
        self.audioViewAllTableView.reloadData()
        self.updateTabbarStickyPlayerView()
      if Reachability.isConnectedToNetwork() == false {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.audioViewAllTableView.isScrollEnabled = false
        self.audioViewAllTableView.isUserInteractionEnabled = false
      }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.appD.fromViewAll = true
    }
    
    //MARK: - Initial setUp for the View
    private func initialSetup(){
      self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        AudioPlayerManager.shared.pausePlayerInBackgrd = false
      //Add The No Internet Views Over the Window
      if UIApplication.shared.keyWindow != nil {
        let appWindow =  UIApplication.shared.keyWindow!
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        //Configure No Content Label
        self.noContentLabel = UILabel(frame: CGRect(x: 0, y: (self.view.frame.size.height/2)-30, width: self.view.frame.size.width, height: 30))
        self.view.addSubview(self.noContentLabel)
        self.noContentLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND)
        self.noContentLabel.font = UIFont.showLabel()
        self.noContentLabel.textColor = UIColor.white
        self.noContentLabel.textAlignment = .center
        self.noContentLabel.isHidden = true
        
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.setBackgroundColor()
        self.audioViewAllTableView.delegate = self
        self.audioViewAllTableView.dataSource = self
        self.audioViewAllTableView.backgroundColor = .clear
        //Season Details Table View Cell
        self.audioViewAllTableView.register(UINib(nibName: "PhoenixSeasonDetailsAudioTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixSeasonDetailsAudioTableViewCell")
        audioViewAllTableView.infiniteScrollIndicatorMargin = 0
        // Set custom trigger offset
        audioViewAllTableView.infiniteScrollTriggerOffset = 500
        audioViewAllTableView.addInfiniteScroll { [weak self] (tableView) -> Void in
            
            //For Playlist No need to call API
            if self?.isComingFromPlaylist == 1 {
                self?.audioViewAllTableView.finishInfiniteScroll()
                return
            }
            
            if self?.isFirst ?? false == true{
                self?.isFirst = false
                return
            }
              else{
                    self?.page = (self?.page ?? 0)+1
                    self?.multipartViewModel.getLavel1Data(parentUuid: self?.contentParentUUID ?? "",isFromViewAll: true,page:  self?.page ?? 1,perPage: 18)
                }
        }
        // load initial data
        audioViewAllTableView.beginInfiniteScroll(false)
        self.shimmer = ViewallShimmer(frame: self.view.bounds)
        // self.view.addSubview(shimmer)
        

        self.multipartViewModel.contentType = 2
        
        let viewcontroller = PhoenixAudioMiniViewController.shared
        viewcontroller.phoenixAudioPlayerDelegate = self
        
        let miniVc = PhoenixAudioMiniViewController.sharedVc
        miniVc.phoenixAudioPlayerDelegate = self
        
        multipartViewModel.ParentContentList = episodeContentList

        if isComingFromPlaylist != 1 {
            self.episodeContentList.childContent?.removeAll()
        }
        
      NotificationCenter.default.addObserver(self, selector: #selector(refreshAudioData(_:)), name: Notification.Name("audioMiniClose"), object: nil)

      NotificationCenter.default.addObserver(self, selector: #selector(audioMiniPlayStatus(_:)), name: Notification.Name("audioMiniPlayStatus"), object: nil)
    }
    
    //MARK: - Setup NavBar
    func configureNavBar(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        if self.isComingFromPlaylist == 1 {
          vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.TRACKS), for: .normal)
        } else {
          vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_ALL), for: .normal)
        }
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction(){
        self.multipartViewModel.isDownloadClicked = self.isDownloadClicked
        if ProgressIndicator.shared.activityIndicator.isAnimating {
            return
        }
        AudioPlayerManager.shared.pausePlayerInBackgrd = true
        self.navigationController?.popViewController(animated: true)
    }
    
    
    //MARK: - Call Backs
    func callBackForModel(){
        multipartViewModel.showAudioMiniViewForViewAll = { success, audiodata, audiodatamodel, audioadinfo in
            if success {
                //Push Notification
                self.appD.homeAodData = audiodata ?? nil
                
                let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
                self.appD.isComingFromOffline = false
                self.appD.isAudioAddonPlaying = false
                self.appD.isAudioChannelPlaying = false
                self.currentAudioPlayingUuid = self.appD.currentAudioPlayingId
                viewcontroller.posterUrl = self.multipartViewModel.endLevelChildPoster
                viewcontroller.name = self.multipartViewModel.endLevelChildName
                //For Playlist
                if self.isComingFromPlaylist == 1 {
                    print("Current ==== View All Playlist UUID ::: \(self.currentPlaylistUuid)")
                    viewcontroller.rootParentUuid = self.currentPlaylistUuid
                    viewcontroller.isPlaylist = 1
                } else {
                    print("Cuurent ==== View All Root Parent UUID ::: \(audiodata?.rootParentUuid)")
                    viewcontroller.isPlaylist = 0
                    viewcontroller.rootParentUuid = audiodata?.rootParentUuid
                }
                viewcontroller.maturityRatingMinAge = self.maturityRating
                
                //Custom data for media log
                viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
                viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
                viewcontroller.customData.contentName = self.multipartViewModel.endLevelChildName
                viewcontroller.customData.contentCreatedBy = audiodata?.contentCreatedBy ?? ""
                viewcontroller.customData.userType = audiodata?.userType ?? ""
                
                //MARK: Audio ad
                viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
                viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
                AudioAd.shared.isAudioAdPlaying = false
                AudioAd.shared.currentTrackInfo = nil
                AudioAd.shared.isSliderSeeking = false
                AudioAd.shared.currentAudioURL =  self.appD.homeAodData?.audioDetails?.fileUrl
                AudioAd.shared.currentAudioResumeTime = audiodatamodel?.resumeTime ?? 0.0
                NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
                self.appD.isAudioPostRollPlaying = false
                
                //MARK: Repeat & shuffle
                Audio.shared.nextShuffleSet.removeAll()
                Audio.shared.shuffleLoop.removeAll()
                
                self.appD.mediaCustomData = viewcontroller.customData
                
                let def = UserDefaults.standard
                def.setValue("Yes", forKey: "showMini")
                def.synchronize()
                
                if let matchedContent = self.dataAarray.first(where: { $0.contentUuid == audiodata?.contentUuid }) {
                    self.fetchCategorySubPolls(contentData: matchedContent)
                }
                
                
                if MuviTemplate.shared.activeTemplate == .Phoenix {
                    guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                        return
                    }
                    viewcontroller.phoenixAudioPlayerDelegate = self
                    viewcontroller.tabBarControllerRef = tabBarController
                    
                    //MARK: Audio ad
                    tabBarController.audioStickyPlayer.isHidden = true
                    
                    //MARK: Audio Bitrate
                    viewcontroller.audioBitrates.removeAll()
                    viewcontroller.selectedBitrate = -1
                    
                    if audiodata?.audioDetails?.isFeed == true {
                        let hlsPath = audiodata?.audioDetails?.hlsPath
                        viewcontroller.currentURL = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                        Audio.shared.url = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                    } else {
                        viewcontroller.currentURL = audiodata?.audioDetails?.fileUrl ?? ""
                        Audio.shared.url = audiodata?.audioDetails?.fileUrl ?? ""
                    }
                   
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
                    viewcontroller.phoenixAudioPlayerDelegate = self
                    viewcontroller.tabBarControllerRef = tabBarController
                    
                    //MARK: Audio ad
                    tabBarController.audioStickyPlayer.isHidden = true
                    
                    //MARK: Audio Bitrate
                    viewcontroller.audioBitrates.removeAll()
                    viewcontroller.selectedBitrate = -1
                    
                    if audiodata?.audioDetails?.isFeed == true {
                        let hlsPath = audiodata?.audioDetails?.hlsPath
                        viewcontroller.currentURL = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                        Audio.shared.url = ((hlsPath?.isEmpty == false) ? hlsPath : audiodata?.audioDetails?.fileUrl) ?? ""
                    } else {
                        viewcontroller.currentURL = audiodata?.audioDetails?.fileUrl ?? ""
                        Audio.shared.url = audiodata?.audioDetails?.fileUrl ?? ""
                    }
                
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
        }
        
        //send To Payment View Controller
        multipartViewModel.sendToPaymentViewController = { data, bulkdownload in
            //TODO: - Send to Phoenix Payment VC
            self.goToPaymentVc(data: data)
        }
        
        //show Payment Alert Action
        multipartViewModel.showPaymentAlertAction = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //MARK: - Reload Table View
        multipartViewModel.reloadTableView = { success in
            DispatchQueue.main.async {
                self.audioViewAllTableView.reloadData()
            }
        }
        
        multipartViewModel.goToLoginPage = { success in
            if success {
                self.gotoLoginPage()
            }
        }
        
        multipartViewModel.finishInfinteScroll = { success in
            self.audioViewAllTableView.finishInfiniteScroll()
        }
        
        multipartViewModel.setEpisodeContentResponse = {
            dataArray, totalEpisode, page,isFromCache, fromBulkDownload in
            if let childContent = dataArray.childContent
            {
                for data in childContent{
                    let isDuplicate = self.dataAarray.contains {
                        guard let existingUuid = $0.contentUuid,
                              let incomingUuid = data.contentUuid else { return false }
                        return existingUuid == incomingUuid
                    }
                    if isDuplicate { continue }
                    self.dataAarray.append(data)
                    self.episodeContentList.childContent?.append(data)
                    self.multipartViewModel.allTypesAudioChildList.append(data)
                }
            }
            self.audioViewAllTableView.reloadData()
        }
        
        multipartViewModel.showHideShimmerEffect = { status in
            if status{
                self.shimmer.startShimmeringEffect()
            }else{
                self.shimmer.stopShimmeringEffect()
            }
            
        }

        multipartViewModel.showProgressIndicator = { show in
            if show {
                ProgressIndicator.shared.show()
            }
            else {
                ProgressIndicator.shared.hide()
            }
        }
    }
    
    //MARK: - Go to Payment VC
    func goToPaymentVc(data: String){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.page = data
        paymentVc.isMultipartContent = true
        
        if multipartViewModel.contentLevel == 2 {
            self.appD.selectedContentUUID = multipartViewModel.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.contentParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
        }
        else if multipartViewModel.contentLevel == 1 {
            self.appD.selectedContentUUID = multipartViewModel.rootParentUuid
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
        }
        else if multipartViewModel.contentLevel == 0 {
          paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
          paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
          self.appD.selectedContentUUID = multipartViewModel.selectedContentUuid
        }
      paymentVc.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(paymentVc, animated: true)
    }
    
    //MARK: - Season Table Cell
    func configSeasonTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixSeasonDetailsAudioTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_AUDIOMULTIPART_EPISODE_CELL, for: indexPath) as! PhoenixSeasonDetailsAudioTableViewCell
        
        //MARK: Download
        cell.fromAudioAdminPlaylist = (self.isComingFromPlaylist == 1) ? true : false
        
        cell.childContentDetails = self.episodeContentList?.childContent?[safe: indexPath.row]
        
        //MARK: Set equalizer for audio content
        if currentAudioPlayingUuid == self.episodeContentList?.childContent?[safe: indexPath.row]?.contentUuid {
            //For audio playlist
            if self.isComingFromPlaylist == 1 {
                if self.currentPlaylistUuid == self.appD.playingPlaylistId {
                    cell.audioOverlayImage.isHidden = false
                    if self.isAudioPlaying == true {
                        cell.audioEqualizerImage.isHidden = true
                        cell.activityIndicator.startAnimating()
                    } 
                    else {
                        cell.audioEqualizerImage.isHidden = false
                        cell.activityIndicator.stopAnimating()
                    }
                }
                else {
                    cell.audioEqualizerImage.isHidden = true
                    cell.activityIndicator.stopAnimating()
                    cell.audioOverlayImage.isHidden = true
                }
            }
            //For audio details
            else {
                cell.audioOverlayImage.isHidden = false
                if self.isAudioPlaying == true {
                  cell.audioEqualizerImage.isHidden = true
                  cell.activityIndicator.startAnimating()
                } 
                else {
                  cell.audioEqualizerImage.isHidden = false
                  cell.activityIndicator.stopAnimating()
                }
            }
        }
        else {
         cell.audioEqualizerImage.isHidden = true
         cell.activityIndicator.stopAnimating()
         cell.audioOverlayImage.isHidden = true
       }
        
        cell.btnExpand.tintColor = UIColor.textColor()
        cell.btnExpand.isHidden = false
        cell.btnExpand.addTarget(self, action: #selector(self.songMenuButtonAction(sender:)), for: .touchUpInside)
        cell.btnExpand.tag = indexPath.row
        
        //MARK: Download
        cell.btnDownload.delegate = self
        cell.btnDownload.tag = indexPath.row
      
        if self.appD.isOfflineDownloadEnabled &&
            self.episodeContentList?.childContent?[indexPath.row].audioDetails?.fileUrl != nil &&
            self.episodeContentList?.childContent?[indexPath.row].offlineDownloadEnabled ?? false == true {
           cell.btnDownload.isHidden = false
        } else {
           cell.btnDownload.isHidden = true
        }
            
        if self.episodeContentList?.childContent?[safe: indexPath.row]?.audioDetails?.isFeed == true {
            cell.btnDownload.isHidden = true
        }
      
        cell.btnDownload.movieStreamUniqueId = self.episodeContentList?.childContent?[indexPath.row].contentUuid
        if self.multipartViewModel.downloadButton != nil {
            self.multipartViewModel.downloadButton.delegate = self
        }
        self.multipartViewModel.downloadButton = cell.btnDownload
        if isComingFromPlaylist == 1 {
            cell.btnDownload.setup(for: self.episodeContentList?.childContent?[safe: indexPath.row]?.contentUuid, parentUuid: self.playlistData?[0].contentUuid, delegate: self)
        } else {
            cell.btnDownload.setup(for: self.episodeContentList?.childContent?[safe: indexPath.row]?.contentUuid, parentUuid: self.episodeContentList?.childContent?[safe: indexPath.row]?.contentParentUuid, delegate: self)
        }
        self.multipartViewModel.downloadButtons[self.episodeContentList?.childContent?[safe: indexPath.row]?.contentUuid ?? ""] = cell.btnDownload
        
        cell.freeTagWidthConst.constant = 0
        
        return cell
    }
    
    
    @objc func songMenuButtonAction(sender: UIButton) {
        guard self.episodeContentList?.childContent?.count ?? 0 > 0 else {
            return
        }
          
        let selectedChildContent = self.episodeContentList?.childContent?[sender.tag].contentUuid
        if let contentList = self.episodeContentList?.childContent {
            if contentList.contains(where: { $0.contentUuid == selectedChildContent }) {
                // If a match exists, print the matching content
                if let contentData = contentList.first(where: { $0.contentUuid == selectedChildContent }) {
                    let vc = PlayListStoryboardManager.instantiateViewController(.AudioPlayerMenuSheetViewController, from: .Playlist) as! AudioPlayerMenuSheetViewController
                    vc.contentList = contentData
                    vc.contentUuid = contentData.contentUuid ?? ""
                    vc.contentName = contentData.contentName ?? ""
                    vc.contentDuration = contentData.audioDetails?.duration ?? ""
                    vc.posterImageUrl = contentData.posters?.mobileApps?[0].fileUrl ?? ""
                    vc.contentType = 2
                    vc.isLive = (contentData.audioDetails?.isFeed as? Bool == true) ? 1 : 0
                    vc.delegate = self
                    vc.isComingFromDetailsPage = true
                    vc.modalPresentationStyle = .overFullScreen
                    self.present(vc, animated: true)
                    return
                }
            }
        }
    }
    
//    func setupDownloadButton(btnDownload:MuviDownloadButton, index: Int){
//        btnDownload.progressColor = .clear
//        btnDownload.outlineColor = .clear
//        btnDownload.progressTextColor = .clear
//        btnDownload.downloadImageColor = UIColor.textColor()
//        btnDownload.progress = 0.0
//        btnDownload.downloadImage = UIImage.gifImageWithName("downloading_icon")?.images?.first
//        btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")
//        btnDownload.downloadCompleteImage = UIImage(named: "downloaded.png")
//        btnDownload.delegate = self
//        btnDownload.showProgress = true
//        btnDownload.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
//        let offlineVideoContent = VideoDetailsEntity.fetchData().first(where: {$0.movieStreamUniqueId == self.dataAarray[index].contentUuid})
//        if offlineVideoContent != nil{
//            if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
//                if let audioData = CoreDataHelper.fetchModelsForUniqueId(with: offlineVideoContent?.movieStreamUniqueId ?? "") {
//                    if audioData.downloadStatus == DownloadStatus.downloaded{
//                        btnDownload.status = .downloaded
//                    }else{
//                        btnDownload.status = .intermediate
//                    }
//                } else {
//                    btnDownload.status = .intermediate
//                }
//            }else{
//                btnDownload.status = .downloaded
//            }
//        }else{
//            btnDownload.downloadImageColor = UIColor.textColor()
//            btnDownload.status = .download
//        }
//        btnDownload.statusLabel = UILabel()
//    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.isAudioPlaying = false
        self.appD.isAudioPlaying = false
        self.currentAudioPlayingUuid = ""
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
    //MARK: - Go to Login
    func gotoLoginPage(){
        self.stopCurrentPlayer()
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }


  //MARK: - Audio Mini Closed
  @objc func refreshAudioData(_ notification : Notification) {
  if let data = notification.userInfo as? [String: Bool]{
    let check = data["data"] ?? false
    if check {
        self.appD.currentAudioPlayingId = ""
        self.appD.isAudioPlaying = false
        self.currentAudioPlayingUuid = ""
        self.isAudioPlaying = false
        self.audioViewAllTableView.reloadData()
      }
    }
  }

  //MARK: - Audio Mini Play Status -- Play or Pause
  @objc func audioMiniPlayStatus(_ notification : Notification) {
    if let data = notification.userInfo as? [String: Bool]{
      let check = data["data"] ?? false
      if check {
        self.isAudioPlaying = true
        self.appD.isAudioPlaying = true
      } else {
        self.isAudioPlaying = false
        self.appD.isAudioPlaying = false
      }
      self.audioViewAllTableView.reloadData()
    }
  }
}
extension PhoenixAudioViewAllViewController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.dataAarray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       return self.configSeasonTableCell(tableView, cellForRowAt: indexPath)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return .zero
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        //MARK: Do not play audio if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid
        if Reachability.isConnectedToNetwork() == true {
        if self.episodeContentList?.childContent?[indexPath.row].audioDetails == nil {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        } else {
            self.audioViewAllDelegate?.goToMultipartAudioDetailsPage(indexValue: indexPath.row)
            Audio.shared.miniPlayerIsLoading = true
            self.multipartViewModel.callFromVc = 1
            self.appD.playingPlaylistId = self.playlistData?[0].contentUuid
            self.multipartViewModel.episodeContentList = self.episodeContentList
          self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: indexPath.row, isPlayList: self.isComingFromPlaylist ?? 0)
            self.multipartViewModel.playEndLevelAudioContent(content: self.episodeContentList?.childContent ?? [ContentList](), index: indexPath.row)
            self.multipartViewModel.allTypesAudioChildList = self.episodeContentList?.childContent ?? [ContentList]()
            self.audioViewAllTableView.reloadData()
        }
      } else {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.audioViewAllTableView.isScrollEnabled = false
        self.audioViewAllTableView.isUserInteractionEnabled = false
      }
    }
}
extension PhoenixAudioViewAllViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = true
        }
        self.audioViewAllTableView.isScrollEnabled = true
        self.audioViewAllTableView.isUserInteractionEnabled = true
        self.audioViewAllTableView.reloadData()
      }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        
    }
}

extension PhoenixAudioViewAllViewController : PhoenixAudioPlayerDelegate {
    func isAudioPlaying(status: Bool) {
        if status == true {
            self.isAudioPlaying = true
            self.appD.isAudioPlaying = true
        } else {
            self.isAudioPlaying = false
            self.appD.isAudioPlaying = false
        }
        self.audioViewAllTableView.reloadData()
    }
    func getCurrentAudioDetails(audioUuid: String, indexPath: Int) {
        if self.appD.isAudioPlaying{
            self.appD.currentAudioPlayingId = audioUuid
            self.currentAudioPlayingUuid = audioUuid
            
            if let matchedContent = self.dataAarray.first(where: { $0.contentUuid == audioUuid }) {
                self.fetchCategorySubPolls(contentData: matchedContent)
            } else {
                print("No matching content found for UUID: \(audioUuid)")
            }
            
            self.audioViewAllTableView.reloadData()
        }
    }
    func audioMiniClosed(playerStatus: Bool) {
        if playerStatus == true {
            self.currentAudioPlayingUuid = ""
            self.appD.currentAudioPlayingId = ""
            self.isAudioPlaying = false
            self.audioViewAllTableView.reloadData()
        }
    }
}


// MARK:  - MuviDownloadButton Delegates, MuviDownloadManagerDelegate
extension PhoenixAudioViewAllViewController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        if self.playlistData?[0].contentUuid == content.contentDetails?.contentParentUuid {
            if let currentContentIndex = self.episodeContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}){
                let currentIndexPath = IndexPath(row: currentContentIndex, section: 0)
                
                DispatchQueue.main.async {
                    if let currentCell = self.audioViewAllTableView.cellForRow(at: currentIndexPath) as? PhoenixSeasonDetailsAudioTableViewCell{
                        currentCell.btnDownload.status = (progress == 1.0) ? .downloaded : .downloading
                        currentCell.btnDownload.setNeedsLayout()
                        currentCell.btnDownload.layoutIfNeeded()
                    }
                }
            }
        }
    }
    
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            if isComingFromPlaylist == 1 {
                self.downloadPlaylistContent(index: sender.tag)
            }
            else {
                if self.multipartViewModel.allTypesAudioChildList.count > 0{
                    self.multipartViewModel.aodChildParentName = self.parentName ?? ""
                    self.multipartViewModel.isDownloadClicked = true
                    self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: sender.tag, isPlayList: 0)
                    self.multipartViewModel.selectedContentUuid = self.multipartViewModel.allTypesAudioChildList[sender.tag].contentUuid ?? ""
                    self.multipartViewModel.downloadContentVideo(allTypesChildList: self.multipartViewModel.allTypesAudioChildList[sender.tag], index: sender.tag)
                }
            }
            break
        case .downloading:
            print(state)
            break
        case .intermediate:
            print(state)
            break
        case .downloaded:
            print(state)
            break
        }
    }
    
}

extension PhoenixAudioViewAllViewController {
    @objc func downloadContentVideo(){
            
        if self.isInternetAvailable{
            if (defaults.string(forKey: "Keylogin") != nil){
                self.afterloginDownloadButtonClicked = true
                self.isDownloadClicked = true
                self.afterCheckWifiDownload(index: 0, movieStreamUniqueId: self.multipartViewModel.selectedContentUuid)
            }
            else{
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
                let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
                viewController.mainTabbar = self.tabBarController
                viewController.modalPresentationStyle = .fullScreen
                //viewController.content_types_id = self.muvi_uniq_id
                //viewController.mainPageComing = "no"
                self.isDownloadClicked = true
                self.present(viewController, animated: false, completion: nil)
            }
        }
        else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
    }
    
    func goToLoginVC() {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .fullScreen
        //viewController.content_types_id = self.muvi_uniq_id
        //viewController.mainPageComing = "no"
        self.isDownloadClicked = true
        self.present(viewController, animated: false, completion: nil)
    }
    
    func afterCheckWifiDownload(index: Int, movieStreamUniqueId: String) {
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == movieStreamUniqueId})
            if let downloadInex = currentDownloadIndex{
              let currentDownloadData = downloaddata[downloadInex]
              self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                self.multipartViewModel.isDownloadClicked = true
                self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id)
                ProgressIndicator.shared.show()
                return
            }
        }
    }
}

extension PhoenixAudioViewAllViewController : AudioMenuListActionDelegate, AudioMenuSelectionAction {
    func isAddToListButtonTapped(status: Bool, contentUuid: String) {
        if status == true {
            AudioPlayerManager.shared.pause()
            self.hideAudioStickyPlayer()
            self.appD.isAudioPlaying = false
            self.appD.currentAudioPlayingId = ""
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                self.gotoLoginPage()
                return
            }
            self.goToPlaylistAddAction(contentUuid: contentUuid)
        }
    }
    
    func selectedMenu(menuType: Int, contentUuid: String) {
        if menuType == 1 {
            self.goToSleepTimerAction()
        }
        else if menuType == 3 && self.appD.targetName == Target.Chilling{
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
            viewController.ambienceMenuFrom = .detailPage
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } 
        else if menuType == 4 {
            self.setDeeplink(contentUuid)
        } 
        else {
            AudioPlayerManager.shared.pause()
            self.hideAudioStickyPlayer()
            self.appD.isAudioPlaying = false
            self.appD.currentAudioPlayingId = ""
            if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
                self.gotoLoginPage()
                return
            }
            self.goToPlaylistAddAction(contentUuid: contentUuid)
        }
    }
    
    func goToSleepTimerAction(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.AUDIO_SLEEP, bundle: nil)
        let viewController : AudioSleepTimerViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.AUDIO_SLEEP_TIMER_VIEW_CONTROLLER) as! AudioSleepTimerViewController
        viewController.hidesBottomBarWhenPushed = true
        viewController.modalPresentationStyle = .overFullScreen
        viewController.closeMiniPlayer = {
            AudioPlayerManager.shared.pause()
            self.hideAudioStickyPlayer()
            self.appD.isAudioPlaying = false
            self.appD.currentAudioPlayingId = ""
        }
        self.present(viewController, animated: true)
    }
    
    func goToPlaylistAddAction(contentUuid: String){
        let vc = PlayListStoryboardManager.instantiateViewController(.ChoosePlaylistListsViewController, from: .Playlist) as! ChoosePlaylistListsViewController
        vc.contentUuid = contentUuid
        vc.selectedPlaylistType = 2
        vc.isComingFromPlayerVc = false
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: Update Equalizer
extension PhoenixAudioViewAllViewController {
    @objc func updateEqualizer(notification: Notification) {
        if let data = notification.userInfo as? [String: String]{
            let audioUuid: String = data["audioUuid"] ?? ""
            //let audioIndex: String = data["index"] ?? ""
            self.appD.currentAudioPlayingId = audioUuid
            self.currentAudioPlayingUuid = audioUuid
            self.audioViewAllTableView.reloadData()
        }
    }
}

//MARK: - Share
extension PhoenixAudioViewAllViewController {
    func setDeeplink(_ contentuuid: String = "") {
        guard self.episodeContentList?.childContent?.count ?? 0 > 0 else {
            return
        }
        
        DispatchQueue.main.async {
            if let contentList = self.episodeContentList?.childContent, contentList.contains(where: { $0.contentUuid == contentuuid }) {
                if let contentData = contentList.first(where: { $0.contentUuid == contentuuid }) {
                    ProgressIndicator.shared.show()
                    
                    if self.isComingFromPlaylist == 1 {
                        guard self.playlistData?.count ?? 0 > 0 else {
                            ProgressIndicator.shared.hide()
                            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                            return
                        }
                        
                        let selectContentData = self.playlistData?[0].playlistContentList?.filter({$0.contentUuid == contentuuid})
                        if selectContentData?[0].rootParentUuid != selectContentData?[0].contentUuid{
                        let deeplinkData = Deeplink(contentUuid: contentuuid,
                                                    rootParentUuid: selectContentData?[0].rootParentUuid,
                                                    seasonUuid: selectContentData?[0].contentParentUuid,
                                                    structureUuid: selectContentData?[0].structureUuid,
                                                    isParent: "\(selectContentData?[0].isParent ?? 0)",
                                                    contentLevel: "\(selectContentData?[0].contentLevel ?? 0)",
                                                    contentAssetType: "2",
                                                    isPlaylist: "1",
                                                    contentCreatedBy: selectContentData?[0].contentCreatedBy,
                                                    maturityRating: "\(selectContentData?[0].maturityRating ?? 0)",
                                                    userType: selectContentData?[0].userType,
                                                    contentName: selectContentData?[0].contentName,
                                                    contentPoster: selectContentData?[0].posters?.mobileApps?[0].fileUrl ?? "")
                        deeplinkData.shareContent(from: self)
                       }else{
                          let deeplinkData = Deeplink(contentUuid: contentuuid,
                                                     rootParentUuid: selectContentData?[0].rootParentUuid,
                                                     seasonUuid: selectContentData?[0].contentParentUuid,
                                                     structureUuid: selectContentData?[0].structureUuid,
                                                     isParent: "\(selectContentData?[0].isParent ?? 0)",
                                                     contentLevel: "\(selectContentData?[0].contentLevel ?? 0)",
                                                     contentAssetType: "2",
                                                     isPlaylist: "0",
                                                     contentCreatedBy: selectContentData?[0].contentCreatedBy,
                                                     maturityRating: "\(selectContentData?[0].maturityRating ?? 0)",
                                                     userType: selectContentData?[0].userType,
                                                     contentName: selectContentData?[0].contentName,
                                                     contentPoster: selectContentData?[0].posters?.mobileApps?[0].fileUrl ?? "")
                         deeplinkData.shareContent(from: self)
                       }
                        return
                    }
                    else {
                        let deeplinkData = Deeplink(contentUuid: contentData.contentUuid,
                                                    rootParentUuid: contentData.rootParentUuid,
                                                    seasonUuid: contentData.contentParentUuid,
                                                    structureUuid: contentData.structureUuid,
                                                    isParent: "\(contentData.isParent ?? 1)",
                                                    contentLevel: "\(contentData.contentLevel ?? 0)",
                                                    contentAssetType: "2",
                                                    isPlaylist: "\(self.isComingFromPlaylist ?? 0)",
                                                    contentCreatedBy: contentData.contentCreatedBy,
                                                    maturityRating: "\(self.episodeContentList.maturityRating ?? 0)",
                                                    userType:self.episodeContentList.userType,
                                                    contentName: contentData.contentName, 
                                                    contentPoster: contentData.posters?.mobileApps?[0].fileUrl ?? "")
                        deeplinkData.shareContent(from: self)
                        return
                    }
                }
            }
        }
    }
}

extension PhoenixAudioViewAllViewController {
    func fetchCategorySubPolls(contentData: ContentList){
        //Polls Check
        self.pollsViewModel.newPollData.removeAll()
        print("Sub Categories::: \(String(describing: contentData.contentSubCategoryUuid))")
        print("Categories::: \(String(describing: contentData.contentCategoryUuid))")
        
        var combinedCategories: [String] = []
        if let categories = contentData.categories {
            combinedCategories = categories.compactMap { $0.categoryUuid }
            print("Categories Array::: \(combinedCategories)")
        }
        
        self.pollsViewModel.category = combinedCategories
        self.pollsViewModel.contentUuid = contentData.contentUuid ?? ""
        self.pollsViewModel.currentContentList = contentData
    }
}

//MARK: - Playlist Download
extension PhoenixAudioViewAllViewController {
    func downloadPlaylistContent(index: Int) {
        print("📥 Playlist \(index)")
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()
        
        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                self.goToLoginVC()
                return
            }
            
            self.isDownloadContentAuthorized(index: index, self.multipartViewModel.allTypesAudioChildList[index], self.playlistData?[0])
        }
    }
    
    func isDownloadContentAuthorized(index: Int, _ content: ContentList?, _ adminplaylist: AdminPlayListContentList?) {
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == content?.contentUuid && $0.contentDetails?.contentParentUuid == content?.contentParentUuid})
            if let downloadInex = currentDownloadIndex{
                let currentDownloadData = downloaddata[downloadInex]
                self.multipartViewModel.cancelDownloadAction(data: currentDownloadData)
            }
            else{
                let downloadContentData = self.setDownloadData(content, adminplaylist)
                self.multipartViewModel.isDownloadClicked = true
                self.multipartViewModel.content_types_id = "2"
                self.multipartViewModel.childForDownload = content
                self.multipartViewModel.selectedContentUuid = content?.contentUuid ?? ""
                self.multipartViewModel.rootParentUuid = content?.rootParentUuid ?? ""
                self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: index, isPlayList: self.isComingFromPlaylist ?? 0)
                self.multipartViewModel.isPPVSuncsFunc(contentUuid: content?.contentUuid ?? "", true, downloadContent: downloadContentData, isPlaylist: true)
                ProgressIndicator.shared.show()
                return
            }
        }
    }
    
    func setDownloadData(_ content: ContentList?, _ adminplaylist: AdminPlayListContentList?) -> ContentDetailsEntityModel {
        self.multipartViewModel.childForDownload = content
        
        var downloadContent = ContentDetailsEntityModel()
        downloadContent.contentName = content?.contentName
        downloadContent.parentName = adminplaylist?.contentName
        downloadContent.permalink = content?.contentUuid
        downloadContent.contentLevel = 2
        downloadContent.contentParentUuid = adminplaylist?.contentUuid ?? ""
        downloadContent.movieUniqueId = content?.contentUuid
        downloadContent.movieStreamUniqueId = content?.contentUuid
        downloadContent.parentPoster = adminplaylist?.posters?.mobileApps?[0].fileUrl
        downloadContent.isParent = (content?.contentLevel?.stringValue == "1") ? "2": "1"
        downloadContent.chromeCastPoster = content?.posters?.mobileApps?[0].fileUrl
        downloadContent.parentBanner = adminplaylist?.banners?.mobileApps?[0].fileUrl
        downloadContent.parentStory = adminplaylist?.contentDesc
        downloadContent.childName = content?.contentName
        downloadContent.childPoster = content?.posters?.mobileApps?[0].fileUrl
        downloadContent.childStory = content?.contentDesc
        downloadContent.contentTypesId = "\(String(describing: content?.contentAssetType ?? 0))"
        downloadContent.episodeNumber = adminplaylist?.contentUuid ?? ""
        downloadContent.contentRootParentUuid = adminplaylist?.contentUuid ?? ""
        downloadContent.bulkDownload = "false"
        downloadContent.addToQueue = true
        downloadContent.seasonName = adminplaylist?.contentName ?? ""
        downloadContent.seasonNumber = adminplaylist?.contentUuid ?? ""
        downloadContent.seasonPoster = adminplaylist?.posters?.mobileApps?[0].fileUrl
        downloadContent.isAdminPlaylist = true
        downloadContent.isUserPlaylist = false
        downloadContent.isContentParent = content?.contentLevel ?? 0
        downloadContent.contentCreatedBy = content?.contentCreatedBy
        downloadContent.uploadedUserType = content?.userType
      
        return downloadContent
    }
}
