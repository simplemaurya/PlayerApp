//
//  ListingPageTableViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 21/06/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class ListingPageTableViewCell: UITableViewCell {

    @IBOutlet weak var optionButton: UIButton!
    @IBOutlet weak var ganre: UILabel!
    @IBOutlet weak var songName: UILabel!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var bottomView: UILabel!
        
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    @IBOutlet weak var gradientImage: UIImageView!
    @IBOutlet weak var downloadCompleteButton: UIImageView!
    var appd = UIApplication.shared.delegate as! AppDelegate
    var listingMultipartAudioViewModel: EpisodeDetailsViewModel!{
        didSet{
            self.songName.text = listingMultipartAudioViewModel.episode_title
           
            if listingMultipartAudioViewModel.poster_url!.contains("/no-image.") {
                
                self.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.images.contentMode = .scaleAspectFit
                    self.images.backgroundColor = UIColor.gray
                   
                    
                })
                
                
            } else {
                self.images.kf.setImage(with: URL(string: listingMultipartAudioViewModel.poster_url ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.images.contentMode = UIView.ContentMode.scaleAspectFill
                    self.images.clipsToBounds = true
                }
                
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.bottomView.backgroundColor = UIColor.bottomviewColor()
        self.ganre.textColor = UIColor.descriptionTextColor()//UIColor.hintcolor()//UIColor.textColor()
        self.songName.textColor = UIColor.textColor()
        self.images.layer.cornerRadius = CGFloat(self.appd.imageCornorRadioud)
        self.optionButton.tintColor = UIColor.buttonColor()
        self.songName.adjustsFontSizeToFitWidth = true
        self.songName.numberOfLines = 3
        self.songName.font = UIFont.showLabel()
        self.ganre.font = UIFont.ratingFont().withSize(14)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
