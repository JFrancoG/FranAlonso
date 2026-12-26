import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
struct RecoveryCheckout {
    let kind: BillingDocumentKind
    let unpaid: Sale
    let index: Int
    let authority: BillingMaterializationAuthority
    let renderer = BillingMaterializationRenderer()

    var paymentID: PaymentID { PaymentID(rawValue: viewModelUUID(index + 1)) }
    var paymentOperation: UUID { viewModelUUID(index + 2) }
    var closureOperation: UUID { viewModelUUID(index + 3) }
    var requestID: BillingDocumentRequestID { BillingDocumentRequestID(rawValue: viewModelUUID(index + 4)) }
    var paidAt: Date { Date(timeIntervalSince1970: 1_789_900_000 + Double(index)) }
    var method: PaymentMethod { kind == .ticket ? .cash : .card }

    static func make(kind: BillingDocumentKind, cut: Service, shampoo: Service) throws -> Self {
        let index = kind == .ticket ? 2060 : 2070
        let services = kind == .ticket ? [cut, shampoo] : [shampoo]
        let lines = try services.enumerated().map { position, service in
            try SaleLine.upcoming(
                id: SaleLineID(rawValue: viewModelUUID(index + 6 + position)),
                serviceID: service.id,
                serviceName: service.name,
                quantity: kind == .ticket ? 1 : 2,
                unitPrice: service.price,
                taxRate: service.taxRate,
                discount: service.discount,
                linkedProductID: service.linkedProductID
            )
        }
        var sale = try Sale.draft(
            id: SaleID(rawValue: viewModelUUID(index)),
            clientID: nil,
            createdAt: Date(timeIntervalSince1970: 1_789_900_000),
            lines: lines
        )
        try sale.start()
        for line in lines {
            try sale.startLine(id: line.id)
            try sale.completeLine(id: line.id)
        }
        return Self(
            kind: kind,
            unpaid: sale,
            index: index,
            authority: BillingMaterializationAuthority(loseFirstResponse: kind == .invoice)
        )
    }

    func pay(using source: SaleLocalDataSource, in context: ModelContext) throws -> Sale {
        try source.registerPayment(
            unpaid,
            id: paymentID,
            method: method,
            paidAt: paidAt,
            operationID: paymentOperation,
            in: context
        )
    }

    func request(for paid: Sale) throws -> BillingDocumentRequest {
        try BillingDocumentRequest(
            id: requestID,
            documentID: BillingDocumentID(rawValue: viewModelUUID(index + 5)),
            sale: paid,
            kind: kind,
            requestedAt: paidAt,
            fiscalRecipient: kind == .invoice ? billingRenderingFiscalRecipient() : nil
        )
    }

    func engine(
        for container: ModelContainer,
        remote: InMemoryBillingDocumentPDFStorageRepository.RemoteStore,
        interruption: InMemoryBillingDocumentPDFStorageRepository.Failure? = nil
    ) -> MaterializeBillingDocumentUseCase<BillingMaterializationAuthority> {
        BillingMaterializationPipelineFixtures.engine(
            local: BillingMaterializationPipelineFixtures.local(container),
            authority: authority,
            renderer: renderer,
            storage: InMemoryBillingDocumentPDFStorageRepository(
                remote: remote,
                failures: interruption.map { [$0] } ?? []
            )
        )
    }
}
