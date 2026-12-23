#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns one two-step file exchange. A cancelled picker keeps the current step for retry.
@MainActor @Observable
final class CounterTransferViewModel {
    enum Step { case saveCopy, saveKey, saved, openCopy, openKey, trustedKey, copyFolder, review, denied }
    enum Failure { case sameFolder, download, unavailable }

    private var action: CounterTransferAction
    private var awaitingSelection = false
    private var selection: URL?
    private(set) var requestID: UUID?
    private(set) var failure: Failure?
    var showsPicker = false

    init(action: CounterTransferAction) {
        self.action = action
    }

    static func previewDownloadFailure() -> CounterTransferViewModel {
        let model = CounterTransferViewModel(action: .copyFolder { _ in throw CounterBackupFailure.invalid })
        model.failure = .download
        return model
    }

    var step: Step {
        switch action {
        case .saveCopy: .saveCopy
        case .saveKey: .saveKey
        case .openCopy: .openCopy
        case .openKey: .openKey
        case .trustedKey: .trustedKey
        case .copyFolder: .copyFolder
        case .review: .review
        case .saved: .saved
        case .denied: .denied
        }
    }

    var review: CounterTransferReview? {
        guard case let .review(result) = action else { return nil }
        return result
    }

    var reference: String? {
        guard case let .openKey(reference, _) = action else { return nil }
        return reference
    }

    var selectsFolder: Bool { step == .saveCopy || step == .saveKey || step == .copyFolder }

    func choose() {
        guard !awaitingSelection, requestID == nil, step != .denied, step != .review, step != .saved else { return }
        failure = nil
        awaitingSelection = true
        showsPicker = true
    }

    func cancelPicker() {
        showsPicker = false
        awaitingSelection = false
    }

    func selected(_ result: Result<[URL], any Error>) {
        guard awaitingSelection else { return }
        cancelPicker()
        guard case let .success(urls) = result, urls.count == 1, let url = urls.first else {
            failure = .unavailable
            return
        }
        selection = url
        requestID = UUID()
    }

    /// Closing the panel invalidates late callbacks and releases intermediate data and permissions.
    func invalidate() {
        cancelPicker()
        requestID = nil
        selection = nil
        action = .denied
        failure = nil
    }

    func perform() async {
        guard let id = requestID, let url = selection else { return }
        selection = nil
        defer {
            if id == requestID {
                requestID = nil
            }
        }
        do {
            try Task.checkCancellation()
            let next: CounterTransferAction
            switch action {
            case let .trustedKey(run), let .copyFolder(run):
                next = try await run(url)
            case let .saveCopy(run), let .saveKey(run), let .openCopy(run), let .openKey(_, run):
                next = try await run(url)
            case .review, .saved, .denied:
                return
            }
            try Task.checkCancellation()
            guard requestID == id else { return }
            action = next
        } catch {
            guard requestID == id else { return }
            switch error {
            case CounterBackupFailure.denied: invalidate()
            case CounterBackupFailure.download: failure = .download
            case CounterBackupFailure.sameFolder: failure = .sameFolder
            default: failure = .unavailable
            }
        }
    }
}
#endif
