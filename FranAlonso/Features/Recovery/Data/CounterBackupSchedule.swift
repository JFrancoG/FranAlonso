#if FRANALONSO_AUTH_FIXTURE
import CryptoKit
import Foundation

/// One foreground window owns the destinations and the identities of verified and pending pairs.
/// Backup contents, key material and scoped permissions are released after each check.
@MainActor
final class CounterBackupSchedule {
    /// A read-only starting point, never a pending write. Keep it through every failed first check.
    struct Reopening {
        let folders: CounterTransferFiles.Folders
        let record: CounterTransferFiles.SelectedProof
        let keyDigest: SHA256.Digest
    }

    private struct WrittenPair {
        let files: CounterTransferFiles
        let digest: SHA256.Digest
        let receipt: CounterBackupReceipt
    }

    private let service: CounterBackupService
    private var copies: URL
    private var keys: URL
    private var retired: [CounterTransferFiles.Location] = []
    private var initialRecord: Grant?
    private var recordLocation: CounterTransferFiles.Location?
    private let inspectUpload: @Sendable (URL) -> CounterBackupUpload
    private var folders: CounterTransferFiles.Folders?
    private var last: WrittenPair?
    private var pending: WrittenPair?
    private var stopped = false
    private var reopening: Reopening?
    private var relocation: (source: Reopening, copies: URL, keys: URL)?

    init(
        service: CounterBackupService,
        copies: URL,
        keys: URL,
        reopening: Reopening? = nil,
        inspectUpload: @escaping @Sendable (URL) -> CounterBackupUpload = CounterUploadSignals.read
    ) {
        self.reopening = reopening
        self.inspectUpload = inspectUpload
        self.service = service
        self.copies = copies
        self.keys = keys
    }

    func cancel() {
        stopped = true
        reopening = nil
        relocation = nil
        pending = nil
        last = nil
    }

    private func requireAccess() throws {
        guard !stopped else { throw CancellationError() }
        try service.requireAccess()
    }

    private struct Grant {
        let url: URL
        let location: CounterTransferFiles.Location
    }

    func rescue() -> CounterBackupRescue {
        destinations(from: nil)
    }

    /// The original checkpoint is required until a separate pair has been rebuilt and verified.
    func relocate(from source: Reopening) -> CounterBackupRescue {
        destinations(from: source)
    }

    /// Selection never changes the active cycle. A stale confirmation cannot redirect a later one.
    private func destinations(from source: Reopening?) -> CounterBackupRescue {
        let expected = folders
        var excluded = retired
        if let expected {
            excluded += [expected.copies, expected.keys]
        }
        if let recordLocation {
            excluded.append(recordLocation)
        }
        let protected = excluded
        return .copies { [self] url in
            let copy = try await grant(url, excluding: protected)
            return .keys { [self] url in
                let key = try await grant(url, excluding: protected + [copy.location])
                return .records { [self] url in
                    let record = try await grant(url, excluding: protected + [copy.location, key.location])
                    return .ready { [self] in
                        try requireAccess()
                        guard let expected, folders == expected, reopening == nil,
                              last != nil || !retired.isEmpty else { throw CounterBackupFailure.invalid }
                        if let source {
                            if relocation == nil {
                                guard source.folders == expected,
                                      source.record.folder?.location == recordLocation,
                                      source.record.proof.checkpoint == last?.files.id else {
                                    throw CounterBackupFailure.invalid
                                }
                                relocation = (source, copies, keys)
                            }
                        } else if relocation != nil {
                            throw CounterBackupFailure.invalid
                        }
                        retired = protected
                        copies = copy.url
                        keys = key.url
                        folders = .init(copies: copy.location, keys: key.location)
                        last = nil
                        pending = nil
                        initialRecord = record
                        recordLocation = record.location
                        return records(in: record.url, pinned: .init(location: record.location))
                    }
                }
            }
        }
    }

    private func grant(_ url: URL, excluding protected: [CounterTransferFiles.Location]) async throws -> Grant {
        try requireAccess()
        let location = try await CounterTransferFiles.recordDestination(url).location
        try requireAccess()
        guard !protected.contains(where: location.overlaps) else { throw CounterBackupFailure.sameFolder }
        return Grant(url: url, location: location)
    }

    /// Pin the existing record before the monitor starts. A missing first record must never be recreated.
    var resumedRecords: CounterRecordCheck? {
        guard let record = reopening?.record, let folder = record.folder else { return nil }
        return records(in: folder.url, pinned: .init(location: folder.location, confirmed: record.proof.checkpoint))
    }

    /// Reuse a single name per checkpoint. Losing the record must not stop new backup pairs.
    func records(in folder: URL) -> CounterRecordCheck {
        records(in: folder, pinned: nil)
    }

    private func records(in folder: URL, pinned: CounterTransferFiles.RecordDestination?) -> CounterRecordCheck {
        var destination = pinned
        return CounterRecordCheck { [self] receipt in
            try requireAccess()
            guard let last, receipt.checkpoint == last.files.id, let folders else {
                throw CounterBackupFailure.staleProof
            }
            let proof = CounterTransferFiles.Proof(version: 1, checkpoint: last.files.id, digest: Data(last.digest))
            let upload: CounterBackupUpload
            do {
                if destination == nil {
                    let selected = try await grant(folder, excluding: retired)
                    destination = .init(location: selected.location)
                }
                try requireAccess()
                recordLocation = destination?.location
                upload = try await CounterTransferFiles.writeProof(
                    proof,
                    to: folder,
                    copies: copies,
                    keys: keys,
                    expected: folders,
                    excluding: retired,
                    automatic: destination,
                    inspectDownload: service.inspectDownload,
                    inspectUpload: inspectUpload
                )
            } catch {
                try requireAccess()
                throw error
            }
            try requireAccess()
            destination?.confirmed = proof.checkpoint
            return upload
        }
    }

    /// Pin the verified checkpoint while the folder picker is open, even if the monitor advances.
    func saveProof(for receipt: CounterBackupReceipt) -> CounterTransferAction? {
        guard !stopped, let pair = last, let folders, receipt.checkpoint == pair.files.id else { return nil }
        let proof = CounterTransferFiles.Proof(version: 1, checkpoint: pair.files.id, digest: Data(pair.digest))
        return .saveProof(pair.receipt) { [self] folder in
            try requireAccess()
            guard last?.files.id == proof.checkpoint else { throw CounterBackupFailure.staleProof }
            _ = try await CounterTransferFiles.writeProof(
                proof,
                to: folder,
                copies: copies,
                keys: keys,
                expected: folders,
                excluding: retired,
                inspectDownload: service.inspectDownload
            )
            try requireAccess()
            return .proofSaved(pair.receipt)
        }
    }

    /// Reject replaced directories or a rollback, even when both substituted files are valid.
    func check() async throws -> CounterBackupReceipt {
        try requireAccess()
        let current = try await CounterTransferFiles.folders(copies, keys)
        try requireAccess()
        guard folders == nil || folders == current else { throw CounterBackupFailure.invalid }
        if let initialRecord {
            let location = try await CounterTransferFiles.recordDestination(initialRecord.url).location
            try requireAccess()
            guard initialRecord.location == location else { throw CounterBackupFailure.invalid }
        }
        if let relocation {
            _ = try await authenticate(relocation.source, copies: relocation.copies, keys: relocation.keys)
            try requireAccess()
        }
        if let reopening {
            guard reopening.folders == current else { throw CounterBackupFailure.invalid }
            return try await resume(reopening)
        }
        folders = current
        let previous: (CounterBackupPayload, CounterBackupReceipt)?
        if let last {
            previous = try await open(last, in: current)
            try requireAccess()
        } else {
            previous = nil
        }
        // Verify both identities even if the current data matches the older receipt again.
        if let pending {
            let (recovered, receipt) = try await open(pending, in: current)
            try requireAccess()
            if try service.read() == recovered.snapshot {
                return try confirm(pending, payload: recovered, receipt: receipt)
            }
            try requireAccess()
            self.pending = nil
        }
        if let (prior, receipt) = previous, try service.read() == prior.snapshot {
            try requireAccess()
            return receipt
        }
        let payload = try CounterBackupPayload(date: Date(), snapshot: service.read())
        _ = try payload.snapshot.report()
        let files = CounterTransferFiles()
        let protection = service.freshProtection(checkpoint: files.id)
        let bytes = try await protection.sealSnapshot(payload)
        let digest = try await fingerprint(bytes)
        try requireAccess()
        guard try service.read() == payload.snapshot else { throw CounterBackupFailure.invalid }
        try requireAccess()
        let location = try await files.writeCopy(bytes, to: copies, expected: current.copies)
        try requireAccess()
        try await files.writeKey(
            protection,
            to: keys,
            copyFolder: copies,
            separateFrom: location,
            expected: current.keys
        )
        guard !stopped else { throw CancellationError() }
        let receipt = CounterBackupReceipt(date: payload.date, reference: files.name)
        let written = WrittenPair(files: files, digest: digest, receipt: receipt)
        pending = written
        try requireAccess()
        let (result, updated) = try await open(written, in: current)
        try requireAccess()
        guard result.snapshot == payload.snapshot else { throw CounterBackupFailure.invalid }
        return try confirm(written, payload: result, receipt: updated)
    }

    /// Only a complete, authenticated match can enable future writes. Never fall through to a fresh export.
    private func resume(_ point: Reopening) async throws -> CounterBackupReceipt {
        let (payload, pair) = try await authenticate(point, copies: copies, keys: keys)
        let verified = try confirm(pair, payload: payload, receipt: pair.receipt)
        folders = point.folders
        reopening = nil
        return verified
    }

    /// Reacquire all three grants and compare the entire isolated ledger before allowing a new destination.
    private func authenticate(
        _ point: Reopening,
        copies: URL,
        keys: URL
    ) async throws -> (CounterBackupPayload, WrittenPair) {
        let files = CounterTransferFiles(id: point.record.proof.checkpoint)
        let (archive, protection, upload, keyUpload) = try await files.readBack(
            copies: copies,
            keys: keys,
            principal: service.principal,
            expected: point.folders,
            expectedKey: point.keyDigest,
            inspectDownload: service.inspectDownload,
            inspectUpload: inspectUpload
        )
        try requireAccess()
        let digest = try await fingerprint(archive)
        guard Data(digest) == point.record.proof.digest else { throw CounterBackupFailure.invalid }
        let payload = try await protection.openSnapshot(archive)
        try requireAccess()
        try await CounterTransferFiles.recheckProof(point.record, inspectDownload: service.inspectDownload)
        try requireAccess()
        guard try service.read() == payload.snapshot else {
            throw CounterBackupFailure.invalid
        }
        let receipt = CounterBackupReceipt(
            date: payload.date,
            reference: files.name,
            upload: upload,
            keyUpload: keyUpload
        )
        return (payload, WrittenPair(files: files, digest: digest, receipt: receipt))
    }

    /// Rehearse only when promoting a pair. Subsequent checks still authenticate both files.
    private func confirm(
        _ written: WrittenPair,
        payload: CounterBackupPayload,
        receipt: CounterBackupReceipt
    ) throws -> CounterBackupReceipt {
        try requireAccess()
        let billing: CounterBackupBilling
        do {
            billing = try service.rebuild(payload, checking: requireAccess).billing
        } catch is CancellationError {
            throw CancellationError()
        } catch CounterBackupFailure.denied {
            throw CounterBackupFailure.denied
        } catch {
            try requireAccess()
            throw CounterBackupFailure.reconstruction
        }
        guard try service.read() == payload.snapshot else { throw CounterBackupFailure.invalid }
        try requireAccess()
        var verified = receipt
        verified.billing = billing
        verified.checkpoint = written.files.id
        pending = nil
        initialRecord = nil
        relocation = nil
        last = WrittenPair(files: written.files, digest: written.digest, receipt: verified)
        return verified
    }

    private func open(
        _ expected: WrittenPair,
        in folders: CounterTransferFiles.Folders
    ) async throws -> (CounterBackupPayload, CounterBackupReceipt) {
        let (archive, protection, upload, keyUpload) = try await expected.files.readBack(
            copies: copies,
            keys: keys,
            principal: service.principal,
            expected: folders,
            inspectDownload: service.inspectDownload,
            inspectUpload: inspectUpload
        )
        try requireAccess()
        guard try await fingerprint(archive) == expected.digest else { throw CounterBackupFailure.invalid }
        let payload = try await protection.openSnapshot(archive)
        guard payload.date == expected.receipt.date else { throw CounterBackupFailure.invalid }
        var receipt = expected.receipt
        receipt.upload = upload
        receipt.keyUpload = keyUpload
        return (payload, receipt)
    }

    @concurrent
    private func fingerprint(_ bytes: Data) async throws -> SHA256.Digest {
        try Task.checkCancellation()
        return SHA256.hash(data: bytes)
    }
}
#endif
