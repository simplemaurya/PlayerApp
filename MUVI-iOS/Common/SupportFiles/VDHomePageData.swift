//
//  VDHomePageBanner.swift
//  MUVI-iOS
//
//  Created by Muvi on 28/08/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class VDHomePageData: NSObject {
    
    // MARK: - Properties
    static let shared = VDHomePageData()
    
    var bannerModel : VDHomePageBannerModel!
    
    var menuModelArray = [VDSideMenuModel]()

    var mainMenuArray = [VDMainMenuModel]()
    
    var headerModel : VDHomePageHeaderModel!
    
    var bannerDataModel = [VDBannerDetailsModel]()
  
    var shortsBannerModel : VDHomePageBannerModel!
  
    var shortsPageTitle = ""
  
    var shortsBannerAspectRatio = 0.0
  
    var shortsBannerDataModel = [VDBannerDetailsModel]()
    
    // Initialization
    private override init() {

    }

}

public struct VDHomePageBannerModel {
    public var widgetid: String?
    public var bannerArray: [String] = [String]()
}

public struct VDSideMenuModel {
    public var menuType: String?
    public var menuTitle: String?
    public var categoryUuid: String?
    public var url: String?
}

public struct VDMainMenuModel {
    public var menuName = String()
    public var menuUuid = String()
    public var menuLinkType = String()
    public var menuCategoryName = String()
    public var menuCategoryUuid = String()
    public var menuContentName = String()
    public var menuContentIsParent = Int()
    public var menuContentUuid = String()
    public var menuContentRootParentUuid = String()
    public var menuContentParentUuid = String()
    public var menuContentStructureUuid = String()
    public var menuContentAssetType = Int()
    public var menuLinkUrl = String()
    
     init(menuData:VDMainMenu){
        self.menuName = menuData.menuName ?? ""
        self.menuUuid = menuData.menuUuid ?? ""
        self.menuCategoryName = menuData.menuCategoryName ?? ""
        self.menuLinkType = menuData.menuLinkType ?? ""
        self.menuCategoryUuid = menuData.menuCategoryUuid ?? ""
        self.menuContentName = menuData.menuContentName ?? ""
        self.menuContentIsParent = menuData.menuContentIsParent ?? 0
        self.menuContentUuid = menuData.menuContentUuid ?? ""
        self.menuContentRootParentUuid = menuData.menuContentRootParentUuid ?? ""
        self.menuContentParentUuid = menuData.menuContentParentUuid ?? ""
        self.menuContentStructureUuid = menuData.menuContentStructureUuid ?? ""
        self.menuContentAssetType = menuData.menuContentAssetType ?? 0
        self.menuLinkUrl = menuData.menuLinkUrl ?? ""
//        self.subCategory = menuData.subCategory
    }
}

enum VDMenuType: String {
    case CONTENT = "content"
    case CATEGORY = "category"
    case PAGE = "page"
    case WEB_ADDRESS = "webAddress"
}

public struct VDHomePageHeaderModel {
  public var widgetid: String?
  public var headerArray : [String] = [String]()
  public var title : String?
}

public struct VDBannerDetailsModel {
    public var file_url = String()
    public var file_name = String()
    public var file_uuid = String()
    public var banner_is_parent = String()
    public var banner_text = String()
    public var banner_link_type = String()
    public var banner_link_url = String()
    public var banner_link_content_parent_uuid =  String()
    public var banner_link_root_parent_uuid = String()
    public var banner_link_content_level = Int()
    public var banner_link_category_uuid = String()
    public var banner_link_content_uuid = String()
    public var banner_link_content_asset_type = String()
    public var banner_link_structure_uuid = String()
    public var btn_text = String()
    public var btn_is_parent = String()
    public var btn_link_type = String()
    public var btn_link_url = String()
    public var btn_link_category_uuid = String()
    public var btn_link_content_parent_uuid = String()
    public var btn_link_root_parent_uuid = String()
    public var btn_link_content_uuid = String()
    public var btn_link_content_asset_type = String()
    public var btn_link_structure_uuid = String()
}

enum VDBannerType: String {
    case CONTENT = "content"
    case CATEGORY = "category"
    case PAGE = "page"
    case WEB_ADDRESS = "web"
}

public enum VDType: String {
    case BUTTON = "button"
    case IMAGE = "image"
}

enum ScreenType: String {
    case AOD_SINGLE = "aod_single"
    case AOD_MULTI = "aod_multi"
    case VOD_SINGLE = "vod_single"
    case VOD_MULTI = "vod_multi"
    case DOC_SINGLE = "doc_single"
    case DOC_MULTI = "doc_multi"
    case AOD_PLAYLIST = "aod_playlist"
    case VOD_PLAYLIST = "vod_playlist"
    case DOC_PLAYLIST = "doc_playlist"
    case AOD_CHILD = "aod_child"
    case EPG_DETAILS = "epg_details"
    case NONE = "none"
}

enum NavigationScreen: String {
  case HOME = "home"
  case VIEW_ALL = "view_all"
  case MY_FAVORITE = "my_favorite"
  case WATCH_HISTORY = "watch_history"
  case SEARCH = "search"
  case BANNER = "banner"
  case CATEGORY = "category"
}
