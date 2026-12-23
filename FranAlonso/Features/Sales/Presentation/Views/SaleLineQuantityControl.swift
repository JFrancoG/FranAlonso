import SwiftUI

struct SaleLineQuantityControl: View {
    let title: LocalizedStringResource
    let name: LocalizedStringResource
    let increaseLabel: LocalizedStringResource
    let decreaseLabel: LocalizedStringResource
    let quantity: Int
    let onIncrease: (@MainActor () -> Void)?
    let onDecrease: (@MainActor () -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        layout {
            Text(title)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(name))
                .accessibilityValue(Text(quantity, format: .number))
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment:
                        onIncrease?()
                    case .decrement:
                        onDecrease?()
                    @unknown default:
                        break
                    }
                }

            HStack(spacing: 12) {
                Button {
                    onDecrease?()
                } label: {
                    Label(decreaseLabel, systemImage: "minus")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityValue(Text(quantity, format: .number))
                .disabled(onDecrease == nil)

                Button {
                    onIncrease?()
                } label: {
                    Label(increaseLabel, systemImage: "plus")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityValue(Text(quantity, format: .number))
                .disabled(onIncrease == nil)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.bordered)
        }
    }

    private var layout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
        }
        return AnyLayout(HStackLayout(spacing: 12))
    }
}

#Preview("Quantity", traits: .modifier(SalesPreviewModifier())) {
    let quantity = 2
    let name = "Brisa 250 ml"
    Form {
        SaleLineQuantityControl(
            title: .salesQuantity(quantity),
            name: .salesQuantityFor(name),
            increaseLabel: .salesQuantityIncrease(name),
            decreaseLabel: .salesQuantityDecrease(name),
            quantity: quantity,
            onIncrease: {},
            onDecrease: {}
        )
    }
}
