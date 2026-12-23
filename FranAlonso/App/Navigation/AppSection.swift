/// Identifies a top-level destination in the authenticated application shell.
enum AppSection: Hashable {
    case inventory, checkout, services
    case workday
    case history
    case clients
    case catalog
    case reports
}

/// Scopes navigation and optional client lookups together at composition time.
enum AppShellProfile {
    case counter, integrated
}
