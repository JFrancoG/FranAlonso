/// Stable failures while authorizing an authenticated principal for the local store.
enum LocalPrincipalAuthorizationError: Error, Equatable {
    /// The store is already bound to another principal.
    case differentPrincipal

    /// Local rows exist but no trustworthy binding identifies their owner.
    case localStoreNotPristine

    /// The secure binding cannot be read or written reliably.
    case secureStorageUnavailable

    /// SwiftData cannot determine whether the local store is safe to claim.
    case localStoreUnavailable

    /// Local authorization failed outside the supported contract.
    case unexpected
}

/// Authorizes a provider principal to access the current local store.
///
/// The capability handles only the opaque principal identifier. It never receives credentials,
/// tokens, Firebase values or live SwiftData models.
struct LocalPrincipalAuthorizer {
    /// Checks the original sign-in evidence at the point where a new binding would be requested.
    typealias ClaimPermission = @Sendable () async -> Bool

    private let authorizeOperation: @Sendable (AuthenticationSession, ClaimPermission) async throws -> Void

    /// Authorizes the observed principal against the durable local binding.
    ///
    /// Cancellation is checked before and after the replaceable operation so a cancelled or
    /// superseded task cannot grant access from a late completion.
    ///
    /// - Parameters:
    ///   - session: The principal currently published by the authoritative session stream.
    ///   - canClaim: Only a current access attempt may create the first binding. Revalidation is read-only.
    /// - Throws: `CancellationError` or a `LocalPrincipalAuthorizationError`.
    func authorize(
        _ session: AuthenticationSession,
        canClaim: ClaimPermission = { false }
    ) async throws {
        try Task.checkCancellation()
        guard !session.id.isEmpty else { throw LocalPrincipalAuthorizationError.unexpected }

        try await authorizeOperation(session, canClaim)
        try Task.checkCancellation()
    }
}

extension LocalPrincipalAuthorizer {
    /// Creates the capability from a concurrency-safe authorization operation.
    init(
        authorize: @escaping @Sendable (AuthenticationSession) async throws -> Void
    ) {
        authorizeOperation = { session, _ in
            try await authorize(session)
        }
    }

    /// The durable adapter rechecks permission after inspecting an unbound local store.
    init(
        checkingClaim: @escaping @Sendable (AuthenticationSession, ClaimPermission) async throws -> Void
    ) {
        authorizeOperation = checkingClaim
    }
}
