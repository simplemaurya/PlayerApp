//
//  SelectPlaylistTypeViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class SelectPlaylistTypeViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var settingsView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var selectTypeLabel: UILabel!
    @IBOutlet weak var selectTypeTableView: UITableView!
    @IBOutlet weak var borderView: UIView!
    
    let selectTypeMenu : [SelectMenuType] = [SelectMenuType(type: 2, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO), typeImageName: "playlistAudioType"), SelectMenuType(type: 1, typeName: LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO), typeImageName: "playlistVideoType")]
    
    weak var delegate: SelectContentType?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view.backgroundColor = UIColor.clear
        self.innerView.backgroundColor = UIColor.appbackgroundColor()
        self.settingsView.backgroundColor = .clear
        self.borderView.backgroundColor = .black
        self.selectTypeLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_TYPE), font: .lblBold().withSize(16), textColor: .textColor(), textAlignment: .left)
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
        return 40
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            self.dismiss(animated: true) {
                self.delegate?.selectedType(type: 2, contentUuid: "")
            }
        } else {
            self.dismiss(animated: true) {
                self.delegate?.selectedType(type: 1, contentUuid: "")
            }
        }
    }
    
    @objc func closeSelectTypeSheet(){
        self.dismiss(animated: true)
    }
}

public struct SelectMenuType {
    public var type: Int
    public var typeName: String
    public var typeImageName: String
    
    init(type: Int, typeName: String, typeImageName: String) {
        self.type = type
        self.typeName = typeName
        self.typeImageName = typeImageName
    }
}

protocol SelectContentType : AnyObject {
    func selectedType(type: Int, contentUuid: String)
}
