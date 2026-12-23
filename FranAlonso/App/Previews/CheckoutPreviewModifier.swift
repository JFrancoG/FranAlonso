import SwiftData
import SwiftUI

/// Keeps counter fixtures separate from the integrated client and workday demonstrations.
struct CheckoutPreviewModifier: PreviewModifier {
    struct Context {
        let base: AppPreviewModifier.Context
        let sections: [CheckoutSection]
        let unselected: SaleDraftViewModel
        let payment: SaleDraftViewModel
        let paid: SaleDraftViewModel
        let review: SaleStockConfirmation
    }

    static func makeSharedContext() async throws -> Context {
        let base = try CounterPreviewModifier.makeSharedContext()
        let cut = try SaleLine.upcoming(
            id: SaleLineID(rawValue: id(1)),
            serviceID: ServiceID(rawValue: id(2)),
            serviceName: "Corte",
            quantity: 1,
            unitPrice: Money(amount: Decimal(2420) / 100, currency: .eur),
            taxRate: TaxRate(percentage: 21),
            discount: nil,
            linkedProductID: nil
        )
        let item = try SaleLine.upcoming(
            id: SaleLineID(rawValue: id(3)),
            serviceID: ServiceID(rawValue: id(4)),
            serviceName: "Champú Brisa 250 ml",
            quantity: 1,
            unitPrice: Money(amount: Decimal(1550) / 100, currency: .eur),
            taxRate: TaxRate(percentage: 21),
            discount: nil,
            linkedProductID: ProductPreviewFixtures.standard.primaryProduct.id
        )
        var sale = try Sale.draft(
            id: SaleID(rawValue: id(5)),
            clientID: nil,
            createdAt: Date(timeIntervalSince1970: 1_790_000_000),
            lines: [cut, item]
        )
        try sale.start()
        for line in sale.lines {
            try sale.startLine(id: line.id)
            try sale.completeLine(id: line.id)
        }
        var paid = try Sale.draft(
            id: SaleID(rawValue: id(6)),
            clientID: nil,
            createdAt: Date(timeIntervalSince1970: 1_789_999_000),
            lines: [cut]
        )
        try paid.start()
        try paid.startLine(id: cut.id)
        try paid.completeLine(id: cut.id)
        try paid.registerPayment(
            id: PaymentID(rawValue: id(7)),
            method: .cash,
            paidAt: Date(timeIntervalSince1970: 1_789_999_300)
        )
        try SalesPreviewFixtures(sales: [sale, paid]).seed(in: base.modelContainer.mainContext)
        let model = base.dependencies.makeSaleDraft(SaleDraftDestination(id: id(8), saleID: sale.id, mode: .operate))
        let accepted = base.dependencies.makeSaleDraft(SaleDraftDestination(id: id(9), saleID: paid.id, mode: .operate))
        let unselected = base.dependencies.makeSaleDraft(
            SaleDraftDestination(id: id(11), saleID: sale.id, mode: .operate)
        )
        _ = try await unselected.load()
        _ = try await model.load()
        _ = try await accepted.load()
        model.selectPaymentMethod(.card)
        let calculation = try SaleCalculator().calculate(sale: sale, currency: .eur)
        let review = SaleStockConfirmation(
            id: id(10),
            warnings: [],
            stockUnavailable: false,
            review: .init(lines: sale.lines, method: .card, total: calculation.total)
        )
        return Context(
            base: base,
            sections: CheckoutSection.sections(for: WorkdaySalesPolicy()([sale, paid])),
            unselected: unselected,
            payment: model,
            paid: accepted,
            review: review
        )
    }

    func body(content: Content, context: Context) -> some View {
        content
            .modelContainer(context.base.modelContainer)
            .environment(\.appDependencies, context.base.dependencies)
            .environment(\.checkoutPreview, context)
    }

    private static func id(_ value: UInt8) -> UUID {
        UUID(uuid: (20, 4, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, value))
    }
}

extension EnvironmentValues {
    @Entry var checkoutPreview: CheckoutPreviewModifier.Context?
}
