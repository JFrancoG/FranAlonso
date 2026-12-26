/// Observes current physical units without a minimum or a replenishment rule.
/// The ledger owns invalidation and cancellation. A missing product or a read error never implies zero.
struct ObserveProductQuantityUseCase {
    let repository: any StockRepository

    func callAsFunction(for id: ProductID) async -> AsyncThrowingStream<Int, any Error> {
        await repository.observeQuantity(for: id)
    }
}
