//
//  DetailsPageInfo.swift
//  MUVI-iOS
//
//  Created by Muvi on 21/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit

class DetailsPageInfo: UITableViewCell {
    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var view: UIView!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var censorRatingLabel: UILabel!
    @IBOutlet weak var relaseYearLabel: UILabel!
    
    @IBOutlet weak var followButton: UIButton!
    
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    @IBOutlet weak var genreAndfollowStackView: UIStackView!
    @IBOutlet weak var veiwTrailerButton: UIButton!
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.nameLabel.backgroundColor = UIColor.clear
        self.genreLabel.backgroundColor = UIColor.clear
        self.durationLabel.backgroundColor = UIColor.clear
        self.censorRatingLabel.backgroundColor = UIColor.clear
        self.relaseYearLabel.backgroundColor = UIColor.clear
        
        
        self.nameLabel.textColor = UIColor.textColor()
        self.genreLabel.textColor = UIColor.descriptionTextColor()//UIColor.hintcolor()//textColor()
        self.durationLabel.textColor = UIColor.descriptionTextColor()//UIColor.hintcolor()//textColor()
        self.censorRatingLabel.textColor = UIColor.hintcolor()//textColor()
        self.relaseYearLabel.textColor = UIColor.hintcolor()//textColor()
        
        
        self.nameLabel.text = ""
        self.genreLabel.text = ""
        self.durationLabel.text = ""
        self.censorRatingLabel.text = ""
        self.relaseYearLabel.text = ""
        
        
        self.nameLabel.font = UIFont.showLabel()//UIColor.textColor()
        self.genreLabel.font = UIFont.genereLabel()
        self.durationLabel.font = UIFont.ratingFont()
        self.censorRatingLabel.font = UIFont.ratingFont()
        self.relaseYearLabel.font = UIFont.ratingFont()
        
        
        self.veiwTrailerButton.backgroundColor = .buttonColor()//UIColor.buttonColor()
        self.veiwTrailerButton.titleLabel?.textColor = UIColor.buttonTextColor()
        self.veiwTrailerButton.titleLabel?.font = UIFont.trailerButton()
        self.veiwTrailerButton.layer.cornerRadius = self.appD.cornerRadius
        self.veiwTrailerButton.clipsToBounds = true
        
        self.followButton.backgroundColor = UIColor.buttonColor()
        self.followButton.titleLabel?.textColor = UIColor.buttonTextColor()
        self.followButton.titleLabel?.font = UIFont.trailerButton()
        self.followButton.layer.cornerRadius = self.appD.cornerRadius
        self.followButton.clipsToBounds = true
        
        self.backgroundColor = UIColor.appbackgroundColor()
        
        self.downloadButton.progressColor = UIColor.buttonColor()
        self.downloadButton.outlineColor = UIColor.textColor()
        self.downloadButton.progressTextColor = UIColor.textColor()
        self.downloadButton.downloadImageColor = UIColor.buttonColor()
        self.downloadButton.progress = 0.0
        self.downloadButton.downloadImage = UIImage(named: "download")
        self.downloadButton.downloadingImage = UIImage(named: "downloading")
        self.downloadButton.downloadCompleteImage = UIImage(named: "downloadComplete")
        self.downloadButton.showProgress = true
        self.downloadButton.percentageLabel.backgroundColor = UIColor.appbackgroundColor()

    }
    
    
}
