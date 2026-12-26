//
//  FranAlonsoApp.swift
//  FranAlonso
//
//  Created by Jesús Franco on 11.06.2026.
//

import SwiftData
import SwiftUI

@main
struct FranAlonsoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var startup = ApplicationStartupViewModel()

    var body: some Scene {
        WindowGroup {
            if let composition = startup.composition {
                framedApplicationRoot(composition)
                    .modelContainer(composition.modelContainer)
                    .environment(\.appDependencies, composition.dependencies)
                    .task(id: appDelegate.firebaseBootstrapState) {
                        let runtime = composition.runtime
                        let firebaseIsConfigured = appDelegate.firebaseBootstrapState == .configured
                        runtime?.activateAuthentication(firebaseIsConfigured: firebaseIsConfigured)
                        runtime?.activateClientSync(firebaseIsConfigured: firebaseIsConfigured)
                        runtime?.activateProductSync(firebaseIsConfigured: firebaseIsConfigured)
                        runtime?.activateServiceSync(firebaseIsConfigured: firebaseIsConfigured)
                        runtime?.activateSaleSync(firebaseIsConfigured: firebaseIsConfigured)
                        runtime?.activateStockSync(firebaseIsConfigured: firebaseIsConfigured)
                    }
            } else if startup.hasFailed {
                ApplicationOpeningFailureView(viewModel: startup)
            } else {
                LoadingStateView(label: .authenticationBootstrapPreparing)
                    .task {
                        startup.start()
                    }
            }
        }
    }
}

private extension FranAlonsoApp {
    @ViewBuilder
    func framedApplicationRoot(_ composition: ApplicationComposition) -> some View {
#if FRANALONSO_AUTH_FIXTURE
        if let demoConfiguration = composition.demoConfiguration {
            VStack(spacing: 0) {
                DevelopDemoBanner(
                    simulatesResponseLoss: demoConfiguration == .clientsResponseLost,
                    includesHistoricalSamples: demoConfiguration == .workday,
                    isCounterPractice: demoConfiguration == .counterPractice
                )
                applicationRoot(composition)
            }
        } else {
            applicationRoot(composition)
        }
#else
        applicationRoot(composition)
#endif
    }

    @ViewBuilder
    func applicationRoot(_ composition: ApplicationComposition) -> some View {
        switch appDelegate.firebaseBootstrapState {
        case .pending:
            LoadingStateView(label: .authenticationBootstrapPreparing)
        case .failed:
            bootstrapFailure
#if FRANALONSO_AUTH_FIXTURE
        case .fixtureConfigurationFailed:
            bootstrapFailure
#endif
        case .configured:
            if let authenticationRootViewModel = composition.runtime?.authenticationRootViewModel {
                AuthenticationRootScreen(viewModel: authenticationRootViewModel)
            } else {
                LoadingStateView(label: .authenticationBootstrapPreparing)
            }
#if FRANALONSO_AUTH_FIXTURE
        case .fixtureReady:
            if let authenticationRootViewModel = composition.authenticationRootViewModel {
                AuthenticationRootScreen(viewModel: authenticationRootViewModel)
            } else {
                LoadingStateView(label: .authenticationBootstrapPreparing)
            }
#endif
        }
    }

    var bootstrapFailure: some View {
        UnavailableStateView(
            title: .authenticationBootstrapFailedTitle,
            systemImage: "exclamationmark.icloud.fill",
            message: .authenticationBootstrapFailedMessage
        )
    }
}
