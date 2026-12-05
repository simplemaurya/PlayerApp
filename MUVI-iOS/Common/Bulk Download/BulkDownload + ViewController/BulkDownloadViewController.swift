//
//  BulkDownloadViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 21/01/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

@objc protocol BulkDownloadProtocol : AnyObject {
    func selectedSeason(seasonuuid: String)
    @objc optional func updateSeasonDownload(seasonuuid: String)
}

class BulkDownloadViewController: UIViewController {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var settingsView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var selectTypeTableView: UITableView!
    @IBOutlet weak var borderView: UIView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    
    weak var delegate: BulkDownloadProtocol?
    var seasonData: [ContentList]?
    var episodeContentList: ParentContentList?
    var selectedSeason: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    func setUI() {
        self.view.backgroundColor = UIColor.clear
        self.innerView.backgroundColor = UIColor.appbackgroundColor()
        self.settingsView.backgroundColor = .clear
        self.borderView.backgroundColor = .lightGray.withAlphaComponent(0.1)
        self.titleLbl.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD), font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.closeButton.tintColor = .textColor()
        self.closeButton.backgroundColor = .clear
        self.closeButton.addTarget(self, action: #selector(closeSelectTypeSheet), for: .touchUpInside)
        self.selectTypeTableView.backgroundColor = .clear
        self.selectTypeTableView.separatorStyle = .singleLine
        self.selectTypeTableView.separatorColor = .lightGray.withAlphaComponent(0.1)
        self.selectTypeTableView.separatorInset = .zero
        self.selectTypeTableView.dataSource = self
        self.selectTypeTableView.delegate = self
        self.selectTypeTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.selectTypeTableView.frame.width, height: 0))
        self.selectTypeTableView.rowHeight = UITableView.automaticDimension
        self.selectTypeTableView.register(UINib(nibName: Storyboard.BULK_DOWNLOAD_TABLEVIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.BULK_DOWNLOAD_TABLEVIEW_CELL)
        if #available(iOS 15.0, *) {
            self.selectTypeTableView.sectionHeaderTopPadding = 0
        }
        
        self.heightConstraint.constant = 180.0
        if seasonData?.count ?? 0 > 1 {
            if seasonData?.count ?? 0 > 4 {
                self.heightConstraint.constant = self.heightConstraint.constant + CGFloat((4 * 50))
            }
            else {
                self.heightConstraint.constant = self.heightConstraint.constant + CGFloat(((seasonData?.count ?? 1) * 50))
            }
        }
    }
}

extension BulkDownloadViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return seasonData?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Storyboard.BULK_DOWNLOAD_TABLEVIEW_CELL, for: indexPath) as! BulkDownloadTableViewCell
        
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.seasonLbl.tag = indexPath.row
        cell.seasonLbl.text = self.seasonData?[indexPath.row].contentName
        cell.download.tag = indexPath.row
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.dismiss(animated: true) {
            self.selectedSeason = self.seasonData?[indexPath.row].contentUuid
            self.delegate?.selectedSeason(seasonuuid: self.selectedSeason ?? "")
        }
    }
    
    @objc func closeSelectTypeSheet(){
        self.dismiss(animated: true)
    }
}
