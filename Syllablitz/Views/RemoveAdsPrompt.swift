import SwiftUI

/// A small, deliberately understated entry point for the $2 IAP — shows
/// on the two highest-traffic screens (menu, results), so it needs to
/// be noticeable without competing with the primary action (Play / Next
/// level).
struct RemoveAdsPrompt: View {
    @ObservedObject var purchases: PurchaseManager

    var body: some View {
        if purchases.hasRemovedAds {
            Text("Ads removed — thanks for your support! 🎉")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: "#0F766E"))
        } else {
            Button(action: { Task { await purchases.purchaseRemoveAds() } }) {
                Text("Remove ads — $2")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
                    .underline(true, pattern: .dot)
            }
        }
    }
}
