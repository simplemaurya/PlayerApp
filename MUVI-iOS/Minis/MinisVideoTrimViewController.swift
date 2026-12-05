//
//  MinisVideoTrimViewController.swift
//  Sapphire
//
//  Created by Anshuman Das on 13/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import CoreMedia
import AVFoundation

class MinisVideoTrimViewController: UIViewController, NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
                self.tableView.isHidden = false
            }
        }
    }

    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
      self.isInternetAvailable = isInternetAvailable
    }
    

    @IBOutlet var tableView: UITableView!
    @IBOutlet var backBtn: UIButton!
    @IBOutlet var titletxt: UILabel!
    @IBOutlet var mainStackView: UIStackView!
    @IBOutlet var topConstraint: NSLayoutConstraint!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    let picker = UIImagePickerController()
    
    //MARK: Player Data
    var videoURL: URL!
    var startTime = 0.0
    var endTime = 0.0
    var progressTime = 0.0
    var timeObserver: AnyObject!
    var playtrimmedVideo = false
    var totalDurationOfVideo: CMTimeScale = CMTimeScale(0)
    var totalEndTime = 0.0
    var draggedEndTime = 0.0
    var metaData = false
    
    var videoTrimViewModel = VideoTrimViewModel()
    var subCategoryList = [subCategoryListData]()
    var categoryList = [categoryListData]()
    var miniData: AllMinisList?
    var imageFromVideo: UIImage?
    var fromEdit:Bool?
    var videoUpdated = false
    
    var alertUtility = AlertUtility()
    var navTitle:String?
    
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpUI()
        self.setUpTableView()
        self.setupCallBack()
        self.changeStatusBarStyle()
        self.configureNavbar(navTitle ?? LanguageTranslation.shared.getLangString(key: LanguageKey.NEW_MINI))
        ///self.titletxt.setLabelDefaultProperty(text: navTitle ?? "New Mini", font: UIFont.lblBold().withSize(18), textColor: UIColor.textColor(), textAlignment: .left, backgroundColor: .clear)
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
       
        if fromEdit == true {
            self.videoTrimViewModel.getCategoryList(miniStatus: true)
        }
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { (granted, error) in
            if granted {
                print("User gave permissions for local notifications")
            }
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
          
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        if UIApplication.shared.keyWindow != nil {
          let appWindow =  UIApplication.shared.keyWindow!
          self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
    }
    
    // MARK: - Setup UI
    fileprivate func setUpUI() {
        self.tableView.backgroundColor = .appbackgroundColor()
        ///self.backBtn.tintColor = UIColor.textColor()
        ///self.backBtn.addTarget(self, action: #selector(backBtnAction), for: .touchUpInside)
        self.view.backgroundColor = .appbackgroundColor()
    }
    
    // MARK: - Setup Table View
    fileprivate func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.register(UINib(nibName: MinisStoryBoard.MINIS_VIDEO_TRIM_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: MinisStoryBoard.MINIS_INFO_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: MinisStoryBoard.MINIS_INFO_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: MinisStoryBoard.MINIS_INFO_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: MinisStoryBoard.MINIS_INFO_TABLE_VIEW_CELL)
        self.tableView.register(UINib(nibName: MinisStoryBoard.EDIT_MINI_VIDEO_TABLE_VIEW_CELL, bundle: nil), forCellReuseIdentifier: MinisStoryBoard.EDIT_MINI_VIDEO_TABLE_VIEW_CELL)
    }
    
    //MARK: - Setup Call Backs
    func setupCallBack(){
        self.videoTrimViewModel.subCategoryList = { status, categoryList, subCategoryList in
            ProgressIndicator.shared.hide()
            if status == true {
                self.moveToMetaDataScreen(categoryList: categoryList, subCategoryList: subCategoryList)
            }
            else {
                self.moveToMetaDataScreen(categoryList: categoryList, subCategoryList: subCategoryList)
            }
        }
        
        //Show alert
        self.videoTrimViewModel.showAlertUtility = { msg in
            //self.alertUtility.showAlertDefault(vc: self, message: msg)
            self.view.makeToast(message: msg, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }

        self.videoTrimViewModel.showNotification = { msg in
            self.showNotification()
        }

        self.videoTrimViewModel.showUploadSuccessPage = { status, videourl, metadata in
            if Reachability.isConnectedToNetwork() == true {
                if status {
                    self.moveToUploadSuccessPage(videourl: videourl, metadata: metadata)
                }
                else {
                    if Reachability.isConnectedToNetwork() == true {
                        self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_SOMETHING_WENT_WRONG), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    }
                    else {
                        if self.noInternetView != nil{
                            self.noInternetView.isHidden = false
                            self.tableView.isHidden = true
                        }
                        else {
                            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_SOMETHING_WENT_WRONG), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
                    }
                }
            }
            else {
                ProgressIndicator.shared.hide()
                if self.noInternetView != nil{
                    self.noInternetView.isHidden = false
                    self.tableView.isHidden = true
                }
            }
        }

        self.videoTrimViewModel.videoUploaded = { status in
            if status {
                self.showNotification()
            }
        }
        
        self.videoTrimViewModel.showNoInternetView = { success in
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
    
    func moveToUploadSuccessPage(videourl: URL?, metadata: miniMetaDataStruct, videoNotEdited: Bool = false) {
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_UPLOAD_SUCCESS_VIEW_CONTROLLER) as! MinisUploadSuccessViewController
            destination.videourl = videourl
            destination.minimetadata = metadata
            destination.videoNotEdited = videoNotEdited
            destination.isEdit = true
            let navCon:UINavigationController = UINavigationController(rootViewController: destination)
            navCon.modalPresentationStyle = .fullScreen
            self.present(navCon, animated: false, completion: nil)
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
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        let indexPath = IndexPath(row: 0, section: 0)
        
        if let cell = self.tableView.cellForRow(at: indexPath) as? EditMiniVideoTableViewCell {
            cell.playerLayer.frame = cell.playerView.layer.bounds
            self.view.layoutIfNeeded()
        }
        
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            cell.playerLayer.frame = cell.playerView.layer.bounds
            self.view.layoutIfNeeded()
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(true)
        noInternetView.removeFromSuperview()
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
        let discard:String = LanguageTranslation.shared.getLangString(key: LanguageKey.DISCARD)
        let cancel:String = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL)
        let msg:String =  LanguageTranslation.shared.getLangString(key: LanguageKey.DISCARD_CHANGE)
        
        let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT), message: LanguageTranslation.shared.getLangString(key: LanguageKey.DISCARD_CHANGE), preferredStyle: .alert)
        let discardAction = UIAlertAction(title: discard, style: .default) { (alertAction) in
            
            if self.fromEdit == true {
                DispatchQueue.main.async {
                    let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
                    let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MY_UPLOADS_VIEW_CONTROLLER) as! MyUploadsViewController
                    destination.editTapped = true
                    let navCon:UINavigationController = UINavigationController(rootViewController: destination)
                    navCon.modalPresentationStyle = .overFullScreen
                    self.present(navCon, animated: true, completion: nil)
                }
            }
            else {
                //-- self.closeBtnAction()
                self.navigationController?.popToRootViewController(animated: true)
                //-- self.dismiss(animated: false)
            }
        }
        let cancelAction = UIAlertAction(title: cancel, style: .cancel, handler: nil)
        
        alertController.addAction(discardAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
    
    @objc func closeBtnAction() {
        
        self.navigationController?.popViewController(completion: {
            if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
                tabBarController.selectedIndex = 0
                tabBarController.tabBar.isHidden = false
                // extendedLayoutIncludesOpaqueBars = false
            }
        })
    }
    
}


//MARK: - UITableView
extension MinisVideoTrimViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if metaData {
            return 2
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if metaData {
            if indexPath.section == 0 {
                if indexPath.row == 0 {
                    return 340
                }
                else if indexPath.row == 1 {
                    return 380
                }
                
                return 0
            }
            
            return 0
        }
        
        return self.tableView.frame.height
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if metaData {
            let cell: UITableViewCell = UITableViewCell()
            
            if indexPath.section == 0{
                if indexPath.row == 0 {
                    return self.configEditMiniVideoCell(tableView, cellForRowAt: indexPath)
                }
                else if indexPath.row == 1{
                    return self.configMiniInfoCell(tableView, cellForRowAt: indexPath)
                }
            }
        }
        
        return self.configVideoTrimCell(self.tableView, cellForRowAt: indexPath)
    }
}

//MARK: - Configure tableview cells
extension MinisVideoTrimViewController {
    func configVideoTrimCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> MinisVideoTrimTableViewCell{
        let cell: MinisVideoTrimTableViewCell = tableView.dequeueReusableCell(withIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_TABLE_VIEW_CELL, for: indexPath) as! MinisVideoTrimTableViewCell
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(playPauseEntireVideo))
        cell.playerView.addGestureRecognizer(tap)
        cell.playBtn.addTarget(self, action: #selector(playPauseEntireVideo), for: .touchUpInside)
        cell.playTrimmedVideo.addTarget(self, action: #selector(playTrimmedVideoAction), for: .touchUpInside)
        cell.nextBtn.addTarget(self, action: #selector(nextBtnAction), for: .touchUpInside)
        
        /************************************Play Video********************************/

        if self.videoURL != nil {
            cell.player = AVPlayer(url: self.videoURL)
            cell.playerLayer = AVPlayerLayer()
            cell.playerLayer = AVPlayerLayer(player: cell.player)
            cell.playerLayer.videoGravity = .resizeAspectFill
            cell.playerLayer.frame = cell.playerView.layer.bounds
            cell.playerView.layer.masksToBounds = true
            cell.playerView.layer.addSublayer(cell.playerLayer)
            cell.playerLayer.layoutIfNeeded()
            
            let timescale = cell.player.currentItem?.asset.duration.timescale
            self.totalDurationOfVideo = timescale ?? 0
            let time = CMTimeMakeWithSeconds(self.startTime, preferredTimescale: timescale!)
            cell.player.seek(to: time, toleranceBefore: CMTime.zero, toleranceAfter: CMTime.zero){_ in }
            
            NotificationCenter.default.addObserver(self, selector: #selector(playerDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: cell.player.currentItem)
            
            /************************************Trim Video********************************/
            var mini_max_length = 0
            if let minisLength = UserDefaults.standard.value(forKey: "mini_max_length") as? String {
                mini_max_length = Int(minisLength) ?? 0
            }
            
            cell.rangeSlider.setVideoURL(videoURL: self.videoURL)
            cell.rangeSlider.minSpace = 1.0
            cell.rangeSlider.maxSpace = 60
            cell.rangeSlider.delegate = self
            cell.rangeSlider.showProgressIndicator()
            cell.rangeSlider.maxSpace = Float(mini_max_length)
            cell.rangeSlider.layoutIfNeeded()
            //cell.rangeSlider.setProgressIndicatorImage(image: UIImage(named: "minis_right_frame")!)
            
            let startTimeTxt = "00:00"
            let endTimeTxt = cell.rangeSlider.endTimeView.timeLabel.text ?? "01:00"
            cell.startEndLbl.setLabelDefaultProperty(text:"\(startTimeTxt) - \(endTimeTxt)",font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .right)
            
            cell.durationLbl.setLabelDefaultProperty(text:Int((cell.rangeSlider.duration.rounded())).durationText,font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .center)
            let timeInterval: CMTime = CMTimeMakeWithSeconds(0.01, preferredTimescale: 100)
            timeObserver = cell.player.addPeriodicTimeObserver(forInterval: timeInterval,
                                                               queue: DispatchQueue.main) { (elapsedTime: CMTime) -> Void in
                self.observeTime(elapsedTime: elapsedTime) } as AnyObject?
        }
        
        return cell
    }
    
    func configEditMiniVideoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> EditMiniVideoTableViewCell{
        let cell: EditMiniVideoTableViewCell = tableView.dequeueReusableCell(withIdentifier: MinisStoryBoard.EDIT_MINI_VIDEO_TABLE_VIEW_CELL, for: indexPath) as! EditMiniVideoTableViewCell
            
        if fromEdit == true && self.videoUpdated == false {
            cell.editVideoBtn.isHidden = true
            cell.playerImage.isHidden = false
            
            if miniData?.posters?.mobileApps?[0].fileUrl == nil || miniData?.posters?.mobileApps?[0].fileUrl == "" {
                cell.playerImage.backgroundColor = UIColor.gray
                ///cell.playerImage.kf.setImage(with: URL(string: self.miniData?.noImageAvailableUrl ?? ""))
            }
            else {
                cell.playerImage.kf.setImage(with: URL(string: self.miniData?.posters?.mobileApps?[0].fileUrl ?? ""))
            }
        }
        else {
            cell.player = AVPlayer(url: self.videoURL)
            cell.playerLayer = AVPlayerLayer()
            cell.playerLayer = AVPlayerLayer(player: cell.player)
            cell.playerLayer.videoGravity = .resizeAspectFill
            cell.playerLayer.frame = cell.playerView.layer.bounds
            cell.playerView.layer.masksToBounds = true
            cell.playerView.isUserInteractionEnabled = false
            cell.playerView.layer.addSublayer(cell.playerLayer)
            cell.playerLayer.layoutIfNeeded()
        }
        
        cell.editVideoBtn.addTarget(self, action: #selector(editVideoBtnAction), for: .touchUpInside)
        
        return cell
    }
    
    func configMiniInfoCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> MiniInfoTableViewCell{
        let cell: MiniInfoTableViewCell = tableView.dequeueReusableCell(withIdentifier: MinisStoryBoard.MINIS_INFO_TABLE_VIEW_CELL, for: indexPath) as! MiniInfoTableViewCell
        
        cell.categoryLbl.isHidden = true
        cell.categoryView.isHidden = true
        
        if self.subCategoryList.count > 0 {
            cell.categoryLbl.isHidden = false
            cell.categoryView.isHidden = false

            var categoryNames = [String]()
            for i in 0...self.subCategoryList.count-1 {
                categoryNames.append(self.subCategoryList[i].categoryName ?? "")
            }
            cell.categoryTxt.itemList = categoryNames
        }

        cell.uploadBtn.addTarget(self, action: #selector(uploadBtnAction), for: .touchUpInside)


        /*************************************************From myuploads*********************************************/
        if miniData != nil {
            cell.titleTxt.text = miniData?.contentName
            
            if miniData?.contentDesc != "" {
                cell.descriptionTxt.text = miniData?.contentDesc
                cell.descriptionTxt.textColor = UIColor.textColor()
            }
            
            subCategoryList.compactMap { subCategoryListData in
                if subCategoryListData.categoryUuid == miniData?.contentSubCategoryUuid {
                    cell.categoryTxtField.text = subCategoryListData.categoryName
                }
            }
        }
        
        return cell
    }
    
    @objc func nextBtnAction() {
        ProgressIndicator.shared.show()
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            cell.player.pause()
            cell.playBtnIsHidden(false)
            
            let outputURL = URL(fileURLWithPath:NSSearchPathForDirectoriesInDomains(FileManager.SearchPathDirectory.documentDirectory, FileManager.SearchPathDomainMask.userDomainMask, true).last!)
            let fileManager = FileManager.default
            do {
                try fileManager.createDirectory(at: outputURL, withIntermediateDirectories: true, attributes: nil)
            } catch {}
                
            let targetAppName = Bundle.main.infoDictionary?["CFBundleName"] as! String
            let exportPath: String = NSTemporaryDirectory().appendingFormat("\(targetAppName)/TrimmedVideo.mp4")
            let exportUrl: URL = URL(fileURLWithPath: exportPath)
                
//            // Remove existing file
//            do {
//                try fileManager.removeItem(at: self.videoURL)
//            }
//            catch{}
            
            self.videoURL = exportUrl
            
            let start = CMTimeMake(value: Int64(self.startTime), timescale: 1)
            //let end = CMTimeMake(value: Int64(self.endTime), timescale: 1)
            let end = CMTimeMake(value: Int64(self.draggedEndTime), timescale: 1)
   
            trimVideo(with: (cell.player.currentItem?.asset)!, startTime: start, endTime: end, fileName: "miniID")
        }
       
        return
    }
    
    @objc func uploadBtnAction() {
        let indexPath = IndexPath(row: 1, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MiniInfoTableViewCell {
            let miniTitle = cell.titleTxt.text?.trimmingCharacters(in: .whitespacesAndNewlines).condenseWhitespace() ?? ""
            var miniDesc = cell.descriptionTxt.text.trimmingCharacters(in: .whitespacesAndNewlines).condenseWhitespace()
            let miniSubCategoryName = cell.categoryTxtField.text?.trimmingCharacters(in: .whitespacesAndNewlines).condenseWhitespace()
            var miniCategoryId = ""
            var miniSubCategoryId = ""
            
            if self.categoryList.count > 0 {
                miniCategoryId = self.categoryList[0].categoryUuid ?? ""
            }
            
            if self.subCategoryList.count > 0 {
                for i in 0...self.subCategoryList.count-1 {
                    if miniSubCategoryName == self.subCategoryList[i].categoryName {
                        miniSubCategoryId = self.subCategoryList[i].categoryUuid ?? ""
                    }
                }
            }

            if miniTitle.isEmpty {
                self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_ENTER_TITLE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())

                return
            }
            
            if miniDesc.isEmpty || (miniDesc == LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_A_DESCRIPTION) && cell.descriptionTxt.textColor == UIColor.textColor().withAlphaComponent(0.5)) {
                miniDesc = ""
                ///self.view.makeToast(message: "Description is empty", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
            
            if !cell.categoryView.isHidden {
                if miniSubCategoryId.isEmpty {
                    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_AT_LEAST_ONE_CATEGORY), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    
                    return
                }
            }
            
            //From mini edit
            if fromEdit == true {
                if self.videoUpdated == false && miniTitle == self.miniData?.contentName && miniDesc == self.miniData?.contentDesc && miniSubCategoryId == self.miniData?.contentSubCategoryUuid {
                    self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CHANGES_TO_UPDATE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    
                    return
                }
                else if self.videoUpdated == true {
                    var editedMiniData: miniMetaDataStruct = miniMetaDataStruct(content_uuid: self.miniData?.contentUuid ?? "", content_name: miniTitle, content_desc: miniDesc, content_category_uuid: miniCategoryId, content_template_uuid: self.miniData?.contentTemplateUuid ?? "", content_subcategory_uuid: miniSubCategoryId)
                    
                    var destUrl:URL!
                    do {
                        let path = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                        let documentDirectory = URL(fileURLWithPath: path)
                        let originPath = documentDirectory.appendingPathComponent("MinisOutputVideo-miniID.mp4")
                        destUrl = documentDirectory.appendingPathComponent("MinisOutputVideo-\(self.miniData?.contentUuid ?? "").mp4")
                        editedMiniData.videourl = "\(destUrl!)"
                        try FileManager.default.moveItem(at: originPath, to: destUrl)
                    } catch {
                        print(error)
                    }
                    
                    self.moveToUploadSuccessPage(videourl: destUrl, metadata: editedMiniData)

                    return
                }
                else if self.videoUpdated == false && (miniTitle != self.miniData?.contentName || miniDesc != self.miniData?.contentDesc || miniSubCategoryId != self.miniData?.contentSubCategoryUuid) {
                    let editedMiniData: miniMetaDataStruct = miniMetaDataStruct(content_uuid: self.miniData?.contentUuid ?? "", content_name: miniTitle, content_desc: miniDesc, content_category_uuid: miniCategoryId, content_template_uuid: self.miniData?.contentTemplateUuid ?? "",file_uuid: self.miniData?.contentAssetUuid ?? "", content_subcategory_uuid: miniSubCategoryId, content_asset_uuid: self.miniData?.contentAssetUuid ?? "", videourl: self.miniData?.videoDetails?.fileUrl ?? "")

                    ProgressIndicator.shared.show()
                    self.videoTrimViewModel.updateMiniMetaDataAndVideoUrl(minimetadata: editedMiniData) { success in
                        if success {
                            self.moveToUploadSuccessPage(videourl: URL(string: editedMiniData.videourl), metadata: editedMiniData, videoNotEdited: true)
                        }
                        else {
                            self.view.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.FAILES_TO_UPDATE_DATA), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                        }
                    }

                    return
                }
            }


            self.videoTrimViewModel.uploadMiniMetaData(title: miniTitle, description: miniDesc, categoryId: miniCategoryId, subCategoryId: miniSubCategoryId, videoUrl: self.videoURL)
        }
    }
    
    @objc func editVideoBtnAction() {
        
        self.openDeviceVideoListingVC()
        
        // self.getVideo()
        /*
        if self.fromEdit == true {
            self.getVideo()
        }
        else {
            self.appD.pickerViewSelected = true
            self.dismissViewController()
        }
        */
    }
}

//MARK: AVPlayer methods
extension MinisVideoTrimViewController {
    @objc func playerDidFinishPlaying() {
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            let timescale = cell.player.currentItem?.asset.duration.timescale
            let time = CMTimeMakeWithSeconds(self.startTime, preferredTimescale: timescale!)

            cell.player.pause()
            cell.playBtnIsHidden(false)
            cell.player.seek(to: time, toleranceBefore: CMTime.zero, toleranceAfter: CMTime.zero){_ in }
        }
    }
    
    @objc func playPauseEntireVideo() {
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            if cell.player.isPlaying {
                cell.player.pause()
                cell.playBtnIsHidden(false)
            }
            else {
                self.endTime = self.totalEndTime
                
                let timescale = self.totalDurationOfVideo
                let time = CMTimeMakeWithSeconds(0.0, preferredTimescale: timescale)
                cell.player.seek(to: time, toleranceBefore: CMTime.zero, toleranceAfter: CMTime.zero){_ in }
                cell.player.play()
                cell.playBtnIsHidden(true)
            }
        }
    }
    
    @objc func playTrimmedVideoAction() {
        self.endTime = self.draggedEndTime
        
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            if cell.player.isPlaying {
                cell.player.pause()
                cell.playBtnIsHidden(false)
            }
            else {
                let timescale = cell.player.currentItem?.asset.duration.timescale
                let time = CMTimeMakeWithSeconds(self.startTime, preferredTimescale: timescale!)
                cell.player.seek(to: time, toleranceBefore: CMTime.zero, toleranceAfter: CMTime.zero){_ in }
                cell.player.play()
                cell.playBtnIsHidden(true)
            }
        }
    }
    
    private func observeTime(elapsedTime: CMTime) {
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            if ((cell.player.currentTime().seconds) > self.endTime){
                cell.player.pause()
                cell.playBtnIsHidden(false)
                
                let timescale = cell.player.currentItem?.asset.duration.timescale
                let time = CMTimeMakeWithSeconds(self.startTime, preferredTimescale: timescale!)
                cell.player.seek(to: time, toleranceBefore: CMTime.zero, toleranceAfter: CMTime.zero){_ in }
            }
        }
    }
}

//MARK: - ABVideoRangeSliderDelegate
extension MinisVideoTrimViewController: ABVideoRangeSliderDelegate {
    
    func getTotalEndTime(_ endTime: CGFloat) {
        self.totalEndTime = endTime
    }
    
    func getEndTime(endtime: CGFloat) {
        self.endTime = endtime
    }
    
    func getDraggedEndTime(endtime: CGFloat) {
        if let minisLength = UserDefaults.standard.value(forKey: "mini_max_length") as? String {
            self.draggedEndTime = self.startTime + (Double(minisLength) ?? 0)
            if let draggedEndTime = (self.startTime + (Double(minisLength) ?? 0)) as Double?,
                draggedEndTime < endTime {
                self.draggedEndTime = draggedEndTime
            } else {
                self.draggedEndTime = endTime
            }
        }
    }
    
    func didChangeValue(videoRangeSlider: ABVideoRangeSlider, startTime: Float64, endTime: Float64) {
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            cell.player.pause()
            cell.playBtnIsHidden(false)
            
            let timescale = cell.player.currentItem?.asset.duration.timescale

            if startTime != self.startTime{
                self.startTime = startTime
            }

            if timescale != nil {
                let time = CMTimeMakeWithSeconds(self.startTime, preferredTimescale: timescale!)
                
                if endTime != self.endTime{
                    self.endTime = endTime
                }
                self.getDraggedEndTime(endtime: self.endTime)
                
                cell.player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { _ in
                    let startTimeTxt = cell.rangeSlider.startTimeView.timeLabel.text
                    let endTimeTxt = cell.rangeSlider.endTimeView.timeLabel.text
                    cell.startEndLbl.setLabelDefaultProperty(text:"\(startTimeTxt ?? "00:00") - \(endTimeTxt ?? "00:00")",font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .right)
                    ///cell.durationLbl.setLabelDefaultProperty(text:(Int(self.endTime) - Int(self.startTime)).durationText,font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .center)
                }
            }
            
            print("dheeraj ==> ", self.startTime, ", ", self.endTime)
        }
    }
    
    func indicatorDidChangePosition(videoRangeSlider: ABVideoRangeSlider, position: Float64) {
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = self.tableView.cellForRow(at: indexPath) as? MinisVideoTrimTableViewCell {
            cell.player.pause()
            cell.playBtnIsHidden(false)
            
            if self.progressTime != position {
                self.progressTime = position
                let timescale = cell.player.currentItem?.asset.duration.timescale
                let time = CMTimeMakeWithSeconds(self.progressTime, preferredTimescale: timescale!)
                
                cell.player.seek(to: time, toleranceBefore: CMTime.zero, toleranceAfter: CMTime.zero){_ in
                    let startTimeTxt = cell.rangeSlider.startTimeView.timeLabel.text
                    let endTimeTxt = cell.rangeSlider.endTimeView.timeLabel.text
                    cell.startEndLbl.setLabelDefaultProperty(text:"\(startTimeTxt ?? "00:00") - \(endTimeTxt ?? "00:00")",font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .right)
                    ///cell.durationLbl.setLabelDefaultProperty(text: (Int(self.endTime) - Int(self.startTime)).durationText,font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .center)
                }
            }
        }
    }
    
    func trimVideo(with asset: AVAsset, startTime: CMTime, endTime: CMTime, fileName: String) {
        var outputURL = URL(fileURLWithPath:NSSearchPathForDirectoriesInDomains(
            FileManager.SearchPathDirectory.documentDirectory,
            FileManager.SearchPathDomainMask.userDomainMask, true).last!)
        let fileManager = FileManager.default
        
        do {
            try fileManager.createDirectory(at: outputURL, withIntermediateDirectories: true, attributes: nil)
        }
        catch {
            ProgressIndicator.shared.hide()
        }
        
        outputURL.appendPathComponent("MinisOutputVideo-miniID.mp4")
        
        // Remove existing file
        do {
            try fileManager.removeItem(at: outputURL)
        }
        catch {
            ProgressIndicator.shared.hide()
        }
        
        let timeRange = CMTimeRangeFromTimeToTime(start: startTime, end: endTime)
        
        var mini_max_length = 0
        
        if let minisLength = UserDefaults.standard.value(forKey: "mini_max_length") as? String {
            mini_max_length = Int(minisLength) ?? 0
        }
        
        /*
        if mini_max_length < timeRange.duration.value {
            self.minisLengthAlert(mini_max_length: mini_max_length)
            return
        }
        */
        
        guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetHighestQuality) else {return}
        exporter.outputURL = outputURL
        exporter.outputFileType = .mov
        exporter.timeRange = timeRange

        exporter.exportAsynchronously {
            switch exporter.status {
            case .completed:
                print("exported at \(self.videoURL)")
                do {
                    DispatchQueue.main.async {
                        self.videoURL = outputURL
                        self.videoTrimViewModel.getCategoryList(miniStatus: true)
                    }
                }
                catch {}
                
            case .failed:
                print("failed \(String(describing: exporter.error))")
            
            case .cancelled:
                print("cancelled \(String(describing: exporter.error))")
            
            default: break
          break
            }
        }
    }
    
    func minisLengthAlert(mini_max_length: Int) {
        let alert = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.MINIS_LENGTH_EXCEEDED), message: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.MAXIMUM_VIDEO_LENGTH_FOR_MINIS_IS)) \(mini_max_length) \(LanguageTranslation.shared.getLangString(key: LanguageKey.SECONDS))", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.OK), style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    //MARK: Move to Metadata screen
    func moveToMetaDataScreen(categoryList: [categoryListData], subCategoryList: [subCategoryListData]) {
        self.categoryList = categoryList
        self.subCategoryList = subCategoryList
        self.metaData = true
        self.tableView.reloadData()
        self.tableView.layoutSubviews()
        self.viewDidLayoutSubviews()
    }
}

extension MinisVideoTrimViewController {
    @objc func keyboardWillShow(notification: NSNotification) {
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else {
            // if keyboard size is not available for some reason, dont do anything
            return
        }

        // move the root view up by the distance of keyboard height
        ///self.view.frame.origin.y = 0 - keyboardSize.height + 50
        self.tableView.frame.origin.y = 0 - keyboardSize.height + 50
    }

    @objc func keyboardWillHide(notification: NSNotification) {
        // move back the root view origin to zero
        ///self.view.frame.origin.y = self.navigationController?.navigationBar.frame.height ?? 50 + 30
        self.tableView.frame.origin.y = 0///self.navigationController?.navigationBar.frame.height ?? 50 + 30
    }
}

extension MinisVideoTrimViewController: UNUserNotificationCenterDelegate {
    func showNotification(){
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Video Uploaded Successfully"
        content.body = ""
        content.sound = .default
        content.userInfo = ["value": "Data with local notification"]

        let trigger = UNTimeIntervalNotificationTrigger.init(timeInterval: 1.0, repeats: false)
        let request = UNNotificationRequest(identifier: "reminder", content: content, trigger: trigger)
        center.add(request) { (error) in
            if error != nil {
                print("Error = \(error?.localizedDescription ?? "error local notification")")
            }
        }
    }
    
    //MARK: - UNUSerNotificationDelegates
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        completionHandler([.alert, .badge, .sound])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("Usrinfo associated with notification == \(response.notification.request.content.userInfo)")

        completionHandler()
    }
}

extension MinisVideoTrimViewController:  UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    func getVideo() {
        if UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.savedPhotosAlbum){
            DispatchQueue.main.async {
                if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum) {
                    self.picker.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
                    self.picker.sourceType = .savedPhotosAlbum
                    self.picker.mediaTypes = UIImagePickerController.availableMediaTypes(for: .savedPhotosAlbum)!
                    self.picker.mediaTypes = ["public.movie"]
                    self.picker.allowsEditing = true
                    self.picker.modalPresentationStyle = .fullScreen
                    self.present(self.picker, animated: true, completion: nil)
                }
            }
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
       
        if let selectedVideo:URL = (info[UIImagePickerController.InfoKey.mediaURL] as? URL) {
            picker.dismiss(animated: true) {
                self.metaData = false
                self.videoURL = selectedVideo
                self.videoUpdated = true
                self.tableView.reloadData()
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

extension MinisVideoTrimViewController { // Extension for adding camera functionality for video recording
    
    func openDeviceVideoListingVC() {
        
        if let videoListingVC = Navigation.shared.deviceVideoLisitingVC() as DeviceVideoListingViewController? {
            
            videoListingVC.isEditingVideo = true
            
            videoListingVC.updateAfterEditVideo = { videoURL in
                
                DispatchQueue.main.async {
                    videoListingVC.dismiss(animated: true) {
                        self.videoURL = videoURL
                        self.tableView.reloadData()
                    }
                }
                
            }
            let navController: UINavigationController = UINavigationController(rootViewController: videoListingVC)
            navController.modalPresentationStyle = .fullScreen
            self.present(navController, animated: true)
        }
    }
    
}

extension Int {
    var durationText: String {
        let totalSeconds = Int(self)
        let hours:Int = Int(totalSeconds / 3600)
        let minutes:Int = Int(totalSeconds % 3600 / 60)
        let seconds:Int = Int((totalSeconds % 3600) % 60)

        if hours > 0 {
            return String(format: "%i:%02i:%02i", hours, minutes, seconds)
        } else {
            return String(format: "%02i:%02i", minutes, seconds)
        }
    }
}

extension UINavigationController {
    
    
    func popViewController(animated: Bool = true, completion: @escaping ()->()) {
        CATransaction.begin()
        CATransaction.setCompletionBlock(completion)
        self.popViewController(animated: animated)
        CATransaction.commit()
    }
    
}
