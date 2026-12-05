//
//  ViewAllControllerCell.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 08/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
class FavouriteControllerCell: UICollectionViewCell
{
    
    @IBOutlet weak var gradient: UIImageView!
    
    @IBOutlet weak var removeFavBtn: UIButton!
    
    @IBOutlet weak var image: UIImageView!
    
    @IBOutlet weak var label: UILabel!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var favouriteViewModel: FavouriteViewModel! {
        didSet{
            self.label.isHidden = true
            self.gradient.isHidden = true
            self.label.text = favouriteViewModel.name
           
            self.image.backgroundColor = UIColor.gray
            if favouriteViewModel.poster_url!.contains("/no-image."){
               self.image.kf.setImage(with: URL(string:""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.image.backgroundColor = UIColor.gray
                    self.image.contentMode = .scaleAspectFit
                     self.label.isHidden = false
                })
                
            }else{
                
                self.image.kf.setImage(with: URL(string: favouriteViewModel.poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        self.image.backgroundColor = UIColor.gray
                        
                    }
                    else if image != nil {
                        
                        self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.image.backgroundColor = UIColor.clear
                        self.image.contentMode = .scaleAspectFit
                         self.label.isHidden = true
                    }
                })
                
            }
            
        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.image.layer.cornerRadius = self.appD.cornerRadius
        self.image.clipsToBounds = true
        self.label.font = UIFont.btnViewAll()
    }
}
