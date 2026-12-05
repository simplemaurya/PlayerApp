//
//  forgotProfile.swift
//  ControllerEvent
//
//  Created by Arun on 25/07/16.
//  Copyright © 2016 Muvi Entertainment. All rights reserved.
//

import Foundation
open class ForgotProfile
{
    open var code: Int?
    open var status:String?
    open var msg:String?
    
    public init(code:Int,status:String,msg:String)
    {
        self.code = code
        self.status = status
        self.msg = msg
    }
}
