import SwiftUI

struct SaleDiscountContent: View {
    private enum Focus: Hashable {
        case percentage, review, error
    }

    let viewModel: SaleDiscountViewModel
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var focus: Focus?
    @FocusState private var typing: Bool

    var body: some View {
        ScrollViewReader { reader in
            Form {
                if let review = viewModel.review {
                    summary(review)
                } else if viewModel.isBusy {
                    Section {
                        ProgressView {
                        Text("sales.discount.applying")
                            .foregroundStyle(.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    }
                } else {
                    editor
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: viewModel.review?.id) { _, id in
                guard !viewModel.isBusy else { return }
                typing = false
                let target: Focus = id == nil ? .percentage : .review
                reader.scrollTo(target, anchor: .top)
                focus = target
            }
            .onChange(of: viewModel.feedbackID) {
                typing = false
                reader.scrollTo(Focus.error, anchor: .top)
                focus = .error
            }
        }
    }

    @ViewBuilder
    private var editor: some View {
        @Bindable var viewModel = viewModel

        Section {
            if let serviceName = viewModel.serviceName {
                heading(Text(verbatim: serviceName))
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("sales.discount.field")
                    .font(.headline)
                    .accessibilityHidden(true)
                TextField(text: $viewModel.discountText) { EmptyView() }
                    .keyboardType(.decimalPad)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .padding(8)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        typing = true
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(.textPrimary, lineWidth: typing ? 2 : 1)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    .disabled(!viewModel.canEdit)
                    .accessibilityLabel(Text("sales.discount.field"))
                    .accessibilityHint(Text(viewModel.fieldHint))
                    .accessibilityFocused($focus, equals: .percentage)
            }
            .id(Focus.percentage)
            Text(viewModel.instructions)
                .fixedSize(horizontal: false, vertical: true)
            if let issue = viewModel.issue {
                Text(issue)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(Focus.error)
                    .accessibilityFocused($focus, equals: .error)
            }
            if viewModel.hasAcceptanceError {
                Text("sales.discount.error.message")
                Button(action: viewModel.retry) {
                    action(viewModel.retryTitle)
                }
                .disabled(!viewModel.canEdit)
            }
        }
        Section {
            Button(action: viewModel.requestApply) {
                action(.salesDiscountReviewApply)
            }
            .disabled(!viewModel.canEdit)
            if viewModel.canRemove {
                Button(action: viewModel.requestRemoval) {
                    action(.salesDiscountReviewRemove)
                }
            }
        }
    }

    @ViewBuilder
    private func summary(_ review: SaleDiscountReview) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 6) {
                if let name = viewModel.serviceName {
                    Text(verbatim: name)
                }
                Text(viewModel.reviewTitle)
                if let discount = review.discount {
                    percentage(discount)
                }
            }
            .font(.headline)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .id(Focus.review)
            .accessibilityFocused($focus, equals: .review)
            if let line = review.line {
                amount(.salesDiscountReviewLineTotal, line.total)
            }
            if let note = review.explanation {
                Text(note).fixedSize(horizontal: false, vertical: true)
            }
        }
        Section {
            heading(Text(.salesDiscountReviewSale))
            amount(.salesDiscountReviewPrevious, review.current)
            amount(.salesDiscountReviewLines, review.proposed.lineDiscountAmount)
            amount(.salesTotalsGlobalDiscount, review.proposed.globalDiscountAmount)
            amount(.salesDiscountReviewNext, review.proposed.total)
                .font(.headline)
        }
        Section {
            Button(role: review.discount == nil ? .destructive : nil) {
                viewModel.confirmReview(review.id)
            } label: {
                action(viewModel.confirmationTitle)
            }
            Button(action: viewModel.cancelReview) {
                action(.salesDiscountReviewCancel)
            }
        }
    }

    private func heading(_ title: Text) -> some View {
        title.font(.headline)
            .accessibilityAddTraits(.isHeader)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func action(_ title: LocalizedStringResource) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }

    private func amount(_ title: LocalizedStringResource, _ value: Money) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
            Text(value.amount, format: .currency(code: value.currency.rawValue).locale(locale))
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func percentage(_ discount: Discount) -> Text {
        Text(.salesDiscountValue(discount.percentage.formatted(
            .number.locale(locale).grouping(.never).precision(.significantDigits(1...38))
        )))
    }
}

#Preview("Line discount", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    SaleDiscountContent(viewModel: .preview(locale: locale, global: false))
}

#Preview("Invalid percentage", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    let model = SaleDiscountViewModel.preview(locale: locale, global: false)
    model.discountText = "101"
    model.requestApply()
    return SaleDiscountContent(viewModel: model)
}

#Preview("Invalid global percentage", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    let model = SaleDiscountViewModel.preview(locale: locale, global: true)
    model.discountText = "101"
    model.requestApply()
    return SaleDiscountContent(viewModel: model)
}

#Preview("Updating discount", traits: .modifier(SalesPreviewModifier())) {
    @Previewable @Environment(\.locale) var locale
    let model = SaleDiscountViewModel.preview(locale: locale, global: true)
    model.requestRemoval()
    if let review = model.review {
        model.confirmReview(review.id)
    }
    return SaleDiscountContent(viewModel: model)
}

extension SaleDiscountViewModel {
    static func preview(locale: Locale, global: Bool) -> SaleDiscountViewModel {
        let sale = SalesPreviewFixtures.workday.sales[2]
        let line = sale.lines[0]
        return SaleDiscountViewModel(
            target: global ? .global : .line(serviceName: line.serviceName),
            discount: global ? sale.globalDiscount?.discount : line.discount,
            locale: locale,
            makeReview: { discount in
                try SaleDiscountReview(
                    sale: sale,
                    currency: .eur,
                    target: global ? .global : .line(line.id),
                    discount: discount
                )
            },
            canEdit: { true },
            apply: { _ in }
        )
    }
}
