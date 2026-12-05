//
//  DeviceTableViewCell.swift
//  MUVI-iOS
//
//  Created by MUVI on 08/05/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import UIKit

class DeviceTableViewCell: UITableViewCell {
    
    @IBOutlet weak var deviceName: UILabel!
    
    @IBOutlet weak var deviceId: UILabel!
    @IBOutlet weak var deleteDevice: UIButton!
    
    var deviceViewModel: DeviceViewModel! {
        didSet{
            self.deviceId.text  = deviceViewModel.deviceId
            self.deviceName.text =  deviceViewModel.deviceName
            //when flag is 1 that means a remove request is fired for that particular device
            
            
            if(deviceViewModel.flag == 1){
                
                self.deleteDevice.tintColor = UIColor.gray
                self.deleteDevice.setTitleColor(UIColor.gray, for: .normal)
                self.deleteDevice.isEnabled = false
                self.deviceId.textColor = UIColor.gray
                self.deviceName.textColor = UIColor.gray
            }
            else{
                
                self.deviceName.textColor = UIColor.hintcolor()
                self.deviceId.textColor = UIColor.textColor()
                self.deleteDevice.setTitleColor(UIColor.buttonColor(), for: .normal)
                
            }
            
            if let con = UserDefaults.standard.string(forKey: "deregister")
            {
                self.deleteDevice.setTitle(con, for: .normal)
            }else
            {
                self.deleteDevice.setTitle("Deregister", for: .normal)
            }
           
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
       // self.backgroundColor = UIColor.appbackgroundColor()
        self.deviceName.textColor = UIColor.hintcolor()
        self.deviceId.textColor = UIColor.textColor()
        self.deleteDevice.setTitleColor(UIColor.buttonColor(), for: .normal)
        self.deviceId.font = UIFont.lblNormal()
        self.deviceName.font = UIFont.lblNormal()
        self.deleteDevice.titleLabel?.font = UIFont.btnTitleLabel()
    }
}
