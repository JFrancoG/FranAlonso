import Observation

/// Owns one opening attempt across windows. A failure grants no store or protected capabilities.
@Observable @MainActor
final class ApplicationStartupViewModel {
    private let open: @MainActor () throws -> ApplicationComposition
    private(set) var composition: ApplicationComposition?
    private(set) var failureCount = 0

    var hasFailed: Bool { composition == nil && failureCount > 0 }
    var retryFailed: Bool { hasFailed && failureCount > 1 }

    init(
        open: @escaping @MainActor () throws -> ApplicationComposition = { try ApplicationComposition.make() }
    ) {
        self.open = open
    }

    /// Reappearing windows cannot turn a previous failure into an implicit retry.
    func start() {
        guard composition == nil, !hasFailed else { return }
        attemptOpening()
    }

    /// Reuses the same launch route without replacing a successful composition or restarting Firebase.
    func retry() {
        guard hasFailed else { return }
        attemptOpening()
    }

    private func attemptOpening() {
        do {
            composition = try open()
        } catch {
            failureCount += 1
        }
    }
}
