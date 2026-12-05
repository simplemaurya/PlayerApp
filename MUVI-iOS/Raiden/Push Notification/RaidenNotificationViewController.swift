//
//  RaidenNotificationViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 08/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenNotificationViewController: UIViewController {

    @IBOutlet var noDatalbl: UILabel!
    @IBOutlet var tableView: UITableView!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    var noInternetView : PhoenixNoInternetView!
    var notificationViewModel = NotificationViewModel()
    var notificationList:[NotificationListOutput] = [NotificationListOutput]()
    var page = 1
    private let refreshControl = UIRefreshControl()
    var isInternetAvailable: Bool = false
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setBackgroundColor()
        self.changeStatusBarStyle()
        self.configureNavBar()
        self.setNoInternetView()
        self.setUpTableView()
        self.setNoDataLabel()
        self.setCallbacks()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.fetchNotificationList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        
        PushNotification.shared.removeNotification()
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
          tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        PushNotification.shared.pendingNotification = 0
    }
   
    private func configureNavBar(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.navigationController?.setNavigationBarHidden(false, animated: true)

        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back"), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()

        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    func setNoInternetView() {
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
        self.view.addSubview(noInternetView)
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    fileprivate func setUpTableView() {
        self.tableView.isHidden = true
        self.tableView.backgroundColor = UIColor.clear
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.separatorColor = UIColor.placeHolderColor()
        self.tableView.refreshControl = self.refreshControl
        self.refreshControl.tintColor = UIColor.buttonColor()
        // Configure Refresh Control
        self.refreshControl.addTarget(self, action: #selector(self.refreshNotificationList(_:)), for: .valueChanged)
        self.tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.frame.width, height: 0))
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.register(UINib(nibName: StoryboardRaiden.RAIDEN_NOTIFICATION_TABLEVIEW_CELL, bundle: nil), forCellReuseIdentifier: StoryboardRaiden.RAIDEN_NOTIFICATION_TABLEVIEW_CELL)
    }
    
    func setNoDataLabel() {
        self.noDatalbl.isHidden = true
        self.noDatalbl.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.NO_NOTIFICATION_FOUND),
                                               font: UIFont.lblNormal().withSize(15),
                                               textColor: UIColor.descriptionTextColor(),
                                               textAlignment: .center)
    }
    
    // Fetch notification list
    func fetchNotificationList(isrefreshing: Bool = false) {
        if self.isInternetAvailable {
            self.noInternetView.isHidden = true
            self.page = 1
            
            if !isrefreshing {
                ProgressIndicator.shared.show()
            }
            
            // Update notification read status
            self.updateNotificationStatus()
            
            // Fetch all notification list
            self.notificationViewModel.getAllNotificationList(page: self.page, isrefreshing: isrefreshing)
        }
        else {
            ProgressIndicator.shared.hide()
            self.noInternetView.isHidden = false
            self.refreshControl.endRefreshing()
        }
    }
    
    // Refresh notification list
    @objc private func refreshNotificationList(_ sender: Any) {
        self.fetchNotificationList(isrefreshing: true)
    }
    
    // Update notification status
    func updateNotificationStatus() {
        // Read all
        self.notificationViewModel.updateNotificationStatus(pushnotificationuuid: "", status: 0, readall: true)
    }
}

extension RaidenNotificationViewController {
    
    func setCallbacks() {
        self.notificationViewModel.notificationlist = { notification_list, error_message, status, is_refreshing in
            ProgressIndicator.shared.hide()
            
            if is_refreshing {
                self.notificationList.removeAll()
            }
            
            if status {
                if notification_list.count > 0 {
                    for i in 0...notification_list.count-1 {
                        self.notificationList.append(notification_list[i])
                    }
                }
             
                self.updateUI(self.notificationList, isrefreshing: is_refreshing)
                return
            }
            
            self.updateUI([], isrefreshing: false)
            return
        }
        
        self.notificationViewModel.notificationStatus = { message, status in
            /*
            if status {
                self.view.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
            }
            */
            return
        }
    }
    
    func updateUI(_ list: [NotificationListOutput], isrefreshing: Bool = false) {
        if isrefreshing {
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
            PushNotification.shared.pendingNotification = 0
            self.refreshControl.endRefreshing()
        }
        
        if list.count > 0 {
            self.tableView.reloadData()
            self.tableView.isHidden = false
            self.noDatalbl.isHidden = true
            return
        }
       
        self.tableView.isHidden = true
        self.noDatalbl.isHidden = false
        return
    }
}

//MARK: - UITableView delegates and datasource
extension RaidenNotificationViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.notificationList.count
    }
  
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let lastIndex = self.notificationList.count - 1
        
        if indexPath.row == lastIndex {
            if #available(iOS 13.0, *) {
                let spinner = NVActivityIndicatorView(frame: CGRect(x: 0, y: 20, width: tableView.bounds.width, height: 20))
                spinner.type = .circleStrokeSpin
                spinner.color = UIColor.buttonColor()
                spinner.startAnimating()
                let footerView = UIView(frame: CGRect(x: 0, y: 0, width: self.tableView.bounds.width, height: 44))
                footerView.addSubview(spinner)
                self.tableView.tableFooterView = footerView
                self.tableView.tableFooterView?.isHidden = false
                
                if self.notificationViewModel.notificationCount > self.notificationList.count {
                    // tell the table view to reload with the new data
                    self.page = self.page + 1
                    self.notificationViewModel.getAllNotificationList(page: self.page)
                }
                else {
                    self.tableView.tableFooterView?.isHidden = true
                }
                
            }
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedContentUuid:String = self.notificationList[indexPath.row].deepLink?.contentUuid ?? ""
        let selectedStructureUuid:String = self.notificationList[indexPath.row].deepLink?.structureUuid ?? ""
        let selectedAssetType:Int = self.notificationList[indexPath.row].deepLink?.contentAssetType ?? 0
        let isPlaylistSelected:Int = self.notificationList[indexPath.row].deepLink?.isPlaylist ?? 0
        let selectedPlaylistUuid:String = self.notificationList[indexPath.row].deepLink?.playlistUuid ?? ""
        let customUrl:String = self.notificationList[indexPath.row].deepLink?.customUrl ?? ""
        let isParent:Int = self.notificationList[indexPath.row].deepLink?.isParent ?? 0
        let contentParentUuid:String = self.notificationList[indexPath.row].deepLink?.contentParentUuid ?? ""
        let rootParentUuid:String = self.notificationList[indexPath.row].deepLink?.rootParentUuid ?? ""
        let contentLevel:Int = self.notificationList[indexPath.row].deepLink?.contentLevel ?? 0
        let maturityRating:Int = self.notificationList[indexPath.row].deepLink?.maturityRating ?? 0
                
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.value(forKey: UDKey.MULTIPLE_PROFILE) as? String == "1" && maturityRating > 0 {
            if self.appD.userMaturityAge != 0 && self.appD.userMaturityAge < maturityRating {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.CANNOT_LOAD_THIS_CONTENT), duration: 1, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
        }
        
        var notificationData = NotificationModel()
        if !customUrl.isEmpty{
            notificationData = NotificationModel(customUrl:customUrl)
        }
        
        //Private playlist content
        if isPlaylistSelected == 1 && !selectedPlaylistUuid.isEmpty {
            notificationData = NotificationModel(isPlaylist: 1, playlistUuid: selectedPlaylistUuid, contentAssestType: selectedAssetType)
        }
        
        //Single/nested content
        else if !selectedContentUuid.isEmpty {
            notificationData = NotificationModel(contentUuid: selectedContentUuid, structureUuid: selectedStructureUuid, contentAssestType: selectedAssetType, isParent: isParent, contentLevel: contentLevel, contentParentUuid: contentParentUuid, rootParentUuid: rootParentUuid, maturityRating: maturityRating)
        }
        
        navigateFromNotification(notificationData)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        return self.configNotificationCell(tableView, cellForRowAt: indexPath)
    }
    
    func configNotificationCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> RaidenNotificationsTableViewCell{
        let cell: RaidenNotificationsTableViewCell = tableView.dequeueReusableCell(withIdentifier: StoryboardRaiden.RAIDEN_NOTIFICATION_TABLEVIEW_CELL, for: indexPath) as! RaidenNotificationsTableViewCell
        
        cell.titleLbl.text = self.notificationList[indexPath.row].pushTitle
        cell.descriptionLbl.text = self.notificationList[indexPath.row].pushContent
        cell.setDateTime = self.notificationList[indexPath.row].createdAt ?? ""
        cell.notificationImg.kf.setImage(with: URL(string: self.notificationList[indexPath.row].image ?? ""))
        cell.setImage = self.notificationList[indexPath.row].image ?? ""
        cell.delete.tag = indexPath.row
        cell.delete.addTarget(self, action: #selector(self.deleteNotification(_:)), for: .touchUpInside)
        return cell
    }
    
    @objc func deleteNotification(_ sender: UIButton) {
        let titleTxt = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
        let messageTxt = LanguageTranslation.shared.getLangString(key: LanguageKey.DO_YOU_WANT_TO_DELETE_THIS_NOTIFICATION)
        let deleteTxt = LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE)
        let cancelTxt = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL)
       
        let alertController = UIAlertController(title: titleTxt, message: messageTxt, preferredStyle: .alert)
        let cancelAction = UIAlertAction(title: cancelTxt, style: .cancel) { UIAlertAction in }
        let deleteAction = UIAlertAction(title: deleteTxt, style: .destructive) { UIAlertAction in
            
            // Delete selected data
            self.notificationList.remove(at: sender.tag)
            let indexPath = IndexPath(item: sender.tag, section: 0)
            self.tableView.deleteRows(at: [indexPath], with: .none)
            self.updateUI(self.notificationList)
        }
       
        alertController.addAction(deleteAction)
        alertController.addAction(cancelAction)
        self.present(alertController, animated: true, completion: nil)
    }
}

extension RaidenNotificationViewController: NoInternetConnectionViewDelegate {
    
    func refreshCurrentViewController(sender: UIButton) {
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.fetchNotificationList(isrefreshing: false)
    }
    
    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
        self.isInternetAvailable = isInternetAvailable
    }
}
