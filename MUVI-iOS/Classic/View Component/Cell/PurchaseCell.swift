//
//  Purchaseself.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 05/01/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
import UIKit
class PurchaseCell: UITableViewCell
{
    @IBOutlet weak var invoice: UILabel!
    @IBOutlet weak var transcationAmount: UILabel!
    @IBOutlet weak var transcationStatus: UILabel!
    @IBOutlet weak var planName: UILabel!
    @IBOutlet weak var transcationPeriod: UILabel!

    @IBOutlet weak var invoiceStaic: UILabel!
    @IBOutlet weak var amountStatic: UILabel!
    @IBOutlet weak var planNameStatis: UILabel!
    @IBOutlet weak var durationStatic: UILabel!
    
    @IBOutlet weak var purchaseImage: UIImageView!
    @IBOutlet weak var purchaseDate: UILabel!
    @IBOutlet weak var downloadReceiptButton: UIButton!
    
    
    @IBOutlet weak var expireLable: UILabel!
    @IBOutlet weak var expireDotIcon: UIButton!
    
    @IBOutlet weak var backView: UIView!
    
    
    
    
    var purchaseViewModel: PurchaseHisViewModel!{
        didSet{
            self.invoiceStaic.attributedText = purchaseViewModel.invoiveAttributedText
            self.amountStatic.text = purchaseViewModel.amountStatic
            self.transcationAmount.attributedText = purchaseViewModel.amountAttributedText
            self.transcationStatus.text = "" + purchaseViewModel.transcationStatus
            self.planNameStatis.text = purchaseViewModel.planNameStatis
            self.planName.text = purchaseViewModel.planName
            self.durationStatic.text = purchaseViewModel.durationStatic
            self.transcationPeriod.text = purchaseViewModel.transcationPeriod
            self.purchaseDate.text = purchaseViewModel.purchaseDate
            self.expireLable.text = purchaseViewModel.expireLable
          //  self.expireDotIcon.setTitleColor(purchaseViewModel.color,for: .normal)
        }
    }
    
    
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        self.purchaseImage.image = UIImage(named: "purchase_image")
        self.backgroundColor = UIColor.appbackgroundColor()
        self.backView.backgroundColor = UIColor.PaymentHistorynibColor()//UIColor(hex: "#30333C", alpha: 1)//#30333C
        self.invoice.font = UIFont.lblHeader()
        self.invoiceStaic.font = UIFont.lblHeader()
        
        self.transcationAmount.font = UIFont.lblHeader()
        self.amountStatic.font = UIFont.lblHeader()
        
        self.planName.font = UIFont.lblHeader()
        self.planNameStatis.font = UIFont.lblHeader()
        
        self.transcationPeriod.font = UIFont.lblHeader()
        self.durationStatic.font = UIFont.lblHeader()
        
        self.transcationStatus.font = UIFont.lblHeader()
        self.purchaseDate.font = UIFont.lblHeader()
        
        self.invoiceStaic.textColor = UIColor.white
        self.amountStatic.textColor = UIColor.white
        self.planNameStatis.textColor = UIColor.white
        self.durationStatic.textColor = UIColor.white
        self.purchaseDate.textColor = UIColor.white
        
        self.invoice.textColor = UIColor.hintcolor()
        self.transcationAmount.textColor = UIColor.hintcolor()
        self.transcationStatus.textColor = UIColor.green//UIColor(hex: "#21a146", alpha: 1)
        self.planName.textColor = UIColor.hintcolor()
        self.transcationPeriod.textColor = UIColor.hintcolor()
        
        self.expireLable.textColor = UIColor.hintcolor()
        
        
        self.expireDotIcon.setFAIcon(icon: .FACircle, iconSize: 10, forState: .normal)
        
        self.backView.layer.cornerRadius = 10.0
        
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        
    }
    
   
    required init?(coder aDecoder: NSCoder) {
        //fatalError("init(coder:) has not been implemented")
        super.init(coder: aDecoder)
    }
}
