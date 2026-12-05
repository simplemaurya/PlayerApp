//
//  PlanCells.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/02/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit

class PlanCells: UITableViewCell {

    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var freeTrialLabel: UILabel!
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var planInfoButton: UIButton!
    @IBOutlet weak var planDuration: UILabel!
    @IBOutlet weak var priceValue: UILabel!
    @IBOutlet weak var priceSymbol: UILabel!
    @IBOutlet weak var selectUnSelectImage: UIImageView!
    var appD = UIApplication.shared.delegate as? AppDelegate
    override func awakeFromNib() {
        super.awakeFromNib()
        self.planName.text = ""
        self.planDuration.text = ""
        self.priceValue.text = ""
        self.priceSymbol.text = ""
        self.freeTrialLabel.text = ""
        self.selectUnSelectImage.image = UIImage.fontAwesomeIcon(name: .circleO, textColor: UIColor.hintcolor(), size: CGSize(width: 30, height: 30))
        
       
        self.planName.textColor = UIColor.buttonColor()
        self.planDuration.textColor = UIColor.hintcolor()
        self.priceValue.textColor = UIColor.textColor()
        self.priceSymbol.textColor = UIColor.textColor()
        self.freeTrialLabel.textColor = UIColor.hintcolor()
        self.planInfoButton.tintColor = UIColor.navBarColor()
        
        self.planName.font = UIFont.btnTitleLabel().withSize(14)
        self.planInfoButton.titleLabel?.font = UIFont.btnTitleLabel().withSize(14)
        self.planDuration.font = UIFont.btnTitleLabel().withSize(12)
        self.freeTrialLabel.font = UIFont.btnTitleLabel().withSize(12)
        self.priceValue.font = UIFont.btnTitleLabel().withSize(14)
        self.priceSymbol.font = UIFont.btnTitleLabel().withSize(14)
        self.backView.backgroundColor = .clear//UIColor.episodeCardColor()
        
        self.planInfoButton.backgroundColor = .clear
        self.planInfoButton.layer.borderWidth = 1
        self.planInfoButton.layer.borderColor = UIColor.buttonColor().cgColor
        self.planInfoButton.layer.cornerRadius = 5.0
        self.planInfoButton.setTitleColor(.buttonColor(), for: .normal)
        self.planInfoButton.contentEdgeInsets = UIEdgeInsets(top: 4.0, left: 4.0, bottom: 4.0, right: 4.0)
        
   // }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)


    }
    
}
