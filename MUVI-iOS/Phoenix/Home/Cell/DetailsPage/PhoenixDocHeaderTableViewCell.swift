//
//  PhoenixAudioHeaderTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 19/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Foundation

class PhoenixDocHeaderTableViewCell: UITableViewCell {
    
    
    //MARK: - IbOutlets and Variables
    
    @IBOutlet weak var headerImage: UIImageView!
    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var gradientOverlayImage: UIImageView!
    @IBOutlet weak var docPosterImage: UIImageView!
    @IBOutlet weak var docDefaultImage: UIImageView!
    @IBOutlet weak var previewButton: UIButton!
    
    @IBOutlet var posterView: UIView!
    
    var aspectRation :NSLayoutConstraint? = nil
    
    internal var aspectConstraint : NSLayoutConstraint? {
        didSet {
            if self.aspectRation != nil {
                self.headerImage.removeConstraint(self.aspectRation!)
            }
            if aspectConstraint != nil {
                self.headerImage.addConstraint(aspectConstraint!)
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
       
        self.backBtn.tintColor = UIColor.textColor()
        self.backgroundColor = UIColor.appbackgroundColor()
        self.gradientOverlayImage.tintColor = UIColor.appbackgroundColor()
        //self.blurImageBackground.backgroundColor = UIColor.clear
        self.backBtn.isHidden = true

        
        previewButton.backgroundColor = UIColor.placeHolderColor().withAlphaComponent(0.4)
        previewButton.layer.cornerRadius = previewButton.frame.height/2
        previewButton.layer.masksToBounds = true
        previewButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW), for: .normal)
        previewButton.setTitleColor(.textColor(), for: .normal)
        previewButton.titleLabel?.font = UIFont.lblNormal().withSize(12)
        
        self.posterView.backgroundColor = .clear
        self.posterView.layer.cornerRadius = 6.0
        self.posterView.clipsToBounds = true
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        aspectConstraint = nil
        aspectRation = nil
    }
    
    func setCustomImage(posterUrl : String) {
        if self.aspectRation != nil{
            self.aspectConstraint = self.aspectRation
        }
        else{
            let fileUrl = NSURL(string: posterUrl )
            let nsd = NSData(contentsOf: fileUrl! as URL)
            
            if nsd != nil{
                
                let image = UIImage(data: nsd! as Data)
                
                let aspect = image!.size.width / image!.size.height
                
                let constraint = NSLayoutConstraint(item: self.headerImage!, attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: self.headerImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
                constraint.priority = UILayoutPriority(rawValue: 999)
                
                self.aspectRation = constraint
                self.aspectConstraint = self.aspectRation
                
                
                DispatchQueue.main.async(execute: { () -> Void in
                    
                    self.headerImage.kf.setImage(with: URL(string: posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                      //  self.delegate?.updateTableView(noImage: false)
                    })
                    self.headerImage.kf.setImage(with: URL(string: posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        self.headerImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.headerImage.contentMode = .scaleAspectFill
                      //  self.delegate?.updateTableView(noImage: false)
                    })
                })
            }
        }
    }
}
