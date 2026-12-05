//
//  AudioTableViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 16/06/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class AudioTableViewCell: UITableViewCell {

    @IBOutlet weak var singerName: UILabel!
    @IBOutlet weak var songName: UILabel!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var imageWidth: NSLayoutConstraint!
    
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.images.layer.cornerRadius = CGFloat(self.appd.imageCornorRadioud)
//        self.imageWidth.constant = 50
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
