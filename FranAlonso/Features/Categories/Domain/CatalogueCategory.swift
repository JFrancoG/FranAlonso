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

    var comparisonKey: String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es"))
    }
}

extension CatalogueCategory {
    init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: values.decode(UUID.self, forKey: .id),
            scope: values.decode(CatalogueScope.self, forKey: .scope),
            name: values.decode(String.self, forKey: .canonicalName),
            members: values.decode(Set<UUID>.self, forKey: .members),
            operationID: values.decode(UUID.self, forKey: .operationID)
        )
    }

    /// Normalizes whitespace and refuses empty names or embedded control characters, including on decode.
    init(
        id: UUID,
        scope: CatalogueScope,
        name: String,
        members: Set<UUID>,
        operationID: UUID
    ) throws {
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
