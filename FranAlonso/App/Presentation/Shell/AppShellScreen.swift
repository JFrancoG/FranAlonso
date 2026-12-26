#if FRANALONSO_AUTH_FIXTURE
import Accessibility
#endif
import SwiftData
import SwiftUI

struct AppShellScreen: View {
    @Environment(\.appDependencies) private var dependencies
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AppShellViewModel
    let requestSignOut: @MainActor () -> Void
#if FRANALONSO_AUTH_FIXTURE
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var backupFocused: Bool
    @FocusState private var backupKeyboardFocused: Bool
#endif

    var body: some View {
        @Bindable var viewModel = viewModel
#if FRANALONSO_AUTH_FIXTURE
        let automatic = viewModel.backup?.automatic
        let checkID = scenePhase == .active ? automatic?.requestID : nil
#endif

        TabView(selection: $viewModel.selectedSection) {
            ForEach(viewModel.sections, id: \.self) { section in
                Tab(section.title, systemImage: section.symbol, value: section) {
                    if section == .catalog {
                        content(for: section)
                    } else {
                        NavigationStack {
                            content(for: section)
                                .toolbar {
#if FRANALONSO_AUTH_FIXTURE
                                    if section == .inventory, let make = dependencies.makeCounterBackup {
                                        ToolbarItem(placement: .topBarLeading) {
                                            Button {
                                                viewModel.presentBackup(using: make)
                                            } label: {
                                                Label {
                                                    Text(.recoveryTitle)
                                                } icon: {
                                                    Image(systemName: "externaldrive.badge.timemachine")
                                                }
                                                .frame(minWidth: 44, minHeight: 44)
                                            }
                                            .accessibilityFocused($backupFocused)
                                            .focused($backupKeyboardFocused)
                                        }
                                    }
#endif
                                    signOutToolbar
                                }
                        }
                    }
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
#if FRANALONSO_AUTH_FIXTURE
        .task(id: checkID) {
            if let checkID {
                await automatic?.monitor(checkID)
            }
        }
        .onChange(of: viewModel.backupPause) {
            if viewModel.takePauseAnnouncement() {
                var message: LocalizedStringResource = automatic?.recordAttention == true
                    ? .recordsIssue
                    : .automaticPause
                message.locale = locale
                AccessibilityNotification.Announcement(String(localized: message)).post()
            }
        }
        .safeAreaInset(edge: .bottom) {
            if automatic?.needsAttention == true, let make = dependencies.makeCounterBackup {
                Button {
                    viewModel.reviewAutomaticBackups(using: make)
                } label: {
                    Text(
                        automatic?.recordAttention == true
                            ? LocalizedStringResource.recordsReview
                            : .automaticAttention
                    )
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.textPrimary)
                .padding(8)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(.textPrimary)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(.background)
            }
        }
        .sheet(isPresented: $viewModel.showsBackup) {
            backupKeyboardFocused = true
            backupFocused = true
        } content: {
            if let backup = viewModel.backup {
                CounterBackupScreen(model: backup)
            }
        }
#endif
        .onAppear {
            viewModel.loadCategories(in: modelContext)
        }
    }

    @ViewBuilder
    private func content(for section: AppSection) -> some View {
        switch section {
        case .inventory:
            ProductListScreen(
                categories: viewModel.categories,
                observeProducts: dependencies.observeProducts,
                observeServices: dependencies.observeServices,
                observeQuantity: dependencies.observeProductQuantity,
                makeProductForm: dependencies.makeProductForm,
                makeStockAdjustment: dependencies.makeStockAdjustment
            )
        case .services:
            ServiceListScreen(
                categories: viewModel.categories,
                observeServices: dependencies.observeServices,
                makeServiceForm: dependencies.makeServiceForm
            )
        case .workday, .checkout:
            WorkdayScreen(
                makeViewModel: dependencies.makeWorkday,
                makeSaleDraft: dependencies.makeSaleDraft,
                makeServicePicker: { draft in
                    dependencies.makeSaleServicePicker(for: draft, categories: viewModel.categories)
                },
                makeDiscount: dependencies.makeSaleDiscount,
                makeBilling: dependencies.makeBilling
            )
        case .history:
            SalesHistoryScreen(
                makeViewModel: dependencies.makeSalesHistory,
                makeSaleDetail: dependencies.makeSaleDetail
            )
        case .clients:
            ClientListScreen(observeClients: dependencies.observeClients, makeClientForm: dependencies.makeClientForm)
        case .reports:
            UnavailableStateView(
                title: .appShellTabReports,
                systemImage: section.symbol,
                message: .appShellUnavailableMessage
            )
            .navigationTitle(Text(section.title))
        case .catalog:
            CatalogScreen(requestSignOut: requestSignOut, categories: viewModel.categories)
        }
    }

    @ToolbarContentBuilder
    private var signOutToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(role: .destructive, action: requestSignOut) {
                Label {
                    Text(.authenticationRootSignOut)
                } icon: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                }
                .frame(minWidth: 44, minHeight: 44)
            }
        }
    }
}

extension AppShellScreen {
    init(
        profile: AppShellProfile,
        requestSignOut: @escaping @MainActor () -> Void
    ) {
        _viewModel = State(initialValue: AppShellViewModel(profile: profile))
        self.requestSignOut = requestSignOut
    }
}

private extension AppSection {
    var title: LocalizedStringResource {
        switch self {
        case .inventory: .appShellTabInventory
        case .checkout: .appShellTabCheckout
        case .services: .catalogServicesTitle
        case .workday: .appShellTabWorkday
        case .history: .appShellTabHistory
        case .clients: .appShellTabClients
        case .catalog: .appShellTabCatalog
        case .reports: .appShellTabReports
        }
    }

    var symbol: String {
        switch self {
        case .inventory: "shippingbox"
        case .checkout: "creditcard"
        case .services: "tag"
        case .workday: "calendar"
        case .history: "clock.arrow.circlepath"
        case .clients: "person.2"
        case .catalog: "square.grid.2x2"
        case .reports: "chart.bar.xaxis"
        }
    }
}

#Preview("Counter", traits: .modifier(CounterPreviewModifier())) {
    AppShellScreen(profile: .counter) {}
}

#Preview("Workday", traits: .modifier(AppPreviewModifier())) {
    AppShellScreen(profile: .integrated) {}
}

#Preview("Counter RTL", traits: .modifier(CounterPreviewModifier())) {
    AppShellScreen(profile: .counter) {}
        .environment(\.layoutDirection, .rightToLeft)
}

#if FRANALONSO_AUTH_FIXTURE
extension AppShellScreen {
    fileprivate init(previewWith backup: CounterBackupViewModel) {
        let model = AppShellViewModel(profile: .counter)
        model.presentBackup { backup }
        model.showsBackup = false
        _viewModel = State(initialValue: model)
        requestSignOut = {}
    }
}

#Preview("Automatic backups paused", traits: .modifier(CounterPreviewModifier())) {
    let backup = CounterBackupViewModel.preview(.idle, automatic: .failed)
    AppShellScreen(previewWith: backup)
        .transformEnvironment(\.appDependencies) { dependencies in
            dependencies.makeCounterBackup = { backup }
        }
}

#Preview("Automatic records paused", traits: .modifier(CounterPreviewModifier())) {
    let backup = CounterBackupViewModel.preview(.idle, automatic: .active, recordState: .unavailable)
    AppShellScreen(previewWith: backup)
        .transformEnvironment(\.appDependencies) { dependencies in
            dependencies.makeCounterBackup = { backup }
        }
}
#endif
