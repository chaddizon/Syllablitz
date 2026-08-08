import SwiftUI

/// Not an ad UI itself — AdMob's interstitial presents as its own modal
/// on top of the app. This view is just the transition point: black
/// background so there's no flash of the wrong screen while the real ad
/// is being presented, and it calls `onDone` once the ad is dismissed
/// (or immediately, if no ad was ready to show).
struct InterstitialGateView: View {
    let onDone: () -> Void

    var body: some View {
        Color.black
            .ignoresSafeArea()
            .onAppear {
                AdManager.shared.presentInterstitial(completion: onDone)
            }
    }
}
