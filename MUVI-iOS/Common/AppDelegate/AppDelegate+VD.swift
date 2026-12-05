//
//  AppDelegate+VD.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Foundation
import UserNotifications
import Firebase
import FirebaseMessaging
import FBSDKCoreKit
import FBSDKLoginKit
import StoreKit
import CoreData
import Muvi6APISDK
import MediaPlayer
import AVKit
import MuviPlayer
import GoogleInteractiveMediaAds
import UserNotifications
import Firebase
import FirebaseMessaging
import FirebaseCrashlytics
import FirebaseCore
import GoogleSignIn

//MARK: - VD
extension AppDelegate {
    
    func callAPIForVD() {
        ApiGateway.shared.getVDData { output, apppagesData, error in
            DispatchQueue.main.async {
                
                if let output = output {
                    ColorConstant.shared.setVDColor(output: output)
                    self.setupNavigationBarColor()
                    self.isVdPass = true
                    FontConstant.shared.setVDFont(fontId: output.font?.fontid ?? "2")
                   
                    if let menu = output.menu {
                        self.manipulateVDForMenu(menu: menu)
                    }
                    
                    self.parseVDForPages(json: apppagesData ?? [:])
                    self.refreshAuthorisationToken()
                } else if let _ = error {
                    self.isVdPass = false
                }
            }
        }
    }
    
    func manipulateVDForMenu(menu: VDMenu) {
        if MuviTemplate.shared.activeTemplate == .Phoenix || MuviTemplate.shared.activeTemplate == .Raiden {
            setMenuForPhoenix(menu: menu)
        }
        
        self.setVDColorTheme()
    }
    
    func setMenuForPhoenix(menu: VDMenu){
        var sideMenuArr = [VDSideMenuModel]()
        VDHomePageData.shared.mainMenuArray.removeAll()
        
        for mainMenu in menu.mainmenu! {
            if mainMenu.menuName != nil{
                VDHomePageData.shared.mainMenuArray.append(VDMainMenuModel(menuData: mainMenu))
            }
        }
        
        /// Adding static page menu
        for staticMenu in menu.staticpage! {
            sideMenuArr.append(VDSideMenuModel(menuType: "static", menuTitle: staticMenu.title, categoryUuid: nil, url: staticMenu.url))
        }
        
        if self.targetName == Target.Chilling{
            sideMenuArr.append(VDSideMenuModel(menuType: UDKey.TERMS_AND_CONDITIONS, menuTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.TERMS_AND_CONDITIONS), categoryUuid: nil, url: Utility.shared.termsAndConditions))
            sideMenuArr.append(VDSideMenuModel(menuType: UDKey.PRIVACY_POLICY, menuTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.PRIVACY_AND_POLICY), categoryUuid: nil, url: Utility.shared.privacyPolicy))
            
        }
        
        sideMenuArr.append(VDSideMenuModel(menuType: UDKey.CONTACT_US, menuTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.CONTACT_US), categoryUuid: nil, url: nil))
        sideMenuArr.append(VDSideMenuModel(menuType: UDKey.LANGUAGE_CHANGE, menuTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.LANGUAGE_CHANGE), categoryUuid: nil, url: nil))
        
        if Target.targetName == Target.MUVI_ONYX{
            sideMenuArr.append(VDSideMenuModel(menuType: UDKey.EXIT_APP, menuTitle: LanguageTranslation.shared.getLangString(key: LanguageKey.EXIT_APP), categoryUuid: nil, url: nil))
        }
        
        VDHomePageData.shared.menuModelArray = sideMenuArr
        self.setupNavigationBarColor()
    }

    func setVDColorTheme() {
        UINavigationBar.appearance().barTintColor = UIColor.navBarColor()
        UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.white]
        
        if #available(iOS 15.0, *) {
            let imageRenderer = UIGraphicsImageRenderer(size:.init(width:100, height:100))
            let backgroundImage = imageRenderer.image { imageView in
                UIColor.navBarColor().setFill()
                imageView.fill(.init(x: 0, y: 0, width: 100, height: 100))
            }
            UINavigationBar.appearance().setBackgroundImage(backgroundImage, for: .default)
            
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.navBarColor()
            appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.textColor(),
                                              NSAttributedString.Key.font: UIFont.navBarFont()]
            UINavigationBar.appearance().standardAppearance = appearance;
            UINavigationBar.appearance().scrollEdgeAppearance = UINavigationBar.appearance().standardAppearance
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).standardAppearance = appearance
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).scrollEdgeAppearance = UINavigationBar.appearance().standardAppearance
        } else {
            UINavigationBar.appearance().barTintColor = UIColor.navBarColor()
            UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.white]
            UINavigationBar.appearance(whenContainedInInstancesOf: [UIImagePickerController.self]).barTintColor = UIColor.navBarColor()
        }
    }
    
    func parseVDForPages(json: NSDictionary) {
        let appPagesArr = json.value(forKey: "apppages") as! NSArray
        
        for i in 0..<appPagesArr.count {
            let appPageObj = appPagesArr[i] as! NSDictionary
            
            if let homePage = appPageObj["homepage"] {
                let homePageJson = homePage as! NSDictionary
                let childElementArr = homePageJson["childelements"] as! NSArray
                
                for j in 0..<childElementArr.count {
                    let homePageChildObj = childElementArr[j] as! NSDictionary
                    
                    switch homePageChildObj["widgetid"] as! String {
                    case "header":
                        self.parseAppLogoHeader(headerObj: homePageChildObj)
                    case "banner":
                        self.parseBannerWidget(bannerObj: homePageChildObj)
                    default:
                        print("default")
                    }
                }
            }
            else if let detailsPage = appPageObj["detailspage"]{}
            else {}
        }
    }
    
    func parseBannerWidget(bannerObj: NSDictionary) {
        guard let bannerContent = bannerObj["content"] as? [[String: Any]] else {
            return
        }

        let bannerArr: [String] = bannerContent.compactMap {
            ($0["file_url"] as? String)?.percentEncodedBannerURLString
        }
        let bannerModel = VDHomePageBannerModel(widgetid: "banner", bannerArray: bannerArr)
        VDHomePageData.shared.bannerModel = bannerModel
        
        guard bannerContent.count > 0 else { return }

        var bannerDetailsModelArr = [VDBannerDetailsModel]()
      
        for obj in bannerContent {
            let bannerDetailsModel = VDBannerDetailsModel(
                file_url: (obj["file_url"] as? String ?? "").percentEncodedBannerURLString,
                file_name: obj["file_name"] as? String ?? "",
                file_uuid: obj["file_uuid"] as? String ?? "",
                banner_is_parent: "\(obj["banner_is_parent"] ?? "")",
                banner_text: obj["banner_text"] as? String ?? "",
                banner_link_type: obj["banner_link_type"] as? String ?? "",
                banner_link_url: obj["banner_link_url"] as? String ?? "",
                banner_link_content_parent_uuid: obj["banner_link_content_parent_uuid"] as? String ?? "",
                banner_link_root_parent_uuid: obj["banner_link_root_parent_uuid"] as? String ?? "",
                banner_link_content_level: obj["banner_link_content_level"] as? Int ?? 0,
                banner_link_category_uuid: obj["banner_link_category_uuid"] as? String ?? "",
                banner_link_content_uuid: obj["banner_link_content_uuid"] as? String ?? "",
                banner_link_content_asset_type: "\(obj["banner_link_content_asset_type"] ?? "")",
                banner_link_structure_uuid: obj["banner_link_structure_uuid"] as? String ?? "",
                btn_text: obj["btn_text"] as? String ?? "",
                btn_is_parent: "\(obj["btn_is_parent"] ?? "")",
                btn_link_type: obj["btn_link_type"] as? String ?? "",
                btn_link_url: obj["btn_link_url"] as? String ?? "",
                btn_link_category_uuid: obj["btn_link_category_uuid"] as? String ?? "",
                btn_link_content_parent_uuid: obj["btn_link_content_parent_uuid"] as? String ?? "",
                btn_link_root_parent_uuid: obj["btn_link_root_parent_uuid"] as? String ?? "",
                btn_link_content_uuid: obj["btn_link_content_uuid"] as? String ?? "",
                btn_link_content_asset_type: "\(obj["btn_link_content_asset_type"] ?? "")",
                btn_link_structure_uuid: obj["btn_link_structure_uuid"] as? String ?? ""
            )

            bannerDetailsModelArr.append(bannerDetailsModel)
        }

        VDHomePageData.shared.bannerDataModel = bannerDetailsModelArr
    }
    
    func parseAppLogoHeader(headerObj: NSDictionary) {
        let headerTitle = headerObj["title"] as? String
        let headerContent = headerObj["content"] as? [Dictionary<String, String>]
        let headerLogoArr = headerContent?.map({ obj in
            obj["file_url"]
        }) as? [String]
        let headerModel = VDHomePageHeaderModel(widgetid: "header", headerArray: (headerLogoArr ?? []), title: headerTitle)
        VDHomePageData.shared.headerModel = headerModel
    }
}
