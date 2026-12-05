//
//  Offlineself.swift
//  Gianttest
//
//  Created by Muvi on 26/12/16.
//  Copyright © 2016 Arun. All rights reserved.
//

import Foundation
import UIKit
class OfflineCell:UITableViewCell
{
    @IBOutlet weak var fileSize: UILabel!
    @IBOutlet weak var names: UILabel!
    
    @IBOutlet weak var numOfEpisode: UILabel!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var cross: UIButton!
    
    var offlineData: OfflineDataModel!{
        didSet{

            self.fileSize.text = MuviDownloadUtility.contentDataSize(contentLength: Int64(offlineData.fileSize) ?? 0)
            self.fileSize.font = UIFont.lblNormal()

            self.names.text = offlineData.playerData.parentContentName
            self.names.font = UIFont.lblNormal()

            
            if (offlineData.posterImage.contains("/no-image.")) ||   (offlineData.posterImage == ""){
                self.images.backgroundColor = UIColor.gray
            }
            else{
                
                self.images.image = UIImage(contentsOfFile: offlineData.posterImage)
                self.images.contentMode = .scaleAspectFill
            }
            
            self.numOfEpisode.isHidden = !(offlineData.isParent == "1" || offlineData.isParent == "2")
            self.numOfEpisode.text = "\(offlineData.seasonData?.count ?? 0) \(UserDefaults.standard.string(forKey: "episodes") ?? "Epiosde(s)")"
            self.numOfEpisode.font = UIFont.lblNormal()

            if (offlineData.isParent == "1") || (offlineData.isParent == "2"){
                self.cross.setFAText(prefixText: "", icon: .FAAngleRight,
                postfixText: "  " + "", size: 30, forState: .normal)
                self.cross.setFATitleColor(color: .buttonColor())
                self.cross.setImage(UIImage(), for: .normal)
            }else{
                self.cross.setFAText(prefixText: "", icon: nil,
                postfixText: "", size: nil, forState: .normal)
                self.cross.setImage(UIImage(named: "tharsh"), for: .normal)
            }
        }
    }
    
    var offlineEpisodeData: OfflineDataModel!{
        didSet{

            self.fileSize.text = MuviDownloadUtility.contentDataSize(contentLength: Int64(offlineEpisodeData.fileSize) ?? 0)
            self.fileSize.font = UIFont.lblNormal()

            self.names.text = offlineEpisodeData.playerData.childContentName
            self.names.font = UIFont.lblNormal()
            
            if (offlineEpisodeData.posterImage.contains("/no-image.")) ||   (offlineEpisodeData.posterImage == ""){
                self.images.image = UIImage()
                self.images.backgroundColor = UIColor.gray
            }
            else{
                
//                if offlineEpisodeData.playerData.contentTypesID == "1"{
//                    self.images.image = UIImage(contentsOfFile: offlineEpisodeData.)
//
//                }
                self.images.image = UIImage(contentsOfFile: offlineEpisodeData.posterImage)
                self.images.contentMode = .scaleAspectFill
            }
            
            self.numOfEpisode.isHidden = true
            self.cross.setImage(UIImage(named: "tharsh"), for: .normal)
        }
    }
    

    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.names.textColor = UIColor.textColor()
        self.numOfEpisode.textColor = UIColor.textColor()
        self.fileSize.textColor = UIColor.textColor()
        self.images.backgroundColor = UIColor.gray
    }
}
