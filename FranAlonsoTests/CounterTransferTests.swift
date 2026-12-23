#if FRANALONSO_AUTH_FIXTURE
import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
@Suite("Portable counter backup with separate practice key")
struct CounterTransferTests {
    @Test
    func restoreInNewSessionKeepsLocalPointAndRejectsSharedFolder() async throws {
        let copy = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        let key = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: copy)
            try? FileManager.default.removeItem(at: key)
        }
        let source = try await DemoTestSession.make(configuration: .counter)
        defer { source.observation.cancel() }
        let first = try #require(source.composition.dependencies.makeCounterBackup?())
        first.requestCreation()
        await first.perform()
        let captured = try #require(first.summary)
        let date = try #require(first.date)
        first.startExport()
        let export = try #require(first.transfer)
        await select(copy, in: export)
        #expect(export.step == .saveKey)
        export.choose()
        export.cancelPicker()
        #expect(export.step == .saveKey)
        await select(copy.appending(path: "."), in: export)
        #expect(export.failure == .sameFolder)
        #expect(export.step == .saveKey)
        let archive = try onlyFile(copy)
        await select(key, in: export)
        #expect(export.step == .saved)
        let credential = try onlyFile(key)
        await source.signOut()

        let target = try await DemoTestSession.make(configuration: .counter)
        defer { target.observation.cancel() }
        let local = try #require(target.composition.dependencies.makeCounterBackup?())
        let stock = try PrepareStockAdjustmentUseCase()(
            id: StockMovementID(rawValue: viewModelUUID(2220)),
            productID: DevelopDemoProductScenario.primaryProductID,
            quantityDelta: 1,
            reason: "Synthetic receipt",
            occurredAt: Date(timeIntervalSince1970: 1_790_641_000)
        )
        let context = ModelContext(target.composition.modelContainer)
        _ = try StockLocalDataSource().append(stock, in: context)
        local.requestCreation()
        await local.perform()
        local.startImport()
        let read = try #require(local.transfer)
        await select(archive, in: read)
        #expect(read.step == .openKey)
        #expect(read.reference == String(credential.lastPathComponent.prefix(8)))
        await select(credential, in: read)
        #expect(read.step == .review)
        #expect(read.reference == nil)
        #expect(read.review?.date == date)
        #expect(read.review?.report == captured)
        #expect(local.summary?.stock.map(\.units).sorted() == [2, 9])
        local.endTransfer()
        #expect(local.transfer == nil)
        #expect(try StockLocalDataSource().quantity(for: stock.productID, in: context) == 9)
    }

    @Test
    func signOutWhileChoosingDestinationRejectsOldPickerResult() async throws {
        let folder = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: folder) }
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let model = try #require(session.composition.dependencies.makeCounterBackup?())
        model.requestCreation()
        await model.perform()
        model.startExport()
        let export = try #require(model.transfer)
        export.choose()
        await session.signOut()
        try await session.signIn()
        export.selected(.success([folder]))
        await export.perform()
        #expect(export.step == .denied)
        #expect(try files(folder).isEmpty)
    }

    @Test
    func freshWindowCanImportAndIgnoreLateSelectionAfterDismissal() async throws {
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let model = try #require(session.composition.dependencies.makeCounterBackup?())
        model.startImport()
        let transfer = try #require(model.transfer)
        #expect(transfer.step == .openCopy)
        transfer.choose()
        model.cancelWork()
        transfer.selected(.success([FileManager.default.temporaryDirectory]))
        await transfer.perform()
        #expect(model.transfer == nil)
        #expect(transfer.requestID == nil)
        #expect(transfer.review == nil)
    }

    @Test
    func rejectsWrongCredentialAndTruncatedCopyThenRecoversWithoutCapturing() async throws {
        let copy = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        let key = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: copy)
            try? FileManager.default.removeItem(at: key)
        }
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let make = try #require(session.composition.dependencies.makeCounterBackup)
        let model = try #require(make())
        model.requestCreation()
        await model.perform()
        model.startExport()
        let export = try #require(model.transfer)
        await select(copy, in: export)
        await select(key, in: export)
        let archive = try onlyFile(copy)
        let credential = try onlyFile(key)
        let shortened = copy.appending(component: "short.bin")
        let bytes = try Data(contentsOf: archive)
        try bytes.dropLast().write(to: shortened)
        let fresh = try #require(make())
        fresh.startImport()
        let read = try #require(fresh.transfer)
        await select(credential, in: read)
        #expect(read.failure == .unavailable)
        await select(shortened, in: read)
        await select(credential, in: read)
        #expect(read.failure == .unavailable)
        #expect(read.review == nil)
        fresh.endTransfer()

        model.endTransfer()
        model.requestCreation()
        model.confirmReplacement()
        await model.perform()
        model.startExport()
        let other = try #require(model.transfer)
        await select(copy, in: other)
        await select(key, in: other)
        let wrong = try #require(files(key).first { $0 != credential })
        fresh.startImport()
        let second = try #require(fresh.transfer)
        await select(archive, in: second)
        await select(wrong, in: second)
        #expect(second.failure == .unavailable)
        #expect(second.review == nil)
        await select(credential, in: second)
        #expect(second.review?.report.stock.count == 2)
        #expect(fresh.summary == nil)
        let foreign = CounterBackupService(
            principal: "different",
            authorized: { true },
            read: { throw CounterBackupFailure.invalid },
            makeDestination: {
                Issue.record("Foreign archives must be rejected before creating a destination")
                throw CounterBackupFailure.invalid
            }
        )
        let denied = CounterTransferViewModel(action: foreign.importCopy)
        await select(archive, in: denied)
        await select(credential, in: denied)
        #expect(denied.failure == .unavailable)
        #expect(denied.review == nil)
    }

    @Test
    func refusesLinksOversizeAndOverwrite() async throws {
        let folder = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: folder) }
        let data = Data(repeating: 3, count: 40)
        let pair = CounterTransferFiles()
        _ = try await pair.writeCopy(data, to: folder)
        let original = try onlyFile(folder)
        await #expect(throws: (any Error).self) {
            _ = try await pair.writeCopy(Data([5]), to: folder)
        }
        let unchanged = try await CounterTransferFiles.readCopy(original)
        #expect(unchanged == data)
        let link = folder.appending(component: "alias")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: original)
        await #expect(throws: CounterBackupFailure.invalid) {
            try await CounterTransferFiles.readCopy(link)
        }
        let handle = try FileHandle(forWritingTo: original)
        try handle.truncate(atOffset: UInt64(CounterStoreImage.maximumBytes + 1024))
        try handle.close()
        await #expect(throws: CounterBackupFailure.invalid) {
            try await CounterTransferFiles.readCopy(original)
        }
    }

    @Test
    func renamingTheFirstFolderDoesNotMakeItAnIndependentKeyDestination() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let folder = root.appending(component: "first", directoryHint: .isDirectory)
        let renamed = root.appending(component: "second", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let model = try #require(session.composition.dependencies.makeCounterBackup?())
        model.requestCreation()
        await model.perform()
        model.startExport()
        let transfer = try #require(model.transfer)
        await select(folder, in: transfer)
        try FileManager.default.moveItem(at: folder, to: renamed)
        await select(renamed, in: transfer)
        #expect(transfer.failure == .sameFolder)
        #expect(transfer.step == .saveKey)
        #expect(try files(renamed).count == 1)
    }

    @Test
    func exportingOnePointAgainSeparatesKeysEvenWithReversedFoldersAndCancellation() async throws {
        let copy = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        let key = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: copy)
            try? FileManager.default.removeItem(at: key)
        }
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let model = try #require(session.composition.dependencies.makeCounterBackup?())
        model.requestCreation()
        await model.perform()
        model.startExport()
        let first = try #require(model.transfer)
        await select(copy, in: first)
        await select(key, in: first)
        let archive = try onlyFile(copy)
        let credential = try onlyFile(key)
        #expect(archive.lastPathComponent.prefix(8) == credential.lastPathComponent.prefix(8))
        model.endTransfer()

        model.startExport()
        let reversed = try #require(model.transfer)
        await select(key, in: reversed)
        let orphan = try #require(files(key).first { $0 != credential })
        model.endTransfer()
        model.startImport()
        let read = try #require(model.transfer)
        await select(orphan, in: read)
        #expect(read.reference == String(orphan.lastPathComponent.prefix(8)))
        await select(credential, in: read)
        #expect(read.review == nil)
        #expect(read.failure == .unavailable)
        model.endTransfer()
        #expect(read.reference == nil)

        model.startExport()
        let third = try #require(model.transfer)
        await select(copy, in: third)
        await select(key, in: third)
        let latest = try #require(files(key).first { $0 != orphan && $0 != credential })
        model.endTransfer()
        model.startImport()
        let retry = try #require(model.transfer)
        let renamed = copy.appending(component: "renamed.bin")
        try FileManager.default.moveItem(at: orphan, to: renamed)
        await select(renamed, in: retry)
        #expect(retry.reference == nil)
        await select(latest, in: retry)
        #expect(retry.review == nil)
        #expect(retry.failure == .unavailable)
    }

    private func select(_ url: URL, in model: CounterTransferViewModel) async {
        model.choose()
        model.selected(.success([url]))
        await model.perform()
    }

    private func files(_ folder: URL) throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
    }

    private func onlyFile(_ folder: URL) throws -> URL {
        let urls = try files(folder)
        try #require(urls.count == 1)
        return try #require(urls.first)
    }
}
#endif
