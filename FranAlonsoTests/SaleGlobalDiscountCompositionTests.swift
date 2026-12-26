import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@Suite("Global discount editor composition")
@MainActor
struct SaleGlobalDiscountCompositionTests {
    @Test
    func `global editor stacks with a captured promotion and removing it preserves that promotion`() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let original = try globalEditorDraft()
        try SaleLocalDataSource().upsert(original, in: ModelContext(container))
        let dependencies = AppDependencies.preview(modelContainer: container)
        let draft = dependencies.makeSaleDraft(SaleDraftDestination(id: UUID(), saleID: original.id, mode: .editDraft))
        _ = try await draft.load()
        draft.presentGlobalDiscount()
        let first = try #require(draft.discountDestination)
        let editor = dependencies.makeSaleDiscount(for: draft, destination: first, locale: Locale(identifier: "es_ES"))
        editor.discountText = "20"
        editor.requestApply()
        let proposed = try #require(editor.review)
        #expect(proposed.current.amount == 90)
        #expect(proposed.proposed.lineDiscountAmount.amount == 10)
        #expect(proposed.proposed.globalDiscountAmount.amount == 18)
        #expect(proposed.proposed.total.amount == 72)
        #expect(draft.sale == original)
        editor.confirmReview(proposed.id)
        editor.confirmReview(proposed.id)
        await editor.submit()
        #expect(editor.hasAcceptedChange)
        #expect(draft.sale?.globalDiscount?.discount.percentage == 20)
        #expect(draft.sale?.globalDiscount?.policy == .lineThenGlobalV1)
        #expect(draft.sale?.lines.first?.discount?.percentage == 10)
        #expect(draft.calculation?.lineDiscountAmount.amount == 10)
        #expect(draft.calculation?.globalDiscountAmount.amount == 18)
        #expect(draft.calculation?.total.amount == 72)
        editor.close()
        draft.finishDiscount(first.id)
        draft.close()

        let reopened = dependencies.makeSaleDraft(
            SaleDraftDestination(id: UUID(), saleID: original.id, mode: .editDraft)
        )
        _ = try await reopened.load()
        #expect(reopened.calculation?.total.amount == 72)
        reopened.presentGlobalDiscount()
        let second = try #require(reopened.discountDestination)
        let removal = dependencies.makeSaleDiscount(
            for: reopened,
            destination: second,
            locale: Locale(identifier: "en_US")
        )
        #expect(removal.discountText == "20")
        removal.requestRemoval()
        let review = try #require(removal.review)
        #expect(review.discount == nil)
        #expect(review.proposed.total.amount == 90)
        #expect(reopened.calculation?.total.amount == 72)
        removal.confirmReview(review.id)
        await removal.submit()
        #expect(removal.hasAcceptedChange)
        #expect(reopened.sale?.globalDiscount == nil)
        #expect(reopened.sale?.lines.first?.discount?.percentage == 10)
        #expect(reopened.calculation?.total.amount == 90)
        let persisted = try #require(try SaleLocalDataSource().sale(id: original.id, in: ModelContext(container)))
        #expect(persisted.lines == original.lines)
        #expect(persisted.globalDiscount == nil)
        reopened.close()
    }

    @Test
    func `finishing an editor revokes its global acceptance capability without writing`() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let original = try globalEditorDraft()
        let source = SaleLocalDataSource()
        try source.upsert(original, in: ModelContext(container))
        let dependencies = AppDependencies.preview(modelContainer: container)
        let draft = dependencies.makeSaleDraft(SaleDraftDestination(id: UUID(), saleID: original.id, mode: .editDraft))
        _ = try await draft.load()
        draft.presentGlobalDiscount()
        let destination = try #require(draft.discountDestination)
        let editor = dependencies.makeSaleDiscount(
            for: draft,
            destination: destination,
            locale: Locale(identifier: "es_ES")
        )
        #expect(editor.canEdit)
        draft.finishDiscount(destination.id)
        editor.discountText = "20"
        editor.requestApply()
        await editor.submit()
        #expect(editor.isUnavailable)
        #expect(!editor.hasAcceptedChange)
        #expect(try source.sale(id: original.id, in: ModelContext(container)) == original)
        #expect(try source.pendingOperations(in: ModelContext(container)).isEmpty)
        #expect(!draft.isClosed)
        draft.close()
    }
}

@MainActor
func globalEditorDraft() throws -> Sale {
    let line = try SaleLine.upcoming(
        id: SaleLineID(rawValue: viewModelUUID(8_301)),
        serviceID: ServiceID(rawValue: viewModelUUID(8_302)),
        serviceName: "Servicio con promoción",
        quantity: 1,
        unitPrice: Money(amount: 100, currency: .eur),
        taxRate: TaxRate(percentage: 21),
        discount: Discount(percentage: 10),
        linkedProductID: nil
    )
    return try Sale.draft(
        id: SaleID(rawValue: viewModelUUID(7_805)),
        clientID: nil,
        createdAt: Date(timeIntervalSince1970: 1_700_000_000),
        lines: [line]
    )
}

extension SaleGlobalDiscountCompositionTests {
    @Test
    func openingReviewDoesNotSubmitOrEnqueueTheDiscount() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let original = try globalEditorDraft()
        let source = SaleLocalDataSource()
        try source.upsert(original, in: ModelContext(container))
        let dependencies = AppDependencies.preview(modelContainer: container)
        let draft = dependencies.makeSaleDraft(SaleDraftDestination(id: UUID(), saleID: original.id, mode: .editDraft))
        _ = try await draft.load()
        draft.presentGlobalDiscount()
        let destination = try #require(draft.discountDestination)
        let editor = dependencies.makeSaleDiscount(for: draft, destination: destination, locale: .current)
        editor.discountText = "20"
        editor.requestApply()
        #expect(editor.requestID == nil)
        await editor.submit()
        #expect(draft.sale == original)
        #expect(try source.pendingOperations(in: ModelContext(container)).isEmpty)
        #expect(!editor.hasAcceptedChange)
        let first = try #require(editor.review)
        editor.cancelReview()
        #expect(editor.discountText == "20")
        editor.requestApply()
        editor.confirmReview(first.id)
        #expect(editor.requestID == nil)
        #expect(editor.review != nil)
        editor.discountText = "25"
        #expect(editor.review == nil)
        editor.close()
        #expect(try source.pendingOperations(in: ModelContext(container)).isEmpty)
        draft.close()
    }

    @Test(arguments: [false, true])
    func changingTheSaleRevokesAReviewEvenAfterConfirmation(_ confirmFirst: Bool) async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let original = try globalEditorDraft()
        try SaleLocalDataSource().upsert(original, in: ModelContext(container))
        let dependencies = AppDependencies.preview(modelContainer: container)
        let draft = dependencies.makeSaleDraft(SaleDraftDestination(id: UUID(), saleID: original.id, mode: .editDraft))
        _ = try await draft.load()
        draft.presentGlobalDiscount()
        let destination = try #require(draft.discountDestination)
        let editor = dependencies.makeSaleDiscount(for: draft, destination: destination, locale: .current)
        editor.discountText = "20"
        editor.requestApply()
        let review = try #require(editor.review)
        if confirmFirst {
            editor.confirmReview(review.id)
        }
        let line = try #require(original.lines.first)
        _ = try await draft.setQuantity(2, for: line.id)
        editor.confirmReview(review.id)
        await editor.submit()
        #expect(editor.isUnavailable)
        #expect(draft.sale?.globalDiscount == nil)
        #expect(draft.calculation?.total.amount == 180)
        draft.close()
    }

    @Test
    func monetaryPreviewRoundsEachLineBeforeAddingTheDiscounts() throws {
        let lines = try [1, 2].map { index in
            try SaleLine.upcoming(
                id: SaleLineID(rawValue: viewModelUUID(index)),
                serviceID: ServiceID(rawValue: viewModelUUID(102)),
                serviceName: "Corte",
                quantity: 1,
                unitPrice: Money(amount: viewModelDecimal("0.05"), currency: .eur),
                taxRate: TaxRate(percentage: 21),
                discount: nil,
                linkedProductID: nil
            )
        }
        let sale = try saleSelectionEmptyDraft().replacingDraft(clientID: nil, lines: lines)
        let review = try SaleDiscountReview(
            sale: sale,
            currency: .eur,
            target: .global,
            discount: Discount(percentage: 10)
        )
        #expect(try review.current.amount == viewModelDecimal("0.10"))
        #expect(try review.proposed.globalDiscountAmount.amount == viewModelDecimal("0.02"))
        #expect(try review.proposed.total.amount == viewModelDecimal("0.08"))
        #expect(review.line == nil)
    }
}
