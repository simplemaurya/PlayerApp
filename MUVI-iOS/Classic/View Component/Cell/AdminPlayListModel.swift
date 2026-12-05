//
//  AdminPlayListModel.swift
//  CollectionViewShelfLayout
//
//  Created by Muvi on 26/12/19.
//  Copyright © 2019 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation
class AdminPlayListModel
{
    var category_id:String = ""
    var status:String = ""
    var msg:String = ""
    var movieList = [MovieListModal]()
    
    init(category_id:String,status:String,msg:String)
    {
        self.category_id = category_id
        self.status = status
        self.msg = msg
       
    }
}
