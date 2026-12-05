//
//  MyUploadsTableViewCell.swift
//  Sapphire
//
//  Created by Anshuman Das on 12/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class MyUploadsTableViewCell: UITableViewCell {

    @IBOutlet var gradientImageView: UIImageView!
    
    @IBOutlet var miniPosterImg: UIImageView!
    @IBOutlet var likeCountLbl: UILabel!
    @IBOutlet var titleLbl: UILabel!
    @IBOutlet var editBtn: UIButton!
    @IBOutlet var shareBtn: UIButton!
    @IBOutlet var removeBtn: UIButton!
    @IBOutlet var statusBtn: UIButton!
    @IBOutlet var cellView: UIView!
    @IBOutlet var miniPosterWidth: NSLayoutConstraint!
    @IBOutlet var editImg: UIImageView!
    @IBOutlet var shareImg: UIImageView!
    @IBOutlet var removeImg: UIImageView!
    @IBOutlet var statusImg: UIImageView!
    @IBOutlet var editLbl: UILabel!
    @IBOutlet var shareLbl: UILabel!
    @IBOutlet var removeLbl: UILabel!
    @IBOutlet var statusLbl: UILabel!
    @IBOutlet var editView: UIView!
    @IBOutlet var shareView: UIView!
    @IBOutlet var removeView: UIView!
    @IBOutlet var statusView: UIView!
    @IBOutlet var playBtnView: UIView!
    @IBOutlet var playBtnImg: UIImageView!
    @IBOutlet var tryagainLbl: UILabel!
    @IBOutlet var playBtn: UIButton!
    @IBOutlet var playView: UIStackView!
    @IBOutlet var circularProgress: CircularProgressView!
    @IBOutlet var progressTxt: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    func setUpUI() {
        self.circularProgress.trackClr = UIColor.clear
        self.circularProgress.progressClr = UIColor.buttonColor()
        
        self.cellView.backgroundColor = UIColor.placeHolderColor()
        self.cellView.layer.cornerRadius = 6.0
        self.miniPosterImg.superview?.layer.cornerRadius = 6.0
        self.miniPosterImg.superview?.layer.masksToBounds = true

        self.likeCountLbl.setLabelDefaultProperty(text: "1.8K",font: UIFont.normalText().withSize(12.0), textColor: UIColor.textColor(), backgroundColor: UIColor.clear)
        self.titleLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.TITLE),font: UIFont.lblBold().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.editLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT),font: UIFont.normalText().withSize(12),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .left)
        self.shareLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.SHARE),font: UIFont.normalText().withSize(12),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .left)
        self.shareView.isHidden = true
        self.removeLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.REMOVE),font: UIFont.normalText().withSize(12),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .left)
        self.statusLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.PENDING),font: UIFont.normalText().withSize(12),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .left)
        self.playBtnView.layer.cornerRadius = self.playBtnView.frame.height/2
        self.tryagainLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.TRY_AGAIN),font: UIFont.lblBold().withSize(9),textColor: UIColor.white,textAlignment: .center)
        self.progressTxt.setLabelDefaultProperty(text:"100%",font: UIFont.lblBold().withSize(9),textColor: UIColor.black,textAlignment: .center)
        
        self.playView.isHidden = true
        self.playBtnView.isHidden = true
        self.progressTxt.isHidden = true
        self.tryagainLbl.isHidden = true
        self.circularProgress.isHidden = true
        
        self.editImg.image = UIImage(named: "minis_edit")?.withRenderingMode(.alwaysTemplate)
        self.shareImg.image = UIImage(named: "minis_share")?.withRenderingMode(.alwaysTemplate)
        self.removeImg.image = UIImage(named: "minis_remove")?.withRenderingMode(.alwaysTemplate)
        self.statusImg.image = UIImage(named: "minis_status_pending")?.withRenderingMode(.alwaysTemplate)
        
        self.editImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
        self.shareImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
        self.removeImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
        self.statusImg.tintColor = UIColor.textColor().withAlphaComponent(0.8)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func hidePlayBtn() {
        self.playView.isHidden = true
        self.playBtnView.isHidden = true
        self.progressTxt.isHidden = true
        self.tryagainLbl.isHidden = true
        self.circularProgress.isHidden = true
    }
    
    func play() {
        self.playView.isHidden = false
        self.playBtnImg.isHidden = false
        self.playBtnImg.image = UIImage(named: "minis_play")
        self.playBtnView.isHidden = false
        self.playBtnView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.progressTxt.isHidden = true
        self.tryagainLbl.isHidden = true
        self.circularProgress.isHidden = true
    }
    
    func check() {
        self.playView.isHidden = false
        self.playBtnView.isHidden = false
        self.playBtnImg.isHidden = false
        self.playBtnImg.image = UIImage(named: "minis_check")
        self.playBtnView.backgroundColor = .buttonColor()
        self.tryagainLbl.isHidden = true
        self.progressTxt.isHidden = true
        self.circularProgress.isHidden = true
    }
    
    func progress() {
        self.playView.isHidden = false
        self.playBtnView.isHidden = false
        self.playBtnView.backgroundColor = UIColor.white
        self.playBtnImg.isHidden = true
        self.tryagainLbl.isHidden = true
        self.progressTxt.isHidden = false
        self.circularProgress.isHidden = false
    }
    
    func tryagain() {
        self.playView.isHidden = false
        self.playBtnView.isHidden = false
        self.playBtnImg.isHidden = false
        self.playBtnImg.image = UIImage(named: "minis_tryagain")
        self.playBtnView.backgroundColor = .red
        self.tryagainLbl.isHidden = false
        self.progressTxt.isHidden = true
        self.circularProgress.isHidden = true
    }
}
