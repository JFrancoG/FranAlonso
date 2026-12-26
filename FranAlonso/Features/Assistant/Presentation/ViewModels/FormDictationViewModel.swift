import Foundation
import Observation

/// An editable form retains control over validation, identity and the final Save operation.
@MainActor
protocol FormDictationTarget: AnyObject {
    var dictationContext: DictationContext? { get }
    func applyDictation(_ proposal: DictationProposal, to context: DictationContext) -> Bool
}
/// Coordinates one optional dictation sheet without owning the editable form or any persistence capability.
@Observable
@MainActor
final class FormDictationViewModel: Identifiable {
    enum State: Equatable {
        case ready, preparing, listening, processing, review
        case failed(DictationFailure)
    }

    struct Work: Equatable {
        let id: UUID
        let isFinishing: Bool
    }

    let id = UUID()
    let context: DictationContext
    private let target: any FormDictationTarget
    private let capabilities: FormDictationCapabilities
    private let locale: Locale
    private(set) var state: State = .ready
    private(set) var work: Work?
    private(set) var elapsed = 0
    private(set) var proposal: DictationProposal?
    var useName = false
    var usePrice = false
    var useMovement = false
    var useReason = false
    var confirmProduct = false
    private(set) var chosenConcepts: Set<Int> = []
    private(set) var chosenFields: Set<BillingFiscalField> = []

    func selectConcept(_ index: Int, included: Bool) {
        guard proposal?.concepts.indices.contains(index) == true else { return }
        if included {
            chosenConcepts.insert(index)
        } else {
            chosenConcepts.remove(index)
        }
    }

    func selectField(_ field: BillingFiscalField, included: Bool) {
        guard proposal?.recipient[field] != nil else { return }
        if included {
            chosenFields.insert(field)
        } else {
            chosenFields.remove(field)
        }
    }

    init(
        target: any FormDictationTarget,
        context: DictationContext,
        capabilities: FormDictationCapabilities,
        locale: Locale
    ) {
        self.target = target
        self.context = context
        self.capabilities = capabilities
        self.locale = locale
    }

    var productName: String? {
        guard case .stock(let product) = context.scope else { return nil }
        return product.name
    }

    var movementLabel: LocalizedStringResource? {
        guard let change = proposal?.movement else { return nil }
        return change.delta > 0 ? .dictationEntry(change.delta) : .dictationWithdrawal(-change.delta)
    }

    var canApply: Bool {
        guard state == .review, let proposal else { return false }
        switch context.scope {
        case .sale: return !chosenConcepts.isEmpty
        case .invoice: return !chosenFields.isEmpty
        case .product: return useName && proposal.name != nil
        case .service: return (useName && proposal.name != nil) || (usePrice && proposal.price != nil)
        case .stock: return confirmProduct && useMovement && proposal.movement != nil
        }
    }

    func start() {
        guard work == nil, state != .review else { return }
        guard target.dictationContext == context else {
            fail(.changed)
            return
        }
        state = .preparing
        work = Work(id: UUID(), isFinishing: false)
    }

    func stop() {
        guard state == .listening, let work else { return }
        state = .processing
        self.work = Work(id: work.id, isFinishing: true)
    }

    /// The caller owns the task. Recheck the lease and exact editing revision after every suspension.
    func perform(_ request: Work?) async {
        guard let request, work == request else { return }
        let input = capabilities.input
        do {
            try validate(request)
            if request.isFinishing {
                let text = try await input.finish(id: request.id)
                try validate(request)
                guard input.hasPermission else { throw DictationFailure.permission }
                let result = try await capabilities.interpreter.interpret(text, for: context.scope, locale: locale)
                try validate(request)
                guard input.hasPermission else { throw DictationFailure.permission }
                proposal = result
                state = .review
                work = nil
            } else {
                try capabilities.interpreter.checkAvailability(locale: locale)
                try await input.begin(id: request.id, locale: locale)
                try validate(request)
                guard input.isRecording(id: request.id) else { throw DictationFailure.interrupted }
                state = .listening
            }
        } catch {
            input.cancel(id: request.id)
            guard work == request else { return }
            fail((error as? DictationFailure) ?? .unavailable)
        }
    }

    func tick(elapsed: Int) {
        if state == .review || state == .processing {
            if !capabilities.input.hasPermission { fail(.permission) }
            return
        }
        guard state == .listening, let work else { return }
        self.elapsed = elapsed
        if elapsed >= 20 {
            fail(.tooLong)
        } else if !capabilities.input.isRecording(id: work.id) {
            fail(.interrupted)
        }
    }

    func interrupt() {
        guard state != .ready else { return }
        fail(.interrupted)
    }

    /// Copies selected fields into the owning draft. The original form still requires explicit confirmation.
    func apply() -> Bool {
        guard canApply, let proposal else { return false }
        guard capabilities.input.hasPermission else {
            fail(.permission)
            return false
        }
        let reviewed = DictationProposal(
            name: useName ? proposal.name : nil,
            price: usePrice ? proposal.price : nil,
            movement: useMovement ? proposal.movement : nil,
            reason: useReason ? proposal.reason : nil,
            concepts: proposal.concepts.enumerated().compactMap {
                chosenConcepts.contains($0.offset) ? $0.element : nil
            },
            recipient: proposal.recipient.filter { chosenFields.contains($0.key) }
        )
        guard target.applyDictation(reviewed, to: context) else {
            fail(.changed)
            return false
        }
        discard()
        return true
    }

    func discard() {
        if let work { capabilities.input.cancel(id: work.id) }
        work = nil
        proposal = nil
        elapsed = 0
        useName = false
        usePrice = false
        useMovement = false
        useReason = false
        confirmProduct = false
        chosenConcepts.removeAll()
        chosenFields.removeAll()
        state = .ready
    }

    private func fail(_ error: DictationFailure) {
        discard()
        state = .failed(error)
    }

    private func validate(_ request: Work) throws {
        try Task.checkCancellation()
        guard work == request else { throw DictationFailure.interrupted }
        guard target.dictationContext == context else { throw DictationFailure.changed }
    }
}

extension FormDictationViewModel {
    /// Observe permission and engine loss even when no further speech arrives.
    /// The audio adapter enforces its own hard stop independently of this display timer.
    func monitor() async {
        let phase = state
        guard phase == .listening || phase == .processing || phase == .review else { return }
        let start = ContinuousClock.now
        while !Task.isCancelled, state == phase {
            tick(elapsed: Int(start.duration(to: .now).components.seconds))
            do {
                try await Task.sleep(for: .milliseconds(200))
            } catch {
                return
            }
        }
    }
}
