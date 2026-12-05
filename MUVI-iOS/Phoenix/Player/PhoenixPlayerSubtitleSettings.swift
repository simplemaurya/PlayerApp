//
//  PhoenixPlayerSubtitleSettings.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 11/06/26.
//  Copyright © 2026 Muvi. All rights reserved.
//


import Foundation
import MuviPlayer
import AVFoundation
import Muvi6APISDK
import AVKit


//MARK: - Set player subtitle
extension PhoenixPlayerViewController {

    //MARK: Retrieves all subtitle settings saved in UserDefaults
    func getSubtitleSettings() -> [String: String] {
        let defaults = UserDefaults.standard

        return [
            UDKey.SUBTITLE_SETTING_NODE: defaults.string(forKey: UDKey.SUBTITLE_SETTING_NODE) ?? "",
            UDKey.SUBTITLE_REMEMBER_PREFERENCES: defaults.string(forKey: UDKey.SUBTITLE_REMEMBER_PREFERENCES) ?? "",
            UDKey.SUBTITLE_SETTING_FONT: defaults.string(forKey: UDKey.SUBTITLE_SETTING_FONT) ?? "",
            UDKey.SUBTITLE_SETTING_SIZE: defaults.string(forKey: UDKey.SUBTITLE_SETTING_SIZE) ?? "",
            UDKey.SUBTITLE_SETTING_FCOLOR: defaults.string(forKey: UDKey.SUBTITLE_SETTING_FCOLOR) ?? "",
            UDKey.SUBTITLE_SETTING_BCOLOR: defaults.string(forKey: UDKey.SUBTITLE_SETTING_BCOLOR) ?? "",
            UDKey.SUBTITLE_SETTING_OPACITY: defaults.string(forKey: UDKey.SUBTITLE_SETTING_OPACITY) ?? ""
        ]
    }

    //MARK: Applies the subtitle text color
    func applySubtitleFontColor(_ settings: [String: String]) {
        playerView.subtitleFontColor =
            UIColor(hexString: settings[UDKey.SUBTITLE_SETTING_FCOLOR] ?? "") ?? .white
    }

    //MARK: Applies the subtitle background color
    func applySubtitleBackgroundColor(_ settings: [String: String]) {
        playerView.subtitleBackgroundColor =
            UIColor(hexString: settings[UDKey.SUBTITLE_SETTING_BCOLOR] ?? "") ?? .black
    }

    //MARK: Applies the subtitle background opacity
    func applySubtitleOpacity(_ settings: [String: String]) {
        playerView.subtitleBackgroundOpacity =
            CGFloat((CFloat(settings[UDKey.SUBTITLE_SETTING_OPACITY] ?? "") ?? 100.0) / 100.0)
    }
    
    //MARK: Font size mapping
    /// - XXSmall:   10 pt
    /// - XSmall:     12 pt
    /// - Small:       14 pt
    /// - Normal:    16 pt
    /// - Large:       18 pt
    /// - XLarge:     20 pt
    /// - XXLarge:   24 pt
    func subtitleFontSize(from settings: [String: String]) -> CGFloat {
        let defaultSize: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 40.0 : 22.0
        
        let sizeMapping: [String: CGFloat] = [
            "40": 24, // XXLarge
            "36": 20, // XLarge
            "32": 18, // Large
            "28": 16, // Normal
            "24": 14, // Small
            "22": 12, // XSmall
            "16": 10  // XXSmall
        ]
        
        let selectedSize = settings[UDKey.SUBTITLE_SETTING_SIZE] ?? ""
        return sizeMapping[selectedSize] ?? defaultSize
    }


    //MARK: Applies the subtitle font family and size
    /// Supported font families: monospace, sans-serif / sansserif, initial
    func applySubtitleFont(_ settings: [String: String]) {
        let fontSize = self.subtitleFontSize(from: settings)
        let fontFamily = settings[UDKey.SUBTITLE_SETTING_FONT]?.lowercased() ?? ""

        switch fontFamily {
        case "monospace":
            playerView.subtitleFont = UIFont.monospacedSystemFont(
                ofSize: fontSize,
                weight: .regular
            )

        case "sans-serif", "sansserif":
            playerView.subtitleFont =
                UIFont(name: "SansSerif", size: fontSize)
                ?? UIFont.systemFont(ofSize: fontSize)

        case "initial": //Default font
            playerView.subtitleFont =
                UIFont(name: VDFont.shared.regularFont ?? "Roboto-Regular", size: fontSize)
                ?? UIFont.systemFont(ofSize: fontSize)

        default:
            playerView.subtitleFont =
            UIFont.systemFont(ofSize: fontSize)
        }
    }

    //MARK: Applies all subtitle-related settings to the player
    func applySubtitleSettings(_ settings: [String: String]) {
        self.applySubtitleFontColor(settings)
        self.applySubtitleBackgroundColor(settings)
        self.applySubtitleOpacity(settings)
        self.applySubtitleFont(settings)
    }

    //MARK: Loads subtitle settings from UserDefaults and applies them
    func loadSubtitleSettings() {
        let settings = getSubtitleSettings()
        self.applySubtitleSettings(settings)
    }
}
