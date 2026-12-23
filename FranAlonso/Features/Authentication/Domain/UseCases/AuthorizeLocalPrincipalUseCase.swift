/// Coordinates authorization of an observed principal for the current local store.
struct AuthorizeLocalPrincipalUseCase {
    private let localPrincipalAuthorizer: LocalPrincipalAuthorizer

    /// Authorizes the session without exposing persistence or secure-storage details.
    ///
    /// Rechecking existing access never grants permission to claim an unbound store by default.
    /// - Throws: `CancellationError` or a `LocalPrincipalAuthorizationError` unchanged.
    func callAsFunction(
        session: AuthenticationSession,
        canClaim: LocalPrincipalAuthorizer.ClaimPermission = { false }
    ) async throws {
        try await localPrincipalAuthorizer.authorize(session, canClaim: canClaim)
    }
}

extension AuthorizeLocalPrincipalUseCase {
    /// Creates the use case with the feature-owned local authorization capability.
    init(authorizer: LocalPrincipalAuthorizer) {
        localPrincipalAuthorizer = authorizer
    }
}
