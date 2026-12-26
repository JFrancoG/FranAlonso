import Foundation

/// Searches supplied local product snapshots without persistence or network access.
struct SearchProductsUseCase {
    /// Matches all name or category fragments in any order, preserving spelling, order and inactive entries.
    /// A whitespace-only query returns every supplied product.
    func callAsFunction(_ products: [Product], query: String, categories: [ProductID: String] = [:]) -> [Product] {
        let terms = query.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !terms.isEmpty else { return products }
        return products.filter { product in
            terms.allSatisfy {
                product.name.localizedStandardContains($0)
                    || categories[product.id]?.localizedStandardContains($0) == true
            }
        }
    }
}
