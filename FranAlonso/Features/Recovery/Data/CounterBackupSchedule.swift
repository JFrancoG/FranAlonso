#if FRANALONSO_AUTH_FIXTURE
import CryptoKit
import Foundation

/// One foreground window owns the destinations and the identity of its last verified pair.
/// Backup contents, key material and scoped permissions are released after each check.
@MainActor
final class CounterBackupSchedule {
    private struct Verified {
        let files: CounterTransferFiles
        let digest: SHA256.Digest
        let receipt: CounterBackupReceipt
    }

    private let service: CounterBackupService
    private let copies: URL
    private let keys: URL
    private let inspectUpload: @Sendable (URL) -> CounterBackupUpload
    private var folders: CounterTransferFiles.Folders?
    private var last: Verified?
    private var stopped = false

    init(
        service: CounterBackupService,
        copies: URL,
        keys: URL,
        inspectUpload: @escaping @Sendable (URL) -> CounterBackupUpload = CounterUploadSignals.read
    ) {
        self.inspectUpload = inspectUpload
        self.service = service
        self.copies = copies
        self.keys = keys
    }

    func cancel() {
        stopped = true
    }

    private func requireAccess() throws {
        guard !stopped else { throw CancellationError() }
        try service.requireAccess()
    }

    /// Reject replaced directories or a rollback, even when both substituted files are valid.
    func check() async throws -> CounterBackupReceipt {
        try requireAccess()
        let current = try await CounterTransferFiles.folders(copies, keys)
        try requireAccess()
        guard folders == nil || folders == current else { throw CounterBackupFailure.invalid }
        folders = current
        if let last {
            let (previous, receipt) = try await open(last, in: current)
            try requireAccess()
            if try service.read() == previous.snapshot {
                try requireAccess()
                return receipt
            }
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
        try await files.writeKey(protection, to: keys, separateFrom: location, expected: current.keys)
        try requireAccess()
        let receipt = CounterBackupReceipt(date: payload.date, reference: files.name)
        let written = Verified(files: files, digest: digest, receipt: receipt)
        let (result, updated) = try await open(written, in: current)
        try requireAccess()
        guard result.snapshot == payload.snapshot else { throw CounterBackupFailure.invalid }
        guard try service.read() == payload.snapshot else { throw CounterBackupFailure.invalid }
        try requireAccess()
        last = written
        return updated
    }

    private func open(
        _ expected: Verified,
        in folders: CounterTransferFiles.Folders
    ) async throws -> (CounterBackupPayload, CounterBackupReceipt) {
        let (archive, protection, upload) = try await expected.files.readBack(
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
        return (payload, receipt)
    }

    @concurrent
    private func fingerprint(_ bytes: Data) async throws -> SHA256.Digest {
        try Task.checkCancellation()
        return SHA256.hash(data: bytes)
    }
}
#endif
