import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
final class DiskStoreLifetime {
    enum Failure: Error {
        case retainedContainer
    }

    weak var container: ModelContainer?

    func requireRelease(within limit: Duration = .seconds(2)) async throws {
        try Task.checkCancellation()
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: limit)
        while container != nil {
            guard clock.now < deadline else { throw Failure.retainedContainer }
            await Task.yield()
            try Task.checkCancellation()
        }
    }
}

@MainActor
func withRecoveryStore(
    _ operation: @MainActor (URL) async throws -> Void
) async throws {
    let directory = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
    defer {
        try? FileManager.default.removeItem(at: directory)
    }
    try await operation(directory.appending(path: "Recovery.store"))
}

@MainActor
@Suite("Container lifetime before reopening")
struct DiskStoreLifetimeTests {
    @Test
    func retainedContainerPreventsReopening() async throws {
        let probe = DiskStoreLifetime()
        let owner = try ModelContainer.inMemory(for: .franAlonso)
        probe.container = owner
        await #expect(throws: DiskStoreLifetime.Failure.retainedContainer) {
            try await probe.requireRelease(within: .zero)
        }
        #expect(probe.container === owner)
    }

    @Test
    func waitsForTheOwnerToReleaseBeforeReopening() async throws {
        let probe = DiskStoreLifetime()
        let owner = Owner()
        owner.container = try ModelContainer.inMemory(for: .franAlonso)
        let wait = Task.immediate { @MainActor in
            probe.container = owner.container
            try await probe.requireRelease()
            #expect(probe.container == nil)
        }
        #expect(probe.container != nil)
        owner.container = nil
        try await wait.value
        #expect(probe.container == nil)
    }

    @Test
    func cancellationStopsTheWaitWhileTheOwnerIsAlive() async throws {
        let probe = DiskStoreLifetime()
        let owner = try ModelContainer.inMemory(for: .franAlonso)
        probe.container = owner
        let wait = Task { @MainActor in
            try await probe.requireRelease()
        }
        wait.cancel()
        await #expect(throws: CancellationError.self) {
            try await wait.value
        }
        #expect(probe.container === owner)
    }

    @Test
    func cancellationInterruptsAnActiveWaitBeforeReopening() async throws {
        let probe = DiskStoreLifetime()
        let owner = try ModelContainer.inMemory(for: .franAlonso)
        let wait = Task.immediate { @MainActor in
            probe.container = owner
            try await probe.requireRelease()
        }
        #expect(probe.container === owner)
        wait.cancel()
        await #expect(throws: CancellationError.self) {
            try await wait.value
        }
        #expect(probe.container === owner)
    }

    @Test
    func aReleasedOwnerDoesNotMaskRetentionOnTheNextOpening() async throws {
        let probe = DiskStoreLifetime()
        let first = Owner()
        first.container = try ModelContainer.inMemory(for: .franAlonso)
        probe.container = first.container
        first.container = nil
        try await probe.requireRelease()

        let second = try ModelContainer.inMemory(for: .franAlonso)
        probe.container = second
        await #expect(throws: DiskStoreLifetime.Failure.retainedContainer) {
            try await probe.requireRelease(within: .zero)
        }
        #expect(probe.container === second)
    }

    @MainActor
    private final class Owner {
        var container: ModelContainer?
    }
}
