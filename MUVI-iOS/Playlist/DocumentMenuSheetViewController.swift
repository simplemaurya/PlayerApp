//
//  DocumentMenuSheetViewController.swift
//  MUVI-iOS
//
//  Created by Simple on 27/04/25.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK


class DocumentMenuSheetViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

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
    @IBOutlet weak var documentTypeLabel: UILabel!
    @IBOutlet weak var posterInnerView: UIView!
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    var contentType: Int = 0 // 1 - Video, 2 - Audio
    var playlistItemData : PlaylistItem?
    var contentUuid: String = ""
    var contentList: ContentList?
    var contentName: String = ""
    var documentType: String = ""
    var posterImageUrl: String?
    var isComingFromDetailsPage: Bool = false
    
    
    var selectTypeMenu : [SelectMenuType] = [SelectMenuType]()
    
    //Type = 1 - Sleep Timer, 2 - Playlist
    
    weak var delegate: DocumentMenuSelectionAction?
    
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
        self.documentTypeLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(12), textColor: .descriptionTextColor(), textAlignment: .left)
        self.posterInnerView.backgroundColor = .placeHolderColor()
        self.posterInnerView.layer.cornerRadius = 5
        
        var calculatedHeight: CGFloat = 90
        
        // Always Add Share Menu
          let shareMenu = SelectMenuType(type: 1, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE), typeImageName: "phoenixshare")
          self.selectTypeMenu.append(shareMenu)
          calculatedHeight += 60
        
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
         self.documentTypeLabel.text = self.documentType
        
        if let poster = self.posterImageUrl, self.posterImageUrl != "" {
            self.playlistPosterImage.kf.setImage(with: URL(string: poster))
            self.playlistPosterImage.contentMode = .scaleAspectFill
        } else {
            self.playlistPosterImage.image = UIImage(named: "doc_icon")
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
        self.dismiss(animated: true) {
            self.delegate?.selectedMenu(menuType: self.selectTypeMenu[indexPath.row].type, contentUuid: self.contentUuid)
        }
    }
    
    @objc func closeSelectTypeSheet(){
        self.dismiss(animated: true)
    }
}

protocol DocumentMenuSelectionAction : AnyObject {
    func selectedMenu(menuType: Int, contentUuid: String)
}
