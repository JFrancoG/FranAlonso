import Foundation
import SwiftData

/// Serializes local catalogue edits on the main actor using short-lived, independent contexts.
@MainActor
struct CatalogueCategoryDataSource {
    func read(_ scope: CatalogueScope?, in caller: ModelContext) throws -> CategorySnapshot {
        try snapshot(scope, in: ModelContext(caller.container))
    }

    /// Rejects stale snapshots before saving. Neither save nor rollback affects unrelated form edits.
    func save(
        _ group: CatalogueCategory,
        baseline: CategorySnapshot,
        in caller: ModelContext
    ) throws -> CategorySnapshot {
        try Task.checkCancellation()
        let context = ModelContext(caller.container)
        context.autosaveEnabled = false
        let current = try snapshot(group.scope, in: context)
        guard current == baseline else { throw CategoryError.stale }
        let original = current.groups.first { $0.id == group.id }
        _ = try PrepareCategoryUseCase()(group, replacing: original, in: current)
        let row = try row(for: group.id, in: context)
        if let original {
            guard let row, original.operationID != group.operationID else { throw CategoryError.stale }
            try apply(group, to: row)
        } else {
            // A hidden tombstone still owns its identity.
            guard row == nil else { throw CategoryError.stale }
            context.insert(try CatalogueCategoryModel(group))
        }
        let updated = try snapshot(group.scope, in: context)
        try Task.checkCancellation()
        try context.save()
        return updated
    }

    /// Rechecks both groups and the catalogue before committing a transfer and deletion in one save.
    func remove(
        _ removal: CategoryRemoval,
        baseline: CategorySnapshot,
        in caller: ModelContext
    ) throws -> CategorySnapshot {
        try Task.checkCancellation()
        let context = ModelContext(caller.container)
        context.autosaveEnabled = false
        let scope = removal.source.scope
        let current = try snapshot(scope, in: context)
        guard current == baseline else { throw CategoryError.stale }
        for change in try removal.changes(in: current) {
            guard let row = try row(for: change.id, in: context) else { throw CategoryError.stale }
            try apply(change, to: row)
        }
        let updated = try snapshot(scope, in: context)
        try Task.checkCancellation()
        try context.save()
        return updated
    }

    private func row(for id: UUID, in context: ModelContext) throws -> CatalogueCategoryModel? {
        let descriptor = FetchDescriptor<CatalogueCategoryModel>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    private func apply(_ group: CatalogueCategory, to row: CatalogueCategoryModel) throws {
        row.name = group.name
        row.members = try JSONEncoder().encode(group.members.sorted())
        row.operationID = group.operationID
        row.isPending = true
        row.isTombstone = group.isTombstone
    }

    private func snapshot(_ scope: CatalogueScope?, in context: ModelContext) throws -> CategorySnapshot {
        let rows = try context.fetch(FetchDescriptor<CatalogueCategoryModel>())
        let groups = try rows.map { try $0.toDomain() }
            .filter { !$0.isTombstone }
            .sorted { $0.id < $1.id }
        var assigned: [CatalogueScope: Set<UUID>] = [:]
        var names: [CatalogueScope: Set<String>] = [:]
        for group in groups {
            guard names[group.scope, default: []].insert(group.comparisonKey).inserted,
                  assigned[group.scope, default: []].isDisjoint(with: group.members) else {
                throw CategoryError.unavailable
            }
            assigned[group.scope, default: []].formUnion(group.members)
        }
        let items: [CategoryItem]
        switch scope {
        case .products:
            items = try context.fetch(FetchDescriptor<ProductModel>()).map {
                let product = try $0.toDomain()
                return CategoryItem(id: product.id.rawValue, name: product.name, inactive: product.status == .inactive)
            }
        case .services:
            items = try context.fetch(FetchDescriptor<ServiceModel>()).map {
                let service = try $0.toDomain()
                return CategoryItem(
                    id: service.id.rawValue,
                    name: service.name,
                    inactive: service.status == .inactive,
                    service: service
                )
            }
        case nil:
            items = []
        }
        return CategorySnapshot(groups: groups, items: items.sorted { $0.id < $1.id })
    }
}
