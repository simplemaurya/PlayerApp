//
//  PhoenixSettingAndPrerenceTableViewCell.swift
//  Sapphire
//
//  Created by Shivam Sharma on 05/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

protocol DownloadQuality : AnyObject {
    func downloadQuality(tag: Int)
}

class PhoenixSettingAndPrerenceTableViewCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var btnSwitc: UISwitch!
    @IBOutlet weak var btnExpend: UIButton!
    
    var globalNotificationStatus  = false
    var notificationOn : Int  = 0
    var changeNotificationCallBack : ((Int)->())?
    weak var delegate: DownloadQuality?
  
    var buttonOn :Bool =  true {
        didSet{
            if buttonOn{
                self.btnSwitc.setOn(true, animated: true)
            }
            else{
                self.btnSwitc.setOn(false, animated: true)
            }
        }
    }
    
    var title : String! {
        didSet {
            if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.AUTO_PLAY){
                self.buttonOn = UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true
              if self.buttonOn{
                UserDefaults.standard.setValue(true, forKey: "autoPlayEnabled")
              }
                self.btnExpend.isHidden = true
                self.btnSwitc.isHidden = false
            }
            else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS){
                self.setNotificationStatus()
                self.btnExpend.isHidden = true
                self.btnSwitc.isHidden = false
            }
            else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS_ARE_DISABLED){
                // self.setNotificationStatus()
                self.btnExpend.isHidden = false
                self.btnSwitc.isHidden = true
            }
            else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD_QUALITY){
                self.buttonOn = UserDefaults.standard.value(forKey: "downloadQuality") as? Bool ?? false
                self.btnExpend.isHidden = true
                self.btnSwitc.isHidden = false
            }
            
            self.titleLabel.setLabelDefaultProperty(text: self.title ?? "",font: UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
        }
    }
    
    var subtitle : String!{
        didSet{
            descriptionLabel.setLabelDefaultProperty(text: self.subtitle ?? "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.btnExpend.tintColor = UIColor.textColor()
        self.btnSwitc.onTintColor =  UIColor.buttonColor()
        self.contentView.backgroundColor = UIColor.appbackgroundColor()
    }
    
    @IBAction func btnSwitchTapped(_ sender: UISwitch) {
        if self.title ==  LanguageTranslation.shared.getLangString(key: LanguageKey.AUTO_PLAY) {
            if buttonOn {
                UserDefaults.standard.setValue(false, forKey: "autoPlayEnabled")
            }
            else{
                UserDefaults.standard.setValue(true, forKey: "autoPlayEnabled")
            }
        }
        else if self.title ==  LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS) {
            if globalNotificationStatus && notificationOn == 1 {
                self.changeNotificationCallBack?(0)
            }
            else  if globalNotificationStatus && notificationOn == 0  {
                self.changeNotificationCallBack?(1)
            }
        }
        else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD_QUALITY) {
            UserDefaults.standard.setValue(!buttonOn, forKey: "downloadQuality")
            self.delegate?.downloadQuality(tag: sender.tag)
        }
        
        buttonOn = !buttonOn
    }
    
    func setNotificationStatus(){
        if  notificationOn == 1{
            buttonOn = true
        }
        else{
            buttonOn = false
        }
    }
}












//
//class PhoenixSettingAndPrerenceTableViewCell: UITableViewCell {
//    @IBOutlet weak var titleLabel: UILabel!
//    @IBOutlet weak var descriptionLabel: UILabel!
//    @IBOutlet weak var btnSwitc: UISwitch!
//    @IBOutlet weak var btnExpend: UIButton!
//
//    var globalNotificationStatus  = false
//    var notificationOn : Int  = 0
//    var changeNotificationCallBack : ((Int)->())?
//    weak var delegate: DownloadQuality?
//    var expandAction: (() -> ())?  // Callback for expansion
//    var isExpanded: Bool = false { // Track expanded state
//        didSet {
//            // Update UI for expanded/collapsed state
//            descriptionLabel.numberOfLines = isExpanded ? 0 : 1  // Allow multiline when expanded
//            btnExpend.isHidden = false
//        }
//    }
//
//    var buttonOn :Bool =  true {
//        didSet{
//            if buttonOn{
//                self.btnSwitc.setOn(true, animated: true)
//            }
//            else{
//                self.btnSwitc.setOn(false, animated: true)
//            }
//        }
//    }
//
//    var title : String! {
//        didSet {
//            if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.AUTO_PLAY){
//                    self.buttonOn = UserDefaults.standard.value(forKey: "autoPlayEnabled") as? Bool ?? true
//                self.btnExpend.isHidden = true
//                self.btnSwitc.isHidden = false
//            }
//            else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS){
//                self.setNotificationStatus()
//                self.btnExpend.isHidden = true
//                self.btnSwitc.isHidden = false
//            }
//            else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS_ARE_DISABLED){
//               // self.setNotificationStatus()
//                self.btnExpend.isHidden = false
//                self.btnSwitc.isHidden = true
//            }
//
//            self.titleLabel.setLabelDefaultProperty(text: self.title ?? "",font: UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .left)
//        }
//    }
//
//    var subtitle : String!{
//        didSet{
//            descriptionLabel.setLabelDefaultProperty(text: self.subtitle ?? "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
//        }
//    }
//
//    override func awakeFromNib() {
//        super.awakeFromNib()
//        self.btnExpend.tintColor = UIColor.textColor()
//        btnSwitc.onTintColor =  UIColor.buttonColor()
//
//        // Handle expand/collapse button tap
//        btnExpend.addTarget(self, action: #selector(expandButtonTapped), for: .touchUpInside)
//    }
//
//    @objc func expandButtonTapped() {
//        expandAction?()
//    }
//
//    @IBAction func btnSwitchTapped(_ sender: Any) {
//        if self.title ==  LanguageTranslation.shared.getLangString(key: LanguageKey.AUTO_PLAY) {
//            if buttonOn {
//                UserDefaults.standard.setValue(false, forKey: "autoPlayEnabled")
//            }
//            else{
//                UserDefaults.standard.setValue(true, forKey: "autoPlayEnabled")
//            }
//        }
//        else if self.title ==  LanguageTranslation.shared.getLangString(key: LanguageKey.NOTIFICATIONS) {
//            if globalNotificationStatus && notificationOn == 1 {
//                self.changeNotificationCallBack?(0)
//            }
//            else  if globalNotificationStatus && notificationOn == 0  {
//                self.changeNotificationCallBack?(1)
//            }
//        }
//        else if self.title == LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD_QUALITY) {
//            print("$$$ bulk quality")
//            self.delegate?.downloadQuality(isOn: true)
//        }
//
//        buttonOn = !buttonOn
//    }
//
//    func setNotificationStatus(){
//        if  notificationOn == 1{
//            buttonOn = true
//        }
//        else{
//           buttonOn = false
//        }
//    }
//}
