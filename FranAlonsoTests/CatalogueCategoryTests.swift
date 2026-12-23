import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@MainActor
@Suite("Local catalogue classification")
struct CatalogueCategoryTests {
    @Test
    func serviceGroupsRemainIndependentOfPricesStockAndAvailability() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let first = try makeService(id: UUID(), name: "Mechas")
        let second = try makeService(id: UUID(), name: "Baño de brillo")
        let inactive = try makeService(id: UUID(), name: "Mechas", status: .inactive)
        let other = try makeService(id: UUID(), name: "Cejas")
        let services = [first, second, inactive, other]
        for service in services {
            context.insert(try ServiceModel(service))
        }
        let product = Product(id: ProductID(rawValue: first.id.rawValue), name: "Brisa 250", status: .active)
        context.insert(ProductModel(product))
        try context.save()
        let store = AppShellViewModel(profile: .counter).categories
        let model = CategoryManagerViewModel(scope: .services, store: store)
        model.load(in: context)
        model.beginCreating()
        model.name = "  Color  "
        model.toggle(first.id.rawValue)
        model.query = "brillo"
        #expect(model.visibleItems.map(\.id) == [second.id.rawValue])
        model.toggle(second.id.rawValue)
        model.query = ""
        model.toggle(inactive.id.rawValue)
        model.save(in: context)
        let group = try #require(model.groups.first)
        #expect(group.name == "Color")
        #expect(group.members.count == 3)
        #expect(store.productNames.isEmpty)

        let reloaded = AppShellViewModel(profile: .counter)
        reloaded.loadCategories(in: context)
        let observe = ObserveServicesUseCase(repository: InMemoryServiceRepository(services: services))
        let list = ServiceListViewModel(observeServices: observe, categories: reloaded.categories)
        let picker = ServicePickerViewModel(observeServices: observe, categories: reloaded.categories)
        await list.load()
        await picker.load()
        list.query = "cólor"
        picker.query = "COLOR"
        #expect(Set(list.visibleServices.map(\.id)) == [first.id, second.id, inactive.id])
        #expect(Set(picker.visibleServices.map(\.id)) == [first.id, second.id])
        #expect(picker.selectService(id: inactive.id) == nil)
        #expect(picker.selectService(id: first.id) == first)
        picker.filter = .product
        #expect(picker.visibleServices.isEmpty)
        let products = CategoryManagerViewModel(scope: .products, store: store)
        products.load(in: context)
        products.beginCreating()
        products.name = "Color"
        products.toggle(product.id.rawValue)
        products.save(in: context)
        #expect(SearchProductsUseCase()([product], query: "color 250", categories: store.productNames) == [product])
        #expect(store.serviceNames.count == 3)
        #expect(try context.fetchCount(FetchDescriptor<StockMovementModel>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<ServicePendingUpsertModel>()) == 0)
    }

    @Test
    func rejectsDuplicatesAndUnconfirmedMovesAndPreservesCancelledEdits() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let item = ProductPreviewFixtures.standard.primaryProduct
        context.insert(ProductModel(item))
        try context.save()
        let store = AppShellViewModel(profile: .counter).categories
        let model = CategoryManagerViewModel(scope: .products, store: store)
        model.load(in: context)
        model.beginCreating()
        model.name = "   "
        model.save(in: context)
        #expect(model.issue == .invalidName)
        model.name = "  Pelo   teñido "
        model.toggle(item.id.rawValue)
        model.save(in: context)
        let group = try #require(model.groups.first)
        #expect(group.name == "Pelo teñido")
        model.beginCreating()
        model.name = "PELO TENIDO"
        model.toggle(item.id.rawValue)
        #expect(model.selected.isEmpty)
        model.save(in: context)
        #expect(model.issue == .duplicate)
        model.name = "Lavado"
        model.save(in: context)
        #expect(model.groups.count == 2)
        model.edit(group.id)
        model.toggle(item.id.rawValue)
        model.cancelEditing()
        #expect(model.confirmDiscard)
        model.discard()
        #expect(store.productNames[item.id] == group.name)
        model.edit(group.id)
        model.toggle(item.id.rawValue)
        model.save(in: context)
        #expect(store.productNames[item.id] == nil)
        model.edit(try #require(model.groups.first { $0.name == "Lavado" }).id)
        model.toggle(item.id.rawValue)
        model.save(in: context)
        #expect(store.productNames[item.id] == "Lavado")
    }

    @Test
    func aFailedIndexAllowsNameSearchAndRecoversEveryListWithoutClearingQueries() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let product = ProductPreviewFixtures.standard.primaryProduct
        let service = ServicePreviewFixtures.standard.professionalService
        let group = try CatalogueCategory(
            id: UUID(),
            scope: .services,
            name: "ColorQA",
            members: [service.id.rawValue],
            operationID: UUID()
        )
        let row = try CatalogueCategoryModel(group)
        let original = row.members
        row.members = Data([255])
        context.insert(row)
        try context.save()
        let store = CatalogueCategoryStore.localForSession()
        let shell = AppShellViewModel(profile: .counter, categories: store)
        shell.loadCategories(in: context)
        let products = ProductListViewModel(
            observeProducts: ObserveProductsUseCase(repository: InMemoryProductRepository(products: [product])),
            categories: store
        )
        let observe = ObserveServicesUseCase(repository: InMemoryServiceRepository(services: [service]))
        let services = ServiceListViewModel(observeServices: observe, categories: store)
        let picker = ServicePickerViewModel(observeServices: observe, categories: store)
        await products.load()
        await services.load()
        await picker.load()
        products.query = "ColorQA"
        services.query = "ColorQA"
        picker.query = "ColorQA"
        #expect(!products.hasNoSearchResults)
        #expect(!services.hasNoSearchResults)
        #expect(!picker.hasNoSearchResults)
        #expect(products.retryCategorySearch != nil)
        #expect(services.retryCategorySearch != nil)
        let retry = try #require(picker.retryCategorySearch)
        #expect(!retry(context))
        services.query = service.name
        #expect(services.visibleServices == [service])
        services.query = "ColorQA"
        row.members = original
        try context.save()
        #expect(retry(context))
        #expect(picker.retryCategorySearch == nil)
        #expect(products.hasNoSearchResults)
        #expect(services.visibleServices == [service])
        #expect(picker.visibleServices == [service])
    }

    @Test
    func decodingCannotBypassNameValidation() throws {
        let group = try CatalogueCategory(
            id: UUID(),
            scope: .products,
            name: "Lavado",
            members: [],
            operationID: UUID()
        )
        let data = try JSONEncoder().encode(group)
        let decoder = JSONDecoder()
        #expect(try decoder.decode(CatalogueCategory.self, from: data) == group)
        let damaged = String(decoding: data, as: UTF8.self).replacingOccurrences(of: "Lavado", with: "   ")
        #expect(throws: CategoryError.invalidName) {
            _ = try decoder.decode(CatalogueCategory.self, from: Data(damaged.utf8))
        }
    }

    @Test
    func aCategorySheetExcludesCompetingEditsAndFailedWritesKeepTheDraft() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let item = ProductPreviewFixtures.standard.primaryProduct
        let group = try CatalogueCategory(
            id: UUID(),
            scope: .products,
            name: "Lavado",
            members: [item.id.rawValue],
            operationID: UUID()
        )
        let snapshot = CategorySnapshot(
            groups: [group],
            items: [CategoryItem(id: item.id.rawValue, name: item.name, inactive: false)]
        )
        let store = CatalogueCategoryStore(
            read: { _, _ in snapshot },
            write: { _, _, _ in throw CategoryError.unavailable }
        )
        let model = CategoryManagerViewModel(scope: .products, store: store)
        model.load(in: container.mainContext)
        let list = ProductListViewModel(
            observeProducts: ObserveProductsUseCase(repository: InMemoryProductRepository(products: [item])),
            categories: store
        )
        await list.load()
        list.query = "lavado"
        #expect(list.visibleProducts == [item])
        list.manageCategories()
        list.beginAdjustment(item.id)
        list.beginCreatingProduct()
        #expect(list.adjustmentDestination == nil)
        #expect(list.formDestination == nil)
        model.edit(group.id)
        model.toggle(item.id.rawValue)
        model.save(in: container.mainContext)
        #expect(model.issue == .unavailable)
        #expect(model.hasChanges)
        #expect(store.productNames[item.id] == group.name)
        list.finishCategories()
        list.beginAdjustment(item.id)
        list.manageCategories()
        #expect(!list.showingCategories)
    }

    @Test
    func staleEditorsCannotOverwriteMembershipOrCommitUnrelatedChanges() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = ModelContext(container)
        let item = ProductPreviewFixtures.standard.primaryProduct
        context.insert(ProductModel(item))
        try context.save()
        let store = AppShellViewModel(profile: .counter).categories
        let first = CategoryManagerViewModel(scope: .products, store: store)
        let late = CategoryManagerViewModel(scope: .products, store: store)
        for editor in [first, late] {
            editor.load(in: context)
            editor.beginCreating()
            editor.toggle(item.id.rawValue)
        }
        first.name = "Original"
        late.name = "Late"
        context.insert(ProductModel(ProductPreviewFixtures.standard.secondaryProduct))
        first.save(in: context)
        #expect(context.hasChanges)
        late.save(in: context)
        #expect(late.issue == .stale)
        #expect(late.name == "Late")
        let check = ModelContext(container)
        #expect(try check.fetchCount(FetchDescriptor<ProductModel>()) == 1)
        let persisted = try check.fetch(FetchDescriptor<CatalogueCategoryModel>())
        #expect(persisted.map(\.name) == ["Original"])
        let row = try #require(persisted.first)
        row.members = Data([255])
        try check.save()
        first.load(in: context)
        #expect(first.issue == .unavailable)
        #expect(store.productNames.isEmpty)
    }
}
