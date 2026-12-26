import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
struct CounterRecoveryStore {
    let directory: URL
    var file: URL { directory.appending(path: "Counter.store") }

    enum Failure: Error {
        case missingStore
        case unsupportedFiles
        case unauthorized
    }

    func copy(to destination: URL) throws -> CounterRecoveryStore {
        guard FileManager.default.fileExists(atPath: file.path) else { throw Failure.missingStore }
        try FileManager.default.copyItem(at: directory, to: destination)
        return CounterRecoveryStore(directory: destination)
    }

    func open<Value>(
        creating: Bool = false,
        principal: String = "principal-A",
        binding: String? = "principal-A",
        _ operation: @MainActor (ModelContainer) async throws -> Value
    ) async throws -> Value {
        if creating {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        } else {
            guard FileManager.default.fileExists(atPath: file.path) else { throw Failure.missingStore }
        }
        let lifetime = DiskStoreLifetime()
        let result: Value
        do {
            let schema = Schema.franAlonso
            let configuration = ModelConfiguration(schema: schema, url: file, cloudKitDatabase: .none)
            let container = try ModelContainer.openChecked(
                for: schema,
                migrationPlan: PhaseFiveSchemaMigrationPlan.self,
                configuration: configuration
            )
            lifetime.container = container
            try await authorize(principal, binding: binding, in: container)
            result = try await operation(container)
        } catch {
            try await lifetime.requireRelease()
            throw error
        }
        try await lifetime.requireRelease()
        return result
    }

    private func authorize(_ principal: String, binding: String?, in container: ModelContainer) async throws {
        let inspector = SwiftDataStorePristineDataSource(modelContainer: container)
        let source = KeychainLocalPrincipalDataSource(
            readBinding: {
                guard let binding else { return .missing }
                return .found(Data(binding.utf8))
            },
            addBinding: { _ in
                Issue.record("A restored store cannot create a binding")
                return .failed
            },
            isStorePristine: {
                try await inspector.isPristine()
            }
        )
        try await source.authorize(principalID: principal, canClaim: { true })
    }
}

extension CounterRecoveryStore {
    /// Only for a private synthetic directory after DiskStoreLifetime has confirmed release.
    @concurrent
    nonisolated func protect(using protection: ProtectedCounterBackup) async throws -> Data {
        try Task.checkCancellation()
        let manager = FileManager.default
        let folder = try manager.attributesOfItem(atPath: directory.path)
        guard folder[.type] as? FileAttributeType == .typeDirectory else { throw Failure.unsupportedFiles }
        let names = try manager.contentsOfDirectory(atPath: directory.path)
        let allowed = ["Counter.store", "Counter.store-wal", "Counter.store-shm"]
        guard names.contains("Counter.store") else { throw Failure.missingStore }
        guard Set(names).isSubset(of: allowed) else { throw Failure.unsupportedFiles }
        var remaining = CounterStoreImage.maximumBytes
        for name in names {
            let item = directory.appending(path: name)
            let attributes = try manager.attributesOfItem(atPath: item.path)
            guard attributes[.type] as? FileAttributeType == .typeRegular,
                  let links = attributes[.referenceCount] as? NSNumber, links.intValue == 1,
                  let size = attributes[.size] as? NSNumber, size.uint64Value <= UInt64(remaining) else {
                throw Failure.unsupportedFiles
            }
            remaining -= size.intValue
        }
        let main = try Data(contentsOf: directory.appending(path: "Counter.store"))
        let log = directory.appending(path: "Counter.store-wal")
        let wal = try names.contains("Counter.store-wal") ? Data(contentsOf: log) : nil
        return try await protection.seal(CounterStoreImage(store: main, wal: wal))
    }

    /// Stages only authenticated files under fixed names. The simulated binding must already exist.
    @concurrent
    nonisolated func restore(
        _ archive: Data,
        using protection: ProtectedCounterBackup,
        binding: String?
    ) async throws {
        guard let binding, binding.utf8.elementsEqual(protection.principal.utf8) else { throw Failure.unauthorized }
        let image = try await protection.open(archive)
        let manager = FileManager.default
        let staging = directory.deletingLastPathComponent().appending(path: UUID().uuidString)
        try manager.createDirectory(at: staging, withIntermediateDirectories: false)
        do {
            let options: Data.WritingOptions = [.withoutOverwriting, .completeFileProtection]
            try image.store.write(to: staging.appending(path: "Counter.store"), options: options)
            try image.wal?.write(to: staging.appending(path: "Counter.store-wal"), options: options)
            try Task.checkCancellation()
            try manager.moveItem(at: staging, to: directory)
        } catch {
            try manager.removeItem(at: staging)
            throw error
        }
    }
}
