//
//  ViewAllControllerCell.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 08/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
import Muvi6APISDK

class ViewAllControllerCell: UICollectionViewCell
{
 
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var image: UIImageView!
    @IBOutlet weak var gradient: UIImageView!
    
    let playIconOnCell = UIImageView()
    
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    let appD = UIApplication.shared.delegate as! AppDelegate 
    
    var viewAllModel: ViewAllViewModel! {
        didSet{
            self.gradient.isHidden = true
            
            self.label.isHidden = false
            self.label.numberOfLines = 2
            self.label.text = self.viewAllModel.name
            self.label.font = UIFont.btnViewAll()
            
            self.image.backgroundColor = UIColor.gray
            self.image.layer.cornerRadius = self.appD.cornerRadius
            self.image.layer.masksToBounds = true
            self.image.clipsToBounds = true
            
            DispatchQueue.main.async(execute: { () -> Void in
                if self.viewAllModel.poster_url!.contains("/no-image.") {
                    
                    self.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.image.contentMode = .scaleAspectFill
                        self.image.backgroundColor = UIColor.gray
                    })
                }
                else{
                    self.image.kf.setImage(with: URL(string: self.viewAllModel.poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                        
                        if let error = error {
                            self.image.backgroundColor = UIColor.gray
                        }
                        else  if image == nil {
                            self.image.backgroundColor = UIColor.gray
                        }
                        else if image != nil {
                            self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            self.image.contentMode = .scaleAspectFill
                            self.image.backgroundColor = UIColor.clear
                            self.label.isHidden = true
                        }
                    })
                }
            })
            
            
        }
    }

    var watchHistoryModel: WatchHistoryViewModel! {
        didSet {
            self.label.isHidden = true
            self.gradient.isHidden = true
            self.label.textColor = UIColor.init(hex: "ffffff", alpha: 1.0)
            self.image.backgroundColor = UIColor.gray
         
            self.image.image = nil
            if watchHistoryModel.poster_url!.contains("/no-image.")  {
           
                self.image.kf.setImage(with: URL(string:""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.image.backgroundColor = UIColor.gray
                     self.label.isHidden = false
                    self.label.text = self.watchHistoryModel.name
                    self.image.contentMode = .scaleAspectFill
                })
            }
            else{
                self.image.kf.setImage(with: URL(string: watchHistoryModel.poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        self.image.backgroundColor = UIColor.gray
                         self.label.isHidden = false
                        self.label.text = self.watchHistoryModel.name
                        
                    }else  if image == nil {

                        self.image.backgroundColor = UIColor.gray
                        self.label.isHidden = false
                    
                        }
                    else if image != nil {
                        self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.image.backgroundColor = UIColor.clear
                        self.image.contentMode = .scaleAspectFill
                    }
                })
            }
          
            self.contentView.layer.cornerRadius = appD.cornerRadius
            self.contentView.clipsToBounds = true
            
            
        }
    }
    var searchViewModel: SearchModelData! {
        didSet {
          
            self.gradient.isHidden = true
            self.label.text = searchViewModel.movieName
            self.label.font = UIFont.btnViewAll()
            self.label.textColor = UIColor.white
            self.image.backgroundColor = UIColor.gray
            
            if (searchViewModel.posterImage.contains("/no-image.") || (searchViewModel.posterImage == ""))
            {
            
                self.image.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                    self.image.backgroundColor = UIColor.gray
                    self.image.contentMode = .scaleAspectFill
                    self.label.isHidden = false
                })
                
            }
            else{
                
                self.image.kf.setImage(with: URL(string: searchViewModel.posterImage), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    if let error = error {
                        print("Error: \(error)")
                        self.image.backgroundColor = UIColor.gray
                        self.label.isHidden = false
                    }
                    
                    else if image == nil {
                        self.image.backgroundColor = UIColor.gray
                        self.label.isHidden = false
                    }
                    
                    else {
                        self.image.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.image.backgroundColor = UIColor.clear
                        self.image.contentMode = .scaleAspectFill
                        self.label.isHidden = true
                    }
                   
                })
            }
         
            self.contentView.layer.cornerRadius = self.appD.cornerRadius
            self.contentView.clipsToBounds = true
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.label.font = UIFont.btnViewAll()
        
        /// Created programmatically, so that it will reflect everywhere used
        self.playIconOnCell.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        self.playIconOnCell.isHidden = true
        self.playIconOnCell.setFAIconWithName(icon: .FAPlayCircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        self.playIconOnCell.backgroundColor = .clear
        self.addSubview(self.playIconOnCell)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.playIconOnCell.center = CGPoint(x: self.bounds.size.width/2, y: self.bounds.size.height/2)
    }
    
}
