import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@MainActor
@Suite("Counter entry")
struct CounterEntryTests {
    @Test
    func normalCompositionOffersOnlyCounterSections() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        let shell = AppShellViewModel(profile: dependencies.shellProfile)
        #expect(shell.sections == [.inventory, .checkout, .history, .services])
        #expect(shell.selectedSection == .inventory)
        for section in [AppSection.checkout, .history, .services, .inventory] {
            shell.selectedSection = section
            #expect(shell.selectedSection == section)
        }
        shell.selectedSection = .history
        for section in [AppSection.clients, .reports, .catalog, .workday] {
            shell.selectedSection = section
            #expect(shell.selectedSection == .history)
        }
        let nextSession = AppShellViewModel(profile: dependencies.shellProfile)
        #expect(nextSession.selectedSection == .inventory)
    }

#if FRANALONSO_AUTH_FIXTURE
    @Test
    func demoKeepsIntegratedNavigation() throws {
        let demo = try DevelopDemoComposition.make(configuration: .workday).applicationComposition
        let shell = AppShellViewModel(profile: demo.dependencies.shellProfile)
        #expect(shell.sections == [.workday, .history, .clients, .catalog, .reports])
        shell.selectedSection = .checkout
        #expect(shell.selectedSection == .workday)
        shell.selectedSection = .clients
        #expect(shell.selectedSection == .clients)
    }
#endif

    @Test
    func reopeningAnExistingStoreRejectsAnUnboundAccountWithoutReplacingRows() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: directory)
        }
        let url = directory.appending(path: "counter.store")
        let sale = try viewModelSale()
        let lifetime = DiskStoreLifetime()
        do {
            let first = try openCounter(at: url)
            lifetime.container = first.modelContainer
            let inspector = SwiftDataStorePristineDataSource(modelContainer: first.modelContainer)
            #expect(try await inspector.isPristine())
            try SaleLocalDataSource().upsert(sale, in: ModelContext(first.modelContainer))
        }
        try await lifetime.requireRelease()
        let startup = ApplicationStartupViewModel {
            try self.openCounter(at: url)
        }
        startup.start()
        let reopened = try #require(startup.composition)
        let inspector = SwiftDataStorePristineDataSource(modelContainer: reopened.modelContainer)
        let source = KeychainLocalPrincipalDataSource(
            readBinding: { .missing },
            addBinding: { _ in
                Issue.record("An existing store cannot be claimed")
                return .failed
            },
            isStorePristine: { try await inspector.isPristine() }
        )
        let authorizer = LocalPrincipalAuthorizer(localDataSource: source)
        await #expect(throws: LocalPrincipalAuthorizationError.localStoreNotPristine) {
            try await authorizer.authorize(AuthenticationSession(id: "other")) { true }
        }
        #expect(try SaleLocalDataSource().fetchAll(in: ModelContext(reopened.modelContainer)) == [sale])
    }

    @Test(arguments: ["", "-wal", "-shm", "-journal"])
    func incompleteStoreCannotBecomeAnEmptyCounterOnStartOrRetry(_ suffix: String) async throws {
        try await withRecoveryStore { url in
            let evidence = URL(filePath: url.path + suffix)
            let original = suffix.isEmpty ? Data() : Data([19, 84, 5])
            try original.write(to: evidence)
            let startup = ApplicationStartupViewModel {
                try self.openCounter(at: url)
            }

            startup.start()
            #expect(startup.hasFailed)
            startup.retry()
            #expect(startup.failureCount == 2)
            #expect(startup.composition == nil)
            #expect(try Data(contentsOf: evidence) == original)
            let files = try FileManager.default.contentsOfDirectory(atPath: url.deletingLastPathComponent().path)
            #expect(files == [evidence.lastPathComponent])
        }
    }

    @Test
    func aDirectoryAtTheStorePathIsNotANewInstallation() async throws {
        try await withRecoveryStore { url in
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
            let marker = url.appending(path: "preserve")
            let bytes = Data([47])
            try bytes.write(to: marker)
            let startup = ApplicationStartupViewModel {
                try self.openCounter(at: url)
            }
            startup.start()
            #expect(startup.hasFailed)
            #expect(try Data(contentsOf: marker) == bytes)
        }
    }

    @Test
    func explicitRetryAfterRestoringTheOriginalReturnsItsData() async throws {
        try await withRecoveryStore { url in
            let lifetime = DiskStoreLifetime()
            let product = ProductPreviewFixtures.standard.primaryProduct
            do {
                let initial = try openCounter(at: url)
                lifetime.container = initial.modelContainer
                let context = ModelContext(initial.modelContainer)
                context.insert(ProductModel(product))
                try context.save()
            }
            try await lifetime.requireRelease()

            let held = url.appendingPathExtension("held")
            try FileManager.default.moveItem(at: url, to: held)
            try Data().write(to: url)
            do {
                let startup = ApplicationStartupViewModel {
                    try self.openCounter(at: url)
                }
                startup.start()
                try #require(startup.hasFailed)
                try FileManager.default.removeItem(at: url)
                try FileManager.default.moveItem(at: held, to: url)
                startup.start()
                #expect(startup.composition == nil)
                startup.retry()
                let restored = try #require(startup.composition)
                lifetime.container = restored.modelContainer
                let context = ModelContext(restored.modelContainer)
                #expect(try ProductLocalDataSource().fetchAll(in: context) == [product])
            }
            try await lifetime.requireRelease()
        }
    }

    private func openCounter(at url: URL) throws -> ApplicationComposition {
        let configuration = ModelConfiguration(
            "CounterEntry",
            schema: .franAlonso,
            url: url,
            allowsSave: true,
            cloudKitDatabase: .none
        )
        let store = try ModelContainer.openChecked(
            for: Schema.franAlonso,
            migrationPlan: PhaseFiveSchemaMigrationPlan.self,
            configuration: configuration
        )
        return ApplicationComposition(
            modelContainer: store,
            dependencies: .preview(modelContainer: store, profile: .counter),
            runtime: nil
        )
    }

    @Test
    func failedOpeningNeverSubstitutesAStoreOrRepeatsBootstrap() throws {
        let delegate = AppDelegate()
        var configurations = 0
        delegate.completeApplicationBootstrap(for: .live) {
            configurations += 1
            return true
        }
        let store = try ModelContainer.inMemory(for: .franAlonso)
        let original = try viewModelSale()
        try SaleLocalDataSource().upsert(original, in: ModelContext(store))
        var attempts = 0
        let startup = ApplicationStartupViewModel {
            attempts += 1
            guard attempts == 3 else { throw OpeningFailure.unavailable }
            return ApplicationComposition(
                modelContainer: store,
                dependencies: .preview(modelContainer: store),
                runtime: nil
            )
        }

        startup.start()
        startup.start()
        #expect(attempts == 1)
        #expect(!startup.retryFailed)
        #expect(startup.hasFailed)
        #expect(startup.composition == nil)
        startup.retry()
        #expect(startup.hasFailed)
        #expect(startup.retryFailed)
        #expect(startup.composition == nil)
        startup.retry()
        #expect(!startup.retryFailed)
        let opened = try #require(startup.composition)
        #expect(!startup.hasFailed)
        #expect(opened.modelContainer === store)
        #expect(try SaleLocalDataSource().fetchAll(in: ModelContext(opened.modelContainer)) == [original])
        startup.retry()
        startup.start()
        #expect(attempts == 3)
        #expect(configurations == 1)
        #expect(delegate.firebaseBootstrapState == .configured)
    }
}

private enum OpeningFailure: Error {
    case unavailable
}
