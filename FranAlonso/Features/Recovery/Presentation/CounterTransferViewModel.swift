#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns one two-step file exchange. A cancelled picker keeps the current step for retry.
@MainActor @Observable
final class CounterTransferViewModel {
    enum Step { case saveCopy, saveKey, saved, openCopy, openKey, trustedKey, copyFolder, copyFile, review, denied }
    enum Failure { case sameFolder, changed, download, conflict, unavailable }

    private var action: CounterTransferAction
    private var restart: CounterTransferAction?
    private var awaitingSelection = false
    private var selection: URL?
    private var retryFolder: URL?
    private var usesFile = false
    private(set) var requestID: UUID?
    private(set) var failure: Failure?
    var showsPicker = false

    init(action: CounterTransferAction) {
        self.action = action
        switch action {
        case .openCopy, .trustedKey: restart = action
        default: break
        }
    }

    static func previewFileFailure(_ failure: Failure, step: Step) -> CounterTransferViewModel {
        let model: CounterTransferViewModel
        if step == .saveKey {
            model = CounterTransferViewModel(action: .saveKey { _ in throw CounterBackupFailure.invalid })
        } else if step == .trustedKey {
            model = CounterTransferViewModel(action: .trustedKey { _ in throw CounterBackupFailure.invalid })
        } else if step == .openCopy {
            model = CounterTransferViewModel(action: .openCopy { _ in throw CounterBackupFailure.invalid })
        } else {
            model = CounterTransferViewModel(
                action: .lookup(reference: "C7A426F8") { _ in throw CounterBackupFailure.invalid }
            )
            model.usesFile = step == .copyFile
            if step == .copyFolder, failure == .download {
                model.retryFolder = FileManager.default.temporaryDirectory
            }
        }
        model.failure = failure
        return model
    }

    var step: Step {
        switch action {
        case .saveCopy: .saveCopy
        case .saveKey: .saveKey
        case .openCopy: .openCopy
        case .openKey: .openKey
        case .trustedKey: .trustedKey
        case .lookup: usesFile ? .copyFile : .copyFolder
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
        switch action {
        case let .openKey(reference, _): reference
        case let .lookup(reference, _): reference
        default: nil
        }
    }

    var selectsFolder: Bool { step == .saveCopy || step == .saveKey || step == .copyFolder }

    var canRetryFolder: Bool {
        step == .copyFolder && failure == .download && retryFolder != nil && requestID == nil && !awaitingSelection
    }

    /// Switching the second picker discards any folder retry but keeps the key selection for revalidation.
    func switchLookupMode() {
        guard case .lookup = action, requestID == nil, !awaitingSelection else { return }
        retryFolder = nil
        failure = nil
        usesFile.toggle()
    }

    func retryInFolder() {
        guard canRetryFolder, let retryFolder else { return }
        begin(retryFolder)
    }

    private func begin(_ url: URL) {
        retryFolder = nil
        failure = nil
        selection = url
        requestID = UUID()
    }

    func choose() {
        guard !awaitingSelection, requestID == nil, step != .denied, step != .review, step != .saved else { return }
        if !canRetryFolder {
            failure = nil
        }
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
            retryFolder = nil
            failure = .unavailable
            return
        }
        begin(url)
    }

    /// Closing the panel invalidates late callbacks and releases intermediate data and permissions.
    func invalidate() {
        cancelPicker()
        requestID = nil
        selection = nil
        retryFolder = nil
        restart = nil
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
            case let .lookup(_, run):
                next = try await run(usesFile ? .file(url) : .folder(url))
            case let .trustedKey(run):
                next = try await run(url)
            case let .saveCopy(run), let .saveKey(run), let .openCopy(run), let .openKey(_, run):
                next = try await run(url)
            case .review, .saved, .denied:
                return
            }
            try Task.checkCancellation()
            guard requestID == id else { return }
            action = next
            if step == .review {
                restart = nil
            }
        } catch {
            guard requestID == id else { return }
            switch error {
            case let selectionError as CounterSelectionFailure:
                guard let restart else {
                    invalidate()
                    return
                }
                retryFolder = nil
                usesFile = false
                action = restart
                failure = switch selectionError {
                case .changed: .changed
                case .download: .download
                case .conflict: .conflict
                }
            case CounterBackupFailure.denied: invalidate()
            case CounterBackupFailure.conflict: failure = .conflict
            case CounterBackupFailure.downloading, CounterBackupFailure.download:
                if step == .copyFolder {
                    retryFolder = url
                }
                failure = .download
            case CounterBackupFailure.sameFolder: failure = .sameFolder
            default: failure = .unavailable
            }
        }
    }
}
#endif
