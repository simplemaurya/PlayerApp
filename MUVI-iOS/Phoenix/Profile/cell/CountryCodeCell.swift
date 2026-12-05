//
//  CountryCodeCell.swift
//  MUVI-iOS
//
//  Created by Shivam'Muvi Mac on 28/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class CountryCodeCell: UITableViewCell {

    @IBOutlet weak var countryCodeLBL : UILabel!
    @IBOutlet weak var countryName : UILabel!
    @IBOutlet weak var checkImg : UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.contentView.backgroundColor = UIColor.appbackgroundColor()
        self.countryCodeLBL.font = UIFont.normalText().withSize(15)
        self.countryName.font = UIFont.normalText().withSize(15)
        self.countryCodeLBL.textColor = .textColor()
        self.countryName.textColor = .textColor()
        self.checkImg.image = UIImage(named: "greenCheck")?.withRenderingMode(.alwaysTemplate)
        self.checkImg.tintColor = .buttonColor()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

}
