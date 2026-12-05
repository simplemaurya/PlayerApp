//
//  MinisVideoTrimTableViewCell.swift
//  Sapphire
//
//  Created by Anshuman Das on 18/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation

class MinisVideoTrimTableViewCell: UITableViewCell {

    @IBOutlet var playerView: UIView!
    @IBOutlet var playerPoster: UIImageView!
    @IBOutlet var playBtnIcon: UIView!
    @IBOutlet var playBtn: UIButton!
    @IBOutlet var startEndView: UIView!
    @IBOutlet var startEndLbl: UILabel!
    @IBOutlet var durationLbl: UILabel!
    @IBOutlet var durationView: UIView!
    @IBOutlet var nextBtn: UIButton!
    @IBOutlet var startEndPlayImg: UIImageView!
    @IBOutlet var rangeSlider: ABVideoRangeSlider!
    @IBOutlet var playTrimmedVideo: UIButton!
    @IBOutlet var videoDurationView: UIView!
    @IBOutlet var rangeSliderView: UIView!
    @IBOutlet var nextBtnView: UIView!
    @IBOutlet var playerTrailing: NSLayoutConstraint!
    @IBOutlet var playerLeading: NSLayoutConstraint!
    @IBOutlet var playerBottomConstraint: NSLayoutConstraint!
    
    var player = AVPlayer()
    var playerLayer = AVPlayerLayer()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpUI()
    }
    
    func setUpUI() {
        self.contentView.backgroundColor = UIColor.appbackgroundColor()
        self.playerView.layer.cornerRadius = 6.0
        self.playerPoster.layer.cornerRadius = 6.0
        
        self.playBtn.layer.masksToBounds = true
        self.playBtn.tintColor = UIColor.textColor()
        self.playBtnIcon.layer.cornerRadius = self.playBtnIcon.frame.height/2
        self.playBtnIcon.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        self.startEndView.layer.cornerRadius = self.startEndView.frame.height/2
        self.startEndPlayImg.tintColor = UIColor.textColor()
        self.startEndLbl.setLabelDefaultProperty(text:"00:00 - 00:00",font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .right)
        self.startEndView.backgroundColor = UIColor.black
        self.durationView.backgroundColor = UIColor.black
        
        self.durationView.layer.cornerRadius = self.startEndView.frame.height/2
        self.durationLbl.setLabelDefaultProperty(text:"00:00",font: UIFont.lblBold().withSize(12),textColor: UIColor.textColor(),textAlignment: .center)
        
        self.nextBtn.tintColor = UIColor.textColor()
        self.nextBtn.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.NEXT), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor(),cornerRadius: self.nextBtn.frame.height/2)
        
        self.playerView.isUserInteractionEnabled = false
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func playBtnIsHidden(_ isHidden: Bool) {
        self.playBtn.isHidden = isHidden
        self.playBtnIcon.isHidden = isHidden
        self.playerView.isUserInteractionEnabled = isHidden
    }
}
