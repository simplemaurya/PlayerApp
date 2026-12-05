//
//  PhoenixDetailsPageHeaderCell.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 04/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
class PhoenixDetailsPageHeaderCell: UITableViewCell
{
    @IBOutlet weak var headerImage: UIImageView!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var btnWatchNow: UIButton!
    @IBOutlet weak var gradientOverlay: UIImageView!
    @IBOutlet weak var preOrderMsg: UILabel!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var btnSeasonName: UIButton!
    @IBOutlet weak var posterImage: UIImageView!
    @IBOutlet weak var defaultPosterImage: UIImageView!
    @IBOutlet weak var downloadView: UIView!
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    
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
    var delegate: PhoenixHeaderCellDelegate?
    
    //Season Name
    var seasonName: String? {
        didSet {
            self.setSeasonNameAndEpisodeName()
        }
    }
    
    
    //Episode Name
    var episodeName: String? {
        didSet {
            self.setSeasonNameAndEpisodeName()
        }
    }
    
    var isHideDownloadBtn: Bool = true {
        didSet {
            self.downloadView.isHidden = isHideDownloadBtn ? true : false
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.preOrderMsg.layer.cornerRadius = 5.0
        self.preOrderMsg.clipsToBounds = true
        preOrderMsg.font = UIFont.showLabel().withSize(13)
        self.btnWatchNow.titleLabel?.font = UIFont.regidter_btn().withSize(14)
        self.btnSeasonName.isHidden = true
        btnBack.tintColor = UIColor.textColor()
        self.backgroundColor = UIColor.appbackgroundColor()
        self.headerImage.backgroundColor = UIColor.clear
        self.gradientOverlay.tintColor = UIColor.appbackgroundColor()
        self.gradientOverlay.isHidden = false
        self.btnBack.isHidden = true
        
        playButton.backgroundColor = UIColor.appbackgroundColor()
        playButton.layer.cornerRadius = playButton.frame.height/2
        playButton.layer.masksToBounds = true
        playButton.setImage(UIImage(named: "play_button_icon"), for: .normal)
        playButton.tintColor = UIColor.buttonColor()
        
        self.posterImage.backgroundColor = .placeHolderColor()
        self.posterImage.layer.cornerRadius = 6.0
        self.posterImage.clipsToBounds = true
        self.posterImage.isHidden = true
        self.defaultPosterImage.isHidden = true
        
        //Download
        self.setDownloadBtn()
    }
    
    func setDownloadBtn() {
        //Download View
        self.downloadView.isHidden = true
        self.downloadView.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        self.downloadView.layer.cornerRadius = self.downloadView.frame.height / 2
        self.downloadView.layer.masksToBounds = true
        
        //Download Button
        self.downloadButton.isHidden = false
        self.downloadButton.backgroundColor = .clear
        self.downloadButton.layer.backgroundColor = UIColor.clear.cgColor
        self.downloadButton.progressTextColor = .clear
        self.downloadButton.downloadImageView.backgroundColor = .clear
        self.downloadButton.progressColor = .clear
        self.downloadButton.outlineColor = .clear
        self.downloadButton.downloadImageColor = UIColor.textColor()
        self.downloadButton.progress = 0.0
        self.downloadButton.percentageLabel.isHidden = true
        self.downloadButton.downloadImageView.frame = CGRect(x: 0, y: 0, width: (self.downloadButton.bounds.width), height: (self.downloadButton.bounds.height))
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        aspectConstraint = nil
        aspectRation = nil
    }
    
    func setSeasonNameAndEpisodeName(){
        self.btnSeasonName.setTitle("\(self.seasonName?.safeDisplay ?? "")  • \(self.episodeName?.safeDisplay ?? "")".uppercased(), for: .normal)
        self.btnSeasonName.titleLabel?.font = UIFont.lblBold().withSize(14)
    }
    
    
    func setCustomImage(posterUrl : String) {
            if self.aspectRation != nil{
                self.aspectConstraint = self.aspectRation
            }
            else{
                print("posterUrl", posterUrl)
                guard let fileUrl = URL(string: posterUrl) else {
                    //Invalid URL
                    return
                }
                
                if let nsd = try? Data(contentsOf: fileUrl), let image = UIImage(data: nsd) {
                        
                
                //let fileUrl = NSURL(string: posterUrl )
                //let nsd = NSData(contentsOf: fileUrl! as URL)
                
                //if nsd != nil{
                    
                //let image = UIImage(data: nsd as Data)
                    
                    let aspect = image.size.width / image.size.height
                    
                    let constraint = NSLayoutConstraint(item: self.headerImage!, attribute: NSLayoutConstraint.Attribute.width, relatedBy: NSLayoutConstraint.Relation.equal, toItem: self.headerImage, attribute: NSLayoutConstraint.Attribute.height, multiplier: aspect, constant: 0.0)
                    constraint.priority = UILayoutPriority(rawValue: 999)
                    
                    self.aspectRation = constraint
                    self.aspectConstraint = self.aspectRation
                    
                    
                    DispatchQueue.main.async(execute: { () -> Void in
                        
                        self.headerImage.kf.setImage(with: URL(string: posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            
                            self.delegate?.updateTableView(noImage: false)
                        })
                        self.headerImage.kf.setImage(with: URL(string: posterUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                            self.headerImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            self.headerImage.contentMode = .scaleAspectFill
                            self.delegate?.updateTableView(noImage: false)
                        })
                    })
                }
            }
        }
       
    }
    


public protocol PhoenixHeaderCellDelegate{
    func updateTableView(noImage : Bool)
}
