//
//  MinisPlayerTableViewCell.swift
//  Sapphire
//
//  Created by Anshuman Das on 12/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation

protocol HomeCellNavigationDelegate: class {
    // Navigate to Profile Page
    func navigateToProfilePage(uid: String, name: String)
}


protocol MinisPlayerDelegate {
    func updatelikeStatus(index: Int, likeStatus: String, likeCount: String)
    func updatedislikeStatus(index: Int, dislikeStatus: String, dislikeCount: String)
    func followStatus(index: Int, followStatus: String, followersCount: String)
}

class MinisPlayerTableViewCell: UITableViewCell {

    @IBOutlet var playerView: UIView!
    @IBOutlet var posterImg: UIImageView!
    @IBOutlet var gradientOverlay: UIImageView!
    @IBOutlet var likeBtn: UIButton!
    @IBOutlet var dislikeBtn: UIButton!
    @IBOutlet var shareBtn: UIButton!
    @IBOutlet var likeLbl: UILabel!
    @IBOutlet var dislikeLbl: UILabel!
    @IBOutlet var shareLbl: UILabel!
    @IBOutlet var profileView: UIView!
    @IBOutlet var nameLbl: UILabel!
    @IBOutlet var followersLbl: UILabel!
    @IBOutlet var followBtn: UIButton!
    @IBOutlet var descriptionLbl: UILabel!
    @IBOutlet var descriptionLblHeight: NSLayoutConstraint!
    @IBOutlet var profileViewTopConstraint: NSLayoutConstraint!
    @IBOutlet var leftStackView: UIStackView!
    @IBOutlet var followView: UIView!
    @IBOutlet var profileNameLbl: UILabel!
    
    @IBOutlet var playPauseView: UIView!
    
    @IBOutlet var playBtn: UIButton!
    var minisplayerDelegate: MinisPlayerDelegate?
    weak var delegate: HomeCellNavigationDelegate?
    
    //MARK: Player
//    var minisPlayer = AVPlayer()
//    var playerLayer = AVPlayerLayer()
    
    var descriptionExpanded = false
    var descriptionLblTxt = ""
    
    private(set) var isPlaying = false
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpUI()
        setUpBtnAction()
    }
    
//    override func layoutSubviews() {
//        super.layoutSubviews()
//        
//        self.playerLayer.frame = self.playerView.layer.bounds
//        self.contentView.layoutSubviews()
//    }
    
    func setUpUI() {
        self.likeLbl.setLabelDefaultProperty(text:"100K",font: UIFont.normalText().withSize(8),textColor: UIColor.textColor(),textAlignment: .center)
        self.dislikeLbl.setLabelDefaultProperty(text:"Dislike",font: UIFont.normalText().withSize(8),textColor: UIColor.textColor(),textAlignment: .center)
        self.shareLbl.setLabelDefaultProperty(text:"100K",font: UIFont.normalText().withSize(8),textColor: UIColor.textColor(),textAlignment: .center)
    
        self.likeBtn.setImage(UIImage(named: "minis_like_disable")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.dislikeBtn.setImage(UIImage(named: "minis_dislike_disable")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.shareBtn.setImage(UIImage(named: "minis_share 1")?.withRenderingMode(.alwaysTemplate), for: .normal)
        self.likeBtn.tintColor = UIColor.textColor()
        self.dislikeBtn.tintColor = UIColor.textColor()
        self.shareBtn.tintColor = UIColor.textColor()
        
        self.nameLbl.setLabelDefaultProperty(text:"Sid Lucky Shorts ",font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        self.followersLbl.setLabelDefaultProperty(text:"100K followers",font: UIFont.normalText().withSize(10),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .left)
        
        self.descriptionLbl.isUserInteractionEnabled = true
        self.descriptionLbl.setLabelDefaultProperty(text:"Description text",font: UIFont.normalText().withSize(12),textColor: UIColor.textColor(),textAlignment: .left)
        let tapDescription = UITapGestureRecognizer(target: self, action: #selector(self.descriptionTxtAction(_:)))
        self.descriptionLbl.addGestureRecognizer(tapDescription)
        
        self.followBtn.setButtonDefaultProperty(title:"Follow", font:UIFont.normalText().withSize(8),textColor:UIColor.black,backgroundColor:UIColor.textColor(),cornerRadius: self.followBtn.frame.height/2)
        
        self.gradientOverlay.tintColor = UIColor.appbackgroundColor()
        
        self.profileView.layer.cornerRadius = self.profileView.frame.height/2
        self.profileView.backgroundColor = UIColor(hex: "#A94D4D", alpha: 1.0)
        self.profileNameLbl.setLabelDefaultProperty(text:"A",font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .center)
        self.profileNameLbl.adjustsFontSizeToFitWidth = true
        self.playerView.backgroundColor = UIColor.appbackgroundColor()
        self.playPauseView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.playPauseView.layer.cornerRadius = self.playPauseView.frame.height/2
        self.playPauseView.isHidden = true
        
        //MARK: For R2
        self.followersLbl.isHidden = true
        self.leftStackView.isHidden = true
        self.followView.isHidden = true
    }
    
    func setUpBtnAction(){
        //MARK: For R2
        /*
        self.likeBtn.addTarget(self, action: #selector(likeBtnAction(_ :)), for: .touchUpInside)
        self.dislikeBtn.addTarget(self, action: #selector(dislikeBtnAction(_ :)), for: .touchUpInside)
        self.followBtn.addTarget(self, action: #selector(followBtnAction(_ :)), for: .touchUpInside)
        */
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
}

extension MinisPlayerTableViewCell {
    @objc func descriptionTxtAction(_ sender: UIButton) {
        let maxLines = descriptionLbl.calculateMaxLines()
        
        if descriptionLbl.calculateMaxLines() > 3 {
            if !self.descriptionExpanded {
                self.profileViewTopConstraint.constant = self.profileViewTopConstraint.constant + CGFloat((maxLines * 10))
                self.descriptionLbl.numberOfLines = maxLines
                self.descriptionLblHeight.constant = self.descriptionLblHeight.constant + CGFloat((maxLines * 10))
                self.descriptionExpanded = !self.descriptionExpanded
            }
            else {
                self.profileViewTopConstraint.constant = self.profileViewTopConstraint.constant - CGFloat((maxLines * 10))
                self.descriptionLbl.numberOfLines = 3
                self.descriptionLblHeight.constant = self.descriptionLblHeight.constant - CGFloat((maxLines * 10))
                self.descriptionExpanded = !self.descriptionExpanded
            }
    
            self.descriptionLbl.text = descriptionLblTxt
        }
    }
}

extension UILabel {
    func calculateMaxLines() -> Int {
        let maxSize = CGSize(width: frame.size.width, height: CGFloat(Float.infinity))
        let charSize = font.lineHeight
        let text = (self.text ?? "") as NSString
        let textSize = text.boundingRect(with: maxSize, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        let linesRoundedUp = Int(ceil(textSize.height/charSize))
        return linesRoundedUp
    }
}
