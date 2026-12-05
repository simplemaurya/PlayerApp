//
//  MyListTableViewCell.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 21/09/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class MyListTableViewCell:UITableViewCell
{
    
    @IBOutlet weak var bottomView: UILabel!
    @IBOutlet weak var deleteButtonFunc: UIButton!
    @IBOutlet weak var editButttonFunc: UIButton!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var genre: UILabel!
    @IBOutlet weak var songName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.bottomView.backgroundColor = UIColor.placeHolder()
        self.bottomView.text = ""
    }
}
