#if FRANALONSO_AUTH_FIXTURE
import Foundation
import Observation

/// Owns the opt-in, folder selection and lifetime of automatic practice copies for one window.
@MainActor @Observable
final class CounterAutomaticBackupViewModel {
    enum Phase { case off, copy, key, checking, waiting, active, failed, sameFolder, denied }
    enum RecordState {
        case off, pending, verified, overlap, conflict, unavailable

        var failed: Bool { self == .overlap || self == .conflict || self == .unavailable }
    }

    /// A successful enrollment gets focus once. A periodic check of the same grant never moves it.
    struct PanelState: Equatable {
        let phase: Phase
        let records: RecordState

        func showsNewRecord(after previous: PanelState?) -> Bool {
            phase == .active && records == .verified && previous?.records == .pending
        }
    }

    var panelState: PanelState { PanelState(phase: phase, records: recordState) }

    enum PauseReason { case download, conflict, keyChanged, reconstruction, resume }
    enum Relocation { case original, preparing, copied }

    private(set) var relocation = Relocation.original

    private let make: @MainActor (URL, URL) -> CounterBackupCheck
    private var operation: CounterBackupCheck?
    private var records: CounterRecordCheck?
    private(set) var rescue: CounterBackupRescueViewModel?
    private var selectingRecords = false
    private var recordIssueID: UUID?
    private(set) var recordUpload: CounterBackupUpload?
    private(set) var recordState = RecordState.off {
        didSet {
            if recordState != .verified {
                recordUpload = nil
            }
            if recordState != oldValue || recordState.failed {
                recordIssueID = recordState.failed ? UUID() : nil
            }
        }
    }
    private var copies: URL?
    private var awaitingSelection = false
    private var inFlight = false
    private var resumingDate: Date?
    private var downloadWaits = 0
    private(set) var waitID: UUID?
    private(set) var checkedAt: Date?
    private(set) var pauseReason: PauseReason?
    private(set) var receipt: CounterBackupReceipt?
    private var primaryPauseID: UUID?
    var recordAttention: Bool { phase == .active && recordState.failed }
    var pauseID: UUID? { recordAttention ? recordIssueID : primaryPauseID }
    private(set) var phase: Phase = .off {
        didSet {
            if phase != .waiting {
                waitID = nil
            } else if oldValue != .waiting {
                waitID = UUID()
            }
            primaryPauseID = phase == .failed || phase == .denied ? UUID() : nil
        }
    }
    private(set) var requestID: UUID?
    var showsPicker = false

    init(
        make: @escaping @MainActor (URL, URL) -> CounterBackupCheck
    ) {
        self.make = make
    }

    static func preview(
        _ phase: Phase,
        upload: CounterBackupUpload = .unknown,
        keyUpload: CounterBackupUpload = .unknown,
        pauseReason: PauseReason? = nil,
        recordState: RecordState = .off,
        recordUpload: CounterBackupUpload = .unknown
    ) -> CounterAutomaticBackupViewModel {
        let model = CounterAutomaticBackupViewModel { _, _ in
            CounterBackupCheck { throw CounterBackupFailure.invalid }
        }
        if phase == .active {
            model.operation = CounterBackupCheck(
                makeRecords: { _ in CounterRecordCheck { _ in throw CounterBackupFailure.invalid } },
                saveProof: { receipt in .saveProof(receipt) { _ in throw CounterBackupFailure.invalid } },
                perform: { throw CounterBackupFailure.invalid }
            )
        }
        model.phase = phase
        model.pauseReason = pauseReason
        model.recordState = recordState
        model.recordUpload = recordState == .verified ? recordUpload : nil
        if phase == .active || (phase == .failed && pauseReason != .resume) || phase == .waiting {
            let date = Date(timeIntervalSince1970: 1_790_640_000)
            model.checkedAt = date.addingTimeInterval(95)
            model.receipt = CounterBackupReceipt(
                date: date,
                reference: "C7A426F8",
                upload: upload,
                keyUpload: keyUpload,
                billing: .preview,
                checkpoint: UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1))
            )
        }
        return model
    }

    func previewRelocation(_ status: Relocation, step: CounterBackupRescueViewModel.Step?) {
        relocation = status
        if status != .copied {
            operation = CounterBackupCheck(
                relocate: { .copies { _ in throw CounterBackupFailure.invalid } },
                perform: { throw CounterBackupFailure.invalid }
            )
            if let original = receipt {
                receipt = CounterBackupReceipt(
                    date: original.date,
                    reference: "A1B2C3D4",
                    checkpoint: original.checkpoint
                )
            }
        }
        if let step {
            rescue = .preview(step, failure: nil, relocating: true)
        }
    }

    func previewRescue(_ step: CounterBackupRescueViewModel.Step?, failure: CounterBackupRescueViewModel.Failure?) {
        operation = CounterBackupCheck(
            rescue: { .copies { _ in throw CounterBackupFailure.invalid } },
            perform: { throw CounterBackupFailure.invalid }
        )
        if let step {
            rescue = .preview(step, failure: failure)
        }
    }

    var configuring: Bool { phase == .copy || phase == .key || phase == .sameFolder }
    var needsAttention: Bool { phase == .failed || phase == .denied || recordAttention }

    var canChooseRecords: Bool {
        phase == .active && operation?.makeRecords != nil && records == nil && !awaitingSelection
    }

    func chooseRecords() {
        guard canChooseRecords else { return }
        selectingRecords = true
        awaitingSelection = true
        showsPicker = true
    }

    func stopRecords() {
        guard !inFlight, phase == .active, rescue == nil else { return }
        operation?.relocate = nil
        cancelPicker()
        records = nil
        recordState = .off
    }

    var canStopRecords: Bool { !inFlight && phase == .active && !awaitingSelection }

    /// Install a read-only first check only while idle. The window owns the monitor and its cancellation.
    func resume(
        from date: Date,
        _ makeCheck: @MainActor () -> CounterBackupCheck
    ) {
        guard phase == .off else { return }
        operation = makeCheck()
        records = operation?.resumedRecords
        operation?.resumedRecords = nil
        recordState = records == nil ? .off : .pending
        resumingDate = date
        phase = .checking
        requestID = UUID()
    }

    /// A later review invalidates a pending grant, including a queued download retry, but never a confirmed cycle.
    func stopPendingResume(ifOlderThan date: Date) -> Bool {
        guard let resumingDate, resumingDate < date else { return false }
        stop()
        return true
    }

    func start() {
        guard phase == .off else { return }
        phase = .copy
    }

    func choose() {
        guard configuring, !awaitingSelection else { return }
        awaitingSelection = true
        showsPicker = true
    }

    func cancelPicker() {
        showsPicker = false
        selectingRecords = false
        awaitingSelection = false
    }

    func selected(_ result: Result<[URL], any Error>) {
        if selectingRecords {
            cancelPicker()
            guard phase == .active, let makeRecords = operation?.makeRecords else { return }
            guard case let .success(urls) = result, urls.count == 1, let folder = urls.first else {
                recordState = .unavailable
                return
            }
            records = makeRecords(folder)
            recordState = .pending
            phase = .checking
            // Wake a sleeping monitor only. The running check picks up this grant after verifying the pair.
            if !inFlight {
                requestID = UUID()
            }
            return
        }
        guard awaitingSelection, configuring else { return }
        cancelPicker()
        guard case let .success(urls) = result, urls.count == 1, let url = urls.first else {
            stop()
            phase = .failed
            return
        }
        guard let copies else {
            self.copies = url
            phase = .key
            return
        }
        operation = make(copies, url)
        phase = .checking
        requestID = UUID()
    }

    /// The panel is transient. Only unfinished enrollment should disappear with it.
    func cancelSetup() {
        cancelRescue()
        if selectingRecords {
            cancelPicker()
        }
        if configuring {
            stop()
        }
    }

    func stop() {
        cancelRescue()
        cancelPicker()
        requestID = nil
        operation?.cancel()
        relocation = .original
        records = nil
        recordState = .off
        operation = nil
        resumingDate = nil
        downloadWaits = 0
        receipt = nil
        checkedAt = nil
        pauseReason = nil
        copies = nil
        phase = .off
    }

    var proofExport: CounterTransferAction? {
        guard phase == .active, let receipt else { return nil }
        return operation?.saveProof?(receipt)
    }

    var canCheckNow: Bool { phase == .active && !inFlight && !awaitingSelection && rescue == nil }

    /// Wake the existing scene monitor without cancelling an in-progress write or replacing its schedule.
    func checkNow() {
        guard canCheckNow else { return }
        phase = .checking
        requestID = UUID()
    }

    var canRescue: Bool {
        phase == .failed && receipt != nil && operation?.rescue != nil && rescue == nil
            && !inFlight && relocation != .preparing
    }

    var canRelocate: Bool { offersRelocation && !inFlight && !awaitingSelection }

    var offersRelocation: Bool {
        guard operation?.relocate != nil, receipt != nil, rescue == nil else {
            return false
        }
        if relocation == .preparing { return phase == .failed }
        return relocation == .original && phase == .active && recordState == .verified
    }

    func beginRelocation() {
        guard canRelocate, let start = operation?.relocate else { return }
        rescue = CounterBackupRescueViewModel(start(), relocating: true)
    }

    func beginRescue() {
        guard canRescue, let start = operation?.rescue else { return }
        rescue = CounterBackupRescueViewModel(start())
    }

    func cancelRescue() {
        rescue?.invalidate()
        rescue = nil
    }

    func performRescueSelection() async {
        guard let rescue else { return }
        do {
            try await rescue.perform()
        } catch {
            guard self.rescue === rescue else { return }
            stop()
            phase = .denied
        }
    }

    /// Retain the last receipt until the new pair is verified, including when its first write fails.
    func confirmRescue() {
        guard let rescue, !inFlight, !Task.isCancelled else { return }
        guard phase == .failed || (rescue.relocating && phase == .active) else { return }
        do {
            guard let next = try rescue.confirm() else { return }
            if rescue.relocating { relocation = .preparing }
            cancelRescue()
            records = next
            recordState = .pending
            if phase == .active {
                checkNow()
            } else {
                retry()
            }
        } catch CounterBackupFailure.denied {
            stop()
            phase = .denied
        } catch {
            cancelRescue()
        }
    }

    func retry() {
        guard phase == .failed, rescue == nil else { return }
        downloadWaits = 0
        pauseReason = nil
        guard operation != nil else {
            phase = .copy
            return
        }
        phase = .checking
        requestID = UUID()
    }

    /// SwiftUI cancels this loop when the scene leaves the foreground. Resume with an immediate check.
    func monitor(
        _ id: UUID,
        pause: @MainActor () async throws -> Void = { try await Task.sleep(for: .seconds(30)) }
    ) async {
        while requestID == id, !Task.isCancelled {
            do {
                if inFlight {
                    try await Task.sleep(for: .milliseconds(100))
                    continue
                }
                await check()
                guard requestID == id, !Task.isCancelled else { return }
                try await pause()
            } catch {
                return
            }
        }
    }

    /// A failed record suspends only the extra grant. Never continue through a revoked session.
    private func checkRecord(
        _ receipt: CounterBackupReceipt,
        using records: CounterRecordCheck
    ) async throws -> (state: RecordState, upload: CounterBackupUpload?) {
        do {
            let upload = try await records.perform(receipt)
            return (.verified, upload)
        } catch {
            try Task.checkCancellation()
            switch error {
            // A provider can cancel its read without cancelling the foreground monitor.
            case CounterBackupFailure.denied: throw error
            case CounterBackupFailure.sameFolder: return (.overlap, nil)
            case CounterBackupFailure.conflict: return (.conflict, nil)
            default: return (.unavailable, nil)
            }
        }
    }

    func check(
        now: () -> Date = Date.init
    ) async {
        guard let id = requestID, let operation, !inFlight, rescue == nil, !Task.isCancelled else { return }
        inFlight = true
        defer { inFlight = false }
        do {
            let result = try await operation.perform()
            guard requestID == id, !Task.isCancelled else { return }
            if let records {
                let (state, upload) = try await checkRecord(result, using: records)
                guard requestID == id, !Task.isCancelled else { return }
                if state.failed {
                    self.operation?.relocate = nil
                    self.records = nil
                }
                recordState = state
                recordUpload = upload
            }
            downloadWaits = 0
            resumingDate = nil
            if relocation == .preparing {
                self.operation?.relocate = nil
                relocation = .copied
            }
            receipt = result
            checkedAt = now()
            copies = nil
            phase = .active
        } catch {
            guard requestID == id, !Task.isCancelled else { return }
            // Keep the same monitor and budget across foreground transitions.
            if case CounterBackupFailure.downloading = error, downloadWaits < 2 {
                downloadWaits += 1
                phase = .waiting
                return
            }
            requestID = nil
            switch error {
            case CounterBackupFailure.keyChanged:
                pauseReason = .keyChanged
                phase = .failed
            case CounterBackupFailure.conflict:
                pauseReason = .conflict
                phase = .failed
            case CounterBackupFailure.downloading, CounterBackupFailure.download:
                pauseReason = .download
                phase = .failed
            case CounterBackupFailure.reconstruction:
                pauseReason = .reconstruction
                phase = .failed
            case CounterBackupFailure.denied:
                stop()
                phase = .denied
            case _ where resumingDate != nil:
                pauseReason = .resume
                phase = .failed
            case CounterBackupFailure.sameFolder where receipt == nil:
                self.operation = nil
                phase = .sameFolder
            default:
                phase = .failed
            }
        }
    }
}
#endif
