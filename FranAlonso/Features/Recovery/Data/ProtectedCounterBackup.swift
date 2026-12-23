import CryptoKit
import Foundation

/// A cold, isolated store and its optional write-ahead log. The caller must stop all writers first.
struct CounterStoreImage: Codable, Equatable {
    let store: Data
    let wal: Data?

    /// Limits peak allocation for the small counter rehearsal. Larger stores require a different format.
    static let maximumBytes = 8 * 1024 * 1024

    fileprivate var fitsEnvelope: Bool {
        !store.isEmpty && store.count <= Self.maximumBytes - (wal?.count ?? 0)
    }
}

/// Authenticates a snapshot against a separately trusted key, principal and recovery checkpoint.
/// The caller supplies a fresh random key per checkpoint and must verify ownership independently.
/// This format neither authorizes a session nor establishes which checkpoint is current.
struct ProtectedCounterBackup {
    enum Failure: Error {
        case rejected
    }

    let key: SymmetricKey
    let principal: String
    let checkpoint: UUID

    private static let maximumArchiveBytes = 12 * 1024 * 1024

    /// A fixed prefix and fixed-width UUID leave the remaining bytes exclusively for the opaque UID.
    private func context(format: String) throws -> Data {
        guard key.bitCount == 256, !principal.isEmpty else { throw Failure.rejected }
        let prefix = "FranAlonso.\(format).\(checkpoint.uuidString)."
        return Data(prefix.utf8) + Data(principal.utf8)
    }

    /// Seals both files under one fresh nonce. No key or identity is included in the returned bytes.
    @concurrent
    func seal(_ image: CounterStoreImage) async throws -> Data {
        try Task.checkCancellation()
        guard image.fitsEnvelope else { throw Failure.rejected }
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        return try encrypt(encoder.encode(image), format: "counter.v1")
    }

    private func encrypt(_ payload: Data, format: String) throws -> Data {
        try Task.checkCancellation()
        let associatedData = try context(format: format)
        let sealed = try AES.GCM.seal(payload, using: key, authenticating: associatedData)
        guard let bytes = sealed.combined, bytes.count <= Self.maximumArchiveBytes else { throw Failure.rejected }
        try Task.checkCancellation()
        return bytes
    }

    /// Authenticates before decoding. Invalid keys, corrupt archives and mismatched context share one error.
    @concurrent
    func open(_ archive: Data) async throws -> CounterStoreImage {
        let image: CounterStoreImage = try decrypt(archive, format: "counter.v1")
        guard image.fitsEnvelope else { throw Failure.rejected }
        return image
    }

    private func decrypt<Value: Decodable>(_ archive: Data, format: String) throws -> Value {
        try Task.checkCancellation()
        guard archive.count <= Self.maximumArchiveBytes else { throw Failure.rejected }
        do {
            let box = try AES.GCM.SealedBox(combined: archive)
            let payload = try AES.GCM.open(box, using: key, authenticating: context(format: format))
            try Task.checkCancellation()
            let decoded = try JSONDecoder().decode(Value.self, from: payload)
            try Task.checkCancellation()
            return decoded
        } catch {
            try Task.checkCancellation()
            throw Failure.rejected
        }
    }
}

#if FRANALONSO_AUTH_FIXTURE
extension ProtectedCounterBackup {
    /// Logical demo data cannot be opened as physical store files, even with the same key and checkpoint.
    @concurrent
    func sealSnapshot(_ snapshot: CounterBackupPayload) async throws -> Data {
        try Task.checkCancellation()
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        let payload = try encoder.encode(snapshot)
        guard payload.count <= CounterStoreImage.maximumBytes else { throw Failure.rejected }
        return try encrypt(payload, format: "demo.counter.portable.v1")
    }

    @concurrent
    func openSnapshot(_ archive: Data) async throws -> CounterBackupPayload {
        try decrypt(archive, format: "demo.counter.portable.v1")
    }
}
#endif
