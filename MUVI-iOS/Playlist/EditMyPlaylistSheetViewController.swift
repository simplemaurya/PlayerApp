//
//  EditMyPlaylistSheetViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 08/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class EditMyPlaylistSheetViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var settingsView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var selectTypeTableView: UITableView!
    @IBOutlet weak var borderView: UIView!
    
    //Playlist Details
    @IBOutlet weak var playlistPosterImage: UIImageView!
    @IBOutlet weak var playlistContentDetailsStackView: UIStackView!
    @IBOutlet weak var playlistNameLabel: UILabel!
    @IBOutlet weak var playlistCreatedDateLabel: UILabel!
    @IBOutlet weak var posterInnerView: UIView!
    
    
    var contentType: Int = 1 // 1 - Video, 2 - Audio
    var playlistItemData : PlaylistItem?
    
    let selectTypeMenu : [SelectMenuType] = [SelectMenuType(type: 1, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_PLAYLIST), typeImageName: "playlistEditIcon"), SelectMenuType(type: 2, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_PLAYLIST), typeImageName: "playlistDeleteIcon")]
    
    weak var delegate: SelectContentType?
    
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.setPlaylistData()
    }
    
    func setPlaylistData(){
        self.playlistNameLabel.text = self.playlistItemData?.playlistName ?? ""
        if let playlistCreationDate = self.playlistItemData?.playlistCreatedDate {
            self.playlistCreatedDateLabel.text = ContentSupport.shared.formattedDateString(from: playlistCreationDate)
        }
        
        if let playlistsContents = self.playlistItemData?.contentList {
            /*
             if var currentText = self.playlistCreatedDateLabel.text {
                 currentText.append(" • \(playlistsContents.count) Tracks")
                 self.playlistCreatedDateLabel.text = currentText
             }
             */
           
            if playlistsContents.count > 0 {
                if let firstContentPoster = playlistsContents[0].posters?.mobileApps?[0].fileUrl {
                    self.playlistPosterImage.kf.setImage(with: URL(string: firstContentPoster))
                    self.playlistPosterImage.contentMode = .scaleAspectFill
                } else {
                    if self.contentType == 2 {
                        self.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                    } else {
                        self.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                    }
                    self.playlistPosterImage.tintColor = .textColor()
                    self.playlistPosterImage.contentMode = .center
                }
            } else {
                if self.contentType == 2 {
                    self.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
                } else {
                    self.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
                }
                self.playlistPosterImage.tintColor = .textColor()
                self.playlistPosterImage.contentMode = .center
            }
        } else {
            if self.contentType == 2 {
                self.playlistPosterImage.image = UIImage(named: "playlistDefaultAudioImage")?.withRenderingMode(.alwaysTemplate)
            } else {
                self.playlistPosterImage.image = UIImage(named: "videoPlaylistDeafultIcon")?.withRenderingMode(.alwaysTemplate)
            }
            self.playlistPosterImage.tintColor = .textColor()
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
        return 45
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            self.dismiss(animated: true) {
                self.delegate?.selectedType(type: 1, contentUuid: "")
            }
        } else {
            self.dismiss(animated: true) {
                self.delegate?.selectedType(type: 2, contentUuid: "")
            }
        }
    }
    
    @objc func closeSelectTypeSheet(){
        self.dismiss(animated: true)
    }

}
