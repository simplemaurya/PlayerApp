//
//  RaidenNotificationsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 08/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class RaidenNotificationsTableViewCell: UITableViewCell {

    @IBOutlet var notificationImgView: UIView!
    @IBOutlet var notificationImg: UIImageView!
    @IBOutlet var titleLbl: UILabel!
    @IBOutlet var descriptionLbl: UILabel!
    @IBOutlet var dateTimeLbl: UILabel!
    @IBOutlet var status: UIButton!
    @IBOutlet var delete: UIButton!
    
    var setImage: String = "" {
        didSet {
            if setImage.isEmpty {
                self.notificationImgView.isHidden = true
            }
            else {
                self.notificationImgView.isHidden = false
            }
        }
    }
    
    var setDateTime: String = "" {
        didSet {
            if !setDateTime.isEmpty {
                self.dateTimeLbl.isHidden = false
                self.setDate(setDateTime)
                return
            }
            
            dateTimeLbl.isHidden = true
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.setUI()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func setUI() {
        self.titleLbl.setLabelDefaultProperty(text: "Apple TV",
                                              font: UIFont.lblBold().withSize(14),
                                              textColor: UIColor.textColor(),
                                              textAlignment: .left)
        self.descriptionLbl.setLabelDefaultProperty(text: "Your FireTV App is published on the App store.",
                                              font: UIFont.lblNormal().withSize(13),
                                              textColor: UIColor.descriptionTextColor(),
                                              textAlignment: .left)
        self.dateTimeLbl.setLabelDefaultProperty(text: "A minute ago",
                                              font: UIFont.lblNormal().withSize(12),
                                              textColor: UIColor.descriptionTextColor().withAlphaComponent(0.7),
                                              textAlignment: .left)
        self.status.setButtonDefaultProperty(title: "New",
                                             font:  UIFont.lblBold().withSize(9),
                                             textColor: UIColor.buttonColor(),
                                             backgroundColor:   UIColor.textColor(),
                                             cornerRadius: self.status.frame.height/2)
        
        self.delete.setImage(UIImage(named: "delete_icon"), for: .normal)
        self.delete.tintColor = .descriptionTextColor()
       
        self.notificationImg.layer.cornerRadius = 10.0
        self.notificationImg.contentMode = .scaleAspectFill
    }
    
    func setDate(_ date: String) {
        let timeFormatter = TimeFormat.shared
        let convertdateFromAPI:String = timeFormatter.utcToLocal(dateStr: date) ?? ""
        let dateFromAPI:String = timeFormatter.getDate(convertdateFromAPI)
        let convertCurrentDate:String = timeFormatter.getCurrentDate()
        let currentDate:String = timeFormatter.getDate(convertCurrentDate)
        let timeDiff = timeFormatter.diffBtwTime(timefromapi: date) ?? 100.0
        
        if timeDiff <= 120.0 {
            self.dateTimeLbl.text = LanguageTranslation.shared.getLangString(key: LanguageKey.A_MINUTE_AGO)
        }
        else if dateFromAPI == currentDate {
            self.dateTimeLbl.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.TODAY)), \(timeFormatter.updateTimeFormat(date))"
        }
        else if timeFormatter.isYesterday(dateStr: date) {
            self.dateTimeLbl.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.YESTERDAY)), \(timeFormatter.updateTimeFormat(date))"
        }
        else if !convertdateFromAPI.isEmpty {
            self.dateTimeLbl.text = convertdateFromAPI
        }
        else {
            self.dateTimeLbl.text = ""
        }
    }
    
}
