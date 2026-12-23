import Foundation

/// A frozen advisory presentation; its identity belongs to the pending payment command.
struct SaleStockConfirmation: Identifiable, Equatable {
    struct Warning: Identifiable, Equatable {
        let id: SaleLineID
        let serviceName: String
        let projectedQuantity: Int
    }
    let id: UUID
    let warnings: [Warning]
    let stockUnavailable: Bool
    var review: PaymentReview?

    /// Frozen at the same time as the payment command. Amounts come from the accepted draft calculation.
    struct PaymentReview: Equatable {
        let lines: [SaleLine]
        let method: PaymentMethod
        let total: Money

        var methodTitle: LocalizedStringResource {
            switch method {
            case .cash: "checkout.review.cash"
            case .card: "checkout.review.card"
            }
        }
    }

    var title: LocalizedStringResource {
        review == nil ? "sales.stock.confirm.title" : "checkout.review.title"
    }

    var stockMessage: LocalizedStringResource? {
        if stockUnavailable {
            return "sales.stock.confirm.unknown"
        }
        return warnings.isEmpty ? nil : "sales.stock.confirm.message"
    }
}
