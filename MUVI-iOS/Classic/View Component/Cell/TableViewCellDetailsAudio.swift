//
//  TableViewCellDetailsAudio.swift
//  FirstDigital
//
//  Created by MUVI on 31/03/1939 Saka.
//  Copyright © 1939 Saka Muvi. All rights reserved.
//

import UIKit

class TableViewCellDetailsAudio: UITableViewCell {
    @IBOutlet weak var downloadButton: ACPDownloadView!
    @IBOutlet weak var label: ExpandableLabel!

    @IBOutlet weak var cosmosViewPart: CosmosView!
    

    @IBOutlet weak var ratingStackview: UIStackView!
    
    @IBOutlet weak var descrriptionStackview: UIStackView!
    @IBOutlet weak var catcrewStackview: UIStackView!
    
    @IBOutlet weak var castandcrew: UIButton!
    

    
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.cosmosViewPart.updateOnTouch = false
        self.cosmosViewPart.emptyBorderColor = UIColor.ratingColor()
        self.cosmosViewPart.filledColor = UIColor.ratingColor()
        self.cosmosViewPart.filledBorderColor = UIColor.ratingColor()
        self.label.textColor = UIColor.descriptionTextColor()//UIColor.hintcolor()
       // self.Namelabel.textColor = UIColor.textColor()
        
        self.castandcrew.setTitleColor(UIColor.buttonColor(), for: .normal)
        //self.reviewBtn.setTitleColor(UIColor.buttonColor(), for: .normal)
        
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        //label.collapsed = true
        label.text = nil
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
