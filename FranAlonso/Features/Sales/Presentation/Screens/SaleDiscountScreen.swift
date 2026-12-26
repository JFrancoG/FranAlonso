import Accessibility
import SwiftUI

struct SaleDiscountScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var viewModel: SaleDiscountViewModel

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(Text(viewModel.title))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("sales.close") {
                            dismiss()
                        }
                    }
                }
        }
        .task(id: viewModel.requestID) {
            guard viewModel.requestID != nil else { return }
            await viewModel.submit()
        }
        .onChange(of: viewModel.hasAcceptedChange) { _, accepted in
            if accepted {
                announce("sales.discount.accepted")
                dismiss()
            }
        }
        .onChange(of: viewModel.isUnavailable) { _, unavailable in
            if unavailable {
                announce("sales.discount.unavailable.title")
            }
        }
        .onDisappear {
            viewModel.close()
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isUnavailable {
            UnavailableStateView(
                title: "sales.discount.unavailable.title",
                systemImage: "percent",
                message: "sales.discount.unavailable.message"
            )
        } else {
            SaleDiscountContent(viewModel: viewModel)
        }
    }

    private func announce(_ resource: LocalizedStringResource) {
        var resource = resource
        resource.locale = locale
        AccessibilityNotification.Announcement(String(localized: resource)).post()
    }
}

extension SaleDiscountScreen {
    init(makeViewModel: @MainActor @Sendable () -> SaleDiscountViewModel) {
        _viewModel = State(initialValue: makeViewModel())
    }
}

#Preview("Discount editor", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    SaleDiscountScreen {
        SaleDiscountViewModel.preview(locale: locale, global: false)
    }
}

#Preview("Global discount editor", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    SaleDiscountScreen {
        SaleDiscountViewModel.preview(locale: locale, global: true)
    }
}

#Preview("Review line discount", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    SaleDiscountScreen {
        let model = SaleDiscountViewModel.preview(locale: locale, global: false)
        model.discountText = "25"
        model.requestApply()
        return model
    }
}

#Preview("Review global removal", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    SaleDiscountScreen {
        let model = SaleDiscountViewModel.preview(locale: locale, global: true)
        model.requestRemoval()
        return model
    }
}
