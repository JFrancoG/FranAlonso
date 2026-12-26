import Foundation
import SwiftUI

struct ProductListContent: View {
    var retryCategorySearch: CatalogueCategoryStore.Retry? = nil
    let state: ProductListViewModel.State
    let visibleProducts: [Product]
    let hasNoSearchResults: Bool
    let offers: [ProductID: [Service]]
    let pricesFailed: Bool
    let observeQuantity: ObserveProductQuantityUseCase?
    let returnFocus: StockAdjustmentDestination?
    let onSelect: @MainActor (ProductID) -> Void
    let onAdjust: @MainActor (ProductID) -> Void
    let onRetryPrices: @MainActor () -> Void
    let onRetry: @MainActor () -> Void

    var body: some View {
        switch state {
        case .idle, .loading:
            LoadingStateView(label: .productsListLoading)
        case .empty:
            UnavailableStateView(
                title: .productsListEmptyTitle,
                systemImage: "shippingbox",
                message: .productsListEmptyMessage
            )
        case .content:
            if hasNoSearchResults {
                UnavailableStateView(
                    title: .productsListSearchEmptyTitle,
                    systemImage: "magnifyingglass",
                    message: .productsListSearchEmptyMessage
                )
            } else {
                List {
                    if let retryCategorySearch {
                        CategorySearchNotice(retry: retryCategorySearch)
                    }
                    if pricesFailed {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(.productsListPricesError)
                                .foregroundStyle(.errorInk)
                                .fixedSize(horizontal: false, vertical: true)
                            Button(action: onRetryPrices) {
                                Text(.productsListPricesRetry)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(minWidth: 44, minHeight: 44)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    ForEach(visibleProducts) { product in
                        ProductRow(
                            product: product,
                            offers: offers[product.id] ?? [],
                            observeQuantity: observeQuantity,
                            returnFocus: returnFocus,
                            onSelect: { onSelect(product.id) },
                            onAdjust: { onAdjust(product.id) }
                        )
                    }
                }
            }
        case .failed:
            UnavailableStateView(
                title: .productsListErrorTitle,
                systemImage: "exclamationmark.triangle",
                message: .productsListErrorMessage
            ) {
                Button(action: onRetry) {
                    Text(.productsListRetry)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

private extension ProductListContent {
    @MainActor
    static func sample(
        _ state: ProductListViewModel.State,
        products: [Product] = [],
        noResults: Bool = false,
        observe: ObserveProductQuantityUseCase? = nil,
        pricesFailed: Bool = false
    ) -> Self {
        Self(
            state: state,
            visibleProducts: products,
            hasNoSearchResults: noResults,
            offers: [:],
            pricesFailed: pricesFailed,
            observeQuantity: observe,
            returnFocus: nil,
            onSelect: { _ in },
            onAdjust: { _ in },
            onRetryPrices: {},
            onRetry: {}
        )
    }
}

#Preview("Loading", traits: .modifier(AppPreviewModifier())) {
    ProductListContent.sample(.loading)
}

#Preview("0 products", traits: .modifier(AppPreviewModifier())) {
    ProductListContent.sample(.empty)
}

#Preview("1 product", traits: .modifier(AppPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    let products = [ProductPreviewFixtures.standard.primaryProduct]
    ProductListContent.sample(.content(products), products: products, observe: dependencies.observeProductQuantity)
}

#Preview("250 products", traits: .modifier(InventoryPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    let products = ProductPreviewFixtures.list250
    ProductListContent.sample(.content(products), products: products, observe: dependencies.observeProductQuantity)
}

#Preview("No matches", traits: .modifier(AppPreviewModifier())) {
    ProductListContent.sample(.content(ProductPreviewFixtures.standard.products), noResults: true)
}

#Preview("Error", traits: .modifier(AppPreviewModifier())) {
    ProductListContent.sample(.failed)
}

#Preview("Stock and price errors", traits: .modifier(AppPreviewModifier())) {
    let products = [ProductPreviewFixtures.standard.primaryProduct]
    ProductListContent.sample(.content(products), products: products, pricesFailed: true)
}
