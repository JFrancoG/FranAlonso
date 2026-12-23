import Foundation
import Observation

/// Coordinates local product snapshots, search and independent form sessions.
@Observable
@MainActor
final class ProductListViewModel {
    enum State: Equatable {
        case idle
        case loading
        case empty
        case content([Product])
        case failed
    }

    private(set) var state: State = .idle
    private(set) var adjustmentDestination: StockAdjustmentDestination?
    private(set) var offers: [ProductID: [Service]] = [:]
    private(set) var pricesFailed = false
    let categories: CatalogueCategoryStore?
    private(set) var showingCategories = false

    func manageCategories() {
        guard categories != nil, formDestination == nil, adjustmentDestination == nil else { return }
        showingCategories = true
    }

    func finishCategories() {
        showingCategories = false
    }

    var query = ""
    private(set) var formDestination: ProductFormDestination?

    private let observeProducts: ObserveProductsUseCase
    private let searchProducts = SearchProductsUseCase()
    private let makeID: @MainActor () -> UUID
    @ObservationIgnored private var priceGeneration = UUID()
    @ObservationIgnored private var observationGeneration = UUID()

    init(
        observeProducts: ObserveProductsUseCase,
        categories: CatalogueCategoryStore? = nil,
        makeID: @escaping @MainActor () -> UUID = { UUID() }
    ) {
        self.observeProducts = observeProducts
        self.categories = categories
        self.makeID = makeID
    }

    /// Searches the current snapshot without hiding inactive products or mutating the source.
    var visibleProducts: [Product] {
        guard case .content(let products) = state else { return [] }
        return searchProducts(products, query: query, categories: categories?.productNames ?? [:])
    }

    var retryCategorySearch: CatalogueCategoryStore.Retry? { categories?.retry }

    /// Distinguishes an unmatched query from an empty local collection.
    var hasNoSearchResults: Bool {
        guard retryCategorySearch == nil else { return false }
        guard case .content(let products) = state, !products.isEmpty else { return false }
        return visibleProducts.isEmpty
    }

    /// The retry action is only present alongside inventory results.
    var showsPriceFailure: Bool { pricesFailed && !visibleProducts.isEmpty }

    /// Allocates the session and product identities once until the form is dismissed.
    func beginCreatingProduct() {
        guard !showingCategories, formDestination == nil, adjustmentDestination == nil else { return }
        formDestination = ProductFormDestination(id: makeID(), productID: ProductID(rawValue: makeID()), mode: .create)
    }

    /// Opens only identities included in the currently visible search results.
    func beginEditingProduct(_ id: ProductID) {
        guard canPresentActions(for: id) else { return }
        formDestination = ProductFormDestination(id: makeID(), productID: id, mode: .edit)
    }

    /// Ignores a delayed completion or dismissal from a previously presented form.
    func finishFormSession(_ sessionID: UUID) {
        guard formDestination?.id == sessionID else { return }
        formDestination = nil
    }

    /// Starts a separate adjustment session for the selected visible product, including inactive stock.
    func beginAdjustment(_ id: ProductID) {
        guard canPresentActions(for: id) else { return }
        adjustmentDestination = StockAdjustmentDestination(id: makeID(), productID: id)
    }

    /// A delayed dismissal must never discard a newer draft.
    func finishAdjustment(_ sessionID: UUID) {
        guard adjustmentDestination?.id == sessionID else { return }
        adjustmentDestination = nil
    }

    private func canPresentActions(for id: ProductID) -> Bool {
        !showingCategories && formDestination == nil && adjustmentDestination == nil
            && visibleProducts.contains { $0.id == id }
    }

    /// Replaces the complete index on every commercial snapshot, including removals and relinking.
    /// Prices are the original tax-inclusive catalogue values. A read failure leaves inventory usable.
    func loadPrices(using observe: ObserveServicesUseCase) async {
        let generation = UUID()
        priceGeneration = generation
        offers = [:]
        pricesFailed = false
        do {
            try Task.checkCancellation()
            let stream = await observe()
            guard priceGeneration == generation else { return }
            var receivedSnapshot = false
            for try await services in stream {
                try Task.checkCancellation()
                guard priceGeneration == generation else { return }
                receivedSnapshot = true
                var index: [ProductID: [Service]] = [:]
                for service in services where service.status == .active && service.type == .product {
                    guard let productID = service.linkedProductID else { continue }
                    index[productID, default: []].append(service)
                }
                offers = index
            }
            guard priceGeneration == generation else { return }
            try Task.checkCancellation()
            pricesFailed = !receivedSnapshot
        } catch {
            guard priceGeneration == generation else { return }
            offers = [:]
            pricesFailed = !Task.isCancelled
        }
    }

    /// Observes local snapshots for the lifetime of the caller's task.
    ///
    /// An observation that ends without values becomes `empty`. Cancellation returns to `idle`,
    /// while other errors become `failed`. Replaced observations cannot publish into a newer load.
    func load() async {
        let generation = UUID()
        observationGeneration = generation
        state = .loading

        do {
            try Task.checkCancellation()
            let stream = await observeProducts()
            guard observationGeneration == generation else { return }
            var receivedSnapshot = false

            for try await products in stream {
                try Task.checkCancellation()
                guard observationGeneration == generation else { return }
                receivedSnapshot = true
                state = products.isEmpty ? .empty : .content(products)
            }

            try Task.checkCancellation()
            guard observationGeneration == generation else { return }
            if !receivedSnapshot {
                state = .empty
            }
        } catch is CancellationError {
            guard observationGeneration == generation else { return }
            state = .idle
        } catch {
            guard observationGeneration == generation else { return }
            state = Task.isCancelled ? .idle : .failed
        }
    }
}
