#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns one file exchange. A cancelled picker keeps the current step for retry.
@MainActor @Observable
final class CounterTransferViewModel {
    enum Step {
        case saveCopy, saveKey, saved, openCopy, openKey, trustedKey, copyFolder, copyFile, review, denied
        case saveProof, proofSaved, openProof, keyFolder
        case referenceEntry, referenceKey, referenceRecord
    }
    enum Failure { case sameFolder, changed, download, conflict, unavailable, proofMismatch, staleProof }

    private var action: CounterTransferAction
    private var restart: CounterTransferAction?
    private var awaitingSelection = false
    private var selection: URL?
    private var retryFolder: URL?
    private(set) var usesReference = false
    var codeText = "" {
        didSet {
            if step == .referenceEntry { failure = nil }
        }
    }
    private var usesFile = false
    private var usesKeyFolder = false
    private(set) var requestID: UUID?
    private(set) var failureID: UUID?
    private(set) var failure: Failure? {
        didSet { failureID = failure == nil ? nil : UUID() }
    }
    var showsPicker = false

    private let reviewed: (@MainActor (Date) -> Void)?

    init(
        action: CounterTransferAction,
        reviewed: (@MainActor (Date) -> Void)? = nil
    ) {
        self.action = action
        self.reviewed = reviewed
        switch action {
        case .openCopy, .trustedKey, .openProof: restart = action
        default: break
        }
    }

    static func previewFileFailure(_ failure: Failure?, step: Step) -> CounterTransferViewModel {
        let model: CounterTransferViewModel
        if step == .keyFolder {
            model = CounterTransferViewModel(action: .proofKey(reference: "C7A426F8") { _ in
                throw CounterBackupFailure.invalid
            })
            model.restart = .openProof { _ in throw CounterBackupFailure.invalid }
            model.usesKeyFolder = true
        } else if step == .saveProof {
            let receipt = CounterBackupReceipt(date: Date(timeIntervalSince1970: 1_790_640_000), reference: "C7A426F8")
            model = CounterTransferViewModel(action: .saveProof(receipt) { _ in throw CounterBackupFailure.invalid })
        } else if [.openProof, .referenceEntry, .referenceKey, .referenceRecord].contains(step) {
            model = CounterTransferViewModel(action: .openProof(byReference: { code in
                .referenceKey(code) { _ in throw CounterBackupFailure.invalid }
            }) { _ in throw CounterBackupFailure.invalid })
            if step != .openProof {
                model.enterReference()
                model.codeText = failure == nil ? "C7A426F8" : "C7A426"
                if step != .referenceEntry, let code = CounterBackupReference("C7A426F8") {
                    model.action = step == .referenceKey
                        ? .referenceKey(code) { _ in throw CounterBackupFailure.invalid }
                        : .referenceRecord(code) { _ in throw CounterBackupFailure.invalid }
                }
            }
        } else if step == .saveKey {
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
        if failure == .proofMismatch || (step == .trustedKey && failure == nil) {
            model.restart = .openProof { _ in throw CounterBackupFailure.invalid }
            if step == .trustedKey {
                model.action = .proofKey(reference: "C7A426F8") { _ in throw CounterBackupFailure.invalid }
            }
        }
        model.failure = failure
        return model
    }

    var step: Step {
        switch action {
        case .openProof: usesReference ? .referenceEntry : .openProof
        case .referenceKey: .referenceKey
        case .referenceRecord: .referenceRecord
        case .saveProof: .saveProof
        case .proofSaved: .proofSaved
        case .saveCopy: .saveCopy
        case .saveKey: .saveKey
        case .openCopy: .openCopy
        case .openKey: .openKey
        case .trustedKey: .trustedKey
        case .proofKey: usesKeyFolder ? .keyFolder : .trustedKey
        case .lookup: usesFile ? .copyFile : .copyFolder
        case .review: .review
        case .saved: .saved
        case .denied: .denied
        }
    }

    var canUseReference: Bool {
        guard case let .openProof(start, _) = action else { return false }
        return start != nil && !usesReference && !awaitingSelection && requestID == nil
    }

    func enterReference() {
        guard canUseReference else { return }
        failure = nil
        usesReference = true
    }

    /// Invalid input retains the draft and emits a fresh focus target on each attempt.
    func submitReference() {
        guard usesReference, case let .openProof(start?, _) = action else { return }
        guard let code = CounterBackupReference(codeText) else {
            failure = .unavailable
            return
        }
        codeText = ""
        action = start(code)
    }

    var requiresProof: Bool {
        if case .openProof? = restart {
            return true
        }
        return false
    }

    var proofReceipt: CounterBackupReceipt? {
        switch action {
        case let .saveProof(receipt, _), let .proofSaved(receipt): receipt
        default: nil
        }
    }

    var isTerminal: Bool { step == .denied || step == .saved || step == .proofSaved || step == .review }

    var review: CounterTransferReview? {
        guard case let .review(result) = action else { return nil }
        return result
    }

    var reference: String? {
        switch action {
        case let .referenceKey(code, _), let .referenceRecord(code, _): code.value
        case let .openKey(reference, _): reference
        case let .lookup(reference, _), let .proofKey(reference, _): reference
        default: nil
        }
    }

    var selectsFolder: Bool {
        [.saveProof, .saveCopy, .saveKey, .copyFolder, .keyFolder, .referenceKey, .referenceRecord].contains(step)
    }

    /// The record supplies a lookup hint. Choosing its key folder is always an explicit opt-in.
    func switchKeyMode() {
        guard case .proofKey = action, requestID == nil, !awaitingSelection else { return }
        failure = nil
        usesKeyFolder.toggle()
    }

    var canRetryFolder: Bool {
        step == .copyFolder && failure == .download && retryFolder != nil && requestID == nil && !awaitingSelection
    }

    /// Switching the second picker discards any folder retry but keeps the key selection for revalidation.
    func switchLookupMode() {
        guard case .lookup = action, !usesReference, requestID == nil, !awaitingSelection else { return }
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
        guard !awaitingSelection, requestID == nil, !isTerminal, step != .referenceEntry,
              failure != .staleProof else { return }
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
        usesReference = false
        codeText = ""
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
            case let .proofKey(_, run):
                next = try await run(usesKeyFolder ? .folder(url) : .file(url))
            case let .referenceKey(_, run), let .referenceRecord(_, run):
                next = try await run(url)
            case let .trustedKey(run), let .openProof(_, run), let .saveProof(_, run):
                next = try await run(url)
            case let .saveCopy(run), let .saveKey(run), let .openCopy(run), let .openKey(_, run):
                next = try await run(url)
            case .review, .saved, .proofSaved, .denied:
                return
            }
            try Task.checkCancellation()
            guard requestID == id else { return }
            action = next
            if let review {
                restart = nil
                reviewed?(review.date)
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
                usesKeyFolder = false
                usesReference = false
                action = restart
                failure = switch selectionError {
                case .changed: .changed
                case .download: .download
                case .conflict: .conflict
                }
            case CounterBackupFailure.proofMismatch: failure = .proofMismatch
            case CounterBackupFailure.staleProof: failure = .staleProof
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
