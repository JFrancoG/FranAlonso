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
        let sale: Sale
        let method: PaymentMethod
        let calculation: SaleCalculation
        let hasDiscounts: Bool
        private let amountsByID: [SaleLineID: SaleLineCalculation]

        var lines: [SaleLine] { sale.lines }
        var total: Money { calculation.total }
        var globalDiscount: Discount? { sale.globalDiscount?.discount }

        /// Matches the captured price by identity even when two services have the same title.
        func amounts(for id: SaleLineID) -> SaleLineCalculation? {
            amountsByID[id]
        }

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

extension SaleStockConfirmation.PaymentReview {
    init(sale: Sale, method: PaymentMethod, calculation: SaleCalculation) {
        self.sale = sale
        self.method = method
        self.calculation = calculation
        hasDiscounts = sale.globalDiscount != nil || sale.lines.contains { $0.discount != nil }
        amountsByID = Dictionary(uniqueKeysWithValues: calculation.lineCalculations.map { ($0.id, $0) })
    }
}
