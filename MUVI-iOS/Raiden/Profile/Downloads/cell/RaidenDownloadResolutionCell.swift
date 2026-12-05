//
//  DownloadResolutionCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 19/06/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit

class RaidenDownloadResolutionCell: UITableViewCell {
    
    @IBOutlet weak var selectIcon: UIImageView!
    @IBOutlet weak var downloadresolution: UILabel!
    @IBOutlet weak var downloadSize: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
