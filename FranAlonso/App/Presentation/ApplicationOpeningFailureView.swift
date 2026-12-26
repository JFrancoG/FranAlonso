import Accessibility
import SwiftUI

struct ApplicationOpeningFailureView: View {
    let viewModel: ApplicationStartupViewModel
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var titleFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "externaldrive.badge.exclamationmark")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.title.bold())
                    .accessibilityHeading(.h1)
                    .accessibilityFocused($titleFocused)
                Text(.appOpeningFailureMessage)
                    .font(.body)
                Button {
                    viewModel.retry()
                } label: {
                    Text(.authenticationRootRetry)
                        .font(.headline)
                        .padding(.horizontal)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.roundedRectangle)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(.textPrimary)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(.textPrimary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 560)
            .padding()
            .frame(maxWidth: .infinity)
        }
        .background(.background)
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .accessibilityDefaultFocus($titleFocused, true)
        .onChange(of: viewModel.failureCount) {
            var announcement = title
            announcement.locale = locale
            AccessibilityNotification.Announcement(String(localized: announcement)).post()
        }
    }

    private var title: LocalizedStringResource {
        viewModel.retryFailed ? .appOpeningFailureRetryFailed : .appOpeningFailureTitle
    }
}

private extension ApplicationStartupViewModel {
    static func failedRetryPreview() -> ApplicationStartupViewModel {
        let model = failedPreview()
        model.retry()
        return model
    }

    static func failedPreview() -> ApplicationStartupViewModel {
        let model = ApplicationStartupViewModel {
            throw CocoaError(.fileReadUnknown)
        }
        model.start()
        return model
    }
}

#Preview("Opening failure", traits: .modifier(AppPreviewModifier())) {
    @Previewable @State var startup = ApplicationStartupViewModel.failedPreview()
    ApplicationOpeningFailureView(viewModel: startup)
}

#Preview("Retry failed", traits: .modifier(AppPreviewModifier())) {
    @Previewable @State var startup = ApplicationStartupViewModel.failedRetryPreview()
    ApplicationOpeningFailureView(viewModel: startup)
}
