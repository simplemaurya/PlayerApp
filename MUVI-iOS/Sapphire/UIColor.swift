//
//  UIColor.swift
//  SlideMenuControllerSwift
//
//  Created by Yuji Hato on 11/5/15.
//  Copyright © 2015 Yuji Hato. All rights reserved.
//

import UIKit
import Muvi6APISDK

extension UIColor {
    
    class func playbuttonColor() -> UIColor
    {
        return UIColor.init(hex: VDColor.standard.buttonColor ?? "#32c5d2", alpha: 1.0)
        
    }
    
    class func bannerIndicator() -> UIColor
    {
        return UIColor.buttonColor()
    }
    //guestButtonColor
    class func guestButtonColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#37BB7E", alpha: 0.5)
    }
    class func backgroundOverlayColor() -> UIColor
    {
        return UIColor.init(hex: "#000000", alpha: 0.5)
    }
    //BDBDBD
    class func facebookButtonColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#3B5998", alpha: 1.0)
    }
    class func googleButtonColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#DC4E41", alpha: 1.0)
    }
    class func buttonDisableColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#696969", alpha: 1.0)
    }
    
    class func posterImageBackgroundColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#d9d9d9", alpha: 1.0)
    }
    
    class func removeButtonColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#737373", alpha: 1.0)
    }
    
    class func buttonColor() -> UIColor
    {
        return UIColor.init(hex: VDColor.standard.buttonColor ?? "#118BA6", alpha: 1.0)
    }
    
    class func noInternetColor() -> UIColor
    {
        return UIColor(hex: "#0cb9f2", alpha: 1.0)
    }
    class func fav_toast_message_Color() -> UIColor
    {
        return UIColor(hex: "#ffffff", alpha: 1.0)
    }
    
    class func buttonTextColor() -> UIColor
    {
        return UIColor.init(hex: VDColor.standard.textColor ?? "#ffffff", alpha: 1.0)
//        return UIColor.init(hex: "#ffffff", alpha: 1.0)
    }
    class func buttonSelectColor() -> UIColor
    {
        return UIColor.init(hex: "#0cb9f2", alpha: 1.0)
    }
    class func navBarItemColorChange() -> UIColor
    {
        return UIColor.init(hex: VDColor.standard.textColor ?? "#ffffff", alpha: 1.0)
    }
    class func leftMenuBackGrpoundColor() -> UIColor
    {
        return UIColor(hex: "#0cb9f2", alpha: 1.0)
    }
    class func PaymentHistorynibColor() -> UIColor
    {
        return UIColor(hex: "#30333C", alpha: 1.0)
    }
    //UIColor(hex: "#30333C", alpha: 1)
    //aod
    class func placeHolder() -> UIColor
    {
        return UIColor(hex: "#666666", alpha: 1.0)
    }
    class func placeHolderColor() -> UIColor
    {
        return UIColor(hex: VDColor.standard.placeHolderColor ?? "#212431", alpha: 1.0)//000000, 0C1233
    }
    class func whiteTitleColor() -> UIColor
    {
        return UIColor(hex: "#ffffff",alpha: 1.0)
    }
    class func btnBackgroundColor() -> UIColor
    {
        let buttonColor = UserDefaults.standard.string(forKey: "buttonColor") ?? "#C71585"
        return UIColor(hex: VDColor.standard.buttonColor ?? buttonColor,alpha: 1.0)
    }
    
    class func ContentBackground() -> UIColor
    {
        return UIColor(hex: "000000"/*VDColor.standard.contentBackgroundColor ?? "#000000"*/, alpha: 1.0)//000000, 0C1233
    }
    
    class func NavBarBackground() -> UIColor
    {
        return UIColor(hex: "#0f0f0f",alpha: 1.0)
    }
    class func toast() -> UIColor
    {
        //#4da30c
        return UIColor(hex: "#C71585",alpha: 1.0)
    }
    //======
    //black
    class func navBarColor() -> UIColor {
        return UIColor.init(hex: VDColor.standard.navigationBarColor ?? "#1A1C26", alpha: 1.0)
    }
    
    //Phoenix TabBar Color
    class func tabBarColor() -> UIColor {
        return UIColor.init(hex: VDColor.standard.tabBarColor ?? "#0D0D0D", alpha: 1.0)
    }
    
    
    //blue
    class func indicatorColor() -> UIColor
    {
        return UIColor.textColor()
//        return UIColor.init(hex: "#0cb9f2", alpha: 1.0)
    }
    class func roundIndicatorColour() -> UIColor
    {
        
       return UIColor.buttonColor()

    }
    class func textColor() -> UIColor
    {
        let textColor = UserDefaults.standard.string(forKey: "textColor") ?? "#D4D4EB"
        return UIColor.init(hex: VDColor.standard.textColor ?? textColor, alpha: 1)
        
    }
    class func bottomviewColor() -> UIColor
    {
        return UIColor.init(hex: "#808080", alpha: 1)
        
    }
    class func appbackgroundColor() -> UIColor {
        return UIColor(hex: VDColor.standard.appBackgroundColor ?? "#1A1C26", alpha: 1.0)
    }
    class func toast_message_Color() -> UIColor
    {
        return UIColor(hex: "#FAF4F1", alpha: 1.0)
    }
    class func hintcolor() -> UIColor{
//        return UIColor.init(hex: "999999", alpha: 1.0)
        return UIColor.init(hex: "737373", alpha: 1.0)
    }
  
    class func availableStatusColor() -> UIColor{
      return UIColor.init(hex: "#BAE7D2", alpha: 1.0)
    }
  
    class func pendingStatusColor() -> UIColor{
      return UIColor.init(hex: "#EBBA25", alpha: 1.0)
    }
  
    class func usedStatusColor() -> UIColor{
      return UIColor.init(hex: "#E4E5E7", alpha: 1.0)
    }
  
    class func profilePicBGColor() -> UIColor{
      return UIColor.init(hex: "#A94D4D", alpha: 1.0)
    }
    
    class func descriptionTextColor() -> UIColor{
        return UIColor.init(hex: VDColor.standard.descriptionTextColor ?? "#7B8794", alpha: 1.0)
    }
    
    class func plusBGColor() -> UIColor{
        return UIColor.init(hex: "#898989", alpha: 1.0)
    }
    
    class func airplayTextColor() -> UIColor {
        return UIColor.init(hex: "#949494", alpha: 1.0)
    }
    
    class func ratingColor() -> UIColor{
        return UIColor.buttonColor()
//        return UIColor.init(hex: "#0cb9f2", alpha: 1.0)
    }
    class func favbtnColor() -> UIColor{
        return UIColor.buttonColor()
//        return UIColor.init(hex: "#0cb9f2", alpha: 1.0)
    }
    class func bottomHeaderColor() -> UIColor{
        return UIColor.buttonColor()
//        return UIColor.init(hex: "#0cb9f2", alpha: 1.0)
    }
    class func linkcolor() -> UIColor{
        return UIColor.buttonColor()
//        return UIColor.init(hex: "#0cb9f2", alpha: 1.0)
    }
    class func viewMoreColor() -> UIColor
    {
        return UIColor.buttonColor()//(hex: "#0CA3DB", alpha: 1.0)
    }
    class func roundCircleColor() -> UIColor
    {
        return UIColor(hex: "#ffffff", alpha: 1.0)
    }
    class func statusBarColors() -> UIColor{
        
        return UIColor(hex: "#04a0d3", alpha: 1.0)
    }
    class func episodeCardColor() -> UIColor{
        
        return UIColor(hex: "#222222", alpha: 1.0)
    }
    class func gradient_top() -> UIColor{
        
        return UIColor(hex: "#4a4f55", alpha: 1.0)
       
    }
    class func gradientButtom() -> UIColor{
        
        return UIColor(hex: "#26282b", alpha: 1.0)
        
    }
    
    class func tickMarkColor() -> UIColor{
        
        return UIColor(hex: "#62BA68", alpha: 1.0)
        
    }
    /// This class function returns the color for the border of Clear History Button.
    ///
    /// - Returns: It return UIColor.
    class func clearHistoryBorder() -> UIColor
    {
        return UIColor(hex: "#000000", alpha: 1.0)
    }
    class func offMenuColor() -> UIColor
    {
//        return UIColor(hex: "#6a6c6a", alpha: 0.7)
        return UIColor(hex: "#999999", alpha: 0.7)
    }
    class func trackNumber() -> UIColor
    {
        return UIColor(hex: "#ffffff", alpha: 1.0)
    }
    class func headerColor() -> UIColor
    {
        return UIColor(hex: "#191C39", alpha: 1.0)
    }
    class func bannerTextColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#fff", alpha: 1.0)
    }
    class func popupBorderColor() -> UIColor
    {
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#c7c6c6", alpha: 1.0)
    }
    
    class func subtitleBackgroundColor() -> UIColor{
        return UIColor.init(hex: "#000000", alpha: 0.2)
    }
    
    class func navTitleColor() -> UIColor{
        let textColor = UserDefaults.standard.string(forKey: "textColor") ?? "#D4D4EB"
        return UIColor.init(hex: VDColor.standard.textColor ?? textColor, alpha: 1)
    }
    
    class func starColor() -> UIColor{
        return UIColor.init(hex: "#DCBE50", alpha: 1.0)
    }

    class func reviewTextViewColor() -> UIColor{
        return UIColor.init(hex: "#292C2F", alpha: 1.0)
    }
        
    class func defaultEpisodeBGColor() -> UIColor{
      return UIColor.init(hex: "#2d2d38", alpha: 1.0)
    }
  
    class func selectedEpisodeBGColor() -> UIColor{
      return UIColor.init(hex: "#444458", alpha: 1.0)
    }
  
    class func errorColor() -> UIColor{
        return UIColor(red: 255.0/255.0, green: 80.0/255.0, blue: 80.0/255.0, alpha: 1.0)
    }
    
    convenience init(hex: String, alpha: CGFloat) {
        var hexWithoutSymbol = hex
        if hexWithoutSymbol.hasPrefix("#") {
            hexWithoutSymbol = hex.substring(1)
        }
        
        let scanner = Scanner(string: hexWithoutSymbol)
        var hexInt:UInt32 = 0x0
        scanner.scanHexInt32(&hexInt)
        
        var r: UInt32 = 0
        var g: UInt32 = 0
        var b: UInt32 = 0
        var a: UInt32 = 0
        a = UInt32(alpha * 255)
        switch (hexWithoutSymbol.length) {
        case 3: // #RGB
            r = ((hexInt >> 4) & 0xf0 | (hexInt >> 8) & 0x0f)
            g = ((hexInt >> 0) & 0xf0 | (hexInt >> 4) & 0x0f)
            b = ((hexInt << 4) & 0xf0 | hexInt & 0x0f)
            break;
        case 6: // #RRGGBB
            r = (hexInt >> 16) & 0xff
            g = (hexInt >> 8) & 0xff
            b = hexInt & 0xff
        case 8: //RRGGBBAA
            
            a = ((hexInt & 0xff000000) >> 24)
            r = ((hexInt & 0x00ff0000) >> 16)
            g = ((hexInt & 0x0000ff00) >> 8)
            b = (hexInt & 0x000000ff)
                
            break;
        default:
            // TODO:ERROR
            break;
        }
        
//        print("Color$$$r: \(CGFloat(r)/255) g: \(CGFloat(g)/255) b: \(CGFloat(b)/255) a:\(CGFloat(a)/255)")
        self.init(
            red: (CGFloat(r)/255),
            green: (CGFloat(g)/255),
            blue: (CGFloat(b)/255),
            alpha:(255/255))
         self.accessibilityValue = hex
    }
}

extension UIColor {
    convenience init?(hexString: String) {
        var hex = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        hex = hex.replacingOccurrences(of: "#", with: "")

        guard hex.count == 6,
              let rgb = Int(hex, radix: 16) else {
            return nil
        }

        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgb >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgb & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}
