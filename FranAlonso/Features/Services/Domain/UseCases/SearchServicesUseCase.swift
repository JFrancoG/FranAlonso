import Foundation

/// Searches supplied local service snapshots without persistence or network access.
struct SearchServicesUseCase {
    /// Matches a name or explicitly assigned category without expanding the caller's filtered selection.
    /// A whitespace-only query returns the complete supplied collection.
    func callAsFunction(_ services: [Service], query: String, categories: [ServiceID: String] = [:]) -> [Service] {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !search.isEmpty else { return services }
        return services.filter { service in
            service.name.localizedStandardContains(search)
                || categories[service.id]?.localizedStandardContains(search) == true
        }
    }
}
