import Foundation
import SwiftData
import Testing
@testable import FranAlonso

@MainActor
@Suite("Counter checkout", .timeLimit(.minutes(1)))
struct CounterCheckoutTests {
    @Test
    func emptyCounterPublishesItsFirstDraft() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.preview(modelContainer: container, profile: .counter)
        let board = dependencies.makeWorkday()
        let observation = Task { await board.load() }
        defer { observation.cancel() }
        for _ in 0..<10_000 {
            if board.state == .empty {
                break
            }
            await Task.yield()
        }
        try #require(board.checkoutSections?.isEmpty == true)
        board.beginCreatingSale()
        let destination = try #require(board.destination)
        let draft = dependencies.makeSaleDraft(destination)
        let accepted = try await draft.create()
        board.finishSession(destination.id)
        for _ in 0..<10_000 {
            if board.checkoutSections?.first?.id == .draft {
                break
            }
            await Task.yield()
        }
        let section = try #require(board.checkoutSections?.first)
        #expect(section.sales == [accepted])
        #expect(section.total(for: accepted) == nil)
        board.openSale(accepted.id)
        #expect(board.destination?.mode == .editDraft)
    }

    @Test
    func counterSeparatesUnpaidAndPaidOperationsWithoutIncludingHistory() async throws {
        let waiting = try viewModelSale(index: 1, stage: .awaitingPayment)
        let paid = try viewModelSale(index: 2, stage: .awaitingDocument)
        let draft = try viewModelSale(index: 3)
        let working = try viewModelSale(index: 4, stage: .inProgress)
        let closed = try viewModelSale(index: 5, stage: .closed)
        let repository = InMemorySaleRepository(sales: [paid, closed, draft, waiting, working])
        let board = WorkdayViewModel(observe: ObserveSalesUseCase(repository: repository), isCounter: true)
        await board.load()
        let sections = try #require(board.checkoutSections)
        #expect(sections.map(\.id) == [.payment, .working, .draft, .document])
        #expect(sections.flatMap(\.sales) == [waiting, working, draft, paid])
        board.openSale(paid.id)
        #expect(board.destination?.mode == .operate)
        board.close()
        #expect(board.checkoutSections == nil)
        let integrated = WorkdayViewModel(observe: ObserveSalesUseCase(repository: repository))
        await integrated.load()
        #expect(integrated.checkoutSections == nil)
    }

    @Test(arguments: [PaymentMethod.cash, .card])
    func professionalRequiresReviewAndDoesNotConsumeStock(_ method: PaymentMethod) async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        let draft = try await start(dependencies, services: [cut()], in: container)
        #expect(try draft.calculation?.total.amount == viewModelDecimal("24.20"))
        draft.selectPaymentMethod(method)
        #expect(try await !draft.preparePayment())
        let review = try #require(draft.stockConfirmation)
        #expect(review.review?.hasDiscounts == false)
        draft.cancelPaymentConfirmation(review.id)
        #expect(!draft.confirmPayment(review.id))
        #expect(draft.sale?.status == .awaitingPayment)
        let paid = try await pay(draft, method: method)
        #expect(paid.clientID == nil)
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<StockMovementModel>()) == 0)
    }

    @Test
    func insufficientStockAllowsAReviewedPaymentAfterChangingMethod() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        let stock = try saleStockRepository(in: container)
        let product = try makeService(
            name: "Brisa",
            type: .product,
            linkedProductID: saleStockProductID(1).rawValue,
            discountPercentage: nil
        )
        let draft = try await start(dependencies, services: [product], in: container)
        draft.selectPaymentMethod(.cash)
        #expect(try await !draft.preparePayment())
        let old = try #require(draft.stockConfirmation)
        #expect(old.stockMessage != nil)
        draft.cancelPaymentConfirmation(old.id)
        draft.selectPaymentMethod(.card)
        #expect(try await !draft.preparePayment())
        let current = try #require(draft.stockConfirmation)
        #expect(!draft.confirmPayment(old.id))
        #expect(current.review?.method == .card)
        #expect(current.warnings.first?.projectedQuantity == -1)
        #expect(try await stock.quantity(for: saleStockProductID(1)) == 0)
        #expect(draft.confirmPayment(current.id))
        _ = try await draft.registerPreparedPayment()
        #expect(try await stock.quantity(for: saleStockProductID(1)) == -1)
    }

    @Test
    func clearingPaymentSelectionAndReviewingNeverRegistersAPayment() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        let draft = try await start(dependencies, services: [cut()], in: container)
        let original = try #require(draft.sale)
        #expect(draft.selectedPaymentMethod == nil)
        #expect(!draft.canRegisterPayment)
        draft.selectPaymentMethod(.card)
        #expect(draft.canRegisterPayment)
        draft.selectPaymentMethod(nil)
        #expect(!draft.canRegisterPayment)
        await #expect(throws: SaleDraftViewModelError.invalidMode) {
            try await draft.preparePayment()
        }
        draft.selectPaymentMethod(.cash)
        #expect(try await !draft.preparePayment())
        let review = try #require(draft.stockConfirmation)
        #expect(review.review?.method == .cash)
        draft.selectPaymentMethod(.card)
        #expect(draft.selectedPaymentMethod == .cash)
        #expect(!draft.canRegisterPayment)
        draft.cancelPaymentConfirmation(review.id)
        draft.selectPaymentMethod(nil)
        #expect(!draft.confirmPayment(review.id))
        #expect(!draft.canRegisterPayment)
        #expect(draft.sale == original)
        #expect(try SaleLocalDataSource().sale(id: original.id, in: ModelContext(container)) == original)
    }

    @Test(arguments: [false, true])
    func mixedTicketThenProductInvoice(withDiscounts: Bool) async throws {
        try await withAuthorizedDocumentRoot { root in
            let container = try ModelContainer.inMemory(for: .franAlonso)
            let runtime = AppRuntime(
                modelContainer: container,
                environment: .develop,
                makeAuthenticationRootViewModel: { _ in root }
            )
            runtime.activateAuthentication(firebaseIsConfigured: true)
            let dependencies = runtime.dependencies
            let stock = try saleStockRepository(in: container)
            let id = StockMovementID(rawValue: viewModelUUID(204))
            let receipt = try StockMovement(
                id: id,
                productID: saleStockProductID(1),
                quantityDelta: 5,
                reason: "Test",
                occurredAt: Date(timeIntervalSinceReferenceDate: 100),
                origin: .manual(reference: id)
            )
            _ = try StockLocalDataSource().append(receipt, in: ModelContext(container))
            let shampoo = try makeService(
                id: viewModelUUID(205),
                name: "Brisa 250 ml",
                type: .product,
                linkedProductID: saleStockProductID(1).rawValue,
                priceAmount: 15.50,
                discountPercentage: nil
            )
            let mixed = try await start(
                dependencies,
                services: [cut(), shampoo],
                in: container,
                withDiscounts: withDiscounts
            )
            #expect(try mixed.calculation?.total.amount == viewModelDecimal(withDiscounts ? "30.52" : "39.70"))
            #expect(try mixed.calculation?.taxAmount.amount == viewModelDecimal(withDiscounts ? "5.30" : "6.89"))
            if withDiscounts {
                mixed.selectPaymentMethod(.cash)
                #expect(try await !mixed.preparePayment())
                let confirmation = try #require(mixed.stockConfirmation)
                let review = try #require(confirmation.review)
                let product = try #require(review.lines.first { $0.linkedProductID != nil })
                let service = try #require(review.lines.first { $0.linkedProductID == nil })
                #expect(try review.amounts(for: service.id)?.total.amount == viewModelDecimal("19.36"))
                #expect(try review.amounts(for: product.id)?.total.amount == viewModelDecimal("11.16"))
                #expect(try review.calculation.discountAmount.amount == viewModelDecimal("9.18"))
                mixed.cancelPaymentConfirmation(confirmation.id)
                #expect(!mixed.confirmPayment(confirmation.id))
            }
            #expect(try await stock.quantity(for: saleStockProductID(1)) == 5)
            let original = try #require(mixed.sale)
            let first = try await pay(mixed, method: .cash)
            guard case let .awaitingDocument(paymentID, method, paidAt) = first.status else {
                Issue.record("Missing payment")
                return
            }
            let replay = try await dependencies.registerSalePayment(
                original,
                id: paymentID,
                method: method,
                paidAt: paidAt
            )
            #expect(replay == first)
            try await prepare(
                .ticket,
                for: mixed,
                using: dependencies,
                in: container
            )
            #expect(try await stock.quantity(for: saleStockProductID(1)) == 4)

            let products = try await start(
                dependencies,
                services: [shampoo],
                in: container,
                doubleFirst: true
            )
            #expect(products.calculation?.total.amount == 31)
            #expect(try products.calculation?.taxAmount.amount == viewModelDecimal("5.38"))
            _ = try await pay(products, method: .card)
            try await prepare(
                .invoice,
                for: products,
                using: dependencies,
                in: container
            )
            #expect(try await stock.quantity(for: saleStockProductID(1)) == 2)
            let context = ModelContext(container)
            let sales = try SaleLocalDataSource().fetchAll(in: context)
            #expect(sales.count == 2)
            #expect(sales.allSatisfy { $0.clientID == nil })
            #expect(WorkdaySalesPolicy()(sales).awaitingClosure.count == 2)
            #expect(try context.fetchCount(FetchDescriptor<ClientModel>()) == 0)
            #expect(try context.fetchCount(FetchDescriptor<StockMovementModel>()) == 3)
        }
    }

    @Test
    func savedRequestCannotStartUnavailableGeneration() async throws {
        try await withAuthorizedDocumentRoot { root in
            let container = try ModelContainer.inMemory(for: .franAlonso)
            let runtime = AppRuntime(
                modelContainer: container,
                environment: .develop,
                makeAuthenticationRootViewModel: { _ in root }
            )
            runtime.activateAuthentication(firebaseIsConfigured: true)
            let sale = try viewModelSale(stage: .awaitingDocument)
            try SaleLocalDataSource().upsert(sale, in: ModelContext(container))
            let destination = SaleDraftDestination(id: viewModelUUID(206), saleID: sale.id, mode: .operate)
            let draft = runtime.dependencies.makeSaleDraft(destination)
            _ = try await draft.load()
            try await prepare(
                .ticket,
                for: draft,
                using: runtime.dependencies,
                in: container
            )
        }
    }

    @Test
    func failedPreparationShowsErrorAndRetainsFiscalEditsForRetry() async throws {
        let container = try BillingMaterializationPersistenceFixtures.container()
        let gate = BillingMaterializationSaveGate(failingSave: 1)
        let local = DefaultBillingDocumentLocalRepository(
            persistence: BillingDocumentPersistenceActor(
                modelContainer: container,
                saveChanges: { try gate.save($0) }
            ),
            access: billingStorageAccess(principalID: "principal-A")
        )
        let authority = BillingMaterializationAuthority()
        let engine = BillingMaterializationPipelineFixtures.engine(
            local: local,
            authority: authority,
            renderer: BillingMaterializationRenderer(),
            storage: InMemoryBillingDocumentPDFStorageRepository()
        )
        let form = BillingViewModel(
            sale: try billingRenderingDocument().request.sale,
            reserve: ReserveBillingDocumentUseCase(repository: authority),
            materialize: engine,
            preparationOnly: true
        )
        try await form.load()
        form.selectKind(.invoice)
        for field in BillingFiscalField.allCases {
            form.updateField(field, value: BillingPreviewFixtures.standard.input[field])
        }
        form.requestPreparation()
        await form.performRequestedOperation(in: container.mainContext)
        #expect(form.operationFailed)
        #expect(form.showsPreparationFailure)
        #expect(form.request == nil)
        #expect(form.isEditing)
        #expect(form.progressMessage == form.operationErrorMessage)
        #expect(form.fieldValue(.postalCode) == BillingPreviewFixtures.standard.input.postalCode)
        form.requestPreparation()
        await form.performRequestedOperation(in: container.mainContext)
        #expect(!form.operationFailed)
        #expect(!form.showsPreparationFailure)
        #expect(form.request?.kind == .invoice)
        #expect(await authority.requests.isEmpty)
    }

    @Test
    func reviewExplainsBothDiscountsWithoutChangingTheCapturedPrice() async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        var original = try globalEditorDraft()
        original = try SaleDraftEditingPolicy().settingGlobalDiscount(Discount(percentage: 20), in: original)
        try SaleLocalDataSource().upsert(original, in: ModelContext(container))
        let draft = dependencies.makeSaleDraft(SaleDraftDestination(id: UUID(), saleID: original.id, mode: .editDraft))
        _ = try await draft.load()
        let line = try #require(original.lines.first)
        _ = try await draft.advance(.start)
        _ = try await draft.advance(.startLine(line.id))
        _ = try await draft.advance(.completeLine(line.id))
        draft.selectPaymentMethod(.card)
        #expect(try await !draft.preparePayment())
        let confirmation = try #require(draft.stockConfirmation)
        let review = try #require(confirmation.review)
        #expect(review.lines.first?.unitPrice.amount == 100)
        #expect(review.hasDiscounts)
        #expect(review.globalDiscount?.percentage == 20)
        #expect(review.calculation.lineDiscountAmount.amount == 10)
        #expect(review.calculation.globalDiscountAmount.amount == 18)
        #expect(review.amounts(for: line.id)?.total.amount == 72)
        #expect(review.total.amount == 72)
        draft.cancelPaymentConfirmation(confirmation.id)
        #expect(draft.sale?.status == .awaitingPayment)
        let paid = try await pay(draft, method: .card)
        #expect(paid.lines == review.lines)
        #expect(paid.globalDiscount == original.globalDiscount)
        #expect(draft.calculation == review.calculation)
    }

    @Test(arguments: [0, 1])
    func explicitAndRoundedZeroRemainVisibleInPayment(_ percent: Int) async throws {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        let dependencies = AppDependencies.live(modelContainer: container)
        let price = try viewModelDecimal("0.05")
        let service = try makeService(name: "Muestra", priceAmount: price, discountPercentage: Decimal(percent))
        let draft = try await start(dependencies, services: [service], in: container)
        draft.selectPaymentMethod(.cash)
        #expect(try await !draft.preparePayment())
        let review = try #require(draft.stockConfirmation?.review)
        #expect(review.hasDiscounts)
        #expect(review.lines.first?.discount?.percentage == Decimal(percent))
        #expect(review.calculation.discountAmount.amount == 0)
        #expect(review.total.amount == price)
    }

    private func cut() throws -> Service {
        try makeService(name: "Corte", priceAmount: viewModelDecimal("24.20"), discountPercentage: nil)
    }

    private func start(
        _ dependencies: AppDependencies,
        services: [Service],
        in container: ModelContainer,
        doubleFirst: Bool = false,
        withDiscounts: Bool = false
    ) async throws -> SaleDraftViewModel {
        let workday = dependencies.makeWorkday()
        workday.beginCreatingSale()
        let draft = dependencies.makeSaleDraft(try #require(workday.destination))
        _ = try await draft.create()
        for service in services {
            try ServiceLocalDataSource().upsert(service, in: ModelContext(container))
            draft.presentServicePicker()
            let destination = try #require(draft.servicePickerDestination)
            let picker = dependencies.makeSaleServicePicker(for: draft)
            let task = Task { await picker.loadCatalogue() }
            defer { task.cancel() }
            for _ in 0..<10_000 {
                if picker.canSelectServices {
                    break
                }
                await Task.yield()
            }
            try #require(picker.canSelectServices)
            picker.requestSelection(id: service.id)
            await picker.submitSelection()
            try #require(picker.hasAcceptedSelection)
            draft.finishServicePicker(destination.id)
        }
        if doubleFirst {
            let line = try #require(draft.sale?.lines.first)
            _ = try await draft.increaseQuantity(for: line.id)
        }
        if withDiscounts {
            let product = try #require(draft.sale?.lines.first { $0.linkedProductID != nil })
            draft.presentLineDiscount(for: product.id)
            try await reviewAndApply("10", to: draft, using: dependencies)
            #expect(try draft.calculation?.total.amount == viewModelDecimal("38.15"))
            draft.presentGlobalDiscount()
            try await reviewAndApply("20", to: draft, using: dependencies)
            #expect(try draft.calculation?.globalDiscountAmount.amount == viewModelDecimal("7.63"))
        }
        #expect(!draft.canRegisterPayment)
        let started = try await draft.advance(.start)
        for line in started.lines {
            _ = try await draft.advance(.startLine(line.id))
            _ = try await draft.advance(.completeLine(line.id))
        }
        #expect(draft.sale?.status == .awaitingPayment)
        return draft
    }

    private func reviewAndApply(
        _ percentage: String,
        to draft: SaleDraftViewModel,
        using dependencies: AppDependencies
    ) async throws {
        let destination = try #require(draft.discountDestination)
        let editor = dependencies.makeSaleDiscount(for: draft, destination: destination, locale: .current)
        let original = draft.sale
        editor.discountText = percentage
        editor.requestApply()
        let review = try #require(editor.review)
        #expect(draft.sale == original)
        editor.confirmReview(review.id)
        await editor.submit()
        try #require(editor.hasAcceptedChange)
        #expect(draft.calculation == review.proposed)
        draft.finishDiscount(destination.id)
    }

    private func pay(_ draft: SaleDraftViewModel, method: PaymentMethod) async throws -> Sale {
        draft.selectPaymentMethod(method)
        #expect(try await !draft.preparePayment())
        let review = try #require(draft.stockConfirmation)
        let snapshot = try #require(review.review)
        #expect(snapshot.method == method)
        #expect(snapshot.lines == draft.sale?.lines)
        #expect(snapshot.total == draft.calculation?.total)
        #expect(review.stockMessage == nil)
        #expect(draft.confirmPayment(review.id))
        #expect(!draft.confirmPayment(review.id))
        let paid = try await draft.registerPreparedPayment()
        #expect(!draft.canRegisterPayment)
        #expect(draft.canSelectBilling)
        #expect(draft.prioritizesCheckout)
        #expect(draft.checkoutMethod != nil)
        return paid
    }

    private func prepare(
        _ kind: BillingDocumentKind,
        for draft: SaleDraftViewModel,
        using dependencies: AppDependencies,
        in container: ModelContainer
    ) async throws {
        draft.presentBilling()
        let destination = try #require(draft.billingDestination)
        let form = dependencies.makeBilling(draft, destination)
        await form.performRequestedOperation(in: container.mainContext)
        form.selectKind(kind)
        if kind == .invoice {
            form.requestPreparation()
            await form.performRequestedOperation(in: container.mainContext)
            #expect(form.request == nil)
            #expect(form.isEditing)
            for field in BillingFiscalField.allCases {
                form.updateField(field, value: BillingPreviewFixtures.standard.input[field])
            }
            form.updateField(.postalCode, value: "01234")
        }
        form.requestPreparation()
        await form.performRequestedOperation(in: container.mainContext)
        let request = try #require(form.request)
        #expect(request.kind == kind)
        if kind == .invoice {
            #expect(request.fiscalRecipient?.input.postalCode == "01234")
        } else {
            #expect(request.fiscalRecipient == nil)
        }
        #expect(form.preparationOnly)
        #expect(!form.canGenerate)
        #expect(!form.showsDeliveryActions)
        form.requestGeneration()
        #expect(form.operationRequest == nil)
        await #expect(throws: BillingDocumentReservationError.unavailable) {
            _ = try await form.materialize()
        }
        #expect(form.failure == nil)
        #expect(form.progressMessage == LocalizedStringResource("checkout.document.pending"))
        form.close()
        draft.finishBilling(destination.id)
        draft.presentBilling()
        let reopened = dependencies.makeBilling(draft, try #require(draft.billingDestination))
        await reopened.performRequestedOperation(in: container.mainContext)
        #expect(reopened.request == request)
        #expect(reopened.document == nil)
        #expect(reopened.failure == nil)
    }
}
