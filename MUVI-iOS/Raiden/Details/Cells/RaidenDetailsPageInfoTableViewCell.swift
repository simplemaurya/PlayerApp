//
//  RaidenDetailsPageInfoTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 03/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenDetailsPageInfoTableViewCell: UITableViewCell {
    
    @IBOutlet weak var contentName: UILabel!
    @IBOutlet weak var watchTrailerBtn: UIButton!
    @IBOutlet weak var contentDuration: UILabel!
    @IBOutlet weak var btnStack: UIStackView!
    @IBOutlet weak var favBtn: UIButton!
    @IBOutlet weak var plusBtn: UIButton!
    @IBOutlet weak var downloadBtn: MuviDownloadButton!
    @IBOutlet weak var shareBtn: UIButton!
    @IBOutlet weak var contentDesc: ExpandableLabel!
    @IBOutlet weak var contentDescView: UIView!
    @IBOutlet weak var contentDescBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var maturityRatingBTN: UIButton!
    
    
    @IBOutlet weak var watchTrailerView: UIView!
    @IBOutlet weak var mainButtonStackView: UIStackView!
    
    @IBOutlet weak var btnResume: UIButton!
    @IBOutlet weak var btnStartOver: UIButton!
    @IBOutlet weak var stackStartOver: UIStackView!
    
    @IBOutlet weak var stackLiveView: UIStackView!
    @IBOutlet weak var liveIcon: UIButton!
    @IBOutlet weak var startDateTime: UILabel!
    @IBOutlet weak var endDateTime: UILabel!
    
    @IBOutlet weak var customButtonView: UIStackView!

    @IBOutlet weak var joinMeetingButton: UIButton!

    @IBOutlet weak var watchLiveButton: UIButton!

    @IBOutlet weak var remindMeButton: UIButton!
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.appbackgroundColor()
        self.contentName.setLabelDefaultProperty(text:"The Walking Dead",font: UIFont.lblBold().withSize(20),textColor: UIColor.textColor(),textAlignment: .left)
        self.contentName.numberOfLines = 2
        self.contentDesc.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        self.contentDuration.setLabelDefaultProperty(text: "2h 23min",font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .right)
       startDateTime.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
       endDateTime.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        self.watchTrailerBtn.backgroundColor = UIColor.textColor().withAlphaComponent(0.2)
        self.watchTrailerBtn.tintColor = UIColor.textColor()
        self.watchTrailerBtn.layer.cornerRadius = self.watchTrailerBtn.frame.height / 2
        self.watchTrailerBtn.layer.masksToBounds = true
        self.watchTrailerBtn.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.WATCH_TRAILER), for: .normal)
        self.watchTrailerBtn.setTitleColor(UIColor.textColor(), for: .normal)
        self.watchTrailerBtn.titleLabel?.font = UIFont.lblNormal().withSize(12)
        self.watchTrailerView.backgroundColor = UIColor.clear
        self.maturityRatingBTN.tintColor = UIColor.textColor()
        self.maturityRatingBTN.layer.masksToBounds = true
        self.maturityRatingBTN.setTitleColor(UIColor.textColor(), for: .normal)
        self.maturityRatingBTN.titleLabel?.font = UIFont.lblNormal().withSize(12)
        self.maturityRatingBTN.backgroundColor = UIColor.textColor().withAlphaComponent(0.2)
        self.maturityRatingBTN.layer.cornerRadius = self.maturityRatingBTN.frame.height / 2
        
        //Start Over
        btnStartOver.setButtonDefaultProperty(title:"   "+LanguageTranslation.shared.getLangString(key: LanguageKey.START_OVER), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor:  UIColor.textColor().withAlphaComponent(0.2),cornerRadius: 8)
        btnStartOver.setImage(UIImage(named: "startOver")?.withRenderingMode(.alwaysTemplate), for: .normal)
        btnStartOver.tintColor = UIColor.textColor()
        
        //Resume Watch
        btnResume.setImage(UIImage(named: "resumeIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
        btnResume.setButtonDefaultProperty(title:"   "+LanguageTranslation.shared.getLangString(key: LanguageKey.RESUME), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor: UIColor.buttonColor(),cornerRadius: 8)
        btnResume.tintColor = .textColor()
        
       liveIcon.setButtonDefaultProperty(title:"Live", font: UIFont.headerlable().withSize(14),textColor:UIColor.white,backgroundColor: UIColor.gray,cornerRadius: 5)
      
        //Join Meeting
        joinMeetingButton.setImage(UIImage(named: "meeting")?.withRenderingMode(.alwaysTemplate), for: .normal)
        joinMeetingButton.setButtonDefaultProperty(title:"  "+LanguageTranslation.shared.getLangString(key: LanguageKey.JOIN_MEETING), font: UIFont.headerlable(),textColor:UIColor.textColor(),backgroundColor: UIColor.buttonColor(),cornerRadius: 8)
        joinMeetingButton.tintColor = .textColor()
        
        //Watch Live
        watchLiveButton.setImage(UIImage(named: "livePlayIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
        watchLiveButton.setButtonDefaultProperty(title:"  "+LanguageTranslation.shared.getLangString(key: LanguageKey.WATCH_LIVE), font: UIFont.headerlable(),textColor:UIColor.textColor(),backgroundColor: UIColor.buttonColor(),cornerRadius: 8)
        watchLiveButton.tintColor = .textColor()
        
        //Remind Me
        remindMeButton.setImage(UIImage(named: "reminder_off")?.withRenderingMode(.alwaysTemplate), for: .normal)
        remindMeButton.setButtonDefaultProperty(title:"  "+LanguageTranslation.shared.getLangString(key: LanguageKey.REMIND_ME), font: UIFont.headerlable(),textColor:UIColor.textColor(),backgroundColor: UIColor.placeHolderColor(),cornerRadius: 8)
        remindMeButton.setTitle("  "+LanguageTranslation.shared.getLangString(key: LanguageKey.REMINDER_SET), for: .disabled)
        remindMeButton.setImage(UIImage(named: "reminder_on")?.withRenderingMode(.alwaysTemplate), for: .disabled)
        remindMeButton.tintColor = .textColor()
      
        //Button Property4
        self.favBtn.tintColor = UIColor.textColor()
        self.plusBtn.tintColor = UIColor.textColor()
        self.shareBtn.tintColor = UIColor.textColor()
        
        if MuviTemplate.shared.activeTemplate == .Raiden {
            self.downloadBtn.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.downloadBtn.bounds.width), height: (self.downloadBtn.bounds.height))
        }
    }
    override func prepareForReuse() {
        super.prepareForReuse()
    }
}
