//
//  VideoPlayListCreateTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class VideoPlayListCreateTableViewCell: UITableViewCell {

    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var createVideoPlaylistButton: UIButton!
    @IBOutlet weak var plusIconImageView: UIImageView!
    @IBOutlet weak var createPlaylistLabel: UILabel!
    @IBOutlet weak var plusButton: UIButton!
    
    @IBOutlet weak var videoPlusIconWidthConstraint: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentView.backgroundColor = .clear
        self.innerView.backgroundColor = UIColor.clear
        self.createPlaylistLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_PLAYLIST), font: UIFont.lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.plusIconImageView.tintColor = .textColor()
        self.createVideoPlaylistButton.backgroundColor = UIColor.placeHolderColor()
        self.createVideoPlaylistButton.tintColor = .textColor()
        self.createVideoPlaylistButton.layer.cornerRadius = 5
        self.plusButton.backgroundColor = .clear
        
        if MuviTemplate.shared.activeTemplate == .Raiden {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            self.videoPlusIconWidthConstraint.constant = cellSize.width
            self.setNeedsLayout()
        } else {
            let cellSize = CellSize.shared.getPortrateCellSize()
            self.videoPlusIconWidthConstraint.constant = cellSize.width
            self.setNeedsLayout()
        }
    }
}
