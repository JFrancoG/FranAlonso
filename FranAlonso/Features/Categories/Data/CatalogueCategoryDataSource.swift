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
        if let original {
            guard original.operationID != group.operationID else { throw CategoryError.stale }
            let id = group.id
            let descriptor = FetchDescriptor<CatalogueCategoryModel>(predicate: #Predicate { $0.id == id })
            guard let row = try context.fetch(descriptor).first else { throw CategoryError.stale }
            row.members = try JSONEncoder().encode(group.members.sorted())
            row.operationID = group.operationID
            row.isPending = true
        } else {
            context.insert(try CatalogueCategoryModel(group))
        }
        let updated = try snapshot(group.scope, in: context)
        try Task.checkCancellation()
        try context.save()
        return updated
    }

    private func snapshot(_ scope: CatalogueScope?, in context: ModelContext) throws -> CategorySnapshot {
        let rows = try context.fetch(FetchDescriptor<CatalogueCategoryModel>())
        let groups = try rows.map { try $0.toDomain() }.sorted { $0.id < $1.id }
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
