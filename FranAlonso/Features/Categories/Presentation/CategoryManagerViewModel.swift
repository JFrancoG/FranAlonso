import Foundation
import Observation
import SwiftData

@Observable @MainActor
final class CategoryManagerViewModel {
    let scope: CatalogueScope
    private let store: CatalogueCategoryStore
    private let makeID: @MainActor () -> UUID
    private var snapshot: CategorySnapshot?
    private(set) var original: CatalogueCategory?
    private(set) var editing = false
    private(set) var selected: Set<UUID> = []
    private(set) var issue: CategoryError?
    private(set) var feedbackID: UUID?
    private(set) var savedID: UUID?
    var name = ""
    var query = ""
    var confirmDiscard = false

    init(
        scope: CatalogueScope,
        store: CatalogueCategoryStore,
        makeID: @escaping @MainActor () -> UUID = { UUID() }
    ) {
        self.scope = scope
        self.store = store
        self.makeID = makeID
    }

    var loaded: Bool { snapshot != nil }
    var groups: [CatalogueCategory] {
        (snapshot?.groups ?? []).filter { $0.scope == scope }.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    var visibleItems: [CategoryItem] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return (snapshot?.items ?? []).filter { term.isEmpty || $0.name.localizedStandardContains(term) }.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    var searchIsEmpty: Bool { editing && hasItems && visibleItems.isEmpty }

    var hasOtherMembers: Bool {
        groups.contains { $0.id != original?.id && !$0.members.isEmpty }
    }

    var hasItems: Bool { snapshot?.items.isEmpty == false }
    var hasChanges: Bool {
        editing && (name != (original?.name ?? "") || selected != (original?.members ?? []))
    }

    func otherGroup(for id: UUID) -> String? {
        snapshot?.groups.first { $0.scope == scope && $0.id != original?.id && $0.members.contains(id) }?.name
    }

    func load(in context: ModelContext) {
        guard !editing else { return }
        issue = nil
        do {
            snapshot = try store.load(scope, in: context)
        } catch {
            snapshot = nil
            report(.unavailable)
        }
    }

    func beginCreating() {
        guard loaded, !editing else { return }
        begin(nil)
    }

    func edit(_ id: UUID) {
        guard !editing, let group = groups.first(where: { $0.id == id }) else { return }
        begin(group)
    }

    func toggle(_ id: UUID) {
        guard editing, snapshot?.items.contains(where: { $0.id == id }) == true,
              otherGroup(for: id) == nil else { return }
        if !selected.insert(id).inserted {
            selected.remove(id)
        }
    }

    func cancelEditing() {
        if hasChanges {
            confirmDiscard = true
        } else {
            discard()
        }
    }

    func discard() {
        editing = false
        original = nil
        name = ""
        query = ""
        issue = nil
        selected = []
        confirmDiscard = false
    }

    /// Validates and saves the entire membership as one unit. Failed submissions retain the user's selection.
    func save(in context: ModelContext) {
        guard editing, let snapshot else { return }
        do {
            let category = try CatalogueCategory(
                id: original?.id ?? makeID(),
                scope: scope,
                name: name,
                members: selected,
                operationID: makeID()
            )
            let validated = try PrepareCategoryUseCase()(category, replacing: original, in: snapshot)
            self.snapshot = try store.save(validated, baseline: snapshot, in: context)
            discard()
            savedID = category.id
        } catch let error as CategoryError {
            report(error)
        } catch {
            report(.unavailable)
        }
    }

    private func begin(_ group: CatalogueCategory?) {
        savedID = nil
        issue = nil
        original = group
        name = group?.name ?? ""
        selected = group?.members ?? []
        editing = true
    }

    private func report(_ error: CategoryError) {
        issue = error
        feedbackID = UUID()
    }
}
