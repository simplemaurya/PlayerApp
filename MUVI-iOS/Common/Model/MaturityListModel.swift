//
//  MaturityListModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 06/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class MaturityListModel{
    public var maturityRatingUuid : String?
    public var maturityRatingName: String?
    public var minAge : Int?
    public var isSelected : Bool = false
    
    init(){}
    
    init(maturityList:MaturityRating,isSelected:Bool = false){
        self.maturityRatingUuid = maturityList.maturityRatingUuid
        self.maturityRatingName = maturityList.maturityRatingName
        self.minAge = maturityList.minAge
        self.isSelected = isSelected
    }
}
