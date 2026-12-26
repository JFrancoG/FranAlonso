#if FRANALONSO_AUTH_FIXTURE
import CryptoKit
import Foundation

/// The capture date is inside the authenticated payload, never inferred from file metadata.
struct CounterBackupPayload: Codable {
    let date: Date
    let snapshot: CounterBackupSnapshot
}

/// Practice only. This independent credential is as sensitive as the contents of the entire copy.
struct CounterTransferKey: Codable {
    private let version: Int
    private let checkpoint: UUID
    private let secret: Data

    static func encode(_ protection: ProtectedCounterBackup) throws -> Data {
        let credential = Self(
            version: 1,
            checkpoint: protection.checkpoint,
            secret: protection.key.withUnsafeBytes { Data($0) }
        )
        return try JSONEncoder().encode(credential)
    }

    /// The caller supplies the authorized principal. The key file cannot claim an identity.
    static func protection(from data: Data, principal: String) throws -> ProtectedCounterBackup {
        let credential = try JSONDecoder().decode(Self.self, from: data)
        guard credential.version == 1, credential.secret.count == 32 else { throw CounterBackupFailure.invalid }
        return ProtectedCounterBackup(
            key: SymmetricKey(data: credential.secret),
            principal: principal,
            checkpoint: credential.checkpoint
        )
    }
}
#endif
