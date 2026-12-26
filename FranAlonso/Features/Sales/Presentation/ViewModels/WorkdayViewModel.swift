import Foundation
import Observation

/// Coordinates the operational board and independent detail sessions over the local sale source.
@Observable @MainActor
final class WorkdayViewModel {
    enum State: Equatable {
        case idle
        case loading
        case empty
        case content(WorkdaySales)
        case failed
        case closed
    }

    private(set) var state: State = .idle
    private(set) var destination: SaleDraftDestination?
    private(set) var lastError: (any Error)?
    private(set) var clientDisplayNames: [ClientID: String] = [:]
    private let observeSales: ObserveSalesUseCase
    let isCounter: Bool
    private let getClient: GetClientUseCase?
    private let policy = WorkdaySalesPolicy()
    private let makeID: @MainActor () -> UUID
    @ObservationIgnored private var observationGeneration: UUID?
    @ObservationIgnored private var clientNamesGeneration: UUID?

    /// A paid sale remains actionable for its document but must never appear in the queue to collect.
    var checkoutSections: [CheckoutSection]? {
        guard isCounter else { return nil }
        switch state {
        case .empty: return []
        case let .content(board): return CheckoutSection.sections(for: board)
        default: return nil
        }
    }

    var loadingTitle: LocalizedStringResource {
        isCounter ? "checkout.loading" : "sales.workday.loading"
    }

    var errorTitle: LocalizedStringResource {
        isCounter ? "checkout.failed" : "sales.workday.error.title"
    }

    var navigationTitle: LocalizedStringResource {
        isCounter ? "app.shell.tab.checkout" : "sales.workday.title"
    }

    var selectedSaleID: SaleID? {
        guard let destination, destination.mode != .create else { return nil }
        return destination.saleID
    }

    var clientIDs: [ClientID] {
        guard case let .content(board) = state else { return [] }
        return Set(board.sales.compactMap(\.clientID)).sorted { $0.rawValue.uuidString < $1.rawValue.uuidString }
    }

    /// Resolves display labels in a caller-owned task separate from sales observation.
    /// Missing, deactivated or unreadable clients retain their historical association without a display label.
    /// Cancellation, changed client identities and close fence every suspended read.
    func resolveClientNames() async {
        let generation = UUID()
        clientNamesGeneration = generation
        let requestedIDs = clientIDs
        clientDisplayNames = [:]
        guard state != .closed, let getClient else { return }
        var names: [ClientID: String] = [:]
        for id in requestedIDs {
            do {
                try Task.checkCancellation()
                let client = try await getClient(id)
                try Task.checkCancellation()
                guard clientNamesGeneration == generation, state != .closed, clientIDs == requestedIDs else { return }
                names[id] = client.displayName
            } catch {
                guard !(error is CancellationError), !Task.isCancelled, clientNamesGeneration == generation,
                      state != .closed, clientIDs == requestedIDs else { return }
            }
        }
        guard !Task.isCancelled, clientNamesGeneration == generation,
              state != .closed, clientIDs == requestedIDs else { return }
        clientDisplayNames = names
    }

    /// Reserves one sale and presentation identity until the create session is dismissed.
    func beginCreatingSale() {
        guard state != .closed, destination == nil else { return }
        destination = SaleDraftDestination(id: makeID(), saleID: SaleID(rawValue: makeID()), mode: .create)
    }

    /// Opens only a currently visible operation, granting editing exclusively to drafts.
    func openSale(_ id: SaleID) {
        guard destination == nil, case let .content(board) = state,
              let sale = board.sales.first(where: { $0.id == id }) else { return }
        destination = SaleDraftDestination(
            id: makeID(),
            saleID: id,
            mode: policy.category(of: sale) == .upcoming ? .editDraft : .operate
        )
    }

    /// A delayed dismissal from a previous presentation cannot dismiss its replacement.
    func finishSession(_ sessionID: UUID) {
        guard destination?.id == sessionID else { return }
        destination = nil
    }

    /// Observes for the caller's task lifetime; replaced observations cannot publish values, failures or completion.
    /// Cancellation returns to idle, valid completion without values becomes empty, and close is terminal.
    func load() async {
        guard state != .closed else { return }
        let generation = UUID()
        observationGeneration = generation
        state = .loading
        lastError = nil

        do {
            try Task.checkCancellation()
            let stream = await observeSales()
            try Task.checkCancellation()
            guard observationGeneration == generation else { return }
            var receivedSnapshot = false
            for try await sales in stream {
                try Task.checkCancellation()
                guard observationGeneration == generation else { return }
                receivedSnapshot = true
                let board = policy(sales)
                state = board.isEmpty ? .empty : .content(board)
                clientDisplayNames = clientDisplayNames.filter { clientIDs.contains($0.key) }
                reconcileDestination(with: board)
            }
            try Task.checkCancellation()
            guard observationGeneration == generation else { return }
            if !receivedSnapshot {
                state = .empty
                clientDisplayNames = [:]
                reconcileDestination(with: policy([]))
            }
        } catch {
            guard observationGeneration == generation else { return }
            if error is CancellationError || Task.isCancelled {
                state = .idle
            } else {
                lastError = error
                state = .failed
            }
        }
    }

    /// Fences caller-owned work and ends navigation without owning or cancelling task handles.
    func close() {
        observationGeneration = nil
        clientNamesGeneration = nil
        clientDisplayNames = [:]
        destination = nil
        lastError = nil
        state = .closed
    }

    private func reconcileDestination(with board: WorkdaySales) {
        guard let destination, destination.mode != .create else { return }
        guard let sale = board.sales.first(where: { $0.id == destination.saleID }) else {
            self.destination = nil
            return
        }
        if destination.mode == .operate, sale.status == .draft {
            self.destination = nil
        }
    }

    init(
        observe: ObserveSalesUseCase,
        getClient: GetClientUseCase? = nil,
        isCounter: Bool = false,
        makeID: @escaping @MainActor () -> UUID = { UUID() }
    ) {
        observeSales = observe
        self.isCounter = isCounter
        self.getClient = getClient
        self.makeID = makeID
    }
}
