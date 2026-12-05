//
//  MyPlans.swift
//  MUVI-iOS
//
//  Created by Muvi on 21/05/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
struct MyPlans: Decodable {
    var end_date: String = ""
    var name: String = ""
    var amount: String = ""
    var short_desc: String = ""
    var recurrence: String = ""
    var frequency:String = ""
    var symbol: String = ""
    var status: String = ""

    init(end_date: String, name: String, amount: String, short_desc: String, recurrence: String, frequency: String, symbol: String, status:String)
{
    self.end_date = end_date
    self.name = name
    self.amount = amount
    self.short_desc = short_desc
    self.recurrence = recurrence
    self.frequency =  frequency
    self.symbol = symbol
    self.status = status
    
}
}
