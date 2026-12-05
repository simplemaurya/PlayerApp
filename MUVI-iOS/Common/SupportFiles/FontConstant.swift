//
//  FontConstant.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 29/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class FontConstant{
    
    static let shared = FontConstant()
    
    public var lightFont: String?
    public var regularFont: String?
    public var boldFont:String?
    
    init() {

    }
    
//    func setClassicFont(){
//        VDFont.shared.lightFont = Roboto.LIGHTFONT
//        VDFont.shared.regularFont = Roboto.REGULARFONT
//        VDFont.shared.boldFont = Roboto.BOLDFONT
//
//    }
//    func setPhoenixFont(){
//        VDFont.shared.lightFont = Poppins.LIGHTFONT
//        VDFont.shared.regularFont = Poppins.REGULARFONT
//        VDFont.shared.boldFont = Poppins.BOLDFONT
//
//    }
    func setVDFont(fontId: String){
        
        switch fontId {
        case "2":
            VDFont.shared.lightFont = "Roboto-Light"
            VDFont.shared.regularFont = "Roboto-Regular"
            VDFont.shared.boldFont = "Roboto-Bold"
        case "3":
            VDFont.shared.lightFont = "Arial-Lgt"
            VDFont.shared.regularFont = "ArialMT"
            VDFont.shared.boldFont = "Arial-BoldMT"
        case "13":
            VDFont.shared.lightFont = "Oswald-Light"
            VDFont.shared.regularFont = "Oswald-Regular"
            VDFont.shared.boldFont = "Oswald-Bold"
        case "15":
            VDFont.shared.lightFont = "CenturyGothic"
            VDFont.shared.regularFont = "CenturyGothic"
            VDFont.shared.boldFont = "CenturyGothic-Bold"
        case "16":
            VDFont.shared.lightFont = "Poppins-Light"
            VDFont.shared.regularFont = "Poppins-Regular"
            VDFont.shared.boldFont = "Poppins-Bold"
        default:
            VDFont.shared.lightFont = "Roboto-Light"
            VDFont.shared.regularFont = "Roboto-Regular"
            VDFont.shared.boldFont = "Roboto-Bold"
        }
    }
}

struct Roboto{
    public static let LIGHTFONT: String? = "Roboto-Light"
    public static let REGULARFONT: String? = "Roboto-Regular"
    public static let BOLDFONT: String? = "Roboto-Bold"
    
}
struct Poppins{
    public static let LIGHTFONT: String? = "Poppins-Light"
    public static let REGULARFONT: String? = "Poppins-Regular"
    public static let BOLDFONT: String? = "Poppins-Regular"
}
struct Arial{
    public static let LIGHTFONT: String? = "Arial-Light"
    public static let REGULARFONT: String? = "Arial-Regular"
    public static let BOLDFONT: String? = "Arial-Bold"
}
struct CenturyGothic{
    public static let LIGHTFONT: String? = "Century_Gothic_Regular"
    public static let REGULARFONT: String? = "Century_Gothic_Regular"
    public static let BOLDFONT: String? = "CenturyGothic-Bold"
}
struct Oswald{
    public static let LIGHTFONT: String? = "Oswald-Light"
    public static let REGULARFONT: String? = "Oswald-Regular"
    public static let BOLDFONT: String? = "Oswald-Bold"
}

