#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns the editable rehearsal until explicit discard. Each confirmed movement requires a new verified pair.
@Observable @MainActor
final class CounterInventoryPracticeViewModel {
    enum State: Hashable {
        case opening, ready, entering, reviewing, confirming, pending, saved, paused, rejected, denied
    }
    enum Availability { case empty, ambiguous, available }

    let date: Date
    let reference: String
    private let ambiguous: Set<ProductID>
    private let automatic: CounterAutomaticBackupViewModel
    private var practice: CounterInventoryPractice?
    private var previous: UUID?
    private var rejected = false
    private var receiving = false
    private(set) var entryUnits: Int?
    private(set) var entryError: UUID?
    var entryText = "" {
        didSet {
            guard entryText != oldValue else { return }
            entryError = nil
            entryUnits = nil
        }
    }
    private(set) var report: CounterBackupReport
    private(set) var selected: CounterBackupReport.Balance?
    private(set) var lastChange: CounterBackupReport.Balance?

    init(
        review: CounterTransferReview,
        practice: CounterInventoryPractice,
        automatic: CounterAutomaticBackupViewModel
    ) {
        self.practice = practice
        self.automatic = automatic
        date = review.date
        reference = review.reference ?? ""
        report = review.report
        ambiguous = CounterBackupReport.Balance.ambiguousIDs(in: review.report.stock)
        automatic.resume(from: date, practice.resume)
    }

    var state: State {
        guard practice != nil, automatic.phase != .denied else { return .denied }
        if automatic.phase == .failed { return .paused }
        if automatic.phase != .active { return changePending ? .pending : .opening }
        if rejected { return .rejected }
        if receiving { return entryUnits == nil ? .entering : .reviewing }
        if selected != nil { return .confirming }
        guard let previous else { return .ready }
        guard let current = automatic.receipt?.checkpoint, current != previous else { return .pending }
        return .saved
    }

    var remaining: Int? {
        guard let selected else { return nil }
        if receiving {
            guard let entryUnits else { return nil }
            return selected.units + entryUnits
        }
        return selected.units - 1
    }

    var canConfirmEntry: Bool { state == .reviewing && automatic.canCheckNow }

    func beginEntry(_ id: ProductID) {
        guard canSelect, !ambiguous.contains(id), let item = report.stock.first(where: { $0.id == id }) else { return }
        rejected = false
        selected = item
        receiving = true
    }

    /// Freeze the reviewed delta. Editing even one digit requires a fresh review before the ledger can change.
    func reviewEntry() {
        guard receiving, state == .entering || state == .rejected, let selected else { return }
        guard let total = selected.receiving(entryText) else {
            entryError = UUID()
            return
        }
        rejected = false
        entryUnits = total - selected.units
    }

    func editEntry() {
        entryUnits = nil
    }

    func availability(of item: CounterBackupReport.Balance) -> Availability {
        guard !ambiguous.contains(item.id) else { return .ambiguous }
        return item.units > 0 ? .available : .empty
    }

    var changePending: Bool {
        guard let previous else { return false }
        return automatic.receipt?.checkpoint == previous
    }

    var canRescue: Bool { state == .paused && changePending && automatic.canRescue }

    var offersRelocation: Bool {
        previous == nil && selected == nil && !rejected && practice != nil && automatic.offersRelocation
    }

    var canRelocate: Bool { offersRelocation && automatic.canRelocate }

    /// Start a separate backup before accepting the first stock movement.
    func beginRelocation() {
        guard canRelocate else { return }
        automatic.beginRelocation()
    }

    func beginRescue() {
        guard canRescue else { return }
        automatic.beginRescue()
    }

    var canConfirm: Bool { state == .confirming && automatic.canCheckNow }

    var canSelect: Bool {
        selected == nil && automatic.canCheckNow && (state == .ready || state == .saved || state == .rejected)
    }

    func select(_ id: ProductID) {
        guard canSelect, let item = report.stock.first(where: { $0.id == id }),
              availability(of: item) == .available else { return }
        rejected = false
        selected = item
    }

    func cancelSelection() {
        selected = nil
        rejected = false
        receiving = false
        entryUnits = nil
        entryText = ""
        entryError = nil
    }

    /// The ledger commit is synchronous. After acceptance only the backup may be retried.
    func confirm() {
        guard canConfirm || canConfirmEntry, let practice, let item = selected, let remaining,
              let checkpoint = automatic.receipt?.checkpoint else { return }
        let delta = entryUnits ?? -1
        let reason: LocalizedStringResource = receiving ? .practiceEntryReason : .practiceReason
        do {
            try practice.adjust(item, delta, String(localized: reason))
            cancelSelection()
            let updated = CounterBackupReport.Balance(id: item.id, name: item.name, units: remaining)
            report = CounterBackupReport(
                stock: report.stock.map { $0.id == item.id ? updated : $0 },
                services: report.services,
                groups: report.groups,
                movements: report.movements + 1,
                sales: report.sales,
                billing: report.billing
            )
            previous = checkpoint
            lastChange = updated
            automatic.checkNow()
        } catch CounterBackupFailure.denied {
            invalidate()
        } catch {
            // A refused delivery may be corrected, but its previous confirmation is no longer valid.
            if receiving {
                editEntry()
            } else {
                cancelSelection()
            }
            rejected = true
        }
    }

    static func preview(
        _ state: State,
        review: CounterTransferReview,
        practice: CounterInventoryPractice,
        automatic: CounterAutomaticBackupViewModel
    ) -> CounterInventoryPracticeViewModel {
        let work = CounterInventoryPracticeViewModel(review: review, practice: practice, automatic: automatic)
        if state == .entering || state == .reviewing {
            work.selected = review.report.stock.first
            work.receiving = true
            work.entryText = state == .entering ? "0" : "3"
            if state == .entering {
                work.entryError = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9))
            } else {
                work.entryUnits = 3
            }
        } else if state == .confirming {
            work.selected = review.report.stock.first
        } else if state == .paused || state == .saved || state == .pending {
            work.lastChange = review.report.stock.first
            work.previous = state == .saved ? UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0))
                : automatic.receipt?.checkpoint
        } else if state == .rejected {
            work.rejected = true
        }
        return work
    }

    /// Invalidate outstanding selections before the shared monitor can return to the original counter.
    func invalidate() {
        guard practice != nil else { return }
        practice = nil
        cancelSelection()
        automatic.stop()
    }
}
#endif
