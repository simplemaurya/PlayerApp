//
//  PlayListCells.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 11/12/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import UIKit

class PlayListCells: UITableViewCell {

    @IBOutlet weak var optionButton: UIButton!
    @IBOutlet weak var ganre: UILabel!
    @IBOutlet weak var songName: UILabel!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var bottomView: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.bottomView.backgroundColor = UIColor.textColor()
//        self.images.frame = CGRect(x: 8, y: 18, width: 15, height: 20)
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        
    }
    
}

