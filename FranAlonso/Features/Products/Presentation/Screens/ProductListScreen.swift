import Accessibility
import SwiftUI

struct ProductListScreen: View {
    let observeServices: ObserveServicesUseCase
    let observeQuantity: ObserveProductQuantityUseCase?
    let makeProductForm: @MainActor @Sendable (ProductFormDestination) -> ProductFormViewModel
    let makeStockAdjustment: @MainActor @Sendable (StockAdjustmentDestination) -> StockAdjustmentViewModel
    @Environment(\.locale) private var locale
    @AccessibilityFocusState(for: .voiceOver) private var addButtonIsFocused: Bool
    @AccessibilityFocusState(for: .voiceOver) private var categoriesFocused: Bool
    @State private var hasNotifiedFailureLayout = false
    @State private var observationRequestID = UUID()
    @State private var priceRequestID = UUID()
    @State private var closingAdjustment: StockAdjustmentDestination?
    @State private var returnFocus: StockAdjustmentDestination?
    @State private var pendingFormCompletion: (
        destination: ProductFormDestination,
        completion: ProductFormScreen.Completion
    )?
    @State private var viewModel: ProductListViewModel

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 0) {
            CatalogueSearchField(title: .productsListSearchPrompt, query: $viewModel.query)
            ProductListContent(
                retryCategorySearch: viewModel.retryCategorySearch,
                state: viewModel.state,
                visibleProducts: viewModel.visibleProducts,
                hasNoSearchResults: viewModel.hasNoSearchResults,
                offers: viewModel.offers,
                pricesFailed: viewModel.showsPriceFailure,
                observeQuantity: observeQuantity,
                returnFocus: returnFocus,
                onSelect: viewModel.beginEditingProduct,
                onAdjust: viewModel.beginAdjustment,
                onRetryPrices: { priceRequestID = UUID() }
            ) {
                observationRequestID = UUID()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle(Text(.productsListTitle))
        .toolbar {
            if viewModel.categories != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: viewModel.manageCategories) {
                        Label {
                            Text(.categoriesTitle)
                        } icon: {
                            Image(systemName: "tag")
                        }
                        .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityFocused($categoriesFocused)
                }
            }
            ToolbarSpacer(.fixed, placement: .primaryAction)
            ToolbarItem(placement: .primaryAction) {
                Button(action: viewModel.beginCreatingProduct) {
                    Label {
                        Text(.productsListAdd)
                    } icon: {
                        Image(systemName: "plus")
                    }
                }
                .accessibilityFocused($addButtonIsFocused)
            }
        }
        .accessibilityDefaultFocus($addButtonIsFocused, true)
        .sheet(isPresented: categoryPresentation, onDismiss: { categoriesFocused = true }) {
            if let store = viewModel.categories {
                CategoryManagerScreen(scope: .products, store: store)
            }
        }
        .sheet(item: formDestination, onDismiss: restoreFormFocus) { destination in
            ProductFormScreen(
                destination: destination,
                makeViewModel: makeProductForm,
                makeStockAdjustment: makeStockAdjustment
            ) { completion in
                finishForm(destination, completion: completion)
            }
            .id(destination.id)
        }
        .sheet(item: adjustmentDestination, onDismiss: restoreAdjustmentFocus) { destination in
            StockAdjustmentScreen(destination: destination, makeViewModel: makeStockAdjustment) {
                closeAdjustment(destination)
            }
            .id(destination.id)
        }
        .task(id: priceRequestID) {
            await viewModel.loadPrices(using: observeServices)
        }
        .onChange(of: viewModel.showsPriceFailure) { _, isVisible in
            guard isVisible, viewModel.formDestination == nil, viewModel.adjustmentDestination == nil else { return }
            announce(.productsListPricesError)
        }
        .task(id: observationRequestID) {
            hasNotifiedFailureLayout = false
            await viewModel.load()
        }
        .onChange(of: viewModel.state) { _, newState in
            notifyFailureLayoutIfNeeded(newState)
        }
        .onChange(of: viewModel.hasNoSearchResults) { _, hasNoSearchResults in
            if hasNoSearchResults {
                announce(.productsListSearchEmptyTitle)
            }
        }
    }

    private var adjustmentDestination: Binding<StockAdjustmentDestination?> {
        let session = viewModel.adjustmentDestination
        return Binding {
            viewModel.adjustmentDestination
        } set: { destination in
            guard destination == nil, let session else { return }
            closeAdjustment(session)
        }
    }

    private func closeAdjustment(_ destination: StockAdjustmentDestination) {
        guard destination == viewModel.adjustmentDestination else { return }
        closingAdjustment = destination
        viewModel.finishAdjustment(destination.id)
    }

    private func restoreAdjustmentFocus() {
        defer { closingAdjustment = nil }
        guard viewModel.adjustmentDestination == nil, viewModel.formDestination == nil else { return }
        returnFocus = closingAdjustment
    }

    private var categoryPresentation: Binding<Bool> {
        Binding {
            viewModel.showingCategories
        } set: { showing in
            if !showing { viewModel.finishCategories() }
        }
    }

    private var formDestination: Binding<ProductFormDestination?> {
        let sessionID = viewModel.formDestination?.id

        return Binding {
            viewModel.formDestination
        } set: { destination in
            guard destination == nil, let sessionID else { return }
            guard viewModel.formDestination?.id == sessionID else { return }
            viewModel.finishFormSession(sessionID)
        }
    }

    private func finishForm(_ destination: ProductFormDestination, completion: ProductFormScreen.Completion) {
        guard viewModel.formDestination?.id == destination.id else { return }
        pendingFormCompletion = (destination, completion)
        addButtonIsFocused = false
        viewModel.finishFormSession(destination.id)
    }

    private func restoreFormFocus() {
        guard let pendingFormCompletion else { return }
        self.pendingFormCompletion = nil
        guard viewModel.formDestination == nil else { return }
        if pendingFormCompletion.destination.mode == .create || pendingFormCompletion.completion == .deactivated {
            addButtonIsFocused = true
        }
        switch pendingFormCompletion.completion {
        case .cancelled:
            break
        case .saved:
            announceFormCompletion(.productsFormSaved)
        case .deactivated:
            announceFormCompletion(.productsFormDeactivated)
        }
    }

    private func announceFormCompletion(_ resource: LocalizedStringResource) {
        var resource = resource
        resource.locale = locale
        var announcement = AttributedString(String(localized: resource))
        announcement.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(announcement).post()
    }

    private func notifyFailureLayoutIfNeeded(_ state: ProductListViewModel.State) {
        guard case .failed = state, !hasNotifiedFailureLayout else { return }
        hasNotifiedFailureLayout = true
        AccessibilityNotification.LayoutChanged().post()
        announce(.productsListErrorMessage)
    }

    private func announce(_ resource: LocalizedStringResource) {
        var resource = resource
        resource.locale = locale
        AccessibilityNotification.Announcement(String(localized: resource)).post()
    }
}

extension ProductListScreen {
    init(
        categories: CatalogueCategoryStore? = nil,
        observeProducts: ObserveProductsUseCase,
        observeServices: ObserveServicesUseCase,
        observeQuantity: ObserveProductQuantityUseCase?,
        makeProductForm: @escaping @MainActor @Sendable (ProductFormDestination) -> ProductFormViewModel,
        makeStockAdjustment: @escaping @MainActor @Sendable (StockAdjustmentDestination) -> StockAdjustmentViewModel
    ) {
        self.observeServices = observeServices
        self.observeQuantity = observeQuantity
        self.makeProductForm = makeProductForm
        self.makeStockAdjustment = makeStockAdjustment
        _viewModel = State(initialValue: ProductListViewModel(observeProducts: observeProducts, categories: categories))
    }
}

#Preview(traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies

    @Previewable @State var shell = AppShellViewModel(profile: .counter)
    NavigationStack {
        ProductListScreen(
            categories: shell.categories,
            observeProducts: dependencies.observeProducts,
            observeServices: dependencies.observeServices,
            observeQuantity: dependencies.observeProductQuantity,
            makeProductForm: dependencies.makeProductForm,
            makeStockAdjustment: dependencies.makeStockAdjustment
        )
    }
}
