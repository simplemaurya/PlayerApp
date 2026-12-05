//
//  DownloadSettingsViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 09/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit

class DownloadSettingsViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var streamOption = [SettingsMenuModel]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.accessibilityLabel = "page_title_download"
        self.tableView.dataSource = self
        self.tableView.delegate = self
        self.tableView.register(UINib(nibName: "SettingMenuCell", bundle: nil), forCellReuseIdentifier: "SettingMenuCell")
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.setNavigationBarMenu(viewController: .defaultVewController, titleText: UserDefaults.standard.string(forKey: "download") ?? "Download")
        self.setUpMenu()
    }
    
   func setUpMenu(){
        self.streamOption.removeAll()
    let alwaysPlayBest = SettingsMenuModel(menuName: UserDefaults.standard.string(forKey: "download_on_wifi_only") ?? "Download on Wifi Only", menuPermalink: "download_only_wifi", menuHintText: "", isEnable: UserDefaults.standard.bool(forKey: "download_only_wifi"), cellId: "download_wifi", mainMenuId: "download_wifi", menuHintId: "download_wifi", switchId: "wifi_toggle")
        self.streamOption.append(alwaysPlayBest)
    
    }
    
    @objc func notificationOnOff(_ sender: UISwitch){
        UserDefaults.standard.setValue(sender.isOn, forKey: "download_only_wifi")
        UserDefaults.standard.synchronize()
        self.streamOption[sender.tag].isEnable = sender.isOn
        self.tableView.reloadRows(at: [IndexPath(row: sender.tag, section: 0)], with: .none)
    }

}
extension DownloadSettingsViewController: UITableViewDataSource, UITableViewDelegate{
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
        cell.bottomView.isHidden = true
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
