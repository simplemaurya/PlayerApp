//
//  PlanSectionTermsAndConditionTableViewCell.swift
//  MUVI-iOS
//
//  Created by Piyush  Naranje on 22/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PlanSectionTermsAndConditionTableViewCell: UITableViewCell {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var btnTermsAndCondition: UIButton!
//    @IBOutlet weak var termsPolicyStackView: UIStackView!
    @IBOutlet weak var btnPrivacyAndPOlicy: UIButton!
    
    @IBOutlet weak var bgView: UIView!
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.bgView.layer.cornerRadius = 8
        self.bgView.layer.masksToBounds = true
        
        self.btnTermsAndCondition.layer.cornerRadius = 8
        self.btnTermsAndCondition.layer.masksToBounds = true
        
        self.btnPrivacyAndPOlicy.layer.cornerRadius = 8
        self.btnPrivacyAndPOlicy.layer.masksToBounds = true
        
        self.bgView.backgroundColor = UIColor.clear
        self.titleLbl.numberOfLines = 1
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
extension UIButton {
    func underlineTextdark(newtext : String) {
         let text = newtext
        let attributes: [NSAttributedString.Key: Any] = [
                   .underlineStyle: NSUnderlineStyle.single.rawValue,
                   .foregroundColor: UIColor.textColor()
               ]
               let attributedString = NSAttributedString(string: text, attributes: attributes)
               self.setAttributedTitle(attributedString, for: .normal)
    }
    func underlineTextNormal(newtext : String) {
         let text = newtext
        let attributes: [NSAttributedString.Key: Any] = [
            .underlineStyle: NSUnderlineStyle.single.rawValue,
            .foregroundColor: UIColor.buttonColor(),
            .font: UIFont.btnReview()
        ]
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        self.setAttributedTitle(attributedString, for: .normal)
    }
}
