//
//  FollowListViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 18/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//


import UIKit
import Foundation
struct FollowListViewModel {
    
    
    var title = ""
    var numberOfFollowers = ""
    var posterImage = ""
    var id = ""
    var is_followed = ""
    
    init(followListModel: FollowListModel) {
       self.title = followListModel.title
       self.numberOfFollowers = "\(followListModel.no_of_followings) \(UserDefaults.standard.string(forKey: "followers") ?? "follower(s)")"
       self.posterImage = followListModel.poster
       self.id = followListModel.id
       self.is_followed = followListModel.is_followed
   
    }
    
}
