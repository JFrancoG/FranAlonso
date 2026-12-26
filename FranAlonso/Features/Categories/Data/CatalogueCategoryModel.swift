import Foundation
import SwiftData

/// Holds the current unsent snapshot. The remote base stays at zero until a separate sync implementation exists.
@Model
final class CatalogueCategoryModel {
    @Attribute(.unique) var id: UUID
    var scope: String
    var name: String
    var members: Data
    var operationID: UUID
    var isPending: Bool
    var remoteRevision: Int64
    var isTombstone: Bool

    init(_ category: CatalogueCategory) throws {
        id = category.id
        scope = category.scope.rawValue
        name = category.name
        members = try JSONEncoder().encode(category.members.sorted())
        operationID = category.operationID
        isPending = true
        remoteRevision = 0
        isTombstone = category.isTombstone
    }

    /// Rejects inconsistent or unsupported states without silently dropping assignments.
    func toDomain() throws -> CatalogueCategory {
        guard let kind = CatalogueScope(rawValue: scope), isPending, remoteRevision == 0,
              let ids = try? JSONDecoder().decode([UUID].self, from: members), Set(ids).count == ids.count,
              let category = try? CatalogueCategory(
                id: id,
                scope: kind,
                name: name,
                members: Set(ids),
                operationID: operationID,
                isTombstone: isTombstone
              ), category.name == name else { throw CategoryError.unavailable }
        return category
    }
}
