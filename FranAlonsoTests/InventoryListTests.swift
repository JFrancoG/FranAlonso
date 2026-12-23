import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@Suite("Working inventory", .timeLimit(.minutes(1)))
@MainActor
struct InventoryListTests {
    @Test
    func `brand and variant match in any order without changing spelling or availability`() {
        let small = Product(id: ProductID(rawValue: UUID()), name: "Champú Brisa 250 ml", status: .inactive)
        let large = Product(id: ProductID(rawValue: UUID()), name: "Champú Brisa 500 ml", status: .active)
        let other = Product(id: ProductID(rawValue: UUID()), name: "Champú Mar 250 ml", status: .active)
        let products = [small, large, other]
        let search = SearchProductsUseCase()
        #expect(search(products, query: " 250   BRI\nchampu ") == [small])
        #expect(search(products, query: "bris champ") == [small, large])
        #expect(search(products, query: "250 champú") == [small, other])
        #expect(search(products, query: "mar 500").isEmpty)
        #expect(search(products, query: "  \n") == products)
    }

    @Test
    func `an explicit category finds only supplied members even with repeated names`() throws {
        let first = try makeService(id: UUID(), name: "Mechas")
        let second = try makeService(id: UUID(), name: "Baño de brillo", status: .inactive)
        let third = try makeService(id: UUID(), name: "Mechas")
        let fourth = try makeService(id: UUID(), name: "Color natural")
        let services = [first, second, third, fourth]
        let groups = [first.id: "Color", second.id: "Color", third.id: "Cejas", fourth.id: "Color"]
        let search = SearchServicesUseCase()
        #expect(search(services, query: " CÓL ", categories: groups) == [first, second, fourth])
        #expect(search([first, third], query: "color", categories: groups) == [first])
        #expect(search(services, query: "mechas", categories: groups) == [first, third])
        #expect(search(services, query: "color") == [fourth])
    }

    @Test
    func `only one visible adjustment or product form can own presentation`() async throws {
        let product = ProductPreviewFixtures.standard.secondaryProduct
        let model = makeList([product])
        await model.load()
        model.query = "unknown"
        model.beginAdjustment(product.id)
        #expect(model.adjustmentDestination == nil)
        model.query = ""
        model.beginAdjustment(product.id)
        let first = try #require(model.adjustmentDestination)
        #expect(first.productID == product.id)
        model.beginAdjustment(product.id)
        model.beginCreatingProduct()
        model.beginEditingProduct(product.id)
        #expect(model.formDestination == nil)
        #expect(model.adjustmentDestination == first)
        model.finishAdjustment(first.id)
        model.beginAdjustment(product.id)
        let second = try #require(model.adjustmentDestination)
        model.finishAdjustment(first.id)
        #expect(model.adjustmentDestination == second)
        model.finishAdjustment(second.id)
        model.beginEditingProduct(product.id)
        model.beginAdjustment(product.id)
        #expect(model.adjustmentDestination == nil)
        #expect(model.formDestination?.productID == product.id)
    }

    @Test
    func `linked offers preserve zero and original prices until unlinked`() async throws {
        let product = try stockTestProduct()
        let id = product.id.rawValue
        let regular = try makeService(id: UUID(), type: .product, linkedProductID: id, priceAmount: 15.50)
        let sample = try makeService(id: UUID(), type: .product, linkedProductID: id, priceAmount: 0)
        let inactive = try makeService(id: UUID(), type: .product, linkedProductID: id, status: .inactive)
        let other = try makeService(id: UUID(), type: .product, linkedProductID: UUID())
        let source = try InMemoryServiceRepository(services: [regular, sample, inactive, other, makeService()])
        let model = makeList([product])
        await model.load()
        let observe = ObserveServicesUseCase(repository: source)
        await model.loadPrices(using: observe)
        #expect(model.offers[product.id] == [regular, sample])
        #expect(model.offers.count == 2)
        try await source.saveService(makeService(id: regular.id.rawValue))
        try await source.deactivateService(sample.id)
        await model.loadPrices(using: observe)
        #expect(model.offers[product.id] == nil)
        #expect(!model.pricesFailed)
        #expect(model.visibleProducts == [product])
    }

    @Test
    func `price failure leaves inventory available and retry replaces the old stream`() async throws {
        let product = try stockTestProduct()
        let service = try makeService(type: .product, linkedProductID: product.id.rawValue)
        let first = AsyncThrowingStream<[Service], any Error>.makeStream()
        let started = AsyncStream<Void>.makeStream()
        let source = ServiceListStreamStub(first: first.stream, started: started.continuation, current: [service])
        let observe = ObserveServicesUseCase(repository: source)
        let model = makeList([product])
        await model.load()
        first.continuation.yield([service])
        first.continuation.finish(throwing: ServiceError.persistenceUnavailable)
        await model.loadPrices(using: observe)
        #expect(model.pricesFailed)
        #expect(model.offers.isEmpty)
        #expect(model.visibleProducts == [product])
        await model.loadPrices(using: observe)
        #expect(!model.pricesFailed)
        #expect(model.offers[product.id] == [service])
    }

    @Test
    func `price errors are presented only alongside inventory results`() async throws {
        let product = try stockTestProduct()
        let failure = AsyncThrowingStream<[Service], any Error>.makeStream()
        failure.continuation.finish(throwing: ServiceError.persistenceUnavailable)
        let source = ServiceListStreamStub(
            first: failure.stream,
            started: AsyncStream<Void>.makeStream().continuation,
            current: []
        )
        let products = InMemoryProductRepository()
        let model = ProductListViewModel(observeProducts: ObserveProductsUseCase(repository: products))
        await model.loadPrices(using: ObserveServicesUseCase(repository: source))
        #expect(!model.showsPriceFailure)
        await model.load()
        #expect(!model.showsPriceFailure)
        try await products.saveProduct(product)
        await model.load()
        #expect(model.showsPriceFailure)
        model.query = "unknown"
        #expect(!model.showsPriceFailure)
        model.query = ""
        #expect(model.showsPriceFailure)
        await model.loadPrices(using: ObserveServicesUseCase(repository: source))
        #expect(!model.showsPriceFailure)
    }

    @Test
    func `late price failure cannot hide a replacement snapshot`() async throws {
        let product = try stockTestProduct()
        let service = try makeService(type: .product, linkedProductID: product.id.rawValue)
        let first = AsyncThrowingStream<[Service], any Error>.makeStream()
        let started = AsyncStream<Void>.makeStream()
        let source = ServiceListStreamStub(first: first.stream, started: started.continuation, current: [service])
        let observe = ObserveServicesUseCase(repository: source)
        let model = makeList([product])
        let old = Task { await model.loadPrices(using: observe) }
        var events = started.stream.makeAsyncIterator()
        await events.next()
        await model.loadPrices(using: observe)
        first.continuation.finish(throwing: ServiceError.persistenceUnavailable)
        await old.value
        #expect(!model.pricesFailed)
        #expect(model.offers[product.id] == [service])
    }

    private func makeList(_ products: [Product]) -> ProductListViewModel {
        ProductListViewModel(
            observeProducts: ObserveProductsUseCase(repository: InMemoryProductRepository(products: products))
        )
    }
}

extension InventoryListTests {
    @Test
    func `missing source empty stream and corrupt history never imply zero and retry recovers`() async throws {
        let id = try stockTestProduct().id
        let model = ProductBalanceViewModel()
        await model.load(for: id, observe: nil)
        #expect(model.state == .failed)
        let empty = InventoryBalanceSource()
        empty.values.continuation.finish()
        await model.load(for: id, observe: ObserveProductQuantityUseCase(repository: empty))
        #expect(model.state == .failed)
        let broken = InventoryBalanceSource()
        broken.values.continuation.yield(7)
        broken.values.continuation.finish(throwing: StockError.storageFailure)
        await model.load(for: id, observe: ObserveProductQuantityUseCase(repository: broken))
        #expect(model.state == .failed)
        for units in [0, -2, 5] {
            let source = InventoryBalanceSource()
            source.values.continuation.yield(units)
            source.values.continuation.finish()
            await model.load(for: id, observe: ObserveProductQuantityUseCase(repository: source))
            #expect(model.state == .loaded(units))
        }
    }

    @Test(arguments: [true, false])
    func `disappearance or replacement ignores an old stock stream`(cancel: Bool) async throws {
        let id = try stockTestProduct().id
        let model = ProductBalanceViewModel()
        let old = InventoryBalanceSource()
        let task = Task {
            await model.load(for: id, observe: ObserveProductQuantityUseCase(repository: old))
        }
        var events = old.started.stream.makeAsyncIterator()
        try #require(await events.next() == id)
        if cancel {
            task.cancel()
        } else {
            let latest = InventoryBalanceSource()
            latest.values.continuation.yield(4)
            latest.values.continuation.finish()
            await model.load(for: id, observe: ObserveProductQuantityUseCase(repository: latest))
        }
        old.values.continuation.yield(18)
        old.values.continuation.finish(throwing: StockError.storageFailure)
        await task.value
        #expect(model.state == (cancel ? .loading : .loaded(4)))
    }

    @Test
    func `two plus four minus one survives reopening and duplicate receipt`() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "inventory.store")
        let product = try stockTestProduct()
        try await writeMovements(at: url, product: product)
        let container = try inventoryContainer(at: url)
        let dependencies = AppDependencies.preview(modelContainer: container)
        let observe = try #require(dependencies.observeProductQuantity)
        let stream = await observe(for: product.id)
        var iterator = stream.makeAsyncIterator()
        #expect(try await iterator.next() == 5)
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<StockMovementModel>()) == 3)
        await cancelStockObservation(stream)
    }

    private func inventoryContainer(at url: URL) throws -> ModelContainer {
        let schema = Schema.franAlonso
        let config = ModelConfiguration("Inventory", schema: schema, url: url, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, configurations: [config])
    }

    private func writeMovements(at url: URL, product: Product) async throws {
        let container = try inventoryContainer(at: url)
        try seedStockTestProduct(product, in: container)
        let repository = DefaultStockRepository(
            persistenceActor: StockPersistenceActor(modelContainer: container),
            observationSignal: ProductObservationSignal()
        )
        let receipt = try stockTestMovement(productID: product.id, delta: 4, ordinal: 2)
        _ = try await repository.append(stockTestMovement(productID: product.id, delta: 2, ordinal: 1))
        _ = try await repository.append(receipt)
        _ = try await repository.append(receipt)
        _ = try await repository.append(stockTestMovement(productID: product.id, delta: -1, ordinal: 3))
    }
}

private struct InventoryBalanceSource: StockRepository {
    let values = AsyncThrowingStream<Int, any Error>.makeStream()
    let started = AsyncStream<ProductID>.makeStream()

    func observeQuantity(for productID: ProductID) async -> AsyncThrowingStream<Int, any Error> {
        started.continuation.yield(productID)
        return values.stream
    }

    func append(_ movement: StockMovement) async throws -> StockMovement {
        throw StockError.storageFailure
    }

    func movement(id: StockMovementID) async throws -> StockMovement? {
        throw StockError.storageFailure
    }

    func quantity(for productID: ProductID) async throws -> Int {
        throw StockError.storageFailure
    }
}
