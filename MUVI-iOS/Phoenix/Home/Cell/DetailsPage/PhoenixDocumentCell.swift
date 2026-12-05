//
//  PhoenixSeasonDetailsAudioTableViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 11/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixDocumentCell: UITableViewCell {
    @IBOutlet weak var imgPoster: UIImageView!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblDesc: UILabel!
    @IBOutlet weak var btnDownload: MuviDownloadButton!
    @IBOutlet weak var btnExpand: UIButton!
    @IBOutlet weak var freeTag: UIButton!
    
    @IBOutlet weak var docIconBGView: UIView!
    var activityIndicator:NVActivityIndicatorView!
    let appD = UIApplication.shared.delegate as! AppDelegate

    @IBOutlet weak var documentImage: UIImageView!
  
  @IBOutlet weak var audioPosterLeadingConstraint: NSLayoutConstraint!
  
    @IBOutlet weak var freeTagWidthConst: NSLayoutConstraint!
    
    var alloweLevel = 0
    var childContentDetails : ContentList! {
        didSet {
            self.lblTitle.text = childContentDetails.contentName?.safeDisplay ?? ""
            self.lblTitle.textColor = UIColor.textColor()
            self.lblTitle.font = (MuviTemplate.shared.activeTemplate == .Raiden) ? UIFont.headerlable().withSize(15) : UIFont.lblBold().withSize(14)
           
            self.lblDesc.textColor = UIColor.descriptionTextColor()
            self.lblDesc.font = UIFont.lblNormal().withSize(12)
            if let fileExtension = childContentDetails.documentDetails?.fileName?.pathExtension{
                self.lblDesc.isHidden = false
                self.lblDesc.text = (fileExtension.uppercased()) + " " + LanguageTranslation.shared.getLangString(key: LanguageKey.DOCUMENT).safeDisplay
                
            }else{
                self.lblDesc.isHidden = true
            }
            //MARK: change when download is needed
      //      if (childContentDetails.offlineDownloadEnabled ?? false == true) && self.appD.isOfflineDownloadEnabled {
                self.btnDownload.isHidden = false
//            }
//            else{
//                self.btnDownload.isHidden = true
//            }
            self.imgPoster.layer.backgroundColor = UIColor.clear.cgColor
            if self.childContentDetails.posters?.mobileApps?[0].fileUrl == "" || self.childContentDetails.posters?.mobileApps?[0].fileUrl == nil {
                self.imgPoster.image = nil
                self.docIconBGView.isHidden = false
                self.documentImage.isHidden = false
                
            } else {
                self.imgPoster.kf.setImage(with: URL(string: self.childContentDetails.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
                    image, error, cacheType, imageURL in
                    self.imgPoster.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                   

                    self.imgPoster.contentMode = .scaleAspectFill
                    self.imgPoster.layer.cornerRadius = 6

                    self.imgPoster.clipsToBounds = true
                    
                    self.docIconBGView.isHidden = true
                    self.documentImage.isHidden = true
                })
            }
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // Reset button state to avoid reuse issues
        self.btnDownload.status = .download
    }
  
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.clear
        self.docIconBGView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        self.docIconBGView.layer.cornerRadius = 6
        self.docIconBGView.layer.masksToBounds = true
        self.documentImage.contentMode = .scaleAspectFit
        self.documentImage.image = UIImage(named: "doc_icon")
        self.documentImage.tintColor = UIColor.buttonColor()
     //   self.documentImage.isHidden = true
        self.btnDownload.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.btnDownload.bounds.width - 5), height: (self.btnDownload.bounds.height - 5))
        
    }
}
