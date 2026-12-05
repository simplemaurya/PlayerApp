//
//  DeviceModel.swift
//  MUVI-iOS
//
//  Created by MUVI on 23/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
struct DeviceData: Decodable {
    var code: Int?
    var device_list: [DeviceModel]?
}
struct DeviceModel: Decodable {
    var device_info: String?
    var flag: String?
    var device: String?
}
/*class DeviceModel{
    /*
     
     "id": "67",
     "user_id": "5570",
     "studio_id": "681",
     "device": "3B102099-0C70-4E49-8CE5-FE656B9C4849",
     "device_info": "iphone 5s",
     "created_by": "5570",
     "created_date": "2017-05-09 05:49:46",
     "other": "",
     "flag": "1",
     "deleted_date": "2017-05-09 05:50:56"
     
     */
    var deviceInfo: String
    var flag: String
    var device: String
    
    init(deviceInfo: String, flag: String, device: String){
        
        self.deviceInfo = deviceInfo
        self.flag = flag
        self.device = device
        
    }
    
    
}*/
