//
//  FavouritesViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 16/02/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import UIKit

public class FavouritesViewModel {
    let appD = UIApplication.shared.delegate as! AppDelegate
    var offsetNumber = 1;
    var limitNo = 10
    var apiIsCalling = false
    
    var favouriteContents : [ContentFavouriteList] = [ContentFavouriteList]()
    
    
    //Call Backs
    var reloadTableView : ((Bool, Int)-> ())?
    var showActivityIndicator : ((Bool)-> ())?
    var showNoInternetView : ((Bool)-> ())?
    var showAlert : ((UIAlertController)-> ())?
    var showNoDataAlert : ((Bool,String)-> ())?
    var showNoContentMsg : ((Bool)-> ())?
    
    func showFavouritesContents(refreshingLoadedContent: Bool = false){
        if Reachability.isConnectedToNetwork() == true {
            guard !apiIsCalling else { return }

            apiIsCalling = true
            let loadedPageCount = max(1, Int(ceil(Double(favouriteContents.count) / Double(limitNo))))
            let requestedPage = refreshingLoadedContent ? 1 : offsetNumber
            let requestedLimit = refreshingLoadedContent ? loadedPageCount * limitNo : limitNo
            if favouriteContents.isEmpty {
                self.showActivityIndicator?(true)
            }

            ApiGateway.shared.getAllFavouritesContentsList(page: requestedPage, perPage: requestedLimit) { output, error in
                DispatchQueue.main.async {
                    self.apiIsCalling = false
                    self.showActivityIndicator?(false)
                    if let output = output {
                        if (output.data?.favouriteContentList?.pageInfo?.totalCount) ?? 0 > 0 {
                            let contentFavouriteList = output.data?.favouriteContentList?.contentFavouriteList?.filter {
                                $0.contentDetails != nil
                            } ?? []

                            if refreshingLoadedContent || requestedPage == 1 {
                                self.favouriteContents = contentFavouriteList
                                self.offsetNumber = max(1, Int(ceil(Double(contentFavouriteList.count) / Double(self.limitNo))))
                            } else {
                                self.favouriteContents.append(contentsOf: contentFavouriteList)
                            }
                            self.reloadTableView?(true, output.data?.favouriteContentList?.pageInfo?.totalCount ?? 0)
                        }
                        else {
                            self.showNoContentMsg?(true)
                            self.reloadTableView?(false, 0)
                        }
                        
                    } else if let _ = error, self.favouriteContents.isEmpty {
                        self.showNoContentMsg?(true)
                    }
                }
            }
        } else {
            apiIsCalling = false
            self.showActivityIndicator?(false)
            print("No Internet --- > ")
            self.showNoInternetView?(true)
        }
    }
}
