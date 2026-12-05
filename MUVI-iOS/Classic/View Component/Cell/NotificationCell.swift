//
//  NotificationCell.swift
//  PeriStream
//
//  Created by Muvi Entertainment on 28/04/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class NotificationCell: UITableViewCell {
    
    @IBOutlet weak var noti_label: UILabel!
    
    @IBOutlet weak var sideView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
        noti_label.lineBreakMode = NSLineBreakMode.byWordWrapping // Label outlet
        noti_label.numberOfLines = 0
        self.sideView.backgroundColor = UIColor.buttonColor()
        self.backgroundColor = UIColor.appbackgroundColor()
        noti_label.textColor = UIColor.textColor()
        noti_label.backgroundColor = UIColor.appbackgroundColor()
        // Initialization code
    }
}
