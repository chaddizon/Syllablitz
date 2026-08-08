import SwiftUI
import GoogleMobileAds

/// A real AdMob anchored adaptive banner, wrapped for SwiftUI.
struct BannerAdView: UIViewRepresentable {
    let adUnitID: String
    let width: CGFloat

    func makeUIView(context: Context) -> BannerView {
        // largeAnchoredAdaptiveBanner is the sizing function confirmed in
        // Google's current docs. If you want a more compact standard
        // banner instead, check developers.google.com/admob/ios/banner
        // for other sizing options — didn't want to guess at an
        // unverified function name here.
        let adSize = largeAnchoredAdaptiveBanner(width: width)
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.rootViewController = context.coordinator.rootViewController()
        banner.delegate = context.coordinator
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        func rootViewController() -> UIViewController? {
            UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first?
                .windows
                .first(where: \.isKeyWindow)?
                .rootViewController
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            print("Banner ad loaded.")
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            print("Banner ad failed to load: \(error.localizedDescription)")
        }
    }
}
