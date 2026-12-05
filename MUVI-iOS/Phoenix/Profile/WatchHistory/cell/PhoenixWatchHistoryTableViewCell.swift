//
//  PhoenixWatchHistoryTableViewCell.swift
//  Vishwam.tv
//
//  Created by Muvi on 09/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixWatchHistoryTableViewCell: UITableViewCell {

    @IBOutlet weak var contentDurationLabel: UILabel!
    @IBOutlet weak var contentTitleLabel: UILabel!
    @IBOutlet weak var contentProgressBar: UIProgressView!
    @IBOutlet weak var contentPosterImage: UIImageView!
    
    @IBOutlet weak var watcHistoryCellView: UIView!


  //Height And Width Constraints
  @IBOutlet weak var posterWidthConstraints: NSLayoutConstraint!
  @IBOutlet weak var posterHeightConstraints: NSLayoutConstraint!

  var watchHistoryModel : WatchHistoryViewModel! {
        didSet {
            self.contentTitleLabel.text = self.watchHistoryModel.name ?? ""
            self.contentTitleLabel.textColor = UIColor.textColor()
            self.contentTitleLabel.font = UIFont.lblNormal().withSize(16)
            
            self.contentDurationLabel.text = ContentSupport.shared.convertTimeDuration(self.watchHistoryModel.video_duration ?? "")
            self.contentDurationLabel.textColor = UIColor.descriptionTextColor()
            self.contentDurationLabel.font = UIFont.lblNormal().withSize(12)
            
            if watchHistoryModel.poster_url == nil || watchHistoryModel.poster_url == "" {
                self.contentPosterImage.kf.setImage(with: URL(string:""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in

                    self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.contentPosterImage.backgroundColor = UIColor.gray
                    self.contentPosterImage.contentMode = .scaleAspectFill
                })
            } else {
                self.contentPosterImage.kf.setImage(with: URL(string: watchHistoryModel.poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
                    if let error = error {
                        self.contentPosterImage.backgroundColor = UIColor.gray
                    }
                    else if image == nil {
                        self.contentPosterImage.backgroundColor = UIColor.gray
                    }
                    else if image != nil {
                        self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.contentPosterImage.backgroundColor = UIColor.clear
                        self.contentPosterImage.contentMode = .scaleAspectFill
                    }
                }
            }
            self.contentPosterImage.layer.cornerRadius = 4.0
            self.contentPosterImage.layer.masksToBounds = true
            self.contentPosterImage.contentMode = .scaleAspectFill
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.layer.masksToBounds = true
        self.watcHistoryCellView.backgroundColor = UIColor.clear
        self.contentProgressBar.progressTintColor = UIColor.buttonColor()
        self.contentProgressBar.isHidden = true
    }
}
