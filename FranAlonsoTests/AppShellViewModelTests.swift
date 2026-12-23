import Testing
@testable import FranAlonso

@Suite("App shell view model")
@MainActor
struct AppShellViewModelTests {
    @Test("The integrated application starts in Workday")
    func startsInWorkdaySection() {
        let viewModel = AppShellViewModel(profile: .integrated)

        #expect(viewModel.selectedSection == .workday)
    }
}
