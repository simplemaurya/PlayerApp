//
//  ReviewsViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
class ReviewsViewModel{
    
    var display_name = ""
    var created_date = ""
    var rating = ""
    var review = ""
    var statusForCMSPart = ""
    
    init(reviewModel: ContentForRate){
        self.display_name = reviewModel.display_name!
        self.created_date = reviewModel.created_date!
        self.rating = reviewModel.rating!
        self.review = reviewModel.review!
        self.statusForCMSPart = reviewModel.statusForCMSPart!
    }
}
