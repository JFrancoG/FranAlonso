import SwiftUI

struct CheckoutSalesList: View {
    let sections: [CheckoutSection]
    let focusedSale: AccessibilityFocusState<SaleID?>.Binding
    let createIsFocused: AccessibilityFocusState<Bool>.Binding
    let onCreate: @MainActor () -> Void
    let onSelect: @MainActor (SaleID) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        List {
            Section {
                Button(action: onCreate) {
                    Label("sales.workday.create", systemImage: "plus")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .primaryActionStyle()
                .accessibilityFocused(createIsFocused)
            } footer: {
                Text("checkout.instructions")
                    .foregroundStyle(.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if sections.isEmpty {
                Text("checkout.empty")
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(sections) { section in
                Section {
                    ForEach(section.sales) { sale in
                        Button {
                            onSelect(sale.id)
                        } label: {
                            summary(sale, total: section.total(for: sale))
                        }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityHint(Text(section.hint))
                        .accessibilityFocused(focusedSale, equals: sale.id)
                    }
                } header: {
                    Text(section.title)
                        .foregroundStyle(.textPrimary)
                        .textCase(nil)
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
    }

    private func summary(_ sale: Sale, total: Money?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let total {
                Text(total.amount, format: .currency(code: total.currency.rawValue).locale(locale))
                    .font(.title3.bold())
            } else {
                Text(sale.lines.isEmpty ? LocalizedStringResource("checkout.emptyDraft") :
                    LocalizedStringResource("checkout.unknown"))
                    .font(.headline)
            }
            ForEach(sale.lines) { line in
                Text(.checkoutItem(line.quantity, line.serviceName))
            }
            Text(sale.createdAt, format: .dateTime.day().month().year().hour().minute().second())
                .font(.subheadline)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .padding(.vertical, 4)
        .contentShape(.interaction, Rectangle())
    }
}

#Preview("Counter sales", traits: .modifier(CheckoutPreviewModifier())) {
    @Previewable @Environment(\.checkoutPreview) var sample
    @Previewable @AccessibilityFocusState var focus: SaleID?
    @Previewable @AccessibilityFocusState var create: Bool
    NavigationStack {
        CheckoutSalesList(
            sections: sample?.sections ?? [],
            focusedSale: $focus,
            createIsFocused: $create,
            onCreate: {},
            onSelect: { _ in }
        )
        .navigationTitle(Text("app.shell.tab.checkout"))
    }
}
