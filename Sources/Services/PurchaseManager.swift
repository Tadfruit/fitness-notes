import Foundation
import StoreKit

@MainActor
final class PurchaseManager: ObservableObject {
    @Published var isPurchased = false
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var purchaseError: String?

    private let lifetimeProductID = "com.trison.fitness.lifetime"

    init() {
        Task {
            await checkEntitlements()
            await loadProducts()
            await listenForTransactions()
        }
    }

    var isFreeAccessRevoked: Bool {
        !isPurchased
    }

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: [lifetimeProductID])
            products = storeProducts
        } catch {
            purchaseError = "加载商品信息失败"
        }
    }

    func purchase(_ product: Product) async {
        isLoading = true
        purchaseError = nil

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                isPurchased = true
                await transaction.finish()
            case .userCancelled:
                purchaseError = "已取消"
            case .pending:
                purchaseError = "购买处理中，请稍候"
            @unknown default:
                purchaseError = "未知错误"
            }
        } catch {
            purchaseError = error.localizedDescription
        }

        isLoading = false
    }

    func restorePurchases() async {
        isLoading = true
        purchaseError = nil

        do {
            try await AppStore.sync()
            await checkEntitlements()

            if !isPurchased {
                purchaseError = "未找到之前的购买记录"
            }
        } catch {
            purchaseError = "恢复购买失败：\(error.localizedDescription)"
        }

        isLoading = false
    }

    private func checkEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == lifetimeProductID {
                if let expirationDate = transaction.expirationDate,
                   expirationDate < Date() {
                    continue
                }
                isPurchased = true
                return
            }
        }
        isPurchased = false
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result,
               transaction.productID == lifetimeProductID {
                isPurchased = true
                await transaction.finish()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safe):
            return safe
        case .unverified:
            throw PurchaseError.unverified
        }
    }

    enum PurchaseError: LocalizedError {
        case unverified

        var errorDescription: String? {
            "购买验证失败"
        }
    }

    #if DEBUG
    func debugUnlock() {
        isPurchased = true
        purchaseError = nil
    }
    #endif
}
