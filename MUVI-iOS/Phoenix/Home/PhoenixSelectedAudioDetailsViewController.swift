//
//  PhoenixSelectedAudioDetailsViewController.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 13/02/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class PhoenixSelectedAudioDetailsViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var songBannerImage: UIImageView!
    @IBOutlet weak var songName: UILabel!
    @IBOutlet weak var singerName: UILabel!
    @IBOutlet weak var doneBtn: UIButton!
    @IBOutlet weak var mainView: UIView!
    
    var selectedAudioIndex: Int?
    var songname: String?
    var singername: String?
    var songImage: String?
   
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initialSetUp()
        setUpTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }

    fileprivate func initialSetUp() {
        self.mainView.backgroundColor = UIColor.placeHolderColor()
        self.mainView.layer.cornerRadius = 5.0
        
        self.songBannerImage.image = UIImage(named: "default-aod-img")
        self.songBannerImage.layer.cornerRadius = 5.0
        
        self.songName.textColor = UIColor.textColor()
        self.songName.numberOfLines = 2
        self.songName.font = UIFont.lblNormal().withSize(17)
        self.songName.text = self.songname
        
        self.singerName.textColor = UIColor.hintcolor()
        self.singerName.numberOfLines = 2
        self.singerName.font = UIFont.lblNormal().withSize(15)
        self.singerName.text = self.singername
        
        self.doneBtn.backgroundColor = UIColor.placeHolderColor()
        self.doneBtn.titleLabel?.font = UIFont.lblBold().withSize(17)
        self.doneBtn.titleLabel?.tintColor = UIColor.textColor()
        self.doneBtn.layer.cornerRadius = 5.0
        self.doneBtn.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DONE), for: .normal)
    }

    fileprivate func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.separatorColor = .clear
        self.tableView.backgroundColor = .clear
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_SELECTED_AUDIO_DETAILS_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_SELECTED_AUDIO_DETAILS_CELL)
    }
}

extension PhoenixSelectedAudioDetailsViewController:UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: PhoenixSelectedAudioDetailsTableViewCell = tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_SELECTED_AUDIO_DETAILS_CELL, for: indexPath) as! PhoenixSelectedAudioDetailsTableViewCell
        
        cell.btn.tag = indexPath.row
        cell.btn.addTarget(self, action: #selector(btnAction(sender:)), for: .touchUpInside)
        
        if indexPath.row == 0 {
            //cell.imageview.image = UIImage(named: "play")
            cell.lbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_NOW)
            
        }
        else if indexPath.row == 1 {
            //cell.imageview.image = UIImage(named: "")
            cell.lbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_LIBRARY)
        }
        else if indexPath.row == 2 {
            //cell.imageview.image = UIImage(named: "playList")
            cell.lbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_PLAYLIST)
        }
        else if indexPath.row == 3 {
            //cell.imageview.image = UIImage(named: "")
            cell.lbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_QUEUE)
        }
        else if indexPath.row == 4 {
            //cell.imageview.image = UIImage(named: "")
            cell.lbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_NEXT)
        }
        else if indexPath.row == 5 {
            //cell.imageview.image = UIImage(named: "share")
            cell.lbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE)
        }

        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60.0
    }
    
}

extension PhoenixSelectedAudioDetailsViewController {
    
    @objc func btnAction(sender: UIButton) {}
}
