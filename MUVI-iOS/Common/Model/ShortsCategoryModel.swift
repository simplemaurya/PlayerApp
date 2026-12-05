//
//  ShortsCategoryModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 28/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

class ShortsCategoryModel {
  
  var categoryUuid: String? = nil
  var categoryName: String? = nil
  
  init(categoryUuid:String? = nil,categoryName:String? = nil){
    self.categoryUuid = categoryUuid
    self.categoryName = categoryName
  }
}
