import SwiftUI

struct SaleStockConfirmationView: View {
    let confirmation: SaleStockConfirmation
    let onContinue: @MainActor () -> Void
    let onCancel: @MainActor () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let review = confirmation.review {
                        summary(review)
                    }
                    if let message = confirmation.stockMessage {
                        Text(message)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(confirmation.warnings) { warning in
                        Text(warning.serviceName).font(.headline).fixedSize(horizontal: false, vertical: true)
                        SaleStockWarningView(
                            serviceName: warning.serviceName,
                            projectedQuantity: warning.projectedQuantity
                        )
                    }
                    Button(action: onContinue) {
                        Text("sales.stock.confirm.continue").frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .primaryActionStyle()
                    Button(action: onCancel) {
                        Text("sales.stock.confirm.cancel").frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
            .navigationTitle(Text(confirmation.title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: onCancel) {
                        Text("sales.stock.confirm.cancel").frame(minWidth: 44, minHeight: 44)
                    }
                }
            }
        }
    }

    private func rate(_ discount: Discount) -> Text {
        Text(.salesDiscountValue(discount.percentage.formatted(
            .number.locale(locale).grouping(.never).precision(.significantDigits(1...38))
        )))
    }

    private func amount(_ label: LocalizedStringResource, _ money: Money) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
            Text(money.amount, format: .currency(code: money.currency.rawValue).locale(locale))
        }
        .accessibilityElement(children: .combine)
    }

    private func summary(_ review: SaleStockConfirmation.PaymentReview) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(review.lines) { line in
                VStack(alignment: .leading, spacing: 6) {
                    Text(.checkoutItem(line.quantity, line.serviceName))
                        .font(.headline)
                    Text(.checkoutUnit(line.unitPrice.amount.formatted(
                        .currency(code: line.unitPrice.currency.rawValue).locale(locale)
                    )))
                    if review.hasDiscounts, let values = review.amounts(for: line.id) {
                        if let discount = line.discount {
                            rate(discount)
                            amount(.salesDiscountReviewLineSaving, values.lineDiscountAmount)
                        }
                        if review.globalDiscount != nil {
                            amount(.salesDiscountReviewGlobalSaving, values.globalDiscountAmount)
                        }
                        amount(.salesDiscountReviewLineTotal, values.total)
                    }
                    Text(line.linkedProductID == nil ? LocalizedStringResource("checkout.service") :
                        LocalizedStringResource("checkout.product"))
                        .font(.subheadline)
                }
                .accessibilityElement(children: .combine)
            }
            Divider()
            if review.hasDiscounts {
                amount(.salesTotalsSubtotal, review.calculation.subtotal)
                amount(.salesDiscountReviewLines, review.calculation.lineDiscountAmount)
                if let discount = review.globalDiscount {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(.salesTotalsGlobalDiscount)
                        rate(discount)
                        Text(
                            review.calculation.globalDiscountAmount.amount,
                            format: .currency(code: review.total.currency.rawValue).locale(locale)
                        )
                    }
                    .accessibilityElement(children: .combine)
                }
                amount(.salesTotalsDiscount, review.calculation.discountAmount)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("sales.totals.total").font(.headline)
                Text(review.total.amount, format: .currency(code: review.total.currency.rawValue).locale(locale))
                    .font(.title.bold())
            }
            .accessibilityElement(children: .combine)
            Text(review.methodTitle).font(.headline)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Counter card review", traits: .modifier(CheckoutPreviewModifier())) {
    @Previewable @Environment(\.checkoutPreview) var sample
    if let sample {
        SaleStockConfirmationView(confirmation: sample.review, onContinue: {}, onCancel: {})
    }
}

#Preview("Stock confirmation", traits: .modifier(SaleStockPreviewModifier())) {
    @Previewable @Environment(\.saleStockPreviewModel) var model
    SaleStockConfirmationView(
        confirmation: SaleStockConfirmation(
            id: UUID(uuid: (12, 4, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, 1)),
            warnings: model?.confirmationWarnings ?? [],
            stockUnavailable: false
        ),
        onContinue: {},
        onCancel: {}
    )
}

#Preview("Stock unavailable", traits: .modifier(AppPreviewModifier())) {
    SaleStockConfirmationView(
        confirmation: SaleStockConfirmation(
            id: UUID(uuid: (12, 4, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, 2)),
            warnings: [],
            stockUnavailable: true
        ),
        onContinue: {},
        onCancel: {}
    )
}

#Preview("Discounted payment", traits: .modifier(SalesPreviewModifier())) {
    let sale = SalesPreviewFixtures.workday.sales[2]
    let review = SaleStockConfirmation.PaymentReview(
        sale: sale,
        method: .card,
        calculation: SalesPreviewFixtures.calculation(for: sale)
    )
    SaleStockConfirmationView(
        confirmation: SaleStockConfirmation(
            id: sale.id.rawValue,
            warnings: [],
            stockUnavailable: false,
            review: review
        ),
        onContinue: {},
        onCancel: {}
    )
}
