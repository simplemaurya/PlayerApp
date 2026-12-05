//
//  MyPlanCell.swift
//  MUVI-iOS
//
//  Created by admin on 23/11/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class MyPlanCell: UITableViewCell {

    @IBOutlet weak var active: UILabel!
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var expiryDate: UILabel!
    @IBOutlet weak var price: UILabel!
    @IBOutlet weak var duration: UILabel!
    @IBOutlet weak var desc: UILabel!
    @IBOutlet weak var manageBtn: UIButton!
    
    
    
    var myPlansViewModel: MyPlanViewModel! {
        didSet{
           active.text = myPlansViewModel.status
           active.textColor = myPlansViewModel.color
           planName.text = myPlansViewModel.name
           price.text = myPlansViewModel.price
           expiryDate.text = myPlansViewModel.end_date
           duration.text = myPlansViewModel.duration
           desc.text = myPlansViewModel.short_desc
        }
    }
    
    override func awakeFromNib() {
               super.awakeFromNib()
               // Initialization code
//               self.planName.textColor = UIColor.descriptionTextColor()
//
//                self.expiryDate.textColor = UIColor.descriptionTextColor()
//                self.duration.textColor = UIColor.descriptionTextColor()
//                self.desc.textColor = UIColor.descriptionTextColor()
        // Initialization code
        self.planName.textColor = UIColor.black
         
         self.expiryDate.textColor = UIColor.black
         self.duration.textColor = UIColor.black
         self.desc.textColor = UIColor.black
       //        self.images.frame = CGRect(x: 8, y: 18, width: 15, height: 20)
               
           }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        price.font = UIFont.boldSystemFont(ofSize: 15.0)
        duration.font = UIFont.boldSystemFont(ofSize: 15.0)
        expiryDate.font = UIFont.boldSystemFont(ofSize: 15.0)
        active.font = UIFont.boldSystemFont(ofSize: 18.0)
        desc.font = UIFont.boldSystemFont(ofSize: 15.0)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        
    }
    
    required init?(coder aDecoder: NSCoder) {
        //fatalError("init(coder:) has not been implemented")
        super.init(coder: aDecoder)
    }
}
