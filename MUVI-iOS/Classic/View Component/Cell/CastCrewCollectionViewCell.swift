//
//  CastCrewCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by MUVI on 07/07/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class CastCrewCollectionViewCell: UICollectionViewCell
{
    
    @IBOutlet weak var imageSetInCollectionView: UIImageView!
    
    @IBOutlet weak var imageLabel: UILabel!
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
     let appD = UIApplication.shared.delegate as! AppDelegate
    var castCrewViewModel: CastCrewDetailsViewModel!{
        didSet{
            
            
            self.imageSetInCollectionView.backgroundColor = UIColor.gray
            self.imageLabel.font = UIFont.showLabel()
            
            if castCrewViewModel.poster_url!.contains("/no-image."){
                self.imageSetInCollectionView.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
                    
                    self.imageSetInCollectionView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.imageSetInCollectionView.backgroundColor = UIColor.gray
                    self.imageLabel.text = self.castCrewViewModel.posterName
                    self.imageSetInCollectionView.contentMode = .scaleAspectFit
                }
                
            }
            else{
                self.imageSetInCollectionView.kf.setImage(with: URL(string: castCrewViewModel.poster_url ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil) { (Image, error, CacheType, URL) in
                    if let error = error {
                        
                        print("Error: \(error)")
                        self.imageSetInCollectionView.backgroundColor = UIColor.gray
                        self.imageLabel.text = self.castCrewViewModel.posterName
                        
                    }
                    else if Image != nil {
                        self.imageSetInCollectionView.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.imageSetInCollectionView.backgroundColor = UIColor.clear
                        self.imageSetInCollectionView.contentMode = .scaleAspectFit
                        self.imageLabel.text = ""
                    }
                }
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.imageLabel.textColor = UIColor.textColor()
        self.contentView.layer.cornerRadius = self.appD.cornerRadius
        self.imageSetInCollectionView.layer.cornerRadius = self.appD.cornerRadius
        self.layer.cornerRadius = self.appD.cornerRadius
        self.contentView.clipsToBounds = true
        self.imageSetInCollectionView.clipsToBounds = true
        self.clipsToBounds = true
        self.backgroundColor = UIColor.clear
    }
    
}
