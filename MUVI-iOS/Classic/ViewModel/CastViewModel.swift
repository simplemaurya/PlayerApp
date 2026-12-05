//
//  CastViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 24/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
class CastViewModel{
    
    var name = ""
    var cast_type = ""
    var celebrity_image = ""
    var permalink = ""
    var checkCastType = ""
    var castDescription = ""
    
    init(castModel: CastDetails){
        self.cast_type = castModel.castTypeDetails?.castTypeName ?? ""
        self.celebrity_image = castModel.castImageDetails?.fileUrl ?? ""
        self.name = castModel.castName ?? ""
        self.permalink = castModel.castUuid ?? ""
        self.castDescription = castModel.castBio ?? ""
//        let castType = castModel.cast_type ?? ""
//
//        let newString = castType.replacingOccurrences(of: "[", with: "", options: .literal, range: nil)
//        let newnew = newString.replacingOccurrences(of: "]", with: "", options: .literal, range: nil)
//        checkCastType = newnew.replacingOccurrences(of: "\"", with: "", options: .literal, range: nil)
//        _ = UserDefaults.standard.string(forKey: "actors")
//        _ = UserDefaults.standard.string(forKey: "director")
//        self.celebrity_image = castModel.celebrity_image ?? ""
//        self.permalink = castModel.permalink ?? ""
//        self.name = castModel.name ?? ""
       
    }
}
