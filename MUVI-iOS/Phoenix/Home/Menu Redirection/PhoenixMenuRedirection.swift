//
//  PhoenixMenuRedirection.swift
//  MUVI-iOS
//
//  Created by Muvi on 12/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

extension PhoenixHomeViewController{
    
    // Menu navigation
    func menuAction(index: Int) {
        let menuData = VDHomePageData.shared.mainMenuArray
        if menuData[index].menuLinkType == VDMenuType.CONTENT.rawValue && !menuData[index].menuContentUuid.isEmpty {
            if (menuData[index].menuContentAssetType == 1 || menuData[index].menuContentAssetType == 4 || menuData[index].menuContentAssetType == 8) && menuData[index].menuContentStructureUuid.isEmpty{
                    self.navigateToDetailsScreen(.VOD_SINGLE,
                                                 contentUuid: menuData[index].menuContentUuid,contentTypeId: menuData[index].menuContentAssetType)
                }
                else if menuData[index].menuContentAssetType == 1 && !menuData[index].menuContentStructureUuid.isEmpty {
                    self.navigateToDetailsScreen(.VOD_MULTI,
                                                 contentUuid: menuData[index].menuContentUuid,
                                                 structureUuid: menuData[index].menuContentStructureUuid,contentParentUuid:menuData[index].menuContentParentUuid, rootParentUuid:menuData[index].menuContentRootParentUuid)
                }
                else if menuData[index].menuContentAssetType == 2 && menuData[index].menuContentStructureUuid.isEmpty {
                    self.navigateToDetailsScreen(.AOD_SINGLE,
                                                 contentUuid: menuData[index].menuContentUuid)
                }
                else if menuData[index].menuContentAssetType == 2 && !menuData[index].menuContentStructureUuid.isEmpty {
                    self.navigateToDetailsScreen(.AOD_MULTI,
                                                 contentUuid: menuData[index].menuContentUuid,
                                                 structureUuid: menuData[index].menuContentStructureUuid,contentParentUuid:menuData[index].menuContentParentUuid, rootParentUuid:menuData[index].menuContentRootParentUuid,isParent:
                                                 "\(menuData[index].menuContentIsParent)")
                }else  if menuData[index].menuContentAssetType == 6 && menuData[index].menuContentStructureUuid.isEmpty{
                    self.navigateToDetailsScreen(.DOC_SINGLE,
                                                 contentUuid: menuData[index].menuContentUuid)
                }
                else if menuData[index].menuContentAssetType == 6 && !menuData[index].menuContentStructureUuid.isEmpty {
                    self.navigateToDetailsScreen(.DOC_MULTI,
                                                 contentUuid: menuData[index].menuContentUuid,
                                                 structureUuid: menuData[index].menuContentStructureUuid,contentParentUuid:menuData[index].menuContentParentUuid, rootParentUuid:menuData[index].menuContentRootParentUuid)
                }
            else  if menuData[index].menuContentAssetType == 7{
              self.navigateToDetailsScreen(.EPG_DETAILS,
                                           contentUuid: menuData[index].menuContentUuid)
             }
            }else if menuData[index].menuLinkType == VDMenuType.CATEGORY.rawValue && !menuData[index].menuCategoryUuid.isEmpty{
                self.navigateToCategoryPage(categoryUuid: menuData[index].menuCategoryUuid,titleName:menuData[index].menuName)
            }else if menuData[index].menuLinkType == VDMenuType.WEB_ADDRESS.rawValue && !menuData[index].menuLinkUrl.isEmpty{
//                if let url = URL(string: menuData[index].menuLinkUrl), UIApplication.shared.canOpenURL(url) {
//                    UIApplication.shared.open(url)
//                }
                let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MENU, bundle: nil)
                let viewController : PhoenixStaticWebViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_STATIC_WEB_VIEW_CONTROLLER) as! PhoenixStaticWebViewController
                viewController.permalink = menuData[index].menuLinkUrl
              //  viewController.tileName = menuData[index].menuName
                viewController.modalPresentationStyle = .fullScreen
                viewController.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(viewController, animated: true)
            }
        }
}
