//
//  MyPlaylistInfoDetailsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 11/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class MyPlaylistInfoDetailsTableViewCell: UITableViewCell {
    
    @IBOutlet weak var contentStackView: UIStackView!
    @IBOutlet weak var albumNameTextLabel: UILabel!
    @IBOutlet weak var albumDetailsTextLabel: UILabel!
    
    //Create Button
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var createAudioPlaylistButton: UIButton!
    @IBOutlet weak var plusIconImageView: UIImageView!
    @IBOutlet weak var createPlaylistLabel: UILabel!
    @IBOutlet weak var plusButton: UIButton!
    
    //Video Playlst Inner view
    @IBOutlet weak var videoInnerView: UIView!
    @IBOutlet weak var createVideoPlaylistButton: UIButton!
    @IBOutlet weak var videoPlusIconImageView: UIImageView!
    @IBOutlet weak var videoCreatePlaylistLabel: UILabel!
    @IBOutlet weak var videoPlusButton: UIButton!
    
    @IBOutlet weak var videoPlusIconWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    @IBOutlet weak var settingsHeight: NSLayoutConstraint!
    private let inlineChatView = ChatOverlayView()
    var onChatInputTap: (() -> Void)?
    
    var hideSettingsOption: Bool = true {
        didSet {
            self.settingsHeight.constant = hideSettingsOption ? 0 : 30
        }
    }

    var isInlineChatVisible: Bool = false {
        didSet {
            inlineChatView.isHidden = !isInlineChatVisible
            if isInlineChatVisible {
                inlineChatView.refreshAvatar()
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.albumNameTextLabel.setLabelDefaultProperty(text:"The Walking Dead",font: UIFont.lblBold().withSize(20),textColor: UIColor.textColor(),textAlignment: .left)
        self.albumNameTextLabel.numberOfLines = 2
        
        self.albumDetailsTextLabel.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        
        self.innerView.backgroundColor = UIColor.clear
        self.createPlaylistLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_THIS_PLAYLIST), font: UIFont.lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.plusIconImageView.tintColor = .textColor()
        self.createAudioPlaylistButton.backgroundColor = UIColor.placeHolderColor()
        self.createAudioPlaylistButton.tintColor = .textColor()
        self.createAudioPlaylistButton.layer.cornerRadius = 5
        self.plusButton.backgroundColor = .clear
        
        //Video
        self.videoInnerView.backgroundColor = UIColor.clear
        self.videoCreatePlaylistLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_TO_THIS_PLAYLIST), font: UIFont.lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.videoPlusIconImageView.tintColor = .textColor()
        self.createVideoPlaylistButton.backgroundColor = UIColor.placeHolderColor()
        self.createVideoPlaylistButton.tintColor = .textColor()
        self.createVideoPlaylistButton.layer.cornerRadius = 5
        self.videoPlusButton.backgroundColor = .clear
        
        if MuviTemplate.shared.activeTemplate == .Raiden {
            let cellSize = CellSize.shared.getLandscapeCellSize()
            self.videoPlusIconWidthConstraint.constant = cellSize.width
            self.setNeedsLayout()
        } else {
            let cellSize = CellSize.shared.getPortrateCellSize()
            self.videoPlusIconWidthConstraint.constant = cellSize.width
            self.setNeedsLayout()
        }
        
        self.downloadButton.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.downloadButton.bounds.width), height: (self.downloadButton.bounds.height))
        setupInlineChatView()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onChatInputTap = nil
        isInlineChatVisible = false
    }

    private func setupInlineChatView() {
        guard inlineChatView.superview == nil else { return }

        contentStackView.distribution = .fill
        inlineChatView.isHidden = true
        inlineChatView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.insertArrangedSubview(inlineChatView, at: 1)

        let tap = UITapGestureRecognizer(target: self, action: #selector(chatInputTapped))
        inlineChatView.chatTextField.isUserInteractionEnabled = true
        inlineChatView.chatTextField.addGestureRecognizer(tap)
    }

    @objc private func chatInputTapped() {
        if !SocketManager.shared.isConnected {
            SocketManager.shared.configure()
            SocketManager.shared.connect()
        }
        onChatInputTap?()
    }
}
