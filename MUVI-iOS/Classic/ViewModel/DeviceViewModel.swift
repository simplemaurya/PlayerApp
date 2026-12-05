//
//  DeviceViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class DeviceViewModel{
    var flag: Int?
    var device: String?
    var deviceId: String?
    var deviceName: String?
    
    init(deviceModel: DeviceList){
        
        self.device_info = deviceModel.deviceInfo
        self.flag = deviceModel.status
        self.device = deviceModel.deviceUuid
    }
    
    var device_info: String? = nil {
        didSet {
            do {
                let deviceInfoData = self.device_info?.data(using: .utf8)
                let deviceInfoJSON = try JSONSerialization.jsonObject(with: deviceInfoData!, options: .mutableLeaves) as? [String:String]
                
                self.deviceId = deviceInfoJSON?["model"]
                self.deviceName =  deviceInfoJSON?["name"]
                
            } catch let myJSONError {
                
            }
        }
    }

    
    
//    init(deviceModel: DeviceModel){
//
//        self.device_info = deviceModel.device_info
//        self.flag = deviceModel.flag
//        self.device = deviceModel.device
//        let deviceInfoArray = self.device_info?.components(separatedBy: ",")
//        self.deviceId = deviceInfoArray?[0]
//        self.deviceName =  (deviceInfoArray!.count > 1) ? deviceInfoArray?[1] : ""
//
//
//    }
}
