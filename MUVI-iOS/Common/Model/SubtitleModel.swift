//
//  SubtitleModel.swift
//  Lumiere
//
//  Created by rasbor on 24/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import UIKit
class SubtitleModel
{
    var subTitleUrrl:String!
    var subTitlelanguage:String!
    var code:String!
    
    init(subTitleUrrl:String, subTitlelanguage:String, code:String)
    {
        self.subTitleUrrl = subTitleUrrl
        self.subTitlelanguage = subTitlelanguage
        self.code = code
    }
}
