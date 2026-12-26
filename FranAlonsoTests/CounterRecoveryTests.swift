import CryptoKit
import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
@Suite("Counter recovery across disk checkpoints", .timeLimit(.minutes(1)))
struct CounterRecoveryTests {
    private typealias Remote = InMemoryBillingDocumentPDFStorageRepository.RemoteStore

    @Test(arguments: [
        InMemoryBillingDocumentPDFStorageRepository.Failure.responseLost,
        .unavailable
    ])
    func restoreTwoPaidSalesAndResumeOnlyThePendingUpload(
        _ interruption: InMemoryBillingDocumentPDFStorageRepository.Failure
    ) async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: root)
        }
        let source = CounterRecoveryStore(directory: root.appending(path: "source"))
        let product = try stockTestProduct()
        let cut = try makeService(name: "Corte", priceAmount: 24.20, discountPercentage: nil)
        let shampoo = try makeService(
            id: viewModelUUID(2050),
            name: "Brisa 250 ml",
            type: .product,
            linkedProductID: product.id.rawValue,
            priceAmount: 15.50,
            discountPercentage: nil
        )
        let remote = Remote()
        let ticket = try RecoveryCheckout.make(kind: .ticket, cut: cut, shampoo: shampoo)
        let invoice = try RecoveryCheckout.make(kind: .invoice, cut: cut, shampoo: shampoo)
        try await inventory(product, services: [cut, shampoo], store: source)
        let first = try await checkout(ticket, product: product, store: source, remote: remote)
        let second = try await checkout(
            invoice,
            product: product,
            store: source,
            remote: remote,
            interruption: interruption
        )
        #expect(first.isFinal)
        #expect(!second.isFinal)
        #expect(first.document?.number.series == .ticket)
        #expect(second.document?.number.series == .invoice)
        #expect(first.pdf != second.pdf)
        let protection = ProtectedCounterBackup(
            key: SymmetricKey(size: .bits256),
            principal: "principal-A",
            checkpoint: viewModelUUID(2112)
        )
        let archive = try await source.protect(using: protection)
        let copy = CounterRecoveryStore(directory: root.appending(path: "restored"))
        try await copy.restore(archive, using: protection, binding: "principal-A")
        await #expect(throws: LocalPrincipalAuthorizationError.differentPrincipal) {
            try await copy.open(principal: "foreign") { _ in
                Issue.record("Unexpected access")
            }
        }
        try await verify(copy, ticket: first, invoice: second)
        let recovered = try await copy.open { container in
            let engine = invoice.engine(for: container, remote: remote)
            let final = try await engine(second.id)
            #expect(final.document == second.document)
            #expect(final.pdf == second.pdf)
            #expect(final.isFinal)
            #expect(final.failure == nil)
            #expect(final.uploadAttempts == 2)
            return final
        }
        try await copy.open { container in
            let ticketEngine = ticket.engine(for: container, remote: remote)
            let invoiceEngine = invoice.engine(for: container, remote: remote)
            let ticketReplay = try await ticketEngine(first.id)
            let invoiceReplay = try await invoiceEngine(second.id)
            #expect(ticketReplay == first)
            #expect(invoiceReplay == recovered)
        }
        try await verify(copy, ticket: first, invoice: recovered)
        try await verify(source, ticket: first, invoice: second)
#if FRANALONSO_AUTH_FIXTURE
        let logical = try await source.open { container in
            try CounterBackupSnapshot.read(from: container, principal: first.principalID)
        }
        let destination = try ModelContainer.inMemory(for: .franAlonso)
        let service = CounterBackupService(
            principal: first.principalID,
            authorized: { true },
            read: { logical },
            makeDestination: { destination }
        )
        let point = try await service.capture()
        let report = try await point.restore()
        #expect(report.billing.payments == 2 && report.billing.voided == 0)
        #expect(report.billing.withoutRequest == 0 && report.billing.withRequest == 0)
        #expect(report.billing.documents == 2)
        #expect(report.billing.pending == 1 && report.billing.unconfirmedUploads == 1)
        #expect(report.billing.numbering == 0 && report.billing.rendering == 0)
        #expect(report.movements == 5)
        #expect(report.groups == 2)
        #expect(report.stock.first?.units == 2)
        let restored = try CounterBackupSnapshot.read(from: destination, principal: first.principalID)
        #expect(restored == logical)
        let exported = CounterTransferViewModel(action: point.export)
        let copyFolder = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        let keyFolder = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer {
            try? FileManager.default.removeItem(at: copyFolder)
            try? FileManager.default.removeItem(at: keyFolder)
        }
        for directory in [copyFolder, keyFolder] {
            exported.choose()
            exported.selected(.success([directory]))
            await exported.perform()
        }
        try #require(exported.step == .saved)
        let fresh = try ModelContainer.inMemory(for: .franAlonso)
        let receiver = CounterBackupService(
            principal: first.principalID,
            authorized: { true },
            read: { throw CounterBackupFailure.invalid },
            makeDestination: { fresh }
        )
        let imported = CounterTransferViewModel(action: receiver.importCopy)
        for directory in [copyFolder, keyFolder] {
            let entries = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            let url = try #require(entries.first)
            imported.choose()
            imported.selected(.success([url]))
            await imported.perform()
        }
        #expect(imported.review?.report == report)
        #expect(imported.review?.date == point.date)
        let fromFiles = try CounterBackupSnapshot.read(from: fresh, principal: first.principalID)
        #expect(fromFiles == logical)

        let rehearsal = try ModelContainer.inMemory(for: .franAlonso)
        let writer = CounterBackupService(
            principal: first.principalID,
            authorized: { true },
            read: { logical },
            makeDestination: { rehearsal }
        )
        let schedule = CounterBackupSchedule(service: writer, copies: copyFolder, keys: keyFolder)
        let automatic = try await schedule.check()
        #expect(automatic.billing == report.billing)
        let reopened = try CounterBackupSnapshot.read(from: rehearsal, principal: first.principalID)
        #expect(reopened == logical)
        let next = try await schedule.check()
        #expect(next == automatic)
        let isolated = try ModelContainer.inMemory(for: .franAlonso)
        let verifier = CounterBackupService(
            principal: first.principalID,
            authorized: { true },
            read: { throw CounterBackupFailure.invalid },
            makeDestination: { isolated }
        )
        let review = CounterTransferViewModel(action: verifier.importCopy)
        for directory in [copyFolder, keyFolder] {
            let entries = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            try #require(entries.count == 2)
            let file = try #require(entries.first { $0.lastPathComponent.hasPrefix(automatic.reference) })
            review.choose()
            review.selected(.success([file]))
            await review.perform()
        }
        #expect(review.review?.date == automatic.date)
        #expect(review.review?.reference == automatic.reference)
        #expect(review.review?.report == report)
        let checked = try CounterBackupSnapshot.read(from: isolated, principal: first.principalID)
        #expect(checked == logical)
        try await verifyKeyLookup(
            service: service,
            folders: (copyFolder, keyFolder),
            receipt: automatic,
            expected: logical
        )
#endif
        #expect(await remote.documentCount == 2)
        for delivery in [first, recovered] {
            let id = delivery.request.documentID
            let bytes = await remote.pdf(documentID: id, principalID: delivery.principalID)
            #expect(bytes == delivery.pdf)
        }
        #expect(await ticket.authority.requests == [first.request])
        #expect(await invoice.authority.requests == [second.request, second.request])
        #expect(await ticket.renderer.calls == 1)
        #expect(await invoice.renderer.calls == 1)
    }

#if FRANALONSO_AUTH_FIXTURE
    @Test
    func automaticReceiptsDistinguishPaymentFromDocumentProgress() async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let copies = root.appending(component: "copies")
        let keys = root.appending(component: "keys")
        for directory in [copies, keys] {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        }
        let source = try ModelContainer.inMemory(for: .franAlonso)
        let context = ModelContext(source)
        let order = try practiceTicket()
        let sales = SaleLocalDataSource()
        try sales.upsert(order.unpaid, in: context)
        var attempts = 0
        let writer = CounterBackupService(
            principal: "principal-A",
            authorized: { true },
            read: { try CounterBackupSnapshot.read(from: source, principal: "principal-A") },
            makeDestination: {
                attempts += 1
                guard attempts != 3 else { throw CounterBackupFailure.invalid }
                return try .inMemory(for: .franAlonso)
            }
        )
        let auto = CounterAutomaticBackupViewModel(make: writer.automaticCheck)
        auto.start()
        for folder in [copies, keys] {
            auto.choose()
            auto.selected(.success([folder]))
        }
        await auto.check()
        #expect(auto.receipt?.billing?.isEmpty == true)
        let paid = try order.pay(using: sales, in: context)
        await auto.check()
        let payment = try #require(auto.receipt)
        #expect(payment.billing?.payments == 1)
        #expect(payment.billing?.withoutRequest == 1)
        #expect(payment.billing?.withRequest == 0)
        #expect(payment.billing?.pending == 0)
        let engine = order.engine(for: source, remote: Remote())
        let request = try order.request(for: paid)
        _ = try await engine.prepare(request)
        await auto.check()
        #expect(auto.pauseReason == .reconstruction && auto.receipt == payment)
        auto.retry()
        await auto.check()
        let prepared = try #require(auto.receipt?.billing)
        #expect(prepared.withoutRequest == 0 && prepared.withRequest == 1)
        #expect(prepared.pending == 1 && prepared.numbering == 1)
        #expect(prepared.documents == 0 && prepared.rendering == 0 && prepared.unconfirmedUploads == 0)
        _ = try await engine.reserveNumber(id: request.id)
        await auto.check()
        let numbered = try #require(auto.receipt?.billing)
        #expect(numbered.numbering == 0 && numbered.rendering == 1 && numbered.pending == 1)
        #expect(numbered.withRequest == 1 && numbered.documents == 0)
        let completed = try await engine(request.id)
        try #require(completed.isFinal)
        await auto.check()
        let finished = try #require(auto.receipt)
        #expect(finished.billing?.documents == 1 && finished.billing?.withRequest == 1)
        #expect(finished.billing?.pending == 0 && finished.billing?.unconfirmedUploads == 0)
        await auto.check()
        #expect(auto.receipt == finished)
        auto.stop()
        #expect(auto.receipt == nil)
    }

    @Test
    func billingCountsVoidsAndLinksOnlyTheRequestedSale() throws {
        let order = try practiceTicket()
        var requested = order.unpaid
        try requested.registerPayment(id: order.paymentID, method: order.method, paidAt: order.paidAt)
        let request = try order.request(for: requested)
        let delivery = try BillingDocumentDelivery(request: request, principalID: "principal-A")
        let unrequested = try saleStockFixture(saleOrdinal: 2, paymentID: PaymentID(rawValue: viewModelUUID(2160)))
        let voided = try saleReversalVoidedFixture(saleReversalClosedFixture())
        let image = CounterBackupSnapshot(
            products: [],
            services: [],
            groups: [],
            movements: [],
            sales: [voided, requested, unrequested],
            deliveries: [delivery],
            productQueue: [],
            serviceQueue: [],
            saleQueue: []
        )
        let billing = try image.report().billing
        #expect(billing.payments == 3 && billing.voided == 1)
        #expect(billing.withRequest == 1 && billing.withoutRequest == 1)
        #expect(billing.pending == 1 && billing.numbering == 1)
        #expect(!billing.isEmpty)
    }

    private func practiceTicket() throws -> RecoveryCheckout {
        let cut = try makeService(name: "Corte", priceAmount: 24.20, discountPercentage: nil)
        let wash = try makeService(
            id: viewModelUUID(2050),
            name: "Lavado",
            priceAmount: 15.50,
            discountPercentage: nil
        )
        return try RecoveryCheckout.make(kind: .ticket, cut: cut, shampoo: wash)
    }

    private func verifyKeyLookup(
        service: CounterBackupService,
        folders: (copies: URL, keys: URL),
        receipt: CounterBackupReceipt,
        expected: CounterBackupSnapshot
    ) async throws {
        let keys = try FileManager.default.contentsOfDirectory(at: folders.keys, includingPropertiesForKeys: nil)
        let key = try #require(keys.first { $0.lastPathComponent.hasPrefix(receipt.reference) })
        for principal in ["foreign", service.principal] {
            let store = try ModelContainer.inMemory(for: .franAlonso)
            let reader = CounterBackupService(
                principal: principal,
                authorized: { true },
                read: { throw CounterBackupFailure.invalid },
                makeDestination: { store }
            )
            let transfer = CounterTransferViewModel(action: reader.lookupCopy)
            for url in [key, folders.copies] {
                transfer.choose()
                transfer.selected(.success([url]))
                await transfer.perform()
            }
            let image = try CounterBackupSnapshot.read(from: store, principal: principal)
            if principal == service.principal {
                #expect(transfer.review?.date == receipt.date)
                #expect(transfer.review?.report.billing == receipt.billing)
                #expect(transfer.review?.reference == receipt.reference)
                #expect(image == expected)
            } else {
                #expect(transfer.review == nil)
                #expect(transfer.failure == .unavailable)
                #expect(image.sales.isEmpty && image.products.isEmpty && image.deliveries.isEmpty)
            }
        }
    }
#endif

    private func expectedGroups(for product: Product) throws -> [CatalogueCategory] {
        let shampooID = viewModelUUID(2050)
        return [
            try CatalogueCategory(
                id: viewModelUUID(2081),
                scope: .products,
                name: "Lavado",
                members: [product.id.rawValue],
                operationID: viewModelUUID(2082)
            ),
            try CatalogueCategory(
                id: viewModelUUID(2083),
                scope: .services,
                name: "Lavado",
                members: [shampooID],
                operationID: viewModelUUID(2084)
            )
        ]
    }

    private func verifyGroups(product: Product, services: [Service], in context: ModelContext) throws {
        let expected = try expectedGroups(for: product)
        let rows = try context.fetch(FetchDescriptor<CatalogueCategoryModel>())
        try #require(rows.count == expected.count)
        for group in expected {
            let row = try #require(rows.first { $0.id == group.id })
            #expect(try row.toDomain() == group)
            #expect(row.isPending)
            #expect(row.remoteRevision == 0)
            #expect(!row.isTombstone)
            #expect(try JSONEncoder().encode(group.members.sorted()) == row.members)
        }
        let shell = AppShellViewModel(profile: .counter)
        shell.loadCategories(in: context)
        let names = shell.categories
        #expect(!names.failed)
        #expect(SearchProductsUseCase()([product], query: "lavado", categories: names.productNames) == [product])
        let matches = FilterSelectableServicesUseCase()(
            services,
            query: "lavado",
            filter: .all,
            categories: names.serviceNames
        )
        #expect(matches.map(\.id.rawValue) == [viewModelUUID(2050)])
    }

    private func inventory(_ product: Product, services: [Service], store: CounterRecoveryStore) async throws {
        let start = try stockTestMovement(productID: product.id, delta: 2, ordinal: 1)
        let receipt = try stockTestMovement(productID: product.id, delta: 4, ordinal: 2)
        let use = try stockTestMovement(productID: product.id, delta: -1, ordinal: 3)
        let stock = StockLocalDataSource()
        try await store.open(creating: true) { container in
            let context = ModelContext(container)
            try ProductLocalDataSource().persistPendingUpsert(product, operationID: viewModelUUID(2001), in: context)
            for (index, service) in services.enumerated() {
                try ServiceLocalDataSource().persistPendingUpsert(
                    service,
                    operationID: viewModelUUID(2002 + index),
                    in: context
                )
            }
            let data = CatalogueCategoryDataSource()
            for group in try expectedGroups(for: product) {
                let snapshot = try data.read(group.scope, in: context)
                _ = try data.save(group, baseline: snapshot, in: context)
            }
            _ = try stock.append(start, in: context)
            let interrupted = StockLocalDataSource { _ in
                throw StockError.storageFailure
            }
            #expect(throws: StockError.storageFailure) {
                try interrupted.append(receipt, in: context)
            }
        }
        try await store.open { container in
            let context = ModelContext(container)
            #expect(try stock.quantity(for: product.id, in: context) == 2)
            _ = try stock.append(receipt, in: context)
        }
        try await store.open { container in
            let context = ModelContext(container)
            #expect(try stock.append(receipt, in: context) == receipt)
            #expect(try stock.quantity(for: product.id, in: context) == 6)
            _ = try stock.append(use, in: context)
            #expect(try stock.quantity(for: product.id, in: context) == 5)
        }
    }

    private func checkout(
        _ order: RecoveryCheckout,
        product: Product,
        store: CounterRecoveryStore,
        remote: Remote,
        interruption: InMemoryBillingDocumentPDFStorageRepository.Failure? = nil
    ) async throws -> BillingDocumentDelivery {
        let initial = order.kind == .ticket ? 5 : 4
        let remaining = order.kind == .ticket ? 4 : 2
        let source = SaleLocalDataSource()
        try await store.open { container in
            let context = ModelContext(container)
            try source.upsert(order.unpaid, in: context)
            let interrupted = SaleLocalDataSource { _ in
                throw SalePaymentError.persistenceUnavailable
            }
            #expect(throws: SalePaymentError.persistenceUnavailable) {
                try order.pay(using: interrupted, in: context)
            }
        }
        let paid = try await store.open { container in
            let context = ModelContext(container)
            #expect(try source.sale(id: order.unpaid.id, in: context) == order.unpaid)
            #expect(try StockLocalDataSource().quantity(for: product.id, in: context) == initial)
            return try order.pay(using: source, in: context)
        }
        let request = try order.request(for: paid)
        try await store.open { container in
            let context = ModelContext(container)
            #expect(try order.pay(using: source, in: context) == paid)
            #expect(try StockLocalDataSource().quantity(for: product.id, in: context) == remaining)
            let engine = order.engine(for: container, remote: remote)
            let prepared = try await engine.prepare(request)
            #expect(prepared.document == nil)
            #expect(prepared.pdf == nil)
            #expect(await order.authority.requests.isEmpty)
            if order.kind == .invoice {
                await #expect(throws: BillingDocumentReservationError.unavailable) {
                    try await engine.reserveNumber(id: request.id)
                }
            }
        }
        let numbered = try await store.open { container in
            let engine = order.engine(for: container, remote: remote)
            let stored = try #require(try await engine.delivery(id: request.id))
            #expect(stored.request == request)
            #expect(stored.document == nil)
            #expect(stored.pdf == nil)
            if order.kind == .invoice {
                #expect(stored.failure?.phase == .numbering)
            }
            return try await engine.reserveNumber(id: stored.id)
        }
        let document = try #require(numbered.document)
        #expect(document.number.value == 731)
        #expect(await order.renderer.calls == 0)
        let delivered = try await store.open { container in
            let engine = order.engine(for: container, remote: remote, interruption: interruption)
            #expect(try await engine.delivery(id: request.id) == numbered)
            if order.kind == .ticket {
                return try await engine(request.id)
            }
            await #expect(throws: BillingPDFStorageError.unavailable) {
                try await engine(request.id)
            }
            let pending = try #require(try await engine.delivery(id: request.id))
            #expect(pending.failure?.phase == .upload)
            #expect(pending.uploadAttempts == 1)
            return pending
        }
        let pdf = try #require(delivered.pdf)
        #expect(delivered.document == document)
        let stored = await remote.pdf(documentID: document.id, principalID: delivered.principalID)
        if interruption == .unavailable {
            #expect(stored == nil)
        } else {
            #expect(stored == pdf)
        }
        try await store.open { container in
            let context = ModelContext(container)
            #expect(try source.sale(id: paid.id, in: context) == paid)
            let closure = try SaleClosureRequest(expected: paid, requestID: request.id, closedAt: document.issuedAt)
            _ = try source.closeSale(
                closure,
                principalID: delivered.principalID,
                operationID: order.closureOperation,
                in: context
            )
        }
        return delivered
    }

    private func verify(
        _ store: CounterRecoveryStore,
        ticket: BillingDocumentDelivery,
        invoice: BillingDocumentDelivery
    ) async throws {
        try await store.open { container in
            let context = ModelContext(container)
            let product = try stockTestProduct()
            #expect(try ProductLocalDataSource().fetchAll(in: context) == [product])
            let services = try ServiceLocalDataSource().fetchAll(in: context)
            #expect(services.count == 2)
            try verifyGroups(product: product, services: services, in: context)
            let products = try ProductLocalDataSource().pendingOperations(in: context)
            #expect(products.map(\.operationID) == [viewModelUUID(2001)])
            let catalog = try ServiceLocalDataSource().pendingOperations(in: context)
            #expect(Set(catalog.map(\.operationID)) == [viewModelUUID(2002), viewModelUUID(2003)])
            #expect(try StockLocalDataSource().quantity(for: product.id, in: context) == 2)
            let movements = try StockSyncLocalDataSource().pending(in: context)
            #expect(movements.map(\.quantityDelta).sorted() == [-2, -1, -1, 2, 4])
            #expect(try context.fetchCount(FetchDescriptor<StockMovementModel>()) == 5)
            #expect(try context.fetchCount(FetchDescriptor<ClientModel>()) == 0)
            #expect(try context.fetchCount(FetchDescriptor<BillingDocumentDeliveryModel>()) == 2)
            let source = SaleLocalDataSource()
            let orders = try source.fetchAll(in: context)
            #expect(orders.count == 2)
            #expect(WorkdaySalesPolicy()(orders).isEmpty)
            let operations = try source.pendingOperations(in: context)
            #expect(Set(operations.map(\.operationID)) == Set([2062, 2063, 2072, 2073].map(viewModelUUID)))
            let read = ReadSaleDocumentUseCase(
                local: BillingMaterializationPipelineFixtures.local(container),
                access: billingStorageAccess()
            )
            var total = Decimal.zero
            for expected in [ticket, invoice] {
                let sale = try #require(orders.first { $0.id == expected.request.saleID })
                let original = try await read(sale)
                #expect(original == expected)
                #expect(sale.clientID == nil)
                let isTicket = expected.id == ticket.id
                guard case let .closed(id, method, _, _, _) = sale.status else {
                    Issue.record("Sale did not close")
                    return
                }
                #expect(id.rawValue == viewModelUUID(isTicket ? 2061 : 2071))
                #expect(method == (isTicket ? .cash : .card))
                let chain = operations.filter { $0.saleID == sale.id.rawValue }
                try #require(chain.count == 2)
                #expect(chain[0].predecessorOperationID == nil)
                #expect(chain[1].predecessorOperationID == chain[0].operationID)
                let calculation = try SaleCalculator().calculate(sale: sale, currency: .eur)
                #expect(try calculation.total.amount == viewModelDecimal(isTicket ? "39.70" : "31.00"))
                #expect(try calculation.taxAmount.amount == viewModelDecimal(isTicket ? "6.89" : "5.38"))
                total += calculation.total.amount
                for line in sale.lines {
                    let service = try #require(services.first { $0.id == line.serviceID })
                    #expect(service.price == line.unitPrice)
                    #expect(service.linkedProductID == line.linkedProductID)
                    if let productID = line.linkedProductID {
                        let origin = StockMovementOrigin.sale(saleID: sale.id, lineID: line.id, paymentID: id)
                        let movement = try #require(movements.first { $0.origin == origin })
                        #expect(movement.id == .saleConsumption(saleID: sale.id, lineID: line.id))
                        #expect(movement.productID == productID)
                        #expect(movement.quantityDelta == -line.quantity)
                    }
                }
            }
            #expect(try total == viewModelDecimal("70.70"))
        }
    }
}
