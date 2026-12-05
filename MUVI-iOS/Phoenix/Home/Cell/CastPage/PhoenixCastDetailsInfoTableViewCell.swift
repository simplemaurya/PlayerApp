//
//  PhoenixCastDetailsInfoTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 05/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixCastDetailsInfoTableViewCell: UITableViewCell {
    
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var castTypeLable: UILabel!
    @IBOutlet weak var castDetailsName: UILabel!
    @IBOutlet weak var castDescriptionLabel: ExpandableLabel!
    @IBOutlet weak var castBornDetailsLabel: UILabel!


    //Constraint
  @IBOutlet weak var castLeadingConstraint: NSLayoutConstraint!
  @IBOutlet weak var castTrailingConstraint: NSLayoutConstraint!

    //VARIABLES
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    //Cast Name
    var castName: String! {
        didSet {
            self.castDetailsName.setLabelDefaultProperty(text: self.castName ?? "".uppercased(),font: UIFont.headerlable().withSize(20),textColor: UIColor.textColor(),textAlignment: .left)
        }
    }
    
    //Cast Type
    var castType: String! {
        didSet {
            self.castTypeLable.setLabelDefaultProperty(text: self.castType ?? "", font: UIFont.normalText().withSize(15),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        }
    }
    //Cast Born
    var castBorn: String! {
        didSet {
            self.castBornDetailsLabel.setLabelDefaultProperty(text: self.castBorn ?? "Born on : Bhubaneswar, India", font: UIFont.normalText().withSize(15),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        }
    }
    
    //Cast Desc
    var castDesc: String! {
        didSet {
            self.castDescriptionLabel.setLabelDefaultProperty(text: self.castDesc ?? "", font: UIFont.normalText().withSize(15), textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = .clear
        self.castBornDetailsLabel.isHidden = true
    }
}
