import Foundation
import Observation

/// Coordinates a caller-owned service selection with the retained parent draft's acceptance capability.
@Observable @MainActor
final class SaleServicePickerViewModel {
    enum SelectionState: Equatable {
        case idle
        case requested(UUID, [SaleLine])
        case adding(UUID, [SaleLine])
        case failed([SaleLine])
        case unavailable
        case accepted
        case closed
    }

    let picker: ServicePickerViewModel
    private(set) var selectionState: SelectionState = .idle
    private(set) var observationRequestID: UUID? = UUID()
    private let canAdd: @MainActor @Sendable () -> Bool
    private static let quantityRange = 1...99
    private let session = UUID()
    private var revision = UUID()
    private(set) var choices: [SaleConceptChoice] = []
    private let canReview: @MainActor @Sendable () -> Bool
    private let addLines: @MainActor @Sendable ([SaleLine]) async throws -> Void
    private let makeLineID: @MainActor @Sendable () -> SaleLineID

    /// Retains the task identity while submission starts so `.task(id:)` does not cancel its own accepted write.
    var selectionRequestID: UUID? {
        switch selectionState {
        case let .requested(id, _), let .adding(id, _): id
        default: nil
        }
    }

    var isBusy: Bool { selectionRequestID != nil }
    var canSelectServices: Bool {
        guard selectionState != .closed, !hasAcceptedSelection, !isBusy, canAdd() else { return false }
        if case .content = picker.state {
            return true
        }
        return false
    }
    var hasSelectionError: Bool {
        if case .failed = selectionState {
            return true
        }
        return false
    }
    var isSelectionUnavailable: Bool { selectionState == .unavailable }
    var hasAcceptedSelection: Bool { selectionState == .accepted }

    /// Captures the latest visible service synchronously before any acceptance task can suspend.
    /// Busy and terminal sessions ignore duplicate intentions; unavailable choices never reach the parent draft.
    func requestSelection(id: ServiceID) {
        guard choices.isEmpty, selectionState != .closed, !hasAcceptedSelection, !isBusy else { return }
        revision = UUID()
        guard canAdd(), let service = picker.selectService(id: id) else {
            selectionState = .unavailable
            return
        }
        do {
            let line = try SaleLine.capturing(service: service, id: makeLineID())
            selectionState = .requested(UUID(), [line])
        } catch {
            selectionState = .unavailable
        }
    }

    /// Starts another caller-owned task for the same frozen selection after a preacceptance failure.
    /// A retry never reloads commercial terms or creates another line identity.
    func retrySelection() {
        guard case let .failed(lines) = selectionState else { return }
        guard canAdd(), choices.isEmpty || choicesAreCurrent else {
            selectionState = .unavailable
            return
        }
        selectionState = .requested(UUID(), lines)
    }

    /// Delegates acceptance once; durable success remains success even when the caller was later cancelled.
    /// Close fences publication without undoing a parent write.
    /// Only a still-active preacceptance failure permits retry.
    func submitSelection() async {
        guard case let .requested(requestID, lines) = selectionState else { return }
        selectionState = .adding(requestID, lines)
        do {
            try Task.checkCancellation()
            guard canAdd(), choices.isEmpty || choicesAreCurrent else {
                selectionState = .unavailable
                return
            }
            try await addLines(lines)
            guard selectionRequestID == requestID else { return }
            selectionState = .accepted
        } catch {
            guard selectionRequestID == requestID else { return }
            selectionState = error is CancellationError || Task.isCancelled ? .idle : .failed(lines)
        }
    }

    /// Uses the existing catalogue ViewModel's caller-owned observation independently of submission.
    func loadCatalogue() async {
        guard observationRequestID != nil, selectionState != .closed else { return }
        await picker.load()
    }

    /// Requests a new observation while preserving filters and any frozen acceptance intention.
    func reloadCatalogue() {
        guard selectionState != .closed else { return }
        observationRequestID = UUID()
    }

    /// Ends only selector publication; the screen cancels its tasks and the accepted parent draft remains alive.
    func close() {
        choices = []
        observationRequestID = nil
        selectionState = .closed
    }

    init(
        picker: ServicePickerViewModel,
        canAdd: @escaping @MainActor @Sendable () -> Bool,
        canReview: @escaping @MainActor @Sendable () -> Bool,
        addLines: @escaping @MainActor @Sendable ([SaleLine]) async throws -> Void,
        makeLineID: @escaping @MainActor @Sendable () -> SaleLineID = { SaleLineID(rawValue: UUID()) }
    ) {
        self.picker = picker
        self.canAdd = canAdd
        self.canReview = canReview
        self.addLines = addLines
        self.makeLineID = makeLineID
    }
}

extension SaleServicePickerViewModel: FormDictationTarget {
    var pickerTitle: LocalizedStringResource {
        canReview() ? "checkout.add" : "sales.services.picker.title"
    }

    var dictationContext: DictationContext? {
        guard canReview(), canSelectServices, choices.isEmpty, selectionState == .idle else { return nil }
        return DictationContext(scope: .sale, session: session, revision: revision)
    }

    /// Copies searches only. Each identity still requires its own manual choice.
    func applyDictation(_ proposal: DictationProposal, to context: DictationContext) -> Bool {
        guard context == dictationContext, (1...6).contains(proposal.concepts.count),
              proposal.concepts.allSatisfy({ Self.quantityRange.contains($0.quantity) && !$0.name.isEmpty }) else {
            return false
        }
        revision = UUID()
        choices = proposal.concepts.enumerated().map {
            SaleConceptChoice(id: $0.offset, query: $0.element.name, quantity: $0.element.quantity)
        }
        return true
    }

    private var catalogue: [Service] {
        guard case let .content(services) = picker.state else { return [] }
        return services
    }

    private var choicesAreCurrent: Bool {
        canReview() && !choices.isEmpty && choices.allSatisfy { currentService(for: $0) != nil }
    }

    var canEditChoices: Bool { canSelectServices && canReview() && !choices.isEmpty }
    var canSubmitChoices: Bool { canSelectServices && choicesAreCurrent }

    func matches(for choice: SaleConceptChoice) -> [Service] {
        catalogue.filter { choice.matches($0) }
    }

    /// Rejects indistinguishable alternatives and any revision of the selected commercial terms.
    func isDistinct(_ service: Service) -> Bool {
        !catalogue.contains {
            $0.id != service.id && $0.name.localizedCaseInsensitiveCompare(service.name) == .orderedSame
                && $0.price == service.price && $0.type == service.type
        }
    }

    func currentService(for choice: SaleConceptChoice) -> Service? {
        guard let service = choice.service, catalogue.contains(service), isDistinct(service) else { return nil }
        return service
    }

    func search(_ query: String, for index: Int) {
        guard canEdit(index) else { return }
        choices[index].query = query
        choices[index].service = nil
        selectionState = .idle
    }

    func canIncreaseQuantity(for index: Int) -> Bool {
        canEdit(index) && choices[index].quantity < Self.quantityRange.upperBound
    }

    func canDecreaseQuantity(for index: Int) -> Bool {
        canEdit(index) && choices[index].quantity > Self.quantityRange.lowerBound
    }

    func increaseQuantity(for index: Int) {
        guard canIncreaseQuantity(for: index) else { return }
        setQuantity(choices[index].quantity + 1, for: index)
    }

    func decreaseQuantity(for index: Int) {
        guard canDecreaseQuantity(for: index) else { return }
        setQuantity(choices[index].quantity - 1, for: index)
    }

    func setQuantity(_ quantity: Int, for index: Int) {
        guard canEdit(index), Self.quantityRange.contains(quantity) else { return }
        choices[index].quantity = quantity
        selectionState = .idle
    }

    func select(_ service: Service, for index: Int) {
        guard canEdit(index), matches(for: choices[index]).contains(service), isDistinct(service) else { return }
        choices[index].service = service
        selectionState = .idle
    }

    private func canEdit(_ index: Int) -> Bool {
        choices.indices.contains(index) && canEditChoices
    }

    func discardChoices() {
        guard !choices.isEmpty, !isBusy, !hasAcceptedSelection else { return }
        choices = []
        selectionState = .idle
    }

    /// Freezes identities on the explicit Add action only. Retries reuse the exact same batch.
    func requestChoices() {
        guard canSubmitChoices else { return }
        if hasSelectionError {
            retrySelection()
            return
        }
        do {
            let lines = try choices.map { choice in
                guard let service = currentService(for: choice) else { throw SaleServiceSelectionError.unavailable }
                return try SaleLine.capturing(service: service, id: makeLineID(), quantity: choice.quantity)
            }
            selectionState = .requested(UUID(), lines)
        } catch {
            selectionState = .unavailable
        }
    }
}

/// A temporary search, independent of the manual picker's search and type filter.
struct SaleConceptChoice: Identifiable {
    let id: Int
    var query: String
    var quantity: Int
    var service: Service?

    func matches(_ candidate: Service) -> Bool {
        let terms = tokens(query).filter { !["de", "of"].contains($0) }
        let name = tokens(candidate.name)
        return terms.allSatisfy { term in
            if term.allSatisfy(\.isNumber) { return name.contains(term) }
            return name.contains {
                $0.hasPrefix(term) || (term.count > 3 && term.last == "s" && $0 == term.dropLast())
            }
        }
    }

    private func tokens(_ text: String) -> [Substring] {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .split { !$0.isLetter && !$0.isNumber }
    }
}
