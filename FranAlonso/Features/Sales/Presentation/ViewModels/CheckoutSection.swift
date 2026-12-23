import Foundation

/// A counter projection of the existing workday ordering, with separate payment and document queues.
struct CheckoutSection: Identifiable {
    enum Stage: Hashable {
        case payment, working, draft, document
    }

    let id: Stage
    let sales: [Sale]

    var hint: LocalizedStringResource {
        id == .document ? "checkout.documentHint" : "sales.workday.openHint"
    }

    var title: LocalizedStringResource {
        switch id {
        case .payment: "checkout.payment"
        case .working: "sales.workday.inProgress"
        case .draft: "checkout.drafts"
        case .document: "checkout.documents"
        }
    }

    static func sections(for board: WorkdaySales) -> [Self] {
        let unpaid = board.awaitingClosure.filter { $0.status == .awaitingPayment }
        let paid = board.awaitingClosure.filter {
            if case .awaitingDocument = $0.status {
                return true
            }
            return false
        }
        return [
            Self(id: .payment, sales: unpaid),
            Self(id: .working, sales: board.inProgress),
            Self(id: .draft, sales: board.upcoming),
            Self(id: .document, sales: paid)
        ].filter { !$0.sales.isEmpty }
    }

    /// Missing or invalid amounts must stay distinguishable from a genuine zero.
    func total(for sale: Sale) -> Money? {
        guard let currency = sale.lines.first?.unitPrice.currency else { return nil }
        return try? SaleCalculator().calculate(sale: sale, currency: currency).total
    }
}
