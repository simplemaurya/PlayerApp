//
//  AdminPlayListViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 09/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

public class AdminPlayListViewModel {
  let appD = UIApplication.shared.delegate as! AppDelegate
  var offsetNumber = 1;
  var limitNo = 10
  var playListArray : [ContentList] = [ContentList]()
  var relatedcontent_array_Vod =  [RelatedContentList]()
  var relatedcontent_total_count = 0
  var castDetails: [CastDetails] = [CastDetails]()


  //Call Backs
  var reloadTableView : ((Bool)-> ())?
  var showActivityIndicator : ((Bool)-> ())?
  var showNoInternetView : ((Bool)-> ())?
  var showAlert : ((UIAlertController)-> ())?
  var showNoDataAlert : ((Bool,String)-> ())?
  var showNoContentMsg : ((Bool)-> ())?
  var setRelatedContentCellSize: ((String)-> ())?

  //MARK: - Get Play List Data -
    func getPlayListData(contentUuid: String){
        if Reachability.isConnectedToNetwork() == true {
            self.showActivityIndicator?(true)
            ApiGateway.shared.getPlayListContentsList(playListUuid: contentUuid, page: self.offsetNumber, perPage: self.limitNo) { output, error in
                DispatchQueue.main.async {
                    if let output = output {
                        if let output = output.data?.contentList?.contentList?[0].playlistContentList {
                            self.playListArray = output
                        }
                        self.showActivityIndicator?(false)
                        self.reloadTableView?(true)
                    } else if let error = error {
                        self.showActivityIndicator?(false)
                    }
                }
            }
        } else {
            self.showActivityIndicator?(false)
            self.showNoInternetView?(true)
        }
    }

  //MARK: - Get Related Content Data
func getRelatedContent(permalink: String){
    if Reachability.isConnectedToNetwork() == true {
      ApiGateway.shared.getRelatedContentList(permalink, page: 1, perPage: self.limitNo) { (output, page, error) in
          if let output = output {
            self.relatedcontent_array_Vod = output.relatedContentList?.relatedContentList ?? [RelatedContentList]()
            if self.relatedcontent_array_Vod.count > 0 {
                if self.relatedcontent_array_Vod[0].contentList.count > 0  {
                  CellSize.shared.cellSizeRelatedContent = MuviTemplate.shared.activeTemplate == .Raiden
                    ? CellSize.shared.getLandscapeCellSize()
                    : CellSize.shared.getPortrateCellSize()
                    self.setRelatedContentCellSize?(self.relatedcontent_array_Vod[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
                }
                self.reloadTableView?(true)
            }
          } else {
            self.showActivityIndicator?(false)
          }
      }
    } else {
      self.showActivityIndicator?(false)
      self.showNoInternetView?(true)
    }
  }

  
}
