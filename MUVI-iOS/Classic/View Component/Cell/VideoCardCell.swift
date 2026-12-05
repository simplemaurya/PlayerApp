//
//  VideoCardCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/10/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit
class VideoCardCell : UITableViewCell{
    
    @IBOutlet weak var videocardview: UIView!
    @IBOutlet weak var questionName: UILabel!
    @IBOutlet weak var answerButton: UIButton!
    @IBOutlet weak var responceName: UILabel!
    
    @IBOutlet weak var responceNametwo: UILabel!
    @IBOutlet weak var answerButtontwo: UIButton!
    
    @IBOutlet weak var bottomView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
       // videocardview.layer.cornerRadius = 8.0
//        self.bottomView.backgroundColor = UIColor.init(hex: "#525151", alpha: 0.2)
        self.answerButton.tintColor = UIColor.init(hex: "#ffffff", alpha: 0.5)
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
}
