import CryptoKit
import Foundation
import Testing

@testable import FranAlonso

@Suite("Authenticated counter snapshots")
struct ProtectedCounterBackupTests {
    private let owner = "príncipal-A"
    private let key = SymmetricKey(size: .bits256)
    private let checkpoint = viewModelUUID(2110)
    private let snapshot = CounterStoreImage(store: Data("synthetic-store".utf8), wal: Data("pending-write".utf8))

    private var backup: ProtectedCounterBackup {
        ProtectedCounterBackup(key: key, principal: owner, checkpoint: checkpoint)
    }

    @Test
    func repeatedProtectionPreservesBothFilesWithoutReusingAnEnvelope() async throws {
        let first = try await backup.seal(snapshot)
        let second = try await backup.seal(snapshot)
        #expect(first != second)
        #expect(first.range(of: snapshot.store) == nil)
        #expect(first.range(of: Data(owner.utf8)) == nil)
        let recovered = try await backup.open(first)
        #expect(recovered == snapshot)
        let single = CounterStoreImage(store: snapshot.store, wal: nil)
        let sealed = try await backup.seal(single)
        #expect(try await backup.open(sealed) == single)
    }

    @Test
    func rejectsSubstitutionEvenWhenNamesAreCanonicallyEquivalent() async throws {
        let bytes = try await backup.seal(snapshot)
        let otherKey = SymmetricKey(size: .bits256)
        let alternatives: [ProtectedCounterBackup] = [
            .init(key: key, principal: "foreign", checkpoint: checkpoint),
            .init(key: key, principal: "pri\u{301}ncipal-A", checkpoint: checkpoint),
            .init(key: key, principal: owner, checkpoint: viewModelUUID(2111)),
            .init(key: otherKey, principal: owner, checkpoint: checkpoint)
        ]
        for other in alternatives {
            await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
                try await other.open(bytes)
            }
        }
        let short = ProtectedCounterBackup(key: SymmetricKey(size: .bits128), principal: owner, checkpoint: checkpoint)
        let missing = ProtectedCounterBackup(key: key, principal: "", checkpoint: checkpoint)
        for invalid in [short, missing] {
            await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
                try await invalid.seal(snapshot)
            }
        }
    }

    @Test
    func rejectsAlterationsTruncationAndTrailingBytes() async throws {
        let bytes = try await backup.seal(snapshot)
        for index in [0, bytes.count / 2, bytes.count - 1] {
            var damaged = bytes
            damaged[index] ^= 1
            await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
                try await backup.open(damaged)
            }
        }
        for damaged in [Data(), Data(bytes.dropLast()), bytes + Data([0])] {
            await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
                try await backup.open(damaged)
            }
        }
    }

    @Test
    func rejectsMissingPrincipalFileAndOversizeInput() async throws {
        let empty = CounterStoreImage(store: Data(), wal: snapshot.wal)
        let large = CounterStoreImage(store: Data(count: 8 * 1024 * 1024), wal: Data([1]))
        for invalid in [empty, large] {
            await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
                try await backup.seal(invalid)
            }
        }
        await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
            try await backup.open(Data(count: 12 * 1024 * 1024 + 1))
        }
    }

    @Test
    func cancelledWorkReturnsNoUsableImage() async throws {
        let bytes = try await backup.seal(snapshot)
        await #expect(throws: CancellationError.self) {
            try await withThrowingTaskGroup(of: CounterStoreImage.self) { group in
                group.cancelAll()
                group.addTask { try await backup.open(bytes) }
                _ = try await group.next()
            }
        }
    }
}
