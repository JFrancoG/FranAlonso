import Foundation
import PDFKit
import SwiftData
import Testing
import UIKit
@testable import FranAlonso

@MainActor
@Suite("Retained sale documents", .timeLimit(.minutes(1)))
struct BillingArchiveTests {
    @Test(arguments: [BillingDocumentKind.ticket, .invoice])
    func historyOpensTheOriginalOnlyForAuthorizedSale(_ kind: BillingDocumentKind) async throws {
        try await withAuthorizedDocumentRoot { root in
            let container = try ModelContainer.inMemory(for: .franAlonso)
            let runtime = AppRuntime(
                modelContainer: container,
                environment: .develop,
                makeAuthenticationRootViewModel: { _ in root }
            )
            runtime.activateAuthentication(firebaseIsConfigured: true)
            let access = try root.makeBillingAssetAccess()
            let local = BillingMaterializationPersistenceFixtures.repository(container, access: access)
            let document = try billingRenderingDocument(kind: kind)
            let bytes = try billingPDFTemplate()
            _ = try await BillingMaterializationPersistenceFixtures.advance(
                local,
                to: .pdf,
                document: document,
                pdf: bytes
            )
            var sale = document.request.sale
            try sale.close(documentID: document.id, closedAt: document.issuedAt)
            try SaleLocalDataSource().upsert(sale, in: ModelContext(container))
            let detail = runtime.dependencies.makeSaleDetail(SaleDetailDestination(
                id: viewModelUUID(205),
                saleID: sale.id
            ))
            let task = Task { await detail.load() }
            defer { task.cancel() }
            for _ in 0..<10_000 {
                if detail.sale == sale { break }
                await Task.yield()
            }
            try #require(detail.sale == sale)
            try #require(detail.canOpenDocument)
            detail.openDocument(locale: Locale(identifier: "es_ES"))
            let archive = try #require(detail.archive)
            await archive.perform(archive.operationID)
            #expect(archive.delivery?.document == document)
            #expect(archive.delivery?.pdf == bytes)
            #expect(!archive.canOfferEmail)
            archive.beginEmail()
            #expect(archive.recipient == nil)
            _ = try await local.beginUpload(id: document.request.id)
            _ = try await local.completeUpload(
                id: document.request.id,
                receipt: .accepted(documentID: document.id, principalID: access.principalID)
            )
            archive.retryRead()
            await archive.perform(archive.operationID)
            #expect(archive.canOfferEmail)
            #expect(archive.delivery?.pdf == bytes)
            detail.close()
            #expect(archive.delivery == nil)
            #expect(detail.archive == nil)
        }
    }

    @Test(arguments: [BillingDocumentKind.ticket, .invoice])
    func lostResponseReopensOnceAndManualMailReusesEveryByte(_ kind: BillingDocumentKind) async throws {
        let directory = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "archive.store")
        let authority = BillingMaterializationAuthority(loseFirstResponse: true)
        let renderer = BillingMaterializationRenderer()
        let remote = InMemoryBillingDocumentPDFStorageRepository.RemoteStore()
        var paid = SalesPreviewFixtures.workday.sales[0]
        try paid.start()
        for line in paid.lines {
            try paid.startLine(id: line.id)
            try paid.completeLine(id: line.id)
        }
        let date = Date(timeIntervalSince1970: 1_790_000_500)
        try paid.registerPayment(id: PaymentID(rawValue: viewModelUUID(2054)), method: .cash, paidAt: date)
        let request = try BillingDocumentRequest(
            id: BillingDocumentRequestID(rawValue: viewModelUUID(2055)),
            documentID: BillingDocumentID(rawValue: viewModelUUID(2056)),
            sale: paid,
            kind: kind,
            requestedAt: date,
            fiscalRecipient: kind == .invoice ? billingRenderingFiscalRecipient() : nil
        )
        #expect(request.sale.clientID == nil)
        let accepted: BillingDocumentDelivery
        do {
            let container = try BillingMaterializationPersistenceFixtures.container(at: url)
            let local = BillingMaterializationPipelineFixtures.local(container)
            let engine = BillingMaterializationPipelineFixtures.engine(
                local: local,
                authority: authority,
                renderer: renderer,
                storage: InMemoryBillingDocumentPDFStorageRepository(remote: remote)
            )
            _ = try await engine.prepare(request)
            await #expect(throws: BillingDocumentReservationError.unavailable) {
                _ = try await engine(request.id)
            }
            let pending = try await local.delivery(id: request.id)
            #expect(pending?.document == nil)
            #expect(pending?.pdf == nil)
            #expect(pending?.phase == .numbering)
            #expect(await renderer.calls == 0)
            accepted = try await engine(request.id)
        }
        let document = try #require(accepted.document)
        let pdf = try #require(accepted.pdf)
        #expect(PDFDocument(data: pdf)?.pageCount ?? 0 > 0)
        let reopened = try BillingMaterializationPersistenceFixtures.container(at: url)
        let local = BillingMaterializationPipelineFixtures.local(reopened)
        let composer = ArchiveMailProbe()
        let model = try archive(document, local: local, composer: composer)
        await model.perform(model.operationID)
        #expect(model.delivery == accepted)
        #expect(model.recipient == nil)
        #expect(composer.drafts.isEmpty)
        model.beginEmail()
        model.editRecipient("invalid")
        model.requestMail()
        await model.perform(model.operationID, presenter: UIViewController())
        #expect(model.feedback == .invalidRecipient)
        #expect(composer.drafts.isEmpty)
        model.editRecipient(BillingEmailDraftFixtures.recipient)
        model.requestMail()
        await model.perform(model.operationID)
        #expect(model.feedback == .mailUnavailable)
        #expect(composer.drafts.isEmpty)
        model.cancelEmail()
        #expect(model.recipient == nil)
        for outcome in [EmailCompositionResult.cancelled, .failed, .saved, .queued] {
            composer.outcome = outcome
            if model.recipient == nil {
                model.beginEmail()
                model.editRecipient(BillingEmailDraftFixtures.recipient)
            }
            model.requestMail()
            let id = try #require(model.operationID)
            model.requestMail()
            model.editRecipient("changed@example.invalid")
            await model.perform(id, presenter: UIViewController())
            await model.perform(id, presenter: UIViewController())
            #expect(model.feedback == .result(outcome))
            #expect((model.recipient == nil) == (outcome == .saved || outcome == .queued))
        }
        #expect(composer.drafts.count == 4)
        for draft in composer.drafts {
            #expect(draft.recipient == BillingEmailDraftFixtures.recipient)
            #expect(draft.document == document)
            #expect(draft.pdf == pdf)
            #expect(draft.receipt == accepted.receipt)
            #expect(draft.mimeType == "application/pdf")
        }
        #expect(try await local.delivery(id: request.id) == accepted)
        #expect(await authority.requests == [request, request])
        #expect(await renderer.calls == 1)
        #expect(await remote.documentCount == 1)
    }

    @Test
    func wrongDocumentChangedSaleAndRevokedSessionCannotExposePDF() async throws {
        let container = try BillingMaterializationPersistenceFixtures.container()
        let local = BillingMaterializationPipelineFixtures.local(container)
        let document = try billingRenderingDocument()
        let access = billingStorageAccess()
        let read = ReadSaleDocumentUseCase(local: local, access: access)
        let request = document.request
        _ = try await local.prepare(request)
        _ = try await local.accept(document)
        _ = try await local.acceptPDF(id: request.id, pdf: billingPDFTemplate())
        let paid = request.sale
        await #expect(throws: BillingDocumentPersistenceError.invalidState) { try await read(paid) }
        var wrong = paid
        try wrong.close(documentID: BillingDocumentID(rawValue: viewModelUUID(2052)), closedAt: document.issuedAt)
        await #expect(throws: BillingDocumentPersistenceError.notFound) { try await read(wrong) }
        var stale = try billingRenderingDocument(name: "Other").request.sale
        try stale.close(documentID: document.id, closedAt: document.issuedAt)
        await #expect(throws: SaleClosureError.staleSale) { try await read(stale) }
        var closed = paid
        try closed.close(documentID: document.id, closedAt: document.issuedAt)
        let revoked = BillingAssetAccess(principalID: "principal-A") { throw BillingAssetError.unauthorized }
        let model = BillingArchiveViewModel(sale: closed, read: .init(local: local, access: revoked))
        await model.perform(model.operationID)
        #expect(model.feedback == .revoked)
        #expect(model.delivery == nil)
        #expect(!model.canOfferEmail)
        let foreign = ReadSaleDocumentUseCase(local: local, access: billingStorageAccess(principalID: "other"))
        await #expect(throws: BillingDocumentPersistenceError.unauthorized) { try await foreign(closed) }
    }

    @Test
    func headingUsesTheSameGregorianDayAsThePDF() {
        let late = Date(timeIntervalSince1970: 1_797_550_200) // 17 December 2026, 23:30 GMT
        let spanish = Locale(identifier: "es_ES")
        let english = Locale(identifier: "en_US@calendar=buddhist")
        #expect(BillingArchiveViewModel.issueDate(late, locale: spanish) == "17 de diciembre de 2026")
        #expect(BillingArchiveViewModel.issueDate(late, locale: english) == "December 17, 2026")
        let midnight = late.addingTimeInterval(1_800)
        #expect(BillingArchiveViewModel.issueDate(midnight, locale: spanish) == "18 de diciembre de 2026")
    }

    @Test
    func voidedSaleRetainsOriginalWithoutMail() async throws {
        let container = try BillingMaterializationPersistenceFixtures.container()
        let local = BillingMaterializationPipelineFixtures.local(container)
        let document = try billingRenderingDocument()
        let authority = BillingMaterializationAuthority()
        let engine = BillingMaterializationPipelineFixtures.engine(
            local: local,
            authority: authority,
            renderer: BillingMaterializationRenderer(),
            storage: InMemoryBillingDocumentPDFStorageRepository()
        )
        let pending = try await BillingMaterializationPersistenceFixtures.advance(
            local,
            to: .pdf,
            document: document,
            pdf: billingPDFTemplate()
        )
        let model = try archive(document, local: local, composer: ArchiveMailProbe(), voided: true)
        await model.perform(model.operationID)
        #expect(model.delivery == pending)
        #expect(model.isVoided)
        #expect(!model.canOfferEmail)
        for (locale, term) in [("es", "correo"), ("en", "email")] {
            var status = model.status
            status.locale = Locale(identifier: locale)
            #expect(!String(localized: status).localizedCaseInsensitiveContains(term))
        }
        let final = try await engine(document.request.id)
        model.retryRead()
        await model.perform(model.operationID)
        #expect(model.delivery == final)
        #expect(final.isFinal)
        #expect(model.isVoided)
        #expect(!model.canOfferEmail)
        model.beginEmail()
        #expect(model.recipient == nil)
    }

    @Test(arguments: [true, false])
    func closingOrRevokingWhilePreparingFencesMail(_ revoke: Bool) async throws {
        let permit = BillingEmailComposerPermit()
        let access = BillingAssetAccess(principalID: "principal-A") { try await permit.validate() }
        let container = try BillingMaterializationPersistenceFixtures.container()
        let local = BillingMaterializationPipelineFixtures.local(container)
        let document = try billingRenderingDocument()
        let engine = BillingMaterializationPipelineFixtures.engine(
            local: local,
            authority: BillingMaterializationAuthority(),
            renderer: BillingMaterializationRenderer(),
            storage: InMemoryBillingDocumentPDFStorageRepository()
        )
        _ = try await engine.prepare(document.request)
        let final = try await engine(document.request.id)
        var sale = document.request.sale
        try sale.close(documentID: document.id, closedAt: document.issuedAt)
        let pause = BillingStoragePause()
        let delayed = BillingEmailDraftReadRepository(principalID: access.principalID, supplied: final, pause: pause)
        let composer = ArchiveMailProbe()
        let model = BillingArchiveViewModel(
            sale: sale,
            read: .init(local: local, access: access),
            prepare: BillingEmailDraftFixtures.preparer(local: delayed, access: access)
        ) { _ in composer }
        await model.perform(model.operationID)
        model.beginEmail()
        model.editRecipient(BillingEmailDraftFixtures.recipient)
        model.requestMail()
        let task = Task {
            await model.perform(model.operationID, presenter: UIViewController())
            await pause.complete()
        }
        let paused = await pause.waitUntilPausedOrCompleted()
        if revoke {
            await permit.revoke()
        } else {
            model.close()
        }
        await pause.release()
        await task.value
        #expect(paused)
        #expect(composer.drafts.isEmpty)
        #expect(model.delivery == nil)
        #expect(model.recipient == nil)
        #expect(model.feedback == (revoke ? .revoked : nil))
        #expect(try await local.delivery(id: document.request.id) == final)
    }

    @Test
    func otherFamilyAndSubstitutedAttachmentCannotReplaceClosure() async throws {
        let container = try BillingMaterializationPersistenceFixtures.container()
        let local = BillingMaterializationPipelineFixtures.local(container)
        let invoice = try billingRenderingDocument(kind: .invoice)
        let ticket = try BillingDocumentRequest(
            id: BillingDocumentRequestID(rawValue: viewModelUUID(2058)),
            documentID: BillingDocumentID(rawValue: viewModelUUID(2059)),
            sale: invoice.request.sale,
            kind: .ticket,
            requestedAt: invoice.request.requestedAt
        )
        _ = try await local.prepare(ticket)
        _ = try await local.prepare(invoice.request)
        _ = try await local.accept(invoice)
        _ = try await local.acceptPDF(id: invoice.request.id, pdf: billingPDFTemplate())
        _ = try await local.beginUpload(id: invoice.request.id)
        let receipt = BillingPDFUploadReceipt.accepted(documentID: invoice.id, principalID: local.principalID)
        let stored = try await local.completeUpload(id: invoice.request.id, receipt: receipt)
        var wrong = try BillingDocumentDelivery(request: invoice.request, principalID: local.principalID)
        try wrong.accept(invoice)
        try wrong.acceptPDF(billingPDFTemplate(pageCount: 2))
        try wrong.beginUpload()
        try wrong.completeUpload(receipt)
        let other = BillingEmailDraftReadRepository(principalID: local.principalID, supplied: wrong)
        var sale = invoice.request.sale
        try sale.close(documentID: invoice.id, closedAt: invoice.issuedAt)
        let access = billingStorageAccess()
        let composer = ArchiveMailProbe()
        let model = BillingArchiveViewModel(
            sale: sale,
            read: .init(local: local, access: access),
            prepare: BillingEmailDraftFixtures.preparer(local: other, access: access)
        ) { _ in composer }
        await model.perform(model.operationID)
        #expect(model.delivery == stored)
        model.beginEmail()
        model.editRecipient(BillingEmailDraftFixtures.recipient)
        model.requestMail()
        await model.perform(model.operationID, presenter: UIViewController())
        #expect(composer.drafts.isEmpty)
        #expect(model.feedback == .failed)
        #expect(model.recipient == nil)
        #expect(model.delivery == nil)
    }

    private func archive(
        _ document: BillingDocument,
        local: DefaultBillingDocumentLocalRepository,
        composer: ArchiveMailProbe,
        voided: Bool = false
    ) throws -> BillingArchiveViewModel {
        var sale = document.request.sale
        try sale.close(documentID: document.id, closedAt: document.issuedAt)
        if voided {
            try sale.void(reversalID: SaleReversalID(rawValue: viewModelUUID(2053)), voidedAt: document.issuedAt)
        }
        let access = billingStorageAccess()
        return BillingArchiveViewModel(
            sale: sale,
            read: ReadSaleDocumentUseCase(local: local, access: access),
            prepare: BillingEmailDraftFixtures.preparer(local: local, access: access)
        ) { _ in composer }
    }
}

@MainActor
private final class ArchiveMailProbe: BillingEmailComposing {
    var outcome: EmailCompositionResult = .cancelled
    var drafts: [EmailDraft] = []

    func compose(_ draft: EmailDraft) async throws -> EmailCompositionResult {
        drafts.append(draft)
        return outcome
    }
}
