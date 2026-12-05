//
//  ColorConstant.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 13/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class ColorConstant{
    
    static let shared = ColorConstant()
    
    public var buttonColor: String?
    public var navigationBarColor: String?
    public var navBarButtonItemColor: String?
    public var contentBackgroundColor: String?
    public var appBackgroundColor: String?
    public var descriptionTextColor: String?
    public var textColor: String?
    
    init() {
        switch MuviTemplate.shared.activeTemplate{
        case .Classic:
            setClassicColr()
        case .Phoenix:
            setPhoenixColr()
        case .Revo:
            break
        default:
            setClassicColr()
        }
    }
    
    func setClassicColr(){
        VDColor.standard.buttonColor = UserDefaults.standard.string(forKey: "buttonColor") ?? ClasicColor.BUTTON_COLOR!
        VDColor.standard.descriptionTextColor = ClasicColor.DESCRIPTION_TEXT_COLOR
        VDColor.standard.navigationBarColor = ClasicColor.NAVIGATION_BAR_COLOR
        VDColor.standard.placeHolderColor = ClasicColor.PLACEHOLDER_COLOR
        VDColor.standard.tabBarColor = ClasicColor.TABBAR_COLOR
        VDColor.standard.appBackgroundColor = ClasicColor.APP_BACKGROUND_COLOR
        VDColor.standard.textColor = ClasicColor.TEXT_COLOR
    }
    func setPhoenixColr(){
        VDColor.standard.buttonColor = UserDefaults.standard.string(forKey: "buttonColor") ?? PhoenixColor.BUTTON_COLOR
        VDColor.standard.descriptionTextColor = PhoenixColor.DESCRIPTION_TEXT_COLOR
        VDColor.standard.navigationBarColor = PhoenixColor.NAVIGATION_BAR_COLOR
        VDColor.standard.placeHolderColor = PhoenixColor.PLACEHOLDER_COLOR
        VDColor.standard.tabBarColor = PhoenixColor.TABBAR_COLOR
        VDColor.standard.appBackgroundColor = PhoenixColor.APP_BACKGROUND_COLOR
        VDColor.standard.textColor = PhoenixColor.TEXT_COLOR
    }
    func setVDColor(output: VDOutputModel){
//        setPhoenixColr()
        VDColor.standard.buttonColor = output.theme?.buttoncolor ?? self.buttonColor
        UserDefaults.standard.set(VDColor.standard.buttonColor, forKey: "buttonColor")
        VDColor.standard.descriptionTextColor = output.theme?.descriptioncolor ?? self.descriptionTextColor
        VDColor.standard.navigationBarColor = output.theme?.headercolor ?? self.navigationBarColor
        VDColor.standard.placeHolderColor = output.theme?.placeholder ?? PhoenixColor.PLACEHOLDER_COLOR
        VDColor.standard.appBackgroundColor = output.theme?.backgroundcolor ?? self.appBackgroundColor
        VDColor.standard.textColor = output.theme?.texticoncolor ?? self.textColor
        VDColor.standard.tabBarColor = output.theme?.bottomNavigation ?? PhoenixColor.TABBAR_COLOR
        ProgressIndicator.shared.setColor(UIColor.init(hex: VDColor.standard.buttonColor ?? "#118BA6", alpha: 1.0))
    }
}

struct ClasicColor{
    public static let BUTTON_COLOR: String?                     = "#32c5d2"
    public static let NAVIGATION_BAR_COLOR: String?             = "#0cb9f2"
    public static let PLACEHOLDER_COLOR: String?                = "#FFFFFF"
    public static let APP_BACKGROUND_COLOR: String?             = "#000000"
    public static let DESCRIPTION_TEXT_COLOR: String?           = "#000000"
    public static let TEXT_COLOR: String?                       = "#bbbbbb"
    public static let TABBAR_COLOR: String?                     = "#FFFFFF"
    
}
struct PhoenixColor{
    public static let BUTTON_COLOR: String?                     = "#32c5d2"
    public static let NAVIGATION_BAR_COLOR: String?             = "#1A1C26"
    public static let PLACEHOLDER_COLOR: String?                = "#1F212C"
    public static let APP_BACKGROUND_COLOR: String?             = "#1A1C26"
    public static let DESCRIPTION_TEXT_COLOR: String?           = "#DFDDDD"
    public static let TEXT_COLOR: String?                       = "#FFFFFF"
    public static let TABBAR_COLOR : String?                    = "#0F1015"
}
