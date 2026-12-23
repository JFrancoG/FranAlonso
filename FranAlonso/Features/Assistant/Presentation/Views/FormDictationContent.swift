import SwiftUI

struct FormDictationContent: View {
    @Bindable var viewModel: FormDictationViewModel
    let onApply: @MainActor () -> Void
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var statusFocused: Bool

    var body: some View {
        Form {
            switch viewModel.state {
            case .ready:
                Section {
                    if let product = viewModel.productName {
                        Text(product).font(.headline)
                    }
                    Text(helpText)
                    Text(.dictationPrivacy)
                    Text(.dictationLimit)
                }
                action(.dictationStart, symbol: "mic", perform: viewModel.start)
            case .preparing:
                LoadingStateView(label: .dictationPreparing)
            case .listening:
                Section {
                    status(.dictationListening, symbol: "waveform")
                    Text(.dictationElapsed(viewModel.elapsed))
                        .monospacedDigit()
                }
                action(.dictationStop, symbol: "stop.circle", perform: viewModel.stop)
            case .processing:
                LoadingStateView(label: .dictationProcessing)
            case .review:
                if let proposal = viewModel.proposal {
                    review(proposal)
                }
            case .failed(let error):
                Section {
                    status(error.message, symbol: "exclamationmark.triangle")
                }
                if error != .changed {
                    action(.dictationAgain, symbol: "mic", perform: viewModel.start)
                }
            }
        }
        .onChange(of: viewModel.state) { _, state in
            switch state {
            case .review, .listening, .failed:
                statusFocused = true
            default:
                statusFocused = false
            }
        }
    }

    private var helpText: LocalizedStringResource {
        switch viewModel.context.scope {
        case .product: .dictationHelpProduct
        case .service: .dictationHelpService
        case .stock: .dictationHelpStock
        case .sale: .dictationHelpSale
        case .invoice: .dictationHelpInvoice
        }
    }

    private var reviewText: LocalizedStringResource {
        switch viewModel.context.scope {
        case .sale: .dictationSaleReview
        case .invoice: .dictationInvoiceReview
        case .stock: .dictationStockSelection
        case .service, .product: .dictationSelection
        }
    }

    @ViewBuilder
    private func review(_ proposal: DictationProposal) -> some View {
        Section {
            status(.dictationReview, symbol: "checklist")
            Text(reviewText)
            if let category = proposal.category {
                Text(.dictationCategory(category))
            }
        }
        Section {
            ForEach(proposal.concepts.indices, id: \.self) { index in
                let item = proposal.concepts[index]
                toggle(.dictationItem(item.quantity, item.name), value: Binding(
                    get: { viewModel.chosenConcepts.contains(index) },
                    set: { viewModel.selectConcept(index, included: $0) }
                ))
            }
            ForEach(BillingFiscalField.allCases, id: \.self) { field in
                if let value = proposal.recipient[field] {
                    Toggle(isOn: Binding(
                        get: { viewModel.chosenFields.contains(field) },
                        set: { viewModel.selectField(field, included: $0) }
                    )) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(field.localizedTitle).font(.headline)
                            Text(value)
                                .privacySensitive()
                                .speechSpellsOutCharacters(field == .postalCode || field == .taxIdentifier)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(minHeight: 44)
                }
            }
            if let name = proposal.name {
                toggle(.dictationName(name), value: $viewModel.useName)
            }
            if let price = proposal.price {
                let amount = price.amount.formatted(.currency(code: price.currency.rawValue).locale(locale))
                toggle(.dictationPrice(amount), value: $viewModel.usePrice)
            }
            if let product = viewModel.productName {
                toggle(.dictationConfirm(product), value: $viewModel.confirmProduct)
            }
            if let movement = viewModel.movementLabel {
                toggle(movement, value: $viewModel.useMovement)
            }
            if let reason = proposal.reason {
                toggle(.dictationReason(reason), value: $viewModel.useReason)
            }
        }
        if viewModel.context.scope == .sale {
            action(.dictationSearch, symbol: "magnifyingglass", perform: onApply)
                .disabled(!viewModel.canApply)
        } else {
            action(.dictationUse, symbol: "square.and.arrow.down", perform: onApply)
                .disabled(!viewModel.canApply)
        }
    }

    private func status(_ text: LocalizedStringResource, symbol: String) -> some View {
        Label {
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol)
                .accessibilityHidden(true)
        }
        .font(.headline)
        .accessibilityAddTraits(.isHeader)
        .accessibilityFocused($statusFocused)
    }

    private func toggle(_ text: LocalizedStringResource, value: Binding<Bool>) -> some View {
        Toggle(isOn: value) {
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(minHeight: 44)
    }

    private func action(
        _ title: LocalizedStringResource,
        symbol: String,
        perform: @escaping @MainActor () -> Void
    ) -> some View {
        Button(action: perform) {
            Label {
                Text(title)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: symbol)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .primaryActionStyle()
    }
}

private extension DictationFailure {
    var message: LocalizedStringResource {
        switch self {
        case .model: .dictationErrorModel
        case .language: .dictationErrorLanguage
        case .assets: .dictationErrorAssets
        case .permission: .dictationErrorPermission
        case .busy: .dictationErrorBusy
        case .interrupted: .dictationErrorInterrupted
        case .tooLong: .dictationErrorLong
        case .unclear: .dictationErrorUnclear
        case .changed: .dictationErrorChanged
        case .unavailable: .dictationErrorUnavailable
        }
    }
}

#Preview("Service review", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.model(.service)
    FormDictationContent(viewModel: model) {}
        .task {
            model.start()
            await model.perform(model.work)
            model.stop()
            await model.perform(model.work)
        }
}

#Preview("Stock review", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.model(.stock(ProductPreviewFixtures.standard.primaryProduct))
    FormDictationContent(viewModel: model) {}
        .task {
            model.start()
            await model.perform(model.work)
            model.stop()
            await model.perform(model.work)
        }
}

#Preview("Listening", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.model(.product)
    FormDictationContent(viewModel: model) {}
        .task {
            model.start()
            await model.perform(model.work)
        }
}

#Preview("Denied", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.model(.product, denied: true)
    FormDictationContent(viewModel: model) {}
        .task {
            model.start()
            await model.perform(model.work)
        }
}

#Preview("Sale review", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.model(.sale)
    FormDictationContent(viewModel: model) {}
        .task {
            model.start()
            await model.perform(model.work)
            model.stop()
            await model.perform(model.work)
        }
}

#Preview("Invoice review", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.model(.invoice)
    FormDictationContent(viewModel: model) {}
        .task {
            model.start()
            await model.perform(model.work)
            model.stop()
            await model.perform(model.work)
        }
}
