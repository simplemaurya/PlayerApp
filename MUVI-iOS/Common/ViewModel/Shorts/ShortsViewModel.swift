//
//  ShortsViewModel.swift
//  MUVI-iOS
//
//  Created by Muvi on 22/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ShortsViewModel{
  
  static let shared = ShortsViewModel()
  
  var perPage = 10
  var currentPage = 1
  var featureSectionCount: Int = 0
  
  var recentWatchFeatureSectionId = "c4e7b1b053b446839393d3413ead8978"
  
  var noInternet: ((Bool) -> ())?
  var reloadTableview: ((Bool) -> ())?
  var shimmeringEffect: ((Bool) -> ())?
  var endRefreshing: ((Bool) -> ())?
  var finishInfiniteScroll: ((Bool) -> ())?
  var showActivityIndicator: ((Bool)-> ())?
  var reloadCollectionView: ((Bool)-> ())?
  
  var featureSectionData = [FeatureContentListModel]()
  var categoryList = [ShortsCategoryModel]()
  var titleHeader = ""
  private var hasLoadedInitialContent = false
  
  func loadAllContentDetails() {
    
//    guard !hasLoadedInitialContent else { return }
//    hasLoadedInitialContent = true
    
    let dispatchGroup = DispatchGroup()
    
    // 1. Get Feature Content List
    dispatchGroup.enter()
    getFeatureContentsList(){
      dispatchGroup.leave()
    }
    
    // 2. Get CategoryList
    dispatchGroup.enter()
    getCategoryList() {
      dispatchGroup.leave()
    }
    
//    dispatchGroup.enter()
//    getShortsVDAPI( ) {
//      dispatchGroup.leave()
//    }
    
    dispatchGroup.notify(queue: DispatchQueue.main) {
      self.reloadTableview?(true)
      self.reloadCollectionView?(true)
    }
  }
  
  //1. MARK: - Get Content List
  func getFeatureContentsList(completion: @escaping () -> Void) {
    self.shimmeringEffect?(true)
    // Getting data from cache
    let apiName = "\(CacheOperation.cacheAPIName.ShortsFeatureContentsList.value)"
    if CacheData.hasCacheData(with: apiName) && (self.currentPage == 1),
       let featureContentsListResp = CacheController.shared.getFeatureContentsListCacheData() {
      self.reloadingFeatureContent(featureContentsListOutput: featureContentsListResp, isCache: true)
    }
    
    if Reachability.isConnectedToNetwork() == true {
      
      if featureSectionCount > 0 {
        if (self.currentPage > Int(ceil((Double(self.featureSectionCount)/Double(self.perPage))))) {
          self.finishInfiniteScroll?(true)
          self.endRefreshing?(true)
          self.shimmeringEffect?(false)
          return
        }
      }
      
      ApiGateway.shared.getFeatureContentsList(isMiniFeature: 1, page: currentPage, perPage: perPage) { (output, page, error) in
        
        if let output = output {
          self.featureSectionCount = output.featuredContentList?.pageInfo?.totalCount ?? 0
          //=========
          var featureContentArr: [FeatureContentListModel] = (output.featuredContentList?.featuredContentList?.map({
            let recentWatch = $0.featureCriteriaUuid == self.recentWatchFeatureSectionId
            return FeatureContentListModel(featureSectionName: $0.featureSectionName, featureSectionType: $0.featureSectionType, featureSectionUuid: $0.featureSectionUuid, sectionContentList: $0.sectionContentList, cellSize: .zero, isMiniFeature: $0.isMiniFeature,isRecentWatchSection: recentWatch,showRanking: $0.showRanking, featureCriteriaUuid: $0.featureCriteriaUuid)
          }))!
          
          self.getContentSize(of: &featureContentArr)
          
          if page == 1 {
            
            self.featureSectionData.removeAll()
            self.currentPage = 1
          }
          if page == self.currentPage {
            self.featureSectionData.append(contentsOf: featureContentArr)
            self.currentPage += 1
          }
          self.reloadTableview?(true)
          self.endRefreshing?(true)
          self.finishInfiniteScroll?(true)
          self.shimmeringEffect?(false)
          completion()
        } else {
          self.reloadTableview?(true)
          self.finishInfiniteScroll?(true)
          self.shimmeringEffect?(false)
          completion()
        }
      }
      
    } else{
      //Show The No Internet Page\
      self.finishInfiniteScroll?(true)
      self.endRefreshing?(true)
      self.noInternet?(true)
      self.shimmeringEffect?(false)
      completion()
    }
  }
  
  //MARK: - Feature Section Append for Cache Data
  func reloadingFeatureContent(featureContentsListOutput: FeatureContentsListOutputResponse, isCache: Bool = false) {
    self.featureSectionData.removeAll()
    
    var featureContentArr: [FeatureContentListModel] = featureContentsListOutput.featuredContentList?.featuredContentList?.map({
      let recentWatch = $0.featureCriteriaUuid == self.recentWatchFeatureSectionId
      return FeatureContentListModel(featureSectionName: $0.featureSectionName, featureSectionType: $0.featureSectionType, featureSectionUuid: $0.featureSectionUuid, sectionContentList: $0.sectionContentList, cellSize: CGSize.zero, isMiniFeature: $0.isMiniFeature,isRecentWatchSection: recentWatch,showRanking: $0.showRanking, featureCriteriaUuid: $0.featureCriteriaUuid)
    }) ?? [FeatureContentListModel]()
    if isCache {
      for i in 0..<featureContentArr.count {
        featureContentArr[i].cellSize = ImageSize.getImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)")
      }
      
    } else {
      self.getContentSize(of: &featureContentArr)
      for i in 0..<featureContentArr.count {
        ImageSize.saveImageSize(with: CacheOperation.cacheAPIName.FeatureContentsList.value + "\(i)", size: featureContentArr[i].cellSize)
      }
    }
    self.featureSectionData.append(contentsOf: featureContentArr)
    self.finishInfiniteScroll?(true)
    self.endRefreshing?(true)
    self.reloadTableview?(true)
    //Hide the Shimmer after 1.5 sec.
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
      self.shimmeringEffect?(false)
    }
  }
  
  func getContentSize(of featureContentList: inout [FeatureContentListModel]) {
    for index in 0..<featureContentList.count {
      
      if let contentList = featureContentList[index].sectionContentList?.contentList{
        let isRecentWatch = featureContentList[index].featureCriteriaUuid == self.recentWatchFeatureSectionId
        if contentList.count > 0{
          featureContentList[index].cellSize =  CellSize.shared.getPortrateCellSize(forShorts:true)
          if isRecentWatch
          {
            featureContentList[index].cellSize = CGSize(width: featureContentList[index].cellSize.width, height: featureContentList[index].cellSize.height+30)
          }
        }
      }
    }
  }
  
  //1. MARK: - Get Category List
  func getCategoryList(completion: @escaping () -> Void) {
    
    if Reachability.isConnectedToNetwork() == true {
      
      ApiGateway.shared.getCategoryList(isMini:true) { (output, error) in
        
        if let output = output {
          let categoryArr = output.data?.categoryList?.categoryList?.map({
            return ShortsCategoryModel(categoryUuid: $0.categoryUuid , categoryName: $0.categoryName)
          }) ?? [ShortsCategoryModel]()
          self.categoryList.append(contentsOf: categoryArr)
          completion()
        }else{
          completion()
        }
      }
    } else{
      self.noInternet?(true)
      completion()
    }
  }
  
}
