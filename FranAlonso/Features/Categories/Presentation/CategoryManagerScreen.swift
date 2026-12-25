import Accessibility
import SwiftData
import SwiftUI

struct CategoryManagerScreen: View {
    private enum Focus: Hashable {
        case create, name, members, error, saved
        case group(UUID)
    }

    @State private var viewModel: CategoryManagerViewModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var focus: Focus?

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            ScrollViewReader { reader in
                content
                    .onChange(of: viewModel.feedbackID) {
                        reader.scrollTo(Focus.error, anchor: .top)
                        focus = .error
                        if let issue = viewModel.issue { announce(issue.message) }
                    }
                    .onChange(of: viewModel.savedID) {
                        guard viewModel.savedID != nil else { return }
                        reader.scrollTo(Focus.saved, anchor: .top)
                        focus = .saved
                        announce(.categoriesSaved)
                    }
            }
            .navigationTitle(Text(viewModel.scope == .products ? .categoriesProducts : .categoriesServices))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { actions }
            .alert(Text(.categoriesDiscardTitle), isPresented: $viewModel.confirmDiscard) {
                Button(role: .destructive, action: discard) { Text(.categoriesDiscard) }
                Button(role: .cancel, action: {}) { Text(.categoriesKeepEditing) }
            }
        }
        .onChange(of: viewModel.searchIsEmpty) { _, empty in
            if empty { announce(.categoriesNoResults) }
        }
        .interactiveDismissDisabled(viewModel.hasChanges)
        .onAppear {
            if !viewModel.loaded { viewModel.load(in: context) }
        }
    }

    private var content: some View {
        List {
            if let issue = viewModel.issue {
                Text(issue.message)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(Focus.error)
                    .accessibilityFocused($focus, equals: .error)
            }
            if viewModel.editing {
                editor
            } else if viewModel.loaded {
                directory
            } else if viewModel.issue != nil {
                Button {
                    viewModel.load(in: context)
                } label: {
                    Text(.categoriesRetry)
                        .frame(minHeight: 44)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder
    private var directory: some View {
        if let saved = viewModel.savedID, let group = viewModel.groups.first(where: { $0.id == saved }) {
            VStack(alignment: .leading) {
                Text(.categoriesSaved).font(.headline)
                Text(verbatim: group.name)
            }
            .accessibilityElement(children: .combine)
            .id(Focus.saved)
            .accessibilityFocused($focus, equals: .saved)
        }
        Section {
            Button {
                viewModel.beginCreating()
                focus = .name
            } label: {
                Label {
                    Text(.categoriesCreate)
                } icon: {
                    Image(systemName: "plus")
                }
                .frame(minHeight: 44)
            }
            .accessibilityFocused($focus, equals: .create)
            if viewModel.groups.isEmpty { Text(.categoriesEmpty) }
        } header: {
            Text(viewModel.scope == .products ? .categoriesGuidanceProducts : .categoriesGuidanceServices)
                .foregroundStyle(.textPrimary)
                .textCase(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        ForEach(viewModel.groups) { group in
            Button {
                viewModel.edit(group.id)
                focus = .members
            } label: {
                Text(verbatim: group.name)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .badge(group.members.count)
            .accessibilityHint(.categoriesEditHint)
            .accessibilityFocused($focus, equals: .group(group.id))
        }
    }

    @ViewBuilder
    private var editor: some View {
        @Bindable var viewModel = viewModel

        Section {
            if let existing = viewModel.original {
                Text(verbatim: existing.name)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($focus, equals: .members)
            } else {
                VStack(alignment: .leading) {
                    Text(.categoriesName)
                        .font(.headline)
                        .accessibilityHidden(true)
                    TextField(text: $viewModel.name, axis: .vertical) { EmptyView() }
                        .textFieldStyle(.roundedBorder)
                        .frame(minHeight: 44)
                        .accessibilityLabel(.categoriesName)
                        .accessibilityFocused($focus, equals: .name)
                }
            }
            if viewModel.hasItems {
                VStack(alignment: .leading) {
                    Text(.categoriesFind)
                        .font(.headline)
                        .accessibilityHidden(true)
                    TextField(text: $viewModel.query) { EmptyView() }
                        .textFieldStyle(.roundedBorder)
                        .frame(minHeight: 44)
                        .autocorrectionDisabled()
                        .accessibilityLabel(.categoriesFind)
                }
            } else {
                Text(.categoriesNone)
            }
        }
        if viewModel.hasItems {
            let items = viewModel.visibleItems
            Section {
                if items.isEmpty { Text(.categoriesNoResults) }
                ForEach(items) { item in
                    member(item)
                }
            } header: {
                Text(.categoriesMembers)
                    .foregroundStyle(.textPrimary)
            } footer: {
                if viewModel.hasOtherMembers {
                    Text(.categoriesTransfer)
                        .foregroundStyle(.textPrimary)
                }
            }
        }
    }

    @ViewBuilder
    private func member(_ item: CategoryItem) -> some View {
        if let other = viewModel.otherGroup(for: item.id) {
            VStack(alignment: .leading, spacing: 4) {
                details(item)
                Text(.categoriesAssigned).font(.subheadline)
                Text(verbatim: other).font(.headline)
            }
            .frame(minHeight: 44)
            .accessibilityElement(children: .combine)
        } else {
            let selected = viewModel.selected.contains(item.id)
            Button {
                viewModel.toggle(item.id)
            } label: {
                HStack {
                    details(item)
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    private func details(_ item: CategoryItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: item.name).font(.headline)
            if let service = item.service {
                Text(service.type == .professional ? .servicesTypeProfessional : .servicesTypeProduct)
                Text(
                    service.price.amount,
                    format: Decimal.FormatStyle.Currency(code: service.price.currency.rawValue, locale: locale)
                )
            }
            if item.inactive { Text(.servicesStatusInactive) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ToolbarContentBuilder
    private var actions: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                if !viewModel.editing {
                    dismiss()
                } else if viewModel.hasChanges {
                    viewModel.cancelEditing()
                } else {
                    discard()
                }
            } label: {
                Text(viewModel.editing ? .categoriesCancel : .categoriesClose)
                    .frame(minWidth: 44, minHeight: 44)
            }
        }
        if viewModel.editing {
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    viewModel.save(in: context)
                } label: {
                    Text(.categoriesSave)
                        .frame(minWidth: 44, minHeight: 44)
                }
            }
        }
    }

    private func discard() {
        let target = viewModel.original?.id
        viewModel.discard()
        viewModel.load(in: context)
        focus = target.map(Focus.group) ?? .create
    }

    private func announce(_ message: LocalizedStringResource) {
        var message = message
        message.locale = locale
        AccessibilityNotification.Announcement(String(localized: message)).post()
    }
}

extension CategoryManagerScreen {
    init(scope: CatalogueScope, store: CatalogueCategoryStore) {
        _viewModel = State(initialValue: CategoryManagerViewModel(scope: scope, store: store))
    }

    fileprivate init(preview: CategoryManagerViewModel) {
        _viewModel = State(initialValue: preview)
    }
}

private extension CategoryError {
    var message: LocalizedStringResource {
        switch self {
        case .invalidName: .categoriesInvalid
        case .duplicate: .categoriesDuplicate
        case .stale: .categoriesStale
        case .unavailable: .categoriesUnavailable
        }
    }
}

#Preview("Service category", traits: .modifier(AppPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .servicePreview(in: context))
}

#Preview("Empty inventory groups", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @State var shell = AppShellViewModel(profile: .counter)
    CategoryManagerScreen(scope: .products, store: shell.categories)
}

private extension CategoryManagerViewModel {
    static func servicePreview(in context: ModelContext) -> CategoryManagerViewModel {
        let items = ServicePreviewFixtures.standard.services.map {
            CategoryItem(id: $0.id.rawValue, name: $0.name, inactive: $0.status == .inactive, service: $0)
        }
        let store = CatalogueCategoryStore(
            read: { _, _ in CategorySnapshot(groups: [], items: items) },
            write: { category, _, _ in CategorySnapshot(groups: [category], items: items) },
            remove: { _, _, _ in throw CategoryError.unavailable }
        )
        let editor = CategoryManagerViewModel(scope: .services, store: store)
        editor.load(in: context)
        editor.beginCreating()
        editor.name = "Color"
        if let item = items.first { editor.toggle(item.id) }
        return editor
    }
}
