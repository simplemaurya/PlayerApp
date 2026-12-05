//
//  SettingMenuCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit

class SettingMenuCell: UITableViewCell {

    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var notificationSwitch: UISwitch!
    @IBOutlet weak var settingMenuTitle: UILabel!
    @IBOutlet weak var settingMenuHintText: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.notificationSwitch.onTintColor = UIColor.buttonColor()
        //self.notificationSwitch.tintColor = UIColor.buttonColor()
        
        self.notificationSwitch.layer.borderWidth = 1
        self.notificationSwitch.layer.borderColor = UIColor.white.cgColor
        self.notificationSwitch.layer.cornerRadius = 16
        
        self.settingMenuTitle.textColor = UIColor.textColor()
        self.settingMenuTitle.font = UIFont.optionMenu()
        
        
        self.settingMenuHintText.textColor = UIColor.hintcolor()
        self.settingMenuHintText.font = UIFont.optionMenu().withSize(14)
        
        
        self.contentView.backgroundColor = UIColor.clear
        self.bottomView.backgroundColor = .hintcolor()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
