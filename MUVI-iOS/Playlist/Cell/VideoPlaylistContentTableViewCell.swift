//
//  VideoPlaylistContentTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class VideoPlaylistContentTableViewCell: UITableViewCell {

    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var playlistPosterImage: UIImageView!
    @IBOutlet weak var playlistContentDetailsStackView: UIStackView!
    @IBOutlet weak var playlistNameLabel: UILabel!
    @IBOutlet weak var playlistCreatedDateLabel: UILabel!
    @IBOutlet weak var playlistMenuButton: UIButton!
    @IBOutlet weak var posterInnerView: UIView!
    
    //Height and Width Constraints Poster
    @IBOutlet weak var posterHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var posterWidthConstraint: NSLayoutConstraint!
   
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
        self.playlistMenuButton.tintColor = .textColor()
        self.posterInnerView.backgroundColor = .placeHolderColor()
        self.posterInnerView.layer.cornerRadius = 5
        
        if MuviTemplate.shared.activeTemplate == .Raiden {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            self.posterWidthConstraint.constant = cellSize.width
            self.posterHeightConstraint.constant = cellSize.height - 10
            print("Raiden Height Constarint:::::::: \(cellSize.height)")
            self.setNeedsLayout()
        } else {
            let cellSize = CellSize.shared.getPortrateCellSize()
            self.posterWidthConstraint.constant = cellSize.width
            self.posterHeightConstraint.constant = cellSize.height
            print("Phoenix Height Constarint:::::::: \(cellSize.height)")
            self.setNeedsLayout()
        }
    }
}
