#if FRANALONSO_AUTH_FIXTURE
import Foundation
import SwiftData

/// Logical image of the offline counter demo. Remote metadata and client data are outside its format.
struct CounterBackupSnapshot: Codable, Equatable {
    let products: [Product]
    let services: [Service]
    let groups: [CatalogueCategory]
    let movements: [StockMovement]
    let sales: [Sale]
    let deliveries: [BillingDocumentDelivery]
    let productQueue: [ProductPendingOperation]
    let serviceQueue: [ServicePendingOperation]
    let saleQueue: [SalePendingOperation]

    /// Reads saved rows only. A second independent read is required before accepting a new point.
    @MainActor
    static func read(from container: ModelContainer, principal: String) throws -> Self {
        let context = ModelContext(container)
        try rejectUnsupportedRows(in: context)
        let ledger = try context.fetch(FetchDescriptor<StockMovementModel>())
        guard ledger.allSatisfy(\.isPendingSync) else { throw CounterBackupFailure.invalid }
        let products = ProductLocalDataSource()
        let services = ServiceLocalDataSource()
        let sales = SaleLocalDataSource()
        let image = try Self(
            products: products.fetchAll(in: context).sorted { $0.id.rawValue < $1.id.rawValue },
            services: services.fetchAll(in: context).sorted { $0.id.rawValue < $1.id.rawValue },
            groups: context.fetch(FetchDescriptor<CatalogueCategoryModel>()).map { try $0.toDomain() }
                .sorted { $0.id < $1.id },
            movements: ledger.map { try $0.toDomain() }.sorted { $0.id.rawValue < $1.id.rawValue },
            sales: sales.fetchAll(in: context).sorted { $0.id.rawValue < $1.id.rawValue },
            deliveries: context.fetch(FetchDescriptor<BillingDocumentDeliveryModel>()).map { try $0.toDomain() }
                .sorted { $0.id.rawValue < $1.id.rawValue },
            productQueue: products.pendingOperations(in: context),
            serviceQueue: services.pendingOperations(in: context),
            saleQueue: sales.pendingOperations(in: context)
        )
        guard !principal.isEmpty,
              image.sales.allSatisfy({ $0.clientID == nil }),
              image.deliveries.allSatisfy({ delivery in
                  delivery.principalID.utf8.elementsEqual(principal.utf8)
                      && delivery.request.sale.clientID == nil
                      && image.sales.contains { $0.id == delivery.request.saleID }
              }) else {
            throw CounterBackupFailure.invalid
        }
        for case let .upsert(entry) in image.saleQueue where entry.sale.clientID != nil {
            throw CounterBackupFailure.invalid
        }
        return image
    }

    /// Rebuilds into an unpublished, empty memory store. Discard the destination if any check fails.
    @MainActor
    func restore(into destination: ModelContainer, principal: String) throws -> CounterBackupReport {
        guard destination.configurations.count == 1,
              let configuration = destination.configurations.first,
              configuration.isStoredInMemoryOnly,
              !destination.mainContext.hasChanges else {
            throw CounterBackupFailure.invalid
        }
        let previous = try Self.read(from: destination, principal: principal)
        guard previous.isEmpty else { throw CounterBackupFailure.invalid }
        let context = ModelContext(destination)
        context.autosaveEnabled = false
        for product in products {
            context.insert(ProductModel(product))
        }
        for service in services {
            context.insert(try ServiceModel(service))
        }
        for group in groups {
            context.insert(try CatalogueCategoryModel(group))
        }
        for movement in movements {
            context.insert(try StockMovementModel(movement))
        }
        for sale in sales {
            context.insert(try SaleModel(sale))
        }
        for delivery in deliveries {
            context.insert(try BillingDocumentDeliveryModel(delivery))
        }
        try restoreQueues(in: context)
        try Task.checkCancellation()
        try context.save()
        let recovered = try Self.read(from: destination, principal: principal)
        guard recovered == self else { throw CounterBackupFailure.invalid }
        return try recovered.report()
    }

    func report() throws -> CounterBackupReport {
        let grouped = Dictionary(grouping: movements, by: \.productID)
        let stock = try products.map { product in
            let deltas = grouped[product.id, default: []].map(\.quantityDelta)
            return CounterBackupReport.Balance(
                id: product.id,
                name: product.name,
                units: try StockQuantityPolicy().quantity(deltas: deltas)
            )
        }
        return CounterBackupReport(
            stock: stock.sorted { $0.name < $1.name },
            services: services.count,
            groups: groups.count { !$0.isTombstone },
            movements: movements.count,
            sales: sales.count,
            billing: billing
        )
    }

    /// Match sales by identity, not by counts. Final deliveries still report the upload phase.
    private var billing: CounterBackupBilling {
        let requested = Set(deliveries.map { $0.request.saleID })
        var payments = 0
        var voided = 0
        var withoutRequest = 0
        var withRequest = 0
        for sale in sales {
            switch sale.status {
            case .awaitingDocument:
                payments += 1
                if requested.contains(sale.id) {
                    withRequest += 1
                } else {
                    withoutRequest += 1
                }
            case .closed:
                payments += 1
            case .voided:
                payments += 1
                voided += 1
            case .draft, .inProgress, .awaitingPayment:
                break
            }
        }
        let unfinished = deliveries.filter { !$0.isFinal }
        return CounterBackupBilling(
            payments: payments,
            voided: voided,
            withoutRequest: withoutRequest,
            withRequest: withRequest,
            documents: deliveries.count { $0.pdf != nil },
            numbering: unfinished.count { $0.phase == .numbering },
            rendering: unfinished.count { $0.phase == .rendering },
            unconfirmedUploads: unfinished.count { $0.phase == .upload }
        )
    }

    private var isEmpty: Bool {
        products.isEmpty && services.isEmpty && groups.isEmpty && movements.isEmpty && sales.isEmpty
            && deliveries.isEmpty && productQueue.isEmpty && serviceQueue.isEmpty && saleQueue.isEmpty
    }
}
#endif
