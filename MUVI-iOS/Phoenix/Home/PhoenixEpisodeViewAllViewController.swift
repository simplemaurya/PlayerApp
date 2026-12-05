//
//  PhoenixEpisodeViewAllViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation

protocol PhoenixEpisodeViewAllDelegate : AnyObject {
    func goToMultipartDetailsPage(indexValue: Int)
}

class PhoenixEpisodeViewAllViewController: UIViewController, VideoResolutionViewControllerDelegate {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var episodeViewAllCollectionView: UICollectionView!
  var statusBarStyle: UIStatusBarStyle = .lightContent
    var noContentLabel: UILabel!
    
    weak var episodeViewAllDelegate : PhoenixEpisodeViewAllDelegate?
    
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
    
    let multipartViewModel = MultipartViewModel()
    var muvi_uniq_id:String = ""
    var afterloginDownloadButtonClicked = false
    var movie_stream_uniq_id:String!
    var isDownloadClicked = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    var isPlayListVc : Int?
    var currentVideoContentUuid : String = ""
    var playlistID = ""
    var fromNestedvod: Bool?
    var isFirst = true
    var page = 1
    var perPage = 18
    var contentParentUUID  = ""
    var adminPlaylistData = AdminPlayListContentList()

    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.setUpCallBack()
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
      self.view.addSubview(ProgressIndicator.shared.activityIndicator)
  }
  
    override func viewWillAppear(_ animated: Bool) {
        MuviDownloadManager.shared.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.multipartViewModel.episodeContentList = episodeContentList
        self.appD.allowRotate = false
       
        self.contentParentUUID =  self.dataAarray.first?.contentParentUuid ?? ""
        if playlistID == ""{
            self.multipartViewModel.getLavel1Data(parentUuid: contentParentUUID,isFromViewAll: true, page: 1,perPage: 18)
            self.dataAarray.removeAll()
        }
        if (self.appD.fromPaymentPage){
            self.appD.fromPaymentPage = false
            return
        }
        else if (self.appD.loginPlay) {
            if self.multipartViewModel.isDownloadClicked {
                DispatchQueue.main.async {
                    ProgressIndicator.shared.show()
                    self.appD.loginPlay = false
                    self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.currentDownloadContent.movieUniqueId ?? "", true, downloadContent: self.multipartViewModel.currentDownloadContent, isPlaylist: true)
                }
            } else {
                self.multipartViewModel.actionAfterPayment()
            }
        }
        else if self.isDownloadClicked{
            DispatchQueue.main.async {
                ProgressIndicator.shared.show()
                self.appD.loginPlay = false
                self.multipartViewModel.isPPVSuncsFunc(contentUuid: self.multipartViewModel.muvi_uniq_id, true)
            }
        }
        
        self.multipartViewModel.isDownloadClicked = (self.multipartViewModel.isDownloadClicked == true) ? self.multipartViewModel.isDownloadClicked : self.isDownloadClicked
        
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

      if Reachability.isConnectedToNetwork() == false {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.episodeViewAllCollectionView.isScrollEnabled = false
        self.episodeViewAllCollectionView.isUserInteractionEnabled = false
      }
    }
    
    //MARK: - Setup Call Backs
    private func setUpCallBack(){
        //show Payment Alert Action
        multipartViewModel.showPaymentAlertAction = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        //send To Payment View Controller
        multipartViewModel.sendToPaymentViewController = { data, bulkdownload in
            //TODO: - Send to Phoenix Payment VC
            self.goToPaymentVc(data: data)
        }
        
        //Go To Video Resolution Controller
        multipartViewModel.goToVideoResolutionController = { data,success in
            if success {
                let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: "VideoResolutionViewController") as! VideoResolutionViewController
                destination.delegate = self
                destination.currentVideoData = data
                self.present(destination, animated: false, completion: nil)
            }
        }
        
        multipartViewModel.showToast = { code in
            if code == "No resolution" {
                self.view.makeToast(message: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_RESOLUTION_FOUND)) !!!", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
        multipartViewModel.finishInfinteScroll = { success in
            self.episodeViewAllCollectionView.finishInfiniteScroll()
        }
        
        multipartViewModel.setEpisodeContentResponse = {
            dataArray, totalEpisode, page,isFromCache,fromBulkDownload in
            if let childContent = dataArray.childContent
            {
                for data in childContent{
                    self.dataAarray.append(data)
                }
            }
            self.episodeViewAllCollectionView.reloadData()
        }
        
        multipartViewModel.showHideShimmerEffect = { status in
            if status{
                self.shimmer.startShimmeringEffect()
            }else{
                self.shimmer.stopShimmeringEffect()
            }
            
        }
    }
    
    //MARK: - Initial Setup
    private func initialSetup(){
        MuviDownloadManager.shared.delegate = self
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
        self.multipartViewModel.isInternetAvailable = Reachability.isConnectedToNetwork()
        
        
       // self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        //Configure the Navigation Bar
        self.configureNavBar()
        self.setBackgroundColor()
        
        self.episodeViewAllCollectionView.delegate = self
        self.episodeViewAllCollectionView.dataSource = self
        self.episodeViewAllCollectionView.register(UINib(nibName: Storyboard.PHOENIX_EPISODE_VIEWALL_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_EPISODE_VIEWALL_COLLECTIONVIEW_CELL)
        self.episodeViewAllCollectionView.backgroundColor = UIColor.clear
        
        self.multipartViewModel.contentType = 1

      //Add Observer For The Default
      NotificationCenter.default.addObserver(self, selector: #selector(self.nowPlayingVideoDetails(_:)), name: NSNotification.Name(rawValue: "nowPlayingDetails"), object: nil)
        
        if self.playlistID == ""{
            self.shimmer = ViewallShimmer(frame: self.view.bounds)
            self.view.addSubview(shimmer)
            let indicatorView = CustomInfiniteIndicator(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
            indicatorView.startAnimating()
            self.episodeViewAllCollectionView.infiniteScrollIndicatorView = indicatorView
            self.episodeViewAllCollectionView.infiniteScrollIndicatorView?.backgroundColor = .clear
            self.episodeViewAllCollectionView.infiniteScrollIndicatorMargin = 40
            self.episodeViewAllCollectionView.infiniteScrollTriggerOffset = 500
            self.episodeViewAllCollectionView.addInfiniteScroll { [weak self] (colview) in
                if self?.isFirst ?? false == true{
                    self?.isFirst = false
                    return
                }
                  else{
                        self?.page = (self?.page ?? 0)+1
                        self?.multipartViewModel.getLavel1Data(parentUuid: self?.contentParentUUID ?? "",isFromViewAll: true,page:  self?.page ?? 1,perPage: 18)
                    }
            }
            self.episodeViewAllCollectionView.beginInfiniteScroll(false)
        }
    }

  @objc func nowPlayingVideoDetails(_ no:NSNotification) {
    if let data = no.userInfo as? [String: Bool]{
      let check = data["data"] ?? false
      if check {
        self.currentVideoContentUuid = ""
        self.appD.currentVideoContentUuid = ""
        self.episodeViewAllCollectionView.reloadData()
      }
    }
  }
    
    func configureNavBar(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        if isPlayListVc == 1 {
            vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS), for: .normal)
        } else {
          vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.EPISODES), for: .normal)
        }
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func backAction(){
        self.multipartViewModel.isDownloadClicked = self.isDownloadClicked
        self.appD.isPlaying = true
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func searchButtonAction(){
        //Send To The Search VC
        self.tabBarController?.selectedIndex = 1
    }
    
    //MARK: Move to Phoenix Payment VC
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
            self.appD.selectedContentUUID = multipartViewModel.selectedContentUuid
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.rootParentUuid)
            paymentVc.multiPartContentUUIDs.append(multipartViewModel.selectedContentUuid)
        }
        
        paymentVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(paymentVc, animated: true)
    }
}

//MARK: - Delegate and Data Source for the collection View
extension PhoenixEpisodeViewAllViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataAarray.count 
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = episodeViewAllCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_EPISODE_VIEWALL_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixEpisodeViewAllCollectionViewCell else {
            return UICollectionViewCell()
        }
        cell.episodeData = self.dataAarray[indexPath.item]
        cell.downloadButton.tag = indexPath.item
        cell.downloadButton.addTarget(self, action: #selector(self.downloadButtonAction), for: .primaryActionTriggered)
        
        cell.nowPlayingOverlay.isHidden = true
        cell.nowPlayingLabel.isHidden = true

        if self.isPlayListVc == 1 {
          cell.contentDesc.isHidden = true
          cell.seasonName.isHidden = true
          cell.nowPlayingLabel.textColor = UIColor.buttonColor()
            
            if (GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected) && (self.currentVideoContentUuid == self.dataAarray[indexPath.item].contentUuid) {
                cell.nowPlayingLabel.isHidden = false
                cell.nowPlayingOverlay.isHidden = false
            }
            else if self.currentVideoContentUuid != "", self.currentVideoContentUuid == self.dataAarray[indexPath.item].contentUuid && self.playlistID != "" && self.playlistID ==  self.appD.currentPlayingPlaylist {
                cell.nowPlayingOverlay.isHidden = false
                cell.nowPlayingLabel.isHidden = false
            }
            else {
                cell.nowPlayingOverlay.isHidden = true
                cell.nowPlayingLabel.isHidden = true
            }
            
            //Hide overlay, episode name and duration for vod playlist if poster is present, else show episode name only
            cell.overlayImage.isHidden = true
            
            //MARK: Download
            cell.muviDownloadButton.delegate = self
            cell.muviDownloadButton.tag = indexPath.item
            cell.muviDownloadButton.setup(for: self.dataAarray[indexPath.item].contentUuid, parentUuid: self.adminPlaylistData.contentUuid, delegate: self, isOffline: false)
        }
       
        else if fromNestedvod == true {
            //Show content name and duration
            cell.episodeTitle.isHidden = false
            cell.seasonName.isHidden = false
            cell.overlayImage.isHidden = false
        }
       
        //MARK: Download
        let isFeed = self.dataAarray[indexPath.item].videoDetails?.isFeed ?? true //not a live content
        let shouldShowDownload = (isPlayListVc == 1 && //From playlist vc
                                 self.appD.isOfflineDownloadEnabled && //store offline enabled
                                 isFeed == false)
        cell.isHiddenDownload = !shouldShowDownload
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if (self.dataAarray[0].posters?.mobileApps?[0].fileUrl == ""){
            return CellSize.shared.getPortrateCellSize()
        } else {
           // let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.dataAarray[0].posters?.mobileApps?[0].fileUrl ?? "")
            let cellSize = CellSize.shared.getPortrateCellSize()
            let width = cellSize.width
            let height = cellSize.height
            if UIDevice.current.userInterfaceIdiom == .pad && self.appD.targetName == Target.targetName{
                return CGSize(width: width + 03, height: height + 03)
            }
            return CGSize(width: width, height: height)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if UIDevice.current.userInterfaceIdiom == .pad && self.appD.targetName == Target.targetName{
            return 34
        }
        return 24
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
      if Reachability.isConnectedToNetwork() == true {
        //MARK: - Go To Multipart Page
        episodeViewAllDelegate?.goToMultipartDetailsPage(indexValue: indexPath.row)
        self.navigationController?.popViewController(animated: true)
      } else {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.episodeViewAllCollectionView.isScrollEnabled = false
        self.episodeViewAllCollectionView.isUserInteractionEnabled = false
      }
    }
}

extension PhoenixEpisodeViewAllViewController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = true
        }
        self.episodeViewAllCollectionView.isScrollEnabled = true
        self.episodeViewAllCollectionView.isUserInteractionEnabled = true
        self.episodeViewAllCollectionView.reloadData()
      }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        //
    }
    
}

extension PhoenixEpisodeViewAllViewController {
    @objc func downloadButtonAction(sender: UIButton) {
        self.muvi_uniq_id = self.dataAarray[sender.tag].contentUuid ?? ""
        self.multipartViewModel.muvi_uniq_id = self.muvi_uniq_id
        self.multipartViewModel.self.contentUuid = self.muvi_uniq_id
        self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: sender.tag, isPlayList: 0)
        downloadContentVideo()
    }
    
    @objc func downloadContentVideo(){
        if self.isInternetAvailable{
            if (defaults.string(forKey: "Keylogin") != nil){
                self.afterloginDownloadButtonClicked = true
                self.isDownloadClicked = true
                self.afterCheckWifiDownload(index: 0)
            }
            else{
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
                let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
                viewController.mainTabbar = self.tabBarController
                viewController.modalPresentationStyle = .fullScreen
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
        self.isDownloadClicked = true
        self.present(viewController, animated: false, completion: nil)
    }
    
    func afterCheckWifiDownload(index: Int){
        self.movie_stream_uniq_id = self.muvi_uniq_id
        
        CoreDataHelper.fetchDownloadData { downloaddata in
            let currentDownloadIndex = downloaddata.firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == self.movie_stream_uniq_id})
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
    
    func getResolutionValue(resolution: videoDetails?, videoData: MuviPlayerModel?) {
        if (resolution != nil && videoData != nil){
            self.multipartViewModel.downloadVideo(resolution: resolution!, videoData: videoData!)
        }
        else{
            print("data not found to download")
        }
    }
}


//MARK: - Download
extension PhoenixEpisodeViewAllViewController: MuviDownloadManagerDelegate {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        if self.adminPlaylistData.contentUuid == content.contentDetails?.contentParentUuid {
            if let downloadIndex = self.dataAarray.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}) {
                let downloadIndexPath = IndexPath(row: downloadIndex, section: 0)
                
                DispatchQueue.main.async {
                    if let cell = self.episodeViewAllCollectionView.cellForItem(at: downloadIndexPath) as? PhoenixEpisodeViewAllCollectionViewCell {
                        if progress == 1.0 {
                            cell.muviDownloadButton.status = .downloaded
                        }
                        else {
                            cell.muviDownloadButton.status = .downloading
                        }
                    }
                }
            }
        }
    }
}

extension PhoenixEpisodeViewAllViewController: MuviDownloadButtonDelegate {
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            self.downloadPlaylistContent(index: sender.tag)
            break
        case .downloading, .intermediate:
            break
        case .downloaded:
            break
        }
    }
    
    func downloadPlaylistContent(index: Int) {
        print("📥 Playlist \(index)")
        self.noInternetView?.isHidden = Reachability.isConnectedToNetwork()

        if Reachability.isConnectedToNetwork() {
            guard UserDefaults.standard.string(forKey: "Keylogin") != nil else {
                self.goToLoginVC()
                return
            }

            self.isDownloadContentAuthorized(index: index, self.dataAarray[index], self.adminPlaylistData)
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
                
                let indexPath = IndexPath(row: index, section: 0)
                if let cell = self.episodeViewAllCollectionView.cellForItem(at: indexPath) as? PhoenixEpisodeViewAllCollectionViewCell {
                    self.multipartViewModel.downloadButton = cell.muviDownloadButton
                    self.multipartViewModel.downloadButton.delegate = self
                }
                
                self.multipartViewModel.isDownloadClicked = true
                self.multipartViewModel.content_types_id = "1"
                self.multipartViewModel.childForDownload = content
                self.multipartViewModel.selectedContentUuid = content?.contentUuid ?? ""
                self.multipartViewModel.rootParentUuid = content?.rootParentUuid ?? ""
                self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: index, isPlayList: self.isPlayListVc ?? 0)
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
