//
//  DeviceVideoListingCell.swift
//  MUVI-iOS
//
//  Created by Dheeraj Kumar Mani on 07/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Photos

class DeviceVideoListingCell: UICollectionViewCell {
    
    // MARK: - Outelts
    
    @IBOutlet weak var thumbnailImageView: UIImageView!
    
    @IBOutlet weak var videoDurationLabel: UILabel!

    // MARK: - Cell lifecycle
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Avoid setting here because this cell is getting used for video listing and camera
    }
    
    // MARK: - Public methods
    
    func setImage(_ asset: PHAsset) {
        let width = (UIScreen.main.bounds.width - CGFloat(3 - 1)) / 3
        self.frame = CGRect(x: self.frame.origin.x, y: self.frame.origin.y, width: width, height: width * 1.423)
        self.thumbnailImageView.image = asset.getAssetThumbnail(size: self.frame.size)
        self.thumbnailImageView.clipsToBounds = true
    }
    
    func setImage(_ image: UIImage) {
        self.thumbnailImageView.image = image
    }
    
    func showVideoDuration(_ asset: PHAsset) {
        self.videoDurationLabel.text = getVideoDurationInHms(from: Int(asset.duration.rounded()))
    }
    
    func getVideoDurationInHms(from seconds : Int) -> String {
        let durationInHms = (hours: seconds / 3600, minutes: (seconds % 3600) / 60, seconds: (seconds % 3600) % 60)

        if durationInHms.hours > 0 {
            return String(format: "%01d", durationInHms.hours) + ":" + String(format: "%02d", durationInHms.minutes) + ":" + String(format: "%02d", durationInHms.seconds)
        }
        return String(format: "%01d", durationInHms.minutes) + ":" + String(format: "%02d", durationInHms.seconds)
        
    }

}
