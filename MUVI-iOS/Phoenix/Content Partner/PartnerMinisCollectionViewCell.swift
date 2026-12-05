//
//  PartnerMinisCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 28/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PartnerMinisCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var contentPosterImage: UIImageView!
    
    @IBOutlet weak var contentName: UILabel!
    
    @IBOutlet weak var freeTag: UIButton!

    
    @IBOutlet weak var viewsLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contentName.textColor = .textColor()
        contentName.font = UIFont.normalText().withSize(15)
      
//        viewsLabel.textColor = .placeHolderColor()
//        viewsLabel.font = UIFont.normalText().withSize(13)
        
    }
    
    var contentList : ContentList! {
        didSet {
            self.contentName.isHidden = true
            self.contentName.numberOfLines = 2
            self.contentName.text = self.contentList.contentName ?? ""
            self.contentName.font = UIFont.lblNormal()
            self.contentName.textColor = UIColor.textColor()
            self.contentPosterImage.layer.backgroundColor = UIColor.gray.cgColor
            
            print("\(self.contentList.isFreeContent)")
            DispatchQueue.main.async(execute: {
                if self.contentList.posters?.mobileApps?[0].fileUrl == "" || self.contentList.posters?.mobileApps?[0].fileUrl == nil {
                    self.contentPosterImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), progressBlock: nil, completionHandler: {
                        image, error, cacheType, imageURL in
                        self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.contentPosterImage.contentMode = .scaleAspectFill
                        self.contentPosterImage.backgroundColor = UIColor.gray
                        self.contentName.isHidden = false
                    })
                } else {
                    self.contentPosterImage.kf.setImage(with: URL(string: self.contentList.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
                        image, error, cacheType, imageURL in
                        if let error = error {
                            print("Error: \(error)")
                            self.contentPosterImage.backgroundColor = UIColor.gray
                            self.contentName.isHidden = false
                        } else if image == nil {
                            self.contentPosterImage.backgroundColor = UIColor.gray
                            self.contentName.isHidden = false
                        } else if image != nil {
                            self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            self.contentPosterImage.contentMode = .scaleAspectFill
                            self.contentPosterImage.backgroundColor = UIColor.gray
                        }
                    })
                }
            })
        }
    }
}
