//
//  MyPlaylistCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 05/06/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit

class MyPlaylistCell: UITableViewCell {
    
    @IBOutlet weak var optionButton: UIButton!
    @IBOutlet weak var images: UIImageView!
    
    @IBOutlet weak var bottomView: UILabel!
    @IBOutlet weak var ganre: UILabel!
    @IBOutlet weak var songName: UILabel!
    @IBOutlet weak var gradientImage: UIImageView!
    var appd = UIApplication.shared.delegate as! AppDelegate
    var playlistControlviewModel: PlaylistControlViewModel!{
        didSet{
          if playlistControlviewModel.poster.contains("/no-image.") {
                
                self.images.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.images.contentMode = .scaleAspectFit
                    self.images.backgroundColor = UIColor.gray
                    // self.label.isHidden = false
                    
                })
                
                
            }else{
                
                self.images.kf.setImage(with: URL(string: playlistControlviewModel.poster), placeholder: UIImage(), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in
                    self.images.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.images.contentMode = UIView.ContentMode.scaleAspectFill//scaleAspectFit
                    self.images.clipsToBounds = true
                }
                
            }
            
            self.songName.text = playlistControlviewModel.title
            self.ganre.text = playlistControlviewModel.cast
        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.bottomView.backgroundColor = UIColor.bottomviewColor()
        self.ganre.textColor = UIColor.textColor()
        self.songName.textColor = UIColor.textColor()
        self.images.layer.cornerRadius = CGFloat(self.appd.imageCornorRadioud)
        
    }
}
