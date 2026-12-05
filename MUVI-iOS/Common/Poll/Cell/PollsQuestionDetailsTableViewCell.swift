//
//  PollsQuestionDetailsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 05/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PollsQuestionDetailsTableViewCell: UITableViewCell {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var questionTextLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.contentView.backgroundColor = .appbackgroundColor()
        self.innerView.backgroundColor = .appbackgroundColor()
        self.questionTextLabel.setLabelDefaultProperty(text: "", font: .lblBold().withSize(16), textColor: .textColor(), textAlignment: .left)
    }
}
