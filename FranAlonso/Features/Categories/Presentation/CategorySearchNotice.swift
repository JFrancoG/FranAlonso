import Accessibility
import SwiftData
import SwiftUI

struct CategorySearchNotice: View {
    let retry: CatalogueCategoryStore.Retry
    @Environment(\.locale) private var locale
    @Environment(\.modelContext) private var context

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(.categoriesLimited)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                announce(retry(context) ? .categoriesRestored : .categoriesLimited)
            } label: {
                Text(.categoriesRetry)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(.categoriesRetrySearch)
        }
        .onAppear {
            announce(.categoriesLimited)
        }
    }

    private func announce(_ message: LocalizedStringResource) {
        var message = message
        message.locale = locale
        AccessibilityNotification.Announcement(String(localized: message)).post()
    }
}

#Preview("Category lookup unavailable", traits: .modifier(AppPreviewModifier())) {
    List {
        CategorySearchNotice { _ in false }
    }
}
