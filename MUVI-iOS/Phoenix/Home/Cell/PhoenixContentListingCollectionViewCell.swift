//
//  PhoenixContentListingCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 01/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//
import Foundation
import UIKit
import Muvi6APISDK

class PhoenixContentListingCollectionViewCell: UICollectionViewCell {
    
    //MARK: - IBOutlets and Variables
    
    @IBOutlet weak var contentPosterImage: UIImageView!
    
    @IBOutlet weak var contentTitleLabel: UILabel!
    
    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var posterView: UIView!
    @IBOutlet weak var contentPartnerDetailView: UIView!
    @IBOutlet weak var partnerImageView: UIImageView!
    @IBOutlet weak var contentTitleLabelButtom: UILabel!
    @IBOutlet weak var contentpartnerName: UILabel!
    @IBOutlet weak var viewLabel: UILabel!
    @IBOutlet weak var freeTag: UIButton!
    
  @IBOutlet weak var progressView: UIProgressView!
  @IBOutlet weak var recentWatchContentName: UILabel!
  @IBOutlet weak var recentWatchContentDuration: UILabel!
  
  var recentlyWatchedSection = false
  let contentListModel = ContentListingViewModel()
  
  var fromShorts = false
  
  let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    
    var viewAllModel: ViewAllViewModel! {
        didSet {
            self.contentTitleLabel.isHidden = true
            self.contentTitleLabel.numberOfLines = 2
            self.contentTitleLabel.text = self.viewAllModel.name
            self.contentTitleLabel.font = UIFont.lblNormal()
            self.contentTitleLabel.textColor = UIColor.textColor()
            self.contentTitleLabelButtom.text = self.viewAllModel.name
            self.contentTitleLabelButtom.font = UIFont.lblNormal()
            self.contentTitleLabelButtom.textColor = UIColor.textColor()
            self.contentTitleLabelButtom.isHidden = true
            if targetName == "Starrrt App" || targetName == "Dambe Warriors" || targetName == Target.Chilling{
                self.contentTitleLabelButtom.numberOfLines = 2
                self.contentTitleLabelButtom.isHidden = false
            }
            
            if self.targetName == "Starrrt App"{
                self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                self.contentPosterImage.contentMode = .scaleAspectFill
            }else{
                self.contentPosterImage.backgroundColor = UIColor.gray
            }
          
          if self.recentlyWatchedSection{
            self.recentWatchContentName.isHidden = false
            self.recentWatchContentDuration.isHidden = false
            self.progressView.isHidden = false
            self.playIcon.isHidden = false
           
            let progress = Double(self.viewAllModel.watchPercentage ?? 0)/100

            self.progressView.progress = Float(progress)
            self.recentWatchContentName.text = self.contentListModel.formatContentName(viewAllModel: self.viewAllModel)
            let (hours,min,sec) = self.contentListModel.calculateLeftDuration(viewAllModel: self.viewAllModel)
            if hours > 0 {
              self.recentWatchContentDuration.text = "\(hours)h \(min)m left"
              } else if min > 0{
                self.recentWatchContentDuration.text = "\(min)m left"
              }else if sec > 0{
                self.recentWatchContentDuration.text = "1m left"
              }else{
                self.recentWatchContentDuration.text = ""
              }
            if viewAllModel.contentAssetType == 4 || viewAllModel.contentAssetType == 8 || fromShorts
            {
              self.progressView.isHidden = true
              self.recentWatchContentDuration.text = ""
              self.recentWatchContentDuration.isHidden = self.fromShorts ? true : false
            }
          }else{
            self.recentWatchContentName.isHidden = true
            self.recentWatchContentDuration.isHidden = true
            self.progressView.isHidden = true
           
          }
          
            //self.contentPosterImage.layer.backgroundColor = UIColor.gray.cgColor
            DispatchQueue.main.async(execute: {
                if self.viewAllModel.poster_url!.contains("/no-image.") {
                    self.contentPosterImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), progressBlock: nil, completionHandler: {
                        image, error, cacheType, imageURL in
                        self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.contentPosterImage.contentMode = .scaleAspectFill
                        
                        self.contentTitleLabel.isHidden = false
                        if self.targetName == "Starrrt App"{
                            self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                            self.contentPosterImage.contentMode = .scaleAspectFill
                        }else{
                            self.contentPosterImage.backgroundColor = UIColor.gray
                        }
                      if self.recentlyWatchedSection{
                        self.contentTitleLabel.isHidden = true
                      }
                    })
                } else {
                    self.contentPosterImage.kf.setImage(with: URL(string: self.viewAllModel.poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
                        image, error, cacheType, imageURL in
                        if let error = error {
                            print("Error: \(error)")
                            
                            self.contentTitleLabel.isHidden = false
                            if self.targetName == "Starrrt App"{
                                self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                                self.contentPosterImage.contentMode = .scaleAspectFill
                            }else{
                                self.contentPosterImage.backgroundColor = UIColor.gray
                            }
                        } else if image == nil {
                            
                            self.contentTitleLabel.isHidden = false
                            if self.targetName == "Starrrt App"{
                                self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                                self.contentPosterImage.contentMode = .scaleAspectFill
                            }else{
                                self.contentPosterImage.backgroundColor = UIColor.gray
                            }
                        } else if image != nil {
                            self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            self.contentPosterImage.contentMode = .scaleAspectFill
                            self.contentPosterImage.backgroundColor = UIColor.clear
                        }
                      if self.recentlyWatchedSection{
                        self.contentTitleLabel.isHidden = true
                      }
                    })
                }
            })
        }
    }
    
    var contentList : ContentList! {
        didSet {
            self.recentWatchContentName.isHidden = true
            self.recentWatchContentDuration.isHidden = true
            self.progressView.isHidden = true
            self.contentTitleLabel.isHidden = true
            self.contentTitleLabel.numberOfLines = 2
            self.contentTitleLabel.text = self.contentList.contentName ?? ""
            self.contentTitleLabel.font = UIFont.lblNormal()
            self.contentTitleLabel.textColor = UIColor.textColor()
            
            self.contentTitleLabelButtom.text = self.contentList.contentName ?? ""
            self.contentTitleLabelButtom.font = UIFont.lblNormal()
            self.contentTitleLabelButtom.textColor = UIColor.textColor()
            self.contentTitleLabelButtom.isHidden = true
            if targetName == "Starrrt App" || targetName == "Dambe Warriors" || targetName == Target.Chilling{
                self.contentTitleLabelButtom.isHidden = false
            }
            self.contentPosterImage.layer.backgroundColor = UIColor.gray.cgColor
            DispatchQueue.main.async(execute: {
                if self.contentList.posters?.mobileApps?[0].fileUrl == "" || self.contentList.posters?.mobileApps?[0].fileUrl == nil {
                    self.contentPosterImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), progressBlock: nil, completionHandler: {
                        image, error, cacheType, imageURL in
                        self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                        self.contentPosterImage.contentMode = .scaleAspectFill
                        
                        self.contentTitleLabel.isHidden = false
                        if self.targetName == "Starrrt App"{
                            self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                            self.contentPosterImage.contentMode = .scaleAspectFill
                        }else{
                            self.contentPosterImage.backgroundColor = UIColor.gray
                        }
                        
                    })
                } else {
                    self.contentPosterImage.kf.setImage(with: URL(string: self.contentList.posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: {
                        image, error, cacheType, imageURL in
                        if let error = error {
                            print("Error: \(error)")
                            
                            if self.targetName == "Starrrt App"{
                                self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                                self.contentPosterImage.contentMode = .scaleAspectFill
                            }else{
                                self.contentPosterImage.backgroundColor = UIColor.gray
                            }
                            self.contentTitleLabel.isHidden = false
                        } else if image == nil {
                            
                            self.contentTitleLabel.isHidden = false
                            if self.targetName == "Starrrt App"{
                                self.contentPosterImage.image = UIImage(named: "noimageStarrt")
                                self.contentPosterImage.contentMode = .scaleAspectFill
                            }else{
                                self.contentPosterImage.backgroundColor = UIColor.gray
                            }
                        } else if image != nil {
                            self.contentPosterImage.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                            self.contentPosterImage.contentMode = .scaleAspectFill
                            self.contentPosterImage.backgroundColor = UIColor.clear
                        }
                    })
                }
            })
        }
    }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentPosterImage.layer.cornerRadius = 4.0
        self.contentPosterImage.layer.masksToBounds = true
        self.contentPosterImage.contentMode = .scaleAspectFill
        playIcon.backgroundColor = UIColor.appbackgroundColor()
        playIcon.image = UIImage(named: "play_button_icon")
        playIcon.tintColor = UIColor.buttonColor()
        playIcon.layer.cornerRadius = playIcon.frame.height/2
 //       self.playIcon.setFAIconWithName(icon: .FAPlaycircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        self.playIcon.isHidden = true
        //self.playIcon.backgroundColor = .clear
        
        partnerImageView.layer.backgroundColor = UIColor.gray.cgColor
        partnerImageView.layer.cornerRadius = partnerImageView.frame.size.height/2
        partnerImageView.layer.masksToBounds = true
        partnerImageView.layer.borderColor = UIColor.textColor().cgColor
        partnerImageView.layer.borderWidth = 2
        
        contentpartnerName.font = UIFont.normalText().withSize(13)
        contentpartnerName.textColor = .textColor()
        viewLabel.font = UIFont.normalText().withSize(11)
        viewLabel.textColor = .placeHolderColor()
        
        recentWatchContentName.font = UIFont.lblBold().withSize(13)
        recentWatchContentName.textColor = .textColor()
    
        recentWatchContentDuration.font = UIFont.normalText().withSize(12)
        recentWatchContentDuration.textColor = .descriptionTextColor()
    
        progressView.progressTintColor = UIColor.buttonColor()
        progressView.tintColor = UIColor.descriptionTextColor()
        
    }

}
