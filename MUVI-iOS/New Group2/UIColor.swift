//
//  UIColor.swift
//  SlideMenuControllerSwift
//
//  Created by Yuji Hato on 11/5/15.
//  Copyright © 2015 Yuji Hato. All rights reserved.
//

import UIKit

extension UIColor {
    
    //#ff5a75  Pink; #4cbfb8 Cyan; #4f4f4f  Dark Gray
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
    class func episodeCardColor() -> UIColor{
        
        return UIColor(hex: "#222", alpha: 1.0)
    }
    class func statusBarColors() -> UIColor{
        
        return UIColor(hex: "#101010", alpha: 1.0)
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
        //UIColor(hex: "#662D91", alpha: 1.0)
        return UIColor.init(hex: "#4da30c", alpha: 1.0)
    }
    class func noInternetColor() -> UIColor
    {
        return UIColor(hex: "#4da30c", alpha: 1.0)
    }
    
    class func buttonSelectColor() -> UIColor
    {
        return UIColor.init(hex: "#2e6da4", alpha: 1.0)
    }
    
    class func buttonTextColor() -> UIColor
    {
        return UIColor.init(hex: "#ffffff", alpha: 1.0)
    }
    
    
    //black
    class func navBarColor() -> UIColor
    {
        return UIColor.init(hex: "#101010", alpha: 1.0)
    }
    class func navBarItemColorChange() -> UIColor
    {
        return UIColor.init(hex: "#ffffff", alpha: 1.0)
    }
    //blue
    class func indicatorColor() -> UIColor
    {
        return UIColor.init(hex: "#4da30c", alpha: 1.0)
    }
    
    class func linkcolor() -> UIColor{
        return UIColor.init(hex: "#6e6f76", alpha: 1.0)
    }
    class func textColor() -> UIColor
    {
        //6E6F76
        //return UIColor(red:51/255, green:51/255, blue:51/255, alpha:1.0)
        return UIColor.init(hex: "#6e6f76", alpha: 1.0)
    }
    class func sectionTextColor() -> UIColor
    {
        //return UIColor(red:51/255, green:51/255, blue:51/255, alpha:1.0)
        return UIColor.init(hex: "#ffffff", alpha: 1.0)
    }
    class func appbackgroundColor() -> UIColor
    {
        return UIColor.init(hex: "#101010", alpha: 1.0)
    }
    class func toast_message_Color() -> UIColor
    {
        return UIColor(hex: "#eb0609", alpha: 1.0)
    }
    class func fav_toast_message_Color() -> UIColor
    {
        return UIColor(hex: "#ffffff", alpha: 1.0)
    }
    
    class func hintcolor() -> UIColor{
        return UIColor.init(hex: "#999999", alpha: 1.0)
    }
    
    class func ratingColor() -> UIColor{
        return UIColor.init(hex: "#4da30c", alpha: 1.0)
    }
    class func favbtnColor() -> UIColor{
        return UIColor.init(hex: "#4da30c", alpha: 1.0)
    }
    class func bottomHeaderColor() -> UIColor{
        return UIColor.init(hex: "#4da30c", alpha: 1.0)
    }
    
    class func leftMenuBackGrpoundColor() -> UIColor
    {
        return UIColor(hex: "#101010", alpha: 1.0)
    }
    
    class func viewMoreColor() -> UIColor
    {
        return UIColor(hex: "#4da30c", alpha: 1.0)
    }
    class func roundCircleColor() -> UIColor
    {
        return UIColor(hex: "#ffffff", alpha: 1.0)
    }
    //    convenience init(hex: String) {
    //        self.init(hex: hex, alpha:1)
    // }
    class func clearHistoryBorder() -> UIColor
    {
        return UIColor(hex: "#000000", alpha: 1.0)
    }
    convenience init(hex: String, alpha: CGFloat) {
        var hexWithoutSymbol = hex
        if hexWithoutSymbol.hasPrefix("#") {
            hexWithoutSymbol = hex.substring(1)
        }
        
        let scanner = Scanner(string: hexWithoutSymbol)
        var hexInt:UInt32 = 0x0
        scanner.scanHexInt32(&hexInt)
        
        var r:UInt32!, g:UInt32!, b:UInt32!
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
            break;
        default:
            // TODO:ERROR
            break;
        }
        
        self.init(
            red: (CGFloat(r)/255),
            green: (CGFloat(g)/255),
            blue: (CGFloat(b)/255),
            alpha:alpha)
    }
}
