//
//  PhoenixMyDownloadCollectionViewCell.swift
//  Vishwam.tv
//
//  Created by Muvi on 09/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixMyDownloadCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var contentTitleLabel: UILabel!
    @IBOutlet weak var contentDurationLabel: UILabel!
    @IBOutlet weak var contentPosterImage: UIImageView!
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    // @IBOutlet weak var selectionImageView: UIImageView!
    @IBOutlet weak var selectedCheckBackgroungView: UIView!

    var isSelectedForDelete: Bool = false
    
    var offlineData: OfflineDataModel!{
        didSet{
            if (offlineData.contentlavel == 3){
                self.contentTitleLabel.text = "\(offlineData.playerData.parentContentName ?? "") \(offlineData.seasonName)"
                if (offlineData.playerData.contentTypesID == "2"){
                    self.contentDurationLabel.text = (offlineData.numberOfEpisodes ?? 0) > 1 ? "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIOS))" : "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO))"
                }else if (offlineData.playerData.contentTypesID == "6"){
                  self.contentDurationLabel.text = (offlineData.numberOfEpisodes ?? 0) > 1 ? "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENTS))" : "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENT))"
                }else{
                    self.contentDurationLabel.text =  (offlineData.numberOfEpisodes ?? 0) > 1 ? "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS))" : "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO))"
                }
               self.contentDurationLabel.isHidden = false
                self.downloadButton.movieStreamUniqueId = offlineData.playerData.seasonID
                if let image = UIImage(contentsOfFile: offlineData.parentPoster){
                    self.contentPosterImage.image = image
                }else{
                    self.contentPosterImage.kf.setImage(with: URL(string: offlineData.parentPoster))
                }
            }else if (offlineData.contentlavel == 2){
                self.contentTitleLabel.text = offlineData.playerData.parentContentName
                if (offlineData.playerData.contentTypesID == "2"){
                    self.contentDurationLabel.text = (offlineData.numberOfEpisodes ?? 0) > 1 ? "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIOS))" : "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO))"
                }else if (offlineData.playerData.contentTypesID == "6"){
                    self.contentDurationLabel.text = (offlineData.numberOfEpisodes ?? 0) > 1 ? "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENTS))" : "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENT))"
                }else{
                    self.contentDurationLabel.text =  (offlineData.numberOfEpisodes ?? 0) > 1 ? "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEOS))" : "\(offlineData.numberOfEpisodes ?? 0) \(LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO))"
                }
                self.contentDurationLabel.isHidden = false
                self.downloadButton.movieStreamUniqueId = offlineData.playerData.seasonID
                if let image = UIImage(contentsOfFile: offlineData.parentPoster){
                    self.contentPosterImage.image = image
                }else{
                    self.contentPosterImage.image = UIImage()
                    self.contentPosterImage.kf.setImage(with: URL(string: offlineData.parentPoster))
                }
            }else{
                self.contentTitleLabel.text = offlineData.playerData.parentContentName
                self.contentDurationLabel.text = offlineData.videoDuration
                if self.contentDurationLabel.text == "0:00" { self.contentDurationLabel.isHidden = true }
                self.contentDurationLabel.text = ContentSupport.shared.convertTimeDuration(offlineData.videoDuration)
                self.downloadButton.movieStreamUniqueId = offlineData.playerData.streamUniqID
                if let image = UIImage(contentsOfFile: offlineData.parentPoster){
                    self.contentPosterImage.image = image
                }else{
                    self.contentPosterImage.kf.setImage(with: URL(string: offlineData.parentPoster))
                }
            }
        }
    }
    
    var offlineEpisodeData: OfflineDataModel!{
        didSet{

            self.contentTitleLabel.text = offlineEpisodeData.playerData.childContentName
            self.contentDurationLabel.text = offlineEpisodeData.videoDuration
            if self.contentDurationLabel.text == "0:00" { self.contentDurationLabel.isHidden = true }
            self.contentDurationLabel.text = ContentSupport.shared.convertTimeDuration(offlineData.videoDuration)
            if let image = UIImage(contentsOfFile: offlineEpisodeData.posterImage){
                self.contentPosterImage.image = image
            }else{
                self.contentPosterImage.kf.setImage(with: URL(string: offlineEpisodeData.posterImage))
            }
            
//            self.numOfEpisode.isHidden = true
//            self.cross.setImage(UIImage(named: "tharsh"), for: .normal)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentPosterImage.contentMode = .scaleAspectFill
        self.contentPosterImage.layer.cornerRadius = 4
        self.contentPosterImage.layer.masksToBounds = true
        self.contentPosterImage.backgroundColor = UIColor.gray
        
        self.contentTitleLabel.textColor = UIColor.textColor()
        self.contentTitleLabel.font = UIFont.lblNormal().withSize(12)
        
        self.contentDurationLabel.textColor = UIColor.descriptionTextColor()
        self.contentDurationLabel.font = UIFont.lblNormal().withSize(12)
        
        self.selectedCheckBackgroungView.backgroundColor = .btnBackgroundColor().withAlphaComponent(0.7)
        self.selectedCheckBackgroungView.layer.borderWidth = 0.0
        self.selectedCheckBackgroungView.layer.borderColor = UIColor.white.cgColor

    }

}
