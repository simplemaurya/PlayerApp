//
//  FourthCell.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 04/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
class FourthCell: UICollectionViewCell
{
    @IBOutlet weak var label: UILabel!
    
    @IBOutlet weak var gradiant: UIImageView!
    @IBOutlet weak var image: UIImageView!
    
    let playIconOnCell = UIImageView()
    
    @IBOutlet weak var viewAllView: UIView!
    @IBOutlet weak var viewAllLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        //self.label.highlightedTextColor = UIColor.white
        self.label.textColor = .white
        self.label.font = UIFont.lblNormal()
        self.image.layer.cornerRadius = 8.0
        self.image.layer.masksToBounds = true
        self.image.clipsToBounds = true
        
        /// Created programmatically, so that it will reflect everywhere used
        self.playIconOnCell.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        self.playIconOnCell.isHidden = true
        self.playIconOnCell.isUserInteractionEnabled = true
        self.playIconOnCell.setFAIconWithName(icon: .FAPlayCircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        self.playIconOnCell.backgroundColor = .clear
        self.addSubview(self.playIconOnCell)
        
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.playIconOnCell.center = CGPoint(x: self.bounds.size.width/2, y: self.bounds.size.height/2)
        self.blurViewAllImage()
    }
    
    func blurViewAllImage() {
        
        let img = UIImageView(frame: viewAllView.bounds)
        img.image = UIImage(named: "blurry.jpg")
        viewAllView.addSubview(img)
        
        let darkBlur = UIBlurEffect(style: .regular)
        let blurView = UIVisualEffectView(effect: darkBlur)
        blurView.frame = img.bounds
        blurView.alpha = 0.9
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        img.addSubview(blurView)
        img.contentMode = .scaleAspectFill
        
        viewAllView.bringSubviewToFront(viewAllLabel)
    }
}
