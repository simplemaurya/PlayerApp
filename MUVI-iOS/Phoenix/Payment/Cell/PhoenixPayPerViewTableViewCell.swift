//
//  PhoenixPayPerViewTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 13/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation

protocol PayPerViewDelegate: AnyObject {
    func planNameButtonClicked()
    func seasonNameButton()
    func episodeNameButton()
}

class PhoenixPayPerViewTableViewCell: UITableViewCell {

    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var contentNameLabel: UILabel!
    @IBOutlet weak var contentSeasonLabel: UILabel!
    @IBOutlet weak var level0Label: UILabel!
    @IBOutlet weak var level0CheckBtn: UIButton!
    @IBOutlet weak var level1Label: UILabel!
    @IBOutlet weak var level1CheckBtn: UIButton!
    @IBOutlet weak var level2Label: UILabel!
    @IBOutlet weak var level2CheckBtn: UIButton!
    @IBOutlet weak var entireShow2Label: UILabel!
    @IBOutlet weak var entireShow2CheckBtn: UIButton!
    @IBOutlet weak var dropDownButton: UIButton!
    @IBOutlet weak var planNameViewHeight: NSLayoutConstraint!
    @IBOutlet weak var contentnameStackView: UIStackView!
    @IBOutlet weak var ppvDropDownBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var ppvDropTopBottomConstraint: NSLayoutConstraint!
    
    //Plan
    @IBOutlet weak var planNameView: UIView!
    @IBOutlet weak var planNameLabel: UILabel!
    @IBOutlet weak var planNameButton: UIButton!
    
    //Season
    @IBOutlet weak var seasonNameView: UIView!
    @IBOutlet weak var seasonNameButton: UIButton!
    @IBOutlet weak var seasonNameLabel: UILabel!
    
    //Episode
    @IBOutlet weak var episodeNameView: UIView!
    @IBOutlet weak var episodeNameLabel: UILabel!
    @IBOutlet weak var episodeNameButton: UIButton!
    
    @IBOutlet weak var level0StackView: UIStackView!
    @IBOutlet weak var level1StackView: UIStackView!
    @IBOutlet weak var level2StackView: UIStackView!
    
    @IBOutlet weak var showPriceLabel: UILabel!
    @IBOutlet weak var seasonPriceLabel: UILabel!
    @IBOutlet weak var episodePriceLabel: UILabel!
    
    weak var payPerViewDelegate: PayPerViewDelegate?
    
    
    // Images
    /*
    let checkedImage = UIImage(named: "IconPlanSelected")! as UIImage
    let uncheckedImage = UIImage(named: "IconPlanNotSelect")! as UIImage
    */
    
    let checkedImage = UIImage.fontAwesomeIcon(name: .dotCircleO, textColor: UIColor.buttonColor(), size: CGSize(width: 25, height: 25))//UIImage(named: "IconPlanSelected")! as UIImage
    let uncheckedImage = UIImage.fontAwesomeIcon(name: .circleO, textColor: UIColor.buttonColor(), size: CGSize(width: 25, height: 25))//UIImage(named: "IconPlanNotSelect")! as UIImage
    
    //Plan Names
    var planName : String! {
        didSet {
            self.setUpButtonView(view: self.planNameView, label: self.planNameLabel, button: self.planNameButton, planType: planName)
        }
    }
    
    //SeasonName
    var seasonName : String! {
        didSet {
            self.setUpButtonView(view: self.seasonNameView, label: self.seasonNameLabel, button: self.seasonNameButton, planType: seasonName)
        }
    }
    
    var episodeName : String! {
        didSet {
            self.setUpButtonView(view: self.episodeNameView, label: episodeNameLabel, button: episodeNameButton, planType: episodeName)
        }
    }
    
    var isCheckLevel0: Bool = false {
        didSet {
            //Entire Show
            self.level0Label.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.SHOW), font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor())
            self.showPriceLabel.setLabelDefaultProperty(text: "", font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor(), textAlignment: .right)
            if isCheckLevel0 == true {
                self.level0CheckBtn.setImage(checkedImage, for: UIControl.State.normal)
            } else {
                self.level0CheckBtn.setImage(uncheckedImage, for: UIControl.State.normal)
            }
        }
    }

    var isCheckLevel1 : Bool = false {
        didSet {
            //Season
            self.level1Label.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.SEASON), font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor())
            self.seasonPriceLabel.setLabelDefaultProperty(text: "", font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor(), textAlignment: .right)
            if isCheckLevel1 == true {
                self.level1CheckBtn.setImage(checkedImage, for: UIControl.State.normal)
            } else {
                self.level1CheckBtn.setImage(uncheckedImage, for: UIControl.State.normal)
            }
        }
    }
    
    var isChecklevel2 : Bool = false {
        didSet {
            //Episode
            self.level2Label.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.EPISODE), font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor())
            self.episodePriceLabel.setLabelDefaultProperty(text: "", font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor(), textAlignment: .right)
            if isChecklevel2 == true {
                self.level2CheckBtn.setImage(checkedImage, for: UIControl.State.normal)
            } else {
                self.level2CheckBtn.setImage(uncheckedImage, for: UIControl.State.normal)
            }
        }
    }
    
 
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Initialization code
        self.contentSeasonLabel.isHidden = true
        self.seasonNameView.isHidden = true
        self.episodeNameView.isHidden = true
        self.entireShow2Label.isHidden = true
        self.entireShow2CheckBtn.isHidden = true
        self.dropDownButton.setImage(UIImage(named: "IconDownPlan")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.dropDownButton.backgroundColor = UIColor.placeHolderColor()
        self.dropDownButton.tintColor = UIColor.buttonColor()
        //IconDownPlan
        
        //let image = UIImage(named: "Swift")?.withRenderingMode(.alwaysTemplate)
        setUpLabels()
    }
    
    
    @IBAction func planNameClickedAction(_ sender: Any) {
        self.payPerViewDelegate?.planNameButtonClicked()
    }
    
    @IBAction func episodeNameClickedAction(_ sender: Any) {
        self.payPerViewDelegate?.episodeNameButton()
    }
    
    @IBAction func seasonNameClickedAction(_ sender: Any) {
        self.payPerViewDelegate?.seasonNameButton()
    }
    
    func setUpLabels(){
        self.contentNameLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_OF_THE_CONTENT), font: UIFont.lblBold().withSize(16), textColor: UIColor.textColor())
        self.contentNameLabel.numberOfLines = 3
        self.contentSeasonLabel.setLabelDefaultProperty(text: "", font: UIFont.lblNormal().withSize(12), textColor: UIColor.descriptionTextColor())
    }
    
    
    func setUpButtonView(view: UIView, label: UILabel, button: UIButton, planType: String){
        view.backgroundColor = UIColor.placeHolderColor()
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        
        label.setLabelDefaultProperty(text: planType, font: UIFont.lblNormal().withSize(16), textColor: UIColor.descriptionTextColor())
        button.tintColor = UIColor.descriptionTextColor()
    }
}
