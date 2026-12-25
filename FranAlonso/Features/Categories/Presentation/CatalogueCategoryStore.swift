import Foundation
import Observation
import SwiftData

/// Shares one derived category index across inventory, catalogue and checkout within an authenticated shell.
@Observable @MainActor
final class CatalogueCategoryStore {
    typealias Retry = @MainActor (ModelContext) -> Bool
    typealias Read = @MainActor (CatalogueScope?, ModelContext) throws -> CategorySnapshot
    typealias Save = @MainActor (CatalogueCategory, CategorySnapshot, ModelContext) throws -> CategorySnapshot
    typealias Remove = @MainActor (CategoryRemoval, CategorySnapshot, ModelContext) throws -> CategorySnapshot

    private let removeGroup: Remove
    private let read: Read
    private let write: Save
    private(set) var productNames: [ProductID: String] = [:]
    private(set) var serviceNames: [ServiceID: String] = [:]
    private(set) var failed = false

    init(
        read: @escaping Read,
        write: @escaping Save,
        remove: @escaping Remove
    ) {
        self.read = read
        self.write = write
        removeGroup = remove
    }

    /// A failed read drops stale search matches but leaves ordinary name searches available.
    func load(_ scope: CatalogueScope?, in context: ModelContext) throws -> CategorySnapshot {
        do {
            return publish(try read(scope, context))
        } catch {
            productNames = [:]
            serviceNames = [:]
            failed = true
            throw CategoryError.unavailable
        }
    }

    /// Offers a fresh index read only after failure. The caller retains its text and type filters.
    var retry: Retry? {
        guard failed else { return nil }
        return { context in
            (try? self.load(nil, in: context)) != nil
        }
    }

    func save(
        _ category: CatalogueCategory,
        baseline: CategorySnapshot,
        in context: ModelContext
    ) throws -> CategorySnapshot {
        try publish(write(category, baseline, context))
    }

    /// Publishes both sides of a transfer only after the save succeeds.
    func remove(
        _ removal: CategoryRemoval,
        baseline: CategorySnapshot,
        in context: ModelContext
    ) throws -> CategorySnapshot {
        try publish(removeGroup(removal, baseline, context))
    }

    private func publish(_ snapshot: CategorySnapshot) -> CategorySnapshot {
        var products: [ProductID: String] = [:]
        var services: [ServiceID: String] = [:]
        for group in snapshot.groups {
            for id in group.members {
                switch group.scope {
                case .products: products[ProductID(rawValue: id)] = group.name
                case .services: services[ServiceID(rawValue: id)] = group.name
                }
            }
        }
        productNames = products
        serviceNames = services
        failed = false
        return snapshot
    }
}
