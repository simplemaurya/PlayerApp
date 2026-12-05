//
//  PhoenixBannerCategoryCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 11/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PhoenixBannerCategoryCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var bannerAspectRatio: NSLayoutConstraint!
    @IBOutlet weak var imageBanner: UIImageView!
    @IBOutlet weak var appNameLabel: UILabel!
    @IBOutlet weak var gradient: UIImageView!
    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var appNameLabelButtom: UILabel!
    @IBOutlet weak var maturityRatingLabel : UILabel!
    
    @IBOutlet weak var contentPartnerName: UILabel!
    
    @IBOutlet weak var contentPartnerImgview: UIImageView!
    
    @IBOutlet weak var noOfViews: UILabel!
    
    @IBOutlet weak var bannerView: UIView!
    
    @IBOutlet weak var contentPartnerView: UIView!
    
    //this view will be visible when contentpartnerwillbehidden to manage the cellsize
    @IBOutlet weak var alternativeContentPartnerView: UIView!
    @IBOutlet weak var freeTag: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        imageBanner.layer.cornerRadius = 4.0
        imageBanner.layer.masksToBounds = true
        contentPartnerImgview.layer.cornerRadius = contentPartnerImgview.frame.size.height/2
        contentPartnerImgview.layer.masksToBounds = true
        contentPartnerImgview.backgroundColor = UIColor.placeHolderColor()
        contentPartnerImgview.layer.borderColor = UIColor.textColor().cgColor
        contentPartnerImgview.layer.borderWidth = 2
        imageBanner.clipsToBounds = true
        //playIcon.setFAIconWithName(icon: .FAPlayCircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        playIcon.backgroundColor = UIColor.appbackgroundColor()
        playIcon.image = UIImage(named: "play_button_icon")
        playIcon.tintColor = UIColor.buttonColor()
        playIcon.layer.cornerRadius = playIcon.frame.height/2
        
        appNameLabel.font = UIFont.normalText().withSize(13)
        appNameLabel.numberOfLines = 2
        
        contentPartnerName.font = UIFont.normalText().withSize(13)
        contentPartnerName.textColor = .textColor()
        noOfViews.font = UIFont.normalText().withSize(11)
        noOfViews.textColor = .placeHolderColor()
        
    }
}
