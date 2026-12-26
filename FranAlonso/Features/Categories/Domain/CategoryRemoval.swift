import Foundation

/// A reviewed removal and its optional destination in the same catalogue, bound to the exact versions shown.
struct CategoryRemoval: Equatable {
    let source: CatalogueCategory
    let destination: CatalogueCategory?

    /// Only an empty group may be retired without transferring its members to another live group.
    func check(in snapshot: CategorySnapshot) throws {
        guard snapshot.groups.contains(source), !source.isTombstone else { throw CategoryError.stale }
        if source.members.isEmpty {
            guard destination == nil else { throw CategoryError.stale }
            return
        }
        guard let destination, destination.scope == source.scope, destination.id != source.id,
              !destination.isTombstone, snapshot.groups.contains(destination) else {
            throw CategoryError.stale
        }
        let combined = source.members.union(destination.members)
        guard combined.isSubset(of: Set(snapshot.items.map(\.id))) else { throw CategoryError.stale }
    }

    /// Produces both pending records together after checking the latest persisted snapshot.
    func changes(in snapshot: CategorySnapshot) throws -> [CatalogueCategory] {
        try check(in: snapshot)
        let removed = try CatalogueCategory(
            id: source.id,
            scope: source.scope,
            name: source.name,
            members: [],
            operationID: UUID(),
            isTombstone: true
        )
        guard let destination else { return [removed] }
        let updated = try CatalogueCategory(
            id: destination.id,
            scope: destination.scope,
            name: destination.name,
            members: source.members.union(destination.members),
            operationID: UUID()
        )
        return [updated, removed]
    }
}
