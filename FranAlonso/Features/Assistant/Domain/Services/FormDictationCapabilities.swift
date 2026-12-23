import Foundation

/// One exclusive microphone lease. Cancellation is synchronous and only affects the owning request.
@MainActor
protocol FormVoiceInput: Sendable {
    func begin(id: UUID, locale: Locale) async throws
    func finish(id: UUID) async throws -> String
    func isRecording(id: UUID) -> Bool
    var hasPermission: Bool { get }
    func cancel(id: UUID)
}

/// Interpreters cannot access persistence or invoke a form action.
protocol FormDictationInterpreter: Sendable {
    func checkAvailability(locale: Locale) throws
    func interpret(_ text: String, for scope: DictationScope, locale: Locale) async throws -> DictationProposal
}

struct FormDictationCapabilities {
    let input: any FormVoiceInput
    let interpreter: any FormDictationInterpreter
}
