#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

@Observable @MainActor
final class CounterBackupViewModel {
    enum Status {
        case idle, busy, ready, recovering, restored, failed, restoreFailed, denied
    }

    private let create: @MainActor () async throws -> CounterBackupPoint
    private var point: CounterBackupPoint?
    private var running: UUID?
    private(set) var requestID: UUID?
    private(set) var status = Status.idle
    private(set) var confirmsReplacement = false
    private(set) var recovered: CounterBackupReport?

    let automatic: CounterAutomaticBackupViewModel?
    private let checkedLookup: CounterTransferAction?
    private let lookupCopy: CounterTransferAction?
    private let importCopy: CounterTransferAction?
    private(set) var transfer: CounterTransferViewModel?
    private var latestReviewDate: Date?
    private(set) var inventory: CounterInventoryPracticeViewModel?

    var canOpenInventory: Bool {
        guard inventory == nil, automatic?.phase == .off, !isBusy, !confirmsReplacement,
              !isEarlierReview, status != .denied, let review = transfer?.review else { return false }
        return review.matchedProof && review.practice != nil
    }

    /// Adopt only the isolated destination. The first cycle reauthenticates it without writing.
    func openInventory() {
        guard canOpenInventory, let review = transfer?.review, let practice = review.practice,
              let automatic else { return }
        inventory = CounterInventoryPracticeViewModel(review: review, practice: practice, automatic: automatic)
        origin = .resume
        endTransfer()
    }

    /// Keep a newer checkpoint as a warning against opening an earlier version in this window.
    func discardInventory() {
        guard let inventory else { return }
        if let date = automatic?.receipt?.date {
            latestReviewDate = max(latestReviewDate ?? date, date)
        }
        let denied = inventory.state == .denied
        inventory.invalidate()
        self.inventory = nil
        endTransfer()
        if denied {
            status = .denied
            point = nil
            recovered = nil
        }
    }
    private(set) var stoppedEarlierResume = false

    /// A comparison within this authorized window, never proof of which checkpoint is current.
    var isEarlierReview: Bool {
        guard let date = transfer?.review?.date, let latestReviewDate else { return false }
        return date < latestReviewDate
    }

    struct UploadNotice: Equatable {
        let cycle: UUID
        let state: CounterBackupUpload
        let keyState: CounterBackupUpload
        let recordUpload: CounterBackupUpload?
        let blocked: Bool
    }

    private var announcedUpload: UploadNotice?

    private var announcedWait: UUID?

    var waitNotice: UUID? {
        guard status != .denied, !isBusy, !confirmsReplacement, transfer == nil else { return nil }
        return automatic?.waitID
    }

    /// Announce only a live wait, once per episode even if the manual panel opens again.
    func takeWaitAnnouncement() -> Bool {
        guard let waitNotice, waitNotice != announcedWait else { return false }
        announcedWait = waitNotice
        return true
    }

    var uploadNotice: UploadNotice? {
        guard status != .denied, let automatic, automatic.phase == .active,
              let cycle = automatic.requestID, let receipt = automatic.receipt else { return nil }
        return UploadNotice(
            cycle: cycle,
            state: receipt.upload,
            keyState: receipt.keyUpload,
            recordUpload: automatic.recordUpload,
            blocked: isBusy || confirmsReplacement || transfer != nil
        )
    }

    /// Keep only the live status while a manual action owns focus. Never replay a superseded alert.
    func takeUploadAnnouncement() -> UploadNotice? {
        guard let notice = uploadNotice else {
            announcedUpload = nil
            return nil
        }
        guard !notice.blocked, notice != announcedUpload else { return nil }
        let previous = announcedUpload
        announcedUpload = notice
        if let previous, previous.cycle == notice.cycle, previous.state == notice.state,
           previous.keyState == notice.keyState, notice.recordUpload == nil {
            return nil
        }
        return notice
    }

    enum Origin { case export, files, lookup, proofExport, checkedLookup, resume }
    private(set) var origin = Origin.files
    var canLookup: Bool { lookupCopy != nil }

    var canCompare: Bool { checkedLookup != nil }

    private var resumption: CounterBackupResumption {
        guard automatic?.phase == .off, !isBusy, !confirmsReplacement, !isEarlierReview,
              status != .denied, let review = transfer?.review, review.matchedProof else { return .unavailable }
        return review.resumption
    }

    var canResumeCopies: Bool {
        if case .ready = resumption { return true }
        return false
    }

    var resumeMismatch: Bool {
        if case .different = resumption { return true }
        return false
    }

    /// Keep a review read-only until the user expressly asks to reuse both folders for future changes.
    func resumeCopies() {
        guard case let .ready(makeCheck) = resumption, let date = transfer?.review?.date, let automatic else {
            return
        }
        automatic.resume(from: date, makeCheck)
        origin = .resume
        endTransfer()
    }

    /// Cancel obsolete retries as soon as the review is visible, even if the sheet stays open.
    private func reader(_ action: CounterTransferAction) -> CounterTransferViewModel {
        CounterTransferViewModel(action: action) { [weak self] date in
            guard let self else { return }
            stoppedEarlierResume = automatic?.stopPendingResume(ifOlderThan: date) == true
        }
    }

    func startCheckedLookup() {
        guard inventory == nil, let checkedLookup, status != .denied,
              !isBusy, !confirmsReplacement, transfer == nil else { return }
        origin = .checkedLookup
        transfer = reader(checkedLookup)
    }

    func startProofExport() {
        guard status != .denied, !isBusy, !confirmsReplacement, transfer == nil,
              let action = automatic?.proofExport else { return }
        origin = .proofExport
        transfer = CounterTransferViewModel(action: action)
    }

    func startLookup() {
        guard inventory == nil, let lookupCopy, status != .denied,
              !isBusy, !confirmsReplacement, transfer == nil else { return }
        origin = .lookup
        transfer = reader(lookupCopy)
    }

    func startExport() {
        guard inventory == nil, let point, !isBusy, !confirmsReplacement, transfer == nil else { return }
        origin = .export
        transfer = CounterTransferViewModel(action: point.export)
    }

    func startImport() {
        guard inventory == nil, let importCopy, status != .denied,
              !isBusy, !confirmsReplacement, transfer == nil else { return }
        origin = .files
        transfer = reader(importCopy)
    }

    func endTransfer() {
        guard let transfer else { return }
        if transfer.step == .denied {
            inventory?.invalidate()
            inventory = nil
            point = nil
            recovered = nil
            latestReviewDate = nil
            status = .denied
        } else if let date = transfer.review?.date {
            latestReviewDate = max(latestReviewDate ?? date, date)
        }
        transfer.invalidate()
        stoppedEarlierResume = false
        self.transfer = nil
    }

    var summary: CounterBackupReport? { point?.summary }
    var date: Date? { point?.date }
    var isBusy: Bool { requestID != nil }

    init(
        create: @escaping @MainActor () async throws -> CounterBackupPoint,
        importCopy: CounterTransferAction? = nil,
        lookupCopy: CounterTransferAction? = nil,
        checkedLookup: CounterTransferAction? = nil,
        automatic: CounterAutomaticBackupViewModel? = nil
    ) {
        self.create = create
        self.importCopy = importCopy
        self.lookupCopy = lookupCopy
        self.checkedLookup = checkedLookup
        self.automatic = automatic
    }

    func requestCreation() {
        guard inventory == nil, !isBusy, status != .denied else { return }
        if point != nil {
            confirmsReplacement = true
        } else {
            start(.busy)
        }
    }

    func confirmReplacement() {
        guard confirmsReplacement, !isBusy else { return }
        confirmsReplacement = false
        start(.busy)
    }

    func cancelReplacement() {
        confirmsReplacement = false
    }

    func requestRestoration() {
        guard inventory == nil, !isBusy, point != nil, !confirmsReplacement else { return }
        start(.recovering)
    }

    func reviewPoint() {
        guard inventory == nil, !isBusy, point != nil else { return }
        recovered = nil
        status = .ready
    }

    func cancelWork() {
        automatic?.cancelSetup()
        endTransfer()
        confirmsReplacement = false
        guard isBusy else { return }
        requestID = nil
        running = nil
        status = point == nil ? .idle : .ready
    }

    /// The previous point remains usable until a new capture succeeds. Late completions cannot publish.
    func perform() async {
        guard let id = requestID, running == nil else { return }
        running = id
        defer {
            if running == id {
                running = nil
                requestID = nil
            }
        }
        do {
            try Task.checkCancellation()
            if status == .recovering, let point {
                let report = try await point.restore()
                try Task.checkCancellation()
                guard requestID == id else { return }
                recovered = report
                status = .restored
            } else {
                let replacement = try await create()
                try Task.checkCancellation()
                guard requestID == id else { return }
                point = replacement
                status = .ready
            }
        } catch {
            guard requestID == id else { return }
            if case CounterBackupFailure.denied = error {
                point = nil
                recovered = nil
                latestReviewDate = nil
                status = .denied
            } else if error is CancellationError {
                cancelWork()
            } else {
                status = status == .recovering ? .restoreFailed : .failed
            }
        }
    }

    private func start(_ operation: Status) {
        recovered = nil
        status = operation
        requestID = UUID()
    }
}
extension CounterBackupViewModel {
    static func previewFileFailure(
        _ failure: CounterTransferViewModel.Failure?,
        step: CounterTransferViewModel.Step = .copyFolder
    ) -> CounterBackupViewModel {
        let model = preview(.ready)
        model.transfer = .previewFileFailure(failure, step: step)
        return model
    }

    static func previewNewerReview() -> CounterBackupViewModel {
        let model = previewTransfer(nil)
        model.stoppedEarlierResume = true
        return model
    }

    static func previewEarlierReview() -> CounterBackupViewModel {
        let model = previewTransfer(nil)
        model.latestReviewDate = model.transfer?.review?.date.addingTimeInterval(60)
        return model
    }

    static func previewRejectedEntry() -> CounterBackupViewModel {
        let model = previewInventory(.reviewing)
        model.inventory?.confirm()
        return model
    }

    static func previewInventory(
        _ state: CounterInventoryPracticeViewModel.State?,
        resumesRecords: Bool = false,
        relocation: CounterAutomaticBackupViewModel.Relocation? = nil,
        rescueStep: CounterBackupRescueViewModel.Step? = nil,
        failure: CounterBackupRescueViewModel.Failure? = nil,
        recordState: CounterAutomaticBackupViewModel.RecordState = .off
    ) -> CounterBackupViewModel {
        let phase: CounterAutomaticBackupViewModel.Phase = switch state {
        case nil: .off
        case .paused: .failed
        case .pending: .waiting
        case .opening: .checking
        case .denied: .denied
        default: .active
        }
        let model = preview(.ready, automatic: phase, recordState: recordState)
        guard let point = model.point, let auto = model.automatic else { return model }
        if let relocation {
            auto.previewRelocation(relocation, step: rescueStep)
        } else if state == .paused {
            auto.previewRescue(rescueStep, failure: failure)
        }
        let practice = CounterInventoryPractice(
            resume: { CounterBackupCheck { throw CounterBackupFailure.invalid } },
            adjust: { _, _, _ in throw CounterBackupFailure.invalid }
        )
        let review = CounterTransferReview(
            date: point.date,
            report: point.summary,
            reference: "A1B2C3D4",
            matchedProof: true,
            resumesRecords: resumesRecords,
            resumption: .different,
            practice: practice
        )
        if let state {
            let previewState = relocation == nil ? state : .ready
            model.inventory = .preview(previewState, review: review, practice: practice, automatic: auto)
        } else {
            model.transfer = CounterTransferViewModel(action: .review(review))
        }
        return model
    }

    static func previewTransfer(
        _ action: CounterTransferAction?,
        matchedProof: Bool = false,
        resumption: CounterBackupResumption = .unavailable
    ) -> CounterBackupViewModel {
        let model = preview(.ready)
        if let action {
            model.transfer = CounterTransferViewModel(action: action)
        } else if let point = model.point {
            let review = CounterTransferReview(
                date: point.date,
                report: point.summary,
                reference: "C7A426F8",
                matchedProof: matchedProof,
                resumption: resumption
            )
            model.transfer = CounterTransferViewModel(action: .review(review))
        }
        return model
    }

    static func preview(
        _ status: Status,
        automatic: CounterAutomaticBackupViewModel.Phase = .off,
        upload: CounterBackupUpload = .unknown,
        keyUpload: CounterBackupUpload = .unknown,
        pauseReason: CounterAutomaticBackupViewModel.PauseReason? = nil,
        recordState: CounterAutomaticBackupViewModel.RecordState = .off,
        recordUpload: CounterBackupUpload = .unknown
    ) -> CounterBackupViewModel {
        let report = CounterBackupReport(
            stock: [
                .init(
                    id: ProductID(rawValue: UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1))),
                    name: "Champú hidratante de uso profesional",
                    units: 2
                )
            ],
            services: 2,
            groups: 2,
            movements: 5,
            sales: 2,
            billing: .preview
        )
        let point = CounterBackupPoint(
            date: Date(timeIntervalSince1970: 1_790_640_000),
            summary: report,
            export: .saveCopy { _ in throw CounterBackupFailure.invalid },
            restore: { report }
        )
        let model = CounterBackupViewModel(
            create: { point },
            importCopy: .openCopy { _ in throw CounterBackupFailure.invalid },
            lookupCopy: .trustedKey { _ in throw CounterBackupFailure.invalid },
            checkedLookup: .openProof { _ in throw CounterBackupFailure.invalid },
            automatic: .preview(
                automatic,
                upload: upload,
                keyUpload: keyUpload,
                pauseReason: pauseReason,
                recordState: recordState,
                recordUpload: recordUpload
            )
        )
        model.status = status
        if status != .idle {
            model.point = point
        }
        if status == .restored {
            model.recovered = report
        }
        return model
    }
}
#endif
