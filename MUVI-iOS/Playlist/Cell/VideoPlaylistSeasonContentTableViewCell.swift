//
//  VideoPlaylistSeasonContentTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 12/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class VideoPlaylistSeasonContentTableViewCell: UITableViewCell {
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var playlistPosterImage: UIImageView!
    @IBOutlet weak var playlistContentDetailsStackView: UIStackView!
    @IBOutlet weak var playlistNameLabel: UILabel!
    @IBOutlet weak var playlistCreatedDateLabel: UILabel!
    @IBOutlet weak var playlistMenuButton: UIButton!
    @IBOutlet weak var posterInnerView: UIView!
    @IBOutlet weak var nowPlayingLabel: UILabel!
    @IBOutlet weak var nowPlayingOverlay: UIImageView!
    
    //Height and Width Constraints Poster
    @IBOutlet weak var posterHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var posterWidthConstraint: NSLayoutConstraint!
   
    @IBOutlet weak var downloadbtn: MuviDownloadButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentView.backgroundColor = .clear
        self.innerView.backgroundColor = UIColor.clear
        self.playlistPosterImage.layer.cornerRadius = 5
        self.playlistPosterImage.contentMode = .scaleAspectFill
        self.playlistMenuButton.tintColor = .textColor()
        self.playlistNameLabel.setLabelDefaultProperty(text: "", font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.playlistCreatedDateLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(12), textColor: .descriptionTextColor(), textAlignment: .left)
        self.playlistMenuButton.backgroundColor = .clear
        self.posterInnerView.backgroundColor = .placeHolderColor()
        self.posterInnerView.layer.cornerRadius = 5
        
        self.nowPlayingLabel.isHidden = true
        self.nowPlayingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NOW_PLAYING)
        self.nowPlayingLabel.textColor = UIColor.buttonColor()
        self.nowPlayingLabel.font = UIFont.lblNormal().withSize(12)
        self.nowPlayingOverlay.tintColor = UIColor.appbackgroundColor()
        self.nowPlayingOverlay.image = UIImage(named: "AudioOverlay")?.alpha(0.6)
        self.nowPlayingOverlay.contentMode = .scaleToFill
        self.nowPlayingOverlay.isHidden = true
        
        if MuviTemplate.shared.activeTemplate == .Raiden {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            self.posterWidthConstraint.constant = cellSize.width
            self.posterHeightConstraint.constant = cellSize.height
            self.setNeedsLayout()
        } else {
            let cellSize = CellSize.shared.getPortrateCellSize()
            self.posterWidthConstraint.constant = cellSize.width
            self.posterHeightConstraint.constant = cellSize.height
            self.setNeedsLayout()
        }
        
        self.setDownloadBtn()
    }
    
    func setDownloadBtn() {
        self.downloadbtn.backgroundColor = .clear
        self.downloadbtn.downloadImageView.backgroundColor = .clear
        self.downloadbtn.downloadImageColor = UIColor.textColor()
        self.downloadbtn.percentageLabel.isHidden = true
        self.downloadbtn.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.downloadbtn.bounds.width), height: (self.downloadbtn.bounds.height))
    }
}
