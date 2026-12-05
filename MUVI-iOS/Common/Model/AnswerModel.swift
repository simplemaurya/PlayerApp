//
//  AnswerModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 29/10/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit
class AnswerModel{
    var option_id:String = ""
    var option:String = ""
    init(option_id:String, option:String){
        self.option_id = option_id
        self.option = option
    }
    init(){}
   
}
