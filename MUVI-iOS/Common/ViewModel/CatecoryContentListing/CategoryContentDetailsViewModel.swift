//
//  CategoryContentDetailsViewModel.swift
//  MUVI-iOS
//
//  Created by Piyush  Naranje on 27/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

class CategoryContentDetailsViewModel {
    
    var featureSectionData = [FeatureContentListModel]()
    
    var reloadCOllectionview: ((Bool) -> ())?
    var shimmeringEffect: ((Bool) -> ())?
    var noInternet: ((Bool) -> ())?
    var endRefreshing: ((Bool) -> ())?
    
    //Page For Category
    var catPerPage = 20
    var catCurrPage = 1
    var catNumPages = 0
    var categoryDataCount : Int = 0
    var catPerPageContent = 18
    var isCategoryParent = 0
    var catPageContent = 1
    
    
    func getCategoryWiseContentList(categoryUuid: String){
        
        self.shimmeringEffect?(true)

        if Reachability.isConnectedToNetwork() == true {
            
            
            ApiController.shared.getCategoryWiseContentList(page: catCurrPage, perPage: catPerPage, categoryUuid: categoryUuid, pageContent: catPageContent, perPageContent: catPerPageContent) { (output, error) in
                
                
                
                if let output = output {
                    if let data = output.data?.categoryContentList?.categories?[0].subcategories?.subcategoryList {
                        
                        
                        for data in data {
                            self.featureSectionData.append(FeatureContentListModel(featureSectionName: data.categoryName ?? "", featureSectionType: nil, featureSectionUuid: data.categoryUuid ?? "", sectionContentList: data.subcategoryContentList, cellSize: .zero))
                        }
                        
                        self.shimmeringEffect?(false)
                        self.reloadCOllectionview?(true)
                    } else {
                        self.shimmeringEffect?(false)
                    }
                    self.endRefreshing?(true)
                } else {
                    self.shimmeringEffect?(false)
                    print("Category Error: \(error)")
                }
            }
        } else {
            self.shimmeringEffect?(false)
            self.noInternet?(true)
        }
    }
    
    
}
