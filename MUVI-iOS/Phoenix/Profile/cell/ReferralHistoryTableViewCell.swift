//
//  ReferralHistoryTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 18/12/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import UIKit

class ReferralHistoryTableViewCell: UITableViewCell {

  @IBOutlet weak var referredUserPicLbl: UILabel!
  @IBOutlet weak var referredUserNameLbl: UILabel!
  @IBOutlet weak var accountCreationDateLbl: UILabel!
  @IBOutlet weak var statusLbl: PaddingLabel!
  
  override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        // Initialization code
    }

  
  func setupUI(){
//    self.referredUserNameLbl.font = UIFont.lblBold().withSize(16)
//    self.referredUserNameLbl.textColor = UIColor.textColor()
//    self.referredUserNameLbl.textAlignment = .left
//    self.accountCreationDateLbl.font = UIFont.normalText().withSize(13)
//    self.accountCreationDateLbl.textColor = UIColor.textColor()
//    self.referredUserNameLbl.textAlignment = .left
//    self.statusLbl.font = UIFont.normalText().withSize(13)
//    self.statusLbl.textColor = UIColor.appbackgroundColor()
//    self.statusLbl.backgroundColor = UIColor.statusColor()
//    self.referredUserNameLbl.textAlignment = .center
    self.statusLbl.layer.cornerRadius = statusLbl.frame.height/2
    self.statusLbl.layer.masksToBounds = true
    
    referredUserNameLbl.setLabelDefaultProperty(text: "",font: UIFont.lblBold().withSize(13),textColor: UIColor.textColor(),textAlignment: .left)
    accountCreationDateLbl.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
    statusLbl.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.black,textAlignment: .right,backgroundColor: UIColor.usedStatusColor())
    self.referredUserPicLbl.setLabelDefaultProperty(text:"U",font: UIFont.lblBold().withSize(16),textColor: UIColor.textColor(),textAlignment: .center, backgroundColor:  UIColor.buttonColor())
    self.referredUserPicLbl.layer.cornerRadius = referredUserPicLbl.frame.height/2
    self.referredUserPicLbl.layer.masksToBounds = true
  }
  
  
  func setData(referralData:ReferFriendModel){
    self.referredUserPicLbl.text = referralData.name?.prefix(1).uppercased()
    self.referredUserNameLbl.text = referralData.name
    self.accountCreationDateLbl.text = referralData.createdDate
    self.statusLbl.text = referralData.status
    self.setStatusLabelColor(status: referralData.status ?? "")
  }
  
  func setStatusLabelColor(status:String){
    switch status
    {
    case ReferralStatus.AVAILABLE.rawValue:
      self.statusLbl.backgroundColor = UIColor.availableStatusColor()
    case ReferralStatus.USED.rawValue:
      self.statusLbl.backgroundColor = UIColor.usedStatusColor()
    case ReferralStatus.PENDING.rawValue:
      self.statusLbl.backgroundColor = UIColor.pendingStatusColor()
    default:
      self.statusLbl.backgroundColor = UIColor.usedStatusColor()
    }
    
  }
  
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
