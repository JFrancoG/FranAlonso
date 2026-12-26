import Accessibility
import SwiftData
import SwiftUI

struct CategoryManagerScreen: View {
    private enum Focus: Hashable {
        case create, name, search, error, saved, remove, review, confirmation
        case group(UUID)
    }

    @State private var viewModel: CategoryManagerViewModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var input: Focus?
    @AccessibilityFocusState private var focus: Focus?

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            ScrollViewReader { reader in
                content
                    .onChange(of: viewModel.feedbackID) {
                        reader.scrollTo(Focus.error, anchor: .top)
                        if focus == .error, let issue = viewModel.issue {
                            announce(viewModel.requiresReload ? .categoriesStaleRemoval : issue.message)
                        }
                        focus = .error
                    }
                    .onChange(of: viewModel.removing) {
                        guard viewModel.editing else { return }
                        input = nil
                        let target: Focus = viewModel.removing ? .review : .remove
                        reader.scrollTo(target, anchor: viewModel.removing ? .top : nil)
                        focus = target
                    }
                    .onChange(of: viewModel.destination) {
                        guard viewModel.removing else { return }
                        reader.scrollTo(Focus.review, anchor: .top)
                        focus = viewModel.destination == nil ? .review : .confirmation
                    }
                    .onChange(of: viewModel.removedName) {
                        guard viewModel.removedName != nil else { return }
                        reader.scrollTo(Focus.saved, anchor: .top)
                        focus = .saved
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
                Text(viewModel.requiresReload ? .categoriesStaleRemoval : issue.message)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(Focus.error)
                    .accessibilityFocused($focus, equals: .error)
            }
            if viewModel.removing, let original = viewModel.original {
                if viewModel.requiresReload {
                    staleReview(original)
                } else {
                    review(original)
                }
            } else if viewModel.editing {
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
        if let group = viewModel.savedGroup {
            result(.categoriesSaved, name: group.name)
        } else if let removal = viewModel.completedRemoval {
            result(.categoriesRemoved, name: removal.source.name, transfer: removal)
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
                focus = .name
            } label: {
                HStack {
                    Text(verbatim: group.name)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(group.members.count, format: .number)
                        .foregroundStyle(.textPrimary)
                        .monospacedDigit()
                }
                .frame(minHeight: 44)
            }
            .accessibilityLabel(Text(verbatim: group.name))
            .accessibilityValue(Text(group.members.count, format: .number))
            .accessibilityHint(.categoriesEditHint)
            .accessibilityFocused($focus, equals: .group(group.id))
        }
    }

    @ViewBuilder
    private var editor: some View {
        @Bindable var viewModel = viewModel

        Section {
            field(.categoriesName, text: $viewModel.name, target: .name)
            if viewModel.hasItems {
                field(.categoriesFind, text: $viewModel.query, target: .search)
                    .autocorrectionDisabled()
            } else {
                Text(.categoriesNone)
            }
        }
        removalAction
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

    private func field(_ title: LocalizedStringResource, text: Binding<String>, target: Focus) -> some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.headline)
                .accessibilityHidden(true)
            TextField(text: text, axis: target == .name ? .vertical : .horizontal) { EmptyView() }
                .textFieldStyle(.plain)
                .fixedSize(horizontal: false, vertical: true)
                .focused($input, equals: target)
                .padding(8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
                .onTapGesture {
                    input = target
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(.textPrimary, lineWidth: input == target ? 2 : 1)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .accessibilityLabel(Text(title))
                .accessibilityFocused($focus, equals: target)
        }
    }

    private func result(_ title: LocalizedStringResource, name: String, transfer: CategoryRemoval? = nil) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            Text(verbatim: name)
            if let transfer, let target = transfer.destination {
                Text(viewModel.movedTitle).font(.headline)
                Text(transfer.source.members.count, format: .number)
                Text(.categoriesTarget).font(.headline)
                Text(verbatim: target.name)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .id(Focus.saved)
        .accessibilityFocused($focus, equals: .saved)
    }

    @ViewBuilder
    private var removalAction: some View {
        switch viewModel.removal {
        case .unavailable:
            EmptyView()
        case .unsaved:
            Text(.categoriesUnsaved)
        case .needsDestination:
            Text(viewModel.needsDestinationMessage)
                .fixedSize(horizontal: false, vertical: true)
        case .empty, .transfer:
            Button {
                viewModel.beginRemoval()
            } label: {
                Label {
                    actionLabel(.categoriesOpenRemoval)
                } icon: {
                    Image(systemName: "trash")
                        .foregroundStyle(.textPrimary)
                        .accessibilityHidden(true)
                }
            }
            .id(Focus.remove)
            .accessibilityFocused($focus, equals: .remove)
        }
    }

    private func staleReview(_ group: CatalogueCategory) -> some View {
        Section {
            Button {
                discard()
            } label: {
                actionLabel(.categoriesReload)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(.categoriesReviewedSource).font(.headline)
                Text(verbatim: group.name)
                if let target = viewModel.destination {
                    Text(.categoriesTarget).font(.headline)
                    Text(verbatim: target.name)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private func review(_ group: CatalogueCategory) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text(.categoriesToRemove).font(.headline)
                Text(verbatim: group.name)
                if viewModel.removal == .transfer {
                    Text(viewModel.movingTitle).font(.headline)
                    Text(group.members.count, format: .number)
                    let inactive = viewModel.inactiveCount
                    if inactive > 0 {
                        Text(.categoriesInactiveIncluded).font(.headline)
                        Text(inactive, format: .number)
                    }
                } else {
                    Text(.categoriesEmptyRemoval)
                }
                if let target = viewModel.destination {
                    Text(.categoriesTarget).font(.headline)
                    Text(verbatim: target.name)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .id(Focus.review)
            .accessibilityFocused($focus, equals: viewModel.destination == nil ? .review : .confirmation)
        }
        if viewModel.removal == .transfer && viewModel.destination == nil {
            Section {
                Text(viewModel.destinationPrompt)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                ForEach(viewModel.destinations) { group in
                    Button {
                        viewModel.chooseDestination(group.id)
                    } label: {
                        Text(verbatim: group.name)
                            .foregroundStyle(.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .accessibilityHint(.categoriesDestinationHint)
                }
                keepCategoryButton
            }
        } else {
            Section {
                if viewModel.destination != nil {
                    Button {
                        viewModel.resetDestination()
                    } label: {
                        actionLabel(.categoriesChooseAgain)
                    }
                }
                keepCategoryButton
                Button(role: .destructive) {
                    viewModel.confirmRemoval(in: context)
                } label: {
                    Label {
                        actionLabel(viewModel.confirmationTitle)
                    } icon: {
                        Image(systemName: "trash")
                            .accessibilityHidden(true)
                    }
                }
            }
        }
    }

    private var keepCategoryButton: some View {
        Button {
            viewModel.cancelRemoval()
        } label: {
            actionLabel(.categoriesKept)
        }
    }

    private func actionLabel(_ title: LocalizedStringResource) -> some View {
        Text(title)
            .foregroundStyle(.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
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
                if viewModel.requiresReload {
                    discard()
                } else if viewModel.removing {
                    viewModel.cancelRemoval()
                } else if !viewModel.editing {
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
        if viewModel.editing && !viewModel.removing {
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
        if let target, viewModel.groups.contains(where: { $0.id == target }) {
            focus = .group(target)
        } else {
            focus = viewModel.loaded ? .create : .error
        }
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

#Preview("Review transfer", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .products, step: .confirm))
}

#Preview("Choose destination", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .products, step: .choose))
}

#Preview("Rename", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .products, step: .edit))
}

#Preview("Services need a destination", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .services, step: .missing))
}

#Preview("Choose service destination", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .services, step: .choose))
}

#Preview("Confirm service transfer", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .services, step: .confirm))
}

#Preview("Services moved", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .services, step: .moved))
}

#Preview("Service destination changed", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @Environment(\.modelContext) var context
    CategoryManagerScreen(preview: .transferPreview(in: context, scope: .services, step: .stale))
}

private extension CategoryManagerViewModel {
    enum PreviewStep {
        case edit, missing, choose, confirm, moved, stale
    }

    static func transferPreview(
        in context: ModelContext,
        scope: CatalogueScope,
        step: PreviewStep
    ) -> CategoryManagerViewModel {
        let items: [CategoryItem]
        switch scope {
        case .services:
            items = ServicePreviewFixtures.standard.services.map {
                CategoryItem(id: $0.id.rawValue, name: $0.name, inactive: $0.status == .inactive, service: $0)
            }
        case .products:
            items = ProductPreviewFixtures.standard.products.map {
                CategoryItem(id: $0.id.rawValue, name: $0.name, inactive: $0.status == .inactive)
            }
        }
        let ids = ProductPreviewFixtures.list250.map { $0.id.rawValue }
        let store = CatalogueCategoryStore(
            read: { _, _ in
                let source = try CatalogueCategory(
                    id: ids[0],
                    scope: scope,
                    name: "Color y cuidado del cabello",
                    members: Set(items.map(\.id)),
                    operationID: ids[1]
                )
                let target = try CatalogueCategory(
                    id: ids[2],
                    scope: scope,
                    name: "Hidratación y tratamientos para cabello teñido",
                    members: [],
                    operationID: ids[3]
                )
                return CategorySnapshot(groups: step == .missing ? [source] : [source, target], items: items)
            },
            write: { _, _, _ in throw CategoryError.unavailable },
            remove: { request, snapshot, _ in
                guard step != .stale else { throw CategoryError.stale }
                let changes = try request.changes(in: snapshot)
                return CategorySnapshot(groups: changes.filter { !$0.isTombstone }, items: items)
            }
        )
        let editor = CategoryManagerViewModel(scope: scope, store: store)
        editor.load(in: context)
        editor.edit(ids[0])
        if step == .edit {
            editor.name = "Color y cuidado del cabello teñido con tratamientos de hidratación y brillo"
        } else {
            editor.beginRemoval()
        }
        if step == .confirm || step == .moved || step == .stale {
            editor.chooseDestination(ids[2])
        }
        if step == .moved || step == .stale {
            editor.confirmRemoval(in: context)
        }
        return editor
    }
}
