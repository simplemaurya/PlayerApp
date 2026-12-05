//
//  HeaderCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 21/03/19.
//  Copyright © 2019 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class HeaderAudioCell: UITableViewCell {
    @IBOutlet weak var headerImage: UIImageView!
    @IBOutlet weak var headerGradientImage: UIImageView!
    @IBOutlet weak var favoriteButton: UIButton!
    @IBOutlet weak var playAllButton: UIButton!
    @IBOutlet weak var numberOfSongs: UILabel!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var titleText: UILabel!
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
        self.numberOfSongs.textColor = UIColor.trackNumber()
        self.numberOfSongs.text = ""
        self.titleText.numberOfLines = 0
        self.titleText.lineBreakMode = .byWordWrapping
        self.titleText.text = ""
        self.titleText.textColor = UIColor.whiteTitleColor()
        self.titleText.font = UIFont.showLabel()
        
        let tintableImage = UIImage(named: "overlay_grad")?.withRenderingMode(.alwaysTemplate)
        self.headerGradientImage.image = tintableImage
        self.headerGradientImage.tintColor = .appbackgroundColor()
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        aspectConstraint = nil
    }
    
    func setAudioBannerNoImage(image: UIImage) {
//        let aspect = image.size.width / image.size.height
//
//        let constraint = NSLayoutConstraint(item: self.headerImage!, attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: self.headerImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
//        constraint.priority = UILayoutPriority(rawValue: 999)
//
//        self.aspectRation = constraint
//        self.aspectConstraint = self.aspectRation
//        self.headerImage.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
//        self.headerImage.image = image
        
        let aspect = image.size.width / image.size.height
               
               let constraint = NSLayoutConstraint(item: self.headerImage!, attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: self.headerImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
               constraint.priority = UILayoutPriority(rawValue: 999)
               
               self.aspectRation = constraint
               self.aspectConstraint = self.aspectRation
               self.headerImage.backgroundColor = #colorLiteral(red: 0.8802546003, green: 0.8802546003, blue: 0.8802546003, alpha: 1)
               self.headerImage.image = image
               self.delegate?.updateTableView()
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
                               
                               
                           })
                           
                           
                       })
                       
                   }
            
        }
        
        
        
       
    }
}
