//
//  RaidenEpisodeListCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 12/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenEpisodeListCollectionViewCell: UICollectionViewCell {

  @IBOutlet weak var contentPoster: UIImageView!
  @IBOutlet weak var seasonNameWithDuration: UILabel!
  @IBOutlet weak var episodeName: UILabel!
  @IBOutlet weak var overlayGradient: UIImageView!
  @IBOutlet weak var nowPlayingLabel: UILabel!
  @IBOutlet weak var overlayNowPlaying: UIImageView!
  @IBOutlet weak var episodeNameStackView: UIStackView!
  @IBOutlet weak var freeTag: UIButton!
  @IBOutlet weak var downloadButton: MuviDownloadButton!
  @IBOutlet weak var downloadButtonLeading: NSLayoutConstraint!
  @IBOutlet weak var downloadButtonWidth: NSLayoutConstraint!
  
    var seasonName : String! {
      didSet {
          self.setSeasonDurationButton(self.childContentDetails.videoDetails?.duration ?? "00:00:00", self.seasonName ?? "")
      }
  }
    
    weak var downloadDelegate: DownloadCollectionViewCellDelegate?
    var playlistUuid: String?
    var fromPlaylistVC: Bool?
    
    var isHiddenDownload: Bool = true {
        didSet {
            self.downloadButton.isHidden = isHiddenDownload
            self.downloadButtonWidth.constant = (isHiddenDownload == true) ? 0 : 30
            self.downloadButtonLeading.constant = (isHiddenDownload == true) ? 0 : 8
            self.layoutIfNeeded()
        }
    }

  var childContentDetails : ContentList! {
      didSet {
          self.episodeName.text = childContentDetails.contentName ?? ""
          self.episodeName.textColor = UIColor.textColor()
          self.episodeName.font = UIFont.lblBold().withSize(12)
          self.setSeasonDurationButton(self.childContentDetails.videoDetails?.duration ?? "", self.seasonName ?? "")
          self.contentPoster.layer.backgroundColor = UIColor.clear.cgColor
          
          self.contentPoster.kf.setImage(with: URL(string: self.childContentDetails.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
              image, error, cacheType, imageURL in
              self.contentPoster.layer.cornerRadius = 5
              self.contentPoster.backgroundColor = UIColor.clear
              self.contentPoster.clipsToBounds = true
              self.contentPoster.contentMode = .scaleAspectFill
          })
          
          if self.fromPlaylistVC == true {
              self.setDownloadBtn(contentuuid: childContentDetails.contentUuid ?? "", parentuuid: self.playlistUuid ?? "")
          }
      }
  }


  override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    self.backgroundColor = UIColor.gray
    self.contentPoster.layer.cornerRadius = 5
    self.contentPoster.clipsToBounds = true

    self.episodeName.numberOfLines = 2
    self.overlayGradient.tintColor = UIColor.appbackgroundColor()
    self.nowPlayingLabel.isHidden = true
    self.nowPlayingLabel.text = "Now Playing"
    self.nowPlayingLabel.textColor = UIColor.buttonColor()
    self.nowPlayingLabel.font = UIFont.lblNormal().withSize(12)
    self.overlayNowPlaying.tintColor = UIColor.appbackgroundColor()
    self.overlayNowPlaying.image = UIImage(named: "AudioOverlay")?.alpha(0.6)
    self.overlayNowPlaying.contentMode = .scaleToFill
    self.overlayNowPlaying.isHidden = true
      
    }

  func setSeasonDurationButton(_ duration: String, _ seasonName: String){
      self.seasonNameWithDuration.text = "\(ContentSupport.shared.convertTimeDuration(duration))"
      self.seasonNameWithDuration.textColor = UIColor.descriptionTextColor()
      self.seasonNameWithDuration.font = UIFont.lblNormal().withSize(12)
  }
}

//MARK: - Download
extension RaidenEpisodeListCollectionViewCell {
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

extension RaidenEpisodeListCollectionViewCell: MuviDownloadManagerDelegate {
    func muviDownloadManager(progress: Float, content: CurrentDownloadEntityModel) {
        self.downloadDelegate?.getdownloadProgress(in: self, progress: progress, content: content)
    }
}

extension RaidenEpisodeListCollectionViewCell: MuviDownloadButtonDelegate {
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
