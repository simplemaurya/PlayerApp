//
//  ReferFriendViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 18/12/25.
//  Copyright © 2025 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ReferFriendViewModel{
  var noInternetView: ((Bool) -> ())?
  var showProgressIndicator : ((Bool)-> ())?
  var reloadTableview: ((Bool) -> ())?
  var setReferralHistoryData: (([ReferFriendModel]) -> ())?
  var referralHistoryArray = [ReferFriendModel]()
  
  func getReferralHistory(){
      if Reachability.isConnectedToNetwork() == true {
          self.noInternetView?(true)
          self.showProgressIndicator?(true)
          //=========
          ApiGateway.shared.getReferralHistory() { (output, error) in
              self.showProgressIndicator?(false)
              if output != nil {
                self.referralHistoryArray = (output?.data?.map({
                  return ReferFriendModel(referralHistory: $0)
                }))!
                print(self.referralHistoryArray)
                self.setReferralHistoryData?(self.referralHistoryArray)
                self.reloadTableview?(true)
              } else {
                  
              }
          }
          
      } else {
          noInternetView?(false)
        //  self.noInternet?(true)
      }
  }
}
