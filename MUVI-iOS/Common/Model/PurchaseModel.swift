//
//  PurchaseModel.swift
//  CollectionViewShelfLayout
//
//  Created by MUVI on 08/02/17.
//  Copyright © 2017 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class PurchaseModel: Codable
{
    var invoice_id = ""
    var transaction_date = ""
    var amount = ""
    var transaction_status = ""
    var currency_symbol = ""
    var currency_code = ""
    var id = ""
    var movie_name = ""
    var expiry_dateppv = ""
    var statusppv = ""
    var Content_type = ""
    var plan_name = ""
    var plan_duration = ""
    var transaction_for = ""
   
    init(invoice_id: String, transaction_date: String,amount : String,transaction_status: String,
         currency_symbol: String, currency_code: String, id: String, movie_name:String, expiry_dateppv:String, statusppv:String,Content_type:String,plan_name:String,plan_duration:String,transaction_for:String)
    {
        self.invoice_id = invoice_id
        self.transaction_date = transaction_date
        self.amount = amount
        self.transaction_status = transaction_status
        self.currency_symbol = currency_symbol
        self.currency_code = currency_code
        self.id = id
        self.movie_name = movie_name
        self.expiry_dateppv = expiry_dateppv
        self.statusppv = statusppv
        self.Content_type = Content_type
        self.plan_name = plan_name
        self.plan_duration = plan_duration
        self.transaction_for = transaction_for
        
    }
}
