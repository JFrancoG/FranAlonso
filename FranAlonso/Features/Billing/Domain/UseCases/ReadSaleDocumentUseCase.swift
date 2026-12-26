import Foundation

/// Reads the exact local artifact referenced by a terminal sale without invoking any billing motor.
struct ReadSaleDocumentUseCase {
    let local: any BillingDocumentLocalRepository
    let access: BillingAssetAccess

    /// A matching closure can precede upload. Its PDF is readable, but only a final receipt permits email.
    /// Missing records, ambiguous bindings and unauthorized reads never fall back to another family.
    func callAsFunction(_ sale: Sale) async throws -> BillingDocumentDelivery {
        try await access.validate()
        guard local.principalID == access.principalID else { throw BillingDocumentPersistenceError.unauthorized }
        let documentID: BillingDocumentID
        let date: Date
        switch sale.status {
        case let .closed(_, _, _, id, closedAt), let .voided(_, _, _, id, closedAt, _, _):
            documentID = id
            date = closedAt
        default:
            throw BillingDocumentPersistenceError.invalidState
        }
        let records = try await local.deliveries(saleID: sale.id)
        try await access.validate()
        guard records.allSatisfy({ $0.principalID == access.principalID && $0.request.saleID == sale.id })
        else { throw BillingDocumentPersistenceError.unauthorized }
        let matches = records.filter { $0.request.documentID == documentID }
        guard let delivery = matches.first else { throw BillingDocumentPersistenceError.notFound }
        guard matches.count == 1 else { throw BillingDocumentPersistenceError.conflict }
        let closure = try SaleClosureRequest(expected: sale, requestID: delivery.id, closedAt: date)
        _ = try SaleClosureAcceptancePolicy()(
            closure,
            current: sale,
            delivery: delivery,
            principalID: access.principalID
        )
        return delivery
    }
}
