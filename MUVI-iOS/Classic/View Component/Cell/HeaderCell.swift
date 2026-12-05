//
//  HeaderCell.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 04/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
class HeaderCell: UITableViewCell
{
    @IBOutlet weak var fav_icon: UIButton!
    @IBOutlet weak var genreLabelHeight: NSLayoutConstraint!
    @IBOutlet weak var durationLabelTop: NSLayoutConstraint!
    @IBOutlet weak var genreLabelButtom: NSLayoutConstraint!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var playButtonKino: UIButton!
    @IBOutlet weak var headerImage: UIImageView!
    @IBOutlet weak var showLable: UILabel!
    @IBOutlet weak var genLable: UILabel!
    
    @IBOutlet weak var gradientOverlay: UIImageView!
    @IBOutlet weak var enabledView: UIView!
    @IBOutlet weak var rating: UILabel!
    @IBOutlet weak var trailerButton: UIButton!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var releaseDateLabel: UILabel!
    
    var aspectRation :NSLayoutConstraint? = nil
    
    var delegate: HeaderCellDelegate?
    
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
        
        self.trailerButton.titleLabel?.font = UIFont.trailerButton()
        self.trailerButton.layer.cornerRadius = 5.0
        self.trailerButton.clipsToBounds = true
        self.rating.font = UIFont.ratingFont()
        self.genLable.font = UIFont.genereLabel()
        self.backgroundColor = UIColor.appbackgroundColor()
        self.headerImage.backgroundColor = UIColor.clear
        
        let tintableImage = UIImage(named: "overlay_grad")?.withRenderingMode(.alwaysTemplate)
        self.gradientOverlay.image = tintableImage
        self.gradientOverlay.tintColor = .appbackgroundColor()
        
        
        self.playButton.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.4))
        self.playButtonKino.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.4))
        
    }
    
    
    override func prepareForReuse() {
        super.prepareForReuse()
        aspectConstraint = nil
    }
    
    func setNoImage(image: UIImage) {
        let aspect = image.size.width / image.size.height
        
        let constraint = NSLayoutConstraint(item: self.headerImage!, attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: self.headerImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
        constraint.priority = UILayoutPriority(rawValue: 999)
        
        self.aspectRation = constraint
        self.aspectConstraint = self.aspectRation
        self.headerImage.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
        self.headerImage.image = image
        self.delegate?.updateTableView()
    }
    
    func setCustomImage(posterUrl: String) {
        self.headerImage.kf.setImage(with: URL(string: posterUrl), placeholder: UIImage(named: "banner_preview"), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
            self.headerImage.contentMode = .scaleAspectFill
            
            guard let image = image else {
                self.headerImage.backgroundColor = .gray
                return
            }
            
            let aspect = image.size.width / image.size.height
            
            if !aspect.isNaN {
                let constraint = NSLayoutConstraint(item: self.headerImage!, attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: self.headerImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
                
                constraint.priority = UILayoutPriority(rawValue: 999)
                
                self.aspectRation = constraint
                self.aspectConstraint = self.aspectRation
                self.delegate?.updateTableView()
            }
        })
    }
    
}

public protocol HeaderCellDelegate{
    func updateTableView()
}
