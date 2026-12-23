import SwiftData
import SwiftUI

/// Isolated synthetic documents with a real renderer, local checkpoints and a non-sending mail adapter.
struct BillingArchivePreview: PreviewModifier {
    struct Sample {
        let container: ModelContainer
        let destination: SaleDetailDestination
        let detail: AppDependencies.SaleDetailFactory
        let invoice: BillingArchiveViewModel
        let email: BillingArchiveViewModel
        let pending: BillingArchiveViewModel
        let missing: BillingArchiveViewModel
        let pdf: Data
    }

    static func makeSharedContext() async throws -> Sample {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let access = BillingAssetAccess(principalID: "preview-205") {}
        let local = DefaultBillingDocumentLocalRepository(
            persistence: BillingDocumentPersistenceActor(modelContainer: container),
            access: access
        )
        let read = ReadSaleDocumentUseCase(local: local, access: access)
        let prepare = PrepareBillingEmailDraftUseCase(
            local: local,
            content: LocalizedBillingEmailContentBuilder(bundle: .main, locale: Locale(identifier: "es")),
            access: access
        )
        let render = AppDependencies.renderBillingDocumentUseCase(
            templates: BundleBillingDocumentTemplateRepository(bundle: .main),
            signatures: BillingPreviewSignatureRepository()
        )
        let issued = Date(timeIntervalSince1970: 1_790_001_200)
        var paid = SalesPreviewFixtures.workday.sales[0]
        try paid.start()
        for line in paid.lines {
            try paid.startLine(id: line.id)
            try paid.completeLine(id: line.id)
        }
        try paid.registerPayment(id: PaymentID(rawValue: uuid(6)), method: .card, paidAt: issued)
        let invoiceID = BillingDocumentID(rawValue: uuid(1))
        let ticketID = BillingDocumentID(rawValue: uuid(2))
        for kind in [BillingDocumentKind.invoice, .ticket] {
            let request = try BillingDocumentRequest(
                id: BillingDocumentRequestID(rawValue: uuid(kind == .invoice ? 3 : 4)),
                documentID: kind == .invoice ? invoiceID : ticketID,
                sale: paid,
                kind: kind,
                requestedAt: issued,
                fiscalRecipient: kind == .invoice ? BillingFiscalRecipient(BillingPreviewFixtures.standard.input) : nil
            )
            let document = try BillingDocument.numbered(
                request: request,
                number: BillingDocumentNumber(series: kind.series, value: kind == .invoice ? 950_001 : 900_001),
                issuedAt: issued
            )
            _ = try await local.prepare(request)
            _ = try await local.accept(document)
            _ = try await local.acceptPDF(id: request.id, pdf: render(document))
            if kind == .invoice {
                _ = try await local.beginUpload(id: request.id)
                _ = try await local.completeUpload(
                    id: request.id,
                    receipt: .accepted(documentID: invoiceID, principalID: access.principalID)
                )
            }
        }
        var ticket = paid
        try ticket.close(documentID: ticketID, closedAt: issued)
        try paid.close(documentID: invoiceID, closedAt: issued)
        let closed = paid
        let destination = SaleDetailDestination(id: uuid(5), saleID: closed.id)
        let sales = InMemorySaleRepository(sales: [closed])
        let detail: AppDependencies.SaleDetailFactory = { destination in
            SaleDetailViewModel(
                destination: destination,
                observe: ObserveSalesUseCase(repository: sales),
                makeArchive: { sale, _ in BillingArchiveViewModel(sale: sale, read: read, isDemonstration: true) }
            )
        }
        let email = BillingArchiveViewModel(sale: closed, read: read, prepare: prepare) { _ in PreviewMail() }
        await email.perform(email.operationID)
        email.beginEmail()
        email.editRecipient("muestra@example.invalid")
        guard let pdf = email.delivery?.pdf else { throw BillingDocumentPersistenceError.notFound }
        return Sample(
            container: container,
            destination: destination,
            detail: detail,
            invoice: BillingArchiveViewModel(sale: closed, read: read, isDemonstration: true),
            email: email,
            pending: BillingArchiveViewModel(sale: ticket, read: read),
            missing: BillingArchiveViewModel(sale: SalesPreviewFixtures.history.sales[0], read: read),
            pdf: pdf
        )
    }

    func body(content: Content, context: Sample) -> some View {
        content
            .modelContainer(context.container)
            .environment(\.archiveSample, context)
    }

    private static func uuid(_ index: UInt8) -> UUID {
        UUID(uuid: (20, 5, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, index))
    }

    private struct PreviewMail: BillingEmailComposing {
        func compose(_ draft: EmailDraft) async throws -> EmailCompositionResult { .cancelled }
    }
}

extension EnvironmentValues {
    @Entry var archiveSample: BillingArchivePreview.Sample? = nil
}
