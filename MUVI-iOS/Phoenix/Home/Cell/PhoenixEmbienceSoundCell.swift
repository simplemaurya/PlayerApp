//
//  PhoenixEmbienceSoundCell.swift
//  MUVI-iOS
//
//  Created by Piyush  Naranje on 15/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK


class PhoenixEmbienceSoundCell: UICollectionViewCell {
    
    
    @IBOutlet weak var bgView: UIView!
    
    @IBOutlet weak var imgSoundWave: UIImageView!
    
    @IBOutlet weak var lblTtitle: UILabel!
    
    @IBOutlet weak var btnPlay: UIButton!
    
    @IBOutlet weak var img_selected: UIImageView!
    
    
    var firstIndex : Bool = false
    var playCallBack : (()->())?
    
    var objSoundScape : ContentList? {
            didSet {
                if firstIndex {
                    lblTtitle.text = "No ambience"
                }else{
                    if self.objSoundScape?.posters?.mobileApps?.count ?? 0 > 0{
                        if let posterImage = self.objSoundScape?.posters?.mobileApps?.first?.fileUrl , posterImage != "" {
                            imgSoundWave.kf.setImage(with: URL(string:posterImage), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in

                                if let error = error {

                                    print("Error: \(error)")
                                    self.imgSoundWave.backgroundColor = UIColor.gray
                                }else  if image == nil {

                                    self.imgSoundWave.backgroundColor = UIColor.gray
                                } else {
                                    self.imgSoundWave.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                                    self.imgSoundWave.contentMode = .scaleAspectFill
                                    self.imgSoundWave.backgroundColor = UIColor.gray
                                }
                            })
                        }else{
                            self.imgSoundWave.image = UIImage(named: "sound_waves")
                        }
                    }else{
                        self.imgSoundWave.image = UIImage(named: "sound_waves")
                    }
                    lblTtitle.text = objSoundScape?.contentName ?? ""
                }
                if firstIndex{
                    self.imgSoundWave.image = UIImage(named: "sound_waves")
                }
               
            }
        }
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        
    }
    func setupUI(){
        
        self.btnPlay.tintColor = UIColor.buttonColor()
        
    }
    
    
    @IBAction func btnActionPlay(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        
        self.playCallBack?()
        
    }
    
    
}
