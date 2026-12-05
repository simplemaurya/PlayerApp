//
//  PhoenixDocumentViewAllController.swift
//  MUVI-iOS
//
//  Created by Muvi on 11/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation
import QuickLook


protocol PhoenixDocumentViewAllDelegate : AnyObject {
    func goToMultipartDocumentPage(indexValue: Int)
}

class PhoenixDocumentViewAllController: UIViewController {
    
    //MARK: - IBOutlets and Variables
    var noContentLabel: UILabel!
    
    @IBOutlet weak var documentViewAllTableView: UITableView!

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
    
    weak var documentViewAllDelegate : PhoenixDocumentViewAllDelegate?
    
    
    let multipartViewModel = MultipartViewModel()
    
    var isDownloadClicked = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    var afterloginDownloadButtonClicked = false
    var downloadButton: MuviDownloadButton!
    var isFirst = true
    var page = 1
    var perPage = 18
    var contentParentUUID  = ""
    var rootParentUUID  = ""
  
    var fileURL: URL?
    var selectedIndex = -1
  
    var seasonName = ""
    var seasonPoster = ""
    var seasonNumber = ""
  
   var playlistData: [AdminPlayListContentList]?
    
    //MARK: - Life Cycycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.configureNavBar()
        self.callBackForModel()
        self.initialSetup()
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
    
    override func viewWillAppear(_ animated: Bool) {
        //Notification
     
        if !self.view.contains(ProgressIndicator.shared.activityIndicator){
          self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        self.appD.allowRotate = false
        self.multipartViewModel.isDownloadClicked = self.isDownloadClicked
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
             
        MuviDownloadManager.shared.delegate = self
        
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
        
        self.updateTabbarStickyPlayerView()
      if Reachability.isConnectedToNetwork() == false {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = false
        }
        self.documentViewAllTableView.isScrollEnabled = false
        self.documentViewAllTableView.isUserInteractionEnabled = false
      }
    }

    
    //MARK: - Initial setUp for the View
    private func initialSetup(){
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
      //Add The No Internet Views Over the Window
      if UIApplication.shared.keyWindow != nil {
        let appWindow =  UIApplication.shared.keyWindow!
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
          appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
     
        self.contentParentUUID =  self.dataAarray.first?.contentParentUuid ?? ""
      
        if self.isComingFromPlaylist != 1 {
            self.dataAarray.removeAll()
            self.episodeContentList.childContent?.removeAll()
            self.multipartViewModel.parentUuid = contentParentUUID
            self.multipartViewModel.getChildContent(permalink: self.rootParentUUID, isFromDocViewAll: true, perPage: 18)
        //    self.multipartViewModel.getLavel1Data(parentUuid: contentParentUUID,isFromViewAll: true, page: 1,perPage: 18, fromAudioViewAll: true)
        }
      
        self.documentViewAllTableView.reloadData()
      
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
        self.documentViewAllTableView.delegate = self
        self.documentViewAllTableView.dataSource = self
        self.documentViewAllTableView.backgroundColor = .clear
        //Season Details Table View Cell
        self.documentViewAllTableView.register(UINib(nibName: Storyboard.PHOENIX_DOCUMENT_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_DOCUMENT_CELL)
        documentViewAllTableView.infiniteScrollIndicatorMargin = 0
        // Set custom trigger offset
        documentViewAllTableView.infiniteScrollTriggerOffset = 500
        documentViewAllTableView.addInfiniteScroll { [weak self] (tableView) -> Void in
          
          if self?.isComingFromPlaylist == 1 {
              self?.documentViewAllTableView.finishInfiniteScroll()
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
        documentViewAllTableView.beginInfiniteScroll(false)
        self.shimmer = ViewallShimmer(frame: self.view.bounds)
//        self.view.addSubview(shimmer)
        self.multipartViewModel.contentType = 6
        
        multipartViewModel.ParentContentList = episodeContentList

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
          vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENTS), for: .normal)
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
        AudioPlayerManager.shared.pausePlayerInBackgrd = true
        self.navigationController?.popViewController(animated: true)
    }
    
    
    //MARK: - Call Backs
    func callBackForModel(){
        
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
                self.documentViewAllTableView.reloadData()
            }
        }
        
        multipartViewModel.goToLoginPage = { success in
            if success {
                self.gotoLoginPage()
            }
        }
        
        multipartViewModel.finishInfinteScroll = { success in
            self.documentViewAllTableView.finishInfiniteScroll()
        }
        
        multipartViewModel.previewDocument = {success in
            if success{
                self.openDocument()
            }
        }
        
        multipartViewModel.setEpisodeContentResponse = {
            dataArray, totalEpisode, page,isFromCache,fromBulkDownload in
          
            if let childContent = dataArray.childContent
            {
             if page != 1{
              for data in childContent{
                self.dataAarray.append(data)
                self.episodeContentList.childContent?.append(data)
                self.multipartViewModel.allTypesDocumentChildList.append(data)
               }
              }
              else{
                self.episodeContentList = nil
                self.dataAarray.removeAll()
                self.dataAarray.append(contentsOf: childContent)
                self.episodeContentList = dataArray
              }
           }
            self.documentViewAllTableView.reloadData()
        }
        
      /*  multipartViewModel.showHideShimmerEffect = { status in
            if status{
                self.shimmer.startShimmeringEffect()
            }else{
                self.shimmer.stopShimmeringEffect()
            }
            
        }*/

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
      paymentVc.hidesBottomBarWhenPushed = true
      self.navigationController?.pushViewController(paymentVc, animated: true)
    }

    func openDocument(){
        let previewController = QLPreviewController()
        previewController.dataSource = self

        if let url = self.episodeContentList?.childContent?[selectedIndex].documentDetails?.fileUrl {
            URLSession.shared.dataTask(with: URL(string: url)!) { data, response, error in
                guard let data = data else{
                    return
                }
                let fileName = (self.episodeContentList?.childContent?[self.selectedIndex].contentName ?? "") + "." + (self.episodeContentList?.childContent?[self.selectedIndex].documentDetails?.fileName?.pathExtension ?? "")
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
    
    func setupDownloadButton(btnDownload:MuviDownloadButton, index: Int){
        btnDownload.progressColor = .clear
        btnDownload.outlineColor = .clear
        btnDownload.progressTextColor = .clear
        btnDownload.downloadImageColor = UIColor.textColor()
        btnDownload.progress = 0.0
        btnDownload.downloadImage = UIImage.gifImageWithName("downloading_icon")?.images?.first
        btnDownload.downloadingImage = UIImage.gifImageWithName("downloading_icon")
        btnDownload.downloadCompleteImage = UIImage(named: "downloaded.png")
        btnDownload.delegate = self
        btnDownload.showProgress = true
        btnDownload.percentageLabel.backgroundColor = UIColor.appbackgroundColor()
      let currentUserId = UserDefaults.standard.string(forKey: "id") ?? ""
        let offlineVideoContent = VideoDetailsEntity.fetchData(userId: currentUserId).first(where: {$0.movieStreamUniqueId == self.dataAarray[index].contentUuid && $0.parentUuid == self.dataAarray[index].contentParentUuid})
        if offlineVideoContent != nil{
            if(offlineVideoContent?.videoURL?.starts(with: "http") ?? true){
                if let audioData = ContentDetailsEntity.fetchData(with: offlineVideoContent?.movieStreamUniqueId ?? "", parentUuid: offlineVideoContent?.parentUuid ?? "") {
                    if audioData.downloadStatus == DownloadStatus.downloaded{
                        btnDownload.status = .downloaded
                    }else{
                        btnDownload.status = .intermediate
                    }
                } else {
                    btnDownload.status = .intermediate
                }
            }else{
                btnDownload.status = .downloaded
            }
        }else{
            btnDownload.downloadImageColor = UIColor.textColor()
            btnDownload.status = .download
        }
        btnDownload.statusLabel = UILabel()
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

}

extension PhoenixDocumentViewAllController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.dataAarray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
       return self.configDocumentTableCell(tableView, cellForRowAt: indexPath)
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
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        if self.appD.airplayConnected == true {
            UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        self.appD.playingPlaylistId = self.multipartViewModel.playlistUuid
        if Reachability.isConnectedToNetwork() == true {
            if self.isComingFromPlaylist == 0{
                //MARK: - Go To Multipart Page
                documentViewAllDelegate?.goToMultipartDocumentPage(indexValue: indexPath.row)
                self.navigationController?.popViewController(animated: true)
            }else if self.isComingFromPlaylist == 1{
                self.stopCurrentPlayer()
                if self.dataAarray[indexPath.row].documentDetails == nil {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                } else {
                    self.selectedIndex = indexPath.row
                    self.multipartViewModel.episodeContentList = self.episodeContentList
                    self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: indexPath.row, isPlayList: self.isComingFromPlaylist ?? 0)
                    self.multipartViewModel.playEndLevelChild(content: self.dataAarray[indexPath.row])
                    self.multipartViewModel.allTypesDocumentChildList = self.episodeContentList?.childContent ?? [ContentList]()
                   
                }
            }
        } else {
          if self.noInternetView != nil {
            self.noInternetView.isHidden = false
          }
          self.documentViewAllTableView.isScrollEnabled = false
          self.documentViewAllTableView.isUserInteractionEnabled = false
        }
    }
  
  //MARK: - Season Table Cell
  func configDocumentTableCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PhoenixDocumentCell {
      let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_DOCUMENT_CELL, for: indexPath) as! PhoenixDocumentCell
      cell.childContentDetails = self.episodeContentList?.childContent?[indexPath.row]
    if UserDefaults.standard.string(forKey: "require_registration") == "1" && self.appD.isOfflineDownloadEnabled{
      cell.btnDownload.tag = indexPath.row
      cell.btnDownload.movieStreamUniqueId = self.episodeContentList?.childContent?[indexPath.row].contentUuid
      if self.multipartViewModel.downloadButton != nil {
        self.multipartViewModel.downloadButton.delegate = self
      }
      self.multipartViewModel.downloadButton = cell.btnDownload
        cell.btnDownload.setup(for: self.episodeContentList?.childContent?[indexPath.row].contentUuid, parentUuid: self.episodeContentList?.childContent?[indexPath.row].contentParentUuid, delegate: self)
      cell.btnDownload.delegate = self
      
      cell.btnDownload.isHidden = (self.episodeContentList?.childContent?[indexPath.row].documentDetails?.fileUrl == nil) ? true : false
    }else{
      cell.btnDownload.isHidden = true
    }
    if isComingFromPlaylist == 1 {
        cell.btnDownload.isHidden = true
        cell.btnExpand.isHidden = false
    }else{
       cell.btnExpand.isHidden = true
    }
    
    cell.btnExpand.tag = indexPath.row
    cell.btnExpand.imageView?.tintColor = UIColor.textColor()
    cell.btnExpand.addTarget(self, action: #selector(showDocumentMiniView(sender:)), for: .touchUpInside)
    cell.freeTagWidthConst.constant = 0
      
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
extension PhoenixDocumentViewAllController : NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
      if Reachability.isConnectedToNetwork() == true {
        if self.noInternetView != nil {
          self.noInternetView.isHidden = true
        }
        self.documentViewAllTableView.isScrollEnabled = true
        self.documentViewAllTableView.isUserInteractionEnabled = true
        self.documentViewAllTableView.reloadData()
      }
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        
    }
}


// MARK:  - MuviDownloadButton Delegates, MuviDownloadManagerDelegate
extension PhoenixDocumentViewAllController : MuviDownloadButtonDelegate, MuviDownloadManagerDelegate{
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        print("# current progress: \(progress)")
        
        if let currentContentIndex = self.episodeContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}){
            let currentIndexPath = IndexPath(row: currentContentIndex, section: 0)
            print("# current progress: \(progress)")
            if let currentCell = documentViewAllTableView.cellForRow(at: currentIndexPath) as? PhoenixDocumentCell{
                self.downloadButton = currentCell.btnDownload
                if progress == 1.0{
                    currentCell.btnDownload.status = .downloaded
                    // CurrentDownloadEntity.deleteData(with: <#T##CurrentDownloadEntityModel#>).deleteData(with: content.contentDetails?.movieStreamUniqueId)
                    // self.multipartTableView.reloadRows(at: [currentIndexPath], with: .none)
                    self.documentViewAllTableView.reloadData()

                }else{
                    currentCell.btnDownload.status = .downloading
                }
            }
        }
    }
    
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            print(state)
            if self.multipartViewModel.allTypesDocumentChildList.count > 0{
              self.isDownloadClicked = true
              if self.multipartViewModel.seasonNumber == "" {
                  self.multipartViewModel.seasonNumber = self.seasonNumber
                  self.multipartViewModel.seasonName = self.seasonName
                  self.multipartViewModel.seasonPoster = self.seasonPoster
              }
                
                self.selectedIndex = sender.tag
                self.multipartViewModel.isDownloadClicked = true
                self.multipartViewModel.getContentParentsDetails(self.episodeContentList, selectedContentIndex: sender.tag, isPlayList: 0)
                self.multipartViewModel.selectedContentUuid = self.multipartViewModel.allTypesDocumentChildList[sender.tag].contentUuid ?? ""
                self.multipartViewModel.downloadContentVideo(allTypesChildList: self.multipartViewModel.allTypesDocumentChildList[sender.tag], index: sender.tag)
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

extension PhoenixDocumentViewAllController {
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
    
    func afterCheckWifiDownload(index: Int, movieStreamUniqueId: String) {
        
        let currentDownloadIndex = CurrentDownloadEntity.fetchData().firstIndex(where: {$0.contentDetails?.movieStreamUniqueId == movieStreamUniqueId})

        if let downloadInex = currentDownloadIndex{
            let currentDownloadData = CurrentDownloadEntity.fetchData()[downloadInex]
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

extension PhoenixDocumentViewAllController:QLPreviewControllerDataSource{
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        
        return fileURL! as QLPreviewItem
    }
}

extension PhoenixDocumentViewAllController:DocumentMenuSelectionAction{
  func selectedMenu(menuType: Int, contentUuid: String) {
    if menuType == 1 {
        self.shareContent(isparent: false, contentuuid: contentUuid)
    }
  }
  
}

//MARK: - Share
extension PhoenixDocumentViewAllController {
  
  func shareContent(isparent: Bool = true, contentuuid: String = "") {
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
