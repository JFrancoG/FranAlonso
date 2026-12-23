import CryptoKit
import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
@Suite("Isolated recovery checks", .timeLimit(.minutes(1)))
struct CounterRecoveryAccessTests {
    @Test
    func invalidBackupsCannotPublishEvenAnEmptyDirectory() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: root)
        }
        let protection = ProtectedCounterBackup(
            key: SymmetricKey(size: .bits256),
            principal: "principal-A",
            checkpoint: viewModelUUID(2113)
        )
        let source = CounterRecoveryStore(directory: root.appending(path: "source"))
        let target = CounterRecoveryStore(directory: root.appending(path: "target"))
        let product = try stockTestProduct()
        try await source.open(creating: true) { container in
            try ProductLocalDataSource().persistPendingUpsert(
                product,
                operationID: viewModelUUID(2114),
                in: ModelContext(container)
            )
        }
        let bytes = try await source.protect(using: protection)
        for binding in [nil, "someone else"] {
            await #expect(throws: CounterRecoveryStore.Failure.unauthorized) {
                try await target.restore(bytes, using: protection, binding: binding)
            }
        }
        await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
            try await target.restore(Data(bytes.dropLast()), using: protection, binding: "principal-A")
        }
        let manager = FileManager.default
        #expect(try manager.contentsOfDirectory(atPath: root.path) == ["source"])
        try await target.restore(bytes, using: protection, binding: "principal-A")
        let marker = target.directory.appending(path: "occupied")
        try Data([1]).write(to: marker)
        await #expect(throws: (any Error).self) {
            try await target.restore(bytes, using: protection, binding: "principal-A")
        }
        #expect(try Data(contentsOf: marker) == Data([1]))
        #expect(try manager.contentsOfDirectory(atPath: root.path).sorted() == ["source", "target"])
        try manager.removeItem(at: marker)
        try await target.open { container in
            let restored = try ProductLocalDataSource().fetchAll(in: ModelContext(container))
            #expect(restored == [product])
        }
    }

    @Test
    func rejectsUnexpectedFilesJournalsAndLinks() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: root)
        }
        let protection = ProtectedCounterBackup(
            key: SymmetricKey(size: .bits256),
            principal: "principal-A",
            checkpoint: viewModelUUID(2115)
        )
        let source = CounterRecoveryStore(directory: root.appending(path: "source"))
        let manager = FileManager.default
        try manager.createDirectory(at: source.directory, withIntermediateDirectories: false)
        try Data([1]).write(to: source.file)
        for name in ["Counter.store-journal", ".hidden", "sidecar"] {
            let item = source.directory.appending(path: name)
            try Data([2]).write(to: item)
            await #expect(throws: CounterRecoveryStore.Failure.unsupportedFiles) {
                try await source.protect(using: protection)
            }
            try manager.removeItem(at: item)
        }
        let wal = source.directory.appending(path: "Counter.store-wal")
        try manager.createSymbolicLink(at: wal, withDestinationURL: source.file)
        await #expect(throws: CounterRecoveryStore.Failure.unsupportedFiles) {
            try await source.protect(using: protection)
        }
        #expect(try Data(contentsOf: source.file) == Data([1]))
    }

    @Test
    func missingSourceNeverCreatesAnEmptyReplacement() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: root)
        }
        let source = CounterRecoveryStore(directory: root.appending(path: "missing"))
        let destination = root.appending(path: "copy")
        #expect(throws: CounterRecoveryStore.Failure.missingStore) {
            try source.copy(to: destination)
        }
        await #expect(throws: CounterRecoveryStore.Failure.missingStore) {
            try await source.open { _ in
                Issue.record("Missing source treated as empty")
            }
        }
        #expect(!FileManager.default.fileExists(atPath: source.file.path))
        #expect(!FileManager.default.fileExists(atPath: destination.path))
    }

    @Test
    func categoryOnlyCopyRejectsClaimsAndCorruptionDoesNotReachTheSource() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: root)
        }
        let source = CounterRecoveryStore(directory: root.appending(path: "source"))
        let group = try CatalogueCategory(
            id: viewModelUUID(2091),
            scope: .services,
            name: "Color",
            members: [],
            operationID: viewModelUUID(2092)
        )
        let data = CatalogueCategoryDataSource()
        try await source.open(creating: true) { container in
            let context = ModelContext(container)
            let baseline = try data.read(.services, in: context)
            _ = try data.save(group, baseline: baseline, in: context)
        }
        let destination = root.appending(path: "restored")
        let copy = try source.copy(to: destination)
        await #expect(throws: LocalPrincipalAuthorizationError.localStoreNotPristine) {
            try await copy.open(binding: nil) { _ in
                Issue.record("A store with only a category must not be claimable")
            }
        }
        await #expect(throws: LocalPrincipalAuthorizationError.differentPrincipal) {
            try await copy.open(principal: "foreign") { _ in
                Issue.record("An unrelated principal must not see the restored catalogue")
            }
        }
        let damaged = Data([255])
        try await copy.open { container in
            let context = ModelContext(container)
            let row = try #require(context.fetch(FetchDescriptor<CatalogueCategoryModel>()).first)
            #expect(try row.toDomain() == group)
            row.members = damaged
            try context.save()
        }
        #expect(throws: (any Error).self) {
            try source.copy(to: destination)
        }
        try await copy.open { container in
            let context = ModelContext(container)
            let shell = AppShellViewModel(profile: .counter)
            shell.loadCategories(in: context)
            #expect(shell.categories.failed)
            let retry = try #require(shell.categories.retry)
            #expect(!retry(context))
            let rows = try context.fetch(FetchDescriptor<CatalogueCategoryModel>())
            #expect(rows.count == 1)
            #expect(rows.first?.members == damaged)
            #expect(rows.first?.operationID == group.operationID)
        }
        let fresh = try source.copy(to: root.appending(path: "second"))
        for store in [source, fresh] {
            try await store.open { container in
                let snapshot = try data.read(.services, in: ModelContext(container))
                #expect(snapshot.groups == [group])
            }
        }
    }

    @Test
    func isolatedDocumentRequiresExistingBindingAndRejectsUnreadablePayload() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: root)
        }
        let source = CounterRecoveryStore(directory: root.appending(path: "original"))
        let document = try billingRenderingDocument()
        let delivery = try SaleClosureTestFixtures.delivery(document, principalID: "principal-A")
        let bytes = try await source.open(creating: true) { container in
            let row = try BillingDocumentDeliveryModel(delivery)
            let context = ModelContext(container)
            context.insert(row)
            try context.save()
            return row.payload
        }
        let copy = try source.copy(to: root.appending(path: "copy"))
        await #expect(throws: LocalPrincipalAuthorizationError.differentPrincipal) {
            try await copy.open(principal: "foreign") { _ in
                Issue.record("Foreign reader admitted")
            }
        }
        await #expect(throws: LocalPrincipalAuthorizationError.localStoreNotPristine) {
            try await copy.open(binding: nil) { _ in
                Issue.record("Unbound reader admitted")
            }
        }
        try await copy.open { container in
            let context = ModelContext(container)
            let row = try #require(context.fetch(FetchDescriptor<BillingDocumentDeliveryModel>()).first)
            #expect(row.payload == bytes)
            row.payloadVersion += 1
            try context.save()
        }
        try await copy.open { container in
            let local = BillingMaterializationPipelineFixtures.local(container)
            await #expect(throws: BillingDocumentPersistenceError.invalidState) {
                try await local.delivery(id: delivery.id)
            }
            let context = ModelContext(container)
            let row = try #require(context.fetch(FetchDescriptor<BillingDocumentDeliveryModel>()).first)
            #expect(row.payloadVersion == 2)
            #expect(row.payload == bytes)
        }
        try await source.open { container in
            let context = ModelContext(container)
            let row = try #require(context.fetch(FetchDescriptor<BillingDocumentDeliveryModel>()).first)
            #expect(row.payload == bytes)
            #expect(try row.toDomain() == delivery)
        }
    }
}
