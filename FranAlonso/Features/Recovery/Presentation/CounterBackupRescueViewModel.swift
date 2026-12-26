#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns three temporary picker grants for a pending adjustment or an independent backup.
@Observable @MainActor
final class CounterBackupRescueViewModel {
    enum Step: Hashable { case copies, keys, records, ready }
    enum Failure { case overlap, unavailable }

    private var action: CounterBackupRescue?
    private var awaitingSelection = false
    private var selection: URL?
    private(set) var requestID: UUID?
    private(set) var failure: Failure?
    private(set) var failureID: UUID?
    var showsPicker = false

    let relocating: Bool

    init(_ action: CounterBackupRescue, relocating: Bool = false) {
        self.relocating = relocating
        self.action = action
    }

    static func preview(_ step: Step, failure: Failure?, relocating: Bool = false) -> CounterBackupRescueViewModel {
        let select: CounterBackupRescue.Select = { _ in throw CounterBackupFailure.invalid }
        let action: CounterBackupRescue = switch step {
        case .copies: .copies(select)
        case .keys: .keys(select)
        case .records: .records(select)
        case .ready: .ready { throw CounterBackupFailure.invalid }
        }
        let model = CounterBackupRescueViewModel(action, relocating: relocating)
        model.failure = failure
        if failure != nil {
            model.failureID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7))
        }
        return model
    }

    var step: Step {
        switch action {
        case .copies, nil: .copies
        case .keys: .keys
        case .records: .records
        case .ready: .ready
        }
    }

    func choose() {
        guard action != nil, step != .ready, requestID == nil, !awaitingSelection else { return }
        awaitingSelection = true
        showsPicker = true
    }

    func cancelPicker() {
        awaitingSelection = false
        showsPicker = false
    }

    func selected(_ result: Result<[URL], any Error>) {
        guard awaitingSelection else { return }
        cancelPicker()
        guard case let .success(urls) = result, urls.count == 1, let url = urls.first else {
            fail(.unavailable)
            return
        }
        failure = nil
        failureID = nil
        selection = url
        requestID = UUID()
    }

    /// Release the picker result before suspension and ignore late completions after cancellation.
    func perform() async throws {
        guard let id = requestID, let selection, let action else { return }
        self.selection = nil
        defer {
            if requestID == id {
                requestID = nil
            }
        }
        do {
            let next: CounterBackupRescue
            switch action {
            case let .copies(select), let .keys(select), let .records(select):
                next = try await select(selection)
            case .ready: return
            }
            guard requestID == id, !Task.isCancelled else { return }
            self.action = next
        } catch {
            guard requestID == id, !Task.isCancelled else { return }
            switch error {
            case CounterBackupFailure.denied: throw error
            case CounterBackupFailure.sameFolder: fail(.overlap)
            default: fail(.unavailable)
            }
        }
    }

    func confirm() throws -> CounterRecordCheck? {
        guard case let .ready(activate) = action else { return nil }
        return try activate()
    }

    func invalidate() {
        cancelPicker()
        selection = nil
        requestID = nil
        action = nil
    }

    private func fail(_ reason: Failure) {
        failure = reason
        failureID = UUID()
    }
}
#endif
