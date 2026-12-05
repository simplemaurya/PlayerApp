//
//  FollowListTableViewself.swift
//  MUVI-iOS
//
//  Created by Muvi on 10/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit

class FollowListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var posterImage: UIImageView!
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var view: UIView!
    @IBOutlet weak var numberOfFollowers: UILabel!
    
    @IBOutlet weak var followButton: UIButton!
    
    @IBOutlet weak var backGroundOfView: UIView!
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var followListModel: FollowListViewModel!{
        didSet{
            
            self.title.text = followListModel.title
            self.numberOfFollowers.text = followListModel.numberOfFollowers
            self.posterImage.backgroundColor = UIColor.gray
            if followListModel.posterImage.contains("/no-image."){
                
                self.posterImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    
                    self.posterImage.backgroundColor = UIColor.gray
                    self.posterImage.contentMode = UIView.ContentMode.scaleToFill
                })
                
            }
            else{
                self.posterImage.kf.setImage(with: URL(string: followListModel.posterImage), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        self.posterImage.backgroundColor = UIColor.gray
                        
                    }
                    else if image != nil {
                        
                      
                        self.posterImage.backgroundColor = UIColor.clear
                        self.posterImage.contentMode = UIView.ContentMode.scaleToFill
                    }
                })
            }
        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.clear
        self.title.textColor = UIColor.white
        self.title.font = UIFont.lblHeader()
        self.numberOfFollowers.textColor = UIColor.hintcolor()
        self.numberOfFollowers.font = UIFont.lblHeader()
        
        self.backgroundColor = UIColor.clear
        
        self.view.backgroundColor = UIColor.episodeCardColor()
        
        self.backgroundView?.backgroundColor = UIColor.appbackgroundColor()
        self.cardView.backgroundColor = UIColor.episodeCardColor()
        self.cardView.layer.cornerRadius = self.appD.cornerRadius
        self.cardView.clipsToBounds = true
        
        self.posterImage.backgroundColor = UIColor.gray
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        self.followButton.clipsToBounds = true
        self.followButton.setFATitleColor(color: UIColor(hex: "#ff0000", alpha: 1.0))
        self.followButton.setFAIcon(icon: .FAMinusCircle, iconSize: 30, forState: .normal)
        self.followButton.contentEdgeInsets = UIEdgeInsets(top: 5.0, left: 0.0, bottom: 5.0, right: 0.0)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        
    }
    
}
