import Foundation

/// The selected physical product comes from the form and can never be chosen by the model.
enum DictationScope: Equatable {
    case product
    case service
    case stock(Product)
    case sale
    case invoice
}

/// A search suggestion with no catalogue identity or commercial authority.
struct DictatedConcept: Equatable {
    let name: String
    let quantity: Int
}

/// A snapshot of the form's editing identity, separate from the lifetime of a recording.
struct DictationContext: Equatable {
    let scope: DictationScope
    let session: UUID
    let revision: UUID
}

/// Ephemeral candidates. A category is informational until a catalogue of allowed identities exists.
struct DictationProposal: Equatable {
    var name: String?
    var category: String?
    var price: Money?
    var movement: StockAdjustmentQuantity?
    var reason: String?
    var concepts: [DictatedConcept] = []
    var recipient: [BillingFiscalField: String] = [:]
}

/// Safe reasons for falling back to manual entry. No underlying errors or transcripts escape.
enum DictationFailure: Error, Equatable {
    case model, language, assets, permission, busy, interrupted, tooLong, unclear, changed, unavailable
}
