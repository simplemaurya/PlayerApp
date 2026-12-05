//
//  WaterMarkOutPut.swift
//  MuviSDK
//
//  Created by MUVI on 17/11/17.
//  Copyright © 2017 MUVI. All rights reserved.
//

import Foundation
open  class WaterMarkOutPut
{
   open var waterStatus: Int?
   open var wateremail:Bool?
   open var waterip:Bool?
   open var waterdate:Bool?
    
    
    public init(waterStatus: Int,wateremail:Bool,waterip:Bool,waterdate:Bool) {
        self.waterStatus = waterStatus
        self.wateremail = wateremail
        self.waterip = waterip
        self.waterdate = waterdate
        
    }
}
