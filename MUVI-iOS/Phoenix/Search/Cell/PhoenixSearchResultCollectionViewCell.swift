//
//  PhoenixSearchResultCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 03/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixSearchResultCollectionViewCell: UICollectionViewCell {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var searchResultContentPoster: UIImageView!
    @IBOutlet weak var contentTitleDuration: UILabel!
    @IBOutlet weak var contentTitleLabel: UILabel!
    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var freeTag: UIButton!
    
    var searchViewModel = SearchViewModel()
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    
    //For Related Cast Cell
    var castDetails: CastDetails!
    
    
    var SearchModel : SearchModelData! {
        didSet {
            self.contentTitleLabel.text = SearchModel.movieName.safeDisplay
            self.contentTitleLabel.font = UIFont.headerlable().withSize(12)
            self.contentTitleLabel.textColor = UIColor.textColor()
            self.contentTitleLabel.numberOfLines = 2
            //Set Content Duration : Content Assets Type - 2 = For Audio, 1 = For Video
            //For Audio
            (SearchModel.contentAssetType == 2) ? ( self.contentTitleDuration.text = ContentSupport.shared.convertTimeDuration(SearchModel.audio_duration)) : (self.contentTitleDuration.text = ContentSupport.shared.convertTimeDuration(SearchModel.video_duration))
            self.contentTitleDuration.textColor = UIColor.descriptionTextColor()
            self.contentTitleDuration.font = UIFont.lblNormal().withSize(12)
            
            if(SearchModel.posterImage.contains("/no-image.") || (SearchModel.posterImage == "")){
                self.searchResultContentPoster.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.searchResultContentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    //self.searchResultContentPoster.backgroundColor = UIColor.gray
                    if self.targetName == "Starrrt App"{
                        self.searchResultContentPoster.image = UIImage(named: "noimageStarrt")
                        self.searchResultContentPoster.contentMode = .scaleAspectFill
                    }else{
                        self.searchResultContentPoster.backgroundColor = UIColor.gray
                    }
                    if self.appD.targetName == Target.BritAsiaTV {
                        self.searchResultContentPoster.contentMode = .scaleToFill
                    } else {
                        self.searchResultContentPoster.contentMode = .scaleAspectFill
                    }
                    self.searchResultContentPoster.layer.cornerRadius = 4.0
                    self.layer.masksToBounds = true
                })
            } else {
                self.searchResultContentPoster.kf.setImage(with: URL(string: SearchModel.posterImage), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.searchResultContentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    if let error = error {
                        print("Error: \(error)")
                        if self.targetName == "Starrrt App"{
                            self.searchResultContentPoster.image = UIImage(named: "noimageStarrt")
                            self.searchResultContentPoster.contentMode = .scaleAspectFill
                        }else{
                            self.searchResultContentPoster.backgroundColor = UIColor.gray
                        }
                    }
                    else if image == nil {
                        
                        if self.targetName == "Starrrt App"{
                            self.searchResultContentPoster.image = UIImage(named: "noimageStarrt")
                            self.searchResultContentPoster.contentMode = .scaleAspectFill
                        }else{
                            self.searchResultContentPoster.backgroundColor = UIColor.gray
                        }
                        
                    }
                    else{
                        // self.searchResultContentPoster.backgroundColor = UIColor.gray
                        if self.appD.targetName == Target.BritAsiaTV {
                            self.searchResultContentPoster.contentMode = .scaleToFill
                        } else {
                            self.searchResultContentPoster.contentMode = .scaleAspectFill
                        }
                        self.searchResultContentPoster.layer.cornerRadius = 4.0
                        self.layer.masksToBounds = true
                    }
                    
                })
            }
        }
    }
    
    //MARK: - Favourite Content Cell
    var relatedContentCell : FavouriteContentListDataOutput! {
        didSet {
            self.contentTitleLabel.text = relatedContentCell.contentName ?? ""
            self.contentTitleLabel.font = UIFont.headerlable().withSize(12)
            self.contentTitleLabel.textColor = UIColor.textColor()
            self.contentTitleLabel.textAlignment = .left
            self.contentTitleLabel.numberOfLines = 2
           (relatedContentCell.contentAssetType == 2) ? (self.contentTitleDuration.text = ContentSupport.shared.convertTimeDuration(relatedContentCell.audioDetails?.duration ?? "")) : (self.contentTitleDuration.text = ContentSupport.shared.convertTimeDuration(relatedContentCell.videoDetails?.duration ?? ""))
            self.contentTitleDuration.textColor = UIColor.descriptionTextColor()
            self.contentTitleDuration.font = UIFont.headerlable().withSize(12)
            self.contentTitleDuration.textAlignment = .left
            /*
            if let _ = relatedContentCell.posters?.mobileApps?[0].fileUrl {
                if relatedContentCell.posters?.mobileApps?[0].fileUrl != "" {
                    self.searchResultContentPoster.kf.setImage(with: URL(string: relatedContentCell.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        self.searchResultContentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.searchResultContentPoster.backgroundColor = UIColor.gray
                        self.searchResultContentPoster.contentMode = .scaleAspectFill
                        self.searchResultContentPoster.layer.cornerRadius = 4.0
                        self.layer.masksToBounds = true
                    })
                } else {
                    self.searchResultContentPoster.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        self.searchResultContentPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.searchResultContentPoster.backgroundColor = UIColor.gray
                        self.searchResultContentPoster.contentMode = .scaleAspectFill
                        self.searchResultContentPoster.layer.cornerRadius = 4.0
                        self.layer.masksToBounds = true
                    })
                }
            }
             */
        }
    }
    
    //MARK: - MyLibrary Content Cell
    var myLibraryCell : ContentList! {
        didSet {
            self.contentTitleLabel.text = myLibraryCell.contentName ?? ""
            self.contentTitleLabel.font = UIFont.headerlable().withSize(12)
            self.contentTitleLabel.textColor = UIColor.textColor()
            self.contentTitleLabel.textAlignment = .left
            self.contentTitleLabel.numberOfLines = 2
           (myLibraryCell.contentAssetType == 2) ? (self.contentTitleDuration.text = ContentSupport.shared.convertTimeDuration(myLibraryCell.audioDetails?.duration ?? "")) : (self.contentTitleDuration.text = ContentSupport.shared.convertTimeDuration(myLibraryCell.videoDetails?.duration ?? ""))
            self.contentTitleDuration.textColor = UIColor.descriptionTextColor()
            self.contentTitleDuration.font = UIFont.headerlable().withSize(12)
            self.contentTitleDuration.textAlignment = .left
        }
    }
    
    
    //MARK: - LifeCycle Method
    override func awakeFromNib() {
        super.awakeFromNib()        
//        self.playIcon.setFAIconWithName(icon: .FAPlaycircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        playIcon.backgroundColor = UIColor.appbackgroundColor()
        playIcon.image = UIImage(named: "play_button_icon")
        playIcon.tintColor = UIColor.buttonColor()
        playIcon.layer.cornerRadius = playIcon.frame.height/2
        self.playIcon.isHidden = true
        
//        freeTag.layer.cornerRadius = 2
//        freeTag.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.FREE), font: UIFont.normalText().withSize(13) ,textColor: UIColor.textColor(),backgroundColor:UIColor.buttonColor())
       // self.playIcon.backgroundColor = .clear
    }

}
