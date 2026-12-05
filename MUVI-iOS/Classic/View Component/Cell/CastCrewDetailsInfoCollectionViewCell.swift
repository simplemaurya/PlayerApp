//
//  CastCrewDetailsInfoCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by MUVI on 07/07/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class CastCrewDetailsInfoCollectionViewCell: UITableViewCell
{
    
    @IBOutlet weak var viewCastCrewCollectionView: UICollectionView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.viewCastCrewCollectionView.backgroundColor = UIColor.clear
        self.backgroundColor = UIColor.clear
    }
}
