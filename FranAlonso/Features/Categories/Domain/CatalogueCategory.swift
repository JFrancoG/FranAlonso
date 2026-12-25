import Foundation

/// A sale offering and a stock item remain separate even when their raw identifiers coincide.
enum CatalogueScope: String, Codable {
    case products
    case services
}

enum CategoryError: Error, Equatable {
    case invalidName
    case duplicate
    case stale
    case unavailable
}

/// A named group of local identifiers in one catalogue. Membership never changes an item's commercial terms.
struct CatalogueCategory: Identifiable, Equatable, Codable {
    let id: UUID
    let scope: CatalogueScope
    private let canonicalName: String
    var name: String { canonicalName }
    let members: Set<UUID>
    let operationID: UUID
    let isTombstone: Bool

    private enum CodingKeys: String, CodingKey {
        case id, scope, canonicalName, removedName, members, operationID
    }

    /// Older readers require canonicalName, so they cannot silently revive a removed category.
    func encode(to encoder: any Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(id, forKey: .id)
        try values.encode(scope, forKey: .scope)
        try values.encode(name, forKey: isTombstone ? .removedName : .canonicalName)
        try values.encode(members, forKey: .members)
        try values.encode(operationID, forKey: .operationID)
    }

    var comparisonKey: String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es"))
    }
}

extension CatalogueCategory {
    init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        let removed = values.contains(.removedName)
        guard removed != values.contains(.canonicalName) else { throw CategoryError.unavailable }
        try self.init(
            id: values.decode(UUID.self, forKey: .id),
            scope: values.decode(CatalogueScope.self, forKey: .scope),
            name: values.decode(String.self, forKey: removed ? .removedName : .canonicalName),
            members: values.decode(Set<UUID>.self, forKey: .members),
            operationID: values.decode(UUID.self, forKey: .operationID),
            isTombstone: removed
        )
    }

    /// Normalizes whitespace and refuses empty names or embedded control characters, including on decode.
    init(
        id: UUID,
        scope: CatalogueScope,
        name: String,
        members: Set<UUID>,
        operationID: UUID,
        isTombstone: Bool = false
    ) throws {
        guard !isTombstone || members.isEmpty else { throw CategoryError.unavailable }
        self.isTombstone = isTombstone
        let cleaned = name.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !cleaned.isEmpty, !cleaned.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains) else {
            throw CategoryError.invalidName
        }
        self.id = id
        self.scope = scope
        canonicalName = cleaned
        self.members = members
        self.operationID = operationID
    }
}
