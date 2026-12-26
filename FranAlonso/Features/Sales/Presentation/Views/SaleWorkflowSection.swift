import SwiftUI

struct SaleWorkflowSection: View {
    let viewModel: SaleDraftViewModel
    let isWorking: Bool
    let onAdvance: @MainActor (SaleProgressAction) -> Void
    let onPayment: @MainActor () -> Void
    let paymentIsFocused: AccessibilityFocusState<Bool>.Binding
    var onSelectBilling: @MainActor () -> Void = {}
    var billingIsFocused: AccessibilityFocusState<Bool>.Binding?

    @Environment(\.locale) private var locale

    var body: some View {
        if viewModel.showsWorkflow {
            Section {
                if viewModel.prioritizesCheckout, let total = viewModel.calculation?.total {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("sales.totals.total").font(.headline)
                        Text(total.amount, format: .currency(code: total.currency.rawValue).locale(locale))
                            .font(.title.bold())
                        if let method = viewModel.checkoutMethod {
                            Text(method)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
                ForEach(Array(viewModel.progressActions.enumerated()), id: \.offset) { _, action in
                    Button {
                        onAdvance(action)
                    } label: {
                        Text(viewModel.title(for: action)).frame(minHeight: 44)
                    }
                    .disabled(isWorking)
                }
                if viewModel.showsPayment {
                    methodPicker
                    Button(action: onPayment) {
                        Text(viewModel.paymentActionTitle).frame(minHeight: 44)
                    }
                    .disabled(isWorking || !viewModel.canRegisterPayment)
                    .accessibilityFocused(paymentIsFocused)
                }
                if viewModel.awaitsDocument {
                    Text("sales.payment.documentPending").fixedSize(horizontal: false, vertical: true)
                    if let billingIsFocused {
                        Button(action: onSelectBilling) {
                            Text("billing.selection.open").frame(minHeight: 44)
                        }
                        .disabled(isWorking || !viewModel.canSelectBilling)
                        .accessibilityFocused(billingIsFocused)
                    }
                }
            } header: {
                Text(viewModel.workflowTitle)
                    .foregroundStyle(.textPrimary)
                    .textCase(nil)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    private var methodPicker: some View {
        Picker("sales.history.paymentMethod", selection: paymentMethod) {
            Text("sales.payment.chooseMethod")
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
                .tag(nil as PaymentMethod?)
            Text("sales.history.cash").frame(minHeight: 44).tag(PaymentMethod.cash as PaymentMethod?)
            Text("sales.history.card").frame(minHeight: 44).tag(PaymentMethod.card as PaymentMethod?)
        }
        .pickerStyle(.inline)
        .disabled(isWorking)
    }

    private var paymentMethod: Binding<PaymentMethod?> {
        Binding { viewModel.selectedPaymentMethod } set: { viewModel.selectPaymentMethod($0) }
    }
}

#Preview("Workflow", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.salesPreviewModels) var models
    @Previewable @AccessibilityFocusState var paymentIsFocused: Bool
    if let model = models[SalesPreviewFixtures.workday.sales[4].id] {
        Form {
            SaleWorkflowSection(
                viewModel: model,
                isWorking: false,
                onAdvance: { _ in },
                onPayment: {},
                paymentIsFocused: $paymentIsFocused
            )
        }
    }
}

#Preview("Document selection entry", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.salesPreviewModels) var models
    @Previewable @AccessibilityFocusState var paymentIsFocused: Bool
    @Previewable @AccessibilityFocusState var billingIsFocused: Bool
    if let model = models[SalesPreviewFixtures.workday.sales[5].id] {
        Form {
            SaleWorkflowSection(
                viewModel: model,
                isWorking: false,
                onAdvance: { _ in },
                onPayment: {},
                paymentIsFocused: $paymentIsFocused,
                onSelectBilling: {},
                billingIsFocused: $billingIsFocused
            )
        }
    }
}
