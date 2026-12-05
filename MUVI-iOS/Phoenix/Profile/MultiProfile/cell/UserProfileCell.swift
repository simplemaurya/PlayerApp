//
//  UserProfileCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 22/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class UserProfileCell: UICollectionViewCell {
    @IBOutlet weak var avatarImage: UIImageView!
    
    @IBOutlet weak var greyView: UIImageView!
    @IBOutlet weak var profileName: UILabel!
    @IBOutlet weak var editButton: UIButton!
    var checkBtn:UIButton!
    
    @IBOutlet weak var profileBtn: UIButton!    
    @IBOutlet weak var profileNameBtn: UIButton!
    var profiletList: ProfileListModel!{
        didSet {
            print(profiletList.profileName!)
            print(profiletList.avatar ?? "")
            self.avatarImage.kf.setImage(with: URL(string: profiletList.avatar ?? ""), placeholder: UIImage(named: "default_avatar"), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
            self.profileName.text = profiletList.profileName ?? ""
        }
    } 
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.greyView.image = UIImage(named: "AudioOverlay")?.alpha(0.6)
        self.greyView.isHidden = true
               
        self.profileName.font = UIFont.lblBold().withSize(14)
        self.profileName.textColor = UIColor.textColor()
        
        checkBtn = UIButton(frame: CGRect(x: 0, y: 0, width: 25, height: 25))
        checkBtn.setImage(UIImage(named: "icon_tick"), for: .normal)
        checkBtn.layer.cornerRadius = checkBtn.frame.height/2
        checkBtn.backgroundColor = .buttonColor()
        checkBtn.tintColor = .textColor()
        self.addSubview(checkBtn)
        checkBtn.anchor(nil, left: nil, bottom: self.avatarImage.bottomAnchor, right: self.avatarImage.rightAnchor, topConstant: 0, leftConstant: 0, bottomConstant: 0, rightConstant: 0, widthConstant: 25, heightConstant: 25)
        checkBtn.isHidden = true
        // Initialization code
    }

}
