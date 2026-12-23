import Foundation

/// A snapshot for choosing members, separate from the values used to calculate sales.
struct CategoryItem: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let inactive: Bool
    var service: Service?
}

/// The catalogue and assignments seen by one editor. Changes must be confirmed against the same snapshot.
struct CategorySnapshot: Codable, Equatable {
    let groups: [CatalogueCategory]
    let items: [CategoryItem]
}

struct PrepareCategoryUseCase {
    /// Until the owner selects a multiple-membership policy, require explicit removal from a previous group.
    func callAsFunction(
        _ proposal: CatalogueCategory,
        replacing original: CatalogueCategory?,
        in snapshot: CategorySnapshot
    ) throws -> CatalogueCategory {
        let existing = snapshot.groups.first { $0.id == proposal.id }
        guard existing == original, proposal.members.isSubset(of: Set(snapshot.items.map(\.id))) else {
            throw CategoryError.stale
        }
        if let original {
            guard original.name == proposal.name, original.scope == proposal.scope else { throw CategoryError.stale }
        }
        for group in snapshot.groups where group.scope == proposal.scope && group.id != proposal.id {
            guard group.comparisonKey != proposal.comparisonKey else { throw CategoryError.duplicate }
            guard group.members.isDisjoint(with: proposal.members) else { throw CategoryError.stale }
        }
        return proposal
    }
}
