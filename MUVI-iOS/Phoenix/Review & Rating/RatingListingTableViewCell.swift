//
//  RatingListingTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 29/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RatingListingTableViewCell: UITableViewCell {

    @IBOutlet weak var ratingTime: UILabel!
    @IBOutlet weak var rating: CosmosView!
    @IBOutlet weak var reviewText: ExpandableLabel!
    @IBOutlet weak var reviewView: UIView!
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var profileImgview: UIImageView!
    @IBOutlet weak var profileNameLabel: UILabel!
    @IBOutlet weak var labelBottomConstraint: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        // Initialization code
    }

    func setupUI(){
        reviewText.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.textColor(),textAlignment: .left)
        userName.setLabelDefaultProperty(text: "",font: UIFont.lblBold().withSize(13),textColor: UIColor.textColor(),textAlignment: .left)
        ratingTime.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(11),textColor: UIColor.descriptionTextColor(),textAlignment: .right)
        profileImgview.image = UIImage(named: "avatarProfile")
        profileImgview.tintColor = UIColor.textColor()
        self.userName.textColor = .textColor()
        self.reviewText.textColor = .textColor()
        self.ratingTime.textColor = .descriptionTextColor()
        rating.settings.updateOnTouch = false
        rating.filledColor = .starColor()
        rating.filledBorderColor = .starColor()
        rating.emptyColor = .white.withAlphaComponent(0.1)
        rating.emptyBorderColor = .white.withAlphaComponent(0.1)
        self.profileNameLabel.setLabelDefaultProperty(text:"U",font: UIFont.lblBold().withSize(14),textColor: UIColor.white,textAlignment: .center, backgroundColor:  UIColor(hex: "#A94D4D", alpha: 1.0))
        self.profileNameLabel.layer.cornerRadius = 5
        self.profileNameLabel.layer.masksToBounds = true

    }
    
    func setData(reviewData:ContentReviewsList){
        self.profileImgview.isHidden = true
        self.userName.text = reviewData.endUserName
        self.profileNameLabel.text = reviewData.endUserName?.prefix(1).uppercased()
        if reviewData.rating ?? 0 > 0 && self.appD.isRatingEnabled{
            self.rating.rating = reviewData.rating ?? 0
            self.rating.isHidden = false
        }
        else{
            self.rating.isHidden = true
        }
        if self.appD.isReviewEnabled && reviewData.comment != ""{
            self.reviewView.isHidden = false
            self.reviewText.text = reviewData.comment
            
            if let numberOfLines = ExpandableLabel().numberOfLinesInLabel(
                yourString: self.reviewText.text ?? "", labelWidth: self.reviewText.bounds.width,
                labelHeight: self.reviewText.bounds.height, font: self.reviewText.font) as Int?,
                numberOfLines > 3 {
                
                self.labelBottomConstraint.constant = 20.0
                
            } else {
                self.labelBottomConstraint.constant = 5.0
            }
            
        }else{
            self.reviewView.isHidden = true
        }
//        if !reviewText.numoflines && !reviewText.isExpaded{
//            self.labelBottomConstraint.constant = 0
//        }
        if reviewData.reviewTime != ""{
            let time = getTimeGap(fromDate: reviewData.reviewTime!)
            self.ratingTime.text = time
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    func getTimeGap(fromDate:String) -> String{
        let dateFormat = DateFormatter()
        dateFormat.dateFormat = "yyyy-MM-dd HH:mm:ss.S"
        let fromDate = dateFormat.date(from: fromDate)
        let currentDate = Date()
        let currentDateString = dateFormat.string(from: currentDate)
        let diffinSeconds = currentDate.timeIntervalSinceReferenceDate - fromDate!.timeIntervalSinceReferenceDate
        let diffinSec = Int(diffinSeconds)
        let diffinMinutes = Int(diffinSeconds/60)
        let diffinhours = Int(diffinSeconds / (60.0 * 60.0))
        let diffindays = Int(diffinSeconds / (60.0 * 60.0 * 24.0))
        let diffinweeks = Int(diffinSeconds / (60.0 * 60.0 * 24.0 * 7.0))
        let diffinmonths = Int(diffinSeconds / (60.0 * 60.0 * 24.0 * 30))
        let diffinyears = Int(diffinSeconds / (60.0 * 60.0 * 24.0 * 365))
        
        var timeGap = ""
        if diffinyears > 0{
            timeGap = diffinyears == 1 ? "\(diffinyears) year ago" : "\(diffinyears) years ago"
        }else if diffinmonths > 0{
            timeGap = diffinmonths == 1 ? "\(diffinmonths) month ago" : "\(diffinmonths) months ago"
        }else if diffinweeks > 0{
            timeGap = diffinweeks == 1 ? "\(diffinweeks) week ago" : "\(diffinweeks) weeks ago"
        }else if diffindays > 0{
            timeGap = diffindays == 1 ? "\(diffindays) day ago" : "\(diffindays) days ago"
        }else if diffinhours > 0{
            timeGap = diffinhours == 1 ? "\(diffinhours) hour ago" : "\(diffinhours) hours ago"
        }else if diffinMinutes > 0{
            timeGap = diffinMinutes == 1 ? "\(diffinMinutes) minute ago" : "\(diffinMinutes) minutes ago"
        }else{
            timeGap = diffinSec == 1 ? "\(diffinSec) second ago" : "\(diffinSec) seconds ago"
        }
        return timeGap
    }
}

extension Calendar {
    func numberOfDaysBetween(_ from: Date, and to: Date) -> Int {
        let fromDate = startOfDay(for: from) // <1>
        let toDate = startOfDay(for: to) // <2>
        let numberOfDays = dateComponents([.day], from: fromDate, to: toDate) // <3>
        
        return numberOfDays.day!
    }
}
