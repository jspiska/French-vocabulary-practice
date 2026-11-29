import Combine
import StoreKit

enum SubscriptionProduct {
    static let beginner = "com.wittysports.frenchvocabtest.beginner.monthly"
    static let advanced = "com.wittysports.frenchvocabtest.advanced.monthly"
    static let all = [beginner, advanced]
}

@MainActor
final class CommerceStore: ObservableObject {
    @Published private(set) var products: [String: Product] = [:]
    @Published private(set) var activeProductIDs: Set<String> = []
    @Published private(set) var isEntitlementReady = false
    @Published var errorMessage: String?

    func loadProducts() async {
        errorMessage = nil
        do {
            let loadedProducts = try await Product.products(for: SubscriptionProduct.all)
            products = Dictionary(uniqueKeysWithValues: loadedProducts.map { ($0.id, $0) })
        } catch {
            errorMessage = "Subscriptions couldn't be loaded: \(error.localizedDescription)"
        }
    }

    func refreshEntitlements() async {
        var activeIDs = Set<String>()
        for await result in Transaction.currentEntitlements {
            switch result {
            case .verified(let transaction):
                guard transaction.revocationDate == nil else { continue }
                if let expirationDate = transaction.expirationDate, expirationDate <= .now {
                    continue
                }
                activeIDs.insert(transaction.productID)
            case .unverified(_, let error):
                errorMessage = "A purchase couldn't be verified: \(error.localizedDescription)"
            }
        }
        activeProductIDs = activeIDs
        isEntitlementReady = true
    }

    func observeTransactions() async {
        for await result in Transaction.updates {
            switch result {
            case .verified(let transaction):
                await transaction.finish()
                await refreshEntitlements()
            case .unverified(_, let error):
                errorMessage = "A purchase update couldn't be verified: \(error.localizedDescription)"
            }
        }
    }

    func purchase(productID: String) async -> Bool {
        errorMessage = nil
        guard let product = products[productID] else {
            errorMessage = "This subscription isn't available yet. Configure its product in App Store Connect and try again."
            return false
        }

        do {
            switch try await product.purchase() {
            case .success(let result):
                guard case .verified(let transaction) = result else {
                    errorMessage = "The App Store returned a purchase that couldn't be verified."
                    return false
                }
                await transaction.finish()
                await refreshEntitlements()
                return activeProductIDs.contains(productID)
            case .pending:
                errorMessage = "The purchase is awaiting approval."
                return false
            case .userCancelled:
                return false
            @unknown default:
                errorMessage = "The App Store returned an unknown purchase result."
                return false
            }
        } catch {
            errorMessage = "The purchase couldn't be completed: \(error.localizedDescription)"
            return false
        }
    }

    func restorePurchases() async {
        errorMessage = nil
        do {
            try await AppStore.sync()
            await refreshEntitlements()
        } catch {
            errorMessage = "Purchases couldn't be restored: \(error.localizedDescription)"
        }
    }
}
