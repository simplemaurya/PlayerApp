//
//  PravachanDetailsCell.swift
//  MuviStudio
//
//  Created by Muvi Entertainment on 26/08/16.
//  Copyright © 2016 Muvi. All rights reserved.
//

import Foundation
import UIKit
import MZDownloadManager
class PravachanDetailsCell: UITableViewCell
{
    @IBOutlet weak var downloadButton: MuviDownloadButton!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var playEpisode: UIButton!
    
    @IBOutlet weak var pravachanTitles: UILabel!
    
    @IBOutlet weak var pravachanImage: UIImageView!
    
    @IBOutlet weak var episodeDetailsView: UIView!
   
    @IBOutlet weak var downloadCompleteButton: UIImageView!
    @IBOutlet weak var widthImage: NSLayoutConstraint!
    @IBOutlet weak var widthEpisode: NSLayoutConstraint!
    var appd : AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var episodeDetailsViewModel : EpisodeDetailsViewModel! {
        didSet{
            self.pravachanTitles.text = episodeDetailsViewModel.episode_title
            
            
            let sizeTxt = UserDefaults.standard.object(forKey: "CellSize") as? String ?? ""
            if sizeTxt == "Potrait"{
                self.widthImage.constant = 120
                self.widthEpisode.constant = 140
            }
            else{
                self.widthImage.constant = 164
                self.widthEpisode.constant = 180
            }
            
            let childMediaPublish = episodeDetailsViewModel.is_media_published
            let is_converted =  episodeDetailsViewModel.is_converted
            
            if is_converted == "1" && childMediaPublish == 1{
                self.playEpisode.isHidden = false
                self.playEpisode.setFAIcon(icon: .FAPlayCircle, iconSize: 45, forState: .normal)
                
            }
            else{
                self.playEpisode.isHidden = true
            }
            
            if episodeDetailsViewModel.poster_url!.contains("/no-image."){
                
                self.pravachanImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        if image != nil {
                            self.pravachanImage.backgroundColor = UIColor.clear
                            self.pravachanImage.contentMode = .scaleAspectFit
                            
                        }else{
                            self.pravachanImage.backgroundColor = UIColor.gray
                        }
                        
                        
                    }
                    else if image != nil {
                        self.pravachanImage.backgroundColor = UIColor.clear
                        self.pravachanImage.contentMode = .scaleAspectFit
                    }else{
                        self.pravachanImage.backgroundColor = UIColor.gray
                        self.pravachanImage.contentMode = .scaleAspectFit
                    }
                    
                })
                
            }
            else{
                self.pravachanImage.kf.setImage(with: URL(string: episodeDetailsViewModel.poster_url!), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        if image != nil {
                            self.pravachanImage.backgroundColor = UIColor.clear
                            self.pravachanImage.contentMode = .scaleAspectFit
                            
                        }else{
                            self.pravachanImage.backgroundColor = UIColor.gray
                        }
                        
                    }
                    else if image != nil {
                        self.pravachanImage.backgroundColor = UIColor.clear
                        self.pravachanImage.contentMode = .scaleAspectFit
                    }
                })
            }
            self.selectionStyle = .none
            
        }
    }
    var  episodeDetailsViewModel1 : AdminVideoPlaylistControlViewModel! {
        didSet{
            self.pravachanTitles.text = episodeDetailsViewModel1.title
            
            
            let sizeTxt = UserDefaults.standard.object(forKey: "CellSize") as? String ?? ""
            if sizeTxt == "Potrait"{
                self.widthImage.constant = 120
                self.widthEpisode.constant = 140
            }
            else{
                self.widthImage.constant = 164
                self.widthEpisode.constant = 180
            }
            
            
//            let childMediaPublish = episodeDetailsViewModel1.is_media_published
//            let is_converted =  episodeDetailsViewModel1.is_converted
//
//            if is_converted == "1" && childMediaPublish == 1{
                self.playEpisode.isHidden = false
              
                self.playEpisode.setFAIcon(icon: .FAPlayCircle, iconSize: 45, forState: .normal)
//            }
//            else{
//                self.playEpisode.isHidden = true
//            }
            
            if episodeDetailsViewModel1.poster.contains("/no-image."){
                
                self.pravachanImage.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    self.pravachanImage.backgroundColor = UIColor.gray
                    self.pravachanImage.contentMode = .scaleAspectFit
                })
                
            }
            else{
                self.pravachanImage.kf.setImage(with: URL(string: episodeDetailsViewModel1.poster), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                    if let error = error {
                        
                        print("Error: \(error)")
                        self.pravachanImage.backgroundColor = UIColor.gray
                        
                    }
                    else if image != nil {
                        self.pravachanImage.backgroundColor = UIColor.clear
                        self.pravachanImage.contentMode = .scaleAspectFit
                    }
                })
            }
            self.selectionStyle = .none
            
        }
    }
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
         super.setHighlighted(highlighted, animated: animated)
        self.playEpisode.setFATitleColor(color: UIColor.buttonColor())
        self.playEpisode.setFAIcon(icon: .FAPlayCircle, iconSize: 55, forState: .normal)
        self.playEpisode.accessibilityIdentifier = "play_centre"
        self.playEpisode.isUserInteractionEnabled = false
        self.pravachanTitles.font = UIFont.lblNormal()
        self.pravachanTitles.textColor = UIColor.white
        self.cardView.backgroundColor = UIColor.episodeCardColor()
        self.cardView.layer.cornerRadius = self.appd.cornerRadius
        self.pravachanImage.backgroundColor = UIColor.gray
        self.cardView.clipsToBounds = true
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.clear
        self.playEpisode.setFATitleColor(color: UIColor.buttonColor().withAlphaComponent(0.4))
        
    }
    
}
