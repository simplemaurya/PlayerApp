//
//  PhoenixSettingsAndPrefrenceViewController.swift
//  Sapphire
//
//  Created by Shivam Sharma on 05/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

struct Section {
    var title: String
    var description: String
    var expandableOptions: [String]
    var menuID: String
    var isExpandableCellsHidden: Bool
}

class PhoenixSettingsAndPrefrenceViewController: UIViewController {
    
    @IBOutlet weak var settingMenuTableView: UITableView!
    
    let profileViewModel = ProfileViewModel()
    var globalNotificationStatus = false
    var notificationPrefrence = 0
    var appD:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    var sections = [Section]()
    var statusBarStyle: UIStatusBarStyle = .lightContent
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        self.setBackgroundColor()
        self.setResolution()
        self.setupMenu()
        self.setupCallBack()
        self.configureNavbar(LanguageTranslation.shared.getLangString(key: LanguageKey.SETTING_PREFRENCE))
        self.setTableView()
        self.changeStatusBarStyle()
        NotificationCenter.default.addObserver(self, selector: #selector(self.setupMenu), name: NSNotification.Name(rawValue: "updateNotificationStatus"), object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
        self.updateAudioMiniViewForProfile()
    }
    
    //MARK: Confugure the Navigation Bar
     func configureNavbar(_ title: String){
         self.navigationController?.setNavigationBarHidden(false, animated: true)
         self.navigationController?.navigationBar.isTranslucent = false
         if #available(iOS 13.0, *) {
             self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
         } else {
             self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
         }
         self.navigationController?.navigationBar.backgroundColor = .clear
         let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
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
  
    //MARK: Back Action
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func setupMenu(){
        self.sections.removeAll()
        
        // Autoplay
        let autoplay = Section(title: LanguageTranslation.shared.getLangString(key: LanguageKey.AUTO_PLAY),
                               description: LanguageTranslation.shared.getLangString(key: LanguageKey.ENABLE_FOR_AUTOMATIC_PLAYBACK_CONVENIENCE),
                               expandableOptions: [],
                               menuID: UDKey.AUTOPLAY,
                               isExpandableCellsHidden: true)
        if self.appD.isAutoPlayEnable{
            self.sections.append(autoplay)
        }
        
        // Notifications
        let notification = Section(title: LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS),
                                   description: LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATION_SETTINGS_SUBHEADING),
                                   expandableOptions: [],
                                   menuID: UDKey.NOTIFICATIONS,
                                   isExpandableCellsHidden: true)
        let notificationDisabled = Section(title: LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS_ARE_DISABLED),
                                           description: LanguageTranslation.shared.getLangString(key: LanguageKey.GLOBAL_NOTIFICATION_SUBTITLE_TEXT),
                                           expandableOptions: [],
                                           menuID: UDKey.NOTIFICATIONS_DISABLED,
                                           isExpandableCellsHidden: true)
        
        // Download Quality
        let downloadState = UserDefaults.standard.value(forKey: "downloadQuality") as? Bool ?? false
        let downloadQuality = Section(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD_QUALITY),
                                      description: LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_YOUR_DOWNLOAD_QUALITY),
                                      expandableOptions: [LanguageTranslation.shared.getLangString(key: LanguageKey.HIGH),
                                                          LanguageTranslation.shared.getLangString(key: LanguageKey.MEDIUM),
                                                          LanguageTranslation.shared.getLangString(key: LanguageKey.LOW)],
                                      menuID: UDKey.DOWNLOAD_QUALITY,
                                      isExpandableCellsHidden: !downloadState)
        
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.string(forKey: "require_registration") == "1"{
            self.profileViewModel.fetchNotificationStatus()
            NotificationSettings.shared.checkStatus(handler: { status in
                self.globalNotificationStatus = status
                DispatchQueue.main.async{
                    if status {
                        self.sections.append(notification)
                    } else {
                        self.sections.append(notificationDisabled)
                    }
                    
                    self.sections.append(downloadQuality)
                    self.settingMenuTableView.reloadData()
                }
            })
            
        }
        else {
            self.sections.append(downloadQuality)
        }
        
        // Ambience
        if targetName == "Chilling"{
            let defaultAmbience = Section(title: LanguageTranslation.shared.getLangString(key: LanguageKey.AMBIENCE),
                                          description: LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_DEFAULT_AMBIENCE_TRACK),
                                          expandableOptions: [],
                                          menuID: UDKey.DEFAULT_MABIENCE,
                                          isExpandableCellsHidden: true)
            self.sections.append(defaultAmbience)
        }
        
        self.settingMenuTableView.reloadData()
    }
    
    func setResolution() {
        if UserDefaults.standard.value(forKey: "downloadResolution") as? String == nil {
            UserDefaults.standard.setValue(LanguageTranslation.shared.getLangString(key: LanguageKey.HIGH), forKey: "downloadResolution")
        }
    }
    
    func setupCallBack(){
        profileViewModel.showToastWithMessage = {message,success in
            if self.notificationPrefrence == 1{
                self.notificationPrefrence = 0
            }
            else{
                self.notificationPrefrence = 1
            }
            self.settingMenuTableView.reloadData()
            self.view.makeToast(message: message,duration: 1,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
        }
        
        profileViewModel.setNotificationStatus = {
            prefrence,msg in
            if msg != "" {
                self.view.makeToast(message: msg,duration: 1,
                                    backgroundColor: nil,
                                    messageColor: UIColor.toast_message_Color())
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.notificationPrefrence = prefrence
                self.settingMenuTableView.reloadData()
            }
        }
    }
    
    func setTableView() {
        self.settingMenuTableView.delegate = self
        self.settingMenuTableView.dataSource = self
        self.settingMenuTableView.register(UINib(nibName: "ExpandableTableViewCell", bundle: nil), forCellReuseIdentifier: "ExpandableTableViewCell")
        self.settingMenuTableView.rowHeight = UITableView.automaticDimension
        self.settingMenuTableView.estimatedRowHeight = 44.0
    }
    
    func gotoLoginPage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalPresentationStyle = .overFullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    //MARK: Ambience Preference action
    @objc func openAmbiencePreferenceMenu(){
        if (defaults.string(forKey: "Keylogin") != nil){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController : PhoenixAmbienceSoundViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AMBIENCE_SOUND_VIEW_CONTROLLER) as! PhoenixAmbienceSoundViewController
            viewController.ambienceMenuFrom = .userProfile
            viewController.modalPresentationStyle = .fullScreen
            viewController.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(viewController, animated: true)
        } else {
            self.gotoLoginPage()
        }
    }
}

extension PhoenixSettingsAndPrefrenceViewController : UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let section = sections[section]
        if !section.isExpandableCellsHidden {
            return section.expandableOptions.count + 1
        } else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier:"PhoenixSettingAndPrerenceTableViewCell", for: indexPath) as! PhoenixSettingAndPrerenceTableViewCell
            cell.delegate = self
            cell.notificationOn = notificationPrefrence
            cell.globalNotificationStatus = globalNotificationStatus
            cell.title = sections[indexPath.section].title
            cell.subtitle = sections[indexPath.section].description
            cell.btnSwitc.tag = indexPath.section
           
            cell.changeNotificationCallBack = {
                status in
                self.notificationPrefrence = status
                self.profileViewModel.changeNotificationSetting(status)
            }
            
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            if targetName != "Sapphire"{
                if indexPath.section == 0{
                    cell.title = LanguageTranslation.shared.getLangString(key: LanguageKey.AUTO_PLAY)
                    cell.subtitle = LanguageTranslation.shared.getLangString(key: LanguageKey.ENABLE_FOR_AUTOMATIC_PLAYBACK_CONVENIENCE)
                    if let autoplay = UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool{
                        cell.buttonOn = autoplay
                    }
                } else {
                    cell.title = sections[indexPath.section].title
                    cell.subtitle = sections[indexPath.section].description
                    if sections[indexPath.row].menuID == UDKey.DEFAULT_MABIENCE{
                        cell.btnSwitc.isHidden = true
                    }
                }
            }
    
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ExpandableTableViewCell", for: indexPath) as! ExpandableTableViewCell
            cell.titleLbl.text = sections[indexPath.section].expandableOptions[indexPath.row - 1]
            cell.selectionStyle = .none
            
            if !self.sections[indexPath.section].isExpandableCellsHidden, self.sections[indexPath.section].menuID == UDKey.DOWNLOAD_QUALITY {
                if let resolution = UserDefaults.standard.value(forKey: "downloadResolution") as? String {
                    cell.isSelect = (resolution == sections[indexPath.section].expandableOptions[indexPath.row - 1]) ? true : false
                }
            }
                
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if self.sections[indexPath.section].menuID == UDKey.DOWNLOAD_QUALITY {
            if indexPath.row > 0 {
                UserDefaults.standard.set(self.sections[indexPath.section].expandableOptions[indexPath.row-1], forKey: "downloadResolution")
                let indexSet = IndexSet(integer: indexPath.section)
                UIView.performWithoutAnimation {
                    self.settingMenuTableView.reloadSections(indexSet, with: .none)
                }

            }
        }
        else if sections[indexPath.section].menuID == UDKey.NOTIFICATIONS_DISABLED{
            NotificationSettings.shared.turnOnGlobalNotificationSettings()
        }
        else if sections[indexPath.section].menuID == UDKey.DEFAULT_MABIENCE{
            self.openAmbiencePreferenceMenu()
        }
    }
}

// MARK: - Bulk Download - Download Quality
extension PhoenixSettingsAndPrefrenceViewController: DownloadQuality {
    func downloadQuality(tag: Int) {
        if sections[tag].menuID == UDKey.DOWNLOAD_QUALITY {
            self.sections[tag].isExpandableCellsHidden = !sections[tag].isExpandableCellsHidden
            
            if self.sections[tag].isExpandableCellsHidden == true {
                UserDefaults.standard.set(self.sections[tag].expandableOptions[0], forKey: "downloadResolution")
            }
            
            let indexSet = IndexSet(integer: tag)
            self.settingMenuTableView.reloadSections(indexSet, with: .none)
        }
    }
}
