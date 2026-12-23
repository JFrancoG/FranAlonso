#if FRANALONSO_AUTH_FIXTURE
import SwiftData

extension CounterBackupSnapshot {
    /// Rejects content that a counter-only rehearsal cannot represent losslessly.
    @MainActor
    static func rejectUnsupportedRows(in context: ModelContext) throws {
        func requireEmpty<Model: PersistentModel>(_ type: Model.Type) throws {
            var descriptor = FetchDescriptor<Model>()
            descriptor.fetchLimit = 1
            guard try context.fetchCount(descriptor) == 0 else { throw CounterBackupFailure.invalid }
        }

        try requireEmpty(ClientModel.self)
        try requireEmpty(ClientDocumentDraftModel.self)
        try requireEmpty(ClientSignedDocumentModel.self)
        try requireEmpty(ClientPendingUpsertModel.self)
        try requireEmpty(ClientPendingDeleteModel.self)
        try requireEmpty(ClientRemoteStateModel.self)
        try requireEmpty(ClientSyncConflictModel.self)
        try requireEmpty(ClientSyncCursorModel.self)
        try requireEmpty(ClientSyncRetryModel.self)
        try requireEmpty(StockRemoteStateModel.self)
        try requireEmpty(StockSyncConflictModel.self)
        try requireEmpty(StockSyncCursorModel.self)
        try requireEmpty(StockSyncRetryModel.self)
        try requireEmpty(ProductRemoteStateModel.self)
        try requireEmpty(ProductSyncConflictModel.self)
        try requireEmpty(ProductSyncCursorModel.self)
        try requireEmpty(ProductSyncRetryModel.self)
        try requireEmpty(ServiceRemoteStateModel.self)
        try requireEmpty(ServiceSyncConflictModel.self)
        try requireEmpty(ServiceSyncCursorModel.self)
        try requireEmpty(ServiceSyncRetryModel.self)
        try requireEmpty(SaleRemoteStateModel.self)
        try requireEmpty(SaleSyncConflictModel.self)
        try requireEmpty(SaleSyncCursorModel.self)
        try requireEmpty(SaleSyncRetryModel.self)
    }

    /// Preserves the immutable transport payload, predecessor and base of every queued operation.
    @MainActor
    func restoreQueues(in context: ModelContext) throws {
        for operation in productQueue {
            switch operation {
            case let .upsert(entry):
                let row = try ProductPendingUpsertModel(
                    productID: entry.productID,
                    operationID: entry.operationID,
                    predecessorOperationID: entry.predecessorOperationID,
                    base: entry.base,
                    payload: entry.product
                )
                context.insert(row)
            case let .delete(entry):
                let row = try ProductPendingDeleteModel(
                    productID: entry.productID,
                    operationID: entry.operationID,
                    predecessorOperationID: entry.predecessorOperationID,
                    base: entry.base
                )
                context.insert(row)
            }
        }
        for operation in serviceQueue {
            switch operation {
            case let .upsert(entry):
                let row = try ServicePendingUpsertModel(
                    serviceID: entry.serviceID,
                    operationID: entry.operationID,
                    predecessorOperationID: entry.predecessorOperationID,
                    base: entry.base,
                    payload: entry.service
                )
                context.insert(row)
            case let .delete(entry):
                let row = try ServicePendingDeleteModel(
                    serviceID: entry.serviceID,
                    operationID: entry.operationID,
                    predecessorOperationID: entry.predecessorOperationID,
                    base: entry.base
                )
                context.insert(row)
            }
        }
        for operation in saleQueue {
            switch operation {
            case let .upsert(entry):
                let row = try SalePendingUpsertModel(
                    saleID: entry.saleID,
                    operationID: entry.operationID,
                    predecessorOperationID: entry.predecessorOperationID,
                    base: entry.base,
                    payload: entry.sale
                )
                context.insert(row)
            case let .discard(entry):
                let row = try SalePendingDiscardModel(
                    saleID: entry.saleID,
                    operationID: entry.operationID,
                    predecessorOperationID: entry.predecessorOperationID,
                    base: entry.base
                )
                context.insert(row)
            }
        }
    }
}
#endif
