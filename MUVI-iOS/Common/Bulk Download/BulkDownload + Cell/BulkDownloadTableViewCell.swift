//
//  BulkDownloadTableViewCell.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 21/01/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit

class BulkDownloadTableViewCell: UITableViewCell {

    @IBOutlet weak var seasonLbl: UILabel!
    @IBOutlet weak var download: MuviDownloadButton!
    @IBOutlet weak var downloadLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.setUI()
    }
    
    func setUI() {
        self.contentView.backgroundColor = . clear
        self.seasonLbl.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.download.backgroundColor = .clear
        self.download.isHidden = true
    }
}
