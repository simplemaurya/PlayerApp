//
//  CategoryListModel.swift
//  MUVI-iOS
//
//  Created by Apple on 14/08/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
class CategoryListModel
{
    var permalink: String
    var categoryName: String
    var categoryImage: String
    var isSelected: Bool
    var categoryId: String
    
    init(permalink: String, categoryName: String, categoryImage: String, isSelected: Bool = false, categoryId:String)
    {
        self.permalink = permalink
        self.categoryName = categoryName
        self.categoryImage = categoryImage
        self.isSelected = isSelected
        self.categoryId = categoryId
    }
}
