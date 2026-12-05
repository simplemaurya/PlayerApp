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
        
    @IBOutlet weak var downloadButton: ACPDownloadView!
    @IBOutlet weak var gradientImage: UIImageView!
    var appd = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.bottomView.backgroundColor = UIColor.textColor()
        self.ganre.textColor = UIColor.textColor()
        self.images.layer.cornerRadius = CGFloat(self.appd.imageCornorRadioud)
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func updateCellForRowAtIndexPath(_ indexPath : IndexPath, progress : Float, status: String) {
        
        //        if status == "Pause"{
        //            self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
        //        }
        //        else if status == "Finish"{
        //           self.downloadButton.isHidden = true
        //        }
        //        else{
        if status == "cancel"{
            self.downloadButton.setIndicatorStatus(ACPDownloadStatus.none)
        }
        else{
            if progress < 1.0{
                self.downloadButton.setIndicatorStatus(ACPDownloadStatus.running)
                print("DownloadButtonProgress:-\(indexPath.row) \(progress)")
                self.downloadButton.setProgress(progress, animated: true)
                
            }
            else{
                self.downloadButton.isHidden = true
            }
        }
        
        // }
        
        
    }
}
