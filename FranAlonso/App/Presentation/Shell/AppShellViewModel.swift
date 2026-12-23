import Observation
import SwiftData

/// Owns one authenticated session's selection. An unavailable route cannot replace the current section.
@Observable @MainActor
final class AppShellViewModel {
    let categories: CatalogueCategoryStore

    func loadCategories(in context: ModelContext) {
        _ = try? categories.load(nil, in: context)
    }

#if FRANALONSO_AUTH_FIXTURE
    private(set) var backup: CounterBackupViewModel?
    var showsBackup = false

    /// Keep a point only for the lifetime of this authorized shell, including when its sheet closes.
    func presentBackup(
        using make: @MainActor () -> CounterBackupViewModel?
    ) {
        guard selection == .inventory else { return }
        if backup == nil {
            backup = make()
        }
        showsBackup = backup != nil
    }
#endif

    let sections: [AppSection]
    private var selection: AppSection

    var selectedSection: AppSection {
        get { selection }
        set {
            guard sections.contains(newValue) else { return }
            selection = newValue
        }
    }

    init(profile: AppShellProfile, categories: CatalogueCategoryStore = .localForSession()) {
        self.categories = categories
        switch profile {
        case .counter:
            sections = [.inventory, .checkout, .history, .services]
            selection = .inventory
        case .integrated:
            sections = [.workday, .history, .clients, .catalog, .reports]
            selection = .workday
        }
    }
}
