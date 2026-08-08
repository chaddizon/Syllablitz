import Foundation
import UIKit
import GoogleMobileAds
import Combine
import AppTrackingTransparency
import AdSupport

/// Handles interstitial loading/presentation, and exposes the ad unit IDs
/// banner views should use.
///
/// IMPORTANT: Xcode automatically defines the `DEBUG` flag for
/// Simulator/device runs, and omits it for Release/Archive builds. That's
/// used here to switch between Google's official public test ad unit IDs
/// and the real ones — so every test run is guaranteed to use test ads,
/// with zero risk of accidentally interacting with your own live ads
/// (which AdMob's policy prohibits and can get an account suspended).
/// No manual swap-before-shipping step needed.
@MainActor
final class AdManager: NSObject, ObservableObject {
    static let shared = AdManager()

    /// How many completed rounds must pass before the next "next level"
    /// transition shows an interstitial.
    static let interstitialFrequency = 3

    #if DEBUG
    static let bannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    static let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"
    #else
    static let bannerAdUnitID = "ca-app-pub-4083304062265093/3600462484"
    static let interstitialAdUnitID = "ca-app-pub-4083304062265093/7812270310"
    #endif

    @Published private(set) var isInterstitialReady = false

    private var interstitial: InterstitialAd?
    private var pendingCompletion: (() -> Void)?

    private override init() {
        super.init()
    }

    /// Call once at app launch.
    /// Call once at app launch. Requests App Tracking Transparency
    /// permission first, then starts the Mobile Ads SDK — Google's own
    /// guidance is to wait for the ATT completion callback before
    /// starting ads, so that if permission is granted, the SDK can use
    /// the IDFA in ad requests from the very first one. This ordering
    /// also matters for App Review: apps bundling the Mobile Ads SDK
    /// get rejected under Guideline 2.1/5.1.2 if the ATT prompt can't
    /// be found, even if tracking wasn't the developer's intent.
    func start() {
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization { [weak self] _ in
                DispatchQueue.main.async {
                    self?.startMobileAdsSDK()
                }
            }
        } else {
            startMobileAdsSDK()
        }
    }

    private func startMobileAdsSDK() {
        MobileAds.shared.start(completionHandler: nil)
        Task { await loadInterstitial() }
    }

    func loadInterstitial() async {
        do {
            let ad = try await InterstitialAd.load(with: Self.interstitialAdUnitID, request: Request())
            ad.fullScreenContentDelegate = self
            interstitial = ad
            isInterstitialReady = true
        } catch {
            interstitial = nil
            isInterstitialReady = false
            print("Failed to load interstitial ad: \(error.localizedDescription)")
        }
    }

    /// Presents the interstitial if one is ready. `completion` always
    /// fires exactly once — immediately if no ad is available (never
    /// blocks the game on a missing ad), or once the presented ad is
    /// dismissed.
    func presentInterstitial(completion: @escaping () -> Void) {
        guard let interstitial else {
            completion()
            return
        }
        pendingCompletion = completion
        interstitial.present(from: nil)
    }
}

extension AdManager: FullScreenContentDelegate {
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        interstitial = nil
        isInterstitialReady = false
        let completion = pendingCompletion
        pendingCompletion = nil
        completion?()
        Task { await loadInterstitial() }
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        interstitial = nil
        isInterstitialReady = false
        let completion = pendingCompletion
        pendingCompletion = nil
        completion?()
        // Interstitials are one-time-use — preload the next one right
        // away so it's ready by the time it's needed again.
        Task { await loadInterstitial() }
    }
}
