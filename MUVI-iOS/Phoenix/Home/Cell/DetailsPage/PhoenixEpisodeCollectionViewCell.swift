//
//  PhoenixEpisodeCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 16/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import Foundation

class PhoenixEpisodeCollectionViewCell: UICollectionViewCell {
    
    //MARK: - IBoutlets and Variables
    @IBOutlet weak var contentPosterImage: UIImageView!
    @IBOutlet weak var episodeTitleLabel: UILabel!
    @IBOutlet weak var nowPlayingOverlay: UIImageView!
    @IBOutlet weak var nowPlayingLabel: UILabel!
    @IBOutlet weak var episodeDetailsLabel: UILabel!
    @IBOutlet weak var overlayGradientImage: UIImageView!
    @IBOutlet weak var episodeProgressView: UIProgressView!
    @IBOutlet weak var freeTag: UIButton!
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    @IBOutlet weak var downloadButtonWidth: NSLayoutConstraint!
    @IBOutlet weak var downloadButtonLeading: NSLayoutConstraint!
    
    weak var downloadDelegate: DownloadCollectionViewCellDelegate?
    
    var seasonName : String! {
        didSet {
            self.setSeasonDurationButton(self.childContentDetails.videoDetails?.duration ?? "00:00:00", self.seasonName ?? "")
        }
    }
    
    var childContentDetails : ContentList! {
        didSet {
            self.episodeTitleLabel.text = childContentDetails.contentName?.safeDisplay ?? ""
            self.episodeTitleLabel.textColor = UIColor.textColor()
            self.episodeTitleLabel.font = UIFont.lblNormal().withSize(14) //15
            self.setSeasonDurationButton(self.childContentDetails.videoDetails?.duration ?? "", self.seasonName ?? "")
            self.contentPosterImage.layer.backgroundColor = UIColor.clear.cgColor
            
            self.contentPosterImage.kf.setImage(with: URL(string: self.childContentDetails.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
                image, error, cacheType, imageURL in
                self.contentPosterImage.layer.cornerRadius = 5
                self.contentPosterImage.backgroundColor = UIColor.clear
                self.contentPosterImage.clipsToBounds = true
            })
            
            if self.fromPlaylistVC == true {
                self.setDownloadBtn(contentuuid: childContentDetails.contentUuid ?? "", parentuuid: self.playlistUuid ?? "")
            }
        }
    }
    
    var playlistUuid: String?
    var fromPlaylistVC: Bool?
    
    var isHiddenDownload : Bool = true {
        didSet {
            self.downloadButton.isHidden = isHiddenDownload
            self.downloadButtonWidth.constant = (isHiddenDownload == true) ? 0 : 30
            self.downloadButtonLeading.constant = (isHiddenDownload == true) ? 0 : 8
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentPosterImage.layer.cornerRadius = 5
        self.contentPosterImage.clipsToBounds = true
        
        self.episodeTitleLabel.numberOfLines = 2
        
        self.episodeProgressView.isHidden = true
        self.episodeProgressView.progressTintColor = UIColor.buttonColor()

        self.overlayGradientImage.tintColor = UIColor.appbackgroundColor()
        self.nowPlayingLabel.isHidden = true
        self.nowPlayingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NOW_PLAYING)
        self.nowPlayingLabel.textColor = UIColor.buttonColor()
        self.nowPlayingLabel.font = UIFont.lblNormal().withSize(12)
        self.nowPlayingOverlay.tintColor = UIColor.appbackgroundColor()
        self.nowPlayingOverlay.image = UIImage(named: "AudioOverlay")?.alpha(0.6)
        self.nowPlayingOverlay.contentMode = .scaleToFill
        self.nowPlayingOverlay.isHidden = true
    }
    
    func setSeasonDurationButton(_ duration: String, _ seasonName: String){
        self.episodeDetailsLabel.text = "\(ContentSupport.shared.convertTimeDuration(duration))"
        print("Duration setSeasonDurationButton \(duration)")
        self.episodeDetailsLabel.textColor = UIColor.textColor()
        self.episodeDetailsLabel.font = UIFont.lblNormal().withSize(11)
    }
}

//MARK: - Download
extension PhoenixEpisodeCollectionViewCell {
    func setDownloadBtn(contentuuid: String, parentuuid: String) {
        MuviDownloadManager.shared.delegate = self
        self.downloadButton.delegate = self
        self.downloadButton.backgroundColor = .clear
        self.downloadButton.downloadImageView.backgroundColor = .clear
        self.downloadButton.downloadImageColor = UIColor.textColor()
        self.downloadButton.percentageLabel.isHidden = true
        self.downloadButton.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.downloadButton.bounds.width), height: (self.downloadButton.bounds.height))
        self.downloadButton.setup(for: contentuuid, parentUuid: parentuuid, delegate: self, isOffline: false)
    }
}

extension PhoenixEpisodeCollectionViewCell: MuviDownloadManagerDelegate {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        self.downloadDelegate?.getdownloadProgress(in: self, progress: progress, content: content)
    }
}

extension PhoenixEpisodeCollectionViewCell: MuviDownloadButtonDelegate {
    func downloadAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        
    }
    
    func tapAction(state: DownloadButtonStatus, sender: MuviDownloadButton) {
        switch state {
        case .download:
            self.downloadDelegate?.didTapDownloadButton(in: self)
            break
        case .downloading, .intermediate:
            break
        case .downloaded:
            break
        }
    }
}
