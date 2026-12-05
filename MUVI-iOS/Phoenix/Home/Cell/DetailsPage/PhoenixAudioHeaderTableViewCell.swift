//
//  PhoenixAudioHeaderTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 19/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Foundation

class PhoenixAudioHeaderTableViewCell: UITableViewCell {
    
    
    //MARK: - IbOutlets and Variables
    
    @IBOutlet weak var blurImageBackground: UIImageView!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var gradientOverlayImage: UIImageView!
    @IBOutlet weak var audioPosterImage: UIImageView!
    @IBOutlet weak var audioDefaultImage: UIImageView!
    @IBOutlet weak var btnSeasonName: UIButton!
    @IBOutlet weak var btnPlayNow: UIButton!
    @IBOutlet weak var btnPlayingNow: UIButton!
    @IBOutlet weak var btnStackView: UIStackView!
    @IBOutlet var posterView: UIView!
    @IBOutlet weak var pollButton: UIButton!
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    @IBOutlet weak var downloadView: UIView!
    @IBOutlet weak var downloadViewBottom: NSLayoutConstraint!
    @IBOutlet weak var pollViewHeight: NSLayoutConstraint!
    
    var aspectRation :NSLayoutConstraint? = nil
    private var configuredPosterUrl: String?
    private lazy var blurEffectView: UIVisualEffectView = {
        let effectView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        effectView.alpha = 0.5
        effectView.isUserInteractionEnabled = false
        effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        return effectView
    }()
    
    internal var aspectConstraint : NSLayoutConstraint? {
        didSet {
            if self.aspectRation != nil {
                self.blurImageBackground.removeConstraint(self.aspectRation!)
            }
            if aspectConstraint != nil {
                self.blurImageBackground.addConstraint(aspectConstraint!)
            }
        }
    }
    
    //Season Name
    var seasonName: String? {
        didSet {
            self.setSeasonNameAndEpisodeName()
        }
    }
    
    //Episode Name
    var episodeName: String? {
        didSet {
            self.setSeasonNameAndEpisodeName()
        }
    }
    
    var isHideDownloadBtn: Bool = true {
        didSet {
            self.downloadView.isHidden = isHideDownloadBtn ? true : false
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.btnPlayingNow.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAY_NOW), for: .normal)
        self.btnPlayingNow.titleLabel?.font = UIFont.regidter_btn().withSize(14)
        self.btnPlayingNow.isHidden = true
        self.backBtn.tintColor = UIColor.textColor()
        self.backgroundColor = UIColor.appbackgroundColor()
        self.gradientOverlayImage.tintColor = UIColor.appbackgroundColor()
        blurEffectView.frame = blurImageBackground.bounds
        blurImageBackground.addSubview(blurEffectView)
        //self.blurImageBackground.backgroundColor = UIColor.clear
        self.backBtn.isHidden = true
        
        btnPlayNow.backgroundColor = UIColor.appbackgroundColor()
        btnPlayNow.layer.cornerRadius = btnPlayNow.frame.height/2
        btnPlayNow.layer.masksToBounds = true
        btnPlayNow.setImage(UIImage(named: "play_button_icon"), for: .normal)
        btnPlayNow.tintColor = UIColor.buttonColor()

        self.posterView.backgroundColor = .clear
        self.posterView.layer.cornerRadius = 6.0
        self.posterView.clipsToBounds = true
        self.audioDefaultImage.isHidden = true
        
        //Polls Button
        self.pollButton.isHidden = true
        self.pollButton.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        self.pollButton.layer.cornerRadius = 15
        self.pollButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.POLLS), for: .normal)
        self.pollButton.setImage(UIImage(named: "pollPlayerIcon"), for: .normal)
        self.pollButton.tintColor = .white
        self.pollButton.titleLabel?.font = UIFont.lblNormal().withSize(12)
        self.pollButton.setTitleColor(.white, for: .normal)
        
        //Download
        self.setDownloadBtn()
    }
    
    func setDownloadBtn() {
        //Download View
        self.downloadView.isHidden = true
        self.downloadView.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        self.downloadView.layer.cornerRadius = self.downloadView.frame.height / 2
        self.downloadView.layer.masksToBounds = true
        
        //Download Button
        self.downloadButton.isHidden = false
        self.downloadButton.backgroundColor = .clear
        self.downloadButton.layer.backgroundColor = UIColor.clear.cgColor
        self.downloadButton.progressTextColor = .clear
        self.downloadButton.downloadImageView.backgroundColor = .clear
        self.downloadButton.progressColor = .clear
        self.downloadButton.outlineColor = .clear
        self.downloadButton.downloadImageColor = UIColor.textColor()
        self.downloadButton.progress = 0.0
        self.downloadButton.percentageLabel.isHidden = true
        self.downloadButton.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.downloadButton.bounds.width), height: (self.downloadButton.bounds.height))
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        aspectConstraint = nil
    }
    
    func configure(showPolls: Bool) {
        self.pollButton.isHidden = !showPolls
        self.pollViewHeight.constant = (showPolls) ? 30 : 0
    }
    
    func setSeasonNameAndEpisodeName(){
        self.btnSeasonName.setTitle("\(self.seasonName ?? "")  • \(self.episodeName ?? "")".uppercased(), for: .normal)
        self.btnSeasonName.titleLabel?.font = UIFont.lblBold().withSize(14)
    }
    
    func setCustomImage(posterUrl : String) {
        let artworkIsAlreadyConfigured = configuredPosterUrl == posterUrl
            && blurImageBackground.image != nil
            && audioPosterImage.image != nil
        guard !artworkIsAlreadyConfigured else { return }
        configuredPosterUrl = posterUrl

        blurImageBackground.kf.cancelDownloadTask()
        audioPosterImage.kf.cancelDownloadTask()

        let defaultImage = UIImage(named: "default-aod-img")
        guard !posterUrl.isEmpty, let imageUrl = URL(string: posterUrl) else {
            blurImageBackground.image = defaultImage
            audioPosterImage.image = defaultImage
            return
        }

        blurImageBackground.contentMode = .scaleAspectFill
        audioPosterImage.contentMode = .scaleAspectFill
        audioPosterImage.backgroundColor = UIColor.gray

        // Keep the current artwork visible while Kingfisher resolves the same URL
        // again after playback-driven table updates.
        let backgroundPlaceholder = blurImageBackground.image ?? defaultImage
        let posterPlaceholder = audioPosterImage.image ?? defaultImage
        blurImageBackground.kf.setImage(with: imageUrl, placeholder: backgroundPlaceholder)
        audioPosterImage.kf.setImage(with: imageUrl, placeholder: posterPlaceholder)
    }
}
