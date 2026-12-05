//
//  PhoenixEpisodeViewAllCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixEpisodeViewAllCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var contentPoster: UIImageView!
    @IBOutlet weak var contentDesc: UILabel!
    @IBOutlet weak var episodeTitle: UILabel!
    @IBOutlet weak var seasonName: UILabel!
    @IBOutlet weak var downloadButton: UIButton!
    @IBOutlet weak var overlayImage: UIImageView!
    @IBOutlet weak var nowPlayingOverlay: UIImageView!
    @IBOutlet weak var nowPlayingLabel: UILabel!
    @IBOutlet weak var freeTag: UIButton!
    @IBOutlet weak var muviDownloadButton: MuviDownloadButton!
    @IBOutlet weak var muviDownloadButtonWidth: NSLayoutConstraint!
    @IBOutlet weak var muviDownloadButtonLeading: NSLayoutConstraint!
    
    var episodeData: ContentList! {
              didSet {
                  self.contentDesc.setLabelDefaultProperty(text: self.episodeData.contentDesc ?? "", font: UIFont.lblNormal().withSize(10), textColor: UIColor.descriptionTextColor())
                  
                  if MuviTemplate.shared.activeTemplate == .Raiden {
                      self.episodeTitle.setLabelDefaultProperty(text: self.episodeData.contentName ?? "", font: UIFont.normalText().withSize(12), textColor: UIColor.textColor())
                  }
                  else {
                      self.episodeTitle.setLabelDefaultProperty(text: self.episodeData.contentName ?? "", font: UIFont.normalText().withSize(14), textColor: UIColor.textColor())
                  }
                
                  self.seasonName.setLabelDefaultProperty(text: "\(ContentSupport.shared.convertTimeDuration(self.episodeData.videoDetails?.duration ?? ""))", font: UIFont.lblNormal().withSize(12), textColor: UIColor.textColor())
                  if self.episodeData.videoDetails?.duration ?? "" == ""{
                      self.seasonName.isHidden = true
                  }
                  if self.episodeData.posters?.mobileApps?[0].fileUrl ?? ""  != "" {
                      print(self.episodeData.posters?.mobileApps?[0].fileUrl)
                      self.contentPoster.kf.setImage(with: URL(string: self.episodeData.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
                          self.contentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                          self.contentPoster.backgroundColor = UIColor.gray
                          self.contentPoster.contentMode = .scaleAspectFill
                          self.contentPoster.layer.cornerRadius = 4.0
                          self.episodeTitle.isHidden = true
                          self.overlayImage.isHidden = true
                          self.layer.masksToBounds = true
                      }
                  } else {
                      self.contentPoster.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
                          self.contentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                          self.contentPoster.backgroundColor = UIColor.gray
                          self.contentPoster.contentMode = .scaleAspectFill
                          self.contentPoster.layer.cornerRadius = 4.0
                          self.layer.masksToBounds = true
                          self.episodeTitle.isHidden = false
                          self.overlayImage.isHidden = false
                      }
                  }
              }
          }
    
    var childContentData: ContentList! {
        didSet {
            self.contentDesc.setLabelDefaultProperty(text: self.childContentData.contentDesc ?? "", font: UIFont.lblNormal().withSize(10), textColor: UIColor.descriptionTextColor())
            self.episodeTitle.setLabelDefaultProperty(text: self.childContentData.contentName ?? "", font: UIFont.normalText().withSize(12), textColor: UIColor.textColor())
            self.seasonName.setLabelDefaultProperty(text: "\(ContentSupport.shared.convertTimeDuration(self.childContentData.videoDetails?.duration ?? ""))", font: UIFont.lblNormal().withSize(12), textColor: UIColor.textColor())
            
            if self.childContentData.posters?.mobileApps?[0].fileUrl  != "" {
                self.contentPoster.kf.setImage(with: URL(string: self.childContentData.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
                    self.contentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.contentPoster.backgroundColor = UIColor.gray
                    self.contentPoster.contentMode = .scaleAspectFill
                    self.contentPoster.layer.cornerRadius = 4.0
                    self.episodeTitle.isHidden = true
                    self.layer.masksToBounds = true
                }
            } else {
                self.contentPoster.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
                    self.contentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.contentPoster.backgroundColor = UIColor.gray
                    self.contentPoster.contentMode = .scaleAspectFill
                    self.contentPoster.layer.cornerRadius = 4.0
                    self.layer.masksToBounds = true
                    self.episodeTitle.isHidden = false
                    self.overlayImage.isHidden = false
                }
            }
        }
    }
    
    var isHiddenDownload: Bool = true {
        didSet {
            self.muviDownloadButton.isHidden = isHiddenDownload
            self.muviDownloadButtonWidth.constant = (isHiddenDownload == true) ? 0 : 30
            self.muviDownloadButtonLeading.constant = (isHiddenDownload == true) ? 0 : 8
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.downloadButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DOWNLOAD), for: .normal)
        self.downloadButton.setTitleColor(UIColor.textColor(), for: .normal)
        self.downloadButton.imageView?.tintColor = UIColor.textColor()
        self.downloadButton.titleLabel?.font = UIFont.lblBold().withSize(10)
        self.episodeTitle.numberOfLines = 2
        self.episodeTitle.isHidden = true
        self.overlayImage.isHidden = true
        self.downloadButton.isHidden = true
        self.overlayImage.image = UIImage(named: "phoenixOverlay")
        self.overlayImage.tintColor = UIColor.appbackgroundColor()
        self.overlayImage.contentMode = .scaleAspectFill
        self.nowPlayingLabel.isHidden = true
        self.nowPlayingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NOW_PLAYING)
        self.nowPlayingLabel.textColor = UIColor.textColor()
        self.nowPlayingLabel.font = UIFont.lblNormal().withSize(12)
        self.nowPlayingOverlay.tintColor = UIColor.appbackgroundColor()
        self.nowPlayingOverlay.image = UIImage(named: "AudioOverlay")?.alpha(0.6)
        self.nowPlayingOverlay.contentMode = .scaleToFill
        self.nowPlayingOverlay.isHidden = true
    
        //Download
        self.muviDownloadButton.backgroundColor = .clear
        self.muviDownloadButton.downloadImageView.backgroundColor = .clear
        self.muviDownloadButton.downloadImageColor = UIColor.textColor()
        self.muviDownloadButton.percentageLabel.isHidden = true
        self.muviDownloadButton.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.muviDownloadButton.bounds.width), height: (self.muviDownloadButton.bounds.height))
    }
}
