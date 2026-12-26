import Foundation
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

    struct BackupPause: Equatable {
        enum Location { case outside, blocked, panel }
        let id: UUID
        let location: Location
    }

    private var previousPause: BackupPause?
    private var handledPauseID: UUID?

    var backupPause: BackupPause? {
        guard let backup, let id = backup.automatic?.pauseID else { return nil }
        guard showsBackup else { return BackupPause(id: id, location: .outside) }
        let busy = backup.transfer != nil || backup.confirmsReplacement || backup.isBusy
        return BackupPause(id: id, location: busy ? .blocked : .panel)
    }

    /// The panel focuses an immediately visible pause. Announce a deferred pause once,
    /// even if a retry and another failure arrive in the same SwiftUI update.
    func takePauseAnnouncement() -> Bool {
        let previous = previousPause
        let current = backupPause
        previousPause = current
        guard let current, current.id != handledPauseID, current.location != .blocked else { return false }
        handledPauseID = current.id
        return current.location == .outside || previous != nil || backup?.automatic?.recordAttention == true
    }

    func reviewAutomaticBackups(
        using make: @MainActor () -> CounterBackupViewModel?
    ) {
        guard backup?.automatic?.needsAttention == true else { return }
        selectedSection = .inventory
        presentBackup(using: make)
    }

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
