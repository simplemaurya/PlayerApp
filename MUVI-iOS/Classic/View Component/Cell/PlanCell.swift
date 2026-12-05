//
//  PlanCell.swift
//  MUVI-iOS
//
//  Created by admin on 21/11/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class PlanCell: UICollectionReusableView {
    
    
    @IBOutlet weak var time_frame: UILabel!
    
    @IBOutlet weak var discount: UILabel!
    
    @IBOutlet weak var currency: UILabel!
    @IBOutlet weak var price: UILabel!
    
    @IBOutlet weak var duration: UILabel!
    @IBOutlet weak var trialText: UILabel!
    @IBOutlet weak var select: UIButton!
}
