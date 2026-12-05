//
//  ReferFriendModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 18/12/25.
//  Copyright © 2025 Muvi. All rights reserved.
//
import Muvi6APISDK

class ReferFriendModel{
  public var createdDate : String?
  public var name: String?
  public var status: String?
  
  init(){}
  
  init(referralHistory:ReferralHistory){
    self.createdDate = referralHistory.createdDate
    self.name = referralHistory.name
    self.status = referralHistory.status
  }
}
