//
//  ContentPartnerViewModel.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 05/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ContentPartnerViewModel{
    var contentListModel = [ContentList]()
    var totalContents : Int = 0
    
    var reloadTableview: ((Bool) -> ())?
    var shimmeringEffect: ((Bool) -> ())?
    var endRefreshing: ((Bool) -> ())?
    var finishInfiniteScroll: ((Bool) -> ())?
    var showAlert: ((String) -> ())?
    var sendTopaymentPage: ((String,String) -> ())?
    var makeToast: ((String) -> ())?
    var noInternet: ((Bool) -> ())?
    var gotoYoutubePlayer: ((Bool) -> ())?
    var gotoHtmlPlayer: ((Bool) -> ())?
    var gotoPlayerViewController: ((Bool,MuviPlayerModel,Int) -> ())?
    var setNotificationCount: ((Int) -> ())?
    var reloadCategoryCollectionView: ((Bool)-> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var showNoContentData: ((Bool)->())?
    var showCollectionView: ((Bool)-> ())?
    var showTableView : ((Bool)-> ())?
    var goToLoginPage: ((Bool) -> ())?
    var showAudioMiniView: ((Bool)-> ())?
    var showDefalutAlertController: ((UIAlertController) -> ())?
    var sendToPaymentViewController: ((String)-> ())?
    
    var currentPage = 1
    
    func getContentList(contentPartner:ContentPartnerModel,refreshControllIsrefreshing:Bool) {
        if Reachability.isConnectedToNetwork() == true {
            self.shimmeringEffect?(true)
            let partnerContentListData = PartnerContentListInput(userUuid:contentPartner.userUuid ?? "" ,page: 1, perPage: 10, caller: "CMS", contentUuid: "", userType: UDKey.ROLE_PARTNER, onlyParent: true, ugcContentType: 0)
            
            let token = UserDefaults.standard.string(forKey:"jwtToken") ?? ""
            // Getting data from cache
            let apiName = "\(CacheOperation.cacheAPIName.ContentList.value)"
            if CacheData.hasCacheData(with: apiName) && (self.currentPage == 1){
                if let contentsListResp = CacheController.shared.getContentListByPartnerCacheData(partnerUuid: contentPartner.userUuid ?? "") {
                    self.reloadingContent(contentsListOutput: contentsListResp, isCache: true)
                }
            }
            self.endRefreshing?(true)
            ApiGateway.shared.getPartnerContentsList(userUuid: contentPartner.userUuid ?? "", page: currentPage, perPage: 10, caller: "CMS", contentUuid: "", userType: UDKey.ROLE_PARTNER, onlyParent: true, ugcContentType:0 ) { (output, page, error) in
                self.endRefreshing?(true)
                self.finishInfiniteScroll?(true)
                if let output = output {
                        
                        
                        
                        if page == 1 {
//                            for i in 0..<featureContentArr.count {
//                                ImageSize.saveImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)", size: featureContentArr[i].cellSize)
//                            }
                            self.contentListModel.removeAll()
                            //self.currentPage = 1
                        }
                      if page == self.currentPage {
                          if let contentList = output.data?.contentList?.contentList {
                              if contentList.count == 0 {
                                  //Show No Content
                                  self.showNoContentData?(true)
                              } else {
                                  
                                  self.contentListModel.append(contentsOf: contentList)
                                  self.totalContents = output.data?.contentList?.pageInfo?.totalCount ?? 0
                              }
                          }
                       
                        self.currentPage += 1
                        self.shimmeringEffect?(false)
                        self.reloadTableview?(true)
                        self.finishInfiniteScroll?(true)
                        }
              
                }
                else {
                  self.shimmeringEffect?(false)
                  self.reloadTableview?(true)
                  self.finishInfiniteScroll?(true)
                }
            }
            self.finishInfiniteScroll?(true)
            self.endRefreshing?(true)
        }
        else{
            //Show The No Internet Page\
            self.shimmeringEffect?(false)
            self.finishInfiniteScroll?(true)
            self.endRefreshing?(true)
            self.noInternet?(true)
        }
    }
    
    func reloadingContent(contentsListOutput: PartnerContentListOutput, isCache: Bool = false) {
        self.shimmeringEffect?(true)
        self.contentListModel.removeAll()
        if let contentList = contentsListOutput.contentList?.contentList {
               self.contentListModel.append(contentsOf: contentList)
        }
        
        self.finishInfiniteScroll?(true)
        self.endRefreshing?(true)
        self.reloadTableview?(true)
        //Hide the Shimmer after 1.5 sec.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
          self.shimmeringEffect?(false)
        }
    }
}

