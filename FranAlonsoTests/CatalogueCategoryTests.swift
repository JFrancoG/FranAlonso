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
            write: { _, _, _ in throw CategoryError.unavailable },
            remove: { _, _, _ in throw CategoryError.unavailable }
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

extension CatalogueCategoryTests {
    @Test
    func renamingRefreshesTheSearchIndexAndKeepsIdentityAndMembership() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let item = ServicePreviewFixtures.standard.professionalService
        context.insert(try ServiceModel(item))
        try context.save()
        let store = CatalogueCategoryStore.localForSession()
        let editor = CategoryManagerViewModel(scope: .services, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        editor.toggle(item.id.rawValue)
        editor.save(in: context)
        let original = try #require(editor.groups.first)
        editor.beginCreating()
        editor.name = "Baños"
        editor.save(in: context)
        editor.edit(original.id)
        editor.name = " banos "
        editor.save(in: context)
        #expect(editor.issue == .duplicate)
        #expect(editor.hasChanges)
        #expect(store.serviceNames[item.id] == "Color")
        editor.name = "  Color   natural "
        editor.save(in: context)
        #expect(!editor.editing)
        #expect(store.serviceNames[item.id] == "Color natural")
        let current = try store.load(.services, in: context)
        let renamed = try #require(current.groups.first { $0.id == original.id })
        #expect(renamed.name == "Color natural")
        #expect(renamed.members == original.members)
        #expect(renamed.operationID != original.operationID)
    }

    @Test
    func aRemovedIdentityCannotReturnThroughOrdinarySave() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let source = CatalogueCategoryDataSource()
        let former = try CatalogueCategory(
            id: UUID(),
            scope: .products,
            name: "Color",
            members: [],
            operationID: UUID()
        )
        let row = try CatalogueCategoryModel(former)
        row.isTombstone = true
        context.insert(row)
        try context.save()
        let snapshot = try source.read(.products, in: context)
        #expect(snapshot.groups.isEmpty)
        #expect(throws: CategoryError.stale) {
            _ = try source.save(former, baseline: snapshot, in: context)
        }
    }
}

extension CatalogueCategoryTests {
    @Test
    func confirmedRemovalMovesAllProductsOnceAndSurvivesReopening() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let products = ProductPreviewFixtures.standard.products
        let existing = ProductPreviewFixtures.list250[4]
        for item in products + [existing] {
            context.insert(ProductModel(item))
        }
        try context.save()
        let store = CatalogueCategoryStore.localForSession()
        let editor = CategoryManagerViewModel(scope: .products, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        for item in products {
            editor.toggle(item.id.rawValue)
        }
        editor.save(in: context)
        let origin = try #require(editor.groups.first)
        editor.edit(origin.id)
        #expect(editor.removal == .needsDestination)
        editor.beginRemoval()
        #expect(!editor.removing)
        editor.discard()
        editor.beginCreating()
        editor.name = "Cuidado"
        editor.toggle(existing.id.rawValue)
        editor.save(in: context)
        let destination = try #require(editor.groups.first { $0.id != origin.id })
        editor.edit(origin.id)
        editor.name = "Sin guardar"
        editor.beginRemoval()
        #expect(!editor.removing)
        editor.name = origin.name
        editor.beginRemoval()
        editor.confirmRemoval(in: context)
        #expect(editor.groups.count == 2)
        editor.chooseDestination(origin.id)
        #expect(editor.destination == nil)
        editor.chooseDestination(destination.id)
        editor.cancelRemoval()
        editor.confirmRemoval(in: context)
        #expect(editor.groups.count == 2)
        editor.beginRemoval()
        #expect(editor.destination == nil)
        editor.chooseDestination(destination.id)
        editor.confirmRemoval(in: context)
        editor.confirmRemoval(in: context)
        #expect(editor.removedName == origin.name)
        #expect(!editor.editing)
        let check = ModelContext(container)
        let reopened = try CatalogueCategoryDataSource().read(.products, in: check)
        #expect(reopened.groups.count == 1)
        let final = try #require(reopened.groups.first)
        #expect(final.id == destination.id)
        #expect(final.members == origin.members.union(destination.members))
        #expect(final.operationID != destination.operationID)
        #expect(store.productNames.count == 3)
        #expect(store.productNames.values.allSatisfy { $0 == destination.name })
        let rows = try check.fetch(FetchDescriptor<CatalogueCategoryModel>())
        let removed = try #require(rows.first { $0.id == origin.id })
        #expect(removed.isTombstone && removed.isPending)
        #expect(removed.operationID != origin.operationID)
        #expect(removed.operationID != final.operationID)
        #expect(try removed.toDomain().members.isEmpty)
        #expect(try check.fetchCount(FetchDescriptor<StockMovementModel>()) == 0)
        #if FRANALONSO_AUTH_FIXTURE
        let image = try CounterBackupSnapshot.read(from: container, principal: "qa")
        let bytes = try JSONEncoder().encode(image)
        let decoded = try JSONDecoder().decode(CounterBackupSnapshot.self, from: bytes)
        let target = try ModelContainer.inMemory(for: .franAlonso)
        let report = try decoded.restore(into: target, principal: "qa")
        #expect(report.groups == 1)
        let recovered = try CatalogueCategoryDataSource().read(.products, in: target.mainContext)
        #expect(recovered == reopened)
        #endif
    }

    @Test
    func occupiedServicesRequireADestinationAndEmptyCategoriesCanBeRemoved() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let service = ServicePreviewFixtures.standard.professionalService
        context.insert(try ServiceModel(service))
        try context.save()
        let store = CatalogueCategoryStore.localForSession()
        let editor = CategoryManagerViewModel(scope: .services, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        editor.toggle(service.id.rawValue)
        editor.save(in: context)
        let occupied = try #require(editor.groups.first)
        editor.edit(occupied.id)
        #expect(editor.removal == .needsDestination)
        editor.beginRemoval()
        #expect(!editor.removing)
        editor.discard()
        editor.beginCreating()
        editor.name = "Vacía"
        editor.save(in: context)
        let empty = try #require(editor.groups.first { $0.id != occupied.id })
        editor.edit(occupied.id)
        #expect(editor.removal == .transfer)
        editor.beginRemoval()
        #expect(editor.destination == nil)
        editor.confirmRemoval(in: context)
        #expect(editor.groups.count == 2)
        editor.cancelRemoval()
        editor.discard()
        editor.edit(empty.id)
        editor.beginRemoval()
        #expect(editor.removing)
        editor.confirmRemoval(in: context)
        #expect(editor.groups == [occupied])
        #expect(store.serviceNames[service.id] == occupied.name)
        editor.beginCreating()
        editor.name = empty.name
        editor.save(in: context)
        #expect(editor.groups.count == 2)
        #expect(!editor.groups.contains { $0.id == empty.id })
        let target = try #require(editor.groups.first { $0.id != occupied.id })
        let snapshot = try store.load(.services, in: context)
        let changes = try CategoryRemoval(source: occupied, destination: target).changes(in: snapshot)
        #expect(changes.first?.members == occupied.members)
        #expect(changes.last?.isTombstone == true)
    }

    @Test
    func staleRemovalKeepsBothGroupsAndDoesNotSaveCallerChanges() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let store = CatalogueCategoryStore.localForSession()
        let editor = CategoryManagerViewModel(scope: .products, store: store)
        let product = ProductPreviewFixtures.standard.primaryProduct
        context.insert(ProductModel(product))
        try context.save()
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "A"
        editor.toggle(product.id.rawValue)
        editor.save(in: context)
        editor.beginCreating()
        editor.name = "B"
        editor.save(in: context)
        let origin = try #require(editor.groups.first)
        let other = try #require(editor.groups.last)
        editor.edit(origin.id)
        editor.beginRemoval()
        editor.chooseDestination(other.id)
        let second = CategoryManagerViewModel(scope: .products, store: store)
        second.load(in: context)
        second.edit(other.id)
        second.name = "C"
        second.save(in: context)
        context.insert(ProductModel(ProductPreviewFixtures.standard.secondaryProduct))
        editor.confirmRemoval(in: context)
        #expect(editor.issue == .stale)
        #expect(editor.destination == other)
        #expect(context.hasChanges)
        let result = try store.load(.products, in: context)
        #expect(result.items.count == 1)
        #expect(result.groups.contains(origin))
        #expect(result.groups.contains { $0.name == "C" && $0.members.isEmpty })
        #expect(store.productNames[product.id] == origin.name)
    }
}

extension CatalogueCategoryTests {
    @Test
    func removalRejectsOtherScopesMissingProductsAndMissingDestinations() throws {
        let product = ProductPreviewFixtures.standard.primaryProduct
        let item = CategoryItem(id: product.id.rawValue, name: product.name, inactive: false)
        let origin = try CatalogueCategory(
            id: UUID(),
            scope: .products,
            name: "Color",
            members: [item.id],
            operationID: UUID()
        )
        let other = try CatalogueCategory(
            id: UUID(),
            scope: .services,
            name: "Servicios",
            members: [item.id],
            operationID: UUID()
        )
        let target = try CatalogueCategory(
            id: UUID(),
            scope: .products,
            name: "Nuevo",
            members: [],
            operationID: UUID()
        )
        let snapshot = CategorySnapshot(groups: [origin, other, target], items: [item])
        for request in [
            CategoryRemoval(source: origin, destination: nil),
            CategoryRemoval(source: origin, destination: origin),
            CategoryRemoval(source: origin, destination: other),
            CategoryRemoval(source: other, destination: nil),
            CategoryRemoval(source: other, destination: target),
            CategoryRemoval(source: target, destination: origin)
        ] {
            #expect(throws: CategoryError.stale) {
                _ = try request.changes(in: snapshot)
            }
        }
        let request = CategoryRemoval(source: origin, destination: target)
        #expect(throws: CategoryError.stale) {
            _ = try request.changes(in: CategorySnapshot(groups: snapshot.groups, items: []))
        }
    }

    @Test
    func earlierArchivesDecodeAndAmbiguousRemovalsFailClosed() throws {
        let id = UUID()
        let previous = """
        {"id":"\(id)","scope":"products","canonicalName":"Color","members":[],"operationID":"\(UUID())"}
        """
        let decoder = JSONDecoder()
        let group = try decoder.decode(CatalogueCategory.self, from: Data(previous.utf8))
        #expect(group.id == id)
        #expect(!group.isTombstone)
        let removed = previous.replacingOccurrences(of: "canonicalName", with: "removedName")
        let ambiguous = previous.replacingOccurrences(of: "{", with: #"{"removedName":"Color","#)
        let occupied = removed.replacingOccurrences(of: "[]", with: "[\"\(id)\"]")
        for value in [ambiguous, occupied] {
            #expect(throws: CategoryError.unavailable) {
                _ = try decoder.decode(CatalogueCategory.self, from: Data(value.utf8))
            }
        }
    }

    #if FRANALONSO_AUTH_FIXTURE
    @Test
    func removingTheLastGroupKeepsTheStoreOccupiedAcrossBackup() throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let store = CatalogueCategoryStore.localForSession()
        let editor = CategoryManagerViewModel(scope: .products, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        editor.save(in: context)
        let group = try #require(editor.groups.first)
        editor.edit(group.id)
        editor.beginRemoval()
        editor.confirmRemoval(in: context)
        #expect(editor.groups.isEmpty)
        let image = try CounterBackupSnapshot.read(from: container, principal: "qa")
        let tombstone = try #require(image.groups.first)
        #expect(tombstone.isTombstone)
        #expect(try image.report().groups == 0)
        let snapshot = try store.load(.products, in: context)
        #expect(throws: CategoryError.stale) {
            _ = try store.save(tombstone, baseline: snapshot, in: context)
        }
        let target = try ModelContainer.inMemory(for: .franAlonso)
        _ = try image.restore(into: target, principal: "qa")
        #expect(throws: CounterBackupFailure.invalid) {
            _ = try image.restore(into: target, principal: "qa")
        }
    }
    #endif

    @Test
    func cancelledRemovalLeavesTheOriginalVisible() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let store = CatalogueCategoryStore.localForSession()
        let editor = CategoryManagerViewModel(scope: .products, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        editor.save(in: context)
        let group = try #require(editor.groups.first)
        editor.edit(group.id)
        editor.beginRemoval()
        let operation = Task { @MainActor in
            editor.confirmRemoval(in: context)
        }
        operation.cancel()
        await operation.value
        #expect(editor.issue == .unavailable)
        #expect(editor.removing)
        let snapshot = try store.load(.products, in: context)
        #expect(snapshot.groups == [group])
    }
}

extension CatalogueCategoryTests {
    @Test
    func serviceTransferRefreshesBothSearchesAndSurvivesReopening() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let product = ProductPreviewFixtures.standard.primaryProduct
        let first = try makeService(id: product.id.rawValue, name: "Mechas")
        let linked = try makeService(
            id: UUID(),
            name: "Champú",
            type: .product,
            linkedProductID: product.id.rawValue,
            priceAmount: 15.50
        )
        let inactive = try makeService(id: UUID(), name: "Matiz", status: .inactive)
        let existing = try makeService(id: UUID(), name: "Peinado")
        let services = [first, linked, inactive, existing]
        context.insert(ProductModel(product))
        for service in services {
            context.insert(try ServiceModel(service))
        }
        try context.save()
        let store = CatalogueCategoryStore.localForSession()
        let products = CategoryManagerViewModel(scope: .products, store: store)
        products.load(in: context)
        products.beginCreating()
        products.name = "Color"
        products.toggle(product.id.rawValue)
        products.save(in: context)
        let productGroup = try #require(products.groups.first)
        let editor = CategoryManagerViewModel(scope: .services, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        for service in [first, linked, inactive] {
            editor.toggle(service.id.rawValue)
        }
        editor.save(in: context)
        let source = try #require(editor.groups.first)
        editor.edit(source.id)
        #expect(editor.removal == .needsDestination)
        editor.discard()
        editor.beginCreating()
        editor.name = "Tratamientos"
        editor.toggle(existing.id.rawValue)
        editor.save(in: context)
        let target = try #require(editor.groups.first { $0.id != source.id })
        let observe = ObserveServicesUseCase(repository: InMemoryServiceRepository(services: services))
        let list = ServiceListViewModel(observeServices: observe, categories: store)
        let picker = ServicePickerViewModel(observeServices: observe, categories: store)
        await list.load()
        await picker.load()
        list.query = "Color"
        picker.query = "tratamientos"
        #expect(list.visibleServices.count == 3)
        #expect(picker.visibleServices == [existing])

        editor.edit(source.id)
        editor.query = "Mechas"
        editor.beginRemoval()
        #expect(editor.destinations == [target])
        #expect(editor.inactiveCount == 1)
        #expect(editor.visibleItems.count == 1)
        editor.chooseDestination(productGroup.id)
        #expect(editor.destination == nil)
        editor.chooseDestination(target.id)
        editor.cancelRemoval()
        #expect(editor.query == "Mechas")
        #expect(editor.destination == nil)
        #expect(list.visibleServices.count == 3)
        #expect(picker.visibleServices == [existing])
        editor.beginRemoval()
        editor.chooseDestination(target.id)
        editor.resetDestination()
        editor.confirmRemoval(in: context)
        #expect(editor.removing)
        editor.chooseDestination(target.id)
        editor.confirmRemoval(in: context)
        editor.confirmRemoval(in: context)
        #expect(editor.removedName == source.name)
        #expect(editor.completedRemoval?.destination == target)
        #expect(editor.completedRemoval?.source.members.count == 3)
        #expect(list.visibleServices.isEmpty)
        #expect(Set(picker.visibleServices.map(\.id)) == [first.id, linked.id, existing.id])
        #expect(picker.selectService(id: inactive.id) == nil)
        list.query = "Tratamientos"
        #expect(Set(list.visibleServices.map(\.id)) == Set(services.map(\.id)))
        #expect(store.productNames[product.id] == "Color")
        #expect(store.serviceNames.count == 4)

        let check = ModelContext(container)
        let reopened = try CatalogueCategoryDataSource().read(.services, in: check)
        #expect(reopened.groups.count == 2)
        #expect(reopened.groups.contains(productGroup))
        let moved = try #require(reopened.groups.first { $0.id == target.id })
        #expect(moved.members == source.members.union(target.members))
        #expect(moved.operationID != target.operationID)
        let rows = try check.fetch(FetchDescriptor<CatalogueCategoryModel>())
        let retired = try #require(rows.first { $0.id == source.id })
        #expect(retired.isTombstone && retired.isPending)
        #expect(try retired.toDomain().members.isEmpty)
        #expect(retired.operationID != source.operationID)
        #expect(retired.operationID != moved.operationID)
        for service in services {
            #expect(try ServiceLocalDataSource().service(id: service.id, in: check) == service)
        }
        #expect(try check.fetchCount(FetchDescriptor<StockMovementModel>()) == 0)
        #expect(try check.fetchCount(FetchDescriptor<ServicePendingUpsertModel>()) == 0)
        #if FRANALONSO_AUTH_FIXTURE
        let image = try CounterBackupSnapshot.read(from: container, principal: "qa")
        let bytes = try JSONEncoder().encode(image)
        let decoded = try JSONDecoder().decode(CounterBackupSnapshot.self, from: bytes)
        let restored = try ModelContainer.inMemory(for: .franAlonso)
        let report = try decoded.restore(into: restored, principal: "qa")
        #expect(report.groups == 2)
        let recovered = try CatalogueCategoryDataSource().read(.services, in: restored.mainContext)
        #expect(recovered == reopened)
        #endif
    }

    @Test(arguments: [false, true])
    func rejectedServiceTransfersKeepTheReviewAndIndex(stale: Bool) throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let context = container.mainContext
        let service = ServicePreviewFixtures.standard.professionalService
        context.insert(try ServiceModel(service))
        try context.save()
        let data = CatalogueCategoryDataSource()
        let store = CatalogueCategoryStore(
            read: data.read,
            write: data.save,
            remove: { request, baseline, caller in
                guard stale else { throw CategoryError.unavailable }
                return try data.remove(request, baseline: baseline, in: caller)
            }
        )
        let editor = CategoryManagerViewModel(scope: .services, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        editor.toggle(service.id.rawValue)
        editor.save(in: context)
        editor.beginCreating()
        editor.name = "Corte"
        editor.save(in: context)
        let source = try #require(editor.groups.first)
        let target = try #require(editor.groups.last)
        editor.edit(source.id)
        editor.beginRemoval()
        editor.chooseDestination(target.id)
        if stale {
            let other = CategoryManagerViewModel(scope: .services, store: .localForSession())
            other.load(in: context)
            other.edit(target.id)
            other.name = "Nuevo"
            other.save(in: context)
            try #require(other.issue == nil)
        }
        editor.confirmRemoval(in: context)
        #expect(editor.issue == (stale ? CategoryError.stale : .unavailable))
        #expect(editor.feedbackID != nil)
        #expect(editor.removing)
        #expect(editor.destination == target)
        #expect(editor.completedRemoval == nil)
        #expect(store.serviceNames[service.id] == source.name)
        let current = try data.read(.services, in: ModelContext(container))
        #expect(current.groups.contains(source))
        let savedTarget = try #require(current.groups.first { $0.id == target.id })
        #expect(savedTarget.members.isEmpty)
        #expect(savedTarget.name == (stale ? "Nuevo" : "Corte"))
        let feedback = try #require(editor.feedbackID)
        editor.confirmRemoval(in: context)
        if stale {
            #expect(editor.feedbackID == feedback)
            #expect(editor.requiresReload)
            editor.resetDestination()
            #expect(editor.destination == target)
            editor.discard()
            editor.load(in: context)
            #expect(editor.groups.contains(savedTarget))
            #expect(!editor.removing)
            #expect(editor.destination == nil)
        } else {
            #expect(!editor.requiresReload)
            #expect(editor.feedbackID != feedback)
            #expect(editor.destination == target)
        }
    }
}
