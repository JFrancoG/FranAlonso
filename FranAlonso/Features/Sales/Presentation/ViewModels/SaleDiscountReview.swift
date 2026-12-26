import Foundation

/// A disposable projection of one proposed change. The accepted sale and the pending queue remain untouched.
struct SaleDiscountReview: Identifiable, Equatable {
    let id: UUID
    let discount: Discount?
    let current: Money
    let proposed: SaleCalculation
    let line: SaleLineCalculation?
    let global: Discount?
    let hasLineDiscounts: Bool

    var explanation: LocalizedStringResource? {
        guard global != nil else { return nil }
        return hasLineDiscounts ? .salesDiscountReviewOrder : .salesDiscountReviewRounding
    }
}

extension SaleDiscountReview {
    /// Uses the same draft policy and tax-inclusive, per-line rounding as the eventual acceptance.
    init(
        sale: Sale,
        currency: Currency,
        target: SaleDiscountDestination.Target,
        discount: Discount?
    ) throws {
        let policy = SaleDraftEditingPolicy()
        let calculator = SaleCalculator()
        let edited: Sale
        switch target {
        case let .line(id):
            edited = try policy.settingDiscount(discount, for: id, in: sale)
        case .global:
            edited = try policy.settingGlobalDiscount(discount, in: sale)
        }
        let calculation = try calculator.calculate(sale: edited, currency: currency)
        let line: SaleLineCalculation?
        switch target {
        case let .line(id):
            guard let match = calculation.lineCalculations.first(where: { $0.id == id }) else {
                throw SaleError.lineNotFound
            }
            line = match
        case .global:
            line = nil
        }
        self.init(
            id: UUID(),
            discount: discount,
            current: try calculator.calculate(sale: sale, currency: currency).total,
            proposed: calculation,
            line: line,
            global: edited.globalDiscount?.discount,
            hasLineDiscounts: edited.lines.contains { $0.discount != nil }
        )
    }
}
