//
//  AvatarProfileCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 06/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class AvatarProfileCell: UICollectionViewCell {
    
    @IBOutlet weak var avatarImage: UIImageView!
    @IBOutlet weak var checkMark: UIButton!
    @IBOutlet weak var grayScaleView: UIView!
    
    var avatarList: AvatarListModel!{
        didSet {
            self.avatarImage.kf.setImage(with: URL(string: avatarList.avatarUrl ?? ""), placeholder: nil, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.checkMark.setImage(UIImage(named: "icon_tick"), for: .normal)
        checkMark.tintColor = UIColor.textColor()
        checkMark.backgroundColor = UIColor.buttonColor()
        self.checkMark.layer.cornerRadius = self.checkMark.bounds.height/2
        // Initialization code
    }
}
