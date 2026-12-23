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

    private func summary(_ review: SaleStockConfirmation.PaymentReview) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(review.lines) { line in
                VStack(alignment: .leading, spacing: 6) {
                    Text(.checkoutItem(line.quantity, line.serviceName))
                        .font(.headline)
                    Text(.checkoutUnit(line.unitPrice.amount.formatted(
                        .currency(code: line.unitPrice.currency.rawValue).locale(locale)
                    )))
                    Text(line.linkedProductID == nil ? LocalizedStringResource("checkout.service") :
                        LocalizedStringResource("checkout.product"))
                        .font(.subheadline)
                }
                .accessibilityElement(children: .combine)
            }
            Divider()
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
