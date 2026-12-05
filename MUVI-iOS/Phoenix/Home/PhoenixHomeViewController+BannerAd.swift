//
//  PhoenixHomeViewController+BannerAd.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

//MARK: - TableFooterView
extension PhoenixHomeViewController {

    /// Returns the height required for the banner ad footer of the given table section.
    /// The first two table sections are reserved for non-feature content, so banner ads are displayed starting from section 2.
    /// Height is fully driven by the section's ad_type via AdmobManager.bannerHeight(for:width:).
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {

        /// Sections 0 and 1 should not have any footer space.
        if section == 0 || section == 1 {
            return 0
        }
        
        /// Ad is disabled from adpolicy
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.string(forKey: UDKey.AD_POLICY) == "disable" {
            return 0
        }

        let index = section - 2

        guard index >= 0, index < homePageViewModel.featureSectionData.count else {
            return 0
        }

        let sectionUuid = homePageViewModel.featureSectionData[index].featureSectionUuid

        guard let config = adConfig(forSectionUuid: sectionUuid),
              let adType = AdType(rawValue: config.adType ?? 0) else {
            return 0
        }

        let contentWidth = view.frame.width - (BannerFooterLayout.horizontalInset * 2)
        return AdmobManager.shared.bannerHeight(for: adType, width: contentWidth)
    }

    /// Returns the already prepared banner view for the given table section.
    /// Banner loading is intentionally handled in `prepareBannerAds()`
    /// instead of during table view reloads to avoid delaying the footer while the ad is being loaded.
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        /// Sections 0 and 1 should not have a footer.
        if section == 0 || section == 1 {
            return nil
        }

        return adBannerViews[section]
    }
}

//MARK: - Set Banner Ads
extension PhoenixHomeViewController {

    /// Prepares and starts loading banner ads for all feature sections that have a
    /// banner-family ad configuration. Which AdMob format loads (fixed / inline
    /// adaptive / anchored adaptive) is fully driven by the section's ad_type via
    /// AdmobManager.loadBannerAd(for:...). Sections with a non-banner ad_type
    /// (interstitial, rewarded, native, app open) are skipped — they need their
    /// own presentation path, not a table view footer.
    /// Banner views are cached by table section so they can be reused when the
    /// table view is reloaded without removing or reloading the ads.
    func prepareBannerAds() {
        /// Ad is disabled from adpolicy
        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil && UserDefaults.standard.string(forKey: UDKey.AD_POLICY) == "disable" {
            return
        }
                                                          
        for (index, section) in homePageViewModel.featureSectionData.enumerated() {
            let tableSection = index + 2

            guard let config = adConfig(forSectionUuid: section.featureSectionUuid),
                  let adUnit = config.adUnit,
                  !adUnit.isEmpty,
                  let adType = AdType(rawValue: config.adType ?? 0) else {
                continue
            }
            
            let inset = BannerFooterLayout.horizontalInset
            let contentWidth = view.frame.width - (inset * 2)
            let height = AdmobManager.shared.bannerHeight(for: adType, width: contentWidth)
                    

            guard height > 0 else {
                continue /// non-banner ad_type — no footer to prepare
            }

            let footerView = UIView(frame: CGRect(x: inset, y: 0, width: contentWidth, height: height))
            footerView.backgroundColor = .clear
            
            adBannerViews[tableSection] = footerView

            AdmobManager.shared.loadBannerAd(
                for: adType,
                adUnit: adUnit,
                in: footerView,
                rootViewController: self,
                slotID: tableSection
            )
        }
    }

    /// Returns the ad configuration associated with the given feature section UUID.
    func adConfig(forSectionUuid uuid: String?) -> AdDetails? {
        guard let uuid = uuid, !uuid.isEmpty else { return nil }
        return VDSharedDataManager.shared.iosAds.first { $0.featureSectionUuid == uuid }
    }
}
