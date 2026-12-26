import Foundation
import Observation
import SwiftData

@Observable @MainActor
final class CategoryManagerViewModel {
    enum Removal: Equatable {
        case unavailable, unsaved, needsDestination, empty, transfer
    }

    private(set) var removing = false
    private(set) var destination: CatalogueCategory?
    private(set) var completedRemoval: CategoryRemoval?
    var removedName: String? { completedRemoval?.source.name }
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

    var destinations: [CatalogueCategory] {
        groups.filter { $0.id != original?.id }
    }

    var removal: Removal {
        guard let original else { return .unavailable }
        guard !hasChanges else { return .unsaved }
        guard !original.members.isEmpty else { return .empty }
        return destinations.isEmpty ? .needsDestination : .transfer
    }

    /// A rejected snapshot can only be inspected or reloaded, never confirmed again.
    var requiresReload: Bool { removing && issue == .stale }

    var needsDestinationMessage: LocalizedStringResource {
        scope == .services ? .categoriesNeedsServiceDestination : .categoriesNeedsDestination
    }

    var destinationPrompt: LocalizedStringResource {
        scope == .services ? .categoriesChooseServiceDestination : .categoriesChooseDestination
    }

    var movingTitle: LocalizedStringResource {
        scope == .services ? .categoriesMovingServices : .categoriesMoving
    }

    var movedTitle: LocalizedStringResource {
        scope == .services ? .categoriesMovedServices : .categoriesMovedProducts
    }

    var confirmationTitle: LocalizedStringResource {
        guard destination != nil else { return .categoriesConfirmEmpty }
        return scope == .services ? .categoriesConfirmMoveServices : .categoriesConfirmMove
    }

    /// The transfer includes the whole group even when a search has hidden some of its members.
    var inactiveCount: Int {
        guard let original, let snapshot else { return 0 }
        return snapshot.items.count { $0.inactive && original.members.contains($0.id) }
    }

    var savedGroup: CatalogueCategory? {
        groups.first { $0.id == savedID }
    }

    /// Starts a separate review without committing the editor or preselecting a destination.
    func beginRemoval() {
        guard !removing, removal == .empty || removal == .transfer else { return }
        issue = nil
        removing = true
    }

    func chooseDestination(_ id: UUID) {
        guard removing, !requiresReload, removal == .transfer,
              let target = destinations.first(where: { $0.id == id }) else { return }
        destination = target
        issue = nil
    }

    func cancelRemoval() {
        removing = false
        resetDestination()
    }

    func resetDestination() {
        guard !requiresReload else { return }
        destination = nil
        issue = nil
    }

    /// Keeps the reviewed values visible after a failed write and prevents repeated confirmation.
    func confirmRemoval(in context: ModelContext) {
        guard removing, !requiresReload, let original, let snapshot, !hasChanges,
              removal == .empty || (removal == .transfer && destination != nil) else { return }
        do {
            let request = CategoryRemoval(source: original, destination: destination)
            try request.check(in: snapshot)
            self.snapshot = try store.remove(request, baseline: snapshot, in: context)
            discard()
            completedRemoval = request
        } catch let error as CategoryError {
            report(error)
        } catch {
            report(.unavailable)
        }
    }

    var loaded: Bool { snapshot != nil }
    var groups: [CatalogueCategory] {
        (snapshot?.groups ?? []).filter { $0.scope == scope && !$0.isTombstone }.sorted {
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
        guard editing, !removing, snapshot?.items.contains(where: { $0.id == id }) == true,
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
        cancelRemoval()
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
        guard editing, !removing, let snapshot else { return }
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
        completedRemoval = nil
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
