//
//  SteamingSettingsViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 08/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit

class StreamingSettingsViewController: UIViewController {

    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var subView: UIView!
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var streamOption = [SettingsMenuModel]()
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

       self.tableView.dataSource = self
        self.tableView.delegate = self
        self.tableView.register(UINib(nibName: "SettingMenuCell", bundle: nil), forCellReuseIdentifier: "SettingMenuCell")
        self.navigationItem.accessibilityLabel = "page_title_stream"
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.setNavigationBarMenu(viewController: .defaultVewController, titleText: UserDefaults.standard.string(forKey: "stream") ?? "Stream")
        
        if AudioPlayerManager.shared.isPlaying(){
            self.subView.isHidden = false
            setupAudioMiniView()
        }
        else{
            self.subView.isHidden = true
        }
        
        self.setUpMenu()
    }
    
    func setUpMenu(){
        self.streamOption.removeAll()
        if UserDefaults.standard.string(forKey: "ResolutionSettingChanged") == nil{
            UserDefaults.standard.setValue(true, forKey: "always_play_best")
        }
        if UserDefaults.standard.string(forKey: "MobileDataSettingChanged") == nil{
            UserDefaults.standard.setValue(true, forKey: "notify_internet_change")
        }
        
        let alwaysPlayBest = SettingsMenuModel(menuName: (UserDefaults.standard.string(forKey: "always_play_best_resolution") ?? "Always Play Best Resolution"), menuPermalink: "always_play_best", menuHintText: "", isEnable: UserDefaults.standard.bool(forKey: "always_play_best") , cellId: "best_resolution", mainMenuId: "best_resolution", menuHintId: "manage_stream_settings", switchId: "resolution_toggle")
        self.streamOption.append(alwaysPlayBest)
        
        let notifyStreamMobileData = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "notify_when_streaming_on_mobile_data") ?? "Notify When Streaming on Mobile Data", menuPermalink: "notify_internet_change", menuHintText: "", isEnable: UserDefaults.standard.bool(forKey: "notify_internet_change") , cellId: "notify_mobile_data", mainMenuId: "notify_mobile_data", menuHintId: "notify_mobile_data", switchId: "mobile_data_toggle")
        self.streamOption.append(notifyStreamMobileData)
        self.tableView.reloadData()
    }
    
    func setupAudioMiniView(){
        let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
        initialViewcontroller.posterUrl = self.posterUrl
        initialViewcontroller.name = self.name
        initialViewcontroller.genre = self.appD.genre
        let def = UserDefaults.standard
        def.setValue("no", forKey: "comingNow")
        def.synchronize()
        addChild(initialViewcontroller)
        initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
        self.subView.addSubview(initialViewcontroller.view)
        NSLayoutConstraint.activate([
            initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
            initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
            initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
            initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
        ])
        
        initialViewcontroller.didMove(toParent: self)
    }
    
    @objc func notificationOnOff(_ sender: UISwitch){
        if sender.tag == 0{
            UserDefaults.standard.setValue("true", forKey: "ResolutionSettingChanged")
            UserDefaults.standard.setValue(sender.isOn, forKey: "always_play_best")
        }
        else{
            UserDefaults.standard.setValue("true", forKey: "MobileDataSettingChanged")
            UserDefaults.standard.setValue(sender.isOn, forKey: "notify_internet_change")
        }
        UserDefaults.standard.synchronize()
        self.streamOption[sender.tag].isEnable = sender.isOn
        self.tableView.reloadRows(at: [IndexPath(row: sender.tag, section: 0)], with: .none)
    }

}

extension StreamingSettingsViewController: UITableViewDataSource, UITableViewDelegate{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.streamOption.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: SettingMenuCell = tableView.dequeueReusableCell(withIdentifier: "SettingMenuCell", for: indexPath) as! SettingMenuCell
        cell.accessibilityIdentifier = self.streamOption[indexPath.row].cellId
        cell.settingMenuTitle.accessibilityIdentifier = self.streamOption[indexPath.row].mainMenuId
        cell.settingMenuHintText.accessibilityIdentifier = self.streamOption[indexPath.row].menuHintId
        cell.notificationSwitch.accessibilityIdentifier = self.streamOption[indexPath.row].switchId
        cell.settingMenuTitle.text = self.streamOption[indexPath.row].menuName
        cell.settingMenuHintText.text = self.streamOption[indexPath.row].menuHintText
        cell.settingMenuHintText.isHidden = true
        cell.bottomView.isHidden = (indexPath.row == self.streamOption.count - 1) ? true : false
        cell.notificationSwitch.tag = indexPath.row
        cell.notificationSwitch.isOn = self.streamOption[indexPath.row].isEnable
        cell.notificationSwitch.addTarget(self, action: #selector(self.notificationOnOff), for: .primaryActionTriggered)
        cell.notificationSwitch.transform = CGAffineTransform(scaleX: 0.75, y: 0.75)
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 70
    }
}
