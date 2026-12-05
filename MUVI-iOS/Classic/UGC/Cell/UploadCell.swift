//
//  UploadCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 31/07/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
class UploadCell: UITableViewCell {
    
    @IBOutlet weak var posterImage: UIImageView!
    @IBOutlet weak var ContentName: UILabel!
    
    @IBOutlet weak var imageWidth: NSLayoutConstraint!
    @IBOutlet weak var imageHeight: NSLayoutConstraint!
    @IBOutlet weak var Editbtn: UIButton!
    @IBOutlet weak var Sharebtn: UIButton!
    @IBOutlet weak var Deletebtn: UIButton!
    
    @IBOutlet weak var pendingLabel: UILabel!
    @IBOutlet weak var pendingView: UIView!
    @IBOutlet weak var liveButton: UILabel!
    @IBOutlet weak var ChangeVideobtn: UIButton!
    override func awakeFromNib() {
         super.awakeFromNib()
       
    }
    
    internal var aspectConstraint : NSLayoutConstraint? {
        didSet {
            if oldValue != nil {
                posterImage.removeConstraint(oldValue!)
            }
            if aspectConstraint != nil {
                posterImage.addConstraint(aspectConstraint!)
            }
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        aspectConstraint = nil
    }
    
    func setCustomImage(image : UIImage) {
        
        let aspect = image.size.width / image.size.height
        
        let constraint = NSLayoutConstraint(item: posterImage ?? "", attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: posterImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
        constraint.priority = UILayoutPriority(rawValue: 999)
        
        aspectConstraint = constraint
        
        posterImage.image = image
    }
}
