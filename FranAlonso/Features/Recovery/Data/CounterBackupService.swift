#if FRANALONSO_AUTH_FIXTURE
import CryptoKit
import Foundation
import SwiftData

/// Captures only stable demo data and retains the private decryption capability for this shell lifetime.
@MainActor
struct CounterBackupService {
    let principal: String
    let authorized: @MainActor () -> Bool
    let read: @MainActor () throws -> CounterBackupSnapshot
    let makeDestination: @MainActor () throws -> ModelContainer

    var isIsolatedPractice = false
    var inspectDownload: CounterDownloadSignals.Inspect = CounterDownloadSignals.read

    func capture() async throws -> CounterBackupPoint {
        try requireAccess()
        let snapshot = try read()
        let date = Date()
        let protection = freshProtection()
        let archive = try await protection.sealSnapshot(CounterBackupPayload(date: date, snapshot: snapshot))
        try requireAccess()
        guard try read() == snapshot else { throw CounterBackupFailure.invalid }
        let summary = try snapshot.report()
        try requireAccess()
        return CounterBackupPoint(
            date: date,
            summary: summary,
            export: .saveCopy { folder in
                try requireAccess()
                let payload = try await protection.openSnapshot(archive)
                try requireAccess()
                let files = CounterTransferFiles()
                let portable = freshProtection(checkpoint: files.id)
                let encrypted = try await portable.sealSnapshot(payload)
                try requireAccess()
                let location = try await files.writeCopy(encrypted, to: folder)
                try requireAccess()
                return .saveKey { other in
                    try requireAccess()
                    try await files.writeKey(
                        portable,
                        to: other,
                        copyFolder: folder,
                        separateFrom: location
                    )
                    try requireAccess()
                    return .saved
                }
            },
            restore: {
                try await reconstruct(archive, using: protection).report
            }
        )
    }

    func automaticCheck(copies: URL, keys: URL) -> CounterBackupCheck {
        automaticCheck(copies: copies, keys: keys, reopening: nil)
    }

    private func automaticCheck(
        copies: URL,
        keys: URL,
        reopening: CounterBackupSchedule.Reopening?
    ) -> CounterBackupCheck {
        let schedule = CounterBackupSchedule(service: self, copies: copies, keys: keys, reopening: reopening)
        var check = CounterBackupCheck(
            cancel: schedule.cancel,
            rescue: isIsolatedPractice ? schedule.rescue : nil,
            resumedRecords: schedule.resumedRecords,
            makeRecords: schedule.records,
            saveProof: schedule.saveProof,
            perform: schedule.check
        )
        if isIsolatedPractice, let reopening, reopening.record.folder != nil {
            check.relocate = { schedule.relocate(from: reopening) }
        }
        return check
    }

    /// Requires a separately selected practice credential. Neither input can authorize a session.
    var importCopy: CounterTransferAction {
        .openCopy { url in
            try requireAccess()
            let digest = try await CounterTransferFiles.selectCopy(url, inspectDownload: inspectDownload)
            try requireAccess()
            return .openKey(reference: CounterTransferFiles.reference(for: url)) { key in
                try requireAccess()
                let protection = try await CounterTransferFiles.readKey(
                    key,
                    principal: principal,
                    inspectDownload: inspectDownload
                )
                let archive = try await recheck {
                    try await CounterTransferFiles.readCopy(url, inspectDownload: inspectDownload, matching: digest)
                }
                let review = try await reconstruct(archive, using: protection)
                return .review(review)
            }
        }
    }

    /// The key determines a lookup hint only. Authentication still covers the full checkpoint and principal.
    var lookupCopy: CounterTransferAction {
        .trustedKey { key in
            try await lookup(.file(key), expected: nil)
        }
    }

    var checkedLookup: CounterTransferAction {
        .openProof(byReference: referenceLookup) { url in
            try requireAccess()
            let expected = try await CounterTransferFiles.selectProof(url, inspectDownload: inspectDownload)
            try requireAccess()
            return .proofKey(reference: expected.proof.reference) { key in
                try await lookup(key, expected: expected)
            }
        }
    }

    private func referenceLookup(_ reference: CounterBackupReference) -> CounterTransferAction {
        .referenceKey(reference) { keys in
            try requireAccess()
            let key = try await CounterTransferFiles.selectKey(
                .folder(keys),
                expected: nil,
                reference: reference,
                principal: principal,
                inspectDownload: inspectDownload
            )
            try requireAccess()
            return .referenceRecord(reference) { folder in
                _ = try await recheck {
                    try await CounterTransferFiles.recheckKey(
                        key,
                        principal: principal,
                        inspectDownload: inspectDownload
                    )
                }
                let record = try await CounterTransferFiles.locateProof(
                    in: folder,
                    key: key,
                    inspectDownload: inspectDownload
                )
                try requireAccess()
                return try lookup(key, expected: record)
            }
        }
    }

    private func lookup(
        _ key: CounterFileSelection,
        expected: CounterTransferFiles.SelectedProof?
    ) async throws -> CounterTransferAction {
        try requireAccess()
        let selected = try await CounterTransferFiles.selectKey(
            key,
            expected: expected?.proof.checkpoint,
            principal: principal,
            inspectDownload: inspectDownload
        )
        try requireAccess()
        return try lookup(selected, expected: expected)
    }

    private func lookup(
        _ selected: CounterTransferFiles.SelectedKey,
        expected: CounterTransferFiles.SelectedProof?
    ) throws -> CounterTransferAction {
        if let expected, selected.checkpoint != expected.proof.checkpoint {
            throw CounterBackupFailure.proofMismatch
        }
        let reference = String(selected.checkpoint.uuidString.prefix(8))
        return .lookup(reference: reference) { selection in
            try requireAccess()
            let archive: Data
            var resume: (@MainActor (CounterBackupService) -> CounterBackupCheck)?
            switch selection {
            case let .folder(folder):
                var excluded: [CounterTransferFiles.Location] = []
                if let record = expected?.folder {
                    guard let keys = selected.folder else { throw CounterBackupFailure.invalid }
                    excluded = [keys.location, record.location]
                }
                let located = try await CounterTransferFiles.locateCopy(
                    in: folder,
                    checkpoint: selected.checkpoint,
                    excluding: excluded,
                    inspectDownload: inspectDownload
                )
                archive = located.archive
                if let expected, let keys = selected.folder, !keys.location.overlaps(located.location) {
                    let point = CounterBackupSchedule.Reopening(
                        folders: .init(copies: located.location, keys: keys.location),
                        record: expected,
                        keyDigest: selected.digest
                    )
                    resume = { $0.automaticCheck(copies: folder, keys: keys.url, reopening: point) }
                }
            case let .file(file):
                guard expected?.folder == nil else { throw CounterBackupFailure.invalid }
                archive = try await CounterTransferFiles.readCopy(file, inspectDownload: inspectDownload)
            }
            let protection = try await recheck {
                try await CounterTransferFiles.recheckKey(
                    selected,
                    principal: principal,
                    inspectDownload: inspectDownload
                )
            }
            if let expected {
                try await recheck {
                    try await CounterTransferFiles.recheckProof(expected, inspectDownload: inspectDownload)
                }
                let matches = try await expected.proof.matches(archive)
                try requireAccess()
                guard matches else { throw CounterBackupFailure.proofMismatch }
            }
            var review = try await reconstruct(archive, using: protection, resume: resume)
            review.matchedProof = expected != nil
            review.resumesRecords = expected?.folder != nil
            return .review(review)
        }
    }

    private func recheck<Value>(
        _ readFirst: @MainActor () async throws -> Value
    ) async throws -> Value {
        try requireAccess()
        do {
            let value = try await readFirst()
            try requireAccess()
            return value
        } catch {
            try requireAccess()
            switch error {
            case is CancellationError, CounterBackupFailure.denied: throw error
            case CounterBackupFailure.conflict: throw CounterSelectionFailure.conflict
            case CounterBackupFailure.downloading, CounterBackupFailure.download: throw CounterSelectionFailure.download
            default: throw CounterSelectionFailure.changed
            }
        }
    }

    private func reconstruct(
        _ archive: Data,
        using protection: ProtectedCounterBackup,
        resume: (@MainActor (CounterBackupService) -> CounterBackupCheck)? = nil
    ) async throws -> CounterTransferReview {
        try requireAccess()
        let payload = try await protection.openSnapshot(archive)
        let (report, destination) = try restoredStore(payload, checking: requireAccess)
        var review = CounterTransferReview(
            date: payload.date,
            report: report,
            reference: String(protection.checkpoint.uuidString.prefix(8))
        )
        if let resume {
            if let local = try? read() {
                review.resumption = local == payload.snapshot ? .ready { resume(self) } : .different
            }
            try requireAccess()
            let isolated = CounterBackupService(
                principal: principal,
                authorized: authorized,
                read: { try CounterBackupSnapshot.read(from: destination, principal: principal) },
                makeDestination: makeDestination,
                isIsolatedPractice: true,
                inspectDownload: inspectDownload
            )
            review.practice = CounterInventoryPractice(
                resume: { resume(isolated) },
                adjust: { try isolated.adjust($0, delta: $1, reason: $2, in: destination) }
            )
        }
        return review
    }

    /// Recheck the selection without suspension. Only deliveries and single finished units are supported.
    private func adjust(
        _ balance: CounterBackupReport.Balance,
        delta: Int,
        reason: String,
        in destination: ModelContainer
    ) throws {
        try requireAccess()
        guard isIsolatedPractice else { throw CounterBackupFailure.invalid }
        let stock = try read().report().stock
        if delta == -1 {
            guard balance.canFinish(in: stock) else { throw CounterBackupFailure.invalid }
        } else {
            guard delta > 0, balance.matches(in: stock) else { throw CounterBackupFailure.invalid }
            _ = try StockQuantityPolicy().quantity(deltas: [balance.units, delta])
        }
        let movement = try PrepareStockAdjustmentUseCase()(
            id: StockMovementID(rawValue: UUID()),
            productID: balance.id,
            quantityDelta: delta,
            reason: reason,
            occurredAt: Date()
        )
        try requireAccess()
        _ = try StockLocalDataSource().append(movement, in: ModelContext(destination))
    }

    /// Rebuild the opened payload into a fresh in-memory store and read it back in full.
    func rebuild(
        _ payload: CounterBackupPayload,
        checking checkAccess: @MainActor () throws -> Void
    ) throws -> CounterBackupReport {
        try restoredStore(payload, checking: checkAccess).0
    }

    private func restoredStore(
        _ payload: CounterBackupPayload,
        checking checkAccess: @MainActor () throws -> Void
    ) throws -> (CounterBackupReport, ModelContainer) {
        try checkAccess()
        guard payload.date.timeIntervalSinceReferenceDate.isFinite else { throw CounterBackupFailure.invalid }
        let destination = try makeDestination()
        try checkAccess()
        let report = try payload.snapshot.restore(into: destination, principal: principal)
        try checkAccess()
        return (report, destination)
    }

    /// Each export of the same snapshot needs its own key, even when the previous export was cancelled.
    func freshProtection(checkpoint: UUID = UUID()) -> ProtectedCounterBackup {
        ProtectedCounterBackup(key: SymmetricKey(size: .bits256), principal: principal, checkpoint: checkpoint)
    }

    func requireAccess() throws {
        try Task.checkCancellation()
        guard authorized(), !principal.isEmpty else { throw CounterBackupFailure.denied }
    }
}
#endif
