#if FRANALONSO_AUTH_FIXTURE
import CryptoKit
import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
@Suite("Counter backup in the authenticated demonstration")
struct CounterBackupIntegrationTests {
    @Test
    func onlyCounterDemoCanCreateAnAuthorizedPoint() async throws {
        for configuration in [DevelopDemoComposition.Configuration.clients, .clientsResponseLost, .workday] {
            let demo = try DevelopDemoComposition.make(configuration: configuration)
            #expect(demo.applicationComposition.dependencies.makeCounterBackup == nil)
        }
        let demo = try DevelopDemoComposition.make(configuration: .counter)
        let composition = demo.applicationComposition
        let shell = AppShellViewModel(profile: composition.dependencies.shellProfile)
        #expect(shell.sections == [.inventory, .checkout, .history, .services])
        #expect(composition.runtime == nil)
        #expect(try ModelContext(composition.modelContainer).fetchCount(FetchDescriptor<ClientModel>()) == 0)
        let make = try #require(composition.dependencies.makeCounterBackup)
        #expect(make() == nil)
    }

    @Test
    func restoresTheCapturedBalanceAndPreservesCurrentWork() async throws {
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let model = try #require(session.composition.dependencies.makeCounterBackup?())
        let source = session.composition.modelContainer
        model.requestCreation()
        await model.perform()
        let point = try #require(model.summary)
        #expect(point.stock.map(\.units).sorted() == [2, 8])
        #expect(point.services == 2)
        try changeStock(in: source)
        model.requestRestoration()
        await model.perform()
        #expect(model.recovered == point)
        let quantity = try StockLocalDataSource().quantity(
            for: DevelopDemoProductScenario.primaryProductID,
            in: ModelContext(source)
        )
        #expect(quantity == 9)
        model.reviewPoint()
        model.requestCreation()
        #expect(model.confirmsReplacement)
        model.cancelReplacement()
        #expect(model.summary == point)
        model.requestCreation()
        model.confirmReplacement()
        await model.perform()
        #expect(model.summary?.stock.map(\.units).sorted() == [2, 9])
        await session.signOut()
        try await session.signIn()
        model.requestRestoration()
        await model.perform()
        #expect(model.summary == nil)
        #expect(model.recovered == nil)
        #expect(model.status == .denied)
    }

    @Test
    func detectsConcurrentWritesAndKeepsThePreviousPoint() async throws {
        let source = try seeded()
        var count = 0
        let service = CounterBackupService(
            principal: "synthetic",
            authorized: { true },
            read: {
                count += 1
                if count == 4 {
                    try changeStock(in: source)
                }
                return try CounterBackupSnapshot.read(from: source, principal: "synthetic")
            },
            makeDestination: { try .inMemory(for: .franAlonso) }
        )
        let model = CounterBackupViewModel(create: service.capture)
        model.requestCreation()
        await model.perform()
        let before = try #require(model.summary)
        model.requestCreation()
        model.confirmReplacement()
        await model.perform()
        #expect(model.status == .failed)
        #expect(model.summary == before)
        model.requestRestoration()
        await model.perform()
        #expect(model.recovered == before)
    }

    @Test
    func rejectsClientRowsAndAnOccupiedDestination() async throws {
        let source = try seeded()
        let occupied = try seeded()
        let snapshot = try CounterBackupSnapshot.read(from: source, principal: "synthetic")
        #expect(throws: CounterBackupFailure.invalid) {
            try snapshot.restore(into: occupied, principal: "synthetic")
        }
        try DevelopDemoScenario.clients.seed(in: source)
        #expect(throws: CounterBackupFailure.invalid) {
            try CounterBackupSnapshot.read(from: source, principal: "synthetic")
        }
        #expect(try ModelContext(occupied).fetchCount(FetchDescriptor<ProductModel>()) == 2)
    }

    @Test
    func lateResultCannotRestoreAccessOrReplaceAnEarlierSuccess() async throws {
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        var allowed = true
        let container = session.composition.modelContainer
        let service = CounterBackupService(
            principal: "synthetic",
            authorized: { allowed },
            read: { try CounterBackupSnapshot.read(from: container, principal: "synthetic") },
            makeDestination: {
                allowed = false
                return try .inMemory(for: .franAlonso)
            }
        )
        let model = CounterBackupViewModel(create: service.capture)
        model.requestCreation()
        model.requestCreation()
        await model.perform()
        #expect(model.status == .ready)
        model.requestRestoration()
        await model.perform()
        #expect(model.status == .denied)
        #expect(model.summary == nil)
        #expect(model.recovered == nil)
    }

    @Test
    func cancelledCreationAndFailedRestoreLeaveThePointUsable() async throws {
        let source = try seeded()
        var attempts = 0
        let service = CounterBackupService(
            principal: "synthetic",
            authorized: { true },
            read: { try CounterBackupSnapshot.read(from: source, principal: "synthetic") },
            makeDestination: {
                attempts += 1
                guard attempts > 1 else { throw CounterBackupFailure.invalid }
                return try .inMemory(for: .franAlonso)
            }
        )
        let model = CounterBackupViewModel(create: service.capture)
        model.requestCreation()
        model.cancelWork()
        await model.perform()
        #expect(model.status == .idle)
        model.requestCreation()
        await model.perform()
        model.requestRestoration()
        await model.perform()
        #expect(model.status == .restoreFailed)
        #expect(model.recovered == nil)
        #expect(model.summary != nil)
        model.requestRestoration()
        await model.perform()
        #expect(model.status == .restored)
        #expect(model.recovered?.stock.count == 2)
    }

    @Test
    func physicalAndLogicalCopiesAreNotInterchangeable() async throws {
        let protection = ProtectedCounterBackup(
            key: SymmetricKey(size: .bits256),
            principal: "synthetic",
            checkpoint: UUID()
        )
        let snapshot = try CounterBackupSnapshot.read(from: seeded(), principal: "synthetic")
        let logical = try await protection.sealSnapshot(CounterBackupPayload(date: Date(), snapshot: snapshot))
        let disk = try await protection.seal(CounterStoreImage(store: Data([1]), wal: nil))
        await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
            try await protection.open(logical)
        }
        await #expect(throws: ProtectedCounterBackup.Failure.rejected) {
            try await protection.openSnapshot(disk)
        }
    }

    @Test
    func dismissingDuringRestorationDiscardsLateReportAndKeepsPoint() async throws {
        let source = try seeded()
        weak var active: CounterBackupViewModel?
        let service = CounterBackupService(
            principal: "synthetic",
            authorized: { true },
            read: { try CounterBackupSnapshot.read(from: source, principal: "synthetic") },
            makeDestination: {
                active?.cancelWork()
                return try .inMemory(for: .franAlonso)
            }
        )
        let model = CounterBackupViewModel(create: service.capture)
        active = model
        model.requestCreation()
        await model.perform()
        let previous = try #require(model.summary)
        model.requestRestoration()
        await model.perform()
        #expect(model.recovered == nil)
        #expect(model.summary == previous)
        #expect(model.status == .ready)
        #expect(!model.isBusy)
    }

    @Test
    func refusesDestinationWithUncommittedWork() throws {
        let source = try seeded()
        let snapshot = try CounterBackupSnapshot.read(from: source, principal: "synthetic")
        let destination = try ModelContainer.inMemory(for: .franAlonso)
        let context = destination.mainContext
        context.autosaveEnabled = false
        let first = try #require(snapshot.products.first)
        context.insert(ProductModel(first))
        #expect(throws: CounterBackupFailure.invalid) {
            try snapshot.restore(into: destination, principal: "synthetic")
        }
        #expect(context.hasChanges)
        #expect(try ModelContext(destination).fetchCount(FetchDescriptor<ProductModel>()) == 0)
    }

    private func seeded() throws -> ModelContainer {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        try DevelopDemoProductScenario.seed(in: container)
        try DevelopDemoServiceScenario.seed(in: container)
        return container
    }

    private func changeStock(in container: ModelContainer) throws {
        let movement = try PrepareStockAdjustmentUseCase()(
            id: StockMovementID(rawValue: viewModelUUID(2116)),
            productID: DevelopDemoProductScenario.primaryProductID,
            quantityDelta: 1,
            reason: "Synthetic receipt",
            occurredAt: Date(timeIntervalSince1970: 1_790_641_000)
        )
        _ = try StockLocalDataSource().append(movement, in: ModelContext(container))
    }
}
#endif
