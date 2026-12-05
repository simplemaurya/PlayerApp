//
//  SortByModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 12/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
class SortByModel
{
    var name:String = ""
    var permalink:String = ""
    var is_default:String = ""
    //var isSelected :Bool = false
    
    init(name:String,permalink:String,is_default:String)
    {
        self.name = name
        self.permalink = permalink
        self.is_default = is_default
        
    }
}
