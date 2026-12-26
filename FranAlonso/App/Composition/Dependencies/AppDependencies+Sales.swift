import Foundation

extension AppDependencies {
    /// Historical screens observe the same local source without obtaining draft/payment mutation capabilities.
    static func salesHistoryFactory(
        saleRepository: any SaleRepository,
        getClient: GetClientUseCase?
    ) -> SalesHistoryFactory {
        {
            SalesHistoryViewModel(observe: ObserveSalesUseCase(repository: saleRepository), getClient: getClient)
        }
    }

    /// Creates an independent live terminal inspection for each presentation identity.
    static func saleDetailFactory(
        saleRepository: any SaleRepository,
        getClient: GetClientUseCase?,
        billing: BillingDocumentComposition? = nil
    ) -> SaleDetailFactory {
        { destination in
            SaleDetailViewModel(
                destination: destination,
                observe: ObserveSalesUseCase(repository: saleRepository),
                getClient: getClient,
                makeArchive: billing?.archive
            )
        }
    }

    /// Applies an editor's frozen percentage through the parent's retained draft acceptance capability.
    /// Ending either presentation revokes the capability without creating another sale Store.
    @MainActor
    func makeSaleDiscount(
        for draft: SaleDraftViewModel,
        destination: SaleDiscountDestination,
        locale: Locale
    ) -> SaleDiscountViewModel {
        let openingSale = draft.sale
        let currency = draft.calculation?.total.currency
        let target: SaleDiscountViewModel.Target
        let discount: Discount?
        switch destination.target {
        case let .line(id):
            let line = draft.sale?.lines.first { $0.id == id }
            target = .line(serviceName: line?.serviceName ?? "")
            discount = line?.discount
        case .global:
            target = .global
            discount = draft.sale?.globalDiscount?.discount
        }
        return SaleDiscountViewModel(
            target: target,
            discount: discount,
            locale: locale,
            makeReview: { discount in
                guard let openingSale, let currency else { throw SaleDraftStoreError.noDraft }
                return try SaleDiscountReview(
                    sale: openingSale,
                    currency: currency,
                    target: destination.target,
                    discount: discount
                )
            },
            canEdit: {
                guard draft.discountDestination == destination, draft.sale == openingSale else { return false }
                switch destination.target {
                case let .line(id): return draft.canEditDiscount(for: id)
                case .global: return draft.canEditGlobalDiscount
                }
            },
            apply: { discount in
                switch destination.target {
                case let .line(id):
                    _ = try await draft.setDiscount(discount, for: id)
                case .global:
                    _ = try await draft.setGlobalDiscount(discount)
                }
            }
        )
    }

    /// Shares the local catalogue and accepts captured lines through the parent's single retained Store.
    /// Closing the selector invalidates only its presentation; it never closes or discards the parent draft.
    @MainActor
    func makeSaleServicePicker(for draft: SaleDraftViewModel) -> SaleServicePickerViewModel {
        makeSaleServicePicker(for: draft, categories: nil)
    }

    @MainActor
    func makeSaleServicePicker(
        for draft: SaleDraftViewModel,
        categories: CatalogueCategoryStore?
    ) -> SaleServicePickerViewModel {
        let openingSale = draft.sale
        let selector = draft.servicePickerDestination?.id
        return SaleServicePickerViewModel(
            picker: ServicePickerViewModel(observeServices: observeServices, categories: categories),
            canAdd: { draft.canAddServices },
            canReview: {
                draft.isCounter && selector != nil && draft.servicePickerDestination?.id == selector
                    && openingSale == draft.sale
            },
            addLines: { lines in
                _ = try await draft.addLines(lines)
            }
        )
    }

    /// Supplies caller-owned observations and client labels over the same local source as draft acceptance.
    static func workdayFactory(
        saleRepository: any SaleRepository,
        getClient: GetClientUseCase?,
        isCounter: Bool
    ) -> WorkdayFactory {
        {
            WorkdayViewModel(
                observe: ObserveSalesUseCase(repository: saleRepository),
                getClient: getClient,
                isCounter: isCounter
            )
        }
    }

    /// Creates one independent Store per presentation; identity and creation time stay fixed across retries.
    /// Inspection reads and accepted edits share the existing repository and observation signal.
    static func saleDraftFactory(
        saleRepository: any SaleRepository,
        getClient: GetClientUseCase?,
        stockRepository: (any StockRepository)?,
        isCounter: Bool
    ) -> SaleDraftFactory {
        { destination in
            SaleDraftViewModel(
                destination: destination,
                createdAt: Date(),
                currency: .eur,
                create: CreateSaleDraftUseCase(repository: saleRepository),
                getDraft: GetSaleDraftUseCase(repository: saleRepository),
                update: UpdateSaleDraftUseCase(repository: saleRepository),
                discard: DiscardSaleDraftUseCase(repository: saleRepository),
                getSale: GetSaleUseCase(repository: saleRepository),
                getClient: getClient,
                getStock: stockRepository.map { GetSaleStockQuantitiesUseCase(repository: $0) },
                advance: AdvanceSaleUseCase(repository: saleRepository),
                registerPayment: RegisterSalePaymentUseCase(repository: saleRepository),
                isCounter: isCounter
            )
        }
    }
}
