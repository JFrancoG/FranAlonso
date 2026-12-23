import Foundation
import SwiftData
import SwiftUI
import Testing
@testable import FranAlonso

#if swift(<6.0)
#error("FranAlonsoTests must compile in Swift 6 language mode")
#endif

@Suite("Application dependency composition")
struct AppDependenciesTests {
    @MainActor
    @Test(arguments: [AppShellProfile.counter, .integrated])
    func profileControlsHistoricalClientReads(_ profile: AppShellProfile) async throws {
        let clientID = ClientID(rawValue: viewModelUUID(991))
        let sale = try viewModelSale(stage: .awaitingDocument, clientID: clientID)
        let closed = try viewModelSale(index: 2, stage: .closed, clientID: clientID)
        let clients = CompositionClientRepositoryFake(clients: [])
        let products = CompositionProductRepositoryFake(products: [])
        let services = CompositionServiceRepositoryFake(services: [])
        let dependencies = AppDependencies(
            clientRepository: clients,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: clients),
            productRepository: products,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: products),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: products),
            serviceRepository: services,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: services,
                productRepository: products
            ),
            saleRepository: InMemorySaleRepository(sales: [sale, closed]),
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy(),
            shellProfile: profile
        )
        let workday = dependencies.makeWorkday()
        await workday.load()
        await workday.resolveClientNames()
        let history = dependencies.makeSalesHistory()
        await history.load()
        await history.resolveClientNames()
        let detail = dependencies.makeSaleDetail(SaleDetailDestination(id: viewModelUUID(992), saleID: closed.id))
        await detail.load()
        await detail.resolveClientName()
        let destination = SaleDraftDestination(id: viewModelUUID(993), saleID: sale.id, mode: .operate)
        let draft = dependencies.makeSaleDraft(destination)
        _ = try await draft.load()
        await draft.resolveClientName()
        #expect(draft.sale?.clientID == clientID)
        draft.presentBilling()
        let billing = dependencies.makeBilling(draft, try #require(draft.billingDestination))
        billing.selectKind(.invoice)
        await billing.loadRecipient()
        #expect(await clients.lookupCount == (profile == .counter ? 0 : 5))
    }

#if FRANALONSO_AUTH_FIXTURE
    @Test("Local composition accepts payment and publishes a pending document sale")
    @MainActor
    func localCompositionAcceptsPayment() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.local(
            modelContainer: container,
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )
        var original = try SaleGlobalDiscountDataFixture.domain(globalPercentage: 20)
        try original.start()
        let line = try #require(original.lines.first)
        try original.startLine(id: line.id)
        try original.completeLine(id: line.id)
        try SaleLocalDataSource().upsert(original, in: ModelContext(container))
        let stream = await dependencies.observeSales()
        var iterator = stream.makeAsyncIterator()
        #expect(try await iterator.next() == [original])
        let paymentID = PaymentID(rawValue: UUID(uuidString: "83000000-0000-0000-0000-000000000020")!)
        let paidAt = Date(timeIntervalSinceReferenceDate: 2)
        let accepted = try await dependencies.registerSalePayment(
            original,
            id: paymentID,
            method: .cash,
            paidAt: paidAt
        )
        #expect(accepted.status == .awaitingDocument(paymentID: paymentID, method: .cash, paidAt: paidAt))
        #expect(try await iterator.next() == [accepted])
        #expect(WorkdaySalesPolicy()([accepted]).awaitingClosure == [accepted])
        let pending = try SaleLocalDataSource().pendingUpserts(in: ModelContext(container))
        #expect(pending.count == 1)
        #expect(try pending.first?.sale.toDomain() == accepted)
    }

    @Test("Local dependencies use the SwiftData source of truth with injected telemetry")
    @MainActor
    func localDependenciesUseSwiftDataWithInjectedTelemetry() async throws {
        let container = try ModelContainer.inMemory(for: Schema.franAlonso)
        let dependencies = AppDependencies.local(
            modelContainer: container,
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )

        let clients = await dependencies.observeClients()
        let products = await dependencies.observeProducts()
        let services = await dependencies.observeServices()
        let sales = await dependencies.observeSales()
        var clientIterator = clients.makeAsyncIterator()
        var productIterator = products.makeAsyncIterator()
        var serviceIterator = services.makeAsyncIterator()
        var saleIterator = sales.makeAsyncIterator()

        #expect(try await clientIterator.next() == [])
        #expect(try await productIterator.next() == [])
        #expect(try await serviceIterator.next() == [])
        #expect(try await saleIterator.next() == [])
    }
#endif

    @Test("Injected telemetry data sources compose the shared reporter")
    func injectedTelemetryDataSourcesComposeTheSharedReporter() async {
        let analytics = CompositionAnalyticsDataSourceSpy()
        let crash = CompositionCrashDataSourceSpy()
        let clientRepository = CompositionClientRepositoryFake(clients: [])
        let productRepository = CompositionProductRepositoryFake(products: [])
        let serviceRepository = CompositionServiceRepositoryFake(services: [])
        let dependencies = AppDependencies(
            clientRepository: clientRepository,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: clientRepository),
            productRepository: productRepository,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: productRepository),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: productRepository),
            serviceRepository: serviceRepository,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: serviceRepository,
                productRepository: productRepository
            ),
            saleRepository: InMemorySaleRepository(),
            analyticsDataSource: analytics,
            crashDataSource: crash
        )

        await dependencies.telemetryReporter.updateConsent(.denied)
        await dependencies.telemetryReporter.updateConsent(.granted)
        await dependencies.telemetryReporter.track(.appOpened)
        await dependencies.telemetryReporter.record(.controlledValidation)

        #expect(await analytics.collectionChanges() == [false, true])
        #expect(await analytics.loggedEvents() == [.appOpened])
        #expect(await crash.collectionChanges() == [false, true])
        #expect(await crash.recordedDiagnostics() == [.controlledValidation])
    }

    @Test("SwiftUI environment uses one stable preview default")
    func swiftUIEnvironmentUsesOneStablePreviewDefault() {
        let firstEnvironment = EnvironmentValues()
        let secondEnvironment = EnvironmentValues()

        #expect(
            firstEnvironment.appDependencies.telemetryReporter
                === secondEnvironment.appDependencies.telemetryReporter
        )
    }

    @Test("SwiftUI environment resolves clients through the injected repository")
    func swiftUIEnvironmentResolvesClientsThroughTheInjectedRepository() async throws {
        let expectedClients = [
            Client.draft(
                id: ClientID(rawValue: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!),
                displayName: "Ana Alonso"
            )
        ]
        let repository = CompositionClientRepositoryFake(clients: expectedClients)
        let productRepository = CompositionProductRepositoryFake(products: [])
        let serviceRepository = CompositionServiceRepositoryFake(services: [])
        let dependencies = AppDependencies(
            clientRepository: repository,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: repository),
            productRepository: productRepository,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: productRepository),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: productRepository),
            serviceRepository: serviceRepository,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: serviceRepository,
                productRepository: productRepository
            ),
            saleRepository: InMemorySaleRepository(),
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )
        var environment = EnvironmentValues()

        environment.appDependencies = dependencies
        let stream = await environment.appDependencies.observeClients()
        var iterator = stream.makeAsyncIterator()

        #expect(try await iterator.next() == expectedClients)
        #expect(await repository.observationCallCount() == 1)
    }

    @Test("Preview dependencies expose their seeded clients")
    func previewDependenciesExposeTheirSeededClients() async throws {
        let expectedClients = [
            Client.draft(
                id: ClientID(rawValue: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!),
                displayName: "Ana Alonso"
            )
        ]
        let dependencies = AppDependencies.preview(clients: expectedClients)

        let stream = await dependencies.observeClients()
        var iterator = stream.makeAsyncIterator()

        #expect(try await iterator.next() == expectedClients)
        #expect(try await iterator.next() == nil)
    }

    @Test("Application dependencies resolve Products through the injected repository")
    func dependenciesResolveProductsThroughTheInjectedRepository() async throws {
        let expectedProducts = [compositionProduct()]
        let repository = CompositionProductRepositoryFake(products: expectedProducts)
        let clientRepository = CompositionClientRepositoryFake(clients: [])
        let serviceRepository = CompositionServiceRepositoryFake(services: [])
        let dependencies = AppDependencies(
            clientRepository: clientRepository,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: clientRepository),
            productRepository: repository,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: repository),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: repository),
            serviceRepository: serviceRepository,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: serviceRepository,
                productRepository: repository
            ),
            saleRepository: InMemorySaleRepository(),
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )

        let stream = await dependencies.observeProducts()
        var iterator = stream.makeAsyncIterator()

        #expect(try await iterator.next() == expectedProducts)
        #expect(await repository.observationCallCount() == 1)
    }

    @Test("Preview dependencies expose their seeded Products")
    func previewDependenciesExposeTheirSeededProducts() async throws {
        let expectedProducts = [compositionProduct()]
        let dependencies = AppDependencies.preview(products: expectedProducts)

        let stream = await dependencies.observeProducts()
        var iterator = stream.makeAsyncIterator()

        #expect(try await iterator.next() == expectedProducts)
        #expect(try await iterator.next() == nil)
    }

    @Test("Application dependencies resolve Services through the injected repository")
    func dependenciesResolveServicesThroughTheInjectedRepository() async throws {
        let expectedServices = [try compositionService()]
        let repository = CompositionServiceRepositoryFake(services: expectedServices)
        let clientRepository = CompositionClientRepositoryFake(clients: [])
        let productRepository = CompositionProductRepositoryFake(products: [])
        let dependencies = AppDependencies(
            clientRepository: clientRepository,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: clientRepository),
            productRepository: productRepository,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: productRepository),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: productRepository),
            serviceRepository: repository,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: repository,
                productRepository: productRepository
            ),
            saleRepository: InMemorySaleRepository(),
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )

        let stream = await dependencies.observeServices()
        var iterator = stream.makeAsyncIterator()

        #expect(try await iterator.next() == expectedServices)
        #expect(await repository.observationCallCount() == 1)
    }

    @Test("Preview dependencies expose their seeded Services")
    func previewDependenciesExposeTheirSeededServices() async throws {
        let expectedServices = [try compositionService()]
        let dependencies = AppDependencies.preview(services: expectedServices)

        let stream = await dependencies.observeServices()
        var iterator = stream.makeAsyncIterator()

        #expect(try await iterator.next() == expectedServices)
        #expect(try await iterator.next() == nil)
    }

    @Test("Application and preview dependencies expose their seeded Sales")
    func dependenciesExposeSeededSales() async throws {
        let expectedSales = [try compositionSale()]
        let repository = CompositionSaleRepositoryFake(sales: expectedSales)
        let clientRepository = CompositionClientRepositoryFake(clients: [])
        let productRepository = CompositionProductRepositoryFake(products: [])
        let serviceRepository = CompositionServiceRepositoryFake(services: [])
        let dependencies = AppDependencies(
            clientRepository: clientRepository,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: clientRepository),
            productRepository: productRepository,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: productRepository),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: productRepository),
            serviceRepository: serviceRepository,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: serviceRepository,
                productRepository: productRepository
            ),
            saleRepository: repository,
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )

        let stream = await dependencies.observeSales()
        var iterator = stream.makeAsyncIterator()
        #expect(try await iterator.next() == expectedSales)
        try await dependencies.saveSale(expectedSales[0])
        #expect(await repository.saveCallCount() == 1)

        let preview = AppDependencies.preview(sales: expectedSales)
        let previewStream = await preview.observeSales()
        var previewIterator = previewStream.makeAsyncIterator()
        #expect(try await previewIterator.next() == expectedSales)
    }

    @Test
    func `preview draft commands share the seeded sales repository`() async throws {
        let seeded = try compositionSale()
        let dependencies = AppDependencies.preview(sales: [seeded])
        let newID = SaleID(rawValue: UUID(uuidString: "11000000-0000-0000-0000-000000000801")!)
        let created = try await dependencies.createSaleDraft(
            id: newID,
            clientID: nil,
            createdAt: Date(timeIntervalSinceReferenceDate: 3),
            lines: seeded.lines
        )
        #expect(try await dependencies.getSaleDraft(id: seeded.id) == seeded)
        let edited = try await dependencies.updateSaleDraft(created, clientID: nil, lines: [])
        #expect(try await dependencies.getSaleDraft(id: newID) == edited)
        let stream = await dependencies.observeSales()
        var iterator = stream.makeAsyncIterator()
        #expect(try await iterator.next() == [seeded, edited])

        try await dependencies.discardSaleDraft(newID)
        try await dependencies.discardSaleDraft(newID)
        #expect(try await dependencies.getSaleDraft(id: newID) == nil)
        #expect(try await dependencies.getSaleDraft(id: seeded.id) == seeded)
    }

#if FRANALONSO_AUTH_FIXTURE
    @Test
    @MainActor
    func `local draft dependencies commit through the application container`() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.local(
            modelContainer: container,
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )
        let seed = try compositionSale()
        let created = try await dependencies.createSaleDraft(
            id: seed.id,
            clientID: nil,
            createdAt: seed.createdAt,
            lines: seed.lines
        )
        let edited = try await dependencies.updateSaleDraft(created, clientID: nil, lines: [])
        #expect(try await dependencies.getSaleDraft(id: seed.id) == edited)
        #expect(try SaleLocalDataSource().sale(id: seed.id, in: ModelContext(container)) == edited)
        try await dependencies.discardSaleDraft(seed.id)
        #expect(try await dependencies.getSaleDraft(id: seed.id) == nil)
        #expect(try SaleLocalDataSource().sale(id: seed.id, in: ModelContext(container)) == nil)
        let operations = try SaleLocalDataSource().pendingOperations(in: ModelContext(container))
        #expect(operations.count == 3)
        #expect(operations[1].predecessorOperationID == operations[0].operationID)
        #expect(operations[2].predecessorOperationID == operations[1].operationID)
    }
#endif
}

private actor CompositionClientRepositoryFake: ClientRepository {

    private(set) var lookupCount = 0

    func client(id: ClientID) async throws -> Client? {
        lookupCount += 1
        throw ClientError.persistenceUnavailable
    }

    func createClient(id: ClientID, profile: ClientProfile) async throws -> Client {
        throw ClientError.persistenceUnavailable
    }

    func updateClient(id: ClientID, profile: ClientProfile) async throws -> Client {
        throw ClientError.persistenceUnavailable
    }

    func deactivateClient(_ id: ClientID) async throws { throw ClientError.persistenceUnavailable }

    private var clients: [Client]
    private var callCount = 0

    init(clients: [Client]) {
        self.clients = clients
    }

    func observeClients() async -> AsyncThrowingStream<[Client], any Error> {
        callCount += 1

        return AsyncThrowingStream { continuation in
            continuation.yield(clients)
            continuation.finish()
        }
    }

    func saveClient(_ client: Client) async throws {
        if let index = clients.firstIndex(where: { $0.id == client.id }) {
            clients[index] = client
        } else {
            clients.append(client)
        }
    }

    func observationCallCount() -> Int { callCount }
}

private actor CompositionProductRepositoryFake: ProductRepository {
    private var products: [Product]
    private var callCount = 0

    init(products: [Product]) {
        self.products = products
    }

    func observeProducts() async -> AsyncThrowingStream<[Product], any Error> {
        callCount += 1

        return AsyncThrowingStream { continuation in
            continuation.yield(products)
            continuation.finish()
        }
    }

    func saveProduct(_ product: Product) async throws {
        if let index = products.firstIndex(where: { $0.id == product.id }) {
            products[index] = product
        } else {
            products.append(product)
        }
    }

    func observationCallCount() -> Int { callCount }
}

private actor CompositionServiceRepositoryFake: ServiceRepository {
    private var services: [Service]
    private var callCount = 0

    init(services: [Service]) {
        self.services = services
    }

    func observeServices() async -> AsyncThrowingStream<[Service], any Error> {
        callCount += 1

        return AsyncThrowingStream { continuation in
            continuation.yield(services)
            continuation.finish()
        }
    }

    func saveService(_ service: Service) async throws {
        if let index = services.firstIndex(where: { $0.id == service.id }) {
            services[index] = service
        } else {
            services.append(service)
        }
    }

    func observationCallCount() -> Int { callCount }
}

private actor CompositionSaleRepositoryFake: SaleRepository {
    func registerPayment(
        _ expected: Sale,
        id paymentID: PaymentID,
        method: PaymentMethod,
        paidAt: Date
    ) async throws -> Sale {
        throw SalePaymentError.persistenceUnavailable
    }

    func sale(id: SaleID) async throws -> Sale? { throw SaleDraftError.persistenceUnavailable }

    func createDraft(_ draft: Sale) async throws { throw SaleDraftError.persistenceUnavailable }

    func updateDraft(
        _ expected: Sale,
        clientID: ClientID?,
        lines: [SaleLine],
        globalDiscount: SaleGlobalDiscount?
    ) async throws -> Sale {
        throw SaleDraftError.persistenceUnavailable
    }

    func discardDraft(_ id: SaleID) async throws { throw SaleDraftError.persistenceUnavailable }

    private var sales: [Sale]
    private var saves = 0

    init(sales: [Sale]) {
        self.sales = sales
    }

    func observeSales() async -> AsyncThrowingStream<[Sale], any Error> {
        AsyncThrowingStream { continuation in
            continuation.yield(sales)
            continuation.finish()
        }
    }

    func saveSale(_ sale: Sale) async throws {
        saves += 1
        if let index = sales.firstIndex(where: { $0.id == sale.id }) {
            sales[index] = sale
        } else {
            sales.append(sale)
        }
    }

    func saveCallCount() -> Int { saves }
}

private func compositionProduct() -> Product {
    Product.testSnapshot(
        id: ProductID(rawValue: UUID(uuidString: "BBBBBBBB-CCCC-DDDD-EEEE-FFFFFFFFFFFF")!),
        name: "Champú"
    )
}

private func compositionService() throws -> Service {
    try makeService(
        id: UUID(uuidString: "CCCCCCCC-DDDD-EEEE-FFFF-AAAAAAAAAAAA")!,
        name: "Corte y peinado",
        discountPercentage: nil
    )
}

private func compositionSale() throws -> Sale {
    let line = try SaleLine.upcoming(
        id: SaleLineID(rawValue: UUID(uuidString: "DDDDDDDD-EEEE-FFFF-AAAA-BBBBBBBBBBBB")!),
        serviceID: ServiceID(rawValue: UUID(uuidString: "EEEEEEEE-FFFF-AAAA-BBBB-CCCCCCCCCCCC")!),
        serviceName: "Snapshot",
        quantity: 1,
        unitPrice: Money(amount: 10, currency: .eur),
        taxRate: TaxRate(percentage: 21),
        discount: nil,
        linkedProductID: nil
    )
    return try Sale.draft(
        id: SaleID(rawValue: UUID(uuidString: "FFFFFFFF-AAAA-BBBB-CCCC-DDDDDDDDDDDD")!),
        clientID: nil,
        createdAt: Date(timeIntervalSinceReferenceDate: 1),
        lines: [line]
    )
}

private actor CompositionAnalyticsDataSourceSpy: AnalyticsDataSource {
    private var collectionValues: [Bool] = []
    private var events: [AnalyticsEvent] = []

    func setCollectionEnabled(_ isEnabled: Bool) {
        collectionValues.append(isEnabled)
    }

    func log(_ event: AnalyticsEvent) {
        events.append(event)
    }

    func collectionChanges() -> [Bool] { collectionValues }

    func loggedEvents() -> [AnalyticsEvent] { events }
}

private actor CompositionCrashDataSourceSpy: CrashDataSource {
    private var collectionValues: [Bool] = []
    private var diagnostics: [CrashDiagnostic] = []

    func setCollectionEnabled(_ isEnabled: Bool) {
        collectionValues.append(isEnabled)
    }

    func record(_ diagnostic: CrashDiagnostic) {
        diagnostics.append(diagnostic)
    }

    func collectionChanges() -> [Bool] { collectionValues }

    func recordedDiagnostics() -> [CrashDiagnostic] { diagnostics }
}

extension CompositionProductRepositoryFake {

    func product(id: ProductID) async throws -> Product? { throw ProductError.persistenceUnavailable }
    func createProduct(id: ProductID, profile: ProductProfile) async throws -> Product {
        throw ProductError.persistenceUnavailable
    }
    func updateProduct(id: ProductID, profile: ProductProfile) async throws -> Product {
        throw ProductError.persistenceUnavailable
    }
    func deactivateProduct(_ id: ProductID) async throws { throw ProductError.persistenceUnavailable }
}

private extension CompositionServiceRepositoryFake {
    func service(id: ServiceID) async throws -> Service? { throw ServiceError.persistenceUnavailable }
    func createService(id: ServiceID, profile: ServiceProfile) async throws -> Service {
        throw ServiceError.persistenceUnavailable
    }
    func updateService(id: ServiceID, profile: ServiceProfile) async throws -> Service {
        throw ServiceError.persistenceUnavailable
    }
    func deactivateService(_ id: ServiceID) async throws { throw ServiceError.persistenceUnavailable }
}

@MainActor
extension AppDependenciesTests {
    @Test
    func `service picker factory selects only active seeded offerings`() async throws {
        let active = try makeService(name: "Seeded service", priceAmount: 37, discountPercentage: nil)
        let inactive = try makeService(id: UUID(), name: "Inactive", status: .inactive)
        let dependencies = AppDependencies.preview(services: [inactive, active])
        let picker = dependencies.makeServicePicker()

        await picker.load()

        #expect(picker.visibleServices == [active])
        #expect(picker.selectService(id: active.id) == active)
        #expect(picker.selectService(id: inactive.id) == nil)
    }

    @Test
    func `service picker shares catalogue commands while retaining selected terms`() async throws {
        let clients = InMemoryClientRepository()
        let products = InMemoryProductRepository()
        let services = InMemoryServiceRepository()
        let dependencies = AppDependencies(
            clientRepository: clients,
            makeClientForm: AppDependencies.readOnlyClientFormFactory(repository: clients),
            productRepository: products,
            makeProductForm: AppDependencies.readOnlyProductFormFactory(repository: products),
            makeStockAdjustment: AppDependencies.readOnlyStockAdjustmentFactory(productRepository: products),
            serviceRepository: services,
            makeServiceForm: AppDependencies.readOnlyServiceFormFactory(
                repository: services,
                productRepository: products
            ),
            saleRepository: InMemorySaleRepository(),
            analyticsDataSource: CompositionAnalyticsDataSourceSpy(),
            crashDataSource: CompositionCrashDataSourceSpy()
        )
        let picker = dependencies.makeServicePicker()
        let id = ServiceID(rawValue: UUID())
        let originalProfile = try ServiceProfile(
            name: "Original terms",
            type: .professional,
            price: Money(amount: 37, currency: .eur),
            taxRate: TaxRate(percentage: 21),
            discount: nil
        )
        _ = try await CreateServiceUseCase(repository: services)(id: id, profile: originalProfile)
        await picker.load()
        let selected = try #require(picker.selectService(id: id))
        let revisedProfile = try ServiceProfile(
            name: "Revised terms",
            type: .professional,
            price: Money(amount: 42, currency: .usd),
            taxRate: TaxRate(percentage: 10),
            discount: Discount(percentage: 0)
        )
        _ = try await UpdateServiceUseCase(repository: services)(id: id, profile: revisedProfile)
        await picker.load()
        let revised = try #require(picker.selectService(id: id))
        #expect(revised.name == "Revised terms")
        #expect(revised.price == (try Money(amount: 42, currency: .usd)))
        #expect(revised.taxRate == (try TaxRate(percentage: 10)))
        #expect(revised.discount == (try Discount(percentage: 0)))
        #expect(selected.name == "Original terms")
        #expect(selected.price == (try Money(amount: 37, currency: .eur)))
        #expect(selected.taxRate == (try TaxRate(percentage: 21)))
        #expect(selected.discount == nil)

        try await DeactivateServiceUseCase(repository: services)(id)
        await picker.load()
        #expect(picker.visibleServices.isEmpty)
        #expect(picker.selectService(id: id) == nil)
        #expect(try await services.service(id: id)?.status == .inactive)
    }
}
