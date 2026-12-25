#if FRANALONSO_AUTH_FIXTURE
import Foundation

enum CounterBackupFailure: Error {
    case download
    case downloading
    case conflict
    case keyChanged
    case reconstruction
    case invalid
    case denied
    case sameFolder
    case proofMismatch
    case staleProof
}

/// The first selection must be repeated, even when the second file was readable.
enum CounterSelectionFailure: Error {
    case changed, download, conflict
}

/// Counts saved payment records (including voids) and document requests independently.
/// A sale awaiting closure can already have a numbered document or a confirmed PDF.
struct CounterBackupBilling: Equatable {
    let payments: Int
    let voided: Int
    let withoutRequest: Int
    let withRequest: Int
    let documents: Int
    let numbering: Int
    let rendering: Int
    let unconfirmedUploads: Int

    var pending: Int { numbering + rendering + unconfirmedUploads }
    var isEmpty: Bool { payments == 0 && documents == 0 && pending == 0 }
}

/// A read-only reconciliation of an isolated counter checkpoint.
struct CounterBackupReport: Equatable {
    struct Balance: Equatable, Identifiable {
        let id: ProductID
        let name: String
        let units: Int
    }

    let stock: [Balance]
    let services: Int
    let groups: Int
    let movements: Int
    let sales: Int
    let billing: CounterBackupBilling
}

/// Only the session that captured this point may request a separate reconstruction.
struct CounterBackupPoint {
    let date: Date
    let summary: CounterBackupReport
    let export: CounterTransferAction
    let restore: @MainActor () async throws -> CounterBackupReport
}

/// An ASCII filename hint only. The full checkpoint and authenticated payload must still match.
struct CounterBackupReference: Equatable {
    private let code: String
    var value: String { code }
}

extension CounterBackupReference {
    init?(_ text: String) {
        let code = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard code.utf8.count == 8, code.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }
        self.init(code: code.uppercased())
    }
}

/// A folder grant is only used to locate the single file named by a prior selection.
enum CounterFileSelection {
    case folder(URL)
    case file(URL)
}

/// A step selects exactly one folder or file. The next capability is issued only after success.
enum CounterTransferAction {
    case saveProof(CounterBackupReceipt, @MainActor (URL) async throws -> CounterTransferAction)
    case proofSaved(CounterBackupReceipt)
    case openProof(
        byReference: (@MainActor (CounterBackupReference) -> CounterTransferAction)? = nil,
        @MainActor (URL) async throws -> CounterTransferAction
    )
    case referenceKey(CounterBackupReference, @MainActor (URL) async throws -> CounterTransferAction)
    case referenceRecord(CounterBackupReference, @MainActor (URL) async throws -> CounterTransferAction)
    case proofKey(reference: String, @MainActor (CounterFileSelection) async throws -> CounterTransferAction)
    case saveCopy(@MainActor (URL) async throws -> CounterTransferAction)
    case saveKey(@MainActor (URL) async throws -> CounterTransferAction)
    case trustedKey(@MainActor (URL) async throws -> CounterTransferAction)
    case lookup(reference: String, @MainActor (CounterFileSelection) async throws -> CounterTransferAction)
    case openCopy(@MainActor (URL) async throws -> CounterTransferAction)
    case openKey(reference: String?, @MainActor (URL) async throws -> CounterTransferAction)
    case review(CounterTransferReview)
    case saved
    case denied
}

/// An offer is scoped to the reviewed folders. Activation must authenticate the files and compare the store again.
enum CounterBackupResumption {
    case unavailable
    case different
    case ready(@MainActor () -> CounterBackupCheck)
}

struct CounterTransferReview {
    let date: Date
    let report: CounterBackupReport
    var reference: String?
    var matchedProof = false
    var resumesRecords = false
    var resumption = CounterBackupResumption.unavailable
    var practice: CounterInventoryPractice?
}

/// A verified isolated destination. The source store and its billing operations are never exposed.
struct CounterInventoryPractice {
    let resume: @MainActor () -> CounterBackupCheck
    let adjust: @MainActor (CounterBackupReport.Balance, Int, String) throws -> Void
}

extension CounterBackupReport.Balance {
    /// Product names are immutable during a rehearsal. Index ambiguous choices once for the list.
    static func ambiguousIDs(in stock: [Self]) -> Set<ProductID> {
        let groups = Dictionary(grouping: stock, by: \.selectionName)
        var result: Set<ProductID> = []
        for group in groups.values where group.count > 1 {
            result.formUnion(group.map(\.id))
        }
        return result
    }

    /// This rehearsal selects by visible name. Do not guess between homonyms or allow an overdraft.
    func canFinish(in stock: [Self]) -> Bool {
        units > 0 && matches(in: stock)
    }

    /// Check the exact balance again at commit time, including when receiving against zero or negative stock.
    func matches(in stock: [Self]) -> Bool {
        let matches = stock.filter { $0.selectionName == selectionName }
        return matches == [self]
    }

    /// A receipt adds whole units to the ledger. The input never replaces the existing balance.
    func receiving(_ text: String) -> Int? {
        guard let quantity = try? StockAdjustmentQuantity(unitsText: text, direction: .entry) else { return nil }
        return try? StockQuantityPolicy().quantity(deltas: [units, quantity.delta])
    }

    private var selectionName: String {
        name.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}

/// Provider metadata for one file. Positive signals cannot prove a remote restore.
enum CounterBackupUpload: Equatable {
    case unknown, pending, reported, problem
}

struct CounterBackupReceipt: Equatable {
    let date: Date
    let reference: String
    var upload: CounterBackupUpload = .unknown
    var keyUpload: CounterBackupUpload = .unknown
    /// Set only after the isolated rebuild and final check of the source.
    var billing: CounterBackupBilling?
    var checkpoint: UUID?
}

/// One explicitly chosen record directory. Each call refers to a verified pair from the same window.
struct CounterRecordCheck {
    let perform: @MainActor (CounterBackupReceipt) async throws -> CounterBackupUpload
}

/// Each grant pins a directory. Only explicit confirmation may replace a paused practice route.
enum CounterBackupRescue {
    typealias Select = @MainActor (URL) async throws -> CounterBackupRescue

    case copies(Select)
    case keys(Select)
    case records(Select)
    case ready(@MainActor () throws -> CounterRecordCheck)
}

/// Stopping revokes subsequent steps even before SwiftUI delivers cancellation to the scene task.
struct CounterBackupCheck {
    var cancel: @MainActor () -> Void = {}
    var rescue: (@MainActor () -> CounterBackupRescue)?
    var relocate: (@MainActor () -> CounterBackupRescue)?
    var resumedRecords: CounterRecordCheck?
    var makeRecords: (@MainActor (URL) -> CounterRecordCheck)?
    var saveProof: (@MainActor (CounterBackupReceipt) -> CounterTransferAction?)?
    let perform: @MainActor () async throws -> CounterBackupReceipt
}
#endif
