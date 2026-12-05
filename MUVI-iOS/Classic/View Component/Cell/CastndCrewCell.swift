//
//  CastndCrewCell.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 10/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
class CastndCrewCell: UICollectionViewCell
{
    
    @IBOutlet weak var castView: UIView!
    
   // @IBOutlet weak var castName: UITextView!
    @IBOutlet var castName: UILabel!
    @IBOutlet var cast: UILabel!
    @IBOutlet var castImage: UIImageView!
    @IBOutlet weak var leadingName: NSLayoutConstraint!
    @IBOutlet weak var leadingCast: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var castndCrewViewModel: CastViewModel! {
        didSet {
            self.castName.text = castndCrewViewModel.name.trimmingCharacters(in: .whitespaces)
            //self.castName.textColor = .buttonColor()
            self.castImage.isHidden = false
            self.castImage.backgroundColor = UIColor.gray
            self.cast.text = castndCrewViewModel.castDescription
            self.cast.font = UIFont.lblNormal()
            //self.cast.lineBreakMode = .byWordWrapping
            self.cast.numberOfLines = 2
            self.cast.textColor = .descriptionTextColor()
            self.castName.textColor = UIColor.textColor()
            
            self.castImage.backgroundColor = UIColor.gray
            self.castImage.layer.cornerRadius = self.appD.cornerRadius
            if castndCrewViewModel.celebrity_image.contains("/no-image.") {
                
                self.castImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.castImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.castImage.backgroundColor = UIColor.gray
                    self.castImage.contentMode = .scaleAspectFill
                    self.castImage.layer.cornerRadius = self.appD.cornerRadius
                    self.castImage.clipsToBounds = true
                })
            } else {
                self.castImage.kf.setImage(with: URL(string: castndCrewViewModel.celebrity_image), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    if let error = error {
                        print("Error: \(error)")
                        self.castImage.backgroundColor = UIColor.gray
                    }
                    else if image != nil {
                        self.castImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.castImage.contentMode = .scaleAspectFill
                        self.castImage.backgroundColor = UIColor.clear
                        self.castImage.layer.cornerRadius = self.appD.cornerRadius
                        self.castImage.clipsToBounds = true
                    }
                })
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.cast.textColor = UIColor.hintcolor()
        self.cast.font = UIFont.castText()
        self.castName.font = UIFont.lblHeader().withSize(18)
        self.castView.backgroundColor = UIColor.clear
        self.castName.textColor = UIColor.textColor()
        self.backgroundColor = UIColor.clear
    }
}
