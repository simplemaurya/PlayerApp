//
//  PhoenixSeasonDetailsAudioTableViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 11/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixSeasonDetailsAudioTableViewCell: UITableViewCell {
    @IBOutlet weak var imgPoster: UIImageView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblDesc: UILabel!
    @IBOutlet weak var btnExpand: UIButton!
    @IBOutlet weak var btnDownload: MuviDownloadButton!
    
    @IBOutlet weak var freeTag: UIButton!
    @IBOutlet weak var currentPlayingIconImage: UIView!
    
    @IBOutlet weak var audioOverlayImage: UIImageView!
    var activityIndicator:NVActivityIndicatorView!
    let appD = UIApplication.shared.delegate as! AppDelegate

    @IBOutlet weak var audioEqualizerImage: UIImageView!
  
  @IBOutlet weak var audioPosterLeadingConstraint: NSLayoutConstraint!
  
    @IBOutlet weak var freeTagWidthConst: NSLayoutConstraint!
    
    var alloweLevel = 0
    var childContentDetails : ContentList? {
        didSet {
            self.lblTitle.text = childContentDetails?.contentName?.safeDisplay ?? ""
            self.lblTitle.textColor = UIColor.textColor()
            self.lblTitle.font = (MuviTemplate.shared.activeTemplate == .Raiden) ? UIFont.headerlable().withSize(15) : UIFont.lblBold().withSize(14)
            self.lblDesc.text = ContentSupport.shared.getSingerName(castDetails: childContentDetails?.castDetails ?? [CastDetails]()).safeDisplay
            self.lblDesc.textColor = UIColor.textColor()
            self.lblDesc.font = UIFont.lblNormal().withSize(12)
            //MARK: change when download is needed
            
            if self.fromAudioAdminPlaylist == true {
                self.btnDownload.isHidden =  self.appD.isOfflineDownloadEnabled ? false : true
            } else {
                if (childContentDetails?.offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled {
                    self.btnDownload.isHidden = false
                }
                else{
                    self.btnDownload.isHidden = true
                }
            }
            self.imgPoster.layer.backgroundColor = UIColor.clear.cgColor
            if self.childContentDetails?.posters?.mobileApps?[0].fileUrl == "" || self.childContentDetails?.posters?.mobileApps?[0].fileUrl == nil {
                self.imgPoster.image = UIImage(named: "default-aod-img")
                self.imgPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
//                self.audioEqualizerImage.isHidden = false
//                self.audioEqualizerImage.tintColor = UIColor.descriptionTextColor()
                self.imgPoster.contentMode = .scaleAspectFill
                self.imgPoster.layer.cornerRadius = 6
//                self.imgPoster.backgroundColor = UIColor.placeHolderColor()
                self.imgPoster.clipsToBounds = true
            } else {
                self.imgPoster.kf.setImage(with: URL(string: self.childContentDetails?.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
                    image, error, cacheType, imageURL in
                    self.imgPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
//                    self.audioEqualizerImage.isHidden = true
//                    self.audioEqualizerImage.tintColor = UIColor.descriptionTextColor()
                    self.imgPoster.contentMode = .scaleAspectFill
                    self.imgPoster.layer.cornerRadius = 6
//                    self.imgPoster.backgroundColor = UIColor.placeHolderColor()
                    self.imgPoster.clipsToBounds = true
                })
            }
        }
    }
    
    var fromAudioAdminPlaylist: Bool?
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // Reset button state to avoid reuse issues
        self.btnDownload.status = .download
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.clear
        self.btnExpand.tintColor  = UIColor.descriptionTextColor()
        self.currentPlayingIconImage.backgroundColor = UIColor.clear


        
        //Audio Equalizer Activity indicator
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: self.currentPlayingIconImage.frame.width,height: self.currentPlayingIconImage.frame.height)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect,  type: .audioEqualizer, color: UIColor.buttonColor())
        self.currentPlayingIconImage.addSubview(activityIndicator)
        self.audioOverlayImage.image = UIImage(named: "AudioOverlay")?.alpha(0.4)
        self.audioOverlayImage.contentMode = .scaleAspectFill
        self.audioOverlayImage.layer.cornerRadius = 6
        self.audioOverlayImage.layer.masksToBounds = true
        self.audioOverlayImage.isHidden = true
        self.audioEqualizerImage.contentMode = .scaleAspectFit
        self.audioEqualizerImage.image = UIImage(named: "IconEqualizerStop")
        self.audioEqualizerImage.tintColor = UIColor.buttonColor()
        self.audioEqualizerImage.isHidden = true
        
        //if MuviTemplate.shared.activeTemplate == .Raiden {
        self.btnDownload.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.btnDownload.bounds.width - 5), height: (self.btnDownload.bounds.height - 5))
        //}
    }
}
