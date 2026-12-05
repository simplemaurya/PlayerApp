//
//  MyUploadsViewController.swift
//  Sapphire
//
//  Created by Anshuman Das on 12/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation
import Muvi6APISDK
import Photos

class MyUploadsViewController: UIViewController, UITabBarControllerDelegate, NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
                self.tableView.isHidden = false
                self.from_metadatascreen = false
                self.myUploadsViewModel.getMinisList(page: 1)
            }
        }
    }

    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
      self.isInternetAvailable = isInternetAvailable
    }
    

    @IBOutlet var tableView: UITableView!
    @IBOutlet weak var noMiniListLbl: UILabel!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var myUploadsViewModel = MyUploadsViewModel()
    var videoTrimViewModel = VideoTrimViewModel()
    
    var minisList = [AllMinisList]()
    var selectedMiniData: AllMinisList?
    
    var uploading_VideoUrl:URL?
    var uploading_miniMetadata:miniMetaDataStruct?
    var from_metadatascreen:Bool!
    var videoNotEdited:Bool? = true
    var currentProgressValue:Double = 0
    var prevProgressValue:Double = 0
    var progressCellIndex = -1
    var uploadBtnIndex = -1
    var editTapped:Bool?
    var tryagain = false
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    let appWindow =  UIApplication.shared.keyWindow!
    var currentpage = 1
    ///var noContentToLoad = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpUI()
        self.setupCallBack()
        self.changeStatusBarStyle()
        self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.MY_UPLOADS))
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        self.setUpTableView()
        self.tableView.isHidden = true
        self.tableView.reloadData()
        
        if UIApplication.shared.keyWindow != nil {
           
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            ///self.view.addSubview(noInternetView)
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        
        //if self.appD.fromMiniPlayer == false {
            if Reachability.isConnectedToNetwork() == true {
                self.minisList.removeAll()
                self.myUploadsViewModel.getMinisList(page: 1)
            }
            else {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                    self.tableView.isHidden = true
                }
            }
        //}
        //else {
        //    self.tableView.isHidden = false
        //}
        
        self.appD.fromMiniPlayer = false
    }
    
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    NotificationCenter.default.addObserver(self, selector: #selector(self.videoUploadProgress), name: NSNotification.Name(rawValue: "video_upload_progress"), object: nil)
    NotificationCenter.default.addObserver(self, selector: #selector(self.videoUploadProgressFailed), name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: nil)
    self.updateTabbarStickyPlayerView()
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    self.updateAudioMiniViewForProfile()
  }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        noInternetView.removeFromSuperview()
        self.from_metadatascreen = false
        
        if self.appD.fromMiniPlayer == false {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @objc func videoUploadProgressFailed(_ notification : Notification) {
        if let data = notification.userInfo as? [String: Any]{
            let status = data["failed"] as? String
            let contentuuid = data["contentuuid"] as? String
          
            if status == "true" {
                self.prevProgressValue = 0
                self.currentProgressValue = 0
               
                if self.minisList.count > 0 {
                    let miniIndex = self.minisList.indices.filter {self.minisList[$0].contentUuid == contentuuid}
                    
                    //Update particular mini cell
                    let indexRow = miniIndex.first ?? 0
                    let indexPath = IndexPath(row: indexRow, section: 0)
                    if let cell = self.tableView.cellForRow(at: indexPath) as? MyUploadsTableViewCell {
                        cell.tryagain()
                        cell.editBtn.isEnabled = true
                        cell.removeBtn.isEnabled = true
                        cell.editImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
                        cell.removeImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
                        cell.editLbl.textColor = UIColor.textColor().withAlphaComponent(0.8)
                        cell.removeLbl.textColor = UIColor.textColor().withAlphaComponent(0.8)
                        
                        ///NotificationCenter.default.removeObserver(self, name: NSNotification.Name(rawValue: "video_upload_progress_failed"), object: nil)
                    }
                }
                
            }
        }
    }
    
    @objc func videoUploadProgress(_ notification : Notification) {
        if let data = notification.userInfo as? [String: Any]{
            if let progress = data["progress"] as? String  {
                if progress == "success" {
                    
                    let contentuuid = data["contentuuid"] as? String
                    
                    if self.minisList.count > 0 {
                        let miniIndex = self.minisList.indices.filter {self.minisList[$0].contentUuid == contentuuid}
                        
                        //Update particular mini cell
                        let indexRow = miniIndex.first ?? 0
                        let indexPath = IndexPath(row: indexRow, section: 0)
                        if let cell = self.tableView.cellForRow(at: indexPath) as? MyUploadsTableViewCell {
                            cell.check()
                            cell.editBtn.isEnabled = true
                            cell.removeBtn.isEnabled = true
                            cell.editImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
                            cell.removeImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
                            cell.editLbl.textColor = UIColor.textColor().withAlphaComponent(0.8)
                            cell.removeLbl.textColor = UIColor.textColor().withAlphaComponent(0.8)
                            cell.gradientImageView.isHidden = true
                            
                            if let miniReview = UserDefaults.standard.value(forKey: "mini_review") as? String {
                                if miniReview == "1" {
                                    cell.statusView.isHidden = false
                                } else {
                                    cell.statusView.isHidden = true
                                }
                            }
                            
                            self.videoNotEdited = true
                            self.minisList.removeAll()
                            self.myUploadsViewModel.getMinisList(page: 1)
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                cell.play()
                            }
                        }
                    }
                }
            }
            
            else {
                let progress = data["progress"] as? Double
                self.currentProgressValue = (progress ?? 0) * 100
                self.currentProgressValue = self.currentProgressValue.rounded()
                let contentuuid = data["contentuuid"] as? String
            
                if self.minisList.count > 0 {
                    let miniIndex = self.minisList.indices.filter {self.minisList[$0].contentUuid == contentuuid}
                    
                    //Update particular mini cell
                    let indexRow = miniIndex.first ?? 0
                    let indexPath = IndexPath(row: indexRow, section: 0)
                    if let cell = self.tableView.cellForRow(at: indexPath) as? MyUploadsTableViewCell {
                        
                        cell.progress()
                        cell.editBtn.isEnabled = false
                        cell.removeBtn.isEnabled = false
                        cell.editImg.tintColor = UIColor.textColor().withAlphaComponent(0.5)
                        cell.removeImg.tintColor = UIColor.textColor().withAlphaComponent(0.5)
                        cell.editLbl.textColor = UIColor.textColor().withAlphaComponent(0.5)
                        cell.removeLbl.textColor = UIColor.textColor().withAlphaComponent(0.5)
                        cell.statusView.isHidden = true
                        cell.gradientImageView.isHidden = false

                        let progressData = String(format: "%.0f", self.currentProgressValue)
                        cell.progressTxt.text = "\(progressData)%"
                        cell.circularProgress.progressAnimation(duration: 1, fromValue: Float(self.prevProgressValue), toValue: Float(progress ?? 0.0))
                        self.prevProgressValue = progress ?? 0.0
                        
                        print("progress status is \(self.currentProgressValue)")
                        
//                        if self.currentProgressValue == 100.0 {
//                            cell.check()
//                            cell.editBtn.isEnabled = true
//                            cell.removeBtn.isEnabled = true
//                            cell.editImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
//                            cell.removeBtn.tintColor = UIColor.textColor().withAlphaComponent(0.8)
//
//                            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
//                                cell.play()
//                            }
//                        }
                    }
                }
            }
        }
    }

    // MARK: - Setup UI
    fileprivate func setUpUI() {
        self.view.backgroundColor = .appbackgroundColor()
        self.tableView.backgroundColor = .appbackgroundColor()
        self.noMiniListLbl.textColor = UIColor.textColor()
        self.noMiniListLbl.isHidden = true
        self.noMiniListLbl.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_FOUND), font: UIFont.lblNormal().withSize(17), textAlignment: .center, backgroundColor: .clear)
    }
    
    // MARK: - Setup Table View
    fileprivate func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.register(UINib(nibName: MinisStoryBoard.MY_UPLOADS_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: MinisStoryBoard.MY_UPLOADS_TABLE_VIEW_CELL)
    }
    
    //MARK: - Setup Call Backs
    func setupCallBack(){
        //List Minis
        self.myUploadsViewModel.allMinisList = { status, minislist, error in
            if status {
                DispatchQueue.main.async {
                    ///self.minisList = minislist
                    
                    if minislist.count > 0 {
                        for list in minislist {
                            self.minisList.append(list)
                        }
                    }
    
                    guard self.minisList.count > 0 else {
                        self.tableView.isHidden = true
                        self.noMiniListLbl.isHidden = false
                        return
                    }
                    
                    ///self.noContentToLoad = false
                    self.noMiniListLbl.isHidden = true
                    self.tableView.isHidden = false
                    self.tableView.reloadData()
                    
                    if self.from_metadatascreen != nil && self.from_metadatascreen == true {
                        if self.uploading_VideoUrl != nil && self.uploading_miniMetadata != nil {
                            if self.videoNotEdited == false {
                                self.myUploadsViewModel.uploadVideo(videoUrl: self.uploading_VideoUrl!, miniData: self.uploading_miniMetadata!)
                            }
                        }
                    }
                }
            }
            else {
                if Reachability.isConnectedToNetwork() == true {
                    guard self.minisList.count > 0 else {
                        self.noMiniListLbl.isHidden = false
                        self.tableView.isHidden = true
                        return
                    }
                    
                    ///self.noContentToLoad = true
                }
                else {
                    if self.noInternetView != nil{
                        self.noInternetView.isHidden = false
                        self.tableView.isHidden = true
                    }
                }
            }
            
            self.tableView.tableFooterView?.isHidden = true
        }

        //Delete Mini
        self.myUploadsViewModel.deleteMini = { status, msg, deleted_content_tag, statuscode in
            if status {
                DispatchQueue.main.async {
                    self.minisList.remove(at: deleted_content_tag)
                    
                    if self.minisList.count == 0 {
                        self.noMiniListLbl.isHidden = false
                        self.tableView.isHidden = true
                    }
                    else {
                        let indexPath = IndexPath(item: deleted_content_tag, section: 0)
                        self.tableView.beginUpdates()
                        self.tableView.deleteRows(at: [indexPath], with: .none)
                        self.tableView.endUpdates()
                        self.tableView.reloadData()
                    }
                }
            }
            
            self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            
            if statuscode == "1306" {
                self.minisList.remove(at: deleted_content_tag)
                
                if self.minisList.count == 0 {
                    self.noMiniListLbl.isHidden = false
                    self.tableView.isHidden = true
                }
                else {
                    let indexPath = IndexPath(item: deleted_content_tag, section: 0)
                    self.tableView.beginUpdates()
                    self.tableView.deleteRows(at: [indexPath], with: .none)
                    self.tableView.endUpdates()
                    self.tableView.reloadData()
                }
            }
        }
        
        //Get Queued Videos
        self.myUploadsViewModel.queueVideo = { pendingVideo in
            if pendingVideo.count > 0 {
                for j in 0...pendingVideo.count-1 {
                    if self.minisList.count > 0 {
                        for i in 0...self.minisList.count-1 {
                            if pendingVideo[j].contentUniqueId == self.minisList[i].contentUuid {
                                self.uploadBtnIndex = i
                                self.tableView.reloadRows(at: [IndexPath(row: i, section: 0)], with: .none)
                            }
                        }
                    }
                }
            }
        }
        
        //Video upload failed
        self.myUploadsViewModel.videoUploaded = { status in
            if !status {
                print("------ upload failed")
                ///self.view.makeToast(message: "Video upload failed", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
        }
        
        self.myUploadsViewModel.showNoInternetView = { success in
            if success {
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                    self.tableView.isHidden = true
                }
            } else {
                if self.noInternetView != nil {
                    self.noInternetView.isHidden = true
                    self.tableView.isHidden = false
                }
            }
        }
    }
    
    func configureNavbar(_ title: String){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        
        self.navigationController?.navigationBar.setBackgroundImage(UIImage(), for:.default)
        self.navigationController?.navigationBar.shadowImage = UIImage()
        self.navigationController?.navigationBar.layoutIfNeeded()
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.overrideUserInterfaceStyle = .dark
        } else {
            // Fallback on earlier versions
        }
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        
        self.navigationController?.navigationBar.backgroundColor = .clear
        let backButton = UIBarButtonItem(image: UIImage(named: "minis_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backBtnAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(title, for: .normal)
        vcTitleLabelButton.titleLabel?.font = UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }
    
    override var prefersStatusBarHidden: Bool {
        return false
    }

    func changeStatusBarStyle(){
      switch appD.themeType {
          case 0: statusBarStyle = .lightContent
          case 1: statusBarStyle = .default
          default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }
    
    @objc func backBtnAction() {
        if self.editTapped == true {
          if MuviTemplate.shared.activeTemplate == .Phoenix {
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
            let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
            viewController.delegate = self
            //viewController.isLoggedIn = isLoggedIn
            //viewController.isPayment = isPayment

            //MARK: Update Tabbar item
            if UserDefaults.standard.value(forKey: "mini_status") == nil {
                viewController.viewControllers?.remove(at: 2)
            }

            else if UserDefaults.standard.value(forKey: "mini_status") != nil {
                if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                    viewController.viewControllers?.remove(at: 2)
                }
            }

            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false)
          } else if MuviTemplate.shared.activeTemplate == .Raiden {
            let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
            let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
            viewController.delegate = self
            //viewController.isLoggedIn = isLoggedIn
            //viewController.isPayment = isPayment

            //MARK: Update Tabbar item
            if UserDefaults.standard.value(forKey: "mini_status") == nil {
                viewController.viewControllers?.remove(at: 2)
            }

            else if UserDefaults.standard.value(forKey: "mini_status") != nil {
                if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
                    viewController.viewControllers?.remove(at: 2)
                }
            }

            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false)
          }
        }
        else {
            self.navigationController?.popViewController(animated: true)
        }
    }
}


//MARK: - UITableView
extension MyUploadsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.minisList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 180
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: MyUploadsTableViewCell = tableView.dequeueReusableCell(withIdentifier: MinisStoryBoard.MY_UPLOADS_TABLE_VIEW_CELL, for: indexPath) as! MyUploadsTableViewCell
        
        cell.editBtn.tag = indexPath.row
        cell.removeBtn.tag = indexPath.row
        cell.playBtn.tag = indexPath.row
        
        cell.editBtn.addTarget(self, action: #selector(editBtnAction(_:)), for: .touchUpInside)
        cell.removeBtn.addTarget(self, action: #selector(removeBtnAction(_:)), for: .touchUpInside)
        cell.playBtn.addTarget(self, action: #selector(playBtnAction(_:)), for: .touchUpInside)
        
        cell.likeCountLbl.isHidden = true
        cell.hidePlayBtn()
        
        if indexPath.row < self.minisList.count {
            cell.titleLbl.text = self.minisList[indexPath.row].contentName
            // cell.gradientImageView.isHidden = (self.minisList[indexPath.row].videoDetails == nil) ? (cell.circularProgress.isHidden && false) : true

            //MARK: Mini Review Status - If 1; show content status label else hide
            if let miniReview = UserDefaults.standard.value(forKey: "mini_review") as? String {
                if miniReview == "1" {
                    
                    cell.statusView.isHidden = (self.minisList[indexPath.row].videoDetails != nil) ? false : true
                    //MARK: Content Status - 1:Draft, 2:Publish, 4:Rejected
                    if minisList[indexPath.row].contentStatus == 1 {
                        cell.statusImg.image = UIImage(named: "minis_status_pending")
                        cell.statusLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PENDING)
                        cell.statusLbl.textColor = UIColor(hex: "#EEA849", alpha: 1.0)
                    }
                    else if minisList[indexPath.row].contentStatus == 2 {
                        cell.statusImg.image = UIImage(named: "minis_status_approved")
                        cell.statusLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.APPROVED)
                        cell.statusLbl.textColor = UIColor(hex: "#24AE60", alpha: 1.0)
                        
                        cell.play()
                    }
                    else if minisList[indexPath.row].contentStatus == 4 {
                        cell.statusImg.image = UIImage(named: "minis_status_rejected")
                        cell.statusLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.REJECTED)
                        cell.statusLbl.textColor = UIColor(hex: "#EB5757", alpha: 1.0)
                    }
                    else {
                        cell.statusView.isHidden = true
                    }
                }
                else {
                    cell.statusView.isHidden = true
                }
            }
            
            //MARK: Load Image
            cell.miniPosterImg.image = nil
            if minisList[indexPath.row].posters?.mobileApps?[0].fileUrl == nil || minisList[indexPath.row].posters?.mobileApps?[0].fileUrl == "" {
                cell.miniPosterImg.backgroundColor = UIColor.gray
            }
            else {
                cell.miniPosterImg.kf.setImage(with: URL(string: minisList[indexPath.row].posters?.mobileApps?[0].fileUrl ?? ""))
            }
            
            //MARK: Update Video Status
            if UploadingMini.getAllMinisUploadingVideos()?.count ?? 0 > 0 {
                let minisQueue = UploadingMini.getAllMinisUploadingVideos()
                
                for i in 0...(minisQueue?.count ?? 0)-1 {
                    if minisQueue?[i] != nil {
                        if minisQueue?[i].contentUniqueId == minisList[indexPath.row].contentUuid {
                            if self.from_metadatascreen == true && minisList[indexPath.row].contentUuid != self.uploading_miniMetadata?.content_uuid {
                                cell.tryagain()
                                self.tryagain = true
                            }
                            else if self.from_metadatascreen == true && minisList[indexPath.row].contentUuid == self.uploading_miniMetadata?.content_uuid {
                                //Show progress
                            }
                            else {
                                cell.tryagain()
                                self.tryagain = true
                            }
                        }
                    }
                }
            }
            
            if self.tryagain == false && (minisList[indexPath.row].videoDetails?.fileUrl == nil ||  minisList[indexPath.row].videoDetails?.fileUrl == "") {
                cell.hidePlayBtn()
            }
            else if self.tryagain == false {
                cell.play()
            }
            
            self.tryagain = false
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let lastIndex = self.minisList.count - 1
        
        if indexPath.row == lastIndex {
            if #available(iOS 13.0, *) {
                let spinner = NVActivityIndicatorView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 20))
                spinner.type = .circleStrokeSpin
                spinner.color = UIColor.buttonColor()
                spinner.startAnimating()
                let footerView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.bounds.width, height: 44))
                footerView.addSubview(spinner)
                self.tableView.tableFooterView = footerView
                self.tableView.tableFooterView?.isHidden = false
                
                ///if !self.noContentToLoad {
                if self.myUploadsViewModel.totalcount > self.minisList.count {
                    // tell the table view to reload with the new data
                    self.currentpage = self.currentpage + 1
                    self.myUploadsViewModel.getMinisList(page: self.currentpage, showIndicator: false)
                }
                else {
                    self.tableView.tableFooterView?.isHidden = true
                }
                
            }
            else {
                // Fallback on earlier versions
            }
        }
    }
}

//MARK: - Cell Button Actions
extension MyUploadsViewController {
    @objc func playBtnAction(_ sender: UIButton) {
        // Do not play minis if chromecast already connected
        if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_PLAY_THE_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            return
        }
        
        let indexPath = IndexPath(row: sender.tag, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MyUploadsTableViewCell {
            if cell.tryagainLbl.isHidden == false {
                
                if UploadingMini.getAllMinisUploadingVideos() != nil && UploadingMini.getAllMinisUploadingVideos()?.count ?? 0 > 0 {
                    let minidata = UploadingMini.getAllMinisUploadingVideos()
                        
                    //Get video url
                    let videoUrlIndex = minidata?.indices.filter {minidata?[$0].contentUniqueId == minisList[sender.tag].contentUuid}
                    let videoIndex = videoUrlIndex?.first ?? 0
                    let miniVideoUrl = minidata?[videoIndex].fileUrl
                    
                    if miniVideoUrl != nil {
                        let miniMetaDataStruct = miniMetaDataStruct(
                            content_uuid: minisList[sender.tag].contentUuid ?? "",
                            content_name: minisList[sender.tag].contentName ?? "",
                            content_desc: minisList[sender.tag].contentDesc ?? "",
                            content_category_uuid: minisList[sender.tag].contentCategoryUuid ?? "",
                            content_template_uuid: minisList[sender.tag].contentTemplateUuid ?? "",
                            content_subcategory_uuid: minisList[sender.tag].contentSubCategoryUuid ?? "",
                            content_asset_uuid: minisList[sender.tag].contentAssetUuid ?? "")
                        
                        self.myUploadsViewModel.uploadVideo(videoUrl: miniVideoUrl!, miniData: miniMetaDataStruct)
                    }
                    else {
                        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_VIDEO_URL_AVAILABLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                }
    
                return
            }
        }
                
        if minisList[sender.tag].videoDetails?.fileUrl != "" || minisList[sender.tag].videoDetails?.fileUrl != nil {
            self.appD.fromMiniPlayer = true
            
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINI_PLAYER_VIEW_CONTROLLER) as! MiniPlayViewController
            destination.minisList = []
            destination.fromHomeVC = true
            destination.movieUniqueId = minisList[sender.tag].contentUuid ?? ""
            destination.selectedIndex = indexPath.item
            destination.noscroll = true
            destination.modalPresentationStyle = .fullScreen
            destination.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destination, animated: true)
        }
        else {
            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO_URL_IS_MISSING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
    
    @objc func editBtnAction(_ sender: UIButton) {
        /*
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_VIEW_CONTROLLER) as! MinisVideoTrimViewController
            destination.videoURL = URL(string: self.minisList[sender.tag].videoDetails?.fileUrl ?? "")
            destination.hidesBottomBarWhenPushed = true
            destination.fromEdit = true
            destination.navTitle = "Edit Mini"
            destination.miniData = self.minisList[sender.tag]
            destination.modalPresentationStyle = .fullScreen
            self.present(destination, animated: false, completion: nil)
        }
         */
        
        ProgressIndicator.shared.show()
       
        DispatchQueue.main.async {
            ProgressIndicator.shared.hide()
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_VIEW_CONTROLLER) as! MinisVideoTrimViewController
            destination.videoURL = URL(string: self.minisList[sender.tag].videoDetails?.fileUrl ?? "")
            destination.hidesBottomBarWhenPushed = true
            destination.fromEdit = true
            destination.navTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_MINI)
            destination.miniData = self.minisList[sender.tag]
            let navCon:UINavigationController = UINavigationController(rootViewController: destination)
            navCon.modalPresentationStyle = .fullScreen
            self.present(navCon, animated: true, completion: nil)
        }
    }
    
    @objc func removeBtnAction(_ sender: UIButton) {
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.REMOVE), message: LanguageTranslation.shared.getLangString(key: LanguageKey.DO_YOU_WANT_TO_REMOVE_SELECTED_MINI), preferredStyle: .alert)
        let removeAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.REMOVE), style: .default) { (alertAction) in
            self.myUploadsViewModel.deleteMiniContent(contentuuid: self.minisList[sender.tag].contentUuid ?? "", deletingContentTag: sender.tag)
        }
        let cancelAction = UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), style: .cancel, handler: nil)
        
        alertController.addAction(removeAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
    
    @objc func uploadVideoBtn(_ sender: UIButton) {
        //self.myUploadsViewModel.uploadVideo(videoUrl: self.minisList[sender.tag].videoDetails?.fileUrl, miniData: self.minisList[sender.tag])
    }
}
