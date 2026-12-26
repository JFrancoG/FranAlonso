#if FRANALONSO_AUTH_FIXTURE
import SwiftUI

struct DevelopDemoBanner: View {
    let simulatesResponseLoss: Bool
    var includesHistoricalSamples = false
    var isCounterPractice = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(isCounterPractice ? .demoPracticeTitle : .demoTitle)
                .font(.headline)
            Text(isCounterPractice ? .demoPracticeReset : .demoResetMessage)
                .font(.subheadline)
            if includesHistoricalSamples {
                Text("sales.history.demoSamples").font(.subheadline)
            }
            if simulatesResponseLoss {
                Text(.demoResponseLostMessage)
                    .font(.subheadline)
            }
        }
        .foregroundStyle(.textPrimary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.surface)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Demo", traits: .modifier(AppPreviewModifier())) {
    DevelopDemoBanner(simulatesResponseLoss: false)
}

#Preview("Response lost", traits: .modifier(AppPreviewModifier())) {
    DevelopDemoBanner(simulatesResponseLoss: true)
}

#Preview("Login framing", traits: .modifier(AppPreviewModifier())) {
    VStack(spacing: 0) {
        DevelopDemoBanner(simulatesResponseLoss: true)
        NavigationStack {
            LoginScreen(
                viewModel: LoginViewModel(signIn: AuthenticationPreviewFixtures.standard.makeSignInUseCase()),
                onSignInSucceeded: { _ in }
            )
        }
    }
}

#Preview("Shell framing", traits: .modifier(AppPreviewModifier())) {
    VStack(spacing: 0) {
        DevelopDemoBanner(simulatesResponseLoss: false)
        AppShellScreen(profile: .integrated) {}
    }
}

#Preview("Historical samples", traits: .modifier(SalesHistoryPreviewModifier())) {
    DevelopDemoBanner(simulatesResponseLoss: false, includesHistoricalSamples: true)
}

#Preview("Historical login framing", traits: .modifier(SalesHistoryPreviewModifier())) {
    VStack(spacing: 0) {
        DevelopDemoBanner(simulatesResponseLoss: false, includesHistoricalSamples: true)
        NavigationStack {
            LoginScreen(
                viewModel: LoginViewModel(signIn: AuthenticationPreviewFixtures.standard.makeSignInUseCase()),
                onSignInSucceeded: { _ in }
            )
        }
    }
}

#Preview("Historical shell framing", traits: .modifier(SalesHistoryPreviewModifier())) {
    VStack(spacing: 0) {
        DevelopDemoBanner(simulatesResponseLoss: false, includesHistoricalSamples: true)
        AppShellScreen(profile: .integrated) {}
    }
}

#Preview("Practice login", traits: .modifier(AppPreviewModifier())) {
    VStack(spacing: 0) {
        DevelopDemoBanner(simulatesResponseLoss: false, isCounterPractice: true)
        NavigationStack {
            LoginScreen(
                viewModel: LoginViewModel(signIn: AuthenticationPreviewFixtures.standard.makeSignInUseCase()),
                onSignInSucceeded: { _ in }
            )
        }
    }
}

#Preview("Practice counter", traits: .modifier(AppPreviewModifier())) {
    VStack(spacing: 0) {
        DevelopDemoBanner(simulatesResponseLoss: false, isCounterPractice: true)
        AppShellScreen(profile: .counter) {}
    }
}
#endif
