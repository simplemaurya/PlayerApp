//
//  CacheController.swift
//  MUVI-iOS
//
//  Created by Manoranjan on 05/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class CacheController: NSObject {

    static let shared = CacheController()
    private override init() {}
    
    func getCastCacheData(_ castUuid: String) -> CastDetailsOutputResponse? {
        
        let castDetailsCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.castDetails.value + castUuid)
        if let castDetailsData = castDetailsCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let getCastDetailsData = try decoder.decode(CastDetailsOutputData.self, from: castDetailsData)
                let castResponse : CastDetailsOutputResponse = getCastDetailsData.data!
                
                return castResponse
                
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getContentDetailsCacheData(_ contentUuid: String) -> ContentListOutputResponse? {
        let contentDetailsCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.ContentDetails.value + contentUuid)
        if let contentDetailsData = contentDetailsCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentDetails = try decoder.decode(ContentListOutputData.self, from: contentDetailsData)
                let contentListResponse : ContentListOutputResponse = contentDetails.data!
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getRelatedContentListCacheData(_ contentUuid: String) -> RelatedContentOutputResponse? {
        let relatedContentCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.relatedContent.value + contentUuid)
        if let relatedContentData = relatedContentCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let relatedContentData = try decoder.decode(RelatedContentOutputData.self, from: relatedContentData)
                let relatedContentResponse : RelatedContentOutputResponse = relatedContentData.data!
                return relatedContentResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getFeatureContentsListCacheData() -> FeatureContentsListOutputResponse? {
        let featureContentCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value)
        if let featureContentData = featureContentCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let featureContentsListData = try decoder.decode(FeatureContentsListOutputData.self, from: featureContentData)
                let featureContentsListResp : FeatureContentsListOutputResponse = featureContentsListData.data!
                return featureContentsListResp
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getFeatureContentsCacheData(featureSectionUuid: String) -> FeatureContentsListOutputResponse? {
        let featureContentCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.FeatureContentsList.value + featureSectionUuid)
        if let featureContentData = featureContentCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let featureContentsListData = try decoder.decode(FeatureContentsListOutputData.self, from: featureContentData)
                let featureContentsListResponse : FeatureContentsListOutputResponse = featureContentsListData.data!
                return featureContentsListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getContentListByCategoryCacheData(contentCategoryUuid: String) -> ContentListOutputResponse? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.ContentList.value + contentCategoryUuid)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentsList = try decoder.decode(ContentListOutputData.self, from: contentListData)
                let contentListResponse : ContentListOutputResponse = contentsList.data!
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getCategoryWiseContentListCacheData(categoryUuid: String) -> CategoryContentListOutputResponse? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.categoryWiseContentList.value + "/id=" + categoryUuid)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentsList = try decoder.decode(CategoryContentListOutputResponse.self, from: contentListData)
                let contentListResponse : CategoryContentListOutputResponse = contentsList
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    //Function for LIVE TV Category
    func getChannelContentListCacheData(categoryUuid: String) -> EPGChannelOutputResponse? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.categoryWiseContentList.value + "/id=" + categoryUuid)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentsList = try decoder.decode(EPGChannelOutputResponse.self, from: contentListData)
                let contentListResponse : EPGChannelOutputResponse = contentsList
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    // EPG channel list
    func getChannelListCacheData(templateUuid: String) -> EPGChannelListOutput? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.channelList.value + "/id=" + templateUuid)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentsList = try decoder.decode(EPGChannelListOutput.self, from: contentListData)
                let contentListResponse : EPGChannelListOutput = contentsList
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getAllChildContentListCacheData(parentUuid: String) -> ChildListOutputResponse? {
        let childListDetailsCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.childList.value + parentUuid)
        if let childListDetailsData = childListDetailsCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let childListData = try decoder.decode(ChildListOutputData.self, from: childListDetailsData)
                let chldListResponse : ChildListOutputResponse = childListData.data!
                return chldListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getContentListByPartnerCacheData(partnerUuid: String) -> PartnerContentListOutput? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.ContentList.value + partnerUuid)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentsList = try decoder.decode(PartnerContentListOutputResponse.self, from: contentListData)
                let contentListResponse : PartnerContentListOutput = contentsList.data!
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getPartnersData() -> ContentPartnerOutput? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.getPartners.value)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let contentsList = try decoder.decode(ContentPartnerOutputResponse.self, from: contentListData)
                let contentListResponse : ContentPartnerOutput = contentsList.data!
                return contentListResponse
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
    
    func getConfigCacheData() -> AllConfigDataOutputResponse? {
        let contentListCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.getConfig.value)
        if let contentListData = contentListCacheData  {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let getConfigData = try decoder.decode(AllConfigDataOutputResponse.self, from: contentListData)
                return getConfigData
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return nil
    }
}
