import Foundation
import Observation

/// Owns the current balance of one mounted inventory row, independently of catalogue availability.
@Observable
@MainActor
final class ProductBalanceViewModel {
    enum State: Equatable {
        case loading
        case loaded(Int)
        case failed
    }

    private(set) var state: State = .loading

    @ObservationIgnored private var generation = UUID()

    /// An empty observation is unavailable. Replacing or cancelling the task invalidates its last value.
    func load(for id: ProductID, observe: ObserveProductQuantityUseCase?) async {
        let request = UUID()
        generation = request
        state = .loading
        guard let observe else {
            state = .failed
            return
        }
        do {
            try Task.checkCancellation()
            let stream = await observe(for: id)
            guard request == generation else { return }
            for try await units in stream {
                try Task.checkCancellation()
                guard request == generation else { return }
                state = .loaded(units)
            }
            guard request == generation else { return }
            try Task.checkCancellation()
            if state == .loading {
                state = .failed
            }
        } catch {
            guard request == generation else { return }
            state = Task.isCancelled ? .loading : .failed
        }
    }
}
