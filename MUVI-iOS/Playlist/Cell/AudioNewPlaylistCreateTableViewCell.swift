//
//  AudioNewPlaylistCreateTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 04/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class AudioNewPlaylistCreateTableViewCell: UITableViewCell {

    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var createAudioPlaylistButton: UIButton!
    @IBOutlet weak var plusIconImageView: UIImageView!
    @IBOutlet weak var createPlaylistLabel: UILabel!
    @IBOutlet weak var plusButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentView.backgroundColor = .clear
        self.innerView.backgroundColor = UIColor.clear
        self.createPlaylistLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_PLAYLIST), font: UIFont.lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.plusIconImageView.tintColor = .textColor()
        self.createAudioPlaylistButton.backgroundColor = UIColor.placeHolderColor()
        self.createAudioPlaylistButton.tintColor = .textColor()
        self.createAudioPlaylistButton.layer.cornerRadius = 5
        self.plusButton.backgroundColor = .clear
    }
}
