import Accessibility
import SwiftUI

struct SaleServicePickerScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel: SaleServicePickerViewModel

    var body: some View {
        @Bindable var picker = viewModel.picker

        NavigationStack {
            Group {
                if viewModel.choices.isEmpty {
                    VStack(spacing: 0) {
                        CatalogueSearchField(
                            title: "sales.services.search",
                            query: $picker.query,
                            showsFocusButton: false
                        )
                        SaleServicePickerContent(
                            retryCategorySearch: picker.retryCategorySearch,
                            state: picker.state,
                            visibleServices: picker.visibleServices,
                            hasNoSearchResults: picker.hasNoSearchResults,
                            filter: $picker.filter,
                            isBusy: viewModel.isBusy,
                            canSelectServices: viewModel.canSelectServices,
                            hasSelectionError: viewModel.hasSelectionError,
                            isSelectionUnavailable: viewModel.isSelectionUnavailable,
                            onSelect: viewModel.requestSelection,
                            onRetrySelection: viewModel.retrySelection,
                            onReload: viewModel.reloadCatalogue
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .navigationTitle(Text(viewModel.pickerTitle))
                    .navigationBarTitleDisplayMode(usesCompactTitle ? .inline : .automatic)
                    .safeAreaInset(edge: .bottom) {
                        FormDictationButton(target: viewModel)
                    }
                } else {
                    SaleConceptReviewContent(viewModel: viewModel)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("sales.close") {
                        dismiss()
                    }
                }
            }
        }
        .task(id: viewModel.observationRequestID) {
            guard viewModel.observationRequestID != nil else { return }
            await viewModel.loadCatalogue()
        }
        .task(id: viewModel.selectionRequestID) {
            guard viewModel.selectionRequestID != nil else { return }
            await viewModel.submitSelection()
        }
        .onChange(of: viewModel.hasAcceptedSelection) { _, accepted in
            if accepted {
                announce(viewModel.choices.isEmpty ? "sales.services.added" : .dictationAdded)
                dismiss()
            }
        }
        .onChange(of: viewModel.hasSelectionError) { _, failed in
            if failed {
                announce(viewModel.choices.isEmpty ? "sales.services.error.title" : .dictationFailed)
            }
        }
        .onChange(of: viewModel.isSelectionUnavailable) { _, unavailable in
            if unavailable {
                announce("sales.services.unavailable.title")
            }
        }
        .onChange(of: viewModel.picker.state) { _, state in
            if state == .failed {
                announce("sales.services.catalogue.error.title")
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { viewModel.discardChoices() }
        }
        .onDisappear {
            viewModel.close()
        }
    }

    private var usesCompactTitle: Bool {
        horizontalSizeClass == .compact || dynamicTypeSize.isAccessibilitySize
    }

    private func announce(_ resource: LocalizedStringResource) {
        var resource = resource
        resource.locale = locale
        AccessibilityNotification.Announcement(String(localized: resource)).post()
    }
}

extension SaleServicePickerScreen {
    init(
        makeViewModel: @MainActor @Sendable () -> SaleServicePickerViewModel
    ) {
        _viewModel = State(initialValue: makeViewModel())
    }
}

#Preview("Service selector", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    @Previewable @Environment(\.salesPreviewModels) var models
    if let draft = models[SalesPreviewFixtures.workday.sales[2].id] {
        SaleServicePickerScreen {
            dependencies.makeSaleServicePicker(for: draft)
        }
    }
}

#Preview("Counter selector", traits: .modifier(FormDictationPreview())) {
    SaleServicePickerScreen {
        FormDictationPreview.salePicker()
    }
}
