//
//  GenreFilterModel.swift
//  Lumiere
//
//  Created by Muvi on 21/02/17.
//  Copyright © 2017 Muvi. All rights reserved.
//

import Foundation
import Foundation
import UIKit
class GenreFilterModel
{
    var isChecked:Bool!
    var genreFilterName:String!
    
    init(isChecked:Bool,genreFilterName:String)
    {
        self.isChecked = isChecked
        self.genreFilterName = genreFilterName
    }
}

struct GenreListModel: Decodable {
    
    //var code: Int?
    //var msg: String?
    var status: String?
    var genre_list: [String]?
}
