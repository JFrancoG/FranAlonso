import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@MainActor
@Suite("Checkout dictation", .timeLimit(.minutes(1)))
struct CheckoutDictationTests {
    @Test
    func ticketNeverAcceptsRecipientAndInvoiceRequiresExplicitFields() async throws {
        let billing = try invoiceForm()
        let target: any FormDictationTarget = billing
        #expect(target.dictationContext == nil)
        billing.selectKind(.invoice)
        billing.updateField(.taxIdentifier, value: "DEMO")
        let sheet = try await review(target)
        #expect(!sheet.canApply)
        #expect(!sheet.apply())
        #expect(billing.fieldValue(.taxIdentifier) == "DEMO")
        #expect(billing.request == nil)
    }

    @Test
    func counterNeedsExplicitChoiceBeforeAddingAnything() async throws {
        try await withSelector { draft, picker in
            let target: any FormDictationTarget = picker
            let sheet = try await review(target)
            #expect(!sheet.canApply)
            #expect(!sheet.apply())
            #expect(draft.sale?.lines.isEmpty == true)
        }
    }

    @Test
    func repeatedShortTakesKeepEarlierCorrectionsAndInvalidateStaleWork() async throws {
        let billing = try invoiceForm()
        billing.selectKind(.invoice)
        let first = try await review(billing)
        first.selectField(.displayName, included: true)
        first.selectField(.taxIdentifier, included: true)
        #expect(first.apply())
        #expect(!first.apply())
        #expect(billing.fieldValue(.displayName) == "Estudio Ejemplo")
        #expect(billing.fieldValue(.taxIdentifier) == "DEMO-ID")
        #expect(billing.fieldValue(.postalCode).isEmpty)
        let stale = try await review(billing)
        stale.selectField(.taxIdentifier, included: true)
        billing.updateField(.taxIdentifier, value: "DEMO-IX")
        #expect(!stale.apply())
        #expect(stale.state == .failed(.changed))
        let second = try await review(billing)
        second.selectField(.postalCode, included: true)
        #expect(second.apply())
        #expect(billing.fieldValue(.postalCode) == "01001")
        #expect(billing.fieldValue(.taxIdentifier) == "DEMO-IX")
        #expect(billing.request == nil)
        #expect(billing.prepareSelection() == nil)
        #expect(billing.formIssue == .required(.streetLine))
        let third = try await review(billing)
        for field in [BillingFiscalField.streetLine, .city, .province] {
            third.selectField(field, included: true)
        }
        #expect(third.apply())
        let prepared = try #require(billing.prepareSelection())
        #expect(prepared.fiscalRecipient?.input.postalCode == "01001")
        #expect(prepared.fiscalRecipient?.input.taxIdentifier == "DEMO-IX")
        #expect(billing.dictationContext == nil)
        #expect(!billing.canReserve)
    }

    @Test
    func switchingFamilyClosingOrInterruptingDiscardsPendingValues() async throws {
        let billing = try invoiceForm()
        billing.selectKind(.invoice)
        let sheet = try await review(billing)
        sheet.selectField(.city, included: true)
        billing.selectKind(.ticket)
        billing.selectKind(.invoice)
        #expect(!sheet.apply())
        let second = try await review(billing)
        second.selectField(.city, included: true)
        second.interrupt()
        #expect(second.chosenFields.isEmpty)
        #expect(second.proposal == nil)
        #expect(!second.apply())
        #expect(billing.fieldValue(.city).isEmpty)
        let last = try await review(billing)
        last.selectField(.city, included: true)
        billing.close()
        #expect(!last.apply())
        #expect(billing.dictationContext == nil)
    }

    @Test
    func quantityStepsUseCurrentValuesAndNeverCommitTheProposal() async throws {
        try await withSelector { draft, picker in
            let context = try #require(picker.dictationContext)
            let proposal = DictationProposal(concepts: [
                DictatedConcept(name: "corte", quantity: 1),
                DictatedConcept(name: "champú", quantity: 99)
            ])
            try #require(picker.applyDictation(proposal, to: context))
            #expect(!picker.canDecreaseQuantity(for: 0))
            #expect(!picker.canIncreaseQuantity(for: 1))
            picker.decreaseQuantity(for: 0)
            picker.increaseQuantity(for: 1)
            picker.increaseQuantity(for: -1)
            picker.decreaseQuantity(for: 2)
            #expect(picker.choices.map(\.quantity) == [1, 99])

            picker.increaseQuantity(for: 0)
            picker.increaseQuantity(for: 0)
            picker.decreaseQuantity(for: 1)
            #expect(picker.choices.map(\.quantity) == [3, 98])
            #expect(picker.canDecreaseQuantity(for: 0))
            #expect(picker.canIncreaseQuantity(for: 1))
            #expect(!picker.canSubmitChoices)
            picker.discardChoices()
            picker.increaseQuantity(for: 0)
            #expect(picker.choices.isEmpty)
            #expect(!picker.canIncreaseQuantity(for: 0))
            #expect(draft.sale?.lines.isEmpty == true)
        }
    }

    @Test
    func selectedSearchRequiresMatchAndOneExplicitWrite() async throws {
        try await withSelector { draft, picker in
            let sheet = try await review(picker)
            sheet.selectConcept(0, included: true)
            sheet.selectConcept(1, included: true)
            sheet.selectConcept(1, included: false)
            #expect(sheet.apply())
            try #require(picker.choices.count == 1)
            #expect(!picker.canSubmitChoices)
            picker.requestChoices()
            let cut = try #require(picker.matches(for: picker.choices[0]).first)
            picker.select(cut, for: 0)
            picker.setQuantity(2, for: 0)
            picker.search("ausente", for: 0)
            #expect(!picker.canSubmitChoices)
            #expect(picker.matches(for: picker.choices[0]).isEmpty)
            picker.search("Cór", for: 0)
            picker.select(cut, for: 0)
            picker.requestSelection(id: cut.id)
            #expect(picker.selectionRequestID == nil)
            picker.requestChoices()
            picker.requestChoices()
            #expect(draft.sale?.lines.isEmpty == true)
            await picker.submitSelection()
            await picker.submitSelection()
            #expect(draft.sale?.lines.count == 1)
            #expect(draft.sale?.lines.first?.quantity == 2)
            #expect(draft.sale?.lines.first?.unitPrice == cut.price)
            #expect(draft.sale?.status == .draft)
            #expect(picker.dictationContext == nil)
        }
    }

    @Test
    func discardAndExpiredParentCannotAdd() async throws {
        try await withSelector { draft, picker in
            let first = try await review(picker)
            first.selectConcept(0, included: true)
            #expect(first.apply())
            picker.discardChoices()
            #expect(picker.choices.isEmpty)
            let second = try await review(picker)
            second.selectConcept(0, included: true)
            draft.finishServicePicker(try #require(draft.servicePickerDestination?.id))
            draft.presentServicePicker()
            #expect(!second.apply())
            #expect(draft.sale?.lines.isEmpty == true)
        }
    }

    @Test(arguments: [true, false])
    func atomicMixedRetryRequiresUnchangedCatalogue(_ revise: Bool) async throws {
        let original = try saleSelectionEmptyDraft()
        let sales = SaleSelectionControlledRepository(sales: [original])
        let draft = saleSelectionDraft(repository: sales)
        _ = try await draft.load()
        let cut = try makeService(name: "Corte", priceAmount: 24.20, discountPercentage: nil)
        let shampoo = try makeService(
            id: viewModelUUID(2041),
            name: "Champú Brisa 250 ml",
            type: .product,
            linkedProductID: viewModelUUID(2042),
            priceAmount: 15.50,
            discountPercentage: nil
        )
        let other = try makeService(id: viewModelUUID(2043), name: "Champú Brisa 2500 ml")
        let services = InMemoryServiceRepository(services: [cut, shampoo, other])
        let picker = SaleServicePickerViewModel(
            picker: ServicePickerViewModel(observeServices: ObserveServicesUseCase(repository: services)),
            canAdd: { draft.canAddServices },
            canReview: { true },
            addLines: { lines in _ = try await draft.addLines(lines) }
        )
        await picker.loadCatalogue()
        let sheet = try await review(picker)
        sheet.selectConcept(1, included: true)
        sheet.selectConcept(0, included: true)
        try #require(sheet.apply())
        try #require(picker.choices.count == 2)
        #expect(picker.matches(for: picker.choices[1]) == [shampoo])
        picker.select(cut, for: 0)
        #expect(!picker.canSubmitChoices)
        picker.select(shampoo, for: 1)
        await sales.failNextUpdate()
        picker.requestChoices()
        await picker.submitSelection()
        #expect(picker.hasSelectionError)
        #expect(try await sales.sale(id: original.id) == original)
        if revise {
            try await services.saveService(makeService(name: "Corte", priceAmount: 50))
            await picker.loadCatalogue()
        }
        picker.retrySelection()
        await picker.submitSelection()
        let attempts = await sales.updateAttempts
        #expect(attempts.count == (revise ? 1 : 2))
        #expect(attempts.first == attempts.last)
        if revise {
            #expect(!picker.canSubmitChoices)
            #expect(draft.sale == original)
        } else {
            #expect(draft.sale?.lines.map(\.quantity) == [1, 2])
            #expect(draft.sale?.lines.last?.linkedProductID == shampoo.linkedProductID)
            #expect(draft.calculation?.total.amount == 55.20)
        }
    }

    @Test
    func identicalOffersCannotBeChosenAndStaleTermsCannotReachSubmission() async throws {
        let first = try makeService(name: "Corte")
        let same = try makeService(id: viewModelUUID(2044), name: "Corte")
        let services = InMemoryServiceRepository(services: [first, same])
        let picker = SaleServicePickerViewModel(
            picker: ServicePickerViewModel(observeServices: ObserveServicesUseCase(repository: services)),
            canAdd: { true },
            canReview: { true },
            addLines: { _ in Issue.record("Unexpected write") }
        )
        await picker.loadCatalogue()
        let sheet = try await review(picker)
        sheet.selectConcept(0, included: true)
        try #require(sheet.apply())
        picker.select(first, for: 0)
        #expect(!picker.canSubmitChoices)
        try await services.saveService(makeService(id: viewModelUUID(2044), name: "Corte largo"))
        await picker.loadCatalogue()
        picker.select(first, for: 0)
        try #require(picker.canSubmitChoices)
        picker.requestChoices()
        try await services.saveService(makeService(name: "Corte", priceAmount: 99))
        await picker.loadCatalogue()
        await picker.submitSelection()
        #expect(picker.isSelectionUnavailable)
        #expect(!picker.canSubmitChoices)
        picker.discardChoices()
        picker.close()
        #expect(picker.dictationContext == nil)
    }

    @Test(arguments: [true, false])
    func interruptedCataloguePreservesChoicesUntilReloadOrDiscard(_ fails: Bool) async throws {
        let cut = try makeService(name: "Corte")
        let stream = AsyncThrowingStream<[Service], any Error>.makeStream()
        let started = AsyncStream<Void>.makeStream()
        let services = ServiceListStreamStub(first: stream.stream, started: started.continuation, current: [cut])
        let picker = SaleServicePickerViewModel(
            picker: ServicePickerViewModel(observeServices: ObserveServicesUseCase(repository: services)),
            canAdd: { true },
            canReview: { true },
            addLines: { _ in Issue.record("Unexpected write") }
        )
        let task = Task { await picker.loadCatalogue() }
        defer {
            task.cancel()
            started.continuation.finish()
            stream.continuation.finish()
        }
        stream.continuation.yield([cut])
        for _ in 0..<10_000 {
            if picker.canSelectServices { break }
            await Task.yield()
        }
        let sheet = try await review(picker)
        sheet.selectConcept(0, included: true)
        try #require(sheet.apply())
        picker.select(cut, for: 0)
        if fails {
            stream.continuation.finish(throwing: ServiceError.persistenceUnavailable)
        } else {
            stream.continuation.yield([])
            stream.continuation.finish()
        }
        await task.value
        #expect(picker.picker.state == (fails ? .failed : .empty))
        #expect(!picker.canEditChoices)
        #expect(!picker.canSubmitChoices)
        picker.setQuantity(5, for: 0)
        #expect(picker.choices.first?.quantity == 1)
        picker.reloadCatalogue()
        await picker.loadCatalogue()
        #expect(picker.canEditChoices)
        #expect(picker.canSubmitChoices)
        picker.discardChoices()
        #expect(picker.choices.isEmpty)
    }

    private func invoiceForm() throws -> BillingViewModel<UnavailableBillingDocumentReservationRepository> {
        BillingViewModel(
            sale: try viewModelSale(stage: .awaitingDocument),
            reserve: ReserveBillingDocumentUseCase(repository: UnavailableBillingDocumentReservationRepository()),
            preparationOnly: true
        )
    }

    private func review(_ target: any FormDictationTarget) async throws -> FormDictationViewModel {
        let sheet = FormDictationViewModel(
            target: target,
            context: try #require(target.dictationContext),
            capabilities: FormDictationPreview.samples,
            locale: Locale(identifier: "es_ES")
        )
        sheet.start()
        await sheet.perform(sheet.work)
        sheet.stop()
        await sheet.perform(sheet.work)
        try #require(sheet.state == .review)
        return sheet
    }

    private func withSelector(
        _ run: (SaleDraftViewModel, SaleServicePickerViewModel) async throws -> Void
    ) async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        let board = dependencies.makeWorkday()
        board.beginCreatingSale()
        let draft = dependencies.makeSaleDraft(try #require(board.destination))
        _ = try await draft.create()
        try ServiceLocalDataSource().upsert(makeService(name: "Corte"), in: ModelContext(container))
        draft.presentServicePicker()
        let picker = dependencies.makeSaleServicePicker(for: draft)
        let task = Task { await picker.loadCatalogue() }
        defer { task.cancel() }
        for _ in 0..<10_000 {
            if picker.canSelectServices { break }
            await Task.yield()
        }
        try #require(picker.canSelectServices)
        try await run(draft, picker)
    }
}
