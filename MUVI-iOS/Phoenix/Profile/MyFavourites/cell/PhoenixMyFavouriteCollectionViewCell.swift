//
//  PhoenixMyFavouriteCollectionViewCell.swift
//  Vishwam.tv
//
//  Created by Muvi on 07/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixMyFavouriteCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var contentDurationLabel: UILabel!
    @IBOutlet weak var contentTitleLabel: UILabel!
    @IBOutlet weak var contentPosterImage: UIImageView!
    @IBOutlet weak var freeTag: UIButton!
    
    var contentList : ContentList! {
        didSet {
            self.contentTitleLabel.text = self.contentList.contentName ?? ""
            self.contentTitleLabel.textColor = UIColor.textColor()
            self.contentTitleLabel.font = UIFont.lblNormal()
            
            if self.contentList.posters == nil || self.contentList.posters?.mobileApps?[0].fileUrl == "" {
                self.contentPosterImage.kf.setImage(with: URL(string:""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.contentPosterImage.backgroundColor = UIColor.gray
                    self.contentPosterImage.contentMode = .scaleAspectFill
                    self.contentPosterImage.layer.cornerRadius = 4.0
                    self.contentPosterImage.layer.masksToBounds = true
                })
            } else {
                self.contentPosterImage.kf.setImage(with: URL(string: self.contentList.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { image, error, cacheType, imageURL in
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
                        self.contentPosterImage.layer.cornerRadius = 4.0
                        self.contentPosterImage.layer.masksToBounds = true
                    }
                }
            }
            self.contentDurationLabel.textColor = UIColor.gray
            self.contentDurationLabel.font = UIFont.lblNormal()
        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.playIcon.setFAIconWithName(icon: .FAPlaycircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        //self.playIcon.isHidden = true
        self.playIcon.backgroundColor = .clear
        
    }

}
