//
//  ChoosePlaylistContentListsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 14/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class ChoosePlaylistContentListsTableViewCell: UITableViewCell {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var playlistPosterImage: UIImageView!
    @IBOutlet weak var playlistContentDetailsStackView: UIStackView!
    @IBOutlet weak var playlistNameLabel: UILabel!
    @IBOutlet weak var playlistCreatedDateLabel: UILabel!
    @IBOutlet weak var playlistMenuButton: UIButton!
    @IBOutlet weak var posterInnerView: UIView!
    @IBOutlet weak var posterWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var posterHeightConstraint: NSLayoutConstraint!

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
    }
}
