import SwiftUI

struct SaleConceptReviewContent: View {
    let viewModel: SaleServicePickerViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var headerFocused: Bool

    var body: some View {
        Form {
            if viewModel.canEditChoices {
                Section {
                    Text(.dictationMatchGuide)
                        .accessibilityFocused($headerFocused)
                }
                editableChoices
            } else if !viewModel.isBusy {
                catalogueStatus
            }
            Section {
                if viewModel.hasSelectionError || viewModel.isSelectionUnavailable {
                    Text(.dictationFailed)
                        .font(.headline)
                }
                if viewModel.isBusy {
                    ProgressView("sales.services.adding")
                } else {
                    Button(action: viewModel.requestChoices) {
                        Text(viewModel.hasSelectionError ? .dictationRetry : .dictationAdd)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .primaryActionStyle()
                    .disabled(!viewModel.canSubmitChoices)
                    Button(action: viewModel.discardChoices) {
                        Text(.dictationDiscard)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .navigationTitle(Text(.dictationMatchTitle))
        .navigationBarTitleDisplayMode(dynamicTypeSize.isAccessibilitySize ? .inline : .automatic)
        .onAppear { headerFocused = true }
        .onChange(of: viewModel.canEditChoices) { _, editable in
            if editable { headerFocused = true }
        }
    }

    private var editableChoices: some View {
        ForEach(viewModel.choices) { choice in
            Section {
                quantity(choice)
                if let service = viewModel.currentService(for: choice) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(.dictationSelected)
                            .font(.subheadline.bold())
                        details(service)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isSelected)
                    Button {
                        viewModel.search(choice.query, for: choice.id)
                    } label: {
                        Text(.dictationChange(choice.id + 1))
                            .frame(minHeight: 44)
                    }
                } else {
                    search(choice)
                }
            } header: {
                Text(.dictationLine(choice.id + 1))
                    .textCase(nil)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    private var catalogueStatus: some View {
        Section {
            switch viewModel.picker.state {
            case .idle, .loading:
                ProgressView("sales.services.loading")
            case .empty:
                Text("sales.services.empty.title")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Text("sales.services.empty.message")
            case .failed:
                Text("sales.services.catalogue.error.title")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Text("sales.services.catalogue.error.message")
            case .content:
                Text(.dictationErrorChanged)
            }
            if viewModel.picker.state == .failed || viewModel.picker.state == .empty {
                Button(action: viewModel.reloadCatalogue) {
                    Text("sales.services.reload")
                        .frame(minHeight: 44)
                }
            }
        }
    }

    private func quantity(_ choice: SaleConceptChoice) -> some View {
        SaleLineQuantityControl(
            title: .dictationUnits(choice.quantity),
            name: .dictationUnitsLabel(choice.id + 1),
            increaseLabel: .dictationUnitsIncrease(choice.id + 1),
            decreaseLabel: .dictationUnitsDecrease(choice.id + 1),
            quantity: choice.quantity,
            onIncrease: increaseAction(for: choice.id),
            onDecrease: decreaseAction(for: choice.id)
        )
    }

    private func increaseAction(for index: Int) -> (@MainActor () -> Void)? {
        guard viewModel.canIncreaseQuantity(for: index) else { return nil }
        return { viewModel.increaseQuantity(for: index) }
    }

    private func decreaseAction(for index: Int) -> (@MainActor () -> Void)? {
        guard viewModel.canDecreaseQuantity(for: index) else { return nil }
        return { viewModel.decreaseQuantity(for: index) }
    }

    @ViewBuilder
    private func search(_ choice: SaleConceptChoice) -> some View {
        if choice.service != nil {
            Text(.dictationChanged)
                .font(.headline)
        }
        TextField(text: Binding(
            get: { choice.query },
            set: { viewModel.search($0, for: choice.id) }
        ), axis: .vertical) {
            Text(.dictationQuery(choice.id + 1))
        }
        .textFieldStyle(.roundedBorder)
        .frame(minHeight: 44)
        .accessibilityLabel(Text(.dictationQuery(choice.id + 1)))
        let matches = viewModel.matches(for: choice)
        if matches.isEmpty {
            Text(.dictationNoMatch)
        }
        ForEach(matches) { service in
            if viewModel.isDistinct(service) {
                Button {
                    viewModel.select(service, for: choice.id)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        details(service)
                        Text(.dictationPick)
                            .foregroundStyle(.tint)
                            .fontWeight(.semibold)
                    }
                    .contentShape(.interaction, Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(Text(.dictationChoose(choice.id + 1)))
            } else {
                details(service)
                Text(.dictationSame)
            }
        }
    }

    private func details(_ service: Service) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(service.name)
                .font(.headline)
            Text(service.type == .professional ? .servicesTypeProfessional : .servicesTypeProduct)
            Text(
                service.price.amount,
                format: Decimal.FormatStyle.Currency(code: service.price.currency.rawValue, locale: locale)
            )
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(.interaction, Rectangle())
    }
}

#Preview("Match concepts", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model = FormDictationPreview.salePicker()
    NavigationStack {
        SaleConceptReviewContent(viewModel: model)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("sales.close") {}
                }
            }
            .task {
                await model.loadCatalogue()
                guard let context = model.dictationContext else { return }
                let proposal = DictationProposal(concepts: [
                    DictatedConcept(name: "corte", quantity: 1),
                    DictatedConcept(name: "champú", quantity: 2)
                ])
                _ = model.applyDictation(proposal, to: context)
                model.select(ServicePreviewFixtures.standard.professionalService, for: 0)
            }
    }
}

#Preview("Empty catalogue during review", traits: .modifier(FormDictationPreview())) {
    @Previewable @State var model: SaleServicePickerViewModel?
    NavigationStack {
        if let model {
            SaleConceptReviewContent(viewModel: model)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("sales.close") {}
                    }
                }
        } else {
            ProgressView()
                .task { model = await FormDictationPreview.emptyCatalogue() }
        }
    }
}
