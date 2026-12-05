//
//  AudioPlayerMenuSheetViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 15/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK


class AudioPlayerMenuSheetViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var settingsView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var selectTypeTableView: UITableView!
    @IBOutlet weak var borderView: UIView!
    @IBOutlet weak var innerviewHeightConstraint: NSLayoutConstraint!
    
    //Playlist Details
    @IBOutlet weak var playlistPosterImage: UIImageView!
    @IBOutlet weak var playlistContentDetailsStackView: UIStackView!
    @IBOutlet weak var playlistNameLabel: UILabel!
    @IBOutlet weak var playlistCreatedDateLabel: UILabel!
    @IBOutlet weak var posterInnerView: UIView!
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var contentType: Int = 0 // 1 - Video, 2 - Audio
    var playlistItemData : PlaylistItem?
    var contentUuid: String = ""
    var contentList: ContentList?
    var contentName: String = ""
    var contentDuration: String = ""
    var posterImageUrl: String?
    var isComingFromDetailsPage: Bool = false
    
    
    var selectTypeMenu : [SelectMenuType] = [SelectMenuType]()
    
    //Type = 1 - Sleep Timer, 2 - Playlist
    
    weak var delegate: AudioMenuSelectionAction?
    
    var bitrates: [Int] = []
    var isLive: Int = 0
    var selectedBitrate: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view.backgroundColor = UIColor.clear
        self.innerView.backgroundColor = UIColor.appbackgroundColor()
        self.settingsView.backgroundColor = .clear
        self.borderView.backgroundColor = .black
        self.closeButton.tintColor = .textColor()
        self.closeButton.backgroundColor = .clear
        self.closeButton.addTarget(self, action: #selector(closeSelectTypeSheet), for: .touchUpInside)
        self.selectTypeTableView.backgroundColor = .clear
        self.selectTypeTableView.separatorStyle = .none
        self.selectTypeTableView.dataSource = self
        self.selectTypeTableView.delegate = self
        if #available(iOS 15.0, *) {
            self.selectTypeTableView.sectionHeaderTopPadding = 0
         }
        self.selectTypeTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.selectTypeTableView.frame.width, height: 0))
        self.selectTypeTableView.rowHeight = UITableView.automaticDimension
        
        PlayListStoryboardManager.registerTableViewCell(.SelectPlaylistTypeTableViewCell, in: self.selectTypeTableView)
        self.playlistPosterImage.layer.cornerRadius = 5
        self.playlistPosterImage.contentMode = .scaleAspectFill
        self.playlistNameLabel.setLabelDefaultProperty(text: "", font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.playlistCreatedDateLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(12), textColor: .descriptionTextColor(), textAlignment: .left)
        self.posterInnerView.backgroundColor = .placeHolderColor()
        self.posterInnerView.layer.cornerRadius = 5
        
        var sleepTimerMenu: SelectMenuType
        if appD.sleepTimer?.isValid == true, appD.sleepTimerTime > 0 {
            sleepTimerMenu = SelectMenuType(type: 1, typeName: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.SLEEP_TIMER)) : \(LanguageTranslation.shared.getLangString(key: LanguageKey.ON))", typeImageName: "sleepTimerSheetIcon")
        } else {
            sleepTimerMenu = SelectMenuType(type: 1, typeName: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.SLEEP_TIMER)) : \(LanguageTranslation.shared.getLangString(key: LanguageKey.OFF))", typeImageName: "sleepTimerSheetIcon")
        }
        
        var calculatedHeight: CGFloat = 90
        
        // Check Sleep Timer Menu
        if Reachability.isConnectedToNetwork() == false {
            if let isSleepTimer = UserDefaults.standard.value(forKey: "audioSleepTimer") as? Bool, isSleepTimer {
                self.selectTypeMenu.append(sleepTimerMenu)
                calculatedHeight += 60
            }
        } else {
            if self.appD.isSleepTimerEnable && !self.isComingFromDetailsPage {
                self.selectTypeMenu.append(sleepTimerMenu)
                calculatedHeight += 60
            }
        }
        
        // Check Playlist Menu
        if let playlistEnabled = UserDefaults.standard.value(forKey: UDKey.IS_END_USER_PLAYLIST_ENABLED) as? String, playlistEnabled == "1", !self.appD.isAudioAddonPlaying {
            let playlistMenu = SelectMenuType(type: 2, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_PLAYLIST), typeImageName: "playlistSheetIcon")
            self.selectTypeMenu.append(playlistMenu)
            calculatedHeight += 60
        }
        
        // Check Ambience Menu
        if self.appD.targetName == Target.Chilling && !isComingFromDetailsPage {
            let ambienceMenu = SelectMenuType(type: 3, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.AMBIENCE), typeImageName: "btn_img_ambience")
            self.selectTypeMenu.append(ambienceMenu)
            calculatedHeight += 60
        }
        
        // Audio Quality
        if self.bitrates.count > 0 {
            let audioQuality = SelectMenuType(type: 5, typeName: "\(LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO_QUALITY)) : \(self.selectedBitrate)kbps", typeImageName: "resolutionicon")
            self.selectTypeMenu.append(audioQuality)
            calculatedHeight += 60
        }
        
        // Always Add Share Menu
        if !self.appD.isAudioAddonPlaying {
            let shareMenu = SelectMenuType(type: 4, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE), typeImageName: "phoenixshare")
            self.selectTypeMenu.append(shareMenu)
            calculatedHeight += 60
        }
        
        // Set the final calculated height
        self.innerviewHeightConstraint.constant = calculatedHeight
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.setPlaylistData()
    }
    
    func setPlaylistData(){
         self.playlistNameLabel.text = self.contentName
        
         //Duration
        self.playlistCreatedDateLabel.text = (self.isLive == 1) ? "" : ContentSupport.shared.convertTimeDuration(self.contentDuration)
        
        if let poster = self.posterImageUrl, self.posterImageUrl != "" {
            self.playlistPosterImage.kf.setImage(with: URL(string: poster))
            self.playlistPosterImage.contentMode = .scaleAspectFill
        } else {
            if self.contentType == 2 {
                self.playlistPosterImage.image = UIImage(named: "musicImageIcon")
            } else {
                self.playlistPosterImage.image = UIImage(named: "musicImageIcon")
            }
            self.playlistPosterImage.tintColor = .descriptionTextColor()
            self.playlistPosterImage.contentMode = .center
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.selectTypeMenu.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = PlayListStoryboardManager.dequeueTableViewCell(in: tableView, identifier: .SelectPlaylistTypeTableViewCell, for: indexPath) as! SelectPlaylistTypeTableViewCell
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        
        let menuData = self.selectTypeMenu[indexPath.row]
        cell.selectTypeImageView.image = UIImage(named: menuData.typeImageName)
        cell.selectTypeLabel.text = menuData.typeName
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let menuType = self.selectTypeMenu[indexPath.row].type
        
//        // Don't dismiss for Audio Quality when only 1 bitrate
//        if menuType == 5 && self.bitrates.count <= 1 {
//            return
//        }
        
        self.dismiss(animated: true) {
            self.delegate?.selectedMenu(menuType: self.selectTypeMenu[indexPath.row].type, contentUuid: self.contentUuid)
        }
    }
    
    @objc func closeSelectTypeSheet(){
        self.dismiss(animated: true)
    }
}

protocol AudioMenuSelectionAction : AnyObject {
    func selectedMenu(menuType: Int, contentUuid: String)
}
