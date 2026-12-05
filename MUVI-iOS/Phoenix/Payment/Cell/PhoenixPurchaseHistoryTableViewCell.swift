//
//  PhoenixPurchaseHistoryTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 21/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixPurchaseHistoryTableViewCell: UITableViewCell {
    
    
    //MARK: IBOutlets and Variables
    
    @IBOutlet weak var receiptBtn: UIButton!
    @IBOutlet weak var receiptLabel: UILabel!
    @IBOutlet weak var purchaseContentNameLabel: UILabel!
    @IBOutlet weak var orderIdLabel: UILabel!
    @IBOutlet weak var purchaseContentPriceLabel: UILabel!
    @IBOutlet weak var transactionId: UILabel!
    @IBOutlet weak var purchaseDate: UILabel!
    @IBOutlet weak var barLabel: UILabel!
    
    var purchaseViewModel: PurchaseHisViewModel! {
        didSet {
            //Purchase Name
            self.purchaseContentNameLabel.numberOfLines = 1
            self.purchaseContentNameLabel.text = self.purchaseViewModel.planName
            self.purchaseContentNameLabel.font = UIFont.lblBold().withSize(17)
            self.purchaseContentNameLabel.textColor = UIColor.textColor()
            
            //Receipts
            self.receiptLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.RECEIPT).uppercased()
            self.receiptLabel.textColor = UIColor.descriptionTextColor()
            self.receiptLabel.font = UIFont.lblNormal().withSize(8)
            
            //Order ID
            self.orderIdLabel.font = UIFont.lblNormal().withSize(10)
            self.orderIdLabel.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.ORDER_ID)): \(self.purchaseViewModel.orderId)"
            self.orderIdLabel.textColor = UIColor.descriptionTextColor()
            
            //Transaction ID
            self.transactionId.font = UIFont.lblNormal().withSize(10)
            self.transactionId.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.TRANSACTION_ID)): \(self.purchaseViewModel.id)"
            self.transactionId.textColor = UIColor.descriptionTextColor()
            
            self.purchaseDate.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.DATE)): \(self.purchaseViewModel.purchaseDate)"
            self.purchaseDate.font = UIFont.lblNormal().withSize(12)
            self.purchaseDate.textColor = UIColor.descriptionTextColor()
            
            self.purchaseContentPriceLabel.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.PRICE)): \(self.purchaseViewModel.currencySymbol)\(self.purchaseViewModel.price.formattedPrice)"
            self.purchaseContentPriceLabel.font = UIFont.lblNormal().withSize(12)
            self.purchaseContentPriceLabel.textColor = UIColor.textColor()
            
            self.barLabel.text = " | "
            self.barLabel.font = UIFont.lblNormal().withSize(15)
            self.barLabel.textColor = UIColor.textColor()
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.receiptBtn.backgroundColor = UIColor.placeHolderColor()
        self.receiptBtn.layer.cornerRadius = 4
        self.receiptBtn.layer.masksToBounds = true
        self.receiptBtn.tintColor = UIColor.buttonColor()
    }
}
