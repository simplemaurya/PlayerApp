//
//  EditMiniVideoTableViewCell.swift
//  Sapphire
//
//  Created by Anshuman Das on 11/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class EditMiniVideoTableViewCell: UITableViewCell {
    
    @IBOutlet var editVideoBtn: UIButton!
    @IBOutlet var playerView: UIView!
    @IBOutlet var playerImage: UIImageView!
    
    var player = AVPlayer()
    var playerLayer = AVPlayerLayer()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setUpUI()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        self.playerLayer.frame = self.playerView.layer.bounds
        self.contentView.layoutSubviews()
    }
    
    func setUpUI() {
        self.playerView.layer.cornerRadius = 6.0
        self.editVideoBtn.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_VIDEO), font:UIFont.lblBold().withSize(12.0),textColor:UIColor.textColor(),backgroundColor:UIColor.black.withAlphaComponent(0.5))
        self.editVideoBtn.titleLabel?.adjustsFontSizeToFitWidth = true
        self.editVideoBtn.layer.cornerRadius = self.editVideoBtn.frame.height/2
        self.playerView.isUserInteractionEnabled = false
        self.playerImage.isHidden = true
        self.playerImage.layer.cornerRadius = 6.0
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}
