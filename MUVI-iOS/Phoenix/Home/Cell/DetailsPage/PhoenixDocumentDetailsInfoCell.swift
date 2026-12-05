//
//  PhoenixDetailsPageInfoCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 21/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit

class PhoenixDocumentDetailsInfoCell: UITableViewCell {
    
    @IBOutlet weak var view: UIView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var lblTitle: UILabel!
    
    @IBOutlet weak var stackRatingMaturityRatingView: UIStackView!
    @IBOutlet weak var stackRating: UIStackView!
    @IBOutlet weak var btnRating: UIButton!
    @IBOutlet weak var stackMaturityRating: UIStackView!
    @IBOutlet weak var btnAddRating: UIButton!
  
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
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        view.backgroundColor = UIColor.clear
        setupButton()
        setUpLabel()
        
        //MARK: CMS driven login & registration
        if  UserDefaults.standard.string(forKey: "require_registration") != "1" {
            btnRating.isHidden = true
            StackFavShareDownload.isHidden = true
            btnAddRating.isHidden = true
        }
     //   btnMaturityRating.isHidden = !appD.isMaturityRatingEnabled
    }
    override func prepareForReuse() {
        super.prepareForReuse()
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    func setupButton(){
                
        btnShare.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear)
        btnFevourite.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear)
        //        btnDownload.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.buttonColor(),backgroundColor:UIColor.clear)
        btnAddToList.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel(),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
        btnRating.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel().withSize(12),textColor:UIColor.textColor(),backgroundColor:UIColor.placeHolderColor(),cornerRadius: btnRating.frame.size.height/2)
        
        btnAddRating.setButtonDefaultProperty(title:"", font:UIFont.btnTitleLabel().withSize(12),textColor:UIColor.descriptionTextColor(),backgroundColor:UIColor.clear)
      
        btnMaturityRating.contentEdgeInsets.left = 12
        btnMaturityRating.contentEdgeInsets.right = 10
        btnMaturityRating.titleLabel?.font = UIFont.headerlable().withSize(15)
        btnMaturityRating.layer.cornerRadius = btnMaturityRating.frame.size.height/2
        btnMaturityRating.backgroundColor = UIColor.textColor().withAlphaComponent(0.2)
        btnMaturityRating.setTitleColor(UIColor.textColor(), for: .normal)
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Samuh Bhutan" && targetName == "Red Eye Valley" && targetName == "Sigma" {
            self.btnDownload.isHidden = true
            self.lblDownload.isHidden = true
        }
        
        
        let shareImage = UIImage(named: "phoenixshare")
        let maskedShareImage = applyColorMask(to: shareImage!, color: UIColor.textColor())
        self.btnShare.setImage(maskedShareImage, for: .normal)
    }
    
    func setUpLabel(){
        lblTitle.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.TITLE),font: UIFont.headerlable().withSize(20),textColor: UIColor.textColor(),textAlignment: .left)
        lblTitle.numberOfLines = 2
        
        lblDescription.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        lblFavourite.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.FAVOURITE),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblShare.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblDownload.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        lblAddToList.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_LIST),font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .center)
        
    }
    
    
}
