#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns the editable rehearsal until explicit discard. Each confirmed unit requires a new verified pair.
@Observable @MainActor
final class CounterInventoryPracticeViewModel {
    enum State: Hashable { case opening, ready, confirming, pending, saved, paused, rejected, denied }
    enum Availability { case empty, ambiguous, available }

    let date: Date
    let reference: String
    private let ambiguous: Set<ProductID>
    private let automatic: CounterAutomaticBackupViewModel
    private var practice: CounterInventoryPractice?
    private var previous: UUID?
    private var rejected = false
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
        if selected != nil { return .confirming }
        if rejected { return .rejected }
        guard let previous else { return .ready }
        guard let current = automatic.receipt?.checkpoint, current != previous else { return .pending }
        return .saved
    }

    var remaining: Int? { selected.map { $0.units - 1 } }

    func availability(of item: CounterBackupReport.Balance) -> Availability {
        guard item.units > 0 else { return .empty }
        return ambiguous.contains(item.id) ? .ambiguous : .available
    }

    var changePending: Bool {
        guard let previous else { return false }
        return automatic.receipt?.checkpoint == previous
    }

    var canRescue: Bool { state == .paused && changePending && automatic.canRescue }

    func beginRescue() {
        guard canRescue else { return }
        automatic.beginRescue()
    }

    var canConfirm: Bool { state == .confirming && automatic.canCheckNow }

    var canSelect: Bool {
        automatic.canCheckNow && (state == .ready || state == .saved || state == .rejected)
    }

    func select(_ id: ProductID) {
        guard canSelect, let item = report.stock.first(where: { $0.id == id }),
              availability(of: item) == .available else { return }
        rejected = false
        selected = item
    }

    func cancelSelection() {
        selected = nil
    }

    /// The ledger commit is synchronous. After acceptance only the backup may be retried.
    func confirm() {
        guard canConfirm, let practice, let item = selected, let remaining,
              let checkpoint = automatic.receipt?.checkpoint else { return }
        selected = nil
        do {
            try practice.finish(item, String(localized: LocalizedStringResource.practiceReason))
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
        if state == .confirming {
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
        selected = nil
        automatic.stop()
    }
}
#endif
