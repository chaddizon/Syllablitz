import Foundation
import StoreKit
import Combine

/// Handles the "Remove Ads" one-time purchase via StoreKit 2.
///
/// IMPORTANT SETUP STEP (can't be done from code): this product must
/// exist in App Store Connect → your app → Monetization → In-App
/// Purchases, as a Non-Consumable, with the exact product ID below.
/// Nothing here becomes real until that product exists there.
@MainActor
final class PurchaseManager: NSObject, ObservableObject {
    static let shared = PurchaseManager()

    // Must match the Product ID you create in App Store Connect exactly.
    static let removeAdsProductID = "com.chaddizon.Syllablitz.removeads"

    @Published private(set) var hasRemovedAds = false
    @Published private(set) var removeAdsProduct: Product?
    @Published private(set) var isPurchasing = false

    private var updatesTask: Task<Void, Never>?

    private override init() {
        super.init()
        updatesTask = Task { await observeTransactionUpdates() }
        Task {
            await loadProduct()
            await refreshEntitlements()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.removeAdsProductID])
            removeAdsProduct = products.first
        } catch {
            print("Failed to load products: \(error.localizedDescription)")
        }
    }

    func purchaseRemoveAds() async {
        guard let product = removeAdsProduct else {
            print("Remove Ads product hasn't loaded yet — check the product ID exists in App Store Connect.")
            return
        }
        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    hasRemovedAds = true
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            print("Purchase failed: \(error.localizedDescription)")
        }
    }

    /// Standard "Restore Purchases" entry point — required by App Review
    /// for any app with non-consumable IAPs.
    func restorePurchases() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    private func refreshEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == Self.removeAdsProductID {
                hasRemovedAds = true
            }
        }
    }

    private func observeTransactionUpdates() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result, transaction.productID == Self.removeAdsProductID {
                await transaction.finish()
                hasRemovedAds = true
            }
        }
    }
}
