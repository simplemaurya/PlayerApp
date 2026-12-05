//
//  PhoenixDetailsPageInfoCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 21/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit

class PhoenixDetailsPageInfoCell: UITableViewCell {
    
    @IBOutlet weak var view: UIView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var lblTitle: UILabel!
    
    @IBOutlet weak var stackReleaseRatingGernerStackView: UIStackView!
    @IBOutlet weak var trailerButton: UIButton!
    @IBOutlet weak var stackReleaseRating: UIStackView!
    @IBOutlet weak var stackRelease: UIStackView!
    @IBOutlet weak var lblDirectedBy: UILabel!
    @IBOutlet weak var lblDirectorName: UILabel!
    @IBOutlet weak var lblReleaseYear: UILabel!
    @IBOutlet weak var btnRating: UIButton!
    @IBOutlet weak var stackTypeRating: UIStackView!
    @IBOutlet weak var stackRating: UIStackView!
    @IBOutlet weak var stackStartOver: UIStackView!
    @IBOutlet weak var btnAddRating: UIButton!
    @IBOutlet weak var btnType: UIButton!
    
    //Description
    @IBOutlet weak var lblDescription: ExpandableLabel!
    @IBOutlet weak var lblDescView: UIView!
    @IBOutlet weak var lblDescBottomConstraint: NSLayoutConstraint!
    
    //Fav, Share, Download and Add To List Buttons
    @IBOutlet weak var contentActionButtonsView: UIView!
    @IBOutlet weak var viewFavourite: UIView!
    @IBOutlet weak var lblFavourite: UILabel!
    @IBOutlet weak var btnFevourite: UIButton!
    @IBOutlet weak var viewShare: UIView!
    @IBOutlet weak var lblShare: UILabel!
    @IBOutlet weak var btnShare: UIButton!
    @IBOutlet weak var viewDownload: UIView!
    @IBOutlet weak var lblDownload: UILabel!
    @IBOutlet weak var btnDownload: MuviDownloadButton!
    @IBOutlet weak var viewAddToList: UIView!
    @IBOutlet weak var lblAddToList: UILabel!
    @IBOutlet weak var btnAddToList: UIButton!
    @IBOutlet weak var StackFavShareDownload: UIStackView!
    @IBOutlet weak var btnMaturityRating: UIButton!
    @IBOutlet var contentGenreHeight: NSLayoutConstraint!
    
    @IBOutlet weak var btnResume: UIButton!
    @IBOutlet weak var btnStartOver: UIButton!
    
    @IBOutlet weak var lblGenre: UILabel!
    
    @IBOutlet weak var stackLiveView: UIStackView!
  
    @IBOutlet weak var liveIcon: UIButton!
  
    @IBOutlet weak var startDateTime: UILabel!
  
    @IBOutlet weak var endDateTime: UILabel!
  
  //AMBIENCE
    @IBOutlet weak var viewAmbience: UIView!
    @IBOutlet weak var btnAmbience: UIButton!
    @IBOutlet weak var lblAmbience: UILabel!
    
    @IBOutlet weak var customButtonView: UIStackView!
  
    @IBOutlet weak var joinMeetingButton: UIButton!
  
    @IBOutlet weak var watchLiveButton: UIButton!
  
    @IBOutlet weak var remindMeButton: UIButton!
  
  var ambienceDelegate : PhoenixAmbienceMenuClickDelegate!
    
    var isShowAmbienceBtn : Bool = false {
        didSet {
            let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
            if targetName == "Chilling" && isShowAmbienceBtn{
                self.viewAmbience.isHidden = false
            }else if targetName == "Chilling" && isShowAmbienceBtn == false{
                self.viewAmbience.isHidden = true
            }else{
                self.viewAmbience.isHidden = true
            }
        }
    }
    
    
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        view.backgroundColor = UIColor.clear
        setupButton()
        setUpLabel()
        
        //MARK: CMS driven login & registration
        if  UserDefaults.standard.string(forKey: "require_registration") != "1" {
            btnRating.isHidden = true
            stackTypeRating.isHidden = true
            StackFavShareDownload.isHidden = true
            btnAddRating.isHidden = true
        }
     
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            self.btnDownload.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.btnDownload.bounds.width), height: (self.btnDownload.bounds.height))
        }
    }
    override func prepareForReuse() {
        super.prepareForReuse()
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    func setupButton(){
        
        self.viewAmbience.isHidden = true
        
        btnShare.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.textColor(),backgroundColor:UIColor.clear)
        btnFevourite.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.textColor(),backgroundColor:UIColor.clear)
        //        btnDownload.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear)
        btnAddToList.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
        btnRating.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel().withSize(12),textColor:UIColor.textColor(),backgroundColor:UIColor.placeHolderColor(),cornerRadius: btnRating.frame.size.height/2)
        
        btnAddRating.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel().withSize(12),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
        btnType.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel().withSize(12),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
        trailerButton.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.WATCH_TRAILER), font:UIFont.headerlable().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.textColor().withAlphaComponent(0.2),cornerRadius: trailerButton.frame.size.height/2)
        trailerButton.tintColor = .textColor()
        trailerButton.isHidden = true
        
        btnMaturityRating.contentEdgeInsets.left = 12
        btnMaturityRating.contentEdgeInsets.right = 10
        btnMaturityRating.titleLabel?.font = UIFont.headerlable().withSize(15)
        btnMaturityRating.layer.cornerRadius = btnMaturityRating.frame.size.height/2
        btnMaturityRating.backgroundColor = UIColor.textColor().withAlphaComponent(0.2)
        btnMaturityRating.setTitleColor(UIColor.textColor(), for: .normal)
        
        //Start Over
        btnStartOver.setButtonDefaultProperty(title:"   "+LanguageTranslation.shared.getLangString(key: LanguageKey.START_OVER), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor:  UIColor.textColor().withAlphaComponent(0.2),cornerRadius: 8)
        btnStartOver.setImage(UIImage(named: "startOver")?.withRenderingMode(.alwaysTemplate), for: .normal)
        btnStartOver.tintColor = UIColor.textColor()
        
        //Resume Watch
        btnResume.setImage(UIImage(named: "resumeIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
        btnResume.setButtonDefaultProperty(title:"   "+LanguageTranslation.shared.getLangString(key: LanguageKey.RESUME), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor: UIColor.buttonColor(),cornerRadius: 8)
        btnResume.tintColor = .textColor()
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Samuh Bhutan" && targetName == "Red Eye Valley" && targetName == "Sigma" {
            self.btnDownload.isHidden = true
            self.lblDownload.isHidden = true
        }
        
        btnAmbience.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear)
        btnAmbience.tintColor = UIColor.white
        lblAmbience.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.AMBIENCE),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        
        let shareImage = UIImage(named: "phoenixshare")
        let maskedShareImage = applyColorMask(to: shareImage!, color: UIColor.textColor())
        self.btnShare.setImage(maskedShareImage, for: .normal)
      
      liveIcon.setButtonDefaultProperty(title:"Live", font: UIFont.headerlable().withSize(14),textColor:UIColor.white,backgroundColor: UIColor.gray,cornerRadius: 5)
      
      //Join Meeting
      joinMeetingButton.setImage(UIImage(named: "meeting")?.withRenderingMode(.alwaysTemplate), for: .normal)
      joinMeetingButton.setButtonDefaultProperty(title:"  "+LanguageTranslation.shared.getLangString(key: LanguageKey.JOIN_MEETING), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor: UIColor.buttonColor(),cornerRadius: 8)
      joinMeetingButton.tintColor = .textColor()
      
      //Watch Live
      watchLiveButton.setImage(UIImage(named: "livePlayIcon")?.withRenderingMode(.alwaysTemplate), for: .normal)
      watchLiveButton.setButtonDefaultProperty(title:"  "+LanguageTranslation.shared.getLangString(key: LanguageKey.WATCH_LIVE), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor: UIColor.buttonColor(),cornerRadius: 8)
      watchLiveButton.tintColor = .textColor()
      
      //Remind Me
      remindMeButton.setImage(UIImage(named: "reminder_off")?.withRenderingMode(.alwaysTemplate), for: .normal)
      remindMeButton.setButtonDefaultProperty(title:"  "+LanguageTranslation.shared.getLangString(key: LanguageKey.REMIND_ME), font: UIFont.headerlable().withSize(18),textColor:UIColor.textColor(),backgroundColor: UIColor.placeHolderColor(),cornerRadius: 8)
      remindMeButton.setTitle("  "+LanguageTranslation.shared.getLangString(key: LanguageKey.REMINDER_SET), for: .disabled)
      remindMeButton.setImage(UIImage(named: "reminder_on")?.withRenderingMode(.alwaysTemplate), for: .disabled)
      remindMeButton.tintColor = .textColor()
    }
    
    func setUpLabel(){
        lblTitle.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.TITLE),font: UIFont.headerlable().withSize(20),textColor: UIColor.textColor(),textAlignment: .left)
        lblTitle.numberOfLines = 2
        lblDirectedBy.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.DIRECTED_BY),font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        
        lblDirectorName.setLabelDefaultProperty(text: "Johan Renck, Mark... ",font: UIFont.normalText().withSize(13),textColor: UIColor.buttonColor(),textAlignment: .left)
        lblReleaseYear.setLabelDefaultProperty(text: "2000",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        lblDescription.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        lblFavourite.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.FAVOURITE),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblShare.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblDownload.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblAddToList.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_LIST),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblGenre.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        startDateTime.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        endDateTime.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
    }
    
    
    @IBAction func btnActionAmbience(_ sender: UIButton) {
        
        if self.ambienceDelegate != nil {
            self.ambienceDelegate.ambienceMenuClicked()
        }
        
    }
    
    
}



protocol PhoenixAmbienceMenuClickDelegate : AnyObject{
    
    func ambienceMenuClicked()
    
}
