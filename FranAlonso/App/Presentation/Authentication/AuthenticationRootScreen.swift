import SwiftUI

/// Presents exactly one public or protected application root from authoritative authentication state.
struct AuthenticationRootScreen: View {
    @Environment(\.appDependencies) private var dependencies
    let viewModel: AuthenticationRootViewModel
    @State private var signOutRequestID: Int?

    var body: some View {
        let state = viewModel.state

        Group {
            if case .authenticated = state {
                AppShellScreen(profile: dependencies.shellProfile, requestSignOut: requestSignOut)
                    .id(viewModel.protectedAccessIdentity)
            } else {
                NavigationStack {
                    unauthenticatedContent(for: state)
                }
            }
        }
        .task(id: viewModel.observationRequestID) {
            await viewModel.sessionViewModel.load()
        }
        .onChange(of: viewModel.sessionViewModel.sessionEventRevision, initial: true) { _, _ in
            viewModel.sessionEventDidChange()
        }
        .task(id: viewModel.accessTrigger) {
            await viewModel.authorizeLocalAccessIfNeeded()
        }
        .task(id: signOutRequestID) {
            guard let requestID = signOutRequestID else { return }

            await viewModel.signOut()

            guard signOutRequestID == requestID else { return }
            signOutRequestID = nil
        }
    }

    @ViewBuilder
    private func unauthenticatedContent(for state: AuthenticationRootViewModel.State) -> some View {
        switch state {
        case .checkingSession:
            LoadingStateView(label: .authenticationRootCheckingSession)
        case .signedOut:
            LoginScreen(viewModel: viewModel.loginViewModel, onSignInSucceeded: viewModel.registerRecentSignIn)
        case .locked:
            SessionScreen(viewModel: viewModel.sessionViewModel)
        case .authorizingLocalAccess:
            LoadingStateView(label: .authenticationRootAuthorizingLocalAccess)
        case .authenticated:
            EmptyView()
        case let .localAccessDenied(failure):
            UnavailableStateView(
                title: .authenticationRootAccessDeniedTitle,
                systemImage: "person.crop.circle.badge.exclamationmark",
                message: failure.localizedMessage
            ) {
                Button(role: .destructive) {
                    requestSignOut()
                } label: {
                    Text(.authenticationRootSignOut)
                        .lineLimit(1)
                }
                .foregroundStyle(.onError)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .tint(.errorFill)
            }
        case .signingOut:
            LoadingStateView(label: .authenticationRootSigningOut)
        case .observationFailed:
            UnavailableStateView(
                title: .authenticationRootObservationFailedTitle,
                systemImage: "exclamationmark.arrow.trianglehead.2.clockwise.rotate.90",
                message: .authenticationRootObservationFailedMessage
            ) {
                Button {
                    viewModel.retryObservation()
                } label: {
                    Text(.authenticationRootRetry)
                        .lineLimit(1)
                }
                .primaryActionStyle()
            }
        }
    }

    private func requestSignOut() {
        signOutRequestID = (signOutRequestID ?? 0) + 1
    }
}

extension AuthenticationRootViewModel.Failure {
    /// A localized, provider-neutral reason why local access failed closed.
    var localizedMessage: LocalizedStringResource {
        switch self {
        case .differentPrincipal:
            .authenticationRootErrorDifferentPrincipal
        case .localStoreNotPristine:
            .authenticationRootErrorLocalStoreNotPristine
        case .secureStorageUnavailable:
            .authenticationRootErrorSecureStorage
        case .localStoreUnavailable:
            .authenticationRootErrorLocalStoreUnavailable
        case .unexpected:
            .authenticationRootErrorUnexpected
        }
    }
}

#Preview("Signed out", traits: .modifier(AppPreviewModifier())) {
    AuthenticationRootScreen(viewModel: AuthenticationPreviewFixtures.standard.makeSignedOutRootViewModel())
}

#Preview("Local access denied", traits: .modifier(AppPreviewModifier())) {
    AuthenticationRootScreen(viewModel: AuthenticationPreviewFixtures.standard.makeLocalAccessDeniedRootViewModel())
}

#Preview("Observation failed", traits: .modifier(AppPreviewModifier())) {
    AuthenticationRootScreen(viewModel: AuthenticationPreviewFixtures.standard.makeObservationFailedRootViewModel())
}

#Preview("Authenticated", traits: .modifier(AppPreviewModifier())) {
    AuthenticationRootScreen(viewModel: AuthenticationPreviewFixtures.standard.makeAuthenticatedRootViewModel())
}

#Preview("Authenticated counter", traits: .modifier(CounterPreviewModifier())) {
    AuthenticationRootScreen(viewModel: AuthenticationPreviewFixtures.standard.makeAuthenticatedRootViewModel())
}
