//
//  PhoenixBannerRedirection.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 10/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

//MARK: Carasoul bannerView delegate
extension PhoenixHomeViewController:AACarouselDelegate{
    
    // Click Action of button on banner
    func didSelectButtonOnBanner(_ view: AACarousel, _ index: Int) {}
    func didSelectCarouselView(_ view: AACarousel, _ index: Int) {}
   
    // Downloading Image for BannerView
    func downloadImages(_ url: String, _ index:Int) {
        guard let url = URL(string: url) else {
            print("❌ Kingfisher Invalid URL: \(url)")
            return
        }
        
        let imageView = UIImageView()
        imageView.kf.setImage(with: url,
                              placeholder: UIImage(),
                              options: [.transition(.fade(1))],
                              progressBlock: nil,
                              completionHandler: { (downloadImage, error, cacheType, url) in
            
            if let image = downloadImage {
                self.bannerView.images[index] = image
            } else if let error = error {
                print("❌ Kingfisher error: \(error.localizedDescription)")
            }
            
        })
    }
    
    // Loading Image for Sliding in Banner
    func callBackFirstDisplayView(_ imageView: UIImageView, _ url: [String], _ index: Int) {
        imageView.kf.setImage(with: URL(string: url[index]), 
                              placeholder: UIImage(),
                              options: [.transition(.fade(1))],
                              progressBlock: nil, completionHandler: nil)
    }
    
    // Banner button and image action
    func bannerAction(index: Int, bannerType: VDType) {
        let bannerData = VDHomePageData.shared.bannerDataModel
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName ==  "Starrrt App" {
           
            if index == 0 {
                if let url = URL(string: "https://events.zoom.us/ev/Aix724Ch-7ar8xt-3SOmpP8oWKR8pC2QcIDP4XgV48Qhggarbh9_~ApYV0MKeJzhGIRQb1Zkta_0JlNEBWBgx5zgRFid9k1Y4bWn5OYVnfsPAPw") {
                    DispatchQueue.main.async {
                        UIApplication.shared.open(url, options: [:]) { success in }
                    }
                }
                return
            }
            if index == 1 {
                if let url = URL(string: "https://starrrt.com/starrrt-services/") {
                    DispatchQueue.main.async {
                        UIApplication.shared.open(url, options: [:]) { success in }
                    }
                }
                return
            }
        }

        if bannerType == .BUTTON {
            if bannerData[index].btn_link_type == VDBannerType.CONTENT.rawValue && !bannerData[index].btn_link_content_uuid.isEmpty {
                if (bannerData[index].btn_link_content_asset_type == "1" || bannerData[index].btn_link_content_asset_type == "4" || bannerData[index].btn_link_content_asset_type == "8") && bannerData[index].btn_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.VOD_SINGLE,
                                                 contentUuid: bannerData[index].btn_link_content_uuid,contentTypeId: Int(bannerData[index].btn_link_content_asset_type) ?? 1)
                }
                else if bannerData[index].btn_link_content_asset_type == "1" && !bannerData[index].btn_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.VOD_MULTI,
                                                 contentUuid: bannerData[index].btn_link_content_uuid,
                                                 structureUuid: bannerData[index].btn_link_structure_uuid,contentParentUuid:bannerData[index].btn_link_content_parent_uuid, rootParentUuid:bannerData[index].btn_link_root_parent_uuid)
                }
                else if bannerData[index].btn_link_content_asset_type == "2" && bannerData[index].btn_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.AOD_SINGLE,
                                                 contentUuid: bannerData[index].btn_link_content_uuid)
                }
                else if bannerData[index].btn_link_content_asset_type == "2" && !bannerData[index].btn_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.AOD_MULTI,
                                                 contentUuid: bannerData[index].btn_link_content_uuid,
                                                 structureUuid: bannerData[index].btn_link_structure_uuid,contentParentUuid:bannerData[index].btn_link_content_parent_uuid, rootParentUuid:bannerData[index].btn_link_root_parent_uuid,isParent:bannerData[index].btn_is_parent)
                }else if bannerData[index].btn_link_content_asset_type == "6" && bannerData[index].btn_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.DOC_SINGLE,
                                                 contentUuid: bannerData[index].btn_link_content_uuid)
                }
                else if bannerData[index].btn_link_content_asset_type == "6" && !bannerData[index].btn_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.DOC_MULTI,
                                                 contentUuid: bannerData[index].btn_link_content_uuid,
                                                 structureUuid: bannerData[index].btn_link_structure_uuid,contentParentUuid:bannerData[index].btn_link_content_parent_uuid, rootParentUuid:bannerData[index].btn_link_root_parent_uuid,isParent:bannerData[index].btn_is_parent)
                }
              else if bannerData[index].btn_link_content_asset_type == "7" {
                  self.navigateToDetailsScreen(.EPG_DETAILS,
                                               contentUuid: bannerData[index].btn_link_content_uuid)
              }
            }else if bannerData[index].btn_link_type == VDBannerType.CATEGORY.rawValue && !bannerData[index].btn_link_category_uuid.isEmpty{
                self.navigateToCategoryPage(categoryUuid: bannerData[index].btn_link_category_uuid)
            }else if bannerData[index].btn_link_type == VDBannerType.WEB_ADDRESS.rawValue && !bannerData[index].btn_link_url.isEmpty{
                if let url = URL(string: bannerData[index].btn_link_url), UIApplication.shared.canOpenURL(url) {
                    DispatchQueue.main.async {
                        UIApplication.shared.open(url, options: [:]) { success in }
                    }
                }
            }
        }
        
        else if bannerType == .IMAGE {
            if bannerData[index].banner_link_type == VDBannerType.CONTENT.rawValue && !bannerData[index].banner_link_content_uuid.isEmpty {
                if (bannerData[index].banner_link_content_asset_type == "1" || bannerData[index].banner_link_content_asset_type == "4" || bannerData[index].banner_link_content_asset_type == "8") && bannerData[index].banner_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.VOD_SINGLE,
                                                 contentUuid: bannerData[index].banner_link_content_uuid,contentTypeId: Int(bannerData[index].banner_link_content_asset_type) ?? 1)
                }
                else if bannerData[index].banner_link_content_asset_type == "1" && !bannerData[index].banner_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.VOD_MULTI,
                                                 contentUuid: bannerData[index].banner_link_content_uuid,
                                                 structureUuid: bannerData[index].banner_link_structure_uuid,contentParentUuid:bannerData[index].banner_link_content_parent_uuid, rootParentUuid:bannerData[index].banner_link_root_parent_uuid)
                }
                else if bannerData[index].banner_link_content_asset_type == "2" && bannerData[index].banner_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.AOD_SINGLE,
                                                 contentUuid: bannerData[index].banner_link_content_uuid)
                }
                else if bannerData[index].banner_link_content_asset_type == "2" && !bannerData[index].banner_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.AOD_MULTI,
                                                 contentUuid: bannerData[index].banner_link_content_uuid,
                                                 structureUuid: bannerData[index].banner_link_structure_uuid,contentParentUuid:bannerData[index].banner_link_content_parent_uuid, rootParentUuid:bannerData[index].banner_link_root_parent_uuid,isParent:bannerData[index].banner_is_parent)
                }else if bannerData[index].banner_link_content_asset_type == "6" && bannerData[index].banner_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.DOC_SINGLE,
                                                 contentUuid: bannerData[index].banner_link_content_uuid)
                }
                else if bannerData[index].banner_link_content_asset_type == "6" && !bannerData[index].banner_link_structure_uuid.isEmpty {
                    self.navigateToDetailsScreen(.DOC_MULTI,
                                                 contentUuid: bannerData[index].banner_link_content_uuid,
                                                 structureUuid: bannerData[index].banner_link_structure_uuid,contentParentUuid:bannerData[index].banner_link_content_parent_uuid, rootParentUuid:bannerData[index].banner_link_root_parent_uuid,isParent:bannerData[index].banner_is_parent)
                }
              else if bannerData[index].banner_link_content_asset_type == "7" {
                  self.navigateToDetailsScreen(.EPG_DETAILS,
                                               contentUuid: bannerData[index].banner_link_content_uuid)
              }
            }else if bannerData[index].banner_link_type == VDBannerType.CATEGORY.rawValue && !bannerData[index].banner_link_category_uuid.isEmpty{
                self.navigateToCategoryPage(categoryUuid: bannerData[index].banner_link_category_uuid)
            }else if bannerData[index].banner_link_type == VDBannerType.WEB_ADDRESS.rawValue && !bannerData[index].banner_link_url.isEmpty{
                if let url = URL(string: bannerData[index].banner_link_url), UIApplication.shared.canOpenURL(url) {
                    DispatchQueue.main.async {
                        UIApplication.shared.open(url, options: [:]) { success in }
                    }
                }
            }
        }
    }
    
    // Navigate to corresponding screens
    func navigateToDetailsScreen(_ type: ScreenType, contentUuid: String, structureUuid: String = "",contentParentUuid: String = "",rootParentUuid: String = "",isParent:String = "0",contentTypeId:Int = 1) {
        var navigationData = Navigation.Model()
        navigationData.contentUuid = contentUuid
        navigationData.structureUuid = structureUuid
        navigationData.allowedLevel = getContentLevel(structureUuid: structureUuid)
        navigationData.contentParentUuid = contentParentUuid
        navigationData.rootParentUuid = rootParentUuid
        navigationData.contentTypeId = contentTypeId
        
        var contentLevel = 0
        if (navigationData.allowedLevel == 3 && isParent == "0"){
            contentLevel = 2;}
        else if (navigationData.allowedLevel == 2 && isParent == "1"){ contentLevel = 0;}
        else{contentLevel = 1;}
        
        switch type {
       
        case .VOD_SINGLE:
            if let viewController = Navigation.shared.singlePartVideoDetailsVC(for: navigationData) as PhoenixDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            break
            
        case .VOD_MULTI:
            if let viewController = Navigation.shared.multiPartVideoDetailsVC(for: navigationData) as PhoenixMultipartDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            break
            
        case .AOD_SINGLE:
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            break
            
        case .AOD_MULTI:
     
            let bannerData = BannerContentModel(contentUuid: contentUuid, structureUuid: structureUuid, contentName:"", bannerIsParent:isParent , contentParentUuid: contentParentUuid, rootParentUuid: rootParentUuid, contentAssetType: 2, contentLevel: contentLevel)
            self.checkForAudioContents(with: navigationData,bannerData: bannerData)
            
            break
            
        case .DOC_SINGLE:
            if let viewController = Navigation.shared.documentDetailsVC(for: navigationData) as PhoenixDocumentDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            break
            
        case .DOC_MULTI:
            if let viewController = Navigation.shared.multipartDocumentDetailsVC(for: navigationData) as PhoenixMultipartDocumentDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            break
          
        case .EPG_DETAILS:
            if let viewController = Navigation.shared.channelDetailsVC(for: navigationData) as EPGDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            break
        default:
            break
        }
    }
    
    func checkForAudioContents(with navigationData: Navigation.Model?,bannerData:BannerContentModel) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Audio
            
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
        else if bannerData.bannerIsParent == "0" && navigationData?.contentParentUuid != "",navigationData?.contentUuid != navigationData?.contentParentUuid,
                  Navigation.shared.isEndLevelChildToPlay(isParentRoot: navigationData?.contentParentUuid == navigationData?.rootParentUuid,
                                                          with: navigationData?.allowedLevel ?? 0){ // For End Level Audio Contents
            //MARK: Do not play audio if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            if self.appD.airplayConnected == true {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
   
            ProgressIndicator.shared.attach(to: self.view)
            self.homePageViewModel.playEndLevelChild(content: bannerData)

        } else { // For Multi Part Audio
            
            if let viewController = Navigation.shared.multiPartAudioDetailsVC(for: navigationData) as PhoenixMultipartAudioDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
        
    }
    
    func navigateToCategoryPage(categoryUuid:String,titleName:String = ""){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: nil)
        let contentListingVC = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_BANNER_CATEGORY_VIEW_CONTROLLER) as! PhoenixBannerCategoryViewController
        contentListingVC.categoryUuid = categoryUuid
        
        if let categoryIndex = homePageViewModel.categoryList.firstIndex(where: {$0.categoryUuid == categoryUuid}),titleName == ""{
            contentListingVC.titleName = self.homePageViewModel.categoryNameArray[categoryIndex+1]
            
            contentListingVC.selectedCategoryIndex = categoryIndex
        }else{
            contentListingVC.titleName = titleName
        }
        
        contentListingVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(contentListingVC, animated: true)
    }
    
    func checkForDocumentContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Document
            
            if let viewController = Navigation.shared.documentDetailsVC(for: navigationData) as PhoenixDocumentDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multipartDocumentDetailsVC(for: navigationData) as PhoenixMultipartDocumentDetailsViewController? {
                self.navigationController?.pushViewController(viewController, animated: true)
            }
            
        }
        
    }
}
