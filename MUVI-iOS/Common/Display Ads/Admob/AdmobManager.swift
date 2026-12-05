//
//  AdmobManager.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 31/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import UIKit
import GoogleMobileAds

final class AdmobManager: NSObject {
    static let shared = AdmobManager()

    private override init() {
        super.init()
    }

    private var bannerViews: [Int: BannerView] = [:]   /// keyed by section/slot id
    private var appOpenAd: AppOpenAd?
    private var interstitialAd: InterstitialAd?
    private var rewardedAd: RewardedAd?
    private var rewardedInterstitialAd: RewardedInterstitialAd?
    private var adLoader: AdLoader?

    var fixedBannerHeight: CGFloat {
        AdSizeBanner.size.height
    }

    func initializeAdMob() {
        #if DEBUG
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = ["deabdc3764cca9587feef7732e743eb8"]
        #endif

        MobileAds.shared.start { initializationStatus in
            #if DEBUG
            for (adapterName, status) in initializationStatus.adapterStatusesByClassName {
                print("AdMob Adapter: \(adapterName), " +
                      "Status: \(status.description), " +
                      "Latency: \(status.latency)")
            }
            #endif

            print("✅ AdMob initialization completed")
        }
    }
}

// MARK: - Centralized Ad Type Dispatch
extension AdmobManager {

    /// Single source of truth for banner footer height, based on ad_type.
    /// Returns 0 for non-banner types (interstitial, rewarded, native, etc.) —
    /// those don't belong in a table view footer at all.
    func bannerHeight(for adType: AdType, width: CGFloat) -> CGFloat {
        switch adType {
        case .fixed:
            return fixedBannerHeight
        case .inlineAdaptive:
            return inlineAdaptiveBannerHeight(for: width)
        case .anchoredAdaptive:
            return anchoredAdaptiveBannerHeight(for: width)
        case .appOpen, .interstitial, .rewarded, .rewardedInterstitial, .standard, .video:
            return 0
        }
    }

    /// Single source of truth for loading a banner ad, based on ad_type.
    /// Returns `false` (and loads nothing) for non-banner types — callers
    /// should route those through their own presentation path instead.
    @discardableResult
    func loadBannerAd(for adType: AdType, adUnit: String, in containerView: UIView, rootViewController: UIViewController, slotID: Int) -> Bool {
        switch adType {
        case .fixed:
            loadFixedSizeBanner(in: containerView, rootViewController: rootViewController, slotID: slotID, adUnit: adUnit)
        case .inlineAdaptive:
            loadInlineAdaptiveBanner(in: containerView, rootViewController: rootViewController, slotID: slotID, adUnit: adUnit)
        case .anchoredAdaptive:
            loadAnchoredAdaptiveBanner(in: containerView, rootViewController: rootViewController, slotID: slotID, adUnit: adUnit)
        case .appOpen, .interstitial, .rewarded, .rewardedInterstitial, .standard, .video:
            print("⚠️ loadBannerAd called with non-banner ad_type \(adType) — ignored")
            return false
        }
        return true
    }
}

// MARK: - Banner
extension AdmobManager {

    func loadBanner(adSize: AdSize, adUnitID: String, in containerView: UIView, rootViewController: UIViewController, slotID: Int) {
        // If we already have a banner for this slot, just re-parent it (don't reload/refetch an ad needlessly)
        if let existing = bannerViews[slotID] {
            existing.removeFromSuperview()
            containerView.addSubview(existing)
            existing.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                existing.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                existing.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
            ])
            return
        }

        let banner = BannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.rootViewController = rootViewController
        banner.delegate = self

        containerView.addSubview(banner)
        banner.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            banner.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            banner.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])

        bannerViews[slotID] = banner
        print("Loading Banner: \(adUnitID) for slot \(slotID)")
        banner.load(Request())
    }

    func loadAnchoredAdaptiveBanner(in containerView: UIView, rootViewController: UIViewController, slotID: Int, adUnit: String) {
        let width = containerView.bounds.width
        let adSize = largeAnchoredAdaptiveBanner(width: width)
        loadBanner(adSize: adSize, adUnitID: adUnit, in: containerView, rootViewController: rootViewController, slotID: slotID)
    }

    func anchoredAdaptiveBannerHeight(for width: CGFloat) -> CGFloat {
        let adSize = largeAnchoredAdaptiveBanner(width: width)
        return adSize.size.height
    }

    func loadInlineAdaptiveBanner(in containerView: UIView, rootViewController: UIViewController, slotID: Int, adUnit: String) {
        let size = currentOrientationInlineAdaptiveBanner(width: rootViewController.view.frame.width)
        loadBanner(adSize: size, adUnitID: adUnit, in: containerView, rootViewController: rootViewController, slotID: slotID)
    }

    func inlineAdaptiveBannerHeight(for width: CGFloat) -> CGFloat {
        let adSize = currentOrientationInlineAdaptiveBanner(width: width)
        return adSize.size.height
    }

    func loadFixedSizeBanner(in containerView: UIView, rootViewController: UIViewController, slotID: Int, adUnit: String) {
        loadBanner(adSize: AdSizeBanner, adUnitID: adUnit, in: containerView, rootViewController: rootViewController, slotID: slotID)
    }

    func removeBanner(slotID: Int) {
        bannerViews[slotID]?.delegate = nil
        bannerViews[slotID]?.removeFromSuperview()
        bannerViews[slotID] = nil
    }

    func removeAllBanners() {
        bannerViews.values.forEach {
            $0.delegate = nil
            $0.removeFromSuperview()
        }
        bannerViews.removeAll()
    }
}

// MARK: - App Open
extension AdmobManager {

    func loadAppOpen() {
        AppOpenAd.load(with: AdMobTestIDs.appOpen, request: Request()) { [weak self] ad, error in
            if let error = error {
                print("❌ App Open Failed: \(error.localizedDescription)")
                return
            }

            guard let ad = ad else {
                print("❌ App Open Ad is nil")
                return
            }

            self?.appOpenAd = ad
            print("✅ App Open Loaded")
        }
    }

    func showAppOpen(from viewController: UIViewController) {
        guard let ad = appOpenAd else {
            print("⚠️ App Open Ad is not ready")
            return
        }

        appOpenAd = nil
        ad.present(from: viewController)
        print("✅ App Open Presented")

        /// Preload next App Open ad
        loadAppOpen()
    }
}

// MARK: - Interstitial
extension AdmobManager {

    func loadInterstitial() {
        print("Loading Interstitial...")

        InterstitialAd.load(with: AdMobTestIDs.interstitial, request: Request()) { [weak self] ad, error in
            if let error = error {
                print("❌ Interstitial Failed: " + "\(error.localizedDescription)")
                return
            }

            guard let ad = ad else {
                print("❌ Interstitial Ad is nil")
                return
            }

            self?.interstitialAd = ad
            ad.fullScreenContentDelegate = self
            print("✅ Interstitial Loaded")
        }
    }

    func showInterstitial(from viewController: UIViewController) {
        guard let ad = interstitialAd else {
            print("⚠️ Interstitial Ad is not ready")
            return
        }

        interstitialAd = nil
        ad.present(from: viewController)
        print("✅ Interstitial Presented")
    }
}

// MARK: - Rewarded
extension AdmobManager {

    func loadRewarded() {
        print("Loading Rewarded...")

        RewardedAd.load(with: AdMobTestIDs.rewarded, request: Request()) { [weak self] ad, error in
            if let error = error {
                print("❌ Rewarded Failed: " + "\(error.localizedDescription)")
                return
            }

            guard let ad = ad else {
                print("❌ Rewarded Ad is nil")
                return
            }

            self?.rewardedAd = ad
            print("✅ Rewarded Loaded")
        }
    }

    func showRewarded(from viewController: UIViewController, completion: @escaping () -> Void) {
        guard let ad = rewardedAd else {
            print("⚠️ Rewarded Ad is not ready")
            return
        }

        rewardedAd = nil

        ad.present(from: viewController) {
            let reward = ad.adReward
            print("🎁 Reward Earned: " + "\(reward.amount) \(reward.type)")
            completion()
        }
    }
}

// MARK: - Rewarded Interstitial
extension AdmobManager {

    func loadRewardedInterstitial() {
        print("Loading Rewarded Interstitial...")

        RewardedInterstitialAd.load(with: AdMobTestIDs.rewardedInterstitial, request: Request()) { [weak self] ad, error in
            if let error = error {
                print("❌ Rewarded Interstitial Failed: " + "\(error.localizedDescription)")
                return
            }

            guard let ad = ad else {
                print("❌ Rewarded Interstitial Ad is nil")
                return
            }

            self?.rewardedInterstitialAd = ad
            print("✅ Rewarded Interstitial Loaded")
        }
    }

    func showRewardedInterstitial(from viewController: UIViewController, completion: @escaping () -> Void) {
        guard let ad = rewardedInterstitialAd else {
            print("⚠️ Rewarded Interstitial is not ready")
            return
        }

        rewardedInterstitialAd = nil

        ad.present(from: viewController) {
            let reward = ad.adReward
            print("🎁 Reward Earned: " + "\(reward.amount) \(reward.type)")
            completion()
        }
    }
}

// MARK: - Native
extension AdmobManager {

    func loadNative(from viewController: UIViewController) {
        print("Loading Native...")

        adLoader = AdLoader(
            adUnitID: AdMobTestIDs.Native.standard,
            rootViewController: viewController,
            adTypes: [.native],
            options: nil
        )

        adLoader?.delegate = self
        adLoader?.load(Request())
    }

    func loadNativeVideo(from viewController: UIViewController) {
        print("Loading Native Video...")

        adLoader = AdLoader(
            adUnitID: AdMobTestIDs.Native.video,
            rootViewController: viewController,
            adTypes: [.native],
            options: nil
        )

        adLoader?.delegate = self
        adLoader?.load(Request())
    }
}

// MARK: - BannerViewDelegate
extension AdmobManager: BannerViewDelegate {

    func bannerViewDidReceiveAd(_ bannerView: BannerView) {
        print("✅ Banner loaded")
    }

    func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: any Error) {
        print("❌ Banner failed: \(error.localizedDescription)")
    }
}

// MARK: - FullScreenContentDelegate
extension AdmobManager: FullScreenContentDelegate {

    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("Ad will present")
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("Ad dismissed")

        if ad is InterstitialAd {
            loadInterstitial()
        } else if ad is RewardedAd {
            loadRewarded()
        } else if ad is RewardedInterstitialAd {
            loadRewardedInterstitial()
        }
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: any Error) {
        print("❌ Failed to present: \(error.localizedDescription)")
    }
}

// MARK: - AdLoaderDelegate
extension AdmobManager: AdLoaderDelegate {

    func adLoader(_ adLoader: AdLoader, didFailToReceiveAdWithError error: any Error) {
        print("❌ Native ad failed: \(error.localizedDescription)")
    }

    func adLoaderDidFinishLoading(_ adLoader: AdLoader) {
        print("✅ Native ad loading finished")
    }
}
