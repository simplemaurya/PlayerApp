//
//  PhoenixAdminPlayListViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 09/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK
import QuickLook

class PhoenixDocumentPlayListViewContoller: UIViewController {

  //MARK: - IBoutlets and Variables
  @IBOutlet weak var adminPlaylistTableView: UITableView!
  @IBOutlet weak var viewMoreButton: UIButton!
  @IBOutlet var seasonHeaderView: UIView!
  @IBOutlet weak var seasonButton: UIButton!
  
  //VARIABLES
  var statusBarStyle: UIStatusBarStyle = .lightContent
  var headerHeight = CGFloat(0.0)
  var currentConnectivityType : ConnectivityType?
  var downloadButton: MuviDownloadButton!
  var shimmer: AodMultiPartShimmer!
  var levelConfigHeading: LevelConfigData?
  var alertUtility = AlertUtility()
  let apiQueue = OperationQueue()
  var permalink: String?
  var structureUuid: String?
  var contentDesc = ""
  var contentName = ""
  var videoDurations:String?
  var content_types_id:String?
  var content_types_id_for_relatedcontent:String?
  let appD = UIApplication.shared.delegate as! AppDelegate
  var dataAarray: [ContentList] = [ContentList]()
  var langChoose:String!
  var offset = 1
  var series_number:String! = ""
  var muvi_uniq_id:String = ""
  var poster = ""
  var noInternetView : PhoenixNoInternetView!
  var isInternetAvailable: Bool = false

  //View Model
  let multipartViewModel = MultipartViewModel()

  var relatedcontent_total_count = 0

  //Video Details Variables
  var playerViewController = MuviPlayerViewController.shared
  var videoData:MuviPlayerModel?
  var licenseUrl:String = ""
  var played_length:String = ""
  var playTraier:String = ""
  var movieUrls:String!
  var isResume:Bool = false
  var content_type:String = ""
  var isLiveStreamContent:Bool = false
  var isDownloadClicked = false
  //PPV Details Variables
  var PPVData: PPVCheckModel?
  //Is Parent
  var Isparent = ""
  var isParent = false
  var isRootParent = false
  var path = ""
  var isEpisode = false

  //Button Sheet
  var isButtonSheetShowing: Bool = false
  var seasonDataArray: [ContentList] = []
  var seasonHeaderName : String = ""
  var seasonButtonTitle : String = ""
  var episodeName: String = ""
  var currentSelectedSeason = 0
  var allowedLevel = 0
  var isLoadedFirst = false
    
  // Media-log enhancement
  var contentCreatedBy: String = ""
  var userType: String = ""

  var playlistData = [AdminPlayListContentList]()

  var episodeContentList : ParentContentList?{
    didSet {
      self.adminPlaylistTableView.reloadData()
    }
  }
    
  var fileURL: URL?

  //MARK: - Lifecycle Methods Starts Here
  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.   
    self.setUpTableView()
    self.setUpCallBack()
    self.initialSetUp()
    self.changeStatusBarStyle()
    self.setUpNavigationBarMenu()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
  }


  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(true)
    if !self.view.contains(ProgressIndicator.shared.activityIndicator){
      self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    }
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    self.appD.allowRotate = false
    
      
      
    if (self.appD.fromPaymentPage){
      self.appD.fromPaymentPage = false
      return
    }
    else if (self.appD.loginPlay) {
      self.multipartViewModel.actionAfterPayment()
    }
    else if self.isDownloadClicked{
      self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id, true)
    }

    //self.view.addSubview(ProgressIndicator.shared.activityIndicator)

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
   
     if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
     tabBarController.updateAudioStricyPlayerPortion(viewController: self)
     }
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

  //MARK: - Initial Setup For the View
  private func initialSetUp(){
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
    self.isInternetAvailable = Reachability.isConnectedToNetwork()
    //Shimmer
    shimmer = AodMultiPartShimmer(frame: self.view.bounds)
    self.view.addSubview(shimmer)
    
    self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "", isResumeCalled: true) { succeeded in
      if succeeded {
          self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
      }
     }

  }
  //MARK: - Call Backs for The VC
  private func setUpCallBack(){
    //AppD
    self.appD.reloadTableView = { success in
      if success {
        self.adminPlaylistTableView.reloadData()
      }
    }

    //Hide Table View
    multipartViewModel.hideTableView = { success in
      if success {
        self.adminPlaylistTableView.isHidden = true
      }
    }

    //Show Hide Shimmer
    multipartViewModel.showHideShimmerEffect = { success in
      if success {
        self.shimmer.startShimmeringEffect()
      } else {
        self.shimmer.stopShimmeringEffect()
      }
    }
    self.multipartViewModel.reloadTableView = { succss in
      if succss {
        self.adminPlaylistTableView.reloadData()
      }
    }

    self.multipartViewModel.noInternet = { success in
      if success {
        if self.noInternetView != nil{
          self.noInternetView.isHidden = false
        }
      } else {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = true
        }
      }
    }

      self.multipartViewModel.previewDocument = {success in
          if success{
              self.openDocument()
          }
      }
      
    self.multipartViewModel.setPlayListParentContent = { data in
   //   let filtered = data.filter {$0.documentDetails?.fileUrl != nil}
      self.episodeContentList = ParentContentList(childContent: data)
      self.multipartViewModel.allTypesDocumentChildList = self.episodeContentList?.childContent ?? [ContentList]()
      self.multipartViewModel.episodeContentList = self.episodeContentList
    }

    //Go to YoutubePlayer
    self.multipartViewModel.gotoYoutubePlayer = { success in
      if success {
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as! YoutubeVideoViewController
        let navCon:UINavigationController = UINavigationController(rootViewController: destination)
        destination.thirdparty_url = self.videoData?.thirdparty_url
        navCon.modalPresentationStyle = .fullScreen
        self.present(navCon, animated: true, completion: nil)
      }
    }

    //Go to HTML player
    self.multipartViewModel.gotoHtmlPlayer = { success in
      if success {
        let storyboard : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc : Html5VideoPlayer = storyboard.instantiateViewController(withIdentifier: "html") as! Html5VideoPlayer

        vc.titleNav = "HTML Player"
        vc.movieUrl = self.videoData?.thirdparty_url

        let navigationController = UINavigationController(rootViewController: vc)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: true, completion: nil)
      }
    }

    //Go To PLayer
    self.multipartViewModel.gotoPlayerViewController = { success, data, code in
      if success {
        let playerViewController = MuviPlayerViewController.shared
        playerViewController.muviPlayerData = data
        playerViewController.code = code
        playerViewController.modalPresentationStyle = .fullScreen
        self.present(playerViewController, animated: true, completion: nil)
      }
    }

    //Show Alert Utility
    self.multipartViewModel.showAlertUtility = { msg in
      self.alertUtility.showAlertDefault(vc: self, message: msg)
    }


    //Show Alert
    self.multipartViewModel.showAlert = { alert in
      self.present(alert, animated: false, completion: nil)
    }

    //go To LoginPage
    self.multipartViewModel.goToLoginPage = { success in
      if success {
        self.gotoLoginPage()
      }
    }

    //send To Payment View Controller
    self.multipartViewModel.sendToPaymentViewController = { data, bulkdownload in
      //TODO: - Send to Phoenix Payment VC
      self.goToPaymentVc(data: data)
    }

    //show Payment Alert Action
    self.multipartViewModel.showPaymentAlertAction = { alert in
      self.present(alert, animated: true, completion: nil)
    }

    //Show Audio Mini View
    self.multipartViewModel.showAudioMiniView = { success, audiodata, audiodatamodel, audioadinfo in
      if success {
          //Push Notification
          self.appD.homeAodData = audiodata ?? nil
          
            let viewcontroller = PhoenixAudioMiniViewController(nibName: "PhoenixAudioMiniViewController", bundle: nil)
            self.appD.isComingFromOffline = false
            self.appD.isAudioAddonPlaying = false
            self.appD.isAudioChannelPlaying = false
            
            viewcontroller.posterUrl = self.multipartViewModel.endLevelChildPoster
            viewcontroller.name = self.multipartViewModel.endLevelChildName
            viewcontroller.contentParentUuid = self.multipartViewModel.contentParentUuid
            viewcontroller.isPlaylist = 1
            viewcontroller.rootParentUuid = self.multipartViewModel.playlistUuid // audiodata?.rootParentUuid

            //Custom data for media log
            viewcontroller.customData.userName = UDConstant.getStringFromDefaults(key: UDKey.DISPLAY_NAME)
            viewcontroller.customData.userEmail = UDConstant.getStringFromDefaults(key: UDKey.REGISTEREDEMAIL)
            viewcontroller.customData.contentName = self.multipartViewModel.endLevelChildName
            viewcontroller.customData.contentCreatedBy = self.contentCreatedBy
            viewcontroller.customData.userType = self.userType
          
            //MARK: Audio ad
            viewcontroller.setAudioAdInfo(preroll: audioadinfo?.preRoll, midroll: audioadinfo?.midRoll, postroll: audioadinfo?.postRoll)
            viewcontroller.currentAdPlayer = "PhoenixAudioMiniViewController"
            AudioAd.shared.isAudioAdPlaying = false
            AudioAd.shared.currentTrackInfo = nil
            AudioAd.shared.isSliderSeeking = false
            AudioAd.shared.currentAudioURL = audiodata?.audioDetails?.fileUrl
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
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
              return
            }
          
            //MARK: Audio ad
            tabBarController.audioStickyPlayer.isHidden = true
            
            viewcontroller.tabBarControllerRef = tabBarController
            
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
    //MARK: - Reload Table View
    self.multipartViewModel.showProgressIndicator = { success in
      if success {
        ProgressIndicator.shared.show()
      } else {
        ProgressIndicator.shared.hide()
      }
    }

    self.multipartViewModel.showToastMessage = { message in
      self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
    }

    //MARK: - Show Internet
    self.multipartViewModel.noInternet = { success in
      if success {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.adminPlaylistTableView.isScrollEnabled = false
        self.adminPlaylistTableView.isUserInteractionEnabled = false
        ProgressIndicator.shared.hide()
      }
    }
      
    //MARK: Show alert if no data found
    self.multipartViewModel.showNoDataAlert = { success, message in
        if !success {
            self.adminPlaylistTableView.isHidden = true
            self.alertUtility.showAlertDefaultWithDismiss(vc: self, message: message, isPushed: true)
        }
    }
      
      //Set Playlist Details
      self.multipartViewModel.setPlayListDetails = { data in
          if data.count > 0 {
              self.playlistData = data
              self.contentDesc = data[0].contentDesc ?? ""
              if let banner = data[0].banners?.mobileApps?[0].fileUrl{
                self.poster = banner
              }else{
                self.poster = data[0].posters?.mobileApps?[0].fileUrl ?? ""
              }
              self.contentName = data[0].contentName ?? ""
          }
      }
  }


  //MARK: - Table View Setup
  func setUpTableView(){
    self.setBackgroundColor()
    self.adminPlaylistTableView.delegate = self
    self.adminPlaylistTableView.dataSource = self
    self.adminPlaylistTableView.tableFooterView = UIView()
    self.adminPlaylistTableView.separatorStyle = .none
    self.adminPlaylistTableView.backgroundColor = UIColor.clear
    if #available(iOS 15.0, *) {
      adminPlaylistTableView.sectionHeaderTopPadding = 0
    }

   
      //Header Table View Cell
      self.adminPlaylistTableView.register(UINib(nibName: Storyboard.PHOENIX_DOC_HEADER_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DOC_HEADER_CELL)
      
      //Document Table View Cell
      self.adminPlaylistTableView.register(UINib(nibName: Storyboard.PHOENIX_DOCUMENT_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DOCUMENT_CELL)

    //Content Info Table View Cell
    self.adminPlaylistTableView.register(UINib(nibName: "PhoenixDetailsPageInfoCell", bundle: nil), forCellReuseIdentifier: "PhoenixDetailsPageInfoCell")

    //Related Table View Cell
    self.adminPlaylistTableView.register(UINib(nibName: "PhoenixRelatedContentTableViewCell", bundle: nil), forCellReuseIdentifier: "PhoenixRelatedContentTableViewCell")
  }

  //MARK: - Setup Navigation Bar Menu
  func setUpNavigationBarMenu() {
    self.navigationController?.setNavigationBarHidden(false, animated: true)
    self.navigationController?.navigationBar.isTranslucent = false
    self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
    self.navigationController?.navigationBar.backgroundColor = .clear
    self.setBackgroundColor()

    let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
    backButton.tintColor = UIColor.textColor()
    self.navigationItem.leftBarButtonItem = backButton
      self.navigationItem.removeBarButtonGlass()
  }

  //MARK: - Back Action
  @objc func backAction(){
      if ProgressIndicator.shared.activityIndicator.isAnimating {
          return
      }
    AudioPlayerManager.shared.pausePlayerInBackgrd = true
    self.navigationController?.popViewController(animated: true)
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
    } else if multipartViewModel.contentLevel == 0 {
      self.appD.selectedContentUUID = multipartViewModel.rootParentUuid
      paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
      paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
    }
    paymentVc.hidesBottomBarWhenPushed = true
    self.navigationController?.pushViewController(paymentVc, animated: true)
  }

    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        self.hideAudioStickyPlayer()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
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

    @IBAction func viewAllButtonAction(_ sender: Any) {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let viewController : PhoenixDocumentViewAllController  = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DOCUMENT_VIEW_ALL_CONTROLLER) as! PhoenixDocumentViewAllController
        viewController.episodeContentList = self.episodeContentList
        viewController.dataAarray.removeAll()
        viewController.dataAarray.append(contentsOf: self.multipartViewModel.playListArray)
     
        viewController.playlistData = self.playlistData
        viewController.multipartViewModel.allTypesDocumentChildList.append(contentsOf:  self.multipartViewModel.playListArray)
        viewController.isComingFromPlaylist = 1
       
      //  viewController.isLoadedFirstTime = 0
       
        viewController.multipartViewModel.seasonName = self.multipartViewModel.seasonName
        viewController.multipartViewModel.seasonNumber = self.multipartViewModel.seasonNumber
        viewController.multipartViewModel.parentPosterUrls = self.poster
        
        viewController.modalPresentationStyle = .fullScreen
        viewController.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(viewController, animated: true)
    }
    
    func openDocument(){
        let previewController = QLPreviewController()
        previewController.dataSource = self

        if let url = self.episodeContentList?.childContent?[currentSelectedSeason].documentDetails?.fileUrl {
            URLSession.shared.dataTask(with: URL(string: url)!) { data, response, error in
                guard let data = data else{
                    return
                }
                let fileName = (self.episodeContentList?.childContent?[self.currentSelectedSeason].contentName ?? "") + "." + (self.episodeContentList?.childContent?[self.currentSelectedSeason].documentDetails?.fileName?.pathExtension ?? "")
                self.fileURL = FileManager().temporaryDirectory.appendingPathComponent(fileName)
                
                if let fileUrl = self.fileURL{
                   do{
                        try data.write(to:fileUrl,options: .atomic)
                        
                        if QLPreviewController.canPreview(fileUrl as QLPreviewItem){
                            previewController.currentPreviewItemIndex = 0
                            DispatchQueue.main.async {
                                self.present(previewController, animated: true,completion: nil)
                            }
                           
                        }
                    }catch{
                        print("unsupported file url")
                    }
                    
                }

            }.resume()
        }
    }

}

//MARK: - Table View Delegate and Datasource
extension PhoenixDocumentPlayListViewContoller : UITableViewDelegate, UITableViewDataSource {
  func numberOfSections(in tableView: UITableView) -> Int {
    return 3
  }

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    if section == 0{
      return 2
    } else if section == 1 {
      if self.multipartViewModel.playListArray.count ?? 0 >= 5 {
        return 5
      } else {
        return self.multipartViewModel.playListArray.count ?? 0
      }
    } else {
      return 1
    }
  }
  func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
    if section == 1 {
      return setUpSectionHeader()
    } else if section == 2 {
        return setUpSectionHeader(title: LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS), isButtonShowing: ((self.multipartViewModel.relatedcontent_array_Vod.count >= 5) ? false : true))
    } else {
      return UIView()
    }
  }

  //MARK: Header Button Action
  @objc func secHeaderButtonTapped(sender: UIButton) {
    //TODO - Need to show view all controller
    DispatchQueue.main.async {
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
      let contentListingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CONTENT_LISTING_VIEW_CONTROLLER) as! PhoenixContentListingViewController
      contentListingVC.permalink = sender.accessibilityLabel
      contentListingVC.call = "2"
      contentListingVC.titleName = LanguageTranslation.shared.getLangString(key: LanguageKey.MORE_LIKE_THIS)
      contentListingVC.modalPresentationStyle = .fullScreen
      self.navigationController?.pushViewController(contentListingVC, animated: true)
    }
  }


  func setUpSectionHeader(title:String, isButtonShowing: Bool) -> UIView? {
    let headerView = UIView()
    let headerButton = UIButton()
    let headerLabel = UILabel(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 44))
    headerView.addSubview(headerButton)
    headerView.addSubview(headerLabel)
    headerButton.anchor(headerView.topAnchor, left: nil, bottom: headerView.bottomAnchor, right: headerView.rightAnchor, topConstant: 8, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 48, heightConstant: 0)
    headerLabel.anchor(headerView.topAnchor, left: headerView.leftAnchor, bottom: headerView.bottomAnchor, right:  headerButton.leftAnchor, topConstant: 12, leftConstant: 20, bottomConstant: 0, rightConstant: 0, widthConstant: 0, heightConstant: 0)
    headerLabel.textColor = UIColor.textColor()
    headerLabel.font = UIFont.lblHeader()
    if UIDevice.current.userInterfaceIdiom == .pad{
      headerLabel.font = UIFont.lblHeader().withSize(20)
    }else{
      headerLabel.font = UIFont.lblHeader().withSize(14)
    }
    headerLabel.text = title
    headerButton.accessibilityLabel = self.permalink
    headerButton.titleLabel!.font =  UIFont.btnTitleLabel()
    headerButton.clipsToBounds = true
    headerButton.backgroundColor = UIColor.clear
    headerButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
    //View All Button Icon Image
    let viewAllOriginalImg = UIImage(named: "Icon_viewall")
    let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
    headerButton.setImage(viewAllTintedImage , for: .normal)
    headerButton.tintColor = UIColor.textColor()
    headerButton.imageEdgeInsets = UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0)
    headerButton.imageView?.contentMode = .scaleAspectFill
    headerButton.isHidden = isButtonShowing
    headerButton.addTarget(self, action: #selector(secHeaderButtonTapped(sender:)), for: .touchUpInside)
    return headerView
  }

  func setUpSectionHeader() -> UIView?{
    self.seasonButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENTS), for: .normal)
    self.seasonButton.setTitleColor(UIColor.textColor(), for: .normal)
    self.seasonButton.titleLabel?.font = UIFont.lblBold().withSize(15)
    self.seasonButton.imageView?.isHidden = true
    self.seasonHeaderView.backgroundColor = UIColor.appbackgroundColor()
    self.viewMoreButton.tintColor = UIColor.buttonColor()
    setViewAllButton()
    return self.seasonHeaderView
  }

  func setViewAllButton(){
    self.viewMoreButton.setTitle("", for: .normal)
    let viewAllOriginalImg = UIImage(named: "Icon_viewall")
    let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
    self.viewMoreButton.setImage(viewAllTintedImage, for: .normal)
    self.viewMoreButton.semanticContentAttribute = .forceRightToLeft
    self.viewMoreButton.tintColor = UIColor.textColor()
    let padding: CGFloat = 20.0
    let imageWidth = viewAllTintedImage?.size.width ?? 0
    let buttonWidth = self.viewMoreButton.bounds.width
    let leftInset = buttonWidth - imageWidth - padding
    let inset = UIEdgeInsets(top: 0, left: leftInset, bottom: 0, right: 0)
    self.viewMoreButton.imageEdgeInsets = inset
    self.viewMoreButton.imageView?.contentMode = .scaleAspectFill
    self.viewMoreButton.setTitleColor(UIColor.buttonColor(), for: .normal)
    self.viewMoreButton.titleLabel?.font = UIFont.lblBold().withSize(15)
    self.viewMoreButton.isHidden = self.multipartViewModel.playListArray.count < 6
  }




  func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
    if (section == 1 && self.multipartViewModel.playListArray.count > 0) || (section == 2 && self.multipartViewModel.relatedcontent_array_Vod.count > 0) {
      return 44.0
    }
    return 0.0
  }
    
  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell: UITableViewCell = UITableViewCell()
    if indexPath.section == 0 {
      if indexPath.row == 0 {
        return self.configHeaderCell(tableView, cellForRowAt: indexPath)
      } else if indexPath.row == 1 {
        return self.configdetailsPageInfoCell(tableView, cellForRowAt: indexPath)
      }
    } else if indexPath.section == 1 {
        return self.configDocumentCell(tableView, cellForRowAt: indexPath)
    } else if indexPath.section == 2 {
      return self.configRelatedContentCell(tableView, cellForRowAt: indexPath)
    }
    return cell
  }

  func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    if indexPath.section == 0{
      if indexPath.row == 0 {
        return UIScreen.main.bounds.size.width * 9/16
      } else if indexPath.row == 1 {
        return UITableView.automaticDimension
      }
    } else if indexPath.section == 1 {
      if self.multipartViewModel.playListArray.count == 0 {
        return 0
      } else {
        return 80
      }
    } else if indexPath.section == 2 {
      if self.multipartViewModel.relatedcontent_array_Vod.count == 0{
        return 0
      } else {
        if  self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
          let cellSize = CellSize.shared.getPortrateCellSize()
          let height : CGFloat = cellSize.height
          return height + 45
        } else {
          if let cellSize = CellSize.shared.cellSizeRelatedContent{
            let height : CGFloat = cellSize.height
            return height + 45
          } else {
            let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:  self.multipartViewModel.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
            let height : CGFloat = cellSize.height
            return height + 45
          }
        }
      }
    }
    return 44.0
  }

  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
      //MARK: Do not play audio if chromecast already connected
      if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
          UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
      
      if self.appD.airplayConnected == true {
          UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
      
    if tableView == self.adminPlaylistTableView {
        self.stopCurrentPlayer()
        self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid
      if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
        self.appD.pipFromBackground = false
        playerViewController.maximize_Player = false
        self.appD.stopPIP = true
        self.appD.pictureInPictureController.stopPictureInPicture()
      }
      if indexPath.section == 1 {
        if Reachability.isConnectedToNetwork() == true {
          self.childClickAction(indexValue: indexPath.row)
            if self.multipartViewModel.playListArray[indexPath.row].documentDetails == nil {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          } else {
              self.currentSelectedSeason = indexPath.row
              self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: indexPath.row, isPlayList: 1)
              self.multipartViewModel.playEndLevelChild(content: self.episodeContentList?.childContent?[currentSelectedSeason] ?? ContentList())
          }

        }
      }
    }
  }

  func childClickAction(indexValue: Int) {
    self.multipartViewModel.castDetails = self.multipartViewModel.playListArray[indexValue].castDetails ?? [CastDetails]()
    isLoadedFirst = true
    self.adminPlaylistTableView.reloadData()
  }

  //MARK: - configHeaderCell
  func configHeaderCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDocHeaderTableViewCell {
    let cell: PhoenixDocHeaderTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DOC_HEADER_CELL, for: indexPath) as! PhoenixDocHeaderTableViewCell
    //  cell.previewButton.addTarget(self, action: #selector(self.previewDoc(_:)), for: .touchUpInside)
      cell.selectionStyle = .none
      cell.previewButton.isHidden = true
      if self.poster != ""{
          cell.setCustomImage(posterUrl: self.poster)
      }else{
         cell.headerImage.image = UIImage(named: "no_image")
      }
      return cell
  }

  //MARK: - Preview Document Action
  @objc func previewDoc(_ sender : UIButton) {
      //MARK: Do not play audio if chromecast already connected
      if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
          UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
      
    if Reachability.isConnectedToNetwork() == true {
      //self.appD.rootParentName = ParentContentList?.contentName ?? ""
      if (self.appD.pictureInPictureController?.isPictureInPictureActive ?? false){
        self.appD.pipFromBackground = false
        playerViewController.maximize_Player = false
        self.appD.stopPIP = true
        self.appD.pictureInPictureController.stopPictureInPicture()

      }
      self.childClickAction(indexValue: self.currentSelectedSeason)

        if self.episodeContentList?.childContent?[self.currentSelectedSeason].documentDetails == nil {
        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
      } else {
        self.multipartViewModel.callFromVc = 0
        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: 0, isPlayList: 1)
          self.multipartViewModel.playEndLevelChild(content: self.episodeContentList?.childContent?[currentSelectedSeason] ?? ContentList())
      }
    } else {
      if self.noInternetView != nil {
        self.noInternetView.isHidden = false
      }
      self.adminPlaylistTableView.isScrollEnabled = false
      self.adminPlaylistTableView.isUserInteractionEnabled = false
      ProgressIndicator.shared.hide()
    }
  }

  //MARK: - Config Details Cell
  func configdetailsPageInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDetailsPageInfoCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixDetailsPageInfoCell", for: indexPath) as! PhoenixDetailsPageInfoCell
    cell.stackLiveView.isHidden = true

    cell.stackReleaseRatingGernerStackView.isHidden = true
    cell.stackStartOver.isHidden = true
    
    // Share
    cell.viewShare.isHidden = false
    cell.btnShare.addTarget(self, action: #selector(self.shareBtnTapped), for: .touchUpInside)
    
    cell.viewAddToList.isHidden = true
    cell.viewDownload.isHidden = true
    cell.viewFavourite.isHidden = true
    
      cell.lblTitle.text = self.contentName.safeDisplay
    cell.lblTitle.font = UIFont.lblBold().withSize(20)
      cell.lblDescription.text = self.contentDesc.htmlToString.safeDisplay
    cell.lblDescription.font = UIFont.lblNormal().withSize(13)
    cell.lblDirectorName.isHidden = true
    cell.stackReleaseRating.isHidden = true
      
    //If description number of line is less than 4
    if cell.lblDescription.numoflines == false {
        if cell.lblDescription.text?.isEmpty == true {
          cell.lblDescView.isHidden = true
        }
    }
    
    //If "View More" is showing
    else if cell.lblDescription.numoflines {
        //cell.stackfavTopConstraint.constant = 25
        //cell.lblDescTop.constant = 13
        cell.contentGenreHeight.constant = 25
    }
      
    if cell.viewDownload.isHidden, cell.viewShare.isHidden, cell.viewFavourite.isHidden, cell.viewAddToList.isHidden{
      cell.contentActionButtonsView.isHidden = true
    }
    if self.appD.targetName == "Red Eye Valley" || self.appD.targetName == "Sigma" {
          cell.viewDownload.isHidden = true
    }
    return cell
  }

  //MARK: - Config Related Content Table Cell
  func configRelatedContentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixRelatedContentTableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: "PhoenixRelatedContentTableViewCell", for: indexPath) as! PhoenixRelatedContentTableViewCell
    cell.relatedContentList = self.multipartViewModel.relatedcontent_array_Vod
    cell.relatedContentDelegate = self
    return cell
  }

  //MARK: - Document Table Cell
  func configDocumentCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDocumentCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DOCUMENT_CELL, for: indexPath) as! PhoenixDocumentCell
    cell.childContentDetails = self.multipartViewModel.playListArray[indexPath.row]
    cell.btnDownload.isHidden = true
    cell.freeTagWidthConst.constant = 0
    cell.btnExpand.isHidden = false
    cell.btnExpand.tag = indexPath.row
    cell.btnExpand.imageView?.tintColor = UIColor.textColor()
    cell.btnExpand.addTarget(self, action: #selector(showDocumentMiniView(sender:)), for: .touchUpInside)
    return cell
  }
  
  @objc func showDocumentMiniView(sender : UIButton){
      let index = sender.tag
      guard let data = self.episodeContentList?.childContent?[index] else {
          return
      }
      
    let vc = PlayListStoryboardManager.instantiateViewController(.DocumentMenuSheetViewController, from: .Playlist) as! DocumentMenuSheetViewController
      vc.contentList = data
      vc.contentUuid = data.contentUuid ?? ""
      vc.contentName = data.contentName ?? ""
      if let fileExtension = data.documentDetails?.fileName?.pathExtension{
        vc.documentType = (fileExtension.uppercased()) + " " + LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENT)
      }
      vc.posterImageUrl = data.posters?.mobileApps?[0].fileUrl ?? ""
      vc.contentType = 2
      vc.isComingFromDetailsPage = true
      vc.delegate = self
      vc.modalPresentationStyle = .overFullScreen
      self.present(vc, animated: true)
  }
}

//MARK: - NoInternet
extension PhoenixDocumentPlayListViewContoller : NoInternetConnectionViewDelegate {
  func refreshCurrentViewController(sender: UIButton) {
    if self.isInternetAvailable{
        if self.noInternetView != nil{
            self.noInternetView.isHidden = true
        }
      self.adminPlaylistTableView.isScrollEnabled = true
      self.adminPlaylistTableView.isUserInteractionEnabled = true
      ProgressIndicator.shared.hide()
      //Shimmer
      shimmer = AodMultiPartShimmer(frame: self.view.bounds)
      self.view.addSubview(shimmer)
      self.multipartViewModel.getPlayListData(contentUuid: self.permalink ?? "") { succeeded in
            if succeeded {
                self.multipartViewModel.getRelatedContent(contentUuid: self.permalink ?? "")
            }
      }
    }
  }

  func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
    self.isInternetAvailable = isInternetAvailable
  }
}

extension PhoenixDocumentPlayListViewContoller : PhoenixAudioViewAllDelegate, RelatedContentDelegate , PhoenixAmbienceMenuClickDelegate{
  func gotoDetailsPage(destination: UIViewController) {
    if self.appD.topViewController() != destination{
        destination.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(destination, animated: true)
    }
  }

  func handleChildContentClickAudio(content: Muvi6APISDK.ContentList) {
    //Handle Child Click Action
    self.multipartViewModel.playEndLevelChild(content: content)
  }

  func goToMultipartAudioDetailsPage(indexValue: Int) {
    self.multipartViewModel.castDetails = self.multipartViewModel.playListArray[indexValue].castDetails ?? [CastDetails]()
    isLoadedFirst = true
    if let cell = adminPlaylistTableView.cellForRow(at: IndexPath(item: 2, section: 0)) as? PhoenixSeasonDetailsTableViewCell{
      cell.seasonEpisodeCollectionView.scrollToItem(at: IndexPath(item: indexValue, section: 0), at: .left, animated: true)
    }
    self.adminPlaylistTableView.reloadData()
  }
    func ambienceMenuClicked() {

        if self.isInternetAvailable{
            
            if (defaults.string(forKey: "Keylogin") != nil){
                
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
                viewController.ambienceMenuFrom = .detailPage
                viewController.modalPresentationStyle = .fullScreen
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
                
            }else{
                self.gotoLoginPage()
            }
        }else{
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
            }
        }
        

    }

}

//MARK: - Share
extension PhoenixDocumentPlayListViewContoller {
  @objc func shareBtnTapped() {
      self.shareContent(isparent: true)
  }
  
  func shareContent(isparent: Bool = true, contentuuid: String = "") {
    //        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) == nil {
    //            self.gotoLoginPage()
    //            return
    //        }
            
            DispatchQueue.main.async {
                if isparent {
                    ProgressIndicator.shared.show()
                    let deeplinkData = Deeplink(contentUuid: self.permalink,
                                                rootParentUuid: self.permalink,
                                                seasonUuid: "",
                                                structureUuid: self.structureUuid,
                                                isParent: "0",
                                                contentLevel: "",
                                                contentAssetType: "6",
                                                isPlaylist: "1",
                                                contentCreatedBy: self.contentCreatedBy,
                                                maturityRating: "\(self.episodeContentList?.maturityRating ?? 0)",
                                                userType: self.userType,
                                                contentName: self.contentName,
                                                contentPoster: self.poster)
                    deeplinkData.shareContent(from: self)
                    return
                }
                else {
                    guard self.playlistData.count > 0 else {
                        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_SHARE_THIS_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        return
                    }
                    
                    ProgressIndicator.shared.show()
                    
                    let selectContentData = self.playlistData[0].playlistContentList?.filter({$0.contentUuid == contentuuid})
                    let deeplinkData = Deeplink(contentUuid: contentuuid,
                                                rootParentUuid: selectContentData?[0].rootParentUuid,
                                                seasonUuid: selectContentData?[0].contentParentUuid,
                                                structureUuid: selectContentData?[0].structureUuid,
                                                isParent: "\(selectContentData?[0].isParent ?? 0)",
                                                contentLevel: "\(selectContentData?[0].contentLevel ?? 0)",
                                                contentAssetType: "6",
                                                isPlaylist: "0",
                                                contentCreatedBy: selectContentData?[0].contentCreatedBy,
                                                maturityRating: "\(selectContentData?[0].maturityRating ?? 0)",
                                                userType: selectContentData?[0].userType,
                                                contentName: selectContentData?[0].contentName,
                                                contentPoster: selectContentData?[0].posters?.mobileApps?[0].fileUrl ?? "")
                    deeplinkData.shareContent(from: self)
                    return
                }
            }
        }
    
}

extension PhoenixDocumentPlayListViewContoller:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        
        return fileURL! as QLPreviewItem
    }
}

extension PhoenixDocumentPlayListViewContoller:DocumentMenuSelectionAction{
  func selectedMenu(menuType: Int, contentUuid: String) {
    if menuType == 1 {
        self.shareContent(isparent: false, contentuuid: contentUuid)
    }
  }
  
}
