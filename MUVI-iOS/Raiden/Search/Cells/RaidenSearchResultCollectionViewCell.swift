//
//  RaidenSearchResultCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 07/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenSearchResultCollectionViewCell: UICollectionViewCell {

  //MARK: - IBOutlets and Variables
  @IBOutlet weak var searchResultContentPoster: UIImageView!
  @IBOutlet weak var contentTitleDuration: UILabel!
  @IBOutlet weak var contentTitleLabel: UILabel!
  @IBOutlet weak var playIcon: UIImageView!
  @IBOutlet weak var freeTag: UIButton!
    var searchViewModel = SearchViewModel()
    let appD = UIApplication.shared.delegate as! AppDelegate

  //For Related Cast Cell
  var castDetails: CastDetails!

  var SearchModel : SearchModelData! {
      didSet {
          self.contentTitleLabel.text = SearchModel.movieName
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
                  self.searchResultContentPoster.backgroundColor = UIColor.gray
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
                  self.searchResultContentPoster.backgroundColor = UIColor.gray
                  if self.appD.targetName == Target.BritAsiaTV {
                      self.searchResultContentPoster.contentMode = .scaleToFill
                  } else {
                      self.searchResultContentPoster.contentMode = .scaleAspectFill
                  }
                  self.searchResultContentPoster.layer.cornerRadius = 4.0
                  self.layer.masksToBounds = true
              })
          }
      }
  }

  override func awakeFromNib() {
    super.awakeFromNib()
    // Initialization code
      playIcon.backgroundColor = UIColor.appbackgroundColor()
      playIcon.image = UIImage(named: "play_button_icon")
      playIcon.tintColor = UIColor.buttonColor()
      playIcon.layer.cornerRadius = playIcon.frame.height/2
  //  self.playIcon.setFAIconWithName(icon: .FAPlaycircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
    self.playIcon.isHidden = true

  }
}
