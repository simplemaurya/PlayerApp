//
//  TableScrollViewReviewsCell.swift
//  FirstDigital
//
//  Created by MUVI on 26/06/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit

class TableScrollViewReviewsCell: UITableViewCell
{
    
    @IBOutlet weak var ratingForList: CosmosView!
    
    @IBOutlet weak var textForList: UILabel!
    
    @IBOutlet weak var textForName: UILabel!
    
    @IBOutlet weak var textForDate: UILabel!
    var reviewViewModel : ReviewsViewModel!{
        didSet{
           
                if(reviewViewModel.review.contains("<br />")){
                    
                    self.textForList.text = reviewViewModel.review.replacingOccurrences(of: "<br />", with: "")
                    
                }
                else{
                    self.textForList.text = reviewViewModel.review
                   
                }
                
                //rating
                let rating: Double = Double(reviewViewModel.rating)!
                self.ratingForList.rating = rating
               
                
                //name
                self.textForName.text = reviewViewModel.display_name
            
               
            }
        
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.backgroundColor = UIColor.appbackgroundColor()
        self.textForName.font = UIFont.lblHeader()//UIFont(name:"HelveticaNeue-Bold", size: 17.0)
        textForList.lineBreakMode = NSLineBreakMode.byWordWrapping // Label outlet
        textForName.lineBreakMode = NSLineBreakMode.byWordWrapping // Label outlet
        textForList.numberOfLines = 0
        
        self.textForList.textColor = UIColor.textColor()
        self.textForName.textColor = UIColor.textColor()
        self.textForDate.textColor = UIColor.textColor()
        
        self.ratingForList.emptyBorderColor = UIColor.ratingColor()
        self.ratingForList.filledColor = UIColor.ratingColor()
        self.ratingForList.filledBorderColor = UIColor.ratingColor()
        // Initialization code
    }
}
